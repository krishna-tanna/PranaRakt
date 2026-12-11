class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.target,
    required this.timestamp,
  });

  final String id;
  final String actorName;
  final String actorRole;
  final String action;
  final String target;
  final DateTime timestamp;
}

class PlatformConfig {
  const PlatformConfig({
    this.defaultMatchingRadiusKm = 6.0,
    this.maxExpandedRadiusKm = 20.0,
    this.notificationBatchSize = 15,
    this.requestExpiryHours = 24,
    this.defaultLowStockThreshold = 4,
    this.whatsappAlertsEnabled = true,
  });

  final double defaultMatchingRadiusKm;
  final double maxExpandedRadiusKm;
  final int notificationBatchSize;
  final int requestExpiryHours;
  final int defaultLowStockThreshold;
  final bool whatsappAlertsEnabled;

  PlatformConfig copyWith({
    double? defaultMatchingRadiusKm,
    double? maxExpandedRadiusKm,
    int? notificationBatchSize,
    int? requestExpiryHours,
    int? defaultLowStockThreshold,
    bool? whatsappAlertsEnabled,
  }) {
    return PlatformConfig(
      defaultMatchingRadiusKm:
          defaultMatchingRadiusKm ?? this.defaultMatchingRadiusKm,
      maxExpandedRadiusKm: maxExpandedRadiusKm ?? this.maxExpandedRadiusKm,
      notificationBatchSize:
          notificationBatchSize ?? this.notificationBatchSize,
      requestExpiryHours: requestExpiryHours ?? this.requestExpiryHours,
      defaultLowStockThreshold:
          defaultLowStockThreshold ?? this.defaultLowStockThreshold,
      whatsappAlertsEnabled:
          whatsappAlertsEnabled ?? this.whatsappAlertsEnabled,
    );
  }
}
