import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:uiet_papers/models/paper.dart';

const String BACKEND_URL = String.fromEnvironment('VITE_BACKEND_URL', defaultValue: 'http://localhost:8081');

class ApiService {
  static Future<List<Paper>> fetchPapers(Map<String, String> filters) async {
    final params = filters.entries.where((e) => e.value.isNotEmpty).map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
    final uri = Uri.parse('$BACKEND_URL/api/papers${params.isEmpty ? '' : '?$params'}');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((e) => Paper.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to fetch papers: ${res.statusCode}');
  }

  static Future<String> uploadPaper({required Map<String, dynamic> meta, required String filePath}) async {
    final uri = Uri.parse('$BACKEND_URL/api/upload');
    final req = http.MultipartRequest('POST', uri);
    req.fields['meta'] = json.encode(meta);
    req.files.add(await http.MultipartFile.fromPath('file', filePath, contentType: MediaType('application', 'pdf')));
    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode >= 200 && resp.statusCode < 300) return 'success';
    return resp.body.isNotEmpty ? resp.body : 'Upload failed';
  }
}
