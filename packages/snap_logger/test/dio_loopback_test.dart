import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_logger/snap_logger.dart';

void main() {
  test('real HTTP round trip preserves credentials but sanitizes diagnostics',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final received = Completer<Map<String, Object?>>();
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      received.complete({
        'authorization': request.headers.value('authorization'),
        'token': request.uri.queryParameters['token'],
        'body': jsonDecode(body),
      });
      request.response.statusCode = HttpStatus.unauthorized;
      request.response.headers.contentType = ContentType.json;
      request.response.headers.add('set-cookie', 'fixture-cookie-secret');
      request.response.write(
        '{"token":"fixture-response-secret","status":"denied"}',
      );
      await request.response.close();
    });
    final logs = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
    dio.interceptors.add(
      SnapDioLogger(
        requestHeaders: true,
        requestData: true,
        responseHeaders: true,
        responseData: true,
        showCurl: true,
        logPrint: (value) => logs.add(value.toString()),
      ),
    );
    try {
      final body = {
        'password': 'fixture-password',
        'items': [
          {'token': 'fixture-nested-secret', 'name': 'public'},
        ],
      };
      final original = jsonDecode(jsonEncode(body));
      await expectLater(
        dio.post<dynamic>(
          '/login',
          data: body,
          queryParameters: {'token': 'fixture-query-secret'},
          options: Options(headers: {'Authorization': 'Bearer fixture-auth'}),
        ),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.data['token'],
            'unmodified response token',
            'fixture-response-secret',
          ),
        ),
      );
      expect(await received.future.timeout(const Duration(seconds: 5)), {
        'authorization': 'Bearer fixture-auth',
        'token': 'fixture-query-secret',
        'body': original,
      });
      expect(body, original);
      expect(logs, hasLength(2));
      expect(logs.first, contains('[http-request] [POST]'));
      expect(logs.last, contains('[http-error] [POST] [Status: 401]'));
      final output = logs.join('\n');
      for (final value in [
        'fixture-auth',
        'fixture-password',
        'fixture-nested-secret',
        'fixture-query-secret',
        'fixture-cookie-secret',
        'fixture-response-secret',
      ]) {
        expect(output, isNot(contains(value)));
      }
      expect(output, contains('denied'));
      expect(output, contains('public'));
      expect(output, contains('401'));
      expect(output, contains('sanitized template'));
    } finally {
      dio.close(force: true);
      await server.close(force: true);
    }
  });

  test('real in-flight cancellation reaches Dio caller unchanged', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final arrived = Completer<void>();
    final release = Completer<void>();
    server.listen((request) async {
      arrived.complete();
      await release.future;
      try {
        await request.response.close();
      } catch (_) {
        // The client may already have disconnected after cancellation.
      }
    });
    final logs = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
    dio.interceptors.add(
      SnapDioLogger(
        showCurl: true,
        logPrint: (value) => logs.add(value.toString()),
      ),
    );
    final token = CancelToken();
    try {
      final request = dio.get<dynamic>('/slow', cancelToken: token);
      final assertion = expectLater(
        request,
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.cancel,
          ),
        ),
      );
      await arrived.future.timeout(const Duration(seconds: 5));
      token.cancel('fixture-private-cancel-reason');
      await assertion;
      final output = logs.join('\n');
      expect(output, contains('CANCELLED'));
      expect(output, isNot(contains('fixture-private-cancel-reason')));
      expect(output, isNot(contains('curl -i')));
      expect(token.isCancelled, isTrue);
    } finally {
      if (!release.isCompleted) release.complete();
      dio.close(force: true);
      await server.close(force: true);
    }
  });
}
