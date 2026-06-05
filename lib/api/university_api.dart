import 'dart:convert';
import '../models/university.dart';
import 'api_client.dart';

class UniversityApi {
  final _c = ApiClient();

  Future<List<University>> getAll() async {
    final res = await _c.get('/api/universities');
    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Failed to load universities');
    }

    final list = (data['universities'] as List?) ?? [];
    return list.map((e) => University.fromJson(e)).toList();
  }

  Future<List<University>> searchByName(String name) async {
    final res = await _c.get('/api/universities/search?name=${Uri.encodeComponent(name)}');
    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Search failed');
    }

    final list = (data['universities'] as List?) ?? [];
    return list.map((e) => University.fromJson(e)).toList();
  }

  Future<List<University>> filter({
    required String degree,
    String? location,
    String? ssc,
    String? hsc,
    String? english,
    String? bsc,
  }) async {
    final params = <String, String>{'degree': degree};

    if ((location ?? '').trim().isNotEmpty) params['location'] = location!.trim();
    if ((ssc ?? '').trim().isNotEmpty) params['ssc'] = ssc!.trim();
    if ((hsc ?? '').trim().isNotEmpty) params['hsc'] = hsc!.trim();
    if ((english ?? '').trim().isNotEmpty) params['english'] = english!.trim();
    if ((bsc ?? '').trim().isNotEmpty) params['bsc'] = bsc!.trim();

    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final res = await _c.get('/api/universities/filter?$query');
    final data = jsonDecode(res.body);

    if (res.statusCode != 200) {
      throw Exception(data['message'] ?? 'Filter failed');
    }

    final list = (data['universities'] as List?) ?? [];
    return list.map((e) => University.fromJson(e)).toList();
  }
}
