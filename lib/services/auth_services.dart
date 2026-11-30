import 'package:http/http.dart' as http;
import 'package:rojgar/config/api_config.dart';
import 'package:rojgar/services/api_services.dart';
import 'package:shared_preferences/shared_preferences.dart';



class AuthService {
  static Future<dynamic> register(
    Map<String, dynamic> data,
  ) {
    return ApiService.post(
      '${ApiConfig.auth}/register',
      data,
    );
  }

  static Future<String> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.auth}/login'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'username': email,
        'password': password,
      },
    );

    final data = ApiService.handleResponse(response);

    final token = data is Map
        ? data['access_token']?.toString()
        : data?.toString();

    if (token == null || token.isEmpty || token == 'null') {
      throw Exception('Access token not received');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);

    return token;
  }

  static Future<void> logout() async {
    try {
      await ApiService.post(
        '${ApiConfig.auth}/logout',
        {},
        authenticated: true,
      );
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
    }
  }

  static Future<dynamic> getMe() {
    return ApiService.get(
      '${ApiConfig.auth}/me',
      authenticated: true,
    );
  }

  static Future<dynamic> changePassword(
    String oldPassword,
    String newPassword,
  ) {
    return ApiService.put(
      '${ApiConfig.auth}/change-password',
      {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
      authenticated: true,
    );
  }
}