import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'seeded_feature_eval.dart';

final _gitPluginPattern = RegExp(
  r'plugins:\s+redux_rxdart_lints:\s+git:\s+url:\s+https://github\.com/[\w.-]+/Flutter-RxDart-Base\.git\s+path:\s+packages/redux_rxdart_lints\s+ref:\s+\w+',
);

class _AdversarialFailure implements Exception {
  _AdversarialFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

bool _useFvm() {
  final check = Process.runSync(
    Platform.isWindows ? 'where' : 'which',
    ['fvm'],
    runInShell: true,
  );
  return check.exitCode == 0;
}

Future<ProcessResult> _run(
  String description,
  String executable,
  List<String> args, {
  String? workingDirectory,
  bool failOnError = true,
  Duration timeout = const Duration(minutes: 5),
}) async {
  print('$description...');
  final useFvm = _useFvm();
  final String exe;
  final List<String> cmdArgs;
  if (useFvm) {
    if (executable == 'flutter' || executable == 'dart') {
      exe = 'fvm';
      cmdArgs = [executable, ...args];
    } else if (executable == 'mason') {
      exe = 'fvm';
      cmdArgs = ['dart', 'pub', 'global', 'run', 'mason_cli:mason', ...args];
    } else {
      exe = executable;
      cmdArgs = args;
    }
  } else {
    exe = executable == 'dart' ? Platform.executable : executable;
    cmdArgs = args;
  }
  final result = await Process.run(
    exe,
    cmdArgs,
    workingDirectory: workingDirectory,
    runInShell: true,
  ).timeout(timeout, onTimeout: () {
    throw _AdversarialFailure('$description timed out after $timeout');
  });
  if (failOnError && result.exitCode != 0) {
    throw _AdversarialFailure(
        '$description failed (exit ${result.exitCode}).\n${result.stdout}\n${result.stderr}');
  }
  return result;
}

Map<String, Object?> _readEvidence(String output) {
  const prefix = 'VERIFY_EVIDENCE_JSON=';
  final records =
      output.split('\n').where((line) => line.startsWith(prefix)).toList();
  if (records.length != 1) {
    throw StateError('Expected exactly one evidence record.');
  }
  final decoded = jsonDecode(records.single.substring(prefix.length));
  if (decoded is! Map<String, Object?>) {
    throw StateError('Invalid evidence record.');
  }
  return decoded;
}

String? _stepStatus(Map<String, Object?> evidence, String name) {
  final steps = evidence['steps'];
  if (steps is! List<Object?>) return null;
  for (final step in steps) {
    if (step is Map<String, Object?> && step['step'] == name) {
      return step['status'] as String?;
    }
  }
  return null;
}

Future<bool> _verifyTrackedEnvInLinkedWorktree(Directory app) async {
  final fixture = Directory.systemTemp.createTempSync('verify_worktree_');
  try {
    final repo = Directory(p.join(fixture.path, 'repo'))..createSync();
    final linked = p.join(fixture.path, 'linked');
    File(p.join(repo.path, 'verify.dart')).writeAsStringSync(
        File(p.join(app.path, 'scripts/agent/verify.dart')).readAsStringSync());
    const dummy = 'NEVER_PRINT_FIXTURE_SECRET=not-real';
    File(p.join(repo.path, '.env')).writeAsStringSync(dummy);
    Future<void> git(List<String> args) async {
      await _run('Worktree fixture setup', 'git', args,
          workingDirectory: repo.path);
    }

    await git(['init']);
    await git(['add', 'verify.dart', '.env']);
    await git([
      '-c',
      'user.name=Verifier fixture',
      '-c',
      'user.email=verifier@example.invalid',
      '-c',
      'commit.gpgsign=false',
      'commit',
      '-m',
      'Disposable tracked env fixture'
    ]);
    await git(['worktree', 'add', '--detach', linked]);
    final result = await _run('Verify tracked .env in linked worktree', 'dart',
        ['verify.dart', '--fast'],
        workingDirectory: linked, failOnError: false);
    final output = '${result.stdout}\n${result.stderr}';
    final evidence = _readEvidence(output);
    return File(p.join(linked, '.git')).existsSync() &&
        result.exitCode != 0 &&
        evidence['outcome'] == 'FAIL' &&
        _stepStatus(evidence, 'Env safety') == 'FAIL' &&
        _stepStatus(evidence, 'Worktree unchanged') == 'PASS' &&
        _stepStatus(evidence, 'Tests') == 'SKIP' &&
        !output.contains(dummy);
  } finally {
    fixture.deleteSync(recursive: true);
  }
}

Future<void> main() async {
  print('===========================================================');
  print(' BRUTAL ADVERSARIAL TEST: Non-Live Disposable Flutter App');
  print('===========================================================\n');

  final rootDir = Directory.current.path;
  final tempDir = Directory(p.join(rootDir, 'temp_adversarial_test'));

  final failures = <String>[];
  void check(String name, bool ok, [String detail = '']) {
    final status = ok ? '\x1B[32mPASS\x1B[0m' : '\x1B[31mFAIL\x1B[0m';
    print('$status  $name');
    if (!ok) {
      failures.add(name);
      if (detail.isNotEmpty) print('      $detail');
    }
  }

  try {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);

    // 1. Scaffold disposable app
    print('[Step 1] Creating fresh disposable Flutter app...');
    await _run(
        'flutter create', 'flutter', ['create', 'temp_adversarial_test']);

    if (_useFvm() && File(p.join(rootDir, '.fvmrc')).existsSync()) {
      File(p.join(tempDir.path, '.fvmrc')).writeAsStringSync(
        File(p.join(rootDir, '.fvmrc')).readAsStringSync(),
      );
    }

    print('[Step 2] Running mason make project with harness...');
    await _run('mason make project', 'mason', [
      'make',
      'project',
      '--project_name',
      'temp_adversarial_test',
      '--android_package_name',
      'com.example.temp_adversarial_test',
      '--ios_bundle_id',
      'com.example.temp_adversarial_test',
      '--include_harness',
      'true',
      '--include_secure_storage',
      'true',
      '--on-conflict',
      'overwrite',
      '-o',
      'temp_adversarial_test',
    ]);

    // Link local plugin in analysis_options.yaml
    final generatedOptions =
        File(p.join(tempDir.path, 'analysis_options.yaml'));
    final optionsContent = generatedOptions.readAsStringSync();
    final localPackagePath =
        p.join(rootDir, 'packages', 'redux_rxdart_lints').replaceAll(r'\', '/');
    final localPluginYaml =
        'plugins:\n  redux_rxdart_lints:\n    path: $localPackagePath';
    generatedOptions.writeAsStringSync(
      optionsContent.replaceFirst(_gitPluginPattern, localPluginYaml),
    );

    // Link local workspace packages in pubspec.yaml if not already overridden
    final generatedPubspec = File(p.join(tempDir.path, 'pubspec.yaml'));
    final pubspecText = generatedPubspec.readAsStringSync();
    final unitsPath =
        p.join(rootDir, 'packages', 'adaptive_units').replaceAll(r'\', '/');
    final loggerPath =
        p.join(rootDir, 'packages', 'snap_logger').replaceAll(r'\', '/');
    if (!pubspecText.contains('dependency_overrides:')) {
      generatedPubspec.writeAsStringSync(
        '$pubspecText\ndependency_overrides:\n'
        '  adaptive_units:\n    path: $unitsPath\n'
        '  snap_logger:\n    path: $loggerPath\n',
      );
      await _run(
          'Resolving local workspace packages', 'flutter', ['pub', 'get'],
          workingDirectory: tempDir.path);
    }

    await _run('flutter gen-l10n', 'flutter', ['gen-l10n'],
        workingDirectory: tempDir.path);

    print('[Step 3] Scaffolding feature with mason make bloc...');
    await _run(
        'mason make bloc',
        'mason',
        [
          'make',
          'bloc',
          '--feature_name',
          'adversarial_feature',
          '--on-conflict',
          'overwrite',
        ],
        workingDirectory: tempDir.path);

    print('[Step 4] Checking initial format and verify --fast...');
    final initialFast = await _run(
        'initial verify --fast',
        'dart',
        [
          'scripts/agent/verify.dart',
          '--fast',
        ],
        workingDirectory: tempDir.path);
    check('Initial scaffold passes verify --fast', initialFast.exitCode == 0);
    final fastEvidence = _readEvidence(initialFast.stdout.toString());
    check(
        'Fast gate reports skipped tests honestly and proves lint execution',
        fastEvidence['outcome'] == 'PARTIAL' &&
            _stepStatus(fastEvidence, 'Tests') == 'SKIP' &&
            _stepStatus(fastEvidence, 'Golden-rule lint canary') == 'PASS');

    // Validate the actual generated Git pin, not just the workspace override.
    // The probe is valid Dart; only the new architecture rule should reject it.
    final pin = RegExp(r'ref:\s*([a-f0-9]{40})').firstMatch(optionsContent);
    if (pin == null) {
      throw StateError('Generated plugin pin must be immutable.');
    }
    print('Testing generated analyzer plugin pin: ${pin.group(1)}');
    final localOptions = generatedOptions.readAsStringSync();
    final boundaryProbe = File(p.join(tempDir.path,
        'lib/features/adversarial_feature/boundary_probe_page.dart'));
    try {
      generatedOptions.writeAsStringSync(optionsContent);
      final cleanPin = await _run(
          'analyze valid feature with generated Git pin',
          'flutter',
          ['analyze', '--fatal-infos'],
          workingDirectory: tempDir.path,
          failOnError: false);
      check('Generated Git pin accepts valid feature', cleanPin.exitCode == 0,
          '${cleanPin.stdout}\n${cleanPin.stderr}');
      boundaryProbe
          .writeAsStringSync("import 'repo/adversarial_feature_repo.dart';\n"
              'Object boundaryProbe() => AdversarialFeatureRepo();\n');
      final rejected = await _run(
          'analyze forbidden UI-to-repository edge with generated Git pin',
          'flutter',
          ['analyze', '--fatal-infos'],
          workingDirectory: tempDir.path,
          failOnError: false);
      final output = '${rejected.stdout}\n${rejected.stderr}';
      check(
          'Generated Git pin rejects the forbidden import at its source line',
          rejected.exitCode != 0 &&
              output.split('\n').any((line) =>
                  line.contains('boundary_probe_page.dart') &&
                  line.contains('feature_layer_boundaries')),
          output.trim());
    } finally {
      if (boundaryProbe.existsSync()) boundaryProbe.deleteSync();
      generatedOptions.writeAsStringSync(localOptions);
    }

    // ── ADVERSARIAL CHECK 1: Cursor Rules Portability ───────────
    print(
        '\n[Adversarial 1] Checking Cursor path-scoped rules in generated app...');
    const cursorRules = ['bloc.mdc', 'endpoints.mdc', 'ui.mdc', 'testing.mdc'];
    for (final rule in cursorRules) {
      final f = File(p.join(tempDir.path, '.cursor/rules', rule));
      check('App has .cursor/rules/$rule',
          f.existsSync() && f.readAsStringSync().contains('globs:'));
    }

    // ── ADVERSARIAL CHECK 2: Verify --fast Catches Compile Error ────
    print(
        '\n[Adversarial 2] Testing verify.dart --fast catches compile error...');
    final pageFile = File(p.join(tempDir.path,
        'lib/features/adversarial_feature/adversarial_feature_page.dart'));
    final originalPage = pageFile.readAsStringSync();

    // Inject compile violation: type mismatch
    final violatedPage = originalPage.replaceFirst(
      'super.dispose();',
      'int invalidType = "this is not an int";\n    super.dispose();',
    );
    if (violatedPage == originalPage) {
      throw StateError('Failed to inject compile error into page!');
    }
    pageFile.writeAsStringSync(violatedPage);

    final fastFail = await _run('verify --fast on compile error', 'dart',
        ['scripts/agent/verify.dart', '--fast'],
        workingDirectory: tempDir.path, failOnError: false);
    check('verify --fast catches compile error (exitCode != 0)',
        fastFail.exitCode != 0);
    check('Verifier never rewrites unformatted or failing source',
        pageFile.readAsStringSync() == violatedPage);
    final failureEvidence = _readEvidence(fastFail.stdout.toString());
    check(
        'Failed gate reports downstream tests skipped instead of passed',
        failureEvidence['outcome'] == 'FAIL' &&
            _stepStatus(failureEvidence, 'Tests') == 'SKIP');
    pageFile.writeAsStringSync(originalPage);

    // ── ADVERSARIAL CHECK 2b: Golden-Rule Lint Violation ─────────
    print(
        '\n[Adversarial 2b] Testing verify.dart --fast catches golden-rule lint (setState)...');
    final lintViolatedPage = originalPage.replaceFirst(
      'super.dispose();',
      'setState(() {});\n    super.dispose();',
    );
    if (lintViolatedPage == originalPage) {
      throw StateError('Failed to inject setState violation into page!');
    }
    pageFile.writeAsStringSync(lintViolatedPage);
    final lintFail = await _run('verify --fast on setState violation', 'dart',
        ['scripts/agent/verify.dart', '--fast'],
        workingDirectory: tempDir.path, failOnError: false);
    final lintOut = '${lintFail.stdout}\n${lintFail.stderr}';
    check(
      'verify --fast catches no_setstate_in_widget lint',
      lintFail.exitCode != 0 && lintOut.contains('no_setstate_in_widget'),
      lintOut.trim(),
    );
    final lintEvidence = _readEvidence(lintFail.stdout.toString());
    check(
      'Dart CLI refuses an ordinary lint even when the canary is detected',
      lintEvidence['outcome'] == 'FAIL' &&
          _stepStatus(lintEvidence, 'Golden-rule lint canary') == 'FAIL' &&
          _stepStatus(lintEvidence, 'Analyzer') == 'SKIP' &&
          lintOut.contains('probe detected: true') &&
          lintOut.contains(
              'no_setstate_in_widget in adversarial_feature_page.dart:'),
      lintOut.trim(),
    );
    pageFile.writeAsStringSync(originalPage);

    // ── ADVERSARIAL CHECK 2c: ARB Localization Parity Check ─────
    print(
        '\n[Adversarial 2c] Testing verify.dart --fast catches missing Hindi ARB key...');
    final enArb = File(p.join(tempDir.path, 'lib/l10n/app_en.arb'));
    if (enArb.existsSync()) {
      final originalEn = enArb.readAsStringSync();
      final modifiedEn = originalEn.replaceFirst(
        RegExp(r'\}\s*$'),
        ',\n  "__parity_test_key": "Test"\n}\n',
      );
      enArb.writeAsStringSync(modifiedEn);
      final arbFail = await _run('verify --fast on missing ARB key', 'dart',
          ['scripts/agent/verify.dart', '--fast'],
          workingDirectory: tempDir.path, failOnError: false);
      final arbOut = '${arbFail.stdout}\n${arbFail.stderr}';
      check(
        'verify --fast catches missing key in app_hi.arb',
        arbFail.exitCode != 0 && arbOut.contains('__parity_test_key'),
        arbOut.trim(),
      );
      enArb.writeAsStringSync(originalEn);
    }

    // ── ADVERSARIAL CHECK 3: Compact Error & Framework Stack Trace Pruning
    print('\n[Adversarial 3] Testing Compact Failure output on test crash...');
    final testFile = File(p.join(tempDir.path,
        'test/features/adversarial_feature/bloc/adversarial_feature_bloc_test.dart'));
    final originalTest = testFile.readAsStringSync();

    // Inject a failing expectation
    final brokenTest = originalTest.replaceFirst(
      "test('starts in InitialResponse', () {",
      "test('starts in InitialResponse', () {\n    expect(1, equals(2), reason: 'Injected failure');",
    );
    if (brokenTest == originalTest) {
      throw StateError('Failed to inject test failure into test!');
    }
    testFile.writeAsStringSync(brokenTest);
    await Process.run(Platform.executable, ['format', testFile.path],
        runInShell: true);

    final verifyFail = await _run(
        'verify on failing test',
        'dart',
        [
          'scripts/agent/verify.dart',
        ],
        workingDirectory: tempDir.path,
        failOnError: false);

    final verifyOut = '${verifyFail.stdout}\n${verifyFail.stderr}';
    check('verify fails on broken test', verifyFail.exitCode != 0,
        verifyOut.trim());
    check(
      'verify output prunes Flutter framework stack traces (no flutter/src/)',
      !verifyOut.contains('package:flutter/src/') &&
          !verifyOut.contains('package:test_api/'),
      verifyOut.trim(),
    );
    check(
      'verify output retains actionable test failure summary and location',
      verifyOut.contains('Test failure summary:') &&
          verifyOut.contains('Expected:') &&
          verifyOut.contains('adversarial_feature_bloc_test.dart'),
      verifyOut.trim(),
    );
    final hookStderr = File(p.join(tempDir.path,
        '.dart_tool/hooks_runner/objective_c/8e04c28b44/stderr.txt'));
    if (hookStderr.existsSync()) {
      print('HOOK STDERR:\n${hookStderr.readAsStringSync()}');
    }

    // Revert test
    testFile.writeAsStringSync(originalTest);

    // ── ADVERSARIAL CHECK 4: Full Pre-Commit Quality Gate ───────
    print(
        '\n[Adversarial 4] Running full scripts/agent/verify.dart quality gate...');
    final fullVerify = await _run(
        'full verify.dart',
        'dart',
        [
          'scripts/agent/verify.dart',
        ],
        workingDirectory: tempDir.path,
        failOnError: false);
    final fullOut = '${fullVerify.stdout}\n${fullVerify.stderr}';
    check('Full verify.dart passes on app after all adversarial operations',
        fullVerify.exitCode == 0, fullOut.trim());

    final fullEvidence = _readEvidence(fullVerify.stdout.toString());
    check(
        'Full verifier executes tests and proves lint execution',
        _stepStatus(fullEvidence, 'Tests') == 'PASS' &&
            _stepStatus(fullEvidence, 'Golden-rule lint canary') == 'PASS');
    check('Linked worktree rejects tracked .env without exposing its value',
        await _verifyTrackedEnvInLinkedWorktree(tempDir));

    await runSeededFeatureEval(
        tempDir,
        (executable, args) => _run(
            'Seeded feature evaluation', executable, args,
            workingDirectory: tempDir.path, failOnError: false));

    print('\n===========================================================');
    if (failures.isEmpty) {
      print('\x1B[32mALL ADVERSARIAL LIVE TESTS PASSED (100% SUCCESS)\x1B[0m');
      print('===========================================================');
    } else {
      print('\x1B[31m${failures.length} ADVERSARIAL TEST(S) FAILED:\x1B[0m');
      for (final f in failures) {
        print('  - $f');
      }
      print('===========================================================');
      exitCode = 1;
    }
  } on _AdversarialFailure catch (e) {
    stderr.writeln('Adversarial test aborted: $e');
    exitCode = 1;
  } finally {
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  }
}
