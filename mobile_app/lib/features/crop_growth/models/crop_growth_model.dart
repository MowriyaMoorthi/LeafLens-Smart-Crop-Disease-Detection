class CropGrowthModel {
  const CropGrowthModel({
    required this.farmName,
    required this.cropName,
    required this.cropVariety,
    required this.plantingDate,
    required this.expectedHarvestDate,
    required this.daysSincePlanting,
    required this.totalDurationDays,
    required this.estimatedDaysRemaining,
    required this.growthProgressPercent,
    required this.currentGrowthStage,
    required this.timeline,
    required this.sourceNote,
    required this.dataNote,
  });

  factory CropGrowthModel.fromJson(Map<String, dynamic> json) {
    return CropGrowthModel(
      farmName: json['farm_name'] as String? ?? 'Farm',
      cropName: json['crop_name'] as String? ?? 'Crop',
      cropVariety: json['crop_variety'] as String? ?? 'Not provided',
      plantingDate: json['planting_date'] as String?,
      expectedHarvestDate: json['expected_harvest_date'] as String?,
      daysSincePlanting: (json['days_since_planting'] as num?)?.toInt(),
      totalDurationDays: (json['total_duration_days'] as num?)?.toInt(),
      estimatedDaysRemaining:
          (json['estimated_days_remaining'] as num?)?.toInt(),
      growthProgressPercent:
          (json['growth_progress_percent'] as num?)?.toDouble(),
      currentGrowthStage: json['current_growth_stage'] as String?,
      timeline: (json['timeline'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList(growable: false),
      sourceNote: json['source_note'] as String? ?? '',
      dataNote: json['data_note'] as String?,
    );
  }

  final String farmName;
  final String cropName;
  final String cropVariety;
  final String? plantingDate;
  final String? expectedHarvestDate;
  final int? daysSincePlanting;
  final int? totalDurationDays;
  final int? estimatedDaysRemaining;
  final double? growthProgressPercent;
  final String? currentGrowthStage;
  final List<Map<String, dynamic>> timeline;
  final String sourceNote;
  final String? dataNote;
}
