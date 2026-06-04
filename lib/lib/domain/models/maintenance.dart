class Maintenance {
  final String id;
  final String vehicleId;
  final DateTime date;
  final String category;
  final String description;
  final double cout;

  const Maintenance({
    this.id = '',
    required this.vehicleId,
    required this.date,
    required this.category,
    required this.description,
    required this.cout,
  });

  factory Maintenance.fromMap(Map<String, dynamic>? map, {String? documentId}) {
    final data = map ?? <String, dynamic>{};
    return Maintenance(
      id: _stringValue(documentId ?? data['id']),
      vehicleId: _stringValue(data['vehicleId']),
      date: _dateValue(data['date']),
      category: _stringValue(data['category']),
      description: _stringValue(data['description']),
      cout: _doubleValue(data['cout']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'date': date,
      'category': category.trim(),
      'description': description.trim(),
      'cout': cout,
    };
  }

  Maintenance copyWith({
    String? id,
    String? vehicleId,
    DateTime? date,
    String? category,
    String? description,
    double? cout,
  }) {
    return Maintenance(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      category: category ?? this.category,
      description: description ?? this.description,
      cout: cout ?? this.cout,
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
