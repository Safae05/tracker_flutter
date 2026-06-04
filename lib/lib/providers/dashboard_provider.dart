import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/api_client.dart';
import '../data/services/firestore_service.dart';
import '../domain/models/fuel_entry.dart';
import '../domain/models/maintenance.dart';
import '../domain/models/vehicle.dart';
import 'auth_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardState>(
  DashboardNotifier.new,
);

enum DashboardHistoryType { all, fuel, maintenance }

extension DashboardHistoryTypeLabel on DashboardHistoryType {
  String get label {
    switch (this) {
      case DashboardHistoryType.fuel:
        return 'Gasoil';
      case DashboardHistoryType.maintenance:
        return 'Maintenance';
      case DashboardHistoryType.all:
        return 'Tout';
    }
  }
}

class DashboardFilter {
  const DashboardFilter({
    this.vehicleId,
    this.type = DashboardHistoryType.all,
    this.fromDate,
    this.toDate,
  });

  final String? vehicleId;
  final DashboardHistoryType type;
  final DateTime? fromDate;
  final DateTime? toDate;

  DashboardFilter copyWith({
    Object? vehicleId = _unset,
    DashboardHistoryType? type,
    Object? fromDate = _unset,
    Object? toDate = _unset,
  }) {
    return DashboardFilter(
      vehicleId: vehicleId == _unset ? this.vehicleId : vehicleId as String?,
      type: type ?? this.type,
      fromDate: fromDate == _unset ? this.fromDate : fromDate as DateTime?,
      toDate: toDate == _unset ? this.toDate : toDate as DateTime?,
    );
  }

  bool get hasActiveFilters {
    return vehicleId != null ||
        type != DashboardHistoryType.all ||
        fromDate != null ||
        toDate != null;
  }
}

class DashboardState {
  const DashboardState({
    required this.vehicles,
    required this.fuelEntries,
    required this.maintenances,
    required this.monthlyExpenses,
    required this.fuelLitresByVehicle,
    required this.history,
    required this.totalFuelCost,
    required this.totalMaintenanceCost,
    required this.totalFuelLitres,
    required this.fuelPercentage,
    required this.maintenancePercentage,
    required this.filter,
    required this.generatedAt,
  });

  factory DashboardState.empty({DashboardFilter filter = const DashboardFilter()}) {
    return DashboardState(
      vehicles: const [],
      fuelEntries: const [],
      maintenances: const [],
      monthlyExpenses: const {},
      fuelLitresByVehicle: const {},
      history: const [],
      totalFuelCost: 0,
      totalMaintenanceCost: 0,
      totalFuelLitres: 0,
      fuelPercentage: 70,
      maintenancePercentage: 30,
      filter: filter,
      generatedAt: DateTime.now(),
    );
  }

  final List<Vehicle> vehicles;
  final List<FuelEntry> fuelEntries;
  final List<Maintenance> maintenances;
  final Map<String, double> monthlyExpenses;
  final Map<String, double> fuelLitresByVehicle;
  final List<DashboardHistoryItem> history;
  final double totalFuelCost;
  final double totalMaintenanceCost;
  final double totalFuelLitres;
  final double fuelPercentage;
  final double maintenancePercentage;
  final DashboardFilter filter;
  final DateTime generatedAt;

  double get totalExpenses => totalFuelCost + totalMaintenanceCost;

  double get averageMonthlyExpense {
    if (monthlyExpenses.isEmpty) {
      return 0;
    }
    return totalExpenses / monthlyExpenses.length;
  }
}

class DashboardHistoryItem {
  const DashboardHistoryItem({
    required this.id,
    required this.type,
    required this.vehicleId,
    required this.vehicleLabel,
    required this.date,
    required this.title,
    required this.amount,
    this.litres,
    this.description = '',
    this.category = '',
  });

  final String id;
  final DashboardHistoryType type;
  final String vehicleId;
  final String vehicleLabel;
  final DateTime date;
  final String title;
  final double amount;
  final double? litres;
  final String description;
  final String category;
}

class DashboardNotifier extends AsyncNotifier<DashboardState> {
  DashboardFilter _filter = const DashboardFilter();

  @override
  Future<DashboardState> build() async {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.valueOrNull;
    ref.watch(apiClientProvider);

    if (user == null) {
      return DashboardState.empty(filter: _filter);
    }

    final service = ref.watch(firestoreServiceProvider);
    final vehiclesFuture = service.getVehicles();
    final fuelEntriesFuture = service.getFuelEntries();
    final maintenancesFuture = service.getMaintenances();

    final vehicles = await vehiclesFuture;
    final fuelEntries = await fuelEntriesFuture;
    final maintenances = await maintenancesFuture;

    return _buildState(
      vehicles: vehicles,
      fuelEntries: fuelEntries,
      maintenances: maintenances,
    );
  }

  void setVehicleFilter(String? vehicleId) {
    _filter = _filter.copyWith(vehicleId: vehicleId);
    ref.invalidateSelf();
  }

  void setHistoryType(DashboardHistoryType type) {
    _filter = _filter.copyWith(type: type);
    ref.invalidateSelf();
  }

  void setDateRange({DateTime? fromDate, DateTime? toDate}) {
    _filter = _filter.copyWith(fromDate: fromDate, toDate: toDate);
    ref.invalidateSelf();
  }

  void clearFilters() {
    _filter = const DashboardFilter();
    ref.invalidateSelf();
  }

  DashboardState _buildState({
    required List<Vehicle> vehicles,
    required List<FuelEntry> fuelEntries,
    required List<Maintenance> maintenances,
  }) {
    final vehicleLabels = {
      for (final vehicle in vehicles) vehicle.id: vehicle.label,
    };
    final monthlyExpenses = SplayTreeMap<String, double>();
    final fuelLitresByVehicle = SplayTreeMap<String, double>();
    var totalFuelCost = 0.0;
    var totalMaintenanceCost = 0.0;
    var totalFuelLitres = 0.0;

    for (final entry in fuelEntries) {
      final month = _monthKey(entry.date);
      monthlyExpenses[month] = (monthlyExpenses[month] ?? 0) + entry.montant;
      totalFuelCost += entry.montant;
      totalFuelLitres += entry.litres;
      final label = vehicleLabels[entry.vehicleId] ?? 'Vehicule supprime';
      fuelLitresByVehicle[label] =
          (fuelLitresByVehicle[label] ?? 0) + entry.litres;
    }

    for (final maintenance in maintenances) {
      final month = _monthKey(maintenance.date);
      monthlyExpenses[month] =
          (monthlyExpenses[month] ?? 0) + maintenance.cout;
      totalMaintenanceCost += maintenance.cout;
    }

    final totalExpenses = totalFuelCost + totalMaintenanceCost;
    final fuelPercentage =
        totalExpenses == 0 ? 70.0 : (totalFuelCost / totalExpenses) * 100;
    final maintenancePercentage = totalExpenses == 0
        ? 30.0
        : (totalMaintenanceCost / totalExpenses) * 100;

    final history = _filteredHistory(
      vehicleLabels: vehicleLabels,
      fuelEntries: fuelEntries,
      maintenances: maintenances,
    );

    return DashboardState(
      vehicles: List.unmodifiable(vehicles),
      fuelEntries: List.unmodifiable(fuelEntries),
      maintenances: List.unmodifiable(maintenances),
      monthlyExpenses: Map.unmodifiable(monthlyExpenses),
      fuelLitresByVehicle: Map.unmodifiable(fuelLitresByVehicle),
      history: List.unmodifiable(history),
      totalFuelCost: totalFuelCost,
      totalMaintenanceCost: totalMaintenanceCost,
      totalFuelLitres: totalFuelLitres,
      fuelPercentage: fuelPercentage,
      maintenancePercentage: maintenancePercentage,
      filter: _filter,
      generatedAt: DateTime.now(),
    );
  }

  List<DashboardHistoryItem> _filteredHistory({
    required Map<String, String> vehicleLabels,
    required List<FuelEntry> fuelEntries,
    required List<Maintenance> maintenances,
  }) {
    final items = <DashboardHistoryItem>[
      ...fuelEntries.map(
        (entry) => DashboardHistoryItem(
          id: entry.id,
          type: DashboardHistoryType.fuel,
          vehicleId: entry.vehicleId,
          vehicleLabel: vehicleLabels[entry.vehicleId] ?? 'Vehicule supprime',
          date: entry.date,
          title: 'Plein gasoil',
          amount: entry.montant,
          litres: entry.litres,
        ),
      ),
      ...maintenances.map(
        (maintenance) => DashboardHistoryItem(
          id: maintenance.id,
          type: DashboardHistoryType.maintenance,
          vehicleId: maintenance.vehicleId,
          vehicleLabel:
              vehicleLabels[maintenance.vehicleId] ?? 'Vehicule supprime',
          date: maintenance.date,
          title: maintenance.category.isEmpty
              ? 'Maintenance'
              : maintenance.category,
          amount: maintenance.cout,
          description: maintenance.description,
          category: maintenance.category,
        ),
      ),
    ]..sort((a, b) => b.date.compareTo(a.date));

    return items.where((item) {
      final selectedVehicleId = _filter.vehicleId;
      if (selectedVehicleId != null && item.vehicleId != selectedVehicleId) {
        return false;
      }
      if (_filter.type != DashboardHistoryType.all &&
          item.type != _filter.type) {
        return false;
      }
      final fromDate = _filter.fromDate;
      if (fromDate != null &&
          item.date.isBefore(DateTime(fromDate.year, fromDate.month, fromDate.day))) {
        return false;
      }
      final toDate = _filter.toDate;
      if (toDate != null &&
          item.date.isAfter(
            DateTime(toDate.year, toDate.month, toDate.day, 23, 59, 59, 999),
          )) {
        return false;
      }
      return true;
    }).toList();
  }

  String _monthKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }
}

class _Unset {
  const _Unset();
}

const _unset = _Unset();
