class Vehicle {
  final String id;
  final String marque;
  final String modele;
  final String immatriculation;

  const Vehicle({
    this.id = '',
    required this.marque,
    required this.modele,
    required this.immatriculation,
  });

  factory Vehicle.fromMap(Map<String, dynamic>? map, {String? documentId}) {
    final data = map ?? <String, dynamic>{};
    return Vehicle(
      id: _stringValue(documentId ?? data['id']),
      marque: _stringValue(data['marque']),
      modele: _stringValue(data['modele']),
      immatriculation: _stringValue(data['immatriculation']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'marque': marque.trim(),
      'modele': modele.trim(),
      'immatriculation': immatriculation.trim(),
    };
  }

  Vehicle copyWith({
    String? id,
    String? marque,
    String? modele,
    String? immatriculation,
  }) {
    return Vehicle(
      id: id ?? this.id,
      marque: marque ?? this.marque,
      modele: modele ?? this.modele,
      immatriculation: immatriculation ?? this.immatriculation,
    );
  }

  String get label {
    final name = '$marque $modele'.trim();
    if (name.isEmpty && immatriculation.isEmpty) {
      return 'Vehicule';
    }
    if (name.isEmpty) {
      return immatriculation;
    }
    if (immatriculation.isEmpty) {
      return name;
    }
    return '$name - $immatriculation';
  }

  static String _stringValue(Object? value) {
    return value?.toString().trim() ?? '';
  }
}
