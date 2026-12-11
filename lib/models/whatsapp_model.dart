import '../core/constants/blood_constants.dart';

enum WhatsAppMessageCategory {
  emergencyAlert('Emergency Alert'),
  campUpdate('Camp Update'),
  donationReminder('Donation & Follow-Up');

  const WhatsAppMessageCategory(this.label);
  final String label;
}

class WhatsAppMessage {
  const WhatsAppMessage({
    required this.id,
    required this.recipientName,
    required this.recipientPhoneMasked,
    required this.recipientRoleLabel,
    required this.category,
    required this.templateName,
    required this.body,
    required this.status,
    required this.timestamp,
    this.relatedRequestId,
    this.relatedCampId,
    this.simulatedResponse,
    this.failureReason,
  });

  final String id;
  final String recipientName;
  final String recipientPhoneMasked;
  final String recipientRoleLabel;
  final WhatsAppMessageCategory category;
  final String templateName;
  final String body;
  final WhatsAppDeliveryStatus status;
  final DateTime timestamp;
  final String? relatedRequestId;
  final String? relatedCampId;
  final String? simulatedResponse;
  final String? failureReason;

  WhatsAppMessage copyWith({
    WhatsAppDeliveryStatus? status,
    String? simulatedResponse,
    String? failureReason,
    DateTime? timestamp,
  }) {
    return WhatsAppMessage(
      id: id,
      recipientName: recipientName,
      recipientPhoneMasked: recipientPhoneMasked,
      recipientRoleLabel: recipientRoleLabel,
      category: category,
      templateName: templateName,
      body: body,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      relatedRequestId: relatedRequestId,
      relatedCampId: relatedCampId,
      simulatedResponse: simulatedResponse ?? this.simulatedResponse,
      failureReason: failureReason,
    );
  }
}

class WhatsAppTemplate {
  const WhatsAppTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.previewBody,
    required this.privacyNote,
  });

  final String id;
  final String name;
  final WhatsAppMessageCategory category;
  final String previewBody;
  final String privacyNote;
}

class WebhookLog {
  const WebhookLog({
    required this.id,
    required this.eventType,
    required this.payloadSummary,
    required this.timestamp,
    required this.success,
  });

  final String id;
  final String eventType;
  final String payloadSummary;
  final DateTime timestamp;
  final bool success;
}
