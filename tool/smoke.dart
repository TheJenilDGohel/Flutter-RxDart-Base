import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'harness_recipes.dart';

final _gitPluginPattern = RegExp(
  r'plugins:\s+redux_rxdart_lints:\s+git:\s+url:\s+https://github\.com/[\w.-]+/Flutter-RxDart-Base\.git\s+path:\s+packages/redux_rxdart_lints\s+ref:\s+\w+',
);

bool _useFvm() {
  if (Platform.environment['CI'] == 'true' ||
      Platform.environment['GITHUB_ACTIONS'] == 'true') {
    return false;
  }
  if (!Directory('.fvm').existsSync() && !File('.fvmrc').existsSync()) {
    return false;
  }
  final check = Process.runSync(
    Platform.isWindows ? 'where' : 'which',
    ['fvm'],
    runInShell: true,
  );
  return check.exitCode == 0;
}

class _SmokeFailure implements Exception {
  _SmokeFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Runs a command and throws [_SmokeFailure] (never `exit`) on an unexpected
/// non-zero exit, so the `finally` cleanup in [main] always runs.
Future<ProcessResult> _run(
  String description,
  String executable,
  List<String> args, {
  String? workingDirectory,
  Duration timeout = const Duration(minutes: 15),
  bool failOnError = true,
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
    exe = executable;
    cmdArgs = args;
  }
  final result = await Process.run(
    exe,
    cmdArgs,
    workingDirectory: workingDirectory,
    runInShell: true,
  ).timeout(timeout, onTimeout: () {
    throw _SmokeFailure('$description timed out after $timeout');
  });
  if (failOnError && result.exitCode != 0) {
    throw _SmokeFailure(
        '$description failed (exit ${result.exitCode}).\n${result.stdout}\n${result.stderr}');
  }
  return result;
}

String? _evidenceStatus(String output, String name) {
  const prefix = 'VERIFY_EVIDENCE_JSON=';
  final records =
      output.split('\n').where((line) => line.startsWith(prefix)).toList();
  if (records.length != 1) return null;
  final decoded = jsonDecode(records.single.substring(prefix.length));
  if (decoded is! Map<String, Object?>) return null;
  final steps = decoded['steps'];
  if (steps is! List<Object?>) return null;
  for (final step in steps) {
    if (step is Map<String, Object?> && step['step'] == name) {
      return step['status'] as String?;
    }
  }
  return null;
}

/// `--build apk` / `--build ios` also builds the generated app (CI runs them
/// on Linux and macOS); a build proves the platform projects, plugins and
/// Gradle/Xcode setup the template brings, which analyze and test do not.
Future<void> main(List<String> args) async {
  final buildIndex = args.indexOf('--build');
  final build = buildIndex >= 0 && buildIndex + 1 < args.length
      ? args[buildIndex + 1]
      : null;
  print('--- Starting cross-platform smoke test ---');
  if (_useFvm()) {
    print('FVM detected — using `fvm dart` / `fvm flutter` for testing.');
  }

  final rootDir = Directory.current.path;
  final tempDir = Directory(p.join(rootDir, 'temp_smoke_test'));

  try {
    await _run('Activating mason_cli', 'dart',
        ['pub', 'global', 'activate', 'mason_cli']);
    await _run('Resolving workspace bricks via mason get', 'mason', ['get']);

    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }

    await _run(
        'Creating fresh Flutter app', 'flutter', ['create', 'temp_smoke_test']);

    if (_useFvm() && File(p.join(rootDir, '.fvmrc')).existsSync()) {
      File(p.join(tempDir.path, '.fvmrc')).writeAsStringSync(
        File(p.join(rootDir, '.fvmrc')).readAsStringSync(),
      );
    }

    await _run('Running mason make project', 'mason', [
      'make',
      'project',
      '--project_name',
      'temp_smoke_test',
      '--android_package_name',
      'com.example.temp_smoke_test',
      '--ios_bundle_id',
      'com.example.temp_smoke_test',
      '--include_harness',
      'true',
      '--include_secure_storage',
      'true',
      '--on-conflict',
      'overwrite',
      '-o',
      'temp_smoke_test'
    ]);

    // Point the generated app's analysis_options.yaml at the local lints
    // package with an absolute path so the branch under test is validated
    // (a git ref: main would fetch the old version before merge).
    final generatedOptions =
        File(p.join(tempDir.path, 'analysis_options.yaml'));
    if (!generatedOptions.existsSync()) {
      throw _SmokeFailure('Generated analysis_options.yaml not found.');
    }
    final optionsContent = generatedOptions.readAsStringSync();
    final localPackagePath =
        p.join(rootDir, 'packages', 'redux_rxdart_lints').replaceAll(r'\', '/');
    if (!_gitPluginPattern.hasMatch(optionsContent)) {
      throw _SmokeFailure(
        'Could not find the redux_rxdart_lints git plugin in generated '
        'analysis_options.yaml; the smoke test would otherwise validate '
        'GitHub main instead of this checkout.',
      );
    }
    final localPluginYaml =
        'plugins:\n  redux_rxdart_lints:\n    path: $localPackagePath';
    generatedOptions.writeAsStringSync(
      optionsContent.replaceFirst(_gitPluginPattern, localPluginYaml),
    );

    // Same for adaptive_units: the template pins a release tag; test this
    // checkout's package so the template and the package move together.
    final generatedPubspec = File(p.join(tempDir.path, 'pubspec.yaml'));
    final pubspecText = generatedPubspec.readAsStringSync();
    if (!pubspecText.contains(RegExp(r'^  adaptive_units:', multiLine: true))) {
      throw _SmokeFailure(
          'Generated pubspec.yaml does not depend on adaptive_units.');
    }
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

    await _run(
      'Running mason make bloc',
      'mason',
      [
        'make',
        'bloc',
        '--feature_name',
        'dummy_feature',
        '--on-conflict',
        'overwrite',
      ],
      workingDirectory: tempDir.path,
    );

    await _run('Checking generated code is formatted', 'dart',
        ['format', '--set-exit-if-changed', '.'],
        workingDirectory: tempDir.path);

    // The harness skills' code must keep compiling, passing the lints and
    // behaving as documented: analyze (which runs the analyzer plugin) and test
    // below cover it.
    print('Pasting the harness BLoC recipes into the app...');
    pasteRecipes(tempDir.path, 'temp_smoke_test');
    await _run('Formatting pasted recipes', 'dart', ['format', '.'],
        workingDirectory: tempDir.path);
    await _run(
        'Generating localizations for the recipes', 'flutter', ['gen-l10n'],
        workingDirectory: tempDir.path);
    await _run(
        'Running flutter analyze', 'flutter', ['analyze', '--fatal-infos'],
        workingDirectory: tempDir.path);
    final testRes = await _run(
        'Running flutter test',
        'flutter',
        [
          'test',
          '--reporter',
          'expanded',
        ],
        workingDirectory: tempDir.path);
    final testLines = (testRes.stdout as String).trim().split('\n');
    print('  ${testLines.last.trim()}');

    final verified = await _run(
        'Running harness verify.dart', 'dart', ['scripts/agent/verify.dart'],
        workingDirectory: tempDir.path);
    final verifyOutput = verified.stdout.toString();
    if (_evidenceStatus(verifyOutput, 'Golden-rule lint canary') != 'PASS' ||
        _evidenceStatus(verifyOutput, 'Analyzer') != 'PASS' ||
        _evidenceStatus(verifyOutput, 'Tests') != 'PASS') {
      throw _SmokeFailure('Verifier did not execute all expected checks.');
    }
    print('  Verified real lint canary, Flutter analyzer and tests.');

    if (build == null) {
      // Every supported SDK must reject a real source violation, not merely
      // detect the verifier's intentionally invalid probe.
      final page = File(p.join(
          tempDir.path, 'lib/features/dummy_feature/dummy_feature_page.dart'));
      final original = page.readAsStringSync();
      final modified = original.replaceFirst(
          'super.dispose();', 'setState(() {});\n    super.dispose();');
      if (original == modified) {
        throw _SmokeFailure('Could not inject ordinary lint violation.');
      }
      try {
        page.writeAsStringSync(modified);
        final rejected = await _run(
            'Rejecting ordinary source with the Dart CLI canary',
            'dart',
            ['scripts/agent/verify.dart', '--fast'],
            workingDirectory: tempDir.path,
            failOnError: false);
        final output = rejected.stdout.toString();
        if (rejected.exitCode == 0 ||
            _evidenceStatus(output, 'Golden-rule lint canary') != 'FAIL' ||
            !output.contains('probe detected: true') ||
            !output.contains(
                'no_setstate_in_widget in dummy_feature_page.dart:')) {
          throw _SmokeFailure(
              'Verifier failed to reject ordinary lint with evidence:\n$output');
        }
        print(
            '  Ordinary source lint correctly refused despite its live probe.');
      } finally {
        page.writeAsStringSync(original);
      }
    }

    if (build == 'apk') {
      await _run('Building a debug APK', 'flutter', ['build', 'apk', '--debug'],
          workingDirectory: tempDir.path, timeout: const Duration(minutes: 30));
    } else if (build == 'ios') {
      await _run('Building for the iOS simulator', 'flutter',
          ['build', 'ios', '--simulator', '--debug'],
          workingDirectory: tempDir.path, timeout: const Duration(minutes: 30));
    } else if (build != null) {
      throw _SmokeFailure('Unknown --build target "$build" (apk or ios).');
    }

    print('--- Smoke test completed successfully! ---');
  } on _SmokeFailure catch (e) {
    stderr.writeln('Smoke test failed: $e');
    exitCode = 1;
  } finally {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  }
}
