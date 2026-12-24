import 'dart:io';

import 'package:mason/mason.dart';

/// Lines merged into the app's existing `.gitignore` (never replaced, so the
/// `flutter create` defaults such as build/ and .dart_tool/ survive).
const _gitignoreLines = [
  '# Environment secrets (keep .env.example committed)',
  '.env',
  '.env.*',
  '!.env.example',
];

Future<void> run(HookContext context) async {
  // Inputs were validated and normalised in pre_gen.
  final androidPackageName = context.vars['android_package_name'] as String;
  final iosBundleId = context.vars['ios_bundle_id'] as String;

  final progress = context.logger.progress('Resolving dependencies');

  Future<bool> step(String label, String exe, List<String> args) async {
    final result = await Process.run(exe, args, runInShell: true);
    if (result.exitCode != 0) {
      progress.fail('$label failed');
      context.logger.err('${result.stdout}\n${result.stderr}');
      context.logger.info(
        'Generated files were kept. Fix the error above and re-run:\n'
        '  $exe ${args.join(' ')}',
      );
      return false;
    }
    return true;
  }

  if (!await step('flutter pub get', 'flutter', ['pub', 'get']) ||
      !await step('flutter gen-l10n', 'flutter', ['gen-l10n'])) {
    exit(1);
  }
  if (Directory('android').existsSync() &&
      !await step('Android package rename', 'dart', [
        'run',
        'change_app_package_name:main',
        androidPackageName,
        '--android',
      ])) {
    exit(1);
  }

  final removeResult = await Process.run(
      'flutter',
      [
        'pub',
        'remove',
        'change_app_package_name',
      ],
      runInShell: true);
  if (removeResult.exitCode != 0) {
    context.logger.warn(
      'Could not remove the one-shot change_app_package_name dev dependency; '
      'remove it from pubspec.yaml manually.',
    );
  }

  if (Directory('ios').existsSync() && !_applyIosBundleId(iosBundleId)) {
    context.logger.warn(
      'ios/Runner.xcodeproj/project.pbxproj not found; set the iOS bundle id '
      '($iosBundleId) in Xcode.',
    );
  }
  if (Directory('android').existsSync()) {
    _enableAndroidNetwork();
  }
  _mergeGitignore();

  progress.complete(
    'Dependencies resolved, localizations generated, '
    'Android ($androidPackageName) and iOS ($iosBundleId) ids applied.',
  );

  // Templates are rendered through mustache, and the formatter's style
  // depends on the app's language version, so format everything generated
  // (including GraphQL agent scripts) with the user's own SDK. Runs last so the
  // harness files are included; the GraphQL quality gate checks it.
  final targets = ['lib', 'test', 'scripts'].where(
    (d) => Directory(d).existsSync(),
  );
  final formatResult = await Process.run(
      'dart',
      [
        'format',
        ...targets,
      ],
      runInShell: true);
  if (formatResult.exitCode != 0) {
    context.logger.warn('dart format failed: ${formatResult.stderr}');
  }

  context.logger.success('\n🎉 Project bootstrap complete!');
  context.logger.info(
    'Configure GRAPHQL_ENDPOINT and follow the GraphQL feature example. No other brick is required.\n',
  );
}

/// Flutter's debug/profile overlays have internet permission, but Android
/// release builds need it in the main app manifest as well.
void _enableAndroidNetwork() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  final content = manifest.readAsStringSync();
  if (content.contains('android.permission.INTERNET')) return;
  final opening = content.indexOf('>', content.indexOf('<manifest'));
  if (opening < 0) throw StateError('Android manifest opening tag missing');
  manifest.writeAsStringSync(
    '${content.substring(0, opening + 1)}\n'
    '    <uses-permission android:name="android.permission.INTERNET" />'
    '${content.substring(opening + 1)}',
  );
}

void _mergeGitignore() {
  final file = File('.gitignore');
  final existing = file.existsSync() ? file.readAsStringSync() : '';
  final present = existing.split('\n').map((l) => l.trim()).toSet();
  final missing = _gitignoreLines.where((l) => !present.contains(l)).toList();
  if (missing.isEmpty) return;
  final prefix = existing.isEmpty || existing.endsWith('\n') ? '' : '\n';
  file.writeAsStringSync('$existing$prefix\n${missing.join('\n')}\n');
}

/// Sets the Runner bundle id and keeps the `.RunnerTests` suffix on the
/// test target, so the two targets never share an identifier.
bool _applyIosBundleId(String bundleId) {
  final file = File('ios/Runner.xcodeproj/project.pbxproj');
  if (!file.existsSync()) return false;
  final updated = file.readAsStringSync().replaceAllMapped(
        RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = [^;]*?(\.RunnerTests)?;'),
        (m) => 'PRODUCT_BUNDLE_IDENTIFIER = $bundleId${m.group(1) ?? ''};',
      );
  file.writeAsStringSync(updated);
  return true;
}
