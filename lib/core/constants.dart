class AppConstants {
  // Use http://10.0.2.2:8000 for Android Emulator to connect to local host machine
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  // Secure storage keys
  static const String tokenKey = 'jwt_auth_token';
  static const String userIdKey = 'auth_user_id';
  static const String userNameKey = 'auth_user_name';
  static const String userEmailKey = 'auth_user_email';
  
  // Monitoring directories (standard relative or absolute roots on Android)
  static const List<String> monitoredDirectories = [
    '/storage/emulated/0/Download',
    '/storage/emulated/0/DCIM/Camera',
    '/storage/emulated/0/WhatsApp/Media/WhatsApp Documents',
    '/storage/emulated/0/WhatsApp/Media/WhatsApp Images',
    '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio',
    '/storage/emulated/0/WhatsApp/Media/WhatsApp Video',
    '/storage/emulated/0/Telegram/Telegram Documents',
    '/storage/emulated/0/Telegram/Telegram Audio',
    '/storage/emulated/0/Telegram/Telegram Video',
  ];
}
