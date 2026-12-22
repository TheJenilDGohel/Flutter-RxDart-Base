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

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    observed = options;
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
    final sanitized = privacy.sanitizeBody(input).toString();
    expect(sanitized, contains('public'));
    expect(sanitized, contains(SnapLogPrivacy.masked));
    expect(sanitized, isNot(contains('fixture-access-secret')));
    expect(sanitized, isNot(contains('fixture-customer-secret')));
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
    final body = privacy.sanitizeBody(form).toString();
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
    final body = {'password': 'fixture-body-secret', 'visible': 'public'};
    final response = await dio.post<dynamic>(
      '/check',
      data: body,
      queryParameters: {'token': 'fixture-query-secret'},
    );
    final output = logs.join('\n');
    for (final secret in [
      'fixture-auth-secret',
      'fixture-body-secret',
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
    expect(adapter.observed!.data, body);
    expect(adapter.observed!.headers['authorization'],
        'Bearer fixture-auth-secret');
    expect(adapter.observed!.queryParameters['token'], 'fixture-query-secret');
    expect(response.data['token'], 'fixture-response-secret');
    expect(body['password'], 'fixture-body-secret');
    dio.close();
  });

  test('default error path does not expose headers, body or cURL', () async {
    final logs = <String>[];
    final dio = _dio(
      _FixtureAdapter(401),
      SnapDioLogger(logPrint: (value) => logs.add(value.toString())),
    );
    await expectLater(
      dio.post<dynamic>(
        '/check',
        data: {'visible': 'fixture-request-body'},
        queryParameters: {'token': 'fixture-query-secret'},
      ),
      throwsA(isA<DioException>()),
    );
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
    dio.close();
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
    expect(logs.join('\n'), isNot(contains('private-path')));
    expect(logs.join('\n'), isNot(contains('curl -i')));
    dio.close();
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

  test('printer errors cannot break successful network calls', () async {
    final dio = _dio(
      _FixtureAdapter(200),
      SnapDioLogger(logPrint: (_) => throw StateError('printer failed')),
    );
    expect((await dio.get<dynamic>('/check')).statusCode, 200);
    dio.close();
  });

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
