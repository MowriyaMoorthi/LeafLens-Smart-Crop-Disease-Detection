class QrPayloadModel {
  final String qrData;
  final String type;
  final String targetId;
  final String title;
  final String subtitle;
  final Map<String, dynamic> metadata;

  const QrPayloadModel({
    required this.qrData,
    required this.type,
    required this.targetId,
    required this.title,
    required this.subtitle,
    this.metadata = const {},
  });

  factory QrPayloadModel.fromJson(Map<String, dynamic> json) {
    return QrPayloadModel(
      qrData: (json['qr_data'] ?? '').toString(),
      type: (json['type'] ?? 'farm').toString(),
      targetId: (json['target_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      metadata: json['metadata'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['metadata'])
          : const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'qr_data': qrData,
      'type': type,
      'target_id': targetId,
      'title': title,
      'subtitle': subtitle,
      'metadata': metadata,
    };
  }
}

