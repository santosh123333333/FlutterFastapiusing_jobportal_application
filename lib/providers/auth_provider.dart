
import 'package:flutter/material.dart';
import 'package:rojgar/services/auth_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool isLoggedIn = false;
  bool isLoading = false;

  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();

    isLoggedIn =
        prefs.getString('access_token')?.isNotEmpty ?? false;

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      await AuthService.login(email, password);
      isLoggedIn = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();

    try {
      await AuthService.logout();
    } catch (e) {
      debugPrint('Logout API error: $e');
    } finally {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('access_token');
      await prefs.remove('refresh_token');

      isLoggedIn = false;
      isLoading = false;

      notifyListeners();
    }
  }
}
