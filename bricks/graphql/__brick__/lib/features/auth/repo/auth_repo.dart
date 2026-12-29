import 'package:dio/dio.dart';
import 'package:{{project_name}}/features/auth/model/session.dart';
import 'package:{{project_name}}/features/auth/operations/auth_operations.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';

final class AuthRepo {
  const AuthRepo(this._client);
  final GraphqlClient _client;
  Future<Session> signIn(String email, String password, CancelToken token) =>
      _client.execute(signInOperation(email, password), cancelToken: token);
}
