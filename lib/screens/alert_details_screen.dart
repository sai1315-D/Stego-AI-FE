import 'package:flutter/material.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/services/notification_service.dart';

class AlertDetailsScreen extends StatelessWidget {
  final String fileName;
  final String threatLevel;
  final int riskScore;
  final String description;
  final String path;

  const AlertDetailsScreen({
    super.key,
    required this.fileName,
    required this.threatLevel,
    required this.riskScore,
    required this.description,
    required this.path,
  });

  Color _getSeverityColor() {
    return threatLevel == 'DANGEROUS' ? AppTheme.dangerRed : AppTheme.warningOrange;
  }

  @override
  Widget build(BuildContext context) {
    final severityColor = _getSeverityColor();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRITICAL SECURITY ALERT'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            
            // Pulsing Alarm Icon
            Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: severityColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: severityColor, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: severityColor.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Icon(
                  threatLevel == 'DANGEROUS' ? Icons.gpp_bad : Icons.warning_rounded,
                  size: 80,
                  color: severityColor,
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // Severity Label
            Text(
              '${threatLevel.toUpperCase()} THREAT ISOLATED',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: severityColor,
              ),
            ),
            const SizedBox(height: 16),
            
            // Description Panel
            Card(
              color: AppTheme.darkSurface,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('FILE TARGET DETAIL', style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(fileName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('Location: $path', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    const Divider(height: 30),
                    const Text('THREAT EXPLANATION', style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
                    ),
                    const Divider(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Calculated Threat Rating', style: TextStyle(color: Colors.white54)),
                        Text('$riskScore%', style: TextStyle(fontWeight: FontWeight.bold, color: severityColor, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            // Action Controls
            ElevatedButton.icon(
              onPressed: () {
                // Stop buzzer immediately
                NotificationService().stopAlarms();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Warning buzzer muted.')),
                );
              },
              icon: const Icon(Icons.volume_off),
              label: const Text('MUTE BUZZER ALARM'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.darkSurface),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                NotificationService().stopAlarms();
                // Perform local quarantine/delete action mock
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('File quarantined successfully: $fileName'),
                    backgroundColor: AppTheme.safeGreen,
                  ),
                );
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.dangerRed),
              child: const Text('QUARANTINE & DISMISS'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                NotificationService().stopAlarms();
                Navigator.of(context).pop();
              },
              child: const Text('DISMISS ALERT', style: TextStyle(color: Colors.white30)),
            ),
          ],
        ),
      ),
    );
  }
}
