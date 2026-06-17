import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/providers/auth_provider.dart';
import 'package:stego_cyber_shield/providers/settings_provider.dart';
import 'package:stego_cyber_shield/services/background_monitoring.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().fetchSettings();
    });
  }

  void _handleLogout() async {
    final auth = context.read<AuthProvider>();
    await auth.logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SYSTEM CONTROL CENTRE'),
      ),
      body: settingsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Cybersecurity preferences header
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Text(
                    'SECURITY PREFERENCES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                ),
                
                // Background service switch
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: settings.backgroundScanEnabled,
                        title: const Text('Background Monitoring', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        subtitle: const Text('Actively watch folders for new uploads', style: TextStyle(fontSize: 12, color: Colors.white60)),
                        secondary: const Icon(Icons.security, color: AppTheme.primaryBlue),
                        activeColor: AppTheme.accentCyan,
                        onChanged: (val) async {
                          if (val) {
                            // Prompt permissions first
                            await BackgroundMonitoringService.requestPermissions();
                            await BackgroundMonitoringService.initializeService();
                          }
                          settingsProvider.updateSetting(backgroundScanEnabled: val);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.autoScanEnabled,
                        title: const Text('Automatic Quarantine', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        subtitle: const Text('Instantly analyze files on detection', style: TextStyle(fontSize: 12, color: Colors.white60)),
                        secondary: const Icon(Icons.radar, color: AppTheme.primaryBlue),
                        activeColor: AppTheme.accentCyan,
                        onChanged: (val) {
                          settingsProvider.updateSetting(autoScanEnabled: val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Notifications header
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Text(
                    'NOTIFICATION PREFERENCES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                ),
                
                // Alert switches
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: settings.notificationsEnabled,
                        title: const Text('Push Alerts', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        subtitle: const Text('Notify on threat scanning completions', style: TextStyle(fontSize: 12, color: Colors.white60)),
                        secondary: const Icon(Icons.notifications_active, color: AppTheme.primaryBlue),
                        activeColor: AppTheme.accentCyan,
                        onChanged: (val) {
                          settingsProvider.updateSetting(notificationsEnabled: val);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.alertSoundEnabled,
                        title: const Text('Audible Warning Sounds', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        subtitle: const Text('Play warning beeps and emergency buzzer alarms', style: TextStyle(fontSize: 12, color: Colors.white60)),
                        secondary: const Icon(Icons.volume_up, color: AppTheme.primaryBlue),
                        activeColor: AppTheme.accentCyan,
                        onChanged: (val) {
                          settingsProvider.updateSetting(alertSoundEnabled: val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Interface header
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Text(
                    'INTERFACE STYLING',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                ),

                // Dark mode card
                Card(
                  child: SwitchListTile(
                    value: settings.darkMode,
                    title: const Text('Dark Cybersecurity UI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    subtitle: const Text('Use energy-efficient layout coloring', style: TextStyle(fontSize: 12, color: Colors.white60)),
                    secondary: const Icon(Icons.dark_mode, color: AppTheme.primaryBlue),
                    activeColor: AppTheme.accentCyan,
                    onChanged: (val) {
                      settingsProvider.updateSetting(darkMode: val);
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Logout action
                ElevatedButton.icon(
                  onPressed: _handleLogout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.dangerRed,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text('TERMINATE AUTH SESSION'),
                ),
              ],
            ),
    );
  }
}
