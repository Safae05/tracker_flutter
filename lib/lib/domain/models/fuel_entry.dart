class FuelEntry {
  final String id;
  final String vehicleId;
  final DateTime date;
  final double litres;
  final double montant;

  const FuelEntry({
    this.id = '',
    required this.vehicleId,
    required this.date,
    required this.litres,
    required this.montant,
  });

  factory FuelEntry.fromMap(Map<String, dynamic>? map, {String? documentId}) {
    final data = map ?? <String, dynamic>{};
    return FuelEntry(
      id: _stringValue(documentId ?? data['id']),
      vehicleId: _stringValue(data['vehicleId']),
      date: _dateValue(data['date']),
      litres: _doubleValue(data['litres']),
      montant: _doubleValue(data['montant']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'date': date,
      'litres': litres,
      'montant': montant,
    };
  }

  FuelEntry copyWith({
    String? id,
    String? vehicleId,
    DateTime? date,
    double? litres,
    double? montant,
  }) {
    return FuelEntry(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      litres: litres ?? this.litres,
      montant: montant ?? this.montant,
    );
  }

  static String _stringValue(Object? value) {
    return value?.toString().trim() ?? '';
  }

  static double _doubleValue(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? 0;
    }
    return 0;
  }

  static DateTime _dateValue(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    try {
      final dynamic dynamicValue = value;
      final dynamic converted = dynamicValue?.toDate();
      if (converted is DateTime) {
        return converted;
      }
    } catch (_) {
      return DateTime.now();
    }
    return DateTime.now();
  }
}
