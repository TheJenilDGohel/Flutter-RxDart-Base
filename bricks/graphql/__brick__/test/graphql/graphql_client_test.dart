import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/features/auth/bloc/auth_bloc.dart';
import 'package:{{project_name}}/features/auth/repo/auth_repo.dart';
import 'package:{{project_name}}/redux/actions.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/redux/reducers/app_reducer.dart';
import 'package:{{project_name}}/features/graphql_example/bloc/example_bloc.dart';
import 'package:{{project_name}}/features/graphql_example/operations/example_operations.dart';
import 'package:{{project_name}}/features/graphql_example/repo/example_repo.dart';

final class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions) handler;
  final List<RequestOptions> requests = [];
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture) {
    requests.add(options);
    return handler(options);
  }
  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
      jsonEncode(body), status,
      headers: {Headers.contentTypeHeader: ['application/json']},
    );
Map<String, Object?> _item(String id, String label, {String field = 'item'}) => {
  'data': {field: {'id': id, 'label': label}},
};
Matcher _failure(GraphqlFailureKind kind) => throwsA(
  isA<GraphqlFailure>().having((failure) => failure.kind, 'kind', kind),
);

void main() {
  final endpoint = Uri.parse('https://example.invalid/graphql');

  test('query and mutation use typed decoding, bound variables and fresh auth', () async {
    var token = 'first';
    final adapter = _Adapter((request) async {
      final body = request.data as Map<String, Object?>;
      return body['operationName'] == 'ExampleItem'
          ? _json(_item('1', 'Original'))
          : _json(_item('1', 'Updated', field: 'renameItem'));
    });
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => token, adapter: adapter);
    addTearDown(client.dispose);
    final repo = ExampleRepo(client);
    expect((await repo.fetch('1', CancelToken())).label, 'Original');
    token = 'second';
    expect((await repo.rename('1', 'Updated', CancelToken())).label, 'Updated');
    expect(adapter.requests.map((r) => r.uri), everyElement(endpoint));
    expect(adapter.requests.first.headers['Authorization'], 'Bearer first');
    expect(adapter.requests.last.headers['Authorization'], 'Bearer second');
    final body = adapter.requests.last.data as Map<String, Object?>;
    expect(body['variables'], {'id': '1', 'label': 'Updated'});
    expect(body['query'], isNot(contains('Updated')));
    expect(adapter.requests.last.followRedirects, isFalse);
  });

  test('HTTP 200 resolver errors reject partial data; malformed data fails', () async {
    var response = _json({
      'data': {'item': {'id': '1', 'label': 'Partial'}},
      'errors': [{'message': 'private server message'}],
    });
    final adapter = _Adapter((_) async => response);
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => 'test', adapter: adapter);
    addTearDown(client.dispose);
    await expectLater(client.execute(fetchExampleItem('1'), cancelToken: CancelToken()), _failure(GraphqlFailureKind.operation));
    response = _json({'data': {'item': {'id': 1}}});
    await expectLater(client.execute(fetchExampleItem('1'), cancelToken: CancelToken()), _failure(GraphqlFailureKind.malformed));
  });

  test('invalid JSON is malformed on success and HTTP on failure', () async {
    var response = ResponseBody.fromString('{invalid', 200,
        headers: {Headers.contentTypeHeader: ['application/json']});
    final adapter = _Adapter((_) async => response);
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => 'test', adapter: adapter);
    addTearDown(client.dispose);
    Future<Object?> execute() => client.execute(fetchExampleItem('1'), cancelToken: CancelToken());
    await expectLater(execute(), _failure(GraphqlFailureKind.malformed));
    response = ResponseBody.fromString('{invalid', 503,
        headers: {Headers.contentTypeHeader: ['application/json']});
    await expectLater(execute(), _failure(GraphqlFailureKind.http));
  });

  test('public operations never read or send session tokens', () async {
    var authReads = 0;
    final adapter = _Adapter((_) async => _json({'data': {'ping': 'pong'}}));
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async {
      authReads++;
      return 'private';
    }, adapter: adapter);
    addTearDown(client.dispose);
    final response = await client.execute(GraphqlOperation<String>(
      name: 'Ping',
      document: 'query Ping { ping }',
      variables: const {},
      decode: (data) => data['ping'] as String,
      requiresAuth: false,
    ), cancelToken: CancelToken());
    expect(response, 'pong');
    expect(authReads, 0);
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('missing auth, HTTP 401/403 and cancellation are distinct', () async {
    String? bearer;
    var status = 401;
    final adapter = _Adapter((_) async => _json({}, status));
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => bearer, adapter: adapter);
    addTearDown(client.dispose);
    Future<Object?> execute(CancelToken token) => client.execute(fetchExampleItem('1'), cancelToken: token);
    await expectLater(execute(CancelToken()), _failure(GraphqlFailureKind.unauthenticated));
    expect(adapter.requests, isEmpty);
    bearer = 'test';
    await expectLater(execute(CancelToken()), _failure(GraphqlFailureKind.unauthenticated));
    status = 403;
    await expectLater(execute(CancelToken()), _failure(GraphqlFailureKind.forbidden));
    status = 302;
    await expectLater(execute(CancelToken()), _failure(GraphqlFailureKind.http));
    final cancelled = CancelToken()..cancel();
    await expectLater(execute(cancelled), _failure(GraphqlFailureKind.cancelled));
    expect(adapter.requests, hasLength(3));
  });

  test('cancellation during token read stops network request', () async {
    final provider = Completer<String?>();
    final adapter = _Adapter((_) async => _json(_item('1', 'Unexpected')));
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () => provider.future, adapter: adapter);
    addTearDown(client.dispose);
    final token = CancelToken();
    final pending = client.execute(fetchExampleItem('1'), cancelToken: token);
    token.cancel();
    provider.complete('test');
    await expectLater(pending, _failure(GraphqlFailureKind.cancelled));
    expect(adapter.requests, isEmpty);
  });

  test('BLoC latest query wins; duplicate mutation is not sent', () async {
    final pending = <Completer<ResponseBody>>[];
    final started = StreamController<int>.broadcast();
    addTearDown(started.close);
    final adapter = _Adapter((_) {
      final response = Completer<ResponseBody>();
      pending.add(response);
      started.add(pending.length);
      return response.future;
    });
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => 'test', adapter: adapter);
    addTearDown(client.dispose);
    final bloc = ExampleBloc(ExampleRepo(client));
    final states = <ExampleState>[];
    final subscription = bloc.data$.listen(states.add);
    addTearDown(subscription.cancel);
    addTearDown(bloc.dispose);
    var waiting = started.stream.first;
    final first = bloc.fetch('1');
    await waiting;
    waiting = started.stream.first;
    final second = bloc.fetch('2');
    await waiting;
    pending[1].complete(_json(_item('2', 'Latest')));
    await second;
    pending[0].complete(_json(_item('1', 'Stale')));
    await first;
    waiting = started.stream.first;
    final write = bloc.rename('2', 'Renamed');
    await waiting;
    await bloc.rename('2', 'Duplicate');
    expect(adapter.requests, hasLength(3));
    pending[2].complete(_json(_item('2', 'Renamed', field: 'renameItem')));
    await write;
    await Future<void>.delayed(Duration.zero);
    expect(states.whereType<ExampleSuccess>().map((s) => s.item.label), ['Latest', 'Renamed']);
  });

  test('GraphQL authentication mutation returns typed session and Redux update is atomic', () async {
    var token = 'old';
    final adapter = _Adapter((request) async {
      final body = request.data as Map<String, Object?>;
      if (body['operationName'] == 'SignIn') {
        return _json({'data': {'signIn': {
          'accessToken': 'new-token', 'user': {'id': 'u1', 'name': 'Example'}
        }}});
      }
      return _json(_item('1', 'Item'));
    });
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => token, adapter: adapter);
    addTearDown(client.dispose);
    final auth = AuthBloc(AuthRepo(client));
    addTearDown(auth.dispose);
    final session = await auth.signIn('example@example.invalid', 'test-password');
    expect(session, isNotNull);
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
    final body = adapter.requests.single.data as Map<String, Object?>;
    expect(body['variables'], {'email': 'example@example.invalid', 'password': 'test-password'});
    expect(body['query'], isNot(contains('test-password')));
    final state = appReducer(const AppState(authToken: 'old'), SetSessionAction(session!.accessToken, session.profile));
    expect(state.authToken, 'new-token');
    expect(state.userData?['id'], 'u1');
    token = state.authToken!;
    await ExampleRepo(client).fetch('1', CancelToken());
    expect(adapter.requests.last.headers['Authorization'], 'Bearer new-token');
    expect(appReducer(state, const LogoutAction()).authToken, isNull);
    expect(appReducer(state, const LogoutAction()).userData, isNull);
  });

  test('HTTP-200 GraphQL permission extension codes are safe typed failures', () async {
    var code = 'UNAUTHENTICATED';
    final adapter = _Adapter((_) async => _json({'errors': [{'message': 'private', 'extensions': {'code': code}}]}));
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => 'token', adapter: adapter);
    addTearDown(client.dispose);
    Future<Object?> fetch() => client.execute(fetchExampleItem('1'), cancelToken: CancelToken());
    await expectLater(fetch(), _failure(GraphqlFailureKind.unauthenticated));
    code = 'FORBIDDEN';
    await expectLater(fetch(), _failure(GraphqlFailureKind.forbidden));
  });

  test('reject insecure or credential-bearing endpoint', () {
    for (final url in ['http://example.invalid/graphql', 'https://user:pass@example.invalid/graphql']) {
      expect(() => GraphqlClient(endpoint: Uri.parse(url), tokenProvider: () async => null), throwsArgumentError);
    }
  });
}
