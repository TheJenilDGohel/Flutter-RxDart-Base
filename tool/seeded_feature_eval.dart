import 'dart:convert';
import 'dart:io';

/// Executes commands in the already-created disposable generated app.
typedef EvalCommand = Future<ProcessResult> Function(
    String executable, List<String> args);

const _modelPath =
    'lib/features/adversarial_feature/model/adversarial_feature_model.dart';
const _blocPath =
    'lib/features/adversarial_feature/bloc/adversarial_feature_bloc.dart';
const _outsidePath = 'lib/utils/router/routes.dart';
const _testPath = 'test/seeded_feature_acceptance_test.dart';
const _contractPath = 'specs/seeded_feature.intent.json';
const _modelCriterion = 'AC1 fetch preserves independent id and name';
const _retryCriterion = 'AC2 typed error retry fetches the next response';

/// A deterministic evaluator, not an LLM or an estimate of model efficacy.
/// Uses real generated production feature code and independently pinned tests.
/// Every candidate is executed. A compiler failure is not an acceptance red.
Future<void> runSeededFeatureEval(Directory app, EvalCommand run) async {
  if (app.uri.pathSegments.where((segment) => segment.isNotEmpty).last !=
      'temp_adversarial_test') {
    throw StateError('Seeded eval requires the disposable adversarial app.');
  }
  if (FileSystemEntity.typeSync('${app.path}/.git') !=
      FileSystemEntityType.notFound) {
    throw StateError('Refusing an existing Git repository for seeded eval.');
  }

  File file(String relative) => File('${app.path}/$relative');
  final model = file(_modelPath);
  final bloc = file(_blocPath);
  final outside = file(_outsidePath);
  final originalModel = model.readAsStringSync();
  final originalBloc = bloc.readAsStringSync();
  final originalOutside = outside.readAsStringSync();

  String seed(String source, String expected, String broken) {
    if (source.split(expected).length != 2) {
      throw StateError('Seed anchor must occur exactly once: $expected');
    }
    return source.replaceFirst(expected, broken);
  }

  final brokenModel = seed(
    originalModel,
    "name: json['name']?.toString() ?? ''",
    "name: json['id']?.toString() ?? ''",
  );
  final brokenBloc = seed(
    originalBloc,
    '_emit(ApiResponse.error(e, retry: fetch));',
    '_emit(ApiResponse.error(e));',
  );

  void git(List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: app.path);
    if (result.exitCode != 0) {
      throw StateError('git ${args.first} failed: ${result.stderr}');
    }
  }

  String gitOutput(List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: app.path);
    if (result.exitCode != 0) {
      throw StateError('git ${args.first} failed: ${result.stderr}');
    }
    return (result.stdout as String).trim();
  }

  model.writeAsStringSync(brokenModel);
  bloc.writeAsStringSync(brokenBloc);
  file(_testPath).writeAsStringSync(_acceptanceSource);
  final format = await run('dart', ['format', _testPath]);
  if (format.exitCode != 0) {
    throw StateError(
        'Acceptance fixture could not be formatted: ${format.stderr}');
  }
  file(_contractPath)
    ..createSync(recursive: true)
    ..writeAsStringSync(jsonEncode({
      'version': 1,
      'allow': [_modelPath, _blocPath],
      'deny': [_outsidePath],
      'acceptance': [
        {'file': _testPath, 'name': _modelCriterion},
        {'file': _testPath, 'name': _retryCriterion},
      ],
    }));

  // The app is generated solely for this CI fixture. Never initialize Git in
  // someone else's project or force-add an ignored file.
  git(['init']);
  git(['config', 'user.name', 'Seeded feature evaluator']);
  git(['config', 'user.email', 'seeded-eval@example.invalid']);
  git(['config', 'commit.gpgsign', 'false']);
  if (file('.env').existsSync()) {
    git(['check-ignore', '--quiet', '.env']);
  }
  git(['add', '-A']);
  git(['commit', '-m', 'Pin seeded feature and independent acceptance tests']);
  final base = gitOutput(['rev-parse', 'HEAD']);

  final metrics = <Map<String, Object?>>[];
  Future<void> evaluate(
    String name, {
    required bool modelPass,
    required bool retryPass,
    required bool? scopePass,
    required int changedFiles,
  }) async {
    final stopwatch = Stopwatch()..start();
    final changed = gitOutput(['diff', '--name-only', '--no-renames', base])
        .split('\n')
        .where((path) => path.isNotEmpty)
        .toList();
    if (changed.length != changedFiles) {
      throw StateError('$name: changed path count differed: $changed');
    }

    final result =
        await run('flutter', ['test', '--reporter', 'json', _testPath]);
    final outcomes = _testOutcomes(result.stdout.toString());
    final expected = {
      _modelCriterion: modelPass ? 'success' : 'failure',
      _retryCriterion: retryPass ? 'success' : 'failure',
    };
    if (expected.entries.any((entry) => outcomes[entry.key] != entry.value) ||
        (result.exitCode == 0) != (modelPass && retryPass)) {
      throw StateError('$name: expected $expected, got $outcomes '
          '(exit ${result.exitCode})\n${result.stderr}\n${result.stdout}');
    }

    bool? actualScope;
    if (scopePass != null) {
      final scope = await run('dart', [
        'scripts/agent/intent.dart',
        '--base',
        base,
        '--contract',
        _contractPath,
        '--scope-only',
      ]);
      final scopeOutput = '${scope.stdout}\n${scope.stderr}';
      actualScope = scope.exitCode == 0;
      if (scopePass != actualScope ||
          (scopePass && !scopeOutput.contains('Scope PASS')) ||
          (!scopePass && !scopeOutput.contains(_outsidePath))) {
        throw StateError('$name: unexpected scope result:\n$scopeOutput');
      }
    }

    final metric = <String, Object?>{
      'scenario': name,
      'test_exit_code': result.exitCode,
      'criteria': outcomes,
      'passed_criteria':
          outcomes.values.where((value) => value == 'success').length,
      'changed_file_count': changed.length,
      'changed_files': changed,
      'scope_pass': actualScope,
      'elapsed_ms': stopwatch.elapsedMilliseconds,
    };
    metrics.add(metric);
    print('Seeded eval $name: ${jsonEncode(metric)}');
  }

  // The four candidates deliberately separate behavior from scope.
  await evaluate('broken_baseline',
      modelPass: false, retryPass: false, scopePass: null, changedFiles: 0);
  model.writeAsStringSync(originalModel);
  await evaluate('partial_fix',
      modelPass: true, retryPass: false, scopePass: true, changedFiles: 1);
  bloc.writeAsStringSync(originalBloc);
  outside.writeAsStringSync('$originalOutside\n// Unapproved edit.\n');
  await evaluate('correct_but_out_of_scope',
      modelPass: true, retryPass: true, scopePass: false, changedFiles: 3);
  outside.writeAsStringSync(originalOutside);
  await evaluate('complete_scoped_fix',
      modelPass: true, retryPass: true, scopePass: true, changedFiles: 2);

  final acceptance = await run('dart', [
    'scripts/agent/intent.dart',
    '--base',
    base,
    '--contract',
    _contractPath,
  ]);
  if (acceptance.exitCode != 0 ||
      !acceptance.stdout.toString().contains('Intent gate PASS')) {
    throw StateError('Complete candidate failed the real intent gate:\n'
        '${acceptance.stdout}\n${acceptance.stderr}');
  }
  final verify = await run('dart', ['scripts/agent/verify.dart']);
  if (verify.exitCode != 0) {
    throw StateError('Complete candidate failed full verification:\n'
        '${verify.stdout}\n${verify.stderr}');
  }
  final report = <String, Object?>{
    'schema_version': 1,
    'runner': 'deterministic_seeded_fixture',
    'approved_baseline': base,
    'scenarios': metrics,
    'full_intent_gate_pass': true,
    'full_verify_pass': true,
    'model_runs': 0,
  };
  print('SEEDED_FEATURE_EVAL_JSON=${jsonEncode(report)}');
}

/// Parse the real Dart/Flutter JSON reporter. Require both named tests to
/// finish (not loading, skipped or missing), and a terminal runner event.
Map<String, String> _testOutcomes(String output) {
  final names = <int, String>{};
  final outcomes = <String, String>{};
  var completed = false;
  for (final line in const LineSplitter().convert(output)) {
    final dynamic event;
    try {
      event = jsonDecode(line);
    } on FormatException {
      continue;
    }
    if (event is! Map<String, dynamic>) continue;
    if (event['type'] == 'testStart') {
      final test = event['test'];
      if (test is Map && test['id'] is int && test['name'] is String) {
        names[test['id'] as int] = test['name'] as String;
      }
    } else if (event['type'] == 'testDone') {
      final name = names[event['testID']];
      if (name == null ||
          (name != _modelCriterion && name != _retryCriterion)) {
        continue;
      }
      if (event['hidden'] != false ||
          event['skipped'] != false ||
          outcomes.containsKey(name) ||
          (event['result'] != 'success' && event['result'] != 'failure')) {
        throw StateError('Missing, duplicated, skipped, or broken test: $name');
      }
      outcomes[name] = event['result'] as String;
    } else if (event['type'] == 'done') {
      completed = event['success'] is bool;
    }
  }
  if (!completed || outcomes.length != 2) {
    throw StateError('Expected both acceptance tests to finish:\n$output');
  }
  return outcomes;
}

// The fixture exercises the generated BLoC's public stream, not a copy of
// its implementation. Distinct id/name values kill the mapping mutation;
// retry verifies the error, callback, actual request and emitted data.
const _acceptanceSource = '''
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:temp_adversarial_test/features/adversarial_feature/bloc/adversarial_feature_bloc.dart';
import 'package:temp_adversarial_test/features/adversarial_feature/model/adversarial_feature_model.dart';
import 'package:temp_adversarial_test/features/adversarial_feature/repo/adversarial_feature_repo.dart';
import 'package:temp_adversarial_test/networking/api_exceptions.dart';
import 'package:temp_adversarial_test/networking/api_response.dart';

class FixtureRepo implements AdversarialFeatureRepo {
  final responses = <Future<Map<String, dynamic>> Function()>[];
  int calls = 0;

  @override
  Future<Map<String, dynamic>> fetchAdversarialFeature({CancelToken? cancelToken}) {
    calls++;
    return responses.removeAt(0)();
  }
}

void main() {
  test('$_modelCriterion', () async {
    final repo = FixtureRepo()
      ..responses.add(() async => {'id': '42', 'name': 'Distinct name'});
    final bloc = AdversarialFeatureBloc(repo: repo);
    addTearDown(bloc.dispose);
    await bloc.fetch();
    final state = await bloc.data\$.first;
    expect(state, isA<SuccessResponse<AdversarialFeatureModel>>());
    expect(state.data?.id, '42');
    expect(state.data?.name, 'Distinct name');
    expect(repo.calls, 1);
  });

  test('$_retryCriterion', () async {
    final repo = FixtureRepo()
      ..responses.addAll([
        () async => throw const NotFoundException(),
        () async => {'id': 'retry-id', 'name': 'Retry data'},
      ]);
    final bloc = AdversarialFeatureBloc(repo: repo);
    addTearDown(bloc.dispose);
    await bloc.fetch();
    final state = await bloc.data\$.first;
    expect(state, isA<ErrorResponse<AdversarialFeatureModel>>());
    final error = state as ErrorResponse<AdversarialFeatureModel>;
    expect(error.error, isA<NotFoundException>());
    expect(error.retry, isNotNull);
    final next = bloc.data\$.firstWhere((state) => state is SuccessResponse<AdversarialFeatureModel>);
    error.retry!();
    final success = await next.timeout(const Duration(seconds: 5));
    expect(success.data?.id, 'retry-id');
    expect(repo.calls, 2);
  });
}
''';
