import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Pembungkus http: base URL, token Bearer, JSON, dan pesan error yang ramah.
class ApiClient {
  ApiClient({required this.baseUrl});

  final String baseUrl;
  String? token;

  /// Dipanggil saat server menjawab 401 padahal sudah punya token (token kedaluwarsa).
  void Function()? onUnauthorized;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path) =>
      _send(() => http.get(_uri(path), headers: _headers));

  Future<dynamic> post(String path, [Object? body]) => _send(() => http.post(
        _uri(path),
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ));

  Future<dynamic> put(String path, Object body) => _send(() => http.put(
        _uri(path),
        headers: _headers,
        body: jsonEncode(body),
      ));

  Future<dynamic> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers));

  Future<dynamic> _send(Future<http.Response> Function() call) async {
    try {
      final res = await call().timeout(const Duration(seconds: 15));
      return _handle(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Coba lagi.');
    } catch (_) {
      throw ApiException(
        'Tidak bisa terhubung ke server. Pastikan server menyala dan berada di jaringan yang sama.',
      );
    }
  }

  dynamic _handle(http.Response res) {
    dynamic body;
    if (res.body.isNotEmpty) {
      try {
        body = jsonDecode(utf8.decode(res.bodyBytes));
      } catch (_) {
        body = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return body;

    if (res.statusCode == 401 && token != null) onUnauthorized?.call();
    throw ApiException(_message(body, res.statusCode), res.statusCode);
  }

  String _message(dynamic body, int code) {
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
      final msg = body['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return 'Terjadi kesalahan ($code)';
  }
}
