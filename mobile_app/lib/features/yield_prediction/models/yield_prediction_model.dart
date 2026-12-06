class YieldFactor {
  const YieldFactor({
    required this.name,
    required this.impact,
    required this.detail,
  });

  factory YieldFactor.fromJson(Map<String, dynamic> json) => YieldFactor(
    name: json['name'] as String? ?? 'Factor',
    impact: json['impact'] as String? ?? 'neutral',
    detail: json['detail'] as String? ?? '',
  );

  final String name;
  final String impact;
  final String detail;
}

class YieldPredictionModel {
  const YieldPredictionModel({
    required this.farmName,
    required this.cropName,
    required this.farmAreaAcres,
    required this.plantingDate,
    required this.currentGrowthStage,
    required this.growthProgressPercent,
    required this.estimatedYield,
    required this.yieldUnit,
    required this.expectedHarvestPeriod,
    required this.estimationStatus,
    required this.factors,
    required this.methodNote,
  });

  factory YieldPredictionModel.fromJson(Map<String, dynamic> json) {
    final rawFactors = json['factors'] as List<dynamic>? ?? const [];
    return YieldPredictionModel(
      farmName: json['farm_name'] as String? ?? 'Farm',
      cropName: json['crop_name'] as String? ?? 'Crop',
      farmAreaAcres: (json['farm_area_acres'] as num?)?.toDouble() ?? 0,
      plantingDate: json['planting_date'] as String?,
      currentGrowthStage:
          json['current_growth_stage'] as String? ?? 'Unavailable',
      growthProgressPercent: (json['growth_progress_percent'] as num?)
          ?.toDouble(),
      estimatedYield: (json['estimated_yield'] as num?)?.toDouble() ?? 0,
      yieldUnit: json['yield_unit'] as String? ?? 'tonnes',
      expectedHarvestPeriod:
          json['expected_harvest_period'] as String? ?? 'Not provided',
      estimationStatus:
          json['estimation_status'] as String? ?? 'Baseline prediction',
      factors: rawFactors
          .whereType<Map<String, dynamic>>()
          .map(YieldFactor.fromJson)
          .toList(growable: false),
      methodNote: json['method_note'] as String? ?? '',
    );
  }

  final String farmName;
  final String cropName;
  final double farmAreaAcres;
  final String? plantingDate;
  final String currentGrowthStage;
  final double? growthProgressPercent;
  final double estimatedYield;
  final String yieldUnit;
  final String expectedHarvestPeriod;
  final String estimationStatus;
  final List<YieldFactor> factors;
  final String methodNote;
}
