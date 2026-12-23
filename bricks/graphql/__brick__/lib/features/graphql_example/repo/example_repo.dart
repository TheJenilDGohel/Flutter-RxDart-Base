import 'package:dio/dio.dart';
import 'package:{{project_name}}/graphql/graphql_client.dart';
import 'package:{{project_name}}/features/graphql_example/model/example_item.dart';
import 'package:{{project_name}}/features/graphql_example/operations/example_operations.dart';

final class ExampleRepo {
  const ExampleRepo(this._client);
  final GraphqlClient _client;
  Future<ExampleItem> fetch(String id, CancelToken token) =>
      _client.execute(fetchExampleItem(id), cancelToken: token);
  Future<ExampleItem> rename(String id, String label, CancelToken token) =>
      _client.execute(renameExampleItem(id, label), cancelToken: token);
}
