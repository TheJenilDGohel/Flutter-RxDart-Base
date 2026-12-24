import 'package:dio/dio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:{{project_name}}/networking/graphql_client.dart';
import 'package:{{project_name}}/features/graphql_example/model/example_item.dart';
import 'package:{{project_name}}/features/graphql_example/repo/example_repo.dart';

sealed class ExampleState {
  const ExampleState();
}

final class ExampleIdle extends ExampleState {
  const ExampleIdle();
}

final class ExampleLoading extends ExampleState {
  const ExampleLoading();
}

final class ExampleSuccess extends ExampleState {
  const ExampleSuccess(this.item);
  final ExampleItem item;
}

final class ExampleError extends ExampleState {
  const ExampleError(this.failure);
  final GraphqlFailure failure;
}

/// Ephemeral feature state. Latest read wins; writes are single-flight.
final class ExampleBloc {
  ExampleBloc(this._repo);
  final ExampleRepo _repo;
  final BehaviorSubject<ExampleState> _state =
      BehaviorSubject<ExampleState>.seeded(const ExampleIdle());
  Stream<ExampleState> get data$ => _state.stream;
  CancelToken? _active;
  bool _writing = false;
  bool _disposed = false;

  Future<void> fetch(String id) async {
    if (_disposed || _writing) return;
    await _run((token) => _repo.fetch(id, token));
  }

  Future<void> rename(String id, String label) async {
    if (_disposed || _writing) return;
    _writing = true;
    try {
      await _run((token) => _repo.rename(id, label, token));
    } finally {
      _writing = false;
    }
  }

  Future<void> _run(Future<ExampleItem> Function(CancelToken) request) async {
    final token = createNewToken();
    _state.add(const ExampleLoading());
    try {
      final item = await request(token);
      if (!_disposed && identical(token, _active) && !token.isCancelled) {
        _state.add(ExampleSuccess(item));
      }
    } on GraphqlFailure catch (failure) {
      if (!_disposed && identical(token, _active) && !token.isCancelled &&
          failure.kind != GraphqlFailureKind.cancelled) {
        _state.add(ExampleError(failure));
      }
    }
  }

  CancelToken createNewToken() {
    _active?.cancel();
    return _active = CancelToken();
  }

  Future<void> dispose() async {
    _disposed = true;
    _active?.cancel();
    await _state.close();
  }
}
