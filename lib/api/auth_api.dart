import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api.dart';
import '../models/user.dart';
import '../storage/secure_store.dart';
import 'api_client.dart';

class AuthApi {
  final _c = ApiClient();

  // =======================
  // LOGIN (JSON)
  // =======================
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final res = await _c.post("/api/users/login", {
      "email": email,
      "password": password,
    });

    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data["message"] ?? "Login failed");
    }

    final token = data["token"] as String?;
    final userJson = data["user"] as Map<String, dynamic>?;

    if (token == null || userJson == null) {
      throw Exception("Invalid login response from server");
    }

    if (userJson["_id"] == null && userJson["id"] != null) {
      userJson["_id"] = userJson["id"];
    }

    final user = User.fromJson(userJson);

    await SecureStore.saveToken(token);
    await SecureStore.saveUser(user);

    return user;
  }

  // =======================
  // REGISTER (JSON – no image)
  // =======================
  Future<User> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? country,
    String? region,
    String? address,
    String? sscResult,
    String? hscResult,
    String? goal,
  }) async {
    final res = await _c.post("/api/users/register", {
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "password": password,
      "country": country,
      "region": region,
      "address": address,
      "sscResult": sscResult,
      "hscResult": hscResult,
      "goal": goal,
    });

    final data = jsonDecode(res.body);

    if (res.statusCode != 201) {
      throw Exception(data["message"] ?? "Register failed");
    }

    final token = data["token"] as String?;
    final userJson = data["user"] as Map<String, dynamic>?;

    if (token == null || userJson == null) {
      throw Exception("Invalid register response from server");
    }

    if (userJson["_id"] == null && userJson["id"] != null) {
      userJson["_id"] = userJson["id"];
    }

    final user = User.fromJson(userJson);

    await SecureStore.saveToken(token);
    await SecureStore.saveUser(user);

    return user;
  }

  // =======================
  // REGISTER (MULTIPART – with image)
  // =======================
  Future<User> registerMultipart({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    File? profilePictureFile,
    String? country,
    String? region,
    String? address,
    String? sscResult,
    String? hscResult,
    String? goal,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/users/register');
    final req = http.MultipartRequest('POST', uri);

    req.fields['firstName'] = firstName;
    req.fields['lastName'] = lastName;
    req.fields['email'] = email;
    req.fields['password'] = password;

    if (country != null) req.fields['country'] = country;
    if (region != null) req.fields['region'] = region;
    if (address != null) req.fields['address'] = address;
    if (sscResult != null) req.fields['sscResult'] = sscResult;
    if (hscResult != null) req.fields['hscResult'] = hscResult;
    if (goal != null) req.fields['goal'] = goal;

    if (profilePictureFile != null) {
      req.files.add(
        await http.MultipartFile.fromPath(
          'profilePicture',
          profilePictureFile.path,
        ),
      );
    }

    final streamed = await req.send();
    final res = await http.Response.fromStream(streamed);
    final data = jsonDecode(res.body);

    if (res.statusCode != 201) {
      throw Exception(data['message'] ?? 'Register failed');
    }

    final token = data["token"] as String?;
    final userJson = data["user"] as Map<String, dynamic>?;

    if (token == null || userJson == null) {
      throw Exception("Invalid register response from server");
    }

    if (userJson["_id"] == null && userJson["id"] != null) {
      userJson["_id"] = userJson["id"];
    }

    final user = User.fromJson(userJson);

    await SecureStore.saveToken(token);
    await SecureStore.saveUser(user);

    return user;
  }

  // =======================
  // LOGOUT
  // =======================
  Future<void> logout() async {
    await SecureStore.clearAll();
  }
}
