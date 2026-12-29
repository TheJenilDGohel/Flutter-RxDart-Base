import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snap_logger/snap_logger.dart';
import 'package:snap_logger/src/dio_logger/dio_handlers/snap_dio_error_handler.dart';
import 'package:snap_logger/src/utlis/curl_utils.dart';

class _FixtureAdapter implements HttpClientAdapter {
  _FixtureAdapter(this.statusCode);

  final int statusCode;
  RequestOptions? observed;
  Object? observedBody;
  int fetchCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    observed = options;
    fetchCount++;
    if (requestStream != null) {
      observedBody = jsonDecode(await utf8.decoder.bind(requestStream).join());
    }
    return ResponseBody.fromString(
      '{"token":"fixture-response-secret","visible":"fixture-response-public"}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        'set-cookie': ['fixture-cookie-secret'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FixtureAdapter adapter, SnapDioLogger logger) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.test',
      headers: {
        'Authorization': 'Bearer fixture-auth-secret',
        'X-Display-Header': 'fixture-header-public',
      },
    ),
  );
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(logger);
  addTearDown(() => dio.close(force: true));
  return dio;
}

void main() {
  const privacy = SnapLogPrivacy(
    additionalSensitiveKeys: {'customer-id'},
  );

  test('redacts case-insensitive nested fields without touching the input', () {
    final input = {
      'access_Token': 'fixture-access-secret',
      'items': [
        {'CUSTOMER_ID': 'fixture-customer-secret', 'name': 'public'},
      ],
    };
    final original = jsonDecode(jsonEncode(input));
    final sanitizedBody = privacy.sanitizeBody(input);
    expect(sanitizedBody, {
      'access_Token': SnapLogPrivacy.masked,
      'items': [
        {'CUSTOMER_ID': SnapLogPrivacy.masked, 'name': 'public'},
      ],
    });
    final sanitized = sanitizedBody.toString();
    expect(sanitized, contains('public'));
    expect(sanitized, contains(SnapLogPrivacy.masked));
    expect(sanitized, isNot(contains('fixture-access-secret')));
    expect(sanitized, isNot(contains('fixture-customer-secret')));
    expect(input, original);
    expect(input['access_Token'], 'fixture-access-secret');
  });

  test('redacts userinfo, repeated sensitive query values and fragments', () {
    final uri = Uri.parse(
      'https://user:pass@example.test/path?Token=a&Token=b&tag=x&tag=y#secret',
    );
    final sanitized = privacy.sanitizeUri(uri);
    expect(sanitized.userInfo, isEmpty);
    expect(sanitized.fragment, isEmpty);
    expect(sanitized.queryParametersAll['Token'], [
      SnapLogPrivacy.masked,
      SnapLogPrivacy.masked,
    ]);
    expect(sanitized.queryParametersAll['tag'], ['x', 'y']);
    expect(uri.queryParametersAll['Token'], ['a', 'b']);
  });

  test('omits opaque text and bytes, preserves structured JSON', () {
    expect(privacy.sanitizeBody('raw fixture-secret'), SnapLogPrivacy.omitted);
    expect(
      privacy.sanitizeBody(Uint8List.fromList([1, 2, 3])),
      SnapLogPrivacy.omitted,
    );
    expect(
      privacy.sanitizeBody('{"password":"fixture-secret","visible":"ok"}'),
      {'password': SnapLogPrivacy.masked, 'visible': 'ok'},
    );
  });

  test('multipart contents omitted; original FormData remains usable', () {
    final form = FormData.fromMap({
      'password': 'fixture-form-secret',
      'file': MultipartFile.fromBytes([1, 2, 3], filename: 'private.txt'),
    });
    final sanitized = privacy.sanitizeBody(form);
    expect(sanitized, {
      'fields': [
        {'password': SnapLogPrivacy.masked},
      ],
      'files': '[OMITTED: multipart file contents]',
    });
    final body = sanitized.toString();
    expect(body, isNot(contains('fixture-form-secret')));
    expect(body, isNot(contains('private.txt')));
    final curl = CurlUtils.generateCurl(
      RequestOptions(path: 'https://example.test/upload', data: form),
      includeBody: true,
    );
    expect(curl, contains('body omitted'));
    expect(curl, isNot(contains('private.txt')));
    expect(form.fields.single.value, 'fixture-form-secret');
    expect(form.isFinalized, isFalse);
  });

  test('successful request redacts logs without changing request or response',
      () async {
    final logs = <String>[];
    final adapter = _FixtureAdapter(200);
    final dio = _dio(
      adapter,
      SnapDioLogger(
        requestHeaders: true,
        requestData: true,
        responseHeaders: true,
        responseData: true,
        showCurl: true,
        privacy: privacy,
        logPrint: (value) => logs.add(value.toString()),
      ),
    );
    final body = {
      'password': 'fixture-body-secret',
      'items': [
        {'CUSTOMER_ID': 'fixture-customer-secret', 'name': 'public'},
      ],
    };
    final original = jsonDecode(jsonEncode(body));
    final response = await dio.post<dynamic>(
      '/check',
      data: body,
      queryParameters: {'token': 'fixture-query-secret'},
    );
    expect(logs, hasLength(2));
    expect(logs.first, contains('[http-request] [POST]'));
    expect(logs.last, contains('[http-response] [POST] [Status: 200]'));
    final output = logs.join('\n');
    for (final secret in [
      'fixture-auth-secret',
      'fixture-body-secret',
      'fixture-customer-secret',
      'fixture-query-secret',
      'fixture-response-secret',
      'fixture-cookie-secret',
    ]) {
      expect(output, isNot(contains(secret)));
    }
    expect(output, contains('fixture-response-public'));
    expect(output, contains('fixture-header-public'));
    expect(output, contains(SnapLogPrivacy.masked));
    expect(output, contains('sanitized template'));
    expect(adapter.fetchCount, 1);
    expect(adapter.observed!.data, original);
    expect(adapter.observedBody, original);
    expect(body, original);
    expect(adapter.observed!.headers['authorization'],
        'Bearer fixture-auth-secret');
    expect(adapter.observed!.queryParameters['token'], 'fixture-query-secret');
    expect(response.statusCode, 200);
    expect(response.data, {
      'token': 'fixture-response-secret',
      'visible': 'fixture-response-public',
    });
    expect(response.headers['set-cookie'], ['fixture-cookie-secret']);
    expect(response.data['token'], 'fixture-response-secret');
    expect(body['password'], 'fixture-body-secret');
  });

  test('default error path does not expose headers, body or cURL', () async {
    final logs = <String>[];
    final adapter = _FixtureAdapter(401);
    final dio = _dio(
      adapter,
      SnapDioLogger(logPrint: (value) => logs.add(value.toString())),
    );
    await expectLater(
      dio.post<dynamic>(
        '/check',
        data: {'visible': 'fixture-request-body'},
        queryParameters: {'token': 'fixture-query-secret'},
      ),
      throwsA(isA<DioException>()
          .having((e) => e.type, 'type', DioExceptionType.badResponse)
          .having((e) => e.response?.statusCode, 'status', 401)
          .having((e) => e.response?.data['token'], 'response token',
              'fixture-response-secret')),
    );
    expect(adapter.fetchCount, 1);
    expect(adapter.observedBody, {'visible': 'fixture-request-body'});
    expect(logs, hasLength(2));
    expect(logs.first, contains('[http-request] [POST]'));
    expect(logs.last, contains('[http-error] [POST] [Status: 401]'));
    final output = logs.join('\n');
    expect(output, contains('401'));
    for (final hidden in [
      'fixture-auth-secret',
      'fixture-header-public',
      'fixture-request-body',
      'fixture-response-public',
      'fixture-response-secret',
      'fixture-cookie-secret',
      'fixture-query-secret',
      'curl -i',
    ]) {
      expect(output, isNot(contains(hidden)));
    }
  });

  test('showUrl false hides URL and cURL even on errors', () async {
    final logs = <String>[];
    final dio = _dio(
      _FixtureAdapter(401),
      SnapDioLogger(
        showUrl: false,
        showCurl: true,
        logPrint: (value) => logs.add(value.toString()),
      ),
    );
    await expectLater(
        dio.get<dynamic>('/private-path'), throwsA(isA<DioException>()));
    expect(logs, hasLength(2));
    expect(logs.first, contains('[http-request] [GET]'));
    expect(logs.last, contains('[http-error] [GET] [Status: 401]'));
    expect(logs.join('\n'), isNot(contains('private-path')));
    expect(logs.join('\n'), isNot(contains('curl -i')));
  });

  test('cancelled requests omit raw reasons, body and cURL', () {
    final token = CancelToken();
    final request = RequestOptions(
      path: 'https://example.test/check',
      data: {'visible': 'do-not-log'},
      cancelToken: token,
    );
    final message = SnapDioErrorHandler(
      dioException: DioException(
        requestOptions: request,
        type: DioExceptionType.cancel,
        message: 'fixture-private-reason',
      ),
      showCurl: true,
      requestData: true,
    ).generateTextMessage();
    expect(message, contains('CANCELLED'));
    expect(message, isNot(contains('fixture-private-reason')));
    expect(message, isNot(contains('do-not-log')));
    expect(message, isNot(contains('curl -i')));
    expect(token.isCancelled, isFalse);
  });

  for (final status in [200, 401]) {
    test('printer errors cannot change a $status transport outcome', () async {
      final adapter = _FixtureAdapter(status);
      final calls = <String>[];
      final dio = _dio(
        adapter,
        SnapDioLogger(logPrint: (value) {
          calls.add(value.toString());
          throw StateError('printer failed');
        }),
      );
      final body = {
        'password': 'fixture-body-secret',
        'items': [
          {'name': 'public'}
        ],
      };
      final original = jsonDecode(jsonEncode(body));
      final pending = dio.post<dynamic>('/check', data: body);
      if (status == 200) {
        final response = await pending;
        expect(response.statusCode, 200);
        expect(response.data, {
          'token': 'fixture-response-secret',
          'visible': 'fixture-response-public',
        });
        expect(response.headers['set-cookie'], ['fixture-cookie-secret']);
      } else {
        await expectLater(
          pending,
          throwsA(isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.response?.statusCode, 'status', 401)
              .having((e) => e.response?.data, 'response body', {
            'token': 'fixture-response-secret',
            'visible': 'fixture-response-public',
          }).having((e) => e.response?.headers['set-cookie'], 'response cookie',
                  ['fixture-cookie-secret'])),
        );
      }
      expect(calls, hasLength(2));
      expect(calls.first, contains('[http-request] [POST]'));
      final outcome = status == 200 ? 'http-response' : 'http-error';
      expect(calls.last, contains('[$outcome] [POST] [Status: $status]'));
      expect(adapter.fetchCount, 1);
      expect(adapter.observedBody, original);
      expect(body, original);
    });

    test('disabled logger is silent for $status but transports unchanged',
        () async {
      final logs = <String>[];
      final adapter = _FixtureAdapter(status);
      final dio = _dio(
        adapter,
        SnapDioLogger(
          enabled: false,
          requestHeaders: true,
          requestData: true,
          responseHeaders: true,
          responseData: true,
          showCurl: true,
          logPrint: (value) => logs.add(value.toString()),
        ),
      );
      final body = {'password': 'fixture-body-secret', 'visible': 'public'};
      final original = jsonDecode(jsonEncode(body));
      final pending = dio.post<dynamic>('/check', data: body);
      if (status == 200) {
        final response = await pending;
        expect(response.statusCode, status);
        expect(response.data['token'], 'fixture-response-secret');
      } else {
        await expectLater(
          pending,
          throwsA(isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.badResponse)
              .having((e) => e.response?.statusCode, 'status', status)
              .having((e) => e.response?.data['token'], 'response token',
                  'fixture-response-secret')),
        );
      }
      expect(logs, isEmpty);
      expect(adapter.fetchCount, 1);
      expect(adapter.observedBody, original);
      expect(body, original);
    });
  }

  test('cURL uses shell-safe quoting and excludes disabled bodies', () {
    final options = RequestOptions(
      path: 'https://example.test/check',
      method: 'POST',
      data: {'name': "O'Brien", 'password': 'fixture-secret'},
      headers: {'Authorization': 'fixture-header-secret'},
    );
    final curl = CurlUtils.generateCurl(
      options,
      includeBody: true,
      includeHeaders: true,
    );
    expect(curl, contains('--data-raw'));
    expect(curl, contains(SnapLogPrivacy.masked));
    expect(curl, contains("'\"'\"'"));
    expect(curl, isNot(contains('fixture-secret')));
    expect(curl, isNot(contains('fixture-header-secret')));
    final minimal = CurlUtils.generateCurl(options);
    expect(minimal, isNot(contains('Authorization')));
    expect(minimal, isNot(contains('--data-raw')));
    expect(minimal, contains('body omitted'));
  });
}
