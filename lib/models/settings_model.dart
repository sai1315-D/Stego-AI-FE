class SettingsModel {
  final bool notificationsEnabled;
  final bool alertSoundEnabled;
  final bool backgroundScanEnabled;
  final bool autoScanEnabled;
  final bool darkMode;

  SettingsModel({
    required this.notificationsEnabled,
    required this.alertSoundEnabled,
    required this.backgroundScanEnabled,
    required this.autoScanEnabled,
    required this.darkMode,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      notificationsEnabled: json['notifications_enabled'] ?? true,
      alertSoundEnabled: json['alert_sound_enabled'] ?? true,
      backgroundScanEnabled: json['background_scan_enabled'] ?? true,
      autoScanEnabled: json['auto_scan_enabled'] ?? true,
      darkMode: json['dark_mode'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notifications_enabled': notificationsEnabled,
      'alert_sound_enabled': alertSoundEnabled,
      'background_scan_enabled': backgroundScanEnabled,
      'auto_scan_enabled': autoScanEnabled,
      'dark_mode': darkMode,
    };
  }

  SettingsModel copyWith({
    bool? notificationsEnabled,
    bool? alertSoundEnabled,
    bool? backgroundScanEnabled,
    bool? autoScanEnabled,
    bool? darkMode,
  }) {
    return SettingsModel(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      alertSoundEnabled: alertSoundEnabled ?? this.alertSoundEnabled,
      backgroundScanEnabled: backgroundScanEnabled ?? this.backgroundScanEnabled,
      autoScanEnabled: autoScanEnabled ?? this.autoScanEnabled,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}
