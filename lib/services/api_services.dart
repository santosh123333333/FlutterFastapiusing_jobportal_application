import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiService {
  static dynamic decode(String body) {
    if (body.isEmpty) return null;

    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  static Future<Map<String, String>> headers({
    bool authenticated = false,
  }) async {
    final result = <String, String>{
      'Content-Type': 'application/json',
    };

    if (authenticated) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token != null && token.isNotEmpty) {
        result['Authorization'] = 'Bearer $token';
      }
    }

    return result;
  }

  static dynamic handleResponse(http.Response response) {
    final data = decode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    final message = data is Map
        ? data['detail'] ?? data['message'] ?? 'Request failed'
        : 'Request failed: ${response.statusCode}';

    throw Exception(message);
  }

  static Future<dynamic> get(
    String path, {
    bool authenticated = false,
  }) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await headers(authenticated: authenticated),
    );

    return handleResponse(response);
  }

  static Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await headers(authenticated: authenticated),
      body: jsonEncode(body),
    );

    return handleResponse(response);
  }

  static Future<dynamic> put(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await headers(authenticated: authenticated),
      body: jsonEncode(body),
    );

    return handleResponse(response);
  }

  static Future<dynamic> patch(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) async {
    final response = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await headers(authenticated: authenticated),
      body: jsonEncode(body),
    );

    return handleResponse(response);
  }

  static Future<dynamic> delete(
    String path, {
    bool authenticated = false,
  }) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await headers(authenticated: authenticated),
    );

    return handleResponse(response);
  }
}