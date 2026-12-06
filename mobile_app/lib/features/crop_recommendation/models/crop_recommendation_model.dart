class CropRecommendationItem {
  const CropRecommendationItem({
    required this.cropName,
    required this.suitabilityScore,
    required this.suitabilityStatus,
    required this.reasons,
    required this.suitableSeason,
    required this.waterRequirement,
    required this.growingDuration,
  });

  factory CropRecommendationItem.fromJson(Map<String, dynamic> json) =>
      CropRecommendationItem(
        cropName: json['crop_name'] as String? ?? 'Crop',
        suitabilityScore: (json['suitability_score'] as num?)?.toInt() ?? 0,
        suitabilityStatus: json['suitability_status'] as String? ?? 'Consider',
        reasons: (json['reasons'] as List<dynamic>? ?? const [])
            .map((reason) => reason.toString())
            .toList(growable: false),
        suitableSeason: json['suitable_season'] as String? ?? 'Not provided',
        waterRequirement:
            json['water_requirement'] as String? ?? 'Not provided',
        growingDuration: json['growing_duration'] as String? ?? 'Not provided',
      );

  final String cropName;
  final int suitabilityScore;
  final String suitabilityStatus;
  final List<String> reasons;
  final String suitableSeason;
  final String waterRequirement;
  final String growingDuration;
}

class CropRecommendationModel {
  const CropRecommendationModel({
    required this.farmName,
    required this.farmLocation,
    required this.estimationStatus,
    required this.recommendations,
    required this.dataNote,
    required this.methodNote,
  });

  factory CropRecommendationModel.fromJson(Map<String, dynamic> json) =>
      CropRecommendationModel(
        farmName: json['farm_name'] as String? ?? 'Farm',
        farmLocation:
            json['farm_location'] as String? ?? 'Location unavailable',
        estimationStatus:
            json['estimation_status'] as String? ?? 'Smart Crop Recommendation',
        recommendations: (json['recommendations'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(CropRecommendationItem.fromJson)
            .toList(growable: false),
        dataNote: json['data_note'] as String?,
        methodNote: json['method_note'] as String? ?? '',
      );

  final String farmName;
  final String farmLocation;
  final String estimationStatus;
  final List<CropRecommendationItem> recommendations;
  final String? dataNote;
  final String methodNote;
}
