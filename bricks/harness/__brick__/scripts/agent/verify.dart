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
  if (fvm) print('FVM detected — using fvm tools.\n');
  final lintGap = _lintPluginGap();
  if (_belowTlsFix()) {
    print(
      'WARNING: Dart ${Platform.version.split(' ').first} '
      'needs Flutter 3.47.8+ for the TLS fix (GHSA-frr6-h895-5pxp).',
    );
  }

  final before = await _worktreeSnapshot();
  final evidence = <Map<String, Object>>[];
  var failed = false;
  void record(String name, String status, int elapsed, [String? reason]) {
    final entry = <String, Object>{
      'step': name,
      'status': status,
      'elapsed_ms': elapsed,
    };
    if (reason != null) entry['reason'] = reason;
    evidence.add(entry);
    print('$status: $name (${elapsed}ms)${reason == null ? '' : ' — $reason'}');
    if (status == 'FAIL') failed = true;
  }

  if (before.error != null) {
    record('Worktree baseline', 'FAIL', 0, before.error);
  }
  final sources = [
    'lib',
    'test',
  ].where((d) => Directory(d).existsSync()).toList();
  final enPresent = File('lib/l10n/app_en.arb').existsSync();
  final hiPresent = File('lib/l10n/app_hi.arb').existsSync();
  final steps = <_Step>[
    if (before.snapshot == null)
      _Step.skip('Env safety', before.skip ?? 'Worktree baseline unavailable')
    else
      const _Step.builtin('Env safety', _checkEnvNotTracked),
    if (!enPresent && !hiPresent)
      const _Step.skip('Localization parity', 'No ARB pair configured')
    else
      const _Step.builtin('Localization parity', _checkArbParity),
    if (sources.isEmpty)
      const _Step.skip('Formatting', 'No lib or test directory')
    else
      _Step.cmd('Formatting', 'dart', [
        'format',
        '--output=none',
        '--set-exit-if-changed',
        ...sources,
      ]),
    if (lintGap != null)
      _Step.skip('Golden-rule lint canary', lintGap)
    else if (!Directory('lib').existsSync())
      const _Step.skip('Golden-rule lint canary', 'No lib directory')
    else
      _Step.builtin('Golden-rule lint canary', () => _checkLintCanary(fvm)),
    const _Step.cmd('Analyzer', 'flutter', ['analyze', '--fatal-infos']),
    if (fast)
      const _Step.skip('Tests', '--fast requested; tests not executed')
    else if (!Directory('test').existsSync())
      const _Step.skip('Tests', 'No test directory')
    else
      _Step.cmd('Tests', 'flutter', [
        'test',
        if (coverage) '--coverage',
        '--reporter',
        'failures-only',
      ]),
  ];

  for (final step in steps) {
    if (failed) {
      record(step.label, 'SKIP', 0, 'Previous gate failed');
      continue;
    }
    final sw = Stopwatch()..start();
    if (step.skipReason != null) {
      record(step.label, 'SKIP', sw.elapsedMilliseconds, step.skipReason);
      continue;
    }
    try {
      final builtin = step.check;
      if (builtin != null) {
        final error = await builtin();
        if (error != null) {
          record(step.label, 'FAIL', sw.elapsedMilliseconds, 'Check failed');
          print(error);
        } else {
          record(step.label, 'PASS', sw.elapsedMilliseconds);
        }
        continue;
      }
      final result = await _run(fvm, step.exe!, step.args);
      if (result.exitCode != 0) {
        record(
          step.label,
          'FAIL',
          sw.elapsedMilliseconds,
          'Process exit code ${result.exitCode}',
        );
        final cmd = fvm ? 'fvm ${step.exe}' : step.exe;
        print('\$ $cmd ${step.args.join(' ')}');
        _printCompactFailure(
          step.label,
          result.stdout.toString(),
          result.stderr.toString(),
        );
        continue;
      }
      record(step.label, 'PASS', sw.elapsedMilliseconds);
      if (step.label == 'Tests' && coverage) print(_coverageSummary());
    } catch (error) {
      record(
        step.label,
        'FAIL',
        sw.elapsedMilliseconds,
        'Could not execute check (${error.runtimeType})',
      );
    }
  }

  if (before.snapshot != null) {
    final sw = Stopwatch()..start();
    final after = await _worktreeSnapshot();
    if (after.snapshot == before.snapshot) {
      record('Worktree unchanged', 'PASS', sw.elapsedMilliseconds);
    } else {
      record(
        'Worktree unchanged',
        'FAIL',
        sw.elapsedMilliseconds,
        after.error ?? 'Scoped Git status or diff changed',
      );
    }
  } else {
    record(
      'Worktree unchanged',
      'SKIP',
      0,
      before.skip ?? 'Worktree baseline unavailable',
    );
  }

  final skipped = evidence.any((step) => step['status'] == 'SKIP');
  final outcome = failed ? 'FAIL' : (skipped ? 'PARTIAL' : 'PASS');
  print('Quality gate outcome: $outcome');
  print(
    'VERIFY_EVIDENCE_JSON=${jsonEncode({'schema_version': 1, 'mode': fast ? 'fast' : 'full', 'outcome': outcome, 'steps': evidence})}',
  );
  if (failed) exitCode = 1;
}

class _Worktree {
  const _Worktree({this.snapshot, this.skip, this.error});

  final String? snapshot;
  final String? skip;
  final String? error;
}

/// Inspect the project-scoped Git worktree, including linked worktrees.
/// Keep diff contents in memory only; evidence never prints source or secrets.
Future<_Worktree> _worktreeSnapshot() async {
  try {
    final prefix = await Process.run('git', [
      'rev-parse',
      '--show-prefix',
    ], runInShell: true);
    if (prefix.exitCode != 0) {
      if (prefix.stderr.toString().contains('not a git repository')) {
        return const _Worktree(skip: 'No Git worktree');
      }
      return const _Worktree(error: 'Git worktree detection failed');
    }
    if (prefix.stdout.toString().trim().isNotEmpty) {
      final tracked = await Process.run('git', [
        'ls-files',
        '--',
        '.',
      ], runInShell: true);
      if (tracked.exitCode != 0) {
        return const _Worktree(error: 'Git tracked-file check failed');
      }
      if (tracked.stdout.toString().trim().isEmpty) {
        return const _Worktree(
          skip: 'Project is not tracked in containing Git worktree',
        );
      }
    }
    final commands = [
      ['status', '--porcelain=v1', '--untracked-files=all', '--', '.'],
      ['diff', '--no-ext-diff', '--no-textconv', '--binary', '--', '.'],
      [
        'diff',
        '--cached',
        '--no-ext-diff',
        '--no-textconv',
        '--binary',
        '--',
        '.',
      ],
    ];
    final parts = <String>[];
    for (final args in commands) {
      final result = await Process.run('git', args, runInShell: true);
      if (result.exitCode != 0) {
        return const _Worktree(error: 'Git worktree snapshot failed');
      }
      parts.add(result.stdout.toString());
    }
    return _Worktree(snapshot: jsonEncode(parts));
  } on ProcessException {
    return const _Worktree(error: 'Git unavailable');
  }
}

/// A valid Flutter widget whose forbidden setState proves the plugin ran.
/// No pre-existing source is overwritten; always remove this owned probe.
Future<String?> _checkLintCanary(bool fvm) async {
  final dir = Directory('lib').createTempSync('verify_canary_');
  try {
    final probe = File('${dir.path}/verifier_lint_canary.dart');
    probe.writeAsStringSync("""
import 'package:flutter/widgets.dart';

class AgentVerifierCanary extends StatefulWidget {
  const AgentVerifierCanary({super.key});

  @override
  State<AgentVerifierCanary> createState() => _AgentVerifierCanaryState();
}

class _AgentVerifierCanaryState extends State<AgentVerifierCanary> {
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();

  void trigger() => setState(() {});
}
""");
    // The min SDK's Flutter/LSP client can finish before plugin diagnostics
    // arrive (dart-lang/sdk#63787). Use the Dart CLI with one analysis root
    // and require the probe alongside a clean ordinary diagnostic set.
    final result = await _run(fvm, 'dart', [
      'analyze',
      '--fatal-infos',
      '--format=machine',
    ]);
    final output = '${result.stdout}\n${result.stderr}';
    final diagnostic = RegExp(
      r'^(ERROR|WARNING|INFO)\|[^|]+\|([^|]+)\|((?:\\.|[^\\|])*)\|'
      r'(\d+)\|(\d+)\|\d+\|',
    );
    String normalizedPath(String path) {
      final normalized = path.replaceAll(r'\', '/');
      return Platform.isWindows ? normalized.toLowerCase() : normalized;
    }

    final expectedPaths = [
      probe.absolute.path,
      probe.resolveSymbolicLinksSync(),
    ].map(normalizedPath).toSet();
    var detected = false;
    final unexpected = <String>[];
    for (final line in output.split('\n')) {
      final match = diagnostic.firstMatch(line);
      if (match == null) {
        if (line.startsWith('ERROR|') ||
            line.startsWith('WARNING|') ||
            line.startsWith('INFO|')) {
          unexpected.add('Malformed machine diagnostic');
        }
        continue;
      }
      final code = match[2]!.toLowerCase();
      final file = normalizedPath(
        match[3]!.replaceAll(r'\|', '|').replaceAll(r'\\', r'\'),
      );
      if (match[1] == 'ERROR' &&
          (code == 'no_setstate_in_widget' ||
              code == 'redux_rxdart_lints.no_setstate_in_widget') &&
          expectedPaths.contains(file)) {
        detected = true;
      } else {
        unexpected.add(
          '$code in ${file.split('/').last}:${match[4]}:${match[5]}',
        );
      }
    }
    if (unexpected.isNotEmpty) {
      return '  Dart CLI reported ordinary diagnostics '
          '(${unexpected.length}, probe detected: $detected):\n'
          '${unexpected.take(8).join('\n')}';
    }
    // Dart CLI exit 3 means diagnostics included errors; exit 4 is a crash.
    // Never accept a crashed/partial analyzer run even if the probe appeared.
    if (result.exitCode == 3 && detected) return null;
    return '  Dart CLI did not prove no_setstate_in_widget on its canary '
        '(exit ${result.exitCode}, expected probe seen: $detected, '
        'Dart ${Platform.version.split(' ').first}).';
  } finally {
    dir.deleteSync(recursive: true);
  }
}

/// Fails if `.env` is tracked in git (secrets must stay untracked).
Future<String?> _checkEnvNotTracked() async {
  final result = await Process.run('git', [
    'ls-files',
    '--error-unmatch',
    '.env',
  ], runInShell: true);
  if (result.exitCode == 0) {
    return '  .env is tracked by git.\n'
        '  Run `git rm --cached .env` and ensure `.env` is in .gitignore.';
  }
  if (result.exitCode != 1) return '  Git env check failed.';
  return null;
}

/// Fails if `app_en.arb` defines keys missing from `app_hi.arb`.
Future<String?> _checkArbParity() async {
  final enFile = File('lib/l10n/app_en.arb');
  final hiFile = File('lib/l10n/app_hi.arb');
  if (!enFile.existsSync() || !hiFile.existsSync()) {
    return '  Localization requires both app_en.arb and app_hi.arb.';
  }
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
  const _Step.cmd(this.label, this.exe, this.args)
    : check = null,
      skipReason = null;
  const _Step.builtin(this.label, this.check)
    : exe = null,
      args = const [],
      skipReason = null;
  const _Step.skip(this.label, this.skipReason)
    : exe = null,
      args = const [],
      check = null;

  final String label;
  final String? exe;
  final List<String> args;
  final Future<String?> Function()? check;
  final String? skipReason;
}
