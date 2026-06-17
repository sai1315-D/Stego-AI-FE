import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:stego_cyber_shield/core/constants.dart';
import 'package:stego_cyber_shield/core/api_client.dart';
import 'package:stego_cyber_shield/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final _apiClient = ApiClient();
  final _storage = const FlutterSecureStorage();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<void> loadSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      if (token != null) {
        final id = await _storage.read(key: AppConstants.userIdKey) ?? '';
        final name = await _storage.read(key: AppConstants.userNameKey) ?? '';
        final email = await _storage.read(key: AppConstants.userEmailKey) ?? '';
        
        _currentUser = UserModel(id: id, name: name, email: email);
      }
    } catch (e) {
      _errorMessage = "Failed to load session details.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final response = await _apiClient.post('/auth/login', {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        // Save to secure storage
        await _storage.write(key: AppConstants.tokenKey, value: data['access_token']);
        await _storage.write(key: AppConstants.userIdKey, value: data['user_id']);
        await _storage.write(key: AppConstants.userNameKey, value: data['name']);
        await _storage.write(key: AppConstants.userEmailKey, value: data['email']);

        _currentUser = UserModel.fromJson(data);
        return true;
      } else {
        final errorMsg = jsonDecode(response.body)['detail'] ?? 'Login failed.';
        _errorMessage = errorMsg;
        return false;
      }
    } catch (e) {
      _errorMessage = "Unable to connect to server. Check server status.";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String name, String email, String password, String confirmPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.post('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        // Save credentials
        await _storage.write(key: AppConstants.tokenKey, value: data['access_token']);
        await _storage.write(key: AppConstants.userIdKey, value: data['user_id']);
        await _storage.write(key: AppConstants.userNameKey, value: data['name']);
        await _storage.write(key: AppConstants.userEmailKey, value: data['email']);

        _currentUser = UserModel.fromJson(data);
        return true;
      } else {
        final errorMsg = jsonDecode(response.body)['detail'] ?? 'Registration failed.';
        _errorMessage = errorMsg;
        return false;
      }
    } catch (e) {
      _errorMessage = "Server connection lost. Try again later.";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    _currentUser = null;
    notifyListeners();
  }
}
