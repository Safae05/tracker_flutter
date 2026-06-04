import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/fuel_entry.dart';
import '../../domain/models/maintenance.dart';
import '../../domain/models/vehicle.dart';

class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Utilisateur non connecte');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _userCollection(String name) {
    return _firestore.collection('users').doc(_uid).collection(name);
  }

  CollectionReference<Map<String, dynamic>> get _vehicles =>
      _userCollection('vehicles');

  CollectionReference<Map<String, dynamic>> get _fuelEntries =>
      _userCollection('fuel_entries');

  CollectionReference<Map<String, dynamic>> get _maintenances =>
      _userCollection('maintenances');

  Future<String> addVehicle(Vehicle vehicle) async {
    final doc = _vehicles.doc();
    final vehicleWithId = vehicle.copyWith(id: doc.id);
    await doc.set({
      ...vehicleWithId.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateVehicle(Vehicle vehicle) {
    if (vehicle.id.isEmpty) {
      throw ArgumentError('vehicle.id est obligatoire');
    }
    return _vehicles.doc(vehicle.id).set({
      ...vehicle.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteVehicle(String vehicleId) {
    if (vehicleId.isEmpty) {
      throw ArgumentError('vehicleId est obligatoire');
    }
    return _vehicles.doc(vehicleId).delete();
  }

  Future<List<Vehicle>> getVehicles() async {
    final snapshot = await _vehicles.orderBy('marque').get();
    return snapshot.docs
        .map((doc) => Vehicle.fromMap(doc.data(), documentId: doc.id))
        .toList();
  }

  Stream<List<Vehicle>> watchVehicles() {
    return _vehicles.orderBy('marque').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Vehicle.fromMap(doc.data(), documentId: doc.id))
              .toList(),
        );
  }

  Future<String> addFuelEntry(FuelEntry entry) async {
    final doc = _fuelEntries.doc();
    final entryWithId = entry.copyWith(id: doc.id);
    await doc.set({
      ...entryWithId.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateFuelEntry(FuelEntry entry) {
    if (entry.id.isEmpty) {
      throw ArgumentError('entry.id est obligatoire');
    }
    return _fuelEntries.doc(entry.id).set({
      ...entry.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteFuelEntry(String entryId) {
    if (entryId.isEmpty) {
      throw ArgumentError('entryId est obligatoire');
    }
    return _fuelEntries.doc(entryId).delete();
  }

  Future<List<FuelEntry>> getFuelEntries() async {
    final snapshot = await _fuelEntries.orderBy('date', descending: true).get();
    return snapshot.docs
        .map((doc) => FuelEntry.fromMap(doc.data(), documentId: doc.id))
        .toList();
  }

  Stream<List<FuelEntry>> watchFuelEntries() {
    return _fuelEntries.orderBy('date', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => FuelEntry.fromMap(doc.data(), documentId: doc.id))
              .toList(),
        );
  }

  Future<String> addMaintenance(Maintenance maintenance) async {
    final doc = _maintenances.doc();
    final maintenanceWithId = maintenance.copyWith(id: doc.id);
    await doc.set({
      ...maintenanceWithId.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> updateMaintenance(Maintenance maintenance) {
    if (maintenance.id.isEmpty) {
      throw ArgumentError('maintenance.id est obligatoire');
    }
    return _maintenances.doc(maintenance.id).set({
      ...maintenance.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteMaintenance(String maintenanceId) {
    if (maintenanceId.isEmpty) {
      throw ArgumentError('maintenanceId est obligatoire');
    }
    return _maintenances.doc(maintenanceId).delete();
  }

  Future<List<Maintenance>> getMaintenances() async {
    final snapshot =
        await _maintenances.orderBy('date', descending: true).get();
    return snapshot.docs
        .map((doc) => Maintenance.fromMap(doc.data(), documentId: doc.id))
        .toList();
  }

  Stream<List<Maintenance>> watchMaintenances() {
    return _maintenances.orderBy('date', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Maintenance.fromMap(doc.data(), documentId: doc.id))
              .toList(),
        );
  }
}
