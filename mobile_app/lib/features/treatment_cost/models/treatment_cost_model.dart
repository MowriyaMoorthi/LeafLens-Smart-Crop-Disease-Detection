class TreatmentCostModel {
  const TreatmentCostModel({
    required this.status,
    required this.message,
    required this.farmName,
    required this.cropName,
    required this.farmAreaAcres,
    required this.currencySymbol,
    required this.pricingStatus,
    required this.disclaimer,
    required this.diagnosis,
    required this.treatment,
    required this.cost,
  });

  factory TreatmentCostModel.fromJson(Map<String, dynamic> json) {
    final diagnosis = json['diagnosis'];
    final treatment = json['treatment'];
    final cost = json['cost'];
    return TreatmentCostModel(
      status: json['status'] as String? ?? 'no_diagnosis',
      message: json['message'] as String? ?? '',
      farmName: json['farm_name'] as String? ?? 'Farm',
      cropName: json['crop_name'] as String? ?? 'Crop',
      farmAreaAcres: (json['farm_area_acres'] as num?)?.toDouble() ?? 0,
      currencySymbol: json['currency_symbol'] as String? ?? '₹',
      pricingStatus: json['pricing_status'] as String? ?? 'Estimated prices',
      disclaimer: json['disclaimer'] as String? ?? '',
      diagnosis: diagnosis is Map<String, dynamic> ? diagnosis : null,
      treatment: treatment is Map<String, dynamic> ? treatment : null,
      cost: cost is Map<String, dynamic> ? cost : null,
    );
  }

  final String status;
  final String message;
  final String farmName;
  final String cropName;
  final double farmAreaAcres;
  final String currencySymbol;
  final String pricingStatus;
  final String disclaimer;
  final Map<String, dynamic>? diagnosis;
  final Map<String, dynamic>? treatment;
  final Map<String, dynamic>? cost;

  bool get hasEstimate => status == 'estimated' && cost != null;
}
