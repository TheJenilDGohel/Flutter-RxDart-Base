// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

/// An opt-in scope and acceptance gate. The reviewer must supply the exact
/// approved commit, which contains the contract AND its acceptance tests.
Future<void> main(List<String> args) async {
  try {
    if (args.length != 4 && args.length != 5 ||
        args[0] != '--base' ||
        args[2] != '--contract' ||
        (args.length == 5 && args[4] != '--scope-only')) {
      throw const FormatException(
        'Usage: dart scripts/agent/intent.dart --base <approved SHA> '
        '--contract specs/<task>.intent.json [--scope-only]',
      );
    }
    final base = args[1];
    final contractPath = args[3];
    if (!RegExp(r'^[a-f0-9]{40}$').hasMatch(base)) {
      throw const FormatException('Use an exact approved Git commit SHA.');
    }
    if (!RegExp(r'^specs/[a-zA-Z0-9_-]+\.intent\.json$')
        .hasMatch(contractPath)) {
      throw const FormatException('Invalid contract path.');
    }
    final prefix = _git(['rev-parse', '--show-prefix']).trim();
    if (prefix.isNotEmpty) {
      throw const FormatException('Run from the Git worktree root.');
    }
    _git(['merge-base', '--is-ancestor', base, 'HEAD']);
    final contract = _Contract.parse(_git(['show', '$base:$contractPath']));
    final changed = _changes(base);
    final protected = {contractPath, ...contract.criteria.map((c) => c.file)};
    final violations = changed.where(
      (path) =>
          protected.contains(path) ||
          contract.deny.any((pattern) => _matches(pattern, path)) ||
          !contract.allow.any((pattern) => _matches(pattern, path)),
    );
    if (violations.isNotEmpty) {
      throw FormatException('Out of approved scope: ${violations.join(', ')}');
    }
    for (final path in protected) {
      // Reject symlinks and missing approval files. A path in a baseline tree
      // is not sufficient if the checked-out file points outside the worktree.
      if (FileSystemEntity.typeSync(path, followLinks: false) !=
          FileSystemEntityType.file) {
        throw FormatException('Missing or nonregular approved file: $path');
      }
      final actual = _git(['hash-object', '--', path]).trim();
      final approved = _git(['rev-parse', '$base:$path']).trim();
      if (actual != approved) {
        throw FormatException('Approved file differs from baseline: $path');
      }
    }
    if (changed.isEmpty) {
      throw const FormatException('No implementation change from baseline.');
    }
    print('Scope PASS (${changed.length} changed paths).');
    if (args.length == 5) {
      print('Acceptance SKIPPED (--scope-only; not a completion gate).');
      return;
    }

    for (final file in contract.criteria.map((c) => c.file).toSet()) {
      final expected = contract.criteria
          .where((c) => c.file == file)
          .map((c) => c.name);
      final result = await Process.run(
        _useFvm() ? 'fvm' : 'flutter',
        [if (_useFvm()) 'flutter', 'test', '--reporter', 'json', file],
        // Windows Flutter/FVM launchers are batch files. Only the validated
        // test filename, never a contract-supplied command or name, is passed.
        runInShell: Platform.isWindows,
      );
      if (result.exitCode != 0) {
        throw FormatException(
          'Acceptance file failed: $file\n'
          '${result.stderr}\n${result.stdout}',
        );
      }
      checkAcceptanceReport(result.stdout.toString(), expected.toSet());
      print('Acceptance PASS: $file (${expected.length} approved tests).');
    }
    print('Intent gate PASS. Also run the ordinary full verify gate.');
  } on Object catch (error) {
    stderr.writeln('Intent gate FAIL: $error');
    exitCode = 1;
  }
}

/// Read the test runner JSON protocol, not a prose summary. An exact name
/// must appear as a non-hidden, non-skipped successful test once, and the
/// entire run must finish successfully.
void checkAcceptanceReport(String output, Set<String> expected) {
  final tests = <int, String>{};
  final passed = <String, int>{};
  var complete = false;
  for (final line in const LineSplitter().convert(output)) {
    final dynamic event;
    try {
      event = jsonDecode(line);
    } on FormatException {
      // Flutter can print setup diagnostics before its JSON stream.
      continue;
    }
    if (event is! Map<String, dynamic>) continue;
    switch (event['type']) {
      case 'testStart':
        final test = event['test'];
        if (test is Map && test['id'] is int && test['name'] is String) {
          tests[test['id'] as int] = test['name'] as String;
        }
      case 'testDone':
        final name = tests[event['testID']];
        if (name != null &&
            event['result'] == 'success' &&
            event['hidden'] == false &&
            event['skipped'] == false) {
          passed.update(name, (count) => count + 1, ifAbsent: () => 1);
        }
      case 'done':
        complete = event['success'] == true;
    }
  }
  if (!complete) throw const FormatException('Incomplete test report.');
  final missing = expected.where((name) => passed[name] != 1);
  if (missing.isNotEmpty) {
    throw FormatException(
      'Missing, skipped, or duplicate approved tests: '
      '${missing.join(', ')}',
    );
  }
}

String _git(List<String> args) {
  final result = Process.runSync('git', args);
  if (result.exitCode != 0) {
    throw FormatException('git ${args.first} failed: ${result.stderr}');
  }
  return result.stdout as String;
}

Set<String> _changes(String base) {
  final result = <String>{};
  for (final args in [
    ['diff', '--name-only', '-z', '--no-renames', base, 'HEAD', '--'],
    ['diff', '--name-only', '-z', '--no-renames', base, '--'],
    ['diff', '--cached', '--name-only', '-z', '--no-renames', base, '--'],
    ['ls-files', '--others', '--exclude-standard', '-z'],
  ]) {
    result.addAll(_git(args).split('\u0000').where((path) => path.isNotEmpty));
  }
  return result;
}

bool _useFvm() =>
    Platform.environment['CI'] != 'true' &&
    (File('.fvmrc').existsSync() || Directory('.fvm').existsSync()) &&
    Process.runSync(Platform.isWindows ? 'where' : 'which', [
          'fvm',
        ], runInShell: Platform.isWindows).exitCode ==
        0;

bool _matches(String pattern, String path) =>
    pattern.endsWith('/') ? path.startsWith(pattern) : pattern == path;

bool _validPath(String path) {
  // Exact files or whole subtree prefixes, deliberately no wildcard/regex.
  final normalized = path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  return normalized.isNotEmpty &&
      normalized
          .split('/')
          .every(
            (part) =>
                RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(part) &&
                part != '.' &&
                part != '..',
          );
}

class _Criterion {
  const _Criterion(this.file, this.name);
  final String file;
  final String name;
}

class _Contract {
  const _Contract(this.allow, this.deny, this.criteria);
  final List<String> allow;
  final List<String> deny;
  final List<_Criterion> criteria;

  factory _Contract.parse(String source) {
    final data = jsonDecode(source);
    if (data is! Map<String, dynamic> ||
        data.length != 4 ||
        data['version'] != 1) {
      throw const FormatException('Expected intent contract version 1.');
    }
    List<String> paths(String key) {
      final value = data[key];
      if (value is! List ||
          value.any((item) => item is! String || !_validPath(item))) {
        throw FormatException('Invalid $key paths.');
      }
      return value.cast<String>();
    }

    final allow = paths('allow');
    final deny = paths('deny');
    final items = data['acceptance'];
    if (allow.isEmpty || items is! List || items.isEmpty) {
      throw const FormatException('Allow paths and acceptance are required.');
    }
    final criteria = <_Criterion>[];
    final seen = <String>{};
    for (final item in items) {
      if (item is! Map ||
          item.length != 2 ||
          item['file'] is! String ||
          item['name'] is! String) {
        throw const FormatException('Invalid acceptance criterion.');
      }
      final file = item['file'] as String;
      final name = item['name'] as String;
      if (!_validPath(file) ||
          !file.startsWith('test/') ||
          !file.endsWith('_test.dart') ||
          name.trim().isEmpty ||
          !seen.add('$file\u0000$name')) {
        throw const FormatException('Invalid or repeated acceptance test.');
      }
      criteria.add(_Criterion(file, name));
    }
    return _Contract(allow, deny, criteria);
  }
}
