class QrResolveResult {
  final bool isValid;
  final String type;
  final String targetId;
  final String title;
  final String subtitle;
  final Map<String, dynamic> details;

  const QrResolveResult({
    required this.isValid,
    required this.type,
    required this.targetId,
    required this.title,
    required this.subtitle,
    this.details = const {},
  });

  factory QrResolveResult.fromJson(Map<String, dynamic> json) {
    return QrResolveResult(
      isValid: json['is_valid'] == true,
      type: (json['type'] ?? '').toString(),
      targetId: (json['target_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      details: json['details'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['details'])
          : const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_valid': isValid,
      'type': type,
      'target_id': targetId,
      'title': title,
      'subtitle': subtitle,
      'details': details,
    };
  }
}

