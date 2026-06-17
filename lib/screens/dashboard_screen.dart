import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/providers/scan_provider.dart';
import 'package:stego_cyber_shield/providers/auth_provider.dart';
import 'package:stego_cyber_shield/screens/threat_detection_screen.dart';
import 'package:stego_cyber_shield/screens/scan_history_screen.dart';
import 'package:stego_cyber_shield/screens/settings_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _views = [
    const DashboardView(),
    const ThreatDetectionScreen(),
    const ScanHistoryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _views,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.darkSurface,
        selectedItemColor: AppTheme.accentCyan,
        unselectedItemColor: Colors.white30,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard, color: AppTheme.accentCyan),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.radar),
            activeIcon: Icon(Icons.radar, color: AppTheme.accentCyan),
            label: 'Manual Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_toggle_off),
            activeIcon: Icon(Icons.history, color: AppTheme.accentCyan),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings, color: AppTheme.accentCyan),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanProvider>().fetchDashboardStats();
    });
  }

  Future<void> _refresh() async {
    await context.read<ScanProvider>().fetchDashboardStats();
  }

  @override
  Widget build(BuildContext context) {
    final scanProvider = context.watch<ScanProvider>();
    final auth = context.watch<AuthProvider>();

    // Pie chart slices representing threat percentages
    List<PieChartSectionData> _getPieChartSections() {
      final total = scanProvider.totalScans;
      if (total == 0) {
        return [
          PieChartSectionData(
            color: Colors.white10,
            value: 100,
            title: 'No Data',
            radius: 40,
            titleStyle: const TextStyle(color: Colors.white30, fontSize: 12),
          )
        ];
      }
      return [
        PieChartSectionData(
          color: AppTheme.safeGreen,
          value: scanProvider.safeFiles.toDouble(),
          title: '${((scanProvider.safeFiles / total) * 100).toInt()}%',
          radius: 40,
          titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
        ),
        PieChartSectionData(
          color: AppTheme.warningOrange,
          value: scanProvider.suspiciousFiles.toDouble(),
          title: '${((scanProvider.suspiciousFiles / total) * 100).toInt()}%',
          radius: 40,
          titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
        ),
        PieChartSectionData(
          color: AppTheme.dangerRed,
          value: scanProvider.dangerousFiles.toDouble(),
          title: '${((scanProvider.dangerousFiles / total) * 100).toInt()}%',
          radius: 40,
          titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
        ),
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('CYBER SHIELD ACTIVE'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refresh,
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // System Banner status with pulsing radar indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.radar, color: AppTheme.accentCyan),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Active Protection Status',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            scanProvider.systemStatus,
                            style: const TextStyle(color: Colors.white54, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Aggregated cards grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard('TOTAL FILES SCANNED', scanProvider.totalScans.toString(), Icons.folder, AppTheme.primaryBlue),
                  _buildStatCard('SAFE FILES', scanProvider.safeFiles.toString(), Icons.check_circle_outline, AppTheme.safeGreen),
                  _buildStatCard('SUSPICIOUS ITEMS', scanProvider.suspiciousFiles.toString(), Icons.warning_amber_rounded, AppTheme.warningOrange),
                  _buildStatCard('DANGEROUS DETECTED', scanProvider.dangerousFiles.toString(), Icons.gpp_bad, AppTheme.dangerRed),
                ],
              ),
              const SizedBox(height: 24),

              // Risk distribution charts card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        'Risk Density Share',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 160,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 4,
                            centerSpaceRadius: 40,
                            sections: _getPieChartSections(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Legend
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildLegendItem('Safe', AppTheme.safeGreen),
                          const SizedBox(width: 16),
                          _buildLegendItem('Suspicious', AppTheme.warningOrange),
                          const SizedBox(width: 16),
                          _buildLegendItem('Dangerous', AppTheme.dangerRed),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Recent Alerts section
              const Text(
                'CRITICAL THREAT LOGS',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.accentCyan, letterSpacing: 1.2),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: scanProvider.recentAlerts.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Center(
                            child: Text(
                              'Zero threat alerts logged.',
                              style: TextStyle(color: Colors.white30),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: scanProvider.recentAlerts.length,
                          itemBuilder: (context, index) {
                            final alert = scanProvider.recentAlerts[index];
                            final isDangerous = alert['threat_level'] == 'DANGEROUS';
                            return ListTile(
                              leading: Icon(
                                isDangerous ? Icons.gpp_bad : Icons.warning,
                                color: isDangerous ? AppTheme.dangerRed : AppTheme.warningOrange,
                              ),
                              title: Text(alert['file_name'] ?? 'Unknown File', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                              subtitle: Text(alert['description'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Text(
                  value,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.white30, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
