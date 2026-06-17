import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:stego_cyber_shield/core/api_client.dart';
import 'package:stego_cyber_shield/models/scan_model.dart';

class ScanProvider with ChangeNotifier {
  final _apiClient = ApiClient();

  // Dashboard Stats
  int _totalScans = 0;
  int _totalThreats = 0;
  int _safeFiles = 0;
  int _suspiciousFiles = 0;
  int _dangerousFiles = 0;
  List<dynamic> _recentAlerts = [];
  String _systemStatus = 'ACTIVE';

  List<ScanModel> _history = [];
  bool _isLoading = false;
  String? _errorMessage;

  int get totalScans => _totalScans;
  int get totalThreats => _totalThreats;
  int get safeFiles => _safeFiles;
  int get suspiciousFiles => _suspiciousFiles;
  int get dangerousFiles => _dangerousFiles;
  List<dynamic> get recentAlerts => _recentAlerts;
  String get systemStatus => _systemStatus;
  
  List<ScanModel> get history => _history;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.get('/dashboard');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        _totalScans = data['total_files_scanned'] ?? 0;
        _totalThreats = data['total_threats_detected'] ?? 0;
        _safeFiles = data['safe_files'] ?? 0;
        _suspiciousFiles = data['suspicious_files'] ?? 0;
        _dangerousFiles = data['dangerous_files'] ?? 0;
        _recentAlerts = data['recent_alerts'] ?? [];
        _systemStatus = data['system_status'] ?? 'ACTIVE';
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to fetch dashboard metrics.';
      }
    } catch (e) {
      _errorMessage = 'Connection failure during dashboard refresh.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchScanHistory({String? query, String? fileType, String? riskLevel}) async {
    _isLoading = true;
    notifyListeners();

    try {
      String path = '/scan-history?';
      if (query != null && query.isNotEmpty) path += 'query=$query&';
      if (fileType != null && fileType != 'All') path += 'file_type=$fileType&';
      if (riskLevel != null && riskLevel != 'All') path += 'risk_level=$riskLevel&';

      final response = await _apiClient.get(path);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _history = data.map((json) => ScanModel.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load history list.';
      }
    } catch (e) {
      _errorMessage = 'Connection lost during history refresh.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ScanModel?> scanFile(File file, String fileType) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final endpoint = '/scan/${fileType.toLowerCase()}';
      final streamedResponse = await _apiClient.uploadFile(endpoint, file, 'file');
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final scanResult = ScanModel.fromJson(data);
        
        // Refresh local stats
        await fetchDashboardStats();
        return scanResult;
      } else {
        _errorMessage = jsonDecode(response.body)['detail'] ?? 'Scan failed.';
        return null;
      }
    } catch (e) {
      _errorMessage = 'Connection error during document scan upload.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteHistoryRecord(String scanId) async {
    try {
      final response = await _apiClient.delete('/scan-history/$scanId');
      if (response.statusCode == 200) {
        _history.removeWhere((item) => item.id == scanId);
        await fetchDashboardStats();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
