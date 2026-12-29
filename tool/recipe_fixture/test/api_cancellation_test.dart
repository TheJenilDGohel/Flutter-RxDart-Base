import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/networking/api_base_helper.dart';
import 'package:recipe_app/networking/api_exceptions.dart';

void main() {
  test(
      'in-flight cancellation on injected Dio preserves ApiException semantics',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final arrived = Completer<void>();
    final release = Completer<void>();
    server.listen((request) async {
      arrived.complete();
      await release.future;
      try {
        await request.response.close();
      } on Object {
        // Cancellation may have closed the client connection already.
      }
    });

    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
    final api = ApiBaseHelper(dio: dio);
    final token = CancelToken();
    try {
      final request = api.get('/slow', cancelToken: token);
      final assertion = expectLater(
        request,
        throwsA(isA<RequestCancelledException>()),
      );
      await arrived.future.timeout(const Duration(seconds: 5));
      token.cancel('superseded');
      await assertion;
      expect(token.isCancelled, isTrue);
    } finally {
      if (!release.isCompleted) release.complete();
      dio.close(force: true);
      await server.close(force: true);
    }
  });
}
