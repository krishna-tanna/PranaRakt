/// Core domain enums and blood compatibility helpers for PRANARAKT.
/// NOTE: Compatibility logic here is for preliminary coordination discovery only.
/// Final compatibility, cross-matching, and clinical eligibility belong solely
/// to licensed blood centres and authorized medical officers.
enum UserRole {
  donor,
  requester,
  hospital,
  campOrganizer,
  admin,
}

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.donor:
        return 'Voluntary Donor';
      case UserRole.requester:
        return 'Patient / Requester';
      case UserRole.hospital:
        return 'Hospital / Blood Bank';
      case UserRole.campOrganizer:
        return 'Camp Organizer';
      case UserRole.admin:
        return 'Platform Admin';
    }
  }

  String get shortLabel {
    switch (this) {
      case UserRole.donor:
        return 'Donor';
      case UserRole.requester:
        return 'Requester';
      case UserRole.hospital:
        return 'Hospital';
      case UserRole.campOrganizer:
        return 'Organizer';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String get description {
    switch (this) {
      case UserRole.donor:
        return 'Respond to nearby emergencies, join donation camps, and view donation & follow-up records.';
      case UserRole.requester:
        return 'Raise urgent blood requests, discover nearby consenting donors, and track responses.';
      case UserRole.hospital:
        return 'Coordinate requests, manage component inventory, and handle authorized screening workflows.';
      case UserRole.campOrganizer:
        return 'Organize verified blood donation camps with authorized blood centres and track participants.';
      case UserRole.admin:
        return 'Verify institutions & organizers, monitor requests, WhatsApp logs, and platform safety.';
    }
  }
}

enum BloodGroup {
  aPos('A+'),
  aNeg('A-'),
  bPos('B+'),
  bNeg('B-'),
  abPos('AB+'),
  abNeg('AB-'),
  oPos('O+'),
  oNeg('O-');

  const BloodGroup(this.label);
  final String label;

  /// Preliminary RBC/Whole-Blood compatibility for coordination discovery only.
  /// Authorized laboratory cross-matching is mandatory before any transfusion.
  bool canPotentiallyDonateTo(BloodGroup recipient) {
    switch (this) {
      case BloodGroup.oNeg:
        return true;
      case BloodGroup.oPos:
        return recipient == BloodGroup.oPos ||
            recipient == BloodGroup.aPos ||
            recipient == BloodGroup.bPos ||
            recipient == BloodGroup.abPos;
      case BloodGroup.aNeg:
        return recipient == BloodGroup.aNeg ||
            recipient == BloodGroup.aPos ||
            recipient == BloodGroup.abNeg ||
            recipient == BloodGroup.abPos;
      case BloodGroup.aPos:
        return recipient == BloodGroup.aPos || recipient == BloodGroup.abPos;
      case BloodGroup.bNeg:
        return recipient == BloodGroup.bNeg ||
            recipient == BloodGroup.bPos ||
            recipient == BloodGroup.abNeg ||
            recipient == BloodGroup.abPos;
      case BloodGroup.bPos:
        return recipient == BloodGroup.bPos || recipient == BloodGroup.abPos;
      case BloodGroup.abNeg:
        return recipient == BloodGroup.abNeg || recipient == BloodGroup.abPos;
      case BloodGroup.abPos:
        return recipient == BloodGroup.abPos;
    }
  }
}

enum BloodComponent {
  wholeBlood('Whole Blood'),
  prbc('PRBC'),
  platelets('Platelets'),
  plasma('Plasma');

  const BloodComponent(this.label);
  final String label;
}

enum UrgencyLevel {
  critical('Critical'),
  high('High'),
  normal('Normal');

  const UrgencyLevel(this.label);
  final String label;
}

enum RequestStatus {
  submitted('Submitted'),
  verificationPending('Verification Pending'),
  verified('Verified'),
  matching('Matching'),
  notificationsSent('Notifications Sent'),
  pendingResponse('Pending Response'),
  coordinationInitiated('Coordination Initiated'),
  completed('Completed'),
  cancelled('Cancelled'),
  expired('Expired');

  const RequestStatus(this.label);
  final String label;

  bool get isTerminal =>
      this == RequestStatus.completed ||
      this == RequestStatus.cancelled ||
      this == RequestStatus.expired;
}

enum VerificationStatus {
  pending('Pending'),
  verified('Verified'),
  rejected('Rejected');

  const VerificationStatus(this.label);
  final String label;
}

enum ScreeningStatus {
  testingPending('Testing Pending'),
  underReview('Under Review'),
  nonReactive('Non-reactive'),
  reactive('Reactive'),
  furtherTestingRequired('Further Testing Required'),
  clearedForRelease('Cleared for Release'),
  notSuitableForRelease('Not Suitable for Release');

  const ScreeningStatus(this.label);
  final String label;

  bool get isSensitive =>
      this == ScreeningStatus.reactive ||
      this == ScreeningStatus.furtherTestingRequired ||
      this == ScreeningStatus.notSuitableForRelease;
}

enum CampStatus {
  pendingApproval('Pending Approval'),
  upcoming('Upcoming'),
  postponed('Postponed'),
  completed('Completed'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const CampStatus(this.label);
  final String label;
}

enum OrganizerType {
  individual('Individual'),
  ngo('NGO'),
  college('College'),
  company('Company'),
  organization('Organization');

  const OrganizerType(this.label);
  final String label;
}

enum DonorResponseState {
  pending('Pending'),
  accepted('Accepted'),
  declined('Declined');

  const DonorResponseState(this.label);
  final String label;
}

enum WhatsAppDeliveryStatus {
  sent('Sent'),
  delivered('Delivered'),
  failed('Failed'),
  responded('Response Received');

  const WhatsAppDeliveryStatus(this.label);
  final String label;
}
