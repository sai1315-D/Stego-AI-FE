import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:stego_cyber_shield/core/constants.dart';

class ApiClient {
  final _storage = const FlutterSecureStorage();
  final http.Client _client = http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> get(String path) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    final headers = await _getHeaders();
    return await _client.get(uri, headers: headers);
  }

  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    final headers = await _getHeaders();
    return await _client.post(uri, headers: headers, body: jsonEncode(body));
  }

  Future<http.Response> delete(String path) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    final headers = await _getHeaders();
    return await _client.delete(uri, headers: headers);
  }

  Future<http.StreamedResponse> uploadFile(String path, File file, String fileField) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    final token = await _storage.read(key: AppConstants.tokenKey);
    
    final request = http.MultipartRequest('POST', uri);
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    
    request.files.add(await http.MultipartFile.fromPath(fileField, file.path));
    return await request.send();
  }
}
