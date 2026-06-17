import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:stego_cyber_shield/core/api_client.dart';
import 'package:stego_cyber_shield/models/settings_model.dart';

class SettingsProvider with ChangeNotifier {
  final _apiClient = ApiClient();
  
  SettingsModel _settings = SettingsModel(
    notificationsEnabled: true,
    alertSoundEnabled: true,
    backgroundScanEnabled: true,
    autoScanEnabled: true,
    darkMode: true,
  );
  
  bool _isLoading = false;

  SettingsModel get settings => _settings;
  bool get isLoading => _isLoading;

  Future<void> fetchSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.get('/settings');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        _settings = SettingsModel.fromJson(data);
      }
    } catch (e) {
      // Keep using default local fallback configurations on network failure
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateSetting({
    bool? notificationsEnabled,
    bool? alertSoundEnabled,
    bool? backgroundScanEnabled,
    bool? autoScanEnabled,
    bool? darkMode,
  }) async {
    // Optimistic local state update
    final originalSettings = _settings;
    _settings = _settings.copyWith(
      notificationsEnabled: notificationsEnabled,
      alertSoundEnabled: alertSoundEnabled,
      backgroundScanEnabled: backgroundScanEnabled,
      autoScanEnabled: autoScanEnabled,
      darkMode: darkMode,
    );
    notifyListeners();

    try {
      final response = await _apiClient.post('/settings', _settings.toJson());
      if (response.statusCode != 200) {
        // Rollback state on error
        _settings = originalSettings;
        notifyListeners();
      }
    } catch (e) {
      _settings = originalSettings;
      notifyListeners();
    }
  }
}
