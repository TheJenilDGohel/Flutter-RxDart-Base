import 'dart:convert';

import 'package:dio/dio.dart';

enum GraphqlFailureKind {
  cancelled,
  unauthenticated,
  forbidden,
  network,
  http,
  operation,
  malformed,
}

final class GraphqlFailure implements Exception {
  const GraphqlFailure(this.kind, {this.statusCode});
  final GraphqlFailureKind kind;
  final int? statusCode;
}

typedef TokenProvider = Future<String?> Function();

final class GraphqlOperation<T> {
  const GraphqlOperation({
    required this.name,
    required this.document,
    required this.variables,
    required this.decode,
    this.requiresAuth = true,
  });
  final String name;
  final String document;
  final Map<String, Object?> variables;
  final T Function(Map<String, Object?> data) decode;
  final bool requiresAuth;
}

/// Dedicated GraphQL transport: fixed single GraphQL endpoint; no retries, cache or session store.
final class GraphqlClient {
  GraphqlClient({
    required Uri endpoint,
    required this.tokenProvider,
    HttpClientAdapter? adapter,
  }) : _endpoint = endpoint,
       _dio = Dio(BaseOptions(
         connectTimeout: const Duration(seconds: 15),
         receiveTimeout: const Duration(seconds: 30),
         followRedirects: false,
         validateStatus: (_) => true,
       )) {
    if (endpoint.scheme != 'https' || endpoint.host.isEmpty ||
        endpoint.userInfo.isNotEmpty || endpoint.hasFragment || endpoint.hasQuery) {
      throw ArgumentError('Use a fixed HTTPS GraphQL endpoint.');
    }
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Uri _endpoint;
  final TokenProvider tokenProvider;
  final Dio _dio;

  Future<T> execute<T>(GraphqlOperation<T> operation, {
    required CancelToken cancelToken,
  }) async {
    _checkCancelled(cancelToken);
    final String? token;
    try {
      token = operation.requiresAuth ? await tokenProvider() : null;
    } on Object {
      _checkCancelled(cancelToken);
      throw const GraphqlFailure(GraphqlFailureKind.unauthenticated);
    }
    _checkCancelled(cancelToken);
    if (operation.requiresAuth && (token == null || token.trim().isEmpty)) {
      throw const GraphqlFailure(GraphqlFailureKind.unauthenticated);
    }
    try {
      final response = await _dio.postUri<String>(
        _endpoint,
        data: <String, Object?>{
          'operationName': operation.name,
          'query': operation.document,
          'variables': operation.variables,
        },
        options: Options(responseType: ResponseType.plain, headers: <String, Object?>{
          'Accept': 'application/graphql-response+json, application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        }),
        cancelToken: cancelToken,
      );
      _checkCancelled(cancelToken);
      final status = response.statusCode;
      if (status == 401 || status == 403) {
        throw GraphqlFailure(status == 401 ? GraphqlFailureKind.unauthenticated :
            GraphqlFailureKind.forbidden, statusCode: status);
      }
      if (status == null || status < 200 || status >= 300) {
        throw GraphqlFailure(GraphqlFailureKind.http, statusCode: status);
      }
      final Object? body;
      try {
        body = jsonDecode(response.data ?? '');
      } on FormatException {
        throw const GraphqlFailure(GraphqlFailureKind.malformed);
      }
      if (body is! Map<String, Object?>) {
        throw const GraphqlFailure(GraphqlFailureKind.malformed);
      }
      final errors = body['errors'];
      if (errors != null) {
        if (errors is! List<Object?> || errors.isEmpty) {
          throw const GraphqlFailure(GraphqlFailureKind.malformed);
        }
        // Reject partial data. Map only known extension codes; never expose
        // server-authored messages or operation variables.
        final codes = errors.whereType<Map<String, Object?>>().map((error) {
          final extensions = error['extensions'];
          return extensions is Map<String, Object?> ? extensions['code'] : null;
        });
        final kind = codes.contains('UNAUTHENTICATED')
            ? GraphqlFailureKind.unauthenticated
            : codes.contains('FORBIDDEN')
                ? GraphqlFailureKind.forbidden
                : GraphqlFailureKind.operation;
        throw GraphqlFailure(kind);
      }
      final data = body['data'];
      if (data is! Map<String, Object?>) {
        throw const GraphqlFailure(GraphqlFailureKind.malformed);
      }
      try {
        return operation.decode(data);
      } on Object {
        throw const GraphqlFailure(GraphqlFailureKind.malformed);
      }
    } on DioException catch (error) {
      _checkCancelled(cancelToken);
      throw GraphqlFailure(error.type == DioExceptionType.cancel
        ? GraphqlFailureKind.cancelled : GraphqlFailureKind.network);
    }
  }

  void _checkCancelled(CancelToken token) {
    if (token.isCancelled) {
      throw const GraphqlFailure(GraphqlFailureKind.cancelled);
    }
  }

  void dispose() => _dio.close(force: true);
}
