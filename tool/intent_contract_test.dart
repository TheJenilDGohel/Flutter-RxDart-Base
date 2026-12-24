import 'dart:convert';
import 'dart:io';

import '../bricks/harness/__brick__/scripts/agent/intent.dart' as intent;

void main(List<String> args) {
  final withFlutter = args.contains('--flutter');
  final script =
      File('bricks/harness/__brick__/scripts/agent/intent.dart').absolute.path;
  final temp = Directory.systemTemp.createTempSync('intent-contract-');
  var count = 0;

  void check(bool condition, String label) {
    if (!condition) throw StateError('FAIL: $label');
    count++;
    print('PASS: $label');
  }

  ProcessResult git(List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: temp.path);
    if (result.exitCode != 0) throw StateError(result.stderr.toString());
    return result;
  }

  void write(String name, String text) {
    File('${temp.path}/$name')
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }

  const contract = 'specs/change.intent.json';
  const testPath = 'test/acceptance_test.dart';
  const implementation = 'lib/feature.dart';
  const acceptedName = 'approved feature returns 2';
  const initial = 'int get value => 1;\n';
  const correct = 'int get value => 2;\n';
  const wrong = 'int get value => 3;\n';

  String commitBaseline() {
    git(['add', '.']);
    git(['commit', '-m', 'Approve fixture scope and acceptance']);
    return (git(['rev-parse', 'HEAD']).stdout as String).trim();
  }

  ProcessResult gate(String base, {bool scopeOnly = true}) => Process.runSync(
      Platform.executable,
      [
        script,
        '--base',
        base,
        '--contract',
        contract,
        if (scopeOnly) '--scope-only',
      ],
      workingDirectory: temp.path);
  bool okay(ProcessResult result, String label) {
    if (result.exitCode != 0) {
      throw StateError('$label: ${result.stdout}\n${result.stderr}');
    }
    return true;
  }

  bool rejected(ProcessResult result, String message) =>
      result.exitCode != 0 && result.stderr.toString().contains(message);

  try {
    git(['init']);
    git(['config', 'user.name', 'Intent fixture']);
    git(['config', 'user.email', 'intent@example.invalid']);
    write(
      '.gitignore',
      '.dart_tool/\nbuild/\n.flutter-plugins-dependencies\n'
          'pubspec.lock\n',
    );
    write(
      'pubspec.yaml',
      'name: intent_fixture\nenvironment:\n'
          '  sdk: ">=3.3.0 <4.0.0"\ndev_dependencies:\n'
          '  flutter_test:\n    sdk: flutter\n',
    );
    write(implementation, initial);
    write('lib/forbidden.dart', 'const protected = 1;\n');
    write(testPath, '''
import 'package:flutter_test/flutter_test.dart';
import 'package:intent_fixture/feature.dart';
void main() {
  test('$acceptedName', () => expect(value, 2));
}
''');
    write('test/unrelated_test.dart', '''
import 'package:flutter_test/flutter_test.dart';
void main() { test('unrelated still green', () => expect(1, 1)); }
''');
    write(
      contract,
      jsonEncode({
        'version': 1,
        'allow': ['lib/'],
        'deny': ['lib/forbidden.dart'],
        'acceptance': [
          {'file': testPath, 'name': acceptedName},
        ],
      }),
    );
    final base = commitBaseline();

    check(
      rejected(gate('HEAD'), 'exact approved Git commit SHA'),
      'reject mutable revision',
    );
    check(
      rejected(gate(base), 'No implementation change'),
      'reject no implementation',
    );
    write(implementation, correct);
    final scoped = gate(base);
    check(
      okay(scoped, 'allowed change') &&
          scoped.stdout.toString().contains('Acceptance SKIPPED'),
      'valid scope reports skipped acceptance visibly',
    );

    write('lib/forbidden.dart', 'const protected = 2;\n');
    check(rejected(gate(base), 'lib/forbidden.dart'), 'deny overrides allow');
    git(['restore', 'lib/forbidden.dart']);
    write('outside.txt', 'not approved\n');
    check(rejected(gate(base), 'outside.txt'), 'untracked outside scope fails');
    File('${temp.path}/outside.txt').deleteSync();

    git(['mv', 'lib/forbidden.dart', 'lib/renamed.dart']);
    check(rejected(gate(base), 'lib/forbidden.dart'), 'rename checks old path');
    git(['mv', 'lib/renamed.dart', 'lib/forbidden.dart']);

    final originalContract = File('${temp.path}/$contract').readAsStringSync();
    write(contract, originalContract.replaceFirst('lib/forbidden.dart', 'x'));
    git(['add', contract]);
    write(contract, originalContract);
    check(
      rejected(gate(base), contract),
      'staged policy edit cannot be hidden',
    );
    git(['restore', '--staged', contract]);

    final originalTest = File('${temp.path}/$testPath').readAsStringSync();
    write(
      testPath,
      originalTest.replaceFirst('expect(value, 2)', 'expect(1, 1)'),
    );
    check(rejected(gate(base), testPath), 'acceptance cannot be rewritten');
    write(testPath, originalTest);

    final report = [
      {
        'type': 'testStart',
        'test': {'id': 7, 'name': acceptedName},
      },
      {
        'type': 'testDone',
        'testID': 7,
        'result': 'success',
        'hidden': false,
        'skipped': false,
      },
      {'type': 'done', 'success': true},
    ];
    String encoded(List<Map<String, Object?>> rows) =>
        rows.map(jsonEncode).join('\n');
    intent.checkAcceptanceReport(encoded(report), {acceptedName});
    check(true, 'actual JSON report protocol accepts exact successful name');
    void badReport(List<Map<String, Object?>> rows, String label) {
      try {
        intent.checkAcceptanceReport(encoded(rows), {acceptedName});
      } on FormatException {
        check(true, label);
        return;
      }
      throw StateError('FAIL: $label');
    }

    badReport([
      report.first,
      {'type': 'done', 'success': true},
    ], 'green unrelated report lacks approved test');
    badReport([
      report.first,
      {...report[1], 'skipped': true},
      report.last,
    ], 'skipped criterion fails');
    badReport([report.first, report[1]], 'incomplete report fails');
    badReport([
      report.first,
      report[1],
      report[1],
      report.last,
    ], 'duplicate result fails');

    if (withFlutter) {
      write(implementation, wrong);
      final unrelated = Process.runSync(
        'flutter',
        ['test', 'test/unrelated_test.dart'],
        workingDirectory: temp.path,
        runInShell: Platform.isWindows,
      );
      check(
        okay(unrelated, 'unrelated green'),
        'wrong implementation still passes unrelated Flutter test',
      );
      check(
        rejected(gate(base, scopeOnly: false), 'Acceptance file failed'),
        'wrong implementation fails executable acceptance',
      );
      write(implementation, correct);
      final accepted = gate(base, scopeOnly: false);
      check(
        okay(accepted, 'actual Flutter acceptance') &&
            accepted.stdout.toString().contains('Intent gate PASS'),
        'correct implementation passes real Flutter acceptance',
      );
    } else {
      print('Actual Flutter execution not requested; use --flutter in CI.');
    }
    print('$count intent fixture checks passed.');
  } finally {
    temp.deleteSync(recursive: true);
  }
}
