// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

/// The project's quality gate.
///
///   dart scripts/agent/verify.dart            # full gate (format + analyze + checks + test)
///   dart scripts/agent/verify.dart --fast     # skip tests
///   dart scripts/agent/verify.dart --coverage # run tests with coverage summary
///
/// Steps stop at the first failure and print compact, actionable failure output,
/// stripping internal framework stack traces and boilerplate.
///
/// FVM: when `.fvm/` or `.fvmrc` exists, all subprocess calls use
/// `fvm dart` / `fvm flutter` instead of bare `dart` / `flutter`.
Future<void> main(List<String> args) async {
  final fast = args.contains('--fast');
  final coverage = args.contains('--coverage');
  final fvm = _useFvm();
  if (fvm) print('FVM detected — using `fvm dart` / `fvm flutter`.\n');
  final lintGap = _lintPluginGap();
  if (lintGap != null) {
    print(
      'WARNING: golden-rule lints are NOT running: $lintGap.\n'
      'The 🔒 rules in AGENTS.md are unchecked until this is fixed: pin a '
      'newer SDK for this project with FVM (`fvm use 3.50.0`) or upgrade '
      'Flutter.\n',
    );
  }
  if (_belowTlsFix()) {
    print(
      'WARNING: Dart ${Platform.version.split(' ').first} (Flutter < 3.47.8) '
      'builds Android, Windows and Linux apps whose dart:io TLS trusts the '
      'compromised eMudhra intermediate CAs (GHSA-frr6-h895-5pxp). Ship '
      'release builds from Flutter 3.47.8+: `fvm use 3.50.0`.\n',
    );
  }

  final sources = ['lib', 'test'].where((d) => Directory(d).existsSync());
  final steps = <_Step>[
    const _Step.builtin('Env safety', _checkEnvNotTracked),
    const _Step.builtin('Localization parity', _checkArbParity),
    _Step.cmd('Formatting', 'dart', [
      'format',
      '--set-exit-if-changed',
      ...sources,
    ]),
    // Also runs the redux_rxdart_lints analyzer plugin (analysis_options.yaml).
    const _Step.cmd('Analyzer', 'flutter', ['analyze', '--fatal-infos']),
    if (!fast && Directory('test').existsSync())
      _Step.cmd('Tests', 'flutter', [
        'test',
        '--no-test-assets',
        if (coverage) '--coverage',
        '--reporter',
        'failures-only',
      ]),
  ];

  for (var i = 0; i < steps.length; i++) {
    final step = steps[i];
    stdout.write('[${i + 1}/${steps.length}] ${step.label}... ');
    final sw = Stopwatch()..start();
    final builtin = step.check;
    if (builtin != null) {
      final error = await builtin();
      if (error != null) {
        print('FAILED');
        print(error);
        exitCode = 1;
        return;
      }
      print('ok (${(sw.elapsedMilliseconds / 1000).toStringAsFixed(1)}s)');
      continue;
    }

    final result = await _run(fvm, step.exe!, step.args);
    if (result.exitCode != 0) {
      print('FAILED');
      final cmd = fvm ? 'fvm ${step.exe}' : step.exe;
      print('\$ $cmd ${step.args.join(' ')}');
      _printCompactFailure(
        step.label,
        result.stdout.toString(),
        result.stderr.toString(),
      );
      exitCode = 1;
      return;
    }
    final extra = step.label == 'Tests' && coverage ? _coverageSummary() : '';
    print('ok (${(sw.elapsedMilliseconds / 1000).toStringAsFixed(1)}s)$extra');
  }
  print(
    lintGap == null
        ? 'All quality gates passed.'
        : 'Quality gates passed WITHOUT the golden-rule lints ($lintGap).',
  );
}

/// Fails if `.env` is tracked in git (secrets must stay untracked).
Future<String?> _checkEnvNotTracked() async {
  if (!Directory('.git').existsSync()) return null;
  final result = await Process.run('git', [
    'ls-files',
    '--error-unmatch',
    '.env',
  ], runInShell: true);
  if (result.exitCode == 0) {
    return '  .env is tracked by git.\n'
        '  Run `git rm --cached .env` and ensure `.env` is in .gitignore.';
  }
  return null;
}

/// Fails if `app_en.arb` defines keys missing from `app_hi.arb`.
Future<String?> _checkArbParity() async {
  final enFile = File('lib/l10n/app_en.arb');
  final hiFile = File('lib/l10n/app_hi.arb');
  if (!enFile.existsSync() || !hiFile.existsSync()) return null;
  final Object? enDecoded;
  final Object? hiDecoded;
  try {
    enDecoded = jsonDecode(enFile.readAsStringSync());
    hiDecoded = jsonDecode(hiFile.readAsStringSync());
  } on FormatException catch (e) {
    return '  Invalid ARB JSON: ${e.message}';
  }
  if (enDecoded is! Map<String, Object?> ||
      hiDecoded is! Map<String, Object?>) {
    return '  ARB files must contain a JSON object.';
  }
  final enMap = enDecoded;
  final hiMap = hiDecoded;
  final missing = enMap.keys
      .where((k) => !k.startsWith('@') && !hiMap.containsKey(k))
      .toList();
  if (missing.isEmpty) return null;
  final preview = missing.take(8).join(', ');
  final more = missing.length > 8 ? ' (+${missing.length - 8} more)' : '';
  return '  Keys in lib/l10n/app_en.arb missing from app_hi.arb: $preview$more';
}

/// Summarizes total line coverage from `coverage/lcov.info`.
String _coverageSummary() {
  final lcov = File('coverage/lcov.info');
  if (!lcov.existsSync()) return '';
  var found = 0;
  var hit = 0;
  for (final line in lcov.readAsLinesSync()) {
    if (line.startsWith('LF:')) {
      found += int.tryParse(line.substring(3).trim()) ?? 0;
    } else if (line.startsWith('LH:')) {
      hit += int.tryParse(line.substring(3).trim()) ?? 0;
    }
  }
  if (found == 0) return '';
  final pct = (hit * 100 / found).toStringAsFixed(1);
  return ' — coverage: $pct% ($hit/$found lines)';
}

/// Why the `redux_rxdart_lints` analyzer plugin cannot run here, or null.
///
/// `flutter analyze` skips a git-sourced plugin on Dart < 3.13 without an
/// error, so a green analyzer step alone does not prove the rules ran.
String? _lintPluginGap() {
  final options = File('analysis_options.yaml');
  if (!options.existsSync()) return 'no analysis_options.yaml';
  final text = options.readAsStringSync();
  if (!text.contains('redux_rxdart_lints:')) {
    return 'analysis_options.yaml does not enable redux_rxdart_lints';
  }
  if (!RegExp(r'redux_rxdart_lints:\s*\n\s+git:').hasMatch(text)) return null;
  final v = RegExp(r'^(\d+)\.(\d+)\.\d+').firstMatch(Platform.version);
  if (v == null) return null;
  final major = int.parse(v[1]!);
  final minor = int.parse(v[2]!);
  if (major > 3 || (major == 3 && minor >= 13)) return null;
  return 'Dart ${v[0]} skips git-sourced analyzer plugins '
      '(needs Dart 3.13 / Flutter 3.47 or newer)';
}

/// True on Dart SDKs before 3.13.7 (Flutter 3.47.8), which still trust the
/// compromised eMudhra intermediate CAs in dart:io (GHSA-frr6-h895-5pxp).
bool _belowTlsFix() {
  final v = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(Platform.version);
  if (v == null) return false;
  final parts = [for (var i = 1; i <= 3; i++) int.parse(v[i]!)];
  const fixed = [3, 13, 7];
  for (var i = 0; i < 3; i++) {
    if (parts[i] != fixed[i]) return parts[i] < fixed[i];
  }
  return false;
}

void _printCompactFailure(String label, String stdoutText, String stderrText) {
  final combined = '$stdoutText\n$stderrText';

  if (label == 'Formatting') {
    final files = combined
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.endsWith('.dart') || l.contains('Changed '))
        .toList();
    print('Formatting issues found. Run `dart format` on:');
    for (final f in files.take(5)) {
      print('  - $f');
    }
    return;
  }

  if (label == 'Analyzer') {
    final issueRegex = RegExp(r'^\s*(info|warning|error)\s*-');
    var issues = combined
        .split('\n')
        .map((l) => l.trim())
        .where((l) => issueRegex.hasMatch(l))
        .toList();
    if (issues.isEmpty) {
      issues = combined
          .split('\n')
          .map((l) => l.trim())
          .where(
            (l) =>
                l.isNotEmpty &&
                !l.startsWith('Analyzing') &&
                !l.startsWith('Resolving') &&
                !l.startsWith('Downloading') &&
                !l.startsWith('Got') &&
                !l.contains('issue found') &&
                !l.contains('issues found'),
          )
          .toList();
    }
    print('Analysis issues (${issues.length}):');
    for (final issue in issues.take(6)) {
      print('  - $issue');
    }
    if (issues.length > 6) {
      print('  ...and ${issues.length - 6} more issue(s).');
    }
    return;
  }

  if (label == 'Tests') {
    final lines = combined.split('\n');
    final failureLines = <String>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.contains('[E]') ||
          line.contains('FAIL') ||
          line.contains('Expected:') ||
          line.contains('Actual:') ||
          line.contains('Which:') ||
          line.contains('package:') ||
          line.contains('test/') ||
          line.contains(r'test\')) {
        // Exclude framework and test runner internals
        if (!line.contains('package:flutter/src/') &&
            !line.contains('package:flutter_test/') &&
            !line.contains('package:test_api/') &&
            !line.contains('package:matcher/') &&
            !line.contains('dart:async/') &&
            !line.contains('dart:isolate/')) {
          failureLines.add(line.trim());
        }
      }
    }
    if (failureLines.isNotEmpty) {
      print('Test failure summary:');
      for (final line in failureLines.take(15)) {
        print('  $line');
      }
      return;
    }
  }

  // Fallback trimmed output
  final trimmed = combined.trim();
  if (trimmed.length > 1500) {
    stdout.write(
      '${trimmed.substring(0, 1500)}\n... (output truncated for token efficiency)',
    );
  } else {
    stdout.write(trimmed);
  }
  print('');
}

/// Returns true when FVM manages this project's SDK and `fvm` is installed.
bool _useFvm() {
  if (Platform.environment['CI'] == 'true' ||
      Platform.environment['GITHUB_ACTIONS'] == 'true') {
    return false;
  }
  if (!Directory('.fvm').existsSync() && !File('.fvmrc').existsSync()) {
    return false;
  }
  final check = Process.runSync(Platform.isWindows ? 'where' : 'which', [
    'fvm',
  ], runInShell: true);
  return check.exitCode == 0;
}

/// Runs a `dart` or `flutter` command through FVM when applicable.
Future<ProcessResult> _run(bool fvm, String exe, List<String> args) {
  if (exe == 'dart') {
    return Process.run(Platform.executable, args, runInShell: true);
  }
  if (fvm) {
    return Process.run('fvm', [exe, ...args], runInShell: true);
  }
  return Process.run(exe, args, runInShell: true);
}

class _Step {
  const _Step.cmd(this.label, this.exe, this.args) : check = null;
  const _Step.builtin(this.label, this.check) : exe = null, args = const [];

  final String label;
  final String? exe;
  final List<String> args;
  final Future<String?> Function()? check;
}
