class USCity {
  final int id;
  final String stateCode;
  final String stateName;
  final String city;
  final String county;
  final double latitude;
  final double longitude;

  USCity({
    required this.id,
    required this.stateCode,
    required this.stateName,
    required this.city,
    required this.county,
    required this.latitude,
    required this.longitude,
  });

  factory USCity.fromCsv(List<dynamic> row) {
    return USCity(
      id: int.tryParse(row[0].toString()) ?? 0,
      stateCode: row[1].toString(),
      stateName: row[2].toString(),
      city: row[3].toString(),
      county: row[4].toString(),
      latitude: double.tryParse(row[5].toString()) ?? 0.0,
      longitude: double.tryParse(row[6].toString()) ?? 0.0,
    );
  }

  String get displayName => '$city, $stateCode';

  @override
  String toString() => displayName;
}
