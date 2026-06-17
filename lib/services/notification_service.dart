import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> init() async {
    // Android Initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) async {
        // Tap handler logic
      },
    );
  }

  Future<void> showThreatAlert({
    required String title,
    required String body,
    required String riskLevel,
    required bool soundEnabled,
  }) async {
    // 1. Android Specific Configuration
    // Assign danger levels to distinct OS sound channels/priorities
    AndroidNotificationDetails androidPlatformChannelSpecifics;

    if (riskLevel == 'DANGEROUS') {
      androidPlatformChannelSpecifics = const AndroidNotificationDetails(
        'threat_danger_channel',
        'Dangerous Threat Alerts',
        channelDescription: 'High risk hidden steganographic payload detected.',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );
      
      if (soundEnabled) {
        _playAlertSound('alerts/emergency_alarm.wav');
      }
    } else if (riskLevel == 'SUSPICIOUS') {
      androidPlatformChannelSpecifics = const AndroidNotificationDetails(
        'threat_warning_channel',
        'Suspicious Threat Alerts',
        channelDescription: 'Minor anomalies detected inside monitored directories.',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      );

      if (soundEnabled) {
        _playAlertSound('alerts/warning_beep.wav');
      }
    } else {
      androidPlatformChannelSpecifics = const AndroidNotificationDetails(
        'threat_safe_channel',
        'Safe Notifications',
        channelDescription: 'Informational logs regarding safe scans.',
        importance: Importance.low,
        priority: Priority.low,
      );
    }

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> _playAlertSound(String assetPath) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (e) {
      // Prevent crash if audio drivers are locked or file not found in test platforms
    }
  }

  Future<void> stopAlarms() async {
    await _audioPlayer.stop();
  }
}
