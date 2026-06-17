import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:stego_cyber_shield/core/theme.dart';
import 'package:stego_cyber_shield/providers/scan_provider.dart';
import 'package:stego_cyber_shield/screens/threat_report_screen.dart';

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  final _searchController = TextEditingController();
  String _selectedFileType = 'All';
  String _selectedRiskLevel = 'All';

  final List<String> _fileTypes = ['All', 'Image', 'Audio', 'Video', 'Document'];
  final List<String> _riskLevels = ['All', 'Safe', 'Suspicious', 'Dangerous'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScanProvider>().fetchScanHistory();
    });
  }

  void _onFilterChanged() {
    context.read<ScanProvider>().fetchScanHistory(
      query: _searchController.text,
      fileType: _selectedFileType,
      riskLevel: _selectedRiskLevel,
    );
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
    final scanProvider = context.watch<ScanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('DATABASE LOG HISTORIES'),
      ),
      body: Column(
        children: [
          // Search & Filter header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by file name...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onFilterChanged();
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) => _onFilterChanged(),
                ),
                const SizedBox(height: 12),
                
                // Dropdowns Filters
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedFileType,
                        decoration: const InputDecoration(
                          labelText: 'File Format',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: _fileTypes.map((type) {
                          return DropdownMenuItem(value: type, child: Text(type));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedFileType = val);
                            _onFilterChanged();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedRiskLevel,
                        decoration: const InputDecoration(
                          labelText: 'Risk Level',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: _riskLevels.map((lvl) {
                          return DropdownMenuItem(value: lvl, child: Text(lvl));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedRiskLevel = val);
                            _onFilterChanged();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Divider(),

          // History list
          Expanded(
            child: scanProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : scanProvider.history.isEmpty
                    ? const Center(
                        child: Text(
                          'No threat logs match filters.',
                          style: TextStyle(color: Colors.white30, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        itemCount: scanProvider.history.length,
                        itemBuilder: (context, index) {
                          final item = scanProvider.history[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getRiskColor(item.riskLevel).withOpacity(0.15),
                                child: Icon(
                                  item.fileType == 'image'
                                      ? Icons.image
                                      : item.fileType == 'audio'
                                          ? Icons.audiotrack
                                          : item.fileType == 'video'
                                              ? Icons.videocam
                                              : Icons.description,
                                  color: _getRiskColor(item.riskLevel),
                                ),
                              ),
                              title: Text(
                                item.fileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              subtitle: Text(
                                '${item.fileType.toUpperCase()} • ${DateFormat('yyyy-MM-dd HH:mm').format(item.createdAt)}',
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getRiskColor(item.riskLevel).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: _getRiskColor(item.riskLevel).withOpacity(0.5)),
                                    ),
                                    child: Text(
                                      '${item.riskScore}%',
                                      style: TextStyle(
                                        color: _getRiskColor(item.riskLevel),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppTheme.dangerRed),
                                    onPressed: () async {
                                      final success = await scanProvider.deleteHistoryRecord(item.id);
                                      if (mounted && success) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Log deleted successfully.')),
                                        );
                                      }
                                    },
                                  )
                                ],
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ThreatReportScreen(scanId: item.id),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
