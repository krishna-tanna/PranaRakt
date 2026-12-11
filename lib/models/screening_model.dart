import '../core/constants/blood_constants.dart';

class DonationRecord {
  const DonationRecord({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.bloodGroup,
    required this.componentPrepared,
    required this.collectionEventName,
    required this.institutionId,
    required this.institutionName,
    required this.institutionPhone,
    required this.donationDate,
    required this.unitBagCode,
    required this.screening,
    this.certificateVerified = true,
  });

  final String id;
  final String donorId;
  final String donorName;
  final BloodGroup bloodGroup;
  final BloodComponent componentPrepared;
  final String collectionEventName;
  final String institutionId;
  final String institutionName;
  final String institutionPhone;
  final DateTime donationDate;
  final String unitBagCode;
  final ScreeningRecord screening;
  final bool certificateVerified;

  DonationRecord copyWith({ScreeningRecord? screening}) {
    return DonationRecord(
      id: id,
      donorId: donorId,
      donorName: donorName,
      bloodGroup: bloodGroup,
      componentPrepared: componentPrepared,
      collectionEventName: collectionEventName,
      institutionId: institutionId,
      institutionName: institutionName,
      institutionPhone: institutionPhone,
      donationDate: donationDate,
      unitBagCode: unitBagCode,
      screening: screening ?? this.screening,
      certificateVerified: certificateVerified,
    );
  }
}

class ScreeningRecord {
  const ScreeningRecord({
    required this.id,
    required this.status,
    required this.medicalOfficerName,
    required this.compatibilityChecked,
    required this.updatedAt,
    this.labNotes = '',
    this.followUpRequired = false,
    this.followUpInstructions = '',
    this.donorAcknowledgedFollowUp = false,
    this.urgentFollowUpSent = false,
    this.auditTrail = const [],
  });

  final String id;
  final ScreeningStatus status;
  final String medicalOfficerName;
  final bool compatibilityChecked;
  final DateTime updatedAt;
  final String labNotes;
  final bool followUpRequired;
  final String followUpInstructions;
  final bool donorAcknowledgedFollowUp;
  final bool urgentFollowUpSent;
  final List<ScreeningAuditEntry> auditTrail;

  bool get canBeClearedForRelease =>
      status == ScreeningStatus.nonReactive && compatibilityChecked;

  ScreeningRecord copyWith({
    ScreeningStatus? status,
    String? medicalOfficerName,
    bool? compatibilityChecked,
    DateTime? updatedAt,
    String? labNotes,
    bool? followUpRequired,
    String? followUpInstructions,
    bool? donorAcknowledgedFollowUp,
    bool? urgentFollowUpSent,
    List<ScreeningAuditEntry>? auditTrail,
  }) {
    return ScreeningRecord(
      id: id,
      status: status ?? this.status,
      medicalOfficerName: medicalOfficerName ?? this.medicalOfficerName,
      compatibilityChecked: compatibilityChecked ?? this.compatibilityChecked,
      updatedAt: updatedAt ?? this.updatedAt,
      labNotes: labNotes ?? this.labNotes,
      followUpRequired: followUpRequired ?? this.followUpRequired,
      followUpInstructions: followUpInstructions ?? this.followUpInstructions,
      donorAcknowledgedFollowUp:
          donorAcknowledgedFollowUp ?? this.donorAcknowledgedFollowUp,
      urgentFollowUpSent: urgentFollowUpSent ?? this.urgentFollowUpSent,
      auditTrail: auditTrail ?? this.auditTrail,
    );
  }
}

class ScreeningAuditEntry {
  const ScreeningAuditEntry({
    required this.actor,
    required this.action,
    required this.timestamp,
  });

  final String actor;
  final String action;
  final DateTime timestamp;
}
