import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redux/redux.dart';
import 'package:{{project_name}}/main.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/redux/reducers/app_reducer.dart';

final class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final operation = (options.data as Map<String, Object?>)['operationName'];
    final Map<String, Object?> data = switch (operation) {
      'SignIn' => {'signIn': {'accessToken': 'fixture-token', 'user': {'id': 'u1', 'name': 'Demo'}}},
      'ExampleItem' => {'item': {'id': '1', 'label': 'Original'}},
      'RenameExampleItem' => {'renameItem': {'id': '1', 'label': 'Updated'}},
      _ => throw StateError('Unexpected operation'),
    };
    return ResponseBody.fromString(jsonEncode({'data': data}), 200,
      headers: {Headers.contentTypeHeader: ['application/json']});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('app route: sign in, query, mutation and logout are GraphQL-only', (tester) async {
    final store = Store<AppState>(appReducer, initialState: const AppState());
    final adapter = _Adapter();
    final endpoint = Uri.parse('https://example.invalid/graphql');
    final client = GraphqlClient(endpoint: endpoint, tokenProvider: () async => store.state.authToken, adapter: adapter);
    addTearDown(client.dispose);
    await tester.pumpWidget(MyApp(store: store, client: client));
    await tester.pumpAndSettle();
    expect(adapter.requests, isEmpty);
    await tester.enterText(find.byKey(const Key('auth-email')), 'demo@example.invalid');
    await tester.enterText(find.byKey(const Key('auth-password')), 'fixture-password');
    await tester.ensureVisible(find.byKey(const Key('auth-submit')));
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(store.state.authToken, 'fixture-token');
    await tester.ensureVisible(find.byKey(const Key('example-fetch')));
    await tester.tap(find.byKey(const Key('example-fetch')));
    await tester.pumpAndSettle();
    expect(find.text('Item: Original'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('example-label')));
    await tester.enterText(find.byKey(const Key('example-label')), 'Updated');
    await tester.ensureVisible(find.byKey(const Key('example-rename')));
    await tester.tap(find.byKey(const Key('example-rename')));
    await tester.pumpAndSettle();
    expect(find.text('Item: Updated'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('example-logout')));
    await tester.tap(find.byKey(const Key('example-logout')));
    await tester.pumpAndSettle();
    expect(store.state.authToken, isNull);
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
    expect(adapter.requests, hasLength(3));
    expect(adapter.requests.map((request) => request.uri), everyElement(endpoint));
    expect(adapter.requests.first.headers.containsKey('Authorization'), isFalse);
    expect(adapter.requests.skip(1).map((request) => request.headers['Authorization']), everyElement('Bearer fixture-token'));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
