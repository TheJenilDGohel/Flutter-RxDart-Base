import 'package:dio/dio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:{{project_name}}/features/auth/model/session.dart';
import 'package:{{project_name}}/features/auth/repo/auth_repo.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/networking/graphql_response.dart';

/// Per-screen transient sign-in state. The caller owns the Redux transition.
final class AuthBloc {
  AuthBloc(this._repo);
  final AuthRepo _repo;
  final BehaviorSubject<GraphqlResponse<bool>> _state =
      BehaviorSubject.seeded(const GraphqlResponse.initial());
  Stream<GraphqlResponse<bool>> get state$ => _state.stream;
  CancelToken? _active;
  bool _disposed = false;

  Future<Session?> signIn(String email, String password) async {
    if (_disposed || _active != null) return null;
    final token = CancelToken();
    _active = token;
    _state.add(const GraphqlResponse.loading());
    try {
      final session = await _repo.signIn(email, password, token);
      if (_disposed || token.isCancelled) return null;
      _state.add(const GraphqlResponse.completed(true));
      return session;
    } on GraphqlFailure catch (error) {
      if (!_disposed && !token.isCancelled) {
        _state.add(GraphqlResponse.error(error));
      }
      return null;
    } finally {
      _active = null;
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _active?.cancel();
    await _state.close();
  }
}
