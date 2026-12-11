import '../core/constants/blood_constants.dart';

class InventoryRecord {
  const InventoryRecord({
    required this.id,
    required this.institutionId,
    required this.institutionName,
    required this.bloodGroup,
    required this.component,
    required this.unitsAvailable,
    required this.lowStockThreshold,
    required this.lastUpdated,
    this.sourceNote = 'Demo / Institution-reported stock',
  });

  final String id;
  final String institutionId;
  final String institutionName;
  final BloodGroup bloodGroup;
  final BloodComponent component;
  final int unitsAvailable;
  final int lowStockThreshold;
  final DateTime lastUpdated;
  final String sourceNote;

  bool get isLowStock => unitsAvailable <= lowStockThreshold;

  InventoryRecord copyWith({
    int? unitsAvailable,
    int? lowStockThreshold,
    DateTime? lastUpdated,
    String? sourceNote,
  }) {
    return InventoryRecord(
      id: id,
      institutionId: institutionId,
      institutionName: institutionName,
      bloodGroup: bloodGroup,
      component: component,
      unitsAvailable: unitsAvailable ?? this.unitsAvailable,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      sourceNote: sourceNote ?? this.sourceNote,
    );
  }
}

class InventoryHistoryEntry {
  const InventoryHistoryEntry({
    required this.id,
    required this.institutionName,
    required this.bloodGroup,
    required this.component,
    required this.deltaUnits,
    required this.reason,
    required this.timestamp,
  });

  final String id;
  final String institutionName;
  final BloodGroup bloodGroup;
  final BloodComponent component;
  final int deltaUnits;
  final String reason;
  final DateTime timestamp;
}
