import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stego_cyber_shield/providers/auth_provider.dart';
import 'package:stego_cyber_shield/providers/settings_provider.dart';
import 'package:stego_cyber_shield/core/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
    
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Load session and global configurations
    final auth = context.read<AuthProvider>();
    final settings = context.read<SettingsProvider>();
    
    await Future.wait([
      auth.loadSession(),
      settings.fetchSettings(),
      Future.delayed(const Duration(seconds: 2)), // Minimum show duration for splash animation
    ]);

    if (mounted) {
      if (auth.isAuthenticated) {
        Navigator.of(context).pushReplacementNamed('/dashboard');
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.darkBackground, Color(0xFF020617)],
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _animation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryBlue.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlue.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.security,
                    size: 80,
                    color: AppTheme.accentCyan,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'CYBER SHIELD',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 3.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'AI-POWERED STEGO DETECTION',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryBlue.withOpacity(0.8),
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 48),
                const SizedBox(
                  width: 150,
                  child: LinearProgressIndicator(
                    backgroundColor: AppTheme.darkSurface,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentCyan),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
