class ScanModel {
  final String id;
  final String fileName;
  final String fileType;
  final double threatProbability;
  final int riskScore;
  final String riskLevel;
  final String description;
  final Map<String, dynamic> metrics;
  final DateTime createdAt;

  ScanModel({
    required this.id,
    required this.fileName,
    required this.fileType,
    required this.threatProbability,
    required this.riskScore,
    required this.riskLevel,
    required this.description,
    required this.metrics,
    required this.createdAt,
  });

  factory ScanModel.fromJson(Map<String, dynamic> json) {
    return ScanModel(
      id: json['id'] ?? '',
      fileName: json['file_name'] ?? '',
      fileType: json['file_type'] ?? '',
      threatProbability: (json['threat_probability'] ?? 0.0).toDouble(),
      riskScore: json['risk_score'] ?? 0,
      riskLevel: json['risk_level'] ?? 'SAFE',
      description: json['description'] ?? '',
      metrics: json['scan_result'] ?? json['metrics'] ?? {},
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }
}
