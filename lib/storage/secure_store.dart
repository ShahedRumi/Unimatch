import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

class SecureStore {
  static const _storage = FlutterSecureStorage();

  static const _kToken = "token";
  static const _kUser = "user";

  // Token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _kToken, value: token);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _kToken);
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: _kToken);
  }

  // User
  static Future<void> saveUser(User user) async {
    await _storage.write(key: _kUser, value: jsonEncode(user.toJson()));
  }

  static Future<User?> getUser() async {
    final raw = await _storage.read(key: _kUser);
    if (raw == null) return null;
    return User.fromJson(jsonDecode(raw));
  }

  static Future<void> clearUser() async {
    await _storage.delete(key: _kUser);
  }

  // Logout
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
