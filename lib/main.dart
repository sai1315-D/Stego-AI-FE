import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/providers/auth_provider.dart';
import 'package:stego_cyber_shield/providers/scan_provider.dart';
import 'package:stego_cyber_shield/providers/settings_provider.dart';
import 'package:stego_cyber_shield/screens/splash_screen.dart';
import 'package:stego_cyber_shield/screens/login_screen.dart';
import 'package:stego_cyber_shield/screens/register_screen.dart';
import 'package:stego_cyber_shield/screens/dashboard_screen.dart';
import 'package:stego_cyber_shield/services/notification_service.dart';
import 'package:stego_cyber_shield/services/background_monitoring.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notification channels
  final notificationService = NotificationService();
  await notificationService.init();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ScanProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const StegoCyberShieldApp(),
    ),
  );
}

class StegoCyberShieldApp extends StatelessWidget {
  const StegoCyberShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Read Settings to set Dark/Light Mode (we default to dark cybersecurity theme)
    final darkMode = context.watch<SettingsProvider>().settings.darkMode;

    return MaterialApp(
      title: 'AI Stego Threat Shield',
      debugShowCheckedModeBanner: false,
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      darkTheme: AppTheme.darkTheme,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        primarySwatch: Colors.blue,
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/dashboard': (_) => const DashboardScreen(),
      },
    );
  }
}
