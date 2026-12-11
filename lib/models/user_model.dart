import '../core/constants/blood_constants.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.city,
    required this.area,
    this.isVerified = true,
    this.isActive = true,
    this.isSuspended = false,
    this.isFlagged = false,
    this.flagReason,
    this.whatsappVerified = true,
    this.whatsappOptIn = true,
    this.contactConsent = true,
    this.locationConsent = true,
    this.donorProfile,
    this.institutionProfile,
    this.organizerProfile,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String city;
  final String area;
  final bool isVerified;
  final bool isActive;
  final bool isSuspended;
  final bool isFlagged;
  final String? flagReason;
  final bool whatsappVerified;
  final bool whatsappOptIn;
  final bool contactConsent;
  final bool locationConsent;
  final DonorProfile? donorProfile;
  final InstitutionProfile? institutionProfile;
  final OrganizerProfile? organizerProfile;

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
    String? area,
    bool? isVerified,
    bool? isActive,
    bool? isSuspended,
    bool? isFlagged,
    String? flagReason,
    bool? whatsappVerified,
    bool? whatsappOptIn,
    bool? contactConsent,
    bool? locationConsent,
    DonorProfile? donorProfile,
    InstitutionProfile? institutionProfile,
    OrganizerProfile? organizerProfile,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role,
      city: city ?? this.city,
      area: area ?? this.area,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      isSuspended: isSuspended ?? this.isSuspended,
      isFlagged: isFlagged ?? this.isFlagged,
      flagReason: flagReason ?? this.flagReason,
      whatsappVerified: whatsappVerified ?? this.whatsappVerified,
      whatsappOptIn: whatsappOptIn ?? this.whatsappOptIn,
      contactConsent: contactConsent ?? this.contactConsent,
      locationConsent: locationConsent ?? this.locationConsent,
      donorProfile: donorProfile ?? this.donorProfile,
      institutionProfile: institutionProfile ?? this.institutionProfile,
      organizerProfile: organizerProfile ?? this.organizerProfile,
    );
  }
}

class DonorProfile {
  const DonorProfile({
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.isAvailable,
    required this.approxLat,
    required this.approxLng,
    this.lastDonationDate,
    this.totalDonations = 0,
    this.healthQuestionnaire,
  });

  final BloodGroup bloodGroup;
  final DateTime dateOfBirth;
  final bool isAvailable;
  final double approxLat;
  final double approxLng;
  final DateTime? lastDonationDate;
  final int totalDonations;
  final HealthQuestionnaire? healthQuestionnaire;

  int get profileCompletionPercent {
    int score = 70;
    if (lastDonationDate != null) score += 15;
    if (healthQuestionnaire != null) score += 15;
    return score.clamp(0, 100);
  }

  DonorProfile copyWith({
    BloodGroup? bloodGroup,
    DateTime? dateOfBirth,
    bool? isAvailable,
    double? approxLat,
    double? approxLng,
    DateTime? lastDonationDate,
    int? totalDonations,
    HealthQuestionnaire? healthQuestionnaire,
  }) {
    return DonorProfile(
      bloodGroup: bloodGroup ?? this.bloodGroup,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      isAvailable: isAvailable ?? this.isAvailable,
      approxLat: approxLat ?? this.approxLat,
      approxLng: approxLng ?? this.approxLng,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      totalDonations: totalDonations ?? this.totalDonations,
      healthQuestionnaire: healthQuestionnaire ?? this.healthQuestionnaire,
    );
  }
}

class HealthQuestionnaire {
  const HealthQuestionnaire({
    required this.feelingWellToday,
    required this.recentFeverOrInfection,
    required this.recentMedicationOrSurgery,
    required this.updatedAt,
    this.notes = '',
  });

  final bool feelingWellToday;
  final bool recentFeverOrInfection;
  final bool recentMedicationOrSurgery;
  final DateTime updatedAt;
  final String notes;
}

class InstitutionProfile {
  const InstitutionProfile({
    required this.institutionName,
    required this.institutionType,
    required this.address,
    required this.licenseNumber,
    required this.verificationStatus,
    required this.approxLat,
    required this.approxLng,
    this.distanceKm = 2.4,
    this.documentName = 'SBTC_BloodCentre_Auth_Demo.pdf',
    this.adminRemarks,
  });

  final String institutionName;
  final String institutionType; // Hospital or Licensed Blood Bank
  final String address;
  final String licenseNumber;
  final VerificationStatus verificationStatus;
  final double approxLat;
  final double approxLng;
  final double distanceKm;
  final String documentName;
  final String? adminRemarks;

  InstitutionProfile copyWith({
    String? institutionName,
    String? institutionType,
    String? address,
    String? licenseNumber,
    VerificationStatus? verificationStatus,
    String? documentName,
    String? adminRemarks,
  }) {
    return InstitutionProfile(
      institutionName: institutionName ?? this.institutionName,
      institutionType: institutionType ?? this.institutionType,
      address: address ?? this.address,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      approxLat: approxLat,
      approxLng: approxLng,
      distanceKm: distanceKm,
      documentName: documentName ?? this.documentName,
      adminRemarks: adminRemarks ?? this.adminRemarks,
    );
  }
}

class OrganizerProfile {
  const OrganizerProfile({
    required this.organizationName,
    required this.organizerType,
    required this.address,
    required this.verificationStatus,
    this.documentName = 'Organizer_Verification_Demo.pdf',
    this.adminRemarks,
  });

  final String organizationName;
  final OrganizerType organizerType;
  final String address;
  final VerificationStatus verificationStatus;
  final String documentName;
  final String? adminRemarks;

  OrganizerProfile copyWith({
    String? organizationName,
    OrganizerType? organizerType,
    String? address,
    VerificationStatus? verificationStatus,
    String? documentName,
    String? adminRemarks,
  }) {
    return OrganizerProfile(
      organizationName: organizationName ?? this.organizationName,
      organizerType: organizerType ?? this.organizerType,
      address: address ?? this.address,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      documentName: documentName ?? this.documentName,
      adminRemarks: adminRemarks ?? this.adminRemarks,
    );
  }
}

class DonorAchievement {
  const DonorAchievement({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unlocked,
    required this.milestoneDonations,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool unlocked;
  final int milestoneDonations;
}
