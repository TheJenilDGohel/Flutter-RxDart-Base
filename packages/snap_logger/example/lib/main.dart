import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snap_logger/snap_logger.dart';

void main() {
  runApp(const SnapLoggerExampleApp());
}

class SnapLoggerExampleApp extends StatelessWidget {
  const SnapLoggerExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SnapLogger Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2962FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SnapLoggerHomePage(),
    );
  }
}

class SnapLoggerHomePage extends StatefulWidget {
  const SnapLoggerHomePage({super.key});

  @override
  State<SnapLoggerHomePage> createState() => _SnapLoggerHomePageState();
}

class _SnapLoggerHomePageState extends State<SnapLoggerHomePage> {
  late final Dio _dio;
  late final Dio _dioDefaultPrinter;

  final List<String> _capturedOutput = [];
  bool _isLoading = false;
  String _lastStatus = 'Tap any button below to emit logs or test Dio APIs.';

  @override
  void initState() {
    super.initState();

    final baseOptions = BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    );

    _dio = Dio(baseOptions);
    _dioDefaultPrinter = Dio(baseOptions);

    if (kDebugMode) {
      _dio.interceptors.add(
        SnapDioLogger(
          requestHeaders: true,
          requestData: true,
          responseHeaders: false,
          responseData: true,
          showCurl: true,
          logPrint: (object) {
            final line = object.toString();
            debugPrint(line);
            _appendPreview(line);
          },
        ),
      );

      // Uses SnapDioLogger's default chunked debugPrint to verify
      // Android logcat truncation protection on large payloads.
      _dioDefaultPrinter.interceptors.add(
        SnapDioLogger(
          requestHeaders: false,
          requestData: false,
          responseHeaders: false,
          responseData: true,
          showCurl: true,
        ),
      );
    }
  }

  static final _ansiRegex = RegExp(r'\x1B\[[0-9;]*m');

  void _appendPreview(String text) {
    if (!mounted) return;
    final clean = text.replaceAll(_ansiRegex, '');
    setState(() {
      _capturedOutput.add(clean);
      if (_capturedOutput.length > 60) {
        _capturedOutput.removeRange(0, _capturedOutput.length - 60);
      }
    });
  }

  void _logConsole(String label, String message, LogType type) {
    snapLog(message, logType: type);
    setState(() {
      _lastStatus = 'Logged [$label]: $message';
    });
    _appendPreview('[${type.name.toUpperCase()}] $message');
  }

  void _triggerHandledError() {
    try {
      throw StateError('Simulated checkout failure (orderId: #4092)');
    } catch (error, stackTrace) {
      snapLog('$error', logType: LogType.error, stackTrace: stackTrace);
      setState(() {
        _lastStatus = 'Logged [ERROR] with boxed stack trace';
      });
      _appendPreview('[ERROR] $error');
    }
  }

  Future<void> _runGetPost() async {
    setState(() {
      _isLoading = true;
      _lastStatus = 'GET /posts/1 ...';
    });
    try {
      final response = await _dio.get<Map<String, dynamic>>('/posts/1');
      final title = response.data?['title'] ?? '';
      snapLog('GET /posts/1 -> ${response.statusCode}', logType: LogType.info);
      setState(() {
        _lastStatus = 'GET /posts/1 -> ${response.statusCode}: "$title"';
      });
    } catch (error, stackTrace) {
      snapLog('$error', logType: LogType.error, stackTrace: stackTrace);
      setState(() => _lastStatus = 'GET /posts/1 failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runCreatePost() async {
    setState(() {
      _isLoading = true;
      _lastStatus = 'POST /posts ...';
    });
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/posts',
        data: {
          'title': 'SnapLogger Dio Test',
          'body': 'Testing POST request, JSON body, and cURL generation.',
          'userId': 1,
        },
      );
      snapLog(
        'POST /posts -> ${response.statusCode} (id: ${response.data?['id']})',
        logType: LogType.info,
      );
      setState(() {
        _lastStatus =
            'POST /posts -> ${response.statusCode} (created id: ${response.data?['id']})';
      });
    } catch (error, stackTrace) {
      snapLog('$error', logType: LogType.error, stackTrace: stackTrace);
      setState(() => _lastStatus = 'POST /posts failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runNotFoundError() async {
    setState(() {
      _isLoading = true;
      _lastStatus = 'GET /posts/999999 (404 test) ...';
    });
    try {
      await _dio.get<dynamic>('/posts/999999');
    } on DioException catch (error, stackTrace) {
      snapLog(
        'Expected 404 caught: ${error.response?.statusCode}',
        logType: LogType.error,
        stackTrace: stackTrace,
      );
      setState(() {
        _lastStatus =
            'GET /posts/999999 -> ${error.response?.statusCode ?? 'Error'} (logged)';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runLargePayload() async {
    setState(() {
      _isLoading = true;
      _lastStatus = 'GET /comments (large payload test) ...';
    });
    try {
      final response = await _dioDefaultPrinter.get<List<dynamic>>('/comments');
      final count = response.data?.length ?? 0;
      snapLog(
        'Large payload test complete: $count comments printed via default debugPrint',
        logType: LogType.production,
      );
      setState(() {
        _lastStatus =
            'GET /comments -> ${response.statusCode} ($count items; check logcat!)';
      });
      _appendPreview(
        '[LARGE PAYLOAD] GET /comments -> $count items (printed to logcat via default chunked debugPrint)',
      );
    } catch (error, stackTrace) {
      snapLog('$error', logType: LogType.error, stackTrace: stackTrace);
      setState(() => _lastStatus = 'GET /comments failed: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('snap_logger Demo'),
        backgroundColor: scheme.primaryContainer,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (_isLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Icon(Icons.bolt, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _lastStatus,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Console Logs (snapLog)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () => _logConsole(
                  'DEBUG',
                  'Fetching filtered items: featured=true',
                  LogType.debug,
                ),
                child: const Text('Debug Log'),
              ),
              FilledButton.tonal(
                onPressed: () => _logConsole(
                  'INFO',
                  'User navigated to /checkout',
                  LogType.info,
                ),
                child: const Text('Info Log'),
              ),
              FilledButton.tonal(
                onPressed: () => _logConsole(
                  'PROD',
                  'Analytics session initialized',
                  LogType.production,
                ),
                child: const Text('Production Log'),
              ),
              FilledButton.tonal(
                onPressed: _triggerHandledError,
                child: const Text('Error + Trace'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Dio Network Interceptor (Dummy APIs)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: _isLoading ? null : _runGetPost,
                child: const Text('GET /posts/1'),
              ),
              FilledButton(
                onPressed: _isLoading ? null : _runCreatePost,
                child: const Text('POST /posts'),
              ),
              FilledButton(
                onPressed: _isLoading ? null : _runNotFoundError,
                child: const Text('GET 404 Error'),
              ),
              FilledButton(
                onPressed: _isLoading ? null : _runLargePayload,
                child: const Text('Large Payload (500 items)'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Log Preview',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton(
                onPressed: () => setState(_capturedOutput.clear),
                child: const Text('Clear'),
              ),
            ],
          ),
          Container(
            height: 240,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _capturedOutput.isEmpty
                ? const Center(
                    child: Text(
                      'Logs and Dio cURL output will appear here\n(and in Android logcat / console).',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  )
                : ListView.builder(
                    itemCount: _capturedOutput.length,
                    itemBuilder: (_, index) => Text(
                      _capturedOutput[index],
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Color(0xFF38BDF8),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
