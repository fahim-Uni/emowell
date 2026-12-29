import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import 'api_constants.dart';

void _log(String message) {
  developer.log('ApiService: $message', name: 'EmoWell');
}

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  final http.Client _client = http.Client();

  // Render free tier can take a while to cold start, so allow extra headroom.
  static const Duration _timeout = Duration(seconds: 120);

  Uri _uri(String path) => Uri.parse('${ApiConstants.baseUrl}$path');

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  /// Best-effort warm-up ping for the Render free-tier cold start.
  /// Returns the server's `message` field, or null if the response
  /// doesn't match the expected shape.
  Future<String?> home() async {
    final data = await get(ApiConstants.home);
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    return null;
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final stopwatch = Stopwatch()..start();
    final uri = _uri(path);
    final bodyLog = body == null ? '' : ' body=${jsonEncode(body)}';
    _log('$method $path -> ${uri.host}${uri.path}$bodyLog');
    try {
      final response =
          await _request(method, uri, body).timeout(_timeout);
      return _decode(response, path, stopwatch);
    } on TimeoutException {
      _log('$method $path -> TIMEOUT after ${_timeout.inSeconds}s '
          '(server may still be cold starting)');
      throw const ApiException(
        null,
        'The server is taking too long to respond. Please try again.',
      );
    } on ApiException catch (e) {
      _log('$method $path -> ApiException(${e.statusCode}) '
          'in ${stopwatch.elapsedMilliseconds}ms: ${e.message}');
      rethrow;
    } on http.ClientException catch (e) {
      _log('$method $path -> ClientException '
          'in ${stopwatch.elapsedMilliseconds}ms: $e '
          '(on web this usually means the browser blocked the request '
          'because the backend is missing CORS headers)');
      throw const ApiException(
        null,
        'The browser blocked the request to the server (CORS). '
        'Please enable CORS on the backend and try again.',
      );
    } catch (e) {
      _log('$method $path -> error in ${stopwatch.elapsedMilliseconds}ms: $e');
      throw const ApiException(
        null,
        'Could not reach the server. Please check your connection.',
      );
    }
  }

  Future<http.Response> _request(
    String method,
    Uri uri,
    Map<String, dynamic>? body,
  ) {
    switch (method) {
      case 'GET':
        return _client.get(uri);
      case 'POST':
        return _client.post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        );
      default:
        throw ArgumentError('Unsupported HTTP method: $method');
    }
  }

  dynamic _decode(http.Response response, String path, Stopwatch stopwatch) {
    final body = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      _log('$path -> HTTP ${response.statusCode} '
          'in ${stopwatch.elapsedMilliseconds}ms '
          'body=${_truncate(body)}');
      if (body.isEmpty) return null;
      return jsonDecode(body);
    }
    final message = _errorMessage(body, response.statusCode);
    _log('$path -> non-2xx HTTP ${response.statusCode}: ${_truncate(body)}');
    throw ApiException(response.statusCode, message);
  }

  String _truncate(String text, [int maxLength = 2000]) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}... '
        '(${text.length - maxLength} more chars)';
  }

  String _errorMessage(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      final detail = decoded['detail'];
      if (detail is String && detail.isNotEmpty) {
        return detail;
      }
      if (detail is List && detail.isNotEmpty) {
        final messages = detail
            .whereType<Map>()
            .map((e) => e['msg'])
            .whereType<String>()
            .where((m) => m.isNotEmpty)
            .toList();
        if (messages.isNotEmpty) return messages.join(', ');
      }
    } catch (_) {}
    return 'Something went wrong (HTTP $statusCode). Please try again.';
  }
}
