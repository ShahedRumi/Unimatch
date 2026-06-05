import 'dart:convert';
import '../models/application.dart';
import 'api_client.dart';

class ApplicationApi {
  final _c = ApiClient();

  // POST /api/applications
  Future<Application> create(Map<String, dynamic> payload) async {
    final res = await _c.post('/api/applications', payload, auth: true);
    final data = jsonDecode(res.body);

    if (res.statusCode != 201) {
      throw Exception(data['message'] ?? 'Application create failed');
    }

    return Application.fromJson(data);
  }

  // ✅ GET /api/applications/me
  Future<List<Application>> myApplications() async {
    final res = await _c.get('/api/applications/me', auth: true);
    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Failed to load my applications');
    }

    final list = (data as List?) ?? [];
    return list.map((e) => Application.fromJson(e)).toList();
  }

  // ✅ GET /api/applications/me/:id
  Future<Application> myApplicationById(String id) async {
    final res = await _c.get('/api/applications/me/$id', auth: true);
    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Failed to load application');
    }

    return Application.fromJson(data);
  }

  // ✅ GET /api/applications/me/check/:universityId
  Future<Map<String, dynamic>> checkMyByUniversity(String universityId) async {
    final res = await _c.get(
      '/api/applications/me/check/$universityId',
      auth: true,
    );
    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Check failed');
    }

    return data; // {applied: bool, application: {...} or null}
  }
}
