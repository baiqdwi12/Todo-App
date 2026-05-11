import 'package:flutter/material.dart';
import '../Models/User.dart';
import '../Services/Auth_Service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _accessToken;
  String? _refreshToken;
  final AuthService _authService = AuthService();

  User? get user => _user;
  String? get accessToken => _accessToken;
  bool get isAuthenticated => _user != null && _accessToken != null;

  Future<String?> login(String username, String password) async {
    final response = await _authService.login(username, password);
    if (response.containsKey('tokens')) {
      _user = User.fromJson(response['user']);
      _accessToken = response['tokens']['access'];
      _refreshToken = response['tokens']['refresh'];
      await _authService.saveToken(_accessToken!, _refreshToken!);
      notifyListeners();
      return null;
    } else if (response.containsKey('detail')) {
      return response['detail'];
    } else if (response.containsKey('non_field_errors')) {
      return response['non_field_errors'][0];
    } else {
      return 'Login failed';
    }
  }

  Future<String?> register(String username, String email, String password, String role) async {
    final response = await _authService.register(username, email, password, role);
    if (response.containsKey('tokens')) {
      _user = User.fromJson(response['user']);
      _accessToken = response['tokens']['access'];
      _refreshToken = response['tokens']['refresh'];
      await _authService.saveToken(_accessToken!, _refreshToken!);
      notifyListeners();
      return null;
    } else if (response.containsKey('detail')) {
      return response['detail'];
    } else if (response.containsKey('non_field_errors')) {
      return response['non_field_errors'][0];
    } else {
      return 'Registration failed';
    }
  }

  void logout() async {
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    await _authService.logout();
    notifyListeners();
  }

  void updateUser(User updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }
}
