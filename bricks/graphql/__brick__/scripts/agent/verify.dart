import 'dart:io';

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('Run from the Flutter project root.');
    exit(1);
  }
  if (!File('.env').existsSync()) {
    File('.env.example').copySync('.env');
  }
  final commands = <List<String>>[
    ['flutter', 'pub', 'get'],
    ['flutter', 'gen-l10n'],
    ['dart', 'format', '--set-exit-if-changed', 'lib', 'test', 'scripts'],
    ['flutter', 'analyze', '--fatal-infos'],
    ['flutter', 'test'],
  ];
  for (final command in commands) {
    stdout.writeln('> ${command.join(' ')}');
    final process = await Process.start(command.first, command.skip(1).toList(),
        runInShell: true, mode: ProcessStartMode.inheritStdio);
    final code = await process.exitCode;
    if (code != 0) exit(code);
  }
  stdout.writeln('GraphQL Base verification passed.');
}
