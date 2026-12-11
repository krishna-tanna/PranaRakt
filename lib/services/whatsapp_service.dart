import '../core/constants/blood_constants.dart';
import '../core/utils/formatters.dart';
import '../models/camp_model.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';
import '../models/whatsapp_model.dart';

/// Integration-ready WhatsApp Business Platform / Cloud API abstraction.
/// Frontend phase uses simulated templates, preview messages, and mock webhooks.
/// SAFETY RULE: Never include sensitive screening results or diagnoses in
/// ordinary WhatsApp messages or lock-screen previews.
abstract class WhatsAppService {
  WhatsAppMessage buildEmergencyAlert({
    required AppUser donor,
    required BloodRequest request,
    required double approxDistanceKm,
  });

  WhatsAppMessage buildCampNotification({
    required AppUser recipient,
    required BloodCamp camp,
    required String eventSummary,
  });

  WhatsAppMessage buildSafeFollowUpNotice({
    required AppUser donor,
    required String bloodCentreName,
  });
}

class MockWhatsAppService implements WhatsAppService {
  int _seq = 600;

  String _nextId() {
    _seq++;
    return 'WA-$_seq';
  }

  @override
  WhatsAppMessage buildEmergencyAlert({
    required AppUser donor,
    required BloodRequest request,
    required double approxDistanceKm,
  }) {
    final canSend = donor.whatsappOptIn && donor.contactConsent;
    return WhatsAppMessage(
      id: _nextId(),
      recipientName: donor.name,
      recipientPhoneMasked: AppFormatters.maskPhone(donor.phone),
      recipientRoleLabel:
          'Donor (${donor.donorProfile?.bloodGroup.label ?? '-'})',
      category: WhatsAppMessageCategory.emergencyAlert,
      templateName: 'pranarakt_emergency_alert_v1',
      body:
          '[SIMULATED] PRANARAKT ${request.isSos ? "SOS " : ""}Alert: ${request.unitsRequired} unit(s) ${request.bloodGroup.label} ${request.component.label} needed at ${request.hospitalName}, ${request.city} (~${approxDistanceKm.toStringAsFixed(1)} km away). Urgency: ${request.urgency.label}. Reply ACCEPT if willing to be contacted, or DECLINE.',
      status: canSend
          ? WhatsAppDeliveryStatus.delivered
          : WhatsAppDeliveryStatus.failed,
      timestamp: DateTime.now(),
      relatedRequestId: request.id,
      failureReason: canSend
          ? null
          : 'Donor WhatsApp notifications disabled or unverified',
    );
  }

  @override
  WhatsAppMessage buildCampNotification({
    required AppUser recipient,
    required BloodCamp camp,
    required String eventSummary,
  }) {
    return WhatsAppMessage(
      id: _nextId(),
      recipientName: recipient.name,
      recipientPhoneMasked: AppFormatters.maskPhone(recipient.phone),
      recipientRoleLabel: recipient.role.shortLabel,
      category: WhatsAppMessageCategory.campUpdate,
      templateName: 'pranarakt_camp_reminder_v1',
      body:
          '[SIMULATED] PRANARAKT Camp Update: $eventSummary — "${camp.title}" on ${AppFormatters.formatDate(camp.date)} (${camp.startTime}–${camp.endTime}) at ${camp.venue}, ${camp.city}. Authorized partner: ${camp.partnerBloodCentreName}.',
      status: recipient.whatsappOptIn
          ? WhatsAppDeliveryStatus.delivered
          : WhatsAppDeliveryStatus.sent,
      timestamp: DateTime.now(),
      relatedCampId: camp.id,
    );
  }

  @override
  WhatsAppMessage buildSafeFollowUpNotice({
    required AppUser donor,
    required String bloodCentreName,
  }) {
    // STRICTLY generic notice — no screening outcome, no reactive status, no diagnosis.
    return WhatsAppMessage(
      id: _nextId(),
      recipientName: donor.name,
      recipientPhoneMasked: AppFormatters.maskPhone(donor.phone),
      recipientRoleLabel: 'Donor',
      category: WhatsAppMessageCategory.donationReminder,
      templateName: 'pranarakt_secure_followup_v1',
      body:
          '[SIMULATED] PRANARAKT Health Desk: $bloodCentreName has shared a confidential follow-up message in your authenticated PRANARAKT portal. Please open the app or contact the blood centre directly.',
      status: WhatsAppDeliveryStatus.delivered,
      timestamp: DateTime.now(),
    );
  }
}
