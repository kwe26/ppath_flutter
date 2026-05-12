import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_storage.dart';

class ApiException implements Exception {
  final int status;
  final String message;
  ApiException(this.status, this.message);
  @override
  String toString() => 'ApiException($status): $message';
}

class ApiClient {
  static String baseUrl = 'https://testserver.braintasticbrilliance.in';

  static Uri _u(String path, [Map<String, dynamic>? q]) {
    final cleanedPath = path.startsWith('/') ? path : '/$path';
    final url = '$baseUrl/api$cleanedPath';
    final uri = Uri.parse(url);
    if (q == null || q.isEmpty) return uri;
    final filtered = <String, String>{};
    q.forEach((k, v) {
      if (v != null) filtered[k] = '$v';
    });
    return uri.replace(queryParameters: filtered);
  }

  static Future<Map<String, String>> _headers({bool json = true}) async {
    final t = await AuthStorage.token();
    return {
      if (json) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  static dynamic _decode(http.Response r) {
    final ok = r.statusCode >= 200 && r.statusCode < 300;
    dynamic body;
    try {
      body = r.body.isEmpty ? null : jsonDecode(r.body);
    } catch (_) {
      body = r.body;
    }
    if (!ok) {
      String msg = 'Request failed';
      if (body is Map) {
        final d = body['detail'];
        if (d is String) msg = d;
        else if (d is List && d.isNotEmpty) {
          final f = d.first;
          if (f is Map && f['msg'] != null) msg = f['msg'].toString();
        }
      }
      throw ApiException(r.statusCode, msg);
    }
    return body;
  }

  static Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final r = await http.get(_u(path, query), headers: await _headers(json: false));
    return _decode(r);
  }

  static Future<dynamic> post(String path, [Object? body]) async {
    final r = await http.post(_u(path), headers: await _headers(),
        body: body == null ? null : jsonEncode(body));
    return _decode(r);
  }

  static Future<dynamic> put(String path, [Object? body]) async {
    final r = await http.put(_u(path), headers: await _headers(),
        body: body == null ? null : jsonEncode(body));
    return _decode(r);
  }

  static Future<dynamic> delete(String path) async {
    final r = await http.delete(_u(path), headers: await _headers(json: false));
    return _decode(r);
  }
}
