class FarmModel {
  const FarmModel({
    required this.id,
    required this.name,
    required this.location,
    required this.cropName,
    required this.cropVariety,
    required this.area,
    required this.plantingDate,
    required this.expectedHarvestDate,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.latitude,
    this.longitude,
  });

  factory FarmModel.fromJson(Map<String, dynamic> json) {
    return FarmModel(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      cropName: json['crop_name'] as String,
      cropVariety: json['crop_variety'] as String,
      area: (json['area'] as num).toDouble(),
      plantingDate: _parseDate(json['planting_date']),
      expectedHarvestDate: _parseDate(json['expected_harvest_date']),
      notes: json['notes'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  final String id;
  final String name;
  final String location;
  final String cropName;
  final String cropVariety;
  final double area;
  final DateTime? plantingDate;
  final DateTime? expectedHarvestDate;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double? latitude;
  final double? longitude;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'crop_name': cropName,
      'crop_variety': cropVariety,
      'area': area,
      'planting_date': plantingDate?.toIso8601String(),
      'expected_harvest_date': expectedHarvestDate?.toIso8601String(),
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  FarmModel copyWith({
    String? id,
    String? name,
    String? location,
    String? cropName,
    String? cropVariety,
    double? area,
    DateTime? plantingDate,
    DateTime? expectedHarvestDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? latitude,
    double? longitude,
  }) {
    return FarmModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      cropName: cropName ?? this.cropName,
      cropVariety: cropVariety ?? this.cropVariety,
      area: area ?? this.area,
      plantingDate: plantingDate ?? this.plantingDate,
      expectedHarvestDate: expectedHarvestDate ?? this.expectedHarvestDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
