import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:stego_cyber_shield/core/constants.dart';
import 'package:stego_cyber_shield/core/api_client.dart';
import 'package:stego_cyber_shield/services/notification_service.dart';

class BackgroundMonitoringService {
  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: 'threat_danger_channel',
        initialNotificationTitle: 'AI Cyber Shield',
        initialNotificationContent: 'Monitoring directories for steganographic threats...',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: (service) {},
        onBackground: (service) => false,
      ),
    );
    
    await service.startService();
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    
    final notificationService = NotificationService();
    await notificationService.init();
    
    final apiClient = ApiClient();
    final storage = const FlutterSecureStorage();
    
    // Set of scanned file paths to avoid double scans
    final Set<String> scannedFiles = {};

    // Periodically query folders for new files (polling combined with monitoring)
    Timer.periodic(const Duration(seconds: 10), (timer) async {
      final token = await storage.read(key: AppConstants.tokenKey);
      if (token == null) return; // User is logged out, skip scanning

      for (var path in AppConstants.monitoredDirectories) {
        final directory = Directory(path);
        if (await directory.exists()) {
          try {
            final List<FileSystemEntity> entities = directory.listSync(recursive: false);
            for (var entity in entities) {
              if (entity is File && !scannedFiles.contains(entity.path)) {
                scannedFiles.add(entity.path);
                
                final String extension = entity.path.split('.').last.toLowerCase();
                String? fileType;
                
                if (['jpg', 'png', 'bmp'].contains(extension)) {
                  fileType = 'image';
                } else if (['wav', 'mp3'].contains(extension)) {
                  fileType = 'audio';
                } else if (['mp4', 'avi'].contains(extension)) {
                  fileType = 'video';
                } else if (['pdf', 'docx', 'txt'].contains(extension)) {
                  fileType = 'document';
                }
                
                if (fileType != null) {
                  // Run API upload in background
                  _scanNewFile(apiClient, entity, fileType, notificationService);
                }
              }
            }
          } catch (e) {
            // Read permission restrictions or system file locks
          }
        }
      }
    });
  }

  static void _scanNewFile(
    ApiClient apiClient,
    File file,
    String fileType,
    NotificationService notificationService,
  ) async {
    try {
      final endpoint = '/scan/$fileType';
      final stream = await apiClient.uploadFile(endpoint, file, 'file');
      
      // Parse response manually in background service
      final body = await stream.stream.bytesToString();
      final Map<String, dynamic> data = jsonDecode(body);
      
      final String riskLevel = data['risk_level'] ?? 'SAFE';
      final String fileName = file.path.split('/').last;
      
      if (riskLevel == 'DANGEROUS' || riskLevel == 'SUSPICIOUS') {
        notificationService.showThreatAlert(
          title: riskLevel == 'DANGEROUS' 
              ? '🚨 Emergency: Dangerous Payload' 
              : '⚠️ Warning: Suspicious File',
          body: 'Threat hidden inside $fileName. Risk score: ${data['risk_score']}%. Please quarantine.',
          riskLevel: riskLevel,
          soundEnabled: true,
        );
      }
    } catch (e) {
      // Backend connectivity issues in background task
    }
  }

  static Future<void> requestPermissions() async {
    await Permission.notification.request();
    if (await Permission.storage.request().isGranted) {
      // Storage access allowed
    }
    
    // For Android 11+ storage monitors, direct the user to ALL FILES ACCESS setting if required
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.request().isGranted) {
        // High level external storage allowed
      }
    }
  }
}
