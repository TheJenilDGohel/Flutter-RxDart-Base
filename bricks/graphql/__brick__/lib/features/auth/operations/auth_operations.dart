import 'package:{{project_name}}/features/auth/model/session.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';

/// Adapt this operation to the backend's own GraphQL authentication schema.
/// Credentials are variables, never interpolated into the operation document.
GraphqlOperation<Session> signInOperation(String email, String password) =>
    GraphqlOperation(
      name: 'SignIn',
      document: r'''
mutation SignIn($email: String!, $password: String!) {
  signIn(email: $email, password: $password) {
    accessToken
    user { id name }
  }
}
''',
      variables: {'email': email, 'password': password},
      requiresAuth: false,
      decode: (data) => Session.fromJson(data['signIn']),
    );
