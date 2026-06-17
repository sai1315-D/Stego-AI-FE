import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/providers/scan_provider.dart';
import 'package:stego_cyber_shield/providers/settings_provider.dart';
import 'package:stego_cyber_shield/models/scan_model.dart';
import 'package:stego_cyber_shield/services/notification_service.dart';
import 'package:stego_cyber_shield/screens/threat_report_screen.dart';

class ThreatDetectionScreen extends StatefulWidget {
  const ThreatDetectionScreen({super.key});

  @override
  State<ThreatDetectionScreen> createState() => _ThreatDetectionScreenState();
}

class _ThreatDetectionScreenState extends State<ThreatDetectionScreen> with SingleTickerProviderStateMixin {
  File? _selectedFile;
  String? _fileType;
  bool _isScanning = false;
  ScanModel? _scanResult;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'bmp', 'wav', 'mp3', 'mp4', 'avi', 'pdf', 'docx', 'txt'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        final ext = result.files.single.extension?.toLowerCase();
        
        if (['jpg', 'png', 'bmp'].contains(ext)) {
          _fileType = 'Image';
        } else if (['wav', 'mp3'].contains(ext)) {
          _fileType = 'Audio';
        } else if (['mp4', 'avi'].contains(ext)) {
          _fileType = 'Video';
        } else if (['pdf', 'docx', 'txt'].contains(ext)) {
          _fileType = 'Document';
        }
        _scanResult = null; // Clear previous results
      });
    }
  }

  Future<void> _startScan() async {
    if (_selectedFile == null || _fileType == null) return;

    setState(() {
      _isScanning = true;
      _animationController.repeat();
    });

    final scanProvider = context.read<ScanProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    
    // Call manual scan API
    final result = await scanProvider.scanFile(_selectedFile!, _fileType!);

    setState(() {
      _isScanning = false;
      _animationController.stop();
      _scanResult = result;
    });

    if (result != null) {
      // Trigger warning beep or emergency alarm if suspicious/dangerous
      if (result.riskLevel == 'DANGEROUS' || result.riskLevel == 'SUSPICIOUS') {
        NotificationService().showThreatAlert(
          title: result.riskLevel == 'DANGEROUS' ? '🚨 Extreme Threat Logged' : '⚠️ Suspicious File Logged',
          body: 'Security Scan completed for ${result.fileName}',
          riskLevel: result.riskLevel,
          soundEnabled: settingsProvider.settings.alertSoundEnabled,
        );
      }
    }
  }

  Color _getRiskColor(String level) {
    switch (level) {
      case 'DANGEROUS':
        return AppTheme.dangerRed;
      case 'SUSPICIOUS':
        return AppTheme.warningOrange;
      default:
        return AppTheme.safeGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MANUAL THREAT DISCOVERY'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Target File Card Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_upload_outlined, size: 48, color: AppTheme.accentCyan),
                    const SizedBox(height: 12),
                    Text(
                      _selectedFile == null ? 'Select Target Media' : _selectedFile!.path.split('/').last,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    if (_fileType != null)
                      Chip(
                        label: Text(_fileType!.toUpperCase()),
                        backgroundColor: AppTheme.primaryBlue.withOpacity(0.2),
                        side: BorderSide.none,
                      ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isScanning ? null : _pickFile,
                      icon: const Icon(Icons.folder_open),
                      label: const Text('BROWSE STORAGE'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Scanning Animation / Trigger Button
            if (_selectedFile != null && _scanResult == null)
              Center(
                child: _isScanning
                    ? RotationTransition(
                        turns: _animationController,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.accentCyan, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accentCyan.withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: const Icon(Icons.radar, size: 60, color: AppTheme.accentCyan),
                        ),
                      )
                    : SizedBox(
                        width: 200,
                        child: ElevatedButton(
                          onPressed: _startScan,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentCyan),
                          child: const Text('LAUNCH SCAN'),
                        ),
                      ),
              ),

            // Scan Results Panel
            if (_scanResult != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('SCAN CONCLUSION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getRiskColor(_scanResult!.riskLevel).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _getRiskColor(_scanResult!.riskLevel)),
                            ),
                            child: Text(
                              _scanResult!.riskLevel,
                              style: TextStyle(
                                color: _getRiskColor(_scanResult!.riskLevel),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30),
                      Text(
                        _scanResult!.description,
                        style: const TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      
                      // Threat probability progress bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('AI Threat Probability', style: TextStyle(color: Colors.white60)),
                          Text('${_scanResult!.riskScore}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: _scanResult!.riskScore / 100,
                        backgroundColor: AppTheme.darkBackground,
                        valueColor: AlwaysStoppedAnimation<Color>(_getRiskColor(_scanResult!.riskLevel)),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      const SizedBox(height: 24),
                      
                      if (_scanResult!.riskLevel != 'SAFE')
                        ElevatedButton.icon(
                          onPressed: () {
                            NotificationService().stopAlarms();
                          },
                          icon: const Icon(Icons.volume_off),
                          label: const Text('SILENCE ALARMS'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.darkBackground),
                        ),
                      const SizedBox(height: 12),
                      
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ThreatReportScreen(scanId: _scanResult!.id),
                            ),
                          );
                        },
                        child: const Text('VIEW REPORT DETAILS'),
                      ),
                    ],
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
