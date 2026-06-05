import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';
import '../storage/secure_store.dart';

class ApiClient {
  final _base = ApiConfig.baseUrl;

  Uri _uri(String path) => Uri.parse("$_base$path");

  Future<http.Response> get(String path, {bool auth = false}) async {
    final headers = <String, String>{"Content-Type": "application/json"};

    if (auth) {
      final token = await SecureStore.getToken();
      if (token != null) headers["Authorization"] = "Bearer $token";
    }

    return http.get(_uri(path), headers: headers);
  }

  Future<http.Response> post(String path, Map<String, dynamic> body,
      {bool auth = false}) async {
    final headers = <String, String>{"Content-Type": "application/json"};

    if (auth) {
      final token = await SecureStore.getToken();
      if (token != null) headers["Authorization"] = "Bearer $token";
    }

    return http.post(
      _uri(path),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  Future<http.Response> put(String path, Map<String, dynamic> body,
      {bool auth = false}) async {
    final headers = <String, String>{"Content-Type": "application/json"};

    if (auth) {
      final token = await SecureStore.getToken();
      if (token != null) headers["Authorization"] = "Bearer $token";
    }

    return http.put(
      _uri(path),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  Future<http.Response> delete(String path, {bool auth = false}) async {
    final headers = <String, String>{"Content-Type": "application/json"};

    if (auth) {
      final token = await SecureStore.getToken();
      if (token != null) headers["Authorization"] = "Bearer $token";
    }

    return http.delete(_uri(path), headers: headers);
  }
}
