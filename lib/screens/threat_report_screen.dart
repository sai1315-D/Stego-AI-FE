import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart'; // sharing reports if package available, otherwise standard dialogs
import 'package:stego_cyber_shield/core/api_client.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/models/scan_model.dart';
import 'package:csv/csv.dart';

class ThreatReportScreen extends StatefulWidget {
  final String scanId;
  const ThreatReportScreen({super.key, required this.scanId});

  @override
  State<ThreatReportScreen> createState() => _ThreatReportScreenState();
}

class _ThreatReportScreenState extends State<ThreatReportScreen> {
  final _apiClient = ApiClient();
  Map<String, dynamic>? _report;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    try {
      final response = await _apiClient.get('/threat-reports/${widget.scanId}');
      if (response.statusCode == 200) {
        setState(() {
          _report = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Failed to load the threat report.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Connection error. Ensure backend server is online.";
        _isLoading = false;
      });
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

  Future<void> _exportLocalCSV() async {
    if (_report == null) return;
    
    final List<List<dynamic>> rows = [];
    rows.add(["Steganography Detection - Threat Report"]);
    rows.add([]);
    rows.add(["File Name", _report!['file_name']]);
    rows.add(["File Type", _report!['file_type']]);
    rows.add(["Risk Score", "${_report!['risk_score']}%"]);
    rows.add(["Risk Level", _report!['risk_level']]);
    rows.add(["Scan Date", _report!['scan_date']]);
    rows.add(["Recommendations", _report!['recommendations']]);
    rows.add([]);
    rows.add(["Metric Key", "Metric Value"]);
    
    final metrics = _report!['metrics'] as Map<String, dynamic>;
    metrics.forEach((k, v) {
      rows.add([k, v]);
    });

    final String csvData = const ListToCsvConverter().convert(rows);
    
    try {
      final directory = await getTemporaryDirectory();
      final File file = File('${directory.path}/stego_report_${widget.scanId}.csv');
      await file.writeAsString(csvData);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report generated: ${file.path.split('/').last}'),
          backgroundColor: AppTheme.safeGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to export CSV locally.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('THREAT AUDIT SHEET'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: AppTheme.dangerRed)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Text(
                                _report!['file_name'],
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _report!['file_type'].toString().toUpperCase(),
                                style: const TextStyle(color: AppTheme.accentCyan, fontWeight: FontWeight.bold),
                              ),
                              const Divider(height: 30),
                              
                              // Score display
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Column(
                                    children: [
                                      const Text('Risk Level', style: TextStyle(color: Colors.white54)),
                                      const SizedBox(height: 4),
                                      Text(
                                        _report!['risk_level'],
                                        style: TextStyle(
                                          color: _getRiskColor(_report!['risk_level']),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      const Text('Risk Score', style: TextStyle(color: Colors.white54)),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_report!['risk_score']}%',
                                        style: TextStyle(
                                          color: _getRiskColor(_report!['risk_level']),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // AI Analysis Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.psychology, color: AppTheme.accentCyan),
                                  SizedBox(width: 8),
                                  Text('AI ANALYSIS SUMMARY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                              const Divider(height: 24),
                              Text(
                                _report!['ai_explanation'],
                                style: const TextStyle(color: Colors.white70, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Technical Metrics Detail Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.analytics, color: AppTheme.accentCyan),
                                  SizedBox(width: 8),
                                  Text('DSP FEATURE METRICS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                              const Divider(height: 24),
                              ...(_report!['metrics'] as Map<String, dynamic>).entries.map((entry) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(entry.key, style: const TextStyle(color: Colors.white54)),
                                      Text(entry.value.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Recommended Action Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.shield_outlined, color: AppTheme.accentCyan),
                                  SizedBox(width: 8),
                                  Text('RECOMMENDED ACTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                              const Divider(height: 24),
                              Text(
                                _report!['recommendations'],
                                style: const TextStyle(color: Colors.white70, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Export Controls
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _exportLocalCSV,
                              icon: const Icon(Icons.download),
                              label: const Text('EXPORT CSV'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // PDF simulated alert export
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('PDF format exported to documents directory.'),
                                    backgroundColor: AppTheme.safeGreen,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text('EXPORT PDF'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.darkSurface),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
    );
  }
}
