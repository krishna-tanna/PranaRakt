import '../core/constants/blood_constants.dart';

class BloodRequest {
  const BloodRequest({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.patientReference,
    required this.bloodGroup,
    required this.component,
    required this.unitsRequired,
    required this.urgency,
    required this.requiredBy,
    required this.hospitalName,
    required this.hospitalAddress,
    required this.city,
    required this.contactPhone,
    required this.status,
    required this.createdAt,
    required this.searchRadiusKm,
    this.isSos = false,
    this.instructions = '',
    this.isSuspicious = false,
    this.isDuplicateWarning = false,
    this.assignedHospitalId,
    this.matches = const [],
    this.timeline = const [],
  });

  final String id;
  final String requesterId;
  final String requesterName;
  final String patientReference;
  final BloodGroup bloodGroup;
  final BloodComponent component;
  final int unitsRequired;
  final UrgencyLevel urgency;
  final DateTime requiredBy;
  final String hospitalName;
  final String hospitalAddress;
  final String city;
  final String contactPhone;
  final RequestStatus status;
  final DateTime createdAt;
  final double searchRadiusKm;
  final bool isSos;
  final String instructions;
  final bool isSuspicious;
  final bool isDuplicateWarning;
  final String? assignedHospitalId;
  final List<DonorMatchResult> matches;
  final List<RequestTimelineEvent> timeline;

  int get notificationsSent =>
      matches.where((m) => m.notificationAttempted).length;
  int get notificationsDelivered =>
      matches.where((m) => m.deliveryStatus == WhatsAppDeliveryStatus.delivered || m.deliveryStatus == WhatsAppDeliveryStatus.responded).length;
  int get notificationsFailed =>
      matches.where((m) => m.deliveryStatus == WhatsAppDeliveryStatus.failed).length;
  int get pendingCount =>
      matches.where((m) => m.responseState == DonorResponseState.pending).length;
  int get acceptedCount =>
      matches.where((m) => m.responseState == DonorResponseState.accepted).length;
  int get declinedCount =>
      matches.where((m) => m.responseState == DonorResponseState.declined).length;

  BloodRequest copyWith({
    RequestStatus? status,
    double? searchRadiusKm,
    bool? isSuspicious,
    bool? isDuplicateWarning,
    String? assignedHospitalId,
    List<DonorMatchResult>? matches,
    List<RequestTimelineEvent>? timeline,
  }) {
    return BloodRequest(
      id: id,
      requesterId: requesterId,
      requesterName: requesterName,
      patientReference: patientReference,
      bloodGroup: bloodGroup,
      component: component,
      unitsRequired: unitsRequired,
      urgency: urgency,
      requiredBy: requiredBy,
      hospitalName: hospitalName,
      hospitalAddress: hospitalAddress,
      city: city,
      contactPhone: contactPhone,
      status: status ?? this.status,
      createdAt: createdAt,
      searchRadiusKm: searchRadiusKm ?? this.searchRadiusKm,
      isSos: isSos,
      instructions: instructions,
      isSuspicious: isSuspicious ?? this.isSuspicious,
      isDuplicateWarning: isDuplicateWarning ?? this.isDuplicateWarning,
      assignedHospitalId: assignedHospitalId ?? this.assignedHospitalId,
      matches: matches ?? this.matches,
      timeline: timeline ?? this.timeline,
    );
  }
}

class DonorMatchResult {
  const DonorMatchResult({
    required this.donorId,
    required this.donorDisplayAlias,
    required this.bloodGroup,
    required this.approxDistanceKm,
    required this.area,
    required this.responseState,
    required this.deliveryStatus,
    this.notificationAttempted = true,
    this.contactConsentShared = false,
    this.maskedPhone = '',
    this.responseNote,
    this.respondedAt,
  });

  final String donorId;
  final String donorDisplayAlias;
  final BloodGroup bloodGroup;
  final double approxDistanceKm;
  final String area;
  final DonorResponseState responseState;
  final WhatsAppDeliveryStatus deliveryStatus;
  final bool notificationAttempted;
  final bool contactConsentShared;
  final String maskedPhone;
  final String? responseNote;
  final DateTime? respondedAt;

  DonorMatchResult copyWith({
    DonorResponseState? responseState,
    WhatsAppDeliveryStatus? deliveryStatus,
    bool? contactConsentShared,
    String? responseNote,
    DateTime? respondedAt,
  }) {
    return DonorMatchResult(
      donorId: donorId,
      donorDisplayAlias: donorDisplayAlias,
      bloodGroup: bloodGroup,
      approxDistanceKm: approxDistanceKm,
      area: area,
      responseState: responseState ?? this.responseState,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      notificationAttempted: notificationAttempted,
      contactConsentShared: contactConsentShared ?? this.contactConsentShared,
      maskedPhone: maskedPhone,
      responseNote: responseNote ?? this.responseNote,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }
}

class RequestTimelineEvent {
  const RequestTimelineEvent({
    required this.title,
    required this.subtitle,
    required this.timestamp,
  });

  final String title;
  final String subtitle;
  final DateTime timestamp;
}
