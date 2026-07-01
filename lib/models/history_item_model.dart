class HistoryItem {
  final String id;
  final String title;
  final double distance;
  final String distanceUnit;
  final double mileage;
  final String mileageUnit;
  final double fuelPrice;
  final String fuelType;
  final bool isRoundTrip;
  final double tollCharges;
  final double parkingCharges;
  final double additionalExpenses;
  final int travelers;
  final String traffic;
  final double totalCost;
  final DateTime date;
  bool isFavorite;
  final String? fromCityName;
  final String? fromStateCode;
  final String? toCityName;
  final String? toStateCode;

  HistoryItem({
    required this.id,
    required this.title,
    required this.distance,
    required this.distanceUnit,
    required this.mileage,
    required this.mileageUnit,
    required this.fuelPrice,
    required this.fuelType,
    required this.isRoundTrip,
    required this.tollCharges,
    required this.parkingCharges,
    required this.additionalExpenses,
    required this.travelers,
    required this.traffic,
    required this.totalCost,
    required this.date,
    this.isFavorite = false,
    this.fromCityName,
    this.fromStateCode,
    this.toCityName,
    this.toStateCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'distance': distance,
      'distanceUnit': distanceUnit,
      'mileage': mileage,
      'mileageUnit': mileageUnit,
      'fuelPrice': fuelPrice,
      'fuelType': fuelType,
      'isRoundTrip': isRoundTrip,
      'tollCharges': tollCharges,
      'parkingCharges': parkingCharges,
      'additionalExpenses': additionalExpenses,
      'travelers': travelers,
      'traffic': traffic,
      'totalCost': totalCost,
      'date': date.toIso8601String(),
      'isFavorite': isFavorite,
      'fromCityName': fromCityName,
      'fromStateCode': fromStateCode,
      'toCityName': toCityName,
      'toStateCode': toStateCode,
    };
  }

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
      distanceUnit: json['distanceUnit'] ?? 'Kilometer',
      mileage: (json['mileage'] as num?)?.toDouble() ?? 0.0,
      mileageUnit: json['mileageUnit'] ?? 'km/l',
      fuelPrice: (json['fuelPrice'] as num?)?.toDouble() ?? 0.0,
      fuelType: json['fuelType'] ?? 'Petrol',
      isRoundTrip: json['isRoundTrip'] ?? false,
      tollCharges: (json['tollCharges'] as num?)?.toDouble() ?? 0.0,
      parkingCharges: (json['parkingCharges'] as num?)?.toDouble() ?? 0.0,
      additionalExpenses: (json['additionalExpenses'] as num?)?.toDouble() ?? 0.0,
      travelers: json['travelers'] as int? ?? 1,
      traffic: json['traffic'] ?? 'Normal',
      totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0.0,
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      isFavorite: json['isFavorite'] ?? false,
      fromCityName: json['fromCityName'],
      fromStateCode: json['fromStateCode'],
      toCityName: json['toCityName'],
      toStateCode: json['toStateCode'],
    );
  }
}
