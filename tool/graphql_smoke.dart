import 'dart:io';

Future<void> main(List<String> args) async {
  final buildIndex = args.indexOf('--build');
  final build = buildIndex >= 0 && buildIndex + 1 < args.length
      ? args[buildIndex + 1]
      : null;
  final secure = !args.contains('--memory-only');
  if (build != null && !['apk', 'ios', 'web'].contains(build)) {
    stderr.writeln('Unknown build target: $build');
    exit(64);
  }

  final root = Directory.current.absolute.path;
  final temp = Directory.systemTemp.createTempSync('standalone_graphql_');
  // An actual newly created empty output directory; no other generator.
  final app = Directory('${temp.path}${Platform.pathSeparator}graphql_smoke')
    ..createSync();
  try {
    await _run('dart', ['pub', 'global', 'activate', 'mason_cli'], root);
    await _run(
        'mason',
        [
          'add',
          '-g',
          'graphql',
          '--path',
          '$root${Platform.pathSeparator}bricks${Platform.pathSeparator}graphql'
        ],
        root);
    final generationArgs = [
      'make',
      'graphql',
      '--project_name',
      'graphql_smoke',
      '--android_package_name',
      'com.example.graphqlbase',
      '--ios_bundle_id',
      'com.example.graphqlbase',
      '--include_secure_storage',
      '$secure',
      '--on-conflict',
      'overwrite',
    ];
    if (app.listSync().isNotEmpty) throw StateError('Target not empty');
    await _run('mason', generationArgs, app.path);

    // A non-empty app must be refused before any platform files or templates
    // are written; the original file is left intact even with overwrite.
    final occupied = Directory('${temp.path}/occupied')..createSync();
    final sentinel = File('${occupied.path}/untouched.txt')
      ..writeAsStringSync('Existing user data');
    final rejected = await Process.run('mason', generationArgs,
        workingDirectory: occupied.path, runInShell: true);
    if (rejected.exitCode == 0 ||
        !'${rejected.stdout} ${rejected.stderr}'
            .contains('requires an empty output directory') ||
        occupied.listSync().length != 1 ||
        sentinel.readAsStringSync() != 'Existing user data') {
      throw StateError('Existing-directory safety guard did not pass.');
    }
    stdout.writeln('Standalone generator refused occupied output safely.');

    for (final path in [
      'android',
      'ios',
      'web',
      'lib/main.dart',
      'lib/app/showcase_home_page.dart',
      'lib/networking/graphql_client.dart',
      'lib/features/auth/repo/auth_repo.dart',
      'lib/features/graphql_example/repo/example_repo.dart',
      'lib/redux/app_store.dart',
      'schema.graphql',
      'scripts/agent/verify.dart',
    ]) {
      if (!FileSystemEntity.isFileSync('${app.path}/$path') &&
          !FileSystemEntity.isDirectorySync('${app.path}/$path')) {
        throw StateError('Missing standalone output: $path');
      }
    }

    final forbidden = [
      'lib/features/showcase/showcase_home_page.dart',
      'lib/networking/api_base_helper.dart',
      'lib/networking/api_constants.dart',
      'lib/networking/dio_client.dart',
      'lib/networking/interceptors',
      'lib/networking/api_exceptions.dart',
      'lib/networking/api_response.dart',
    ];
    for (final path in forbidden) {
      if (FileSystemEntity.typeSync('${app.path}/$path') !=
          FileSystemEntityType.notFound) {
        throw StateError('Unexpected standalone output: $path');
      }
    }
    final manifest =
        File('${app.path}/android/app/src/main/AndroidManifest.xml')
            .readAsStringSync();
    if (!manifest.contains('android.permission.INTERNET')) {
      throw StateError(
          'GraphQL Android release manifest lacks internet permission.');
    }
    final gradle =
        File('${app.path}/android/app/build.gradle.kts').readAsStringSync();
    final ios = File('${app.path}/ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    if (!gradle.contains('namespace = "com.example.graphqlbase"') ||
        !gradle.contains('applicationId = "com.example.graphqlbase"') ||
        !ios.contains('PRODUCT_BUNDLE_IDENTIFIER = com.example.graphqlbase;') ||
        !ios.contains(
            'PRODUCT_BUNDLE_IDENTIFIER = com.example.graphqlbase.RunnerTests;')) {
      throw StateError('Standalone platform identifiers did not match.');
    }
    for (final file in Directory('${app.path}/lib')
        .listSync(recursive: true)
        .whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      if (source.contains('ApiBaseHelper') ||
          source.contains('networking/dio_client.dart') ||
          source.contains('BASE_URL')) {
        throw StateError('Legacy API transport reference: ${file.path}');
      }
    }
    final pubspec = File('${app.path}/pubspec.yaml').readAsStringSync();
    final env = File('${app.path}/.env').readAsStringSync();
    if (pubspec.contains('dio_smart_retry') ||
        env.contains('BASE_URL=') ||
        !env.contains('GRAPHQL_ENDPOINT=')) {
      throw StateError('Wrong networking configuration generated.');
    }

    final options = File('${app.path}/analysis_options.yaml');
    final pattern = RegExp(
      r'plugins:\s+redux_rxdart_lints:\s+git:\s+url:\s+https://github\.com/[\w.-]+/Flutter-RxDart-Base\.git\s+path:\s+packages/redux_rxdart_lints\s+ref:\s+\w+',
    );
    final original = options.readAsStringSync();
    if (!pattern.hasMatch(original)) {
      throw StateError('Architecture analyzer plugin missing.');
    }
    final localPath = '$root/packages/redux_rxdart_lints'.replaceAll(r'\', '/');
    options.writeAsStringSync(original.replaceFirst(
      pattern,
      'plugins:\n  redux_rxdart_lints:\n    path: $localPath',
    ));

    await _run('dart', ['scripts/agent/verify.dart'], app.path);
    if (build == 'apk') {
      await _run('flutter', ['build', 'apk', '--debug'], app.path);
    } else if (build == 'ios') {
      await _run(
          'flutter', ['build', 'ios', '--simulator', '--debug'], app.path);
    } else if (build == 'web') {
      await _run('flutter', ['build', 'web'], app.path);
    }
    stdout.writeln(
        'Standalone GraphQL Base passed (secure storage: $secure, build: ${build ?? "none"}).');
  } catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  } finally {
    temp.deleteSync(recursive: true);
  }
}

Future<void> _run(
    String executable, List<String> args, String directory) async {
  stdout.writeln('> $executable ${args.join(' ')}');
  final process = await Process.start(executable, args,
      workingDirectory: directory,
      runInShell: true,
      mode: ProcessStartMode.inheritStdio);
  final code = await process.exitCode.timeout(const Duration(minutes: 30),
      onTimeout: () {
    process.kill();
    return 124;
  });
  if (code != 0) throw StateError('$executable failed (exit $code)');
}
