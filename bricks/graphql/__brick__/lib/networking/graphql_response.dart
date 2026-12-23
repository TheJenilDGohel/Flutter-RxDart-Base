import 'package:{{project_name}}/networking/graphql_client.dart';

typedef RetryCallback = void Function();

/// Sealed response wrapper for GraphQL operations.
///
/// TRUE sealed class hierarchy — not an enum with nullable data/error fields.
/// The compiler enforces exhaustive switch coverage:
///
/// ```dart
/// return switch (state) {
///   InitialResponse() || LoadingResponse() => const AppLoadingState(),
///   ErrorResponse(:final error) => AppErrorState(...),
///   SuccessResponse(:final data) => ContentWidget(data: data),
/// };
/// ```
sealed class GraphqlResponse<T> {
  const GraphqlResponse();

  const factory GraphqlResponse.initial() = InitialResponse<T>;
  const factory GraphqlResponse.loading() = LoadingResponse<T>;
  const factory GraphqlResponse.completed(T data) = SuccessResponse<T>;
  const factory GraphqlResponse.error(GraphqlFailure error, {RetryCallback? retry}) =
      ErrorResponse<T>;

  /// Returns the data if the response is [SuccessResponse], otherwise null.
  T? get data => switch (this) {
        SuccessResponse<T>(:final data) => data,
        _ => null,
      };
}

/// No request has been made yet.
final class InitialResponse<T> extends GraphqlResponse<T> {
  const InitialResponse();
}

/// Request is in flight.
final class LoadingResponse<T> extends GraphqlResponse<T> {
  const LoadingResponse();
}

/// Request succeeded with [data].
final class SuccessResponse<T> extends GraphqlResponse<T> {
  const SuccessResponse(this.data);
  @override
  final T data;
}

/// Request failed with a typed [error] and optional [retry] action.
final class ErrorResponse<T> extends GraphqlResponse<T> {
  const ErrorResponse(this.error, {this.retry});

  final GraphqlFailure error;
  final RetryCallback? retry;

  /// Alias for [error].
  GraphqlFailure get exception => error;
}
