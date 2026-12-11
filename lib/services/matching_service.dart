import '../core/constants/blood_constants.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';

/// Abstraction for future backend geo-matching engine.
/// IMPORTANT: Preliminary matching only — never determines clinical eligibility
/// or substitutes laboratory cross-matching.
abstract class MatchingService {
  List<DonorMatchResult> findPotentiallyCompatibleDonors({
    required BloodGroup recipientBloodGroup,
    required BloodComponent component,
    required String city,
    required double radiusKm,
    required List<AppUser> allUsers,
    Set<String> alreadyContactedDonorIds = const {},
  });

  bool hasPotentialDuplicate({
    required BloodGroup bloodGroup,
    required BloodComponent component,
    required String hospitalName,
    required List<BloodRequest> existingRequests,
  });
}

class MockMatchingService implements MatchingService {
  static const Map<String, double> _cityBaseDistances = {
    'Kalawad Road': 2.1,
    'University Road': 3.1,
    '150 Feet Ring Road': 3.8,
    'Yagnik Road': 4.5,
    'Race Course Ring Road': 2.7,
    'Navrangpura': 3.2,
    'Vesu': 4.9,
    'Alkapuri': 5.4,
  };

  @override
  List<DonorMatchResult> findPotentiallyCompatibleDonors({
    required BloodGroup recipientBloodGroup,
    required BloodComponent component,
    required String city,
    required double radiusKm,
    required List<AppUser> allUsers,
    Set<String> alreadyContactedDonorIds = const {},
  }) {
    final results = <DonorMatchResult>[];

    for (final user in allUsers) {
      if (user.role != UserRole.donor) continue;
      if (!user.isActive || user.isSuspended) continue;
      final profile = user.donorProfile;
      if (profile == null) continue;
      if (!profile.isAvailable) continue;
      if (!user.contactConsent || !user.locationConsent) continue;
      if (alreadyContactedDonorIds.contains(user.id)) continue;

      final compatible = _isComponentCompatible(
        donor: profile.bloodGroup,
        recipient: recipientBloodGroup,
        component: component,
      );
      if (!compatible) continue;

      final baseDist = _cityBaseDistances[user.area] ?? 4.2;
      final approxDist = user.city.toLowerCase() == city.toLowerCase()
          ? baseDist
          : baseDist + 8.5;

      if (approxDist <= radiusKm) {
        final initials = user.name.split(' ').first;
        results.add(
          DonorMatchResult(
            donorId: user.id,
            donorDisplayAlias: 'Donor #${user.id.toUpperCase()} ($initials)',
            bloodGroup: profile.bloodGroup,
            approxDistanceKm: approxDist,
            area: '${user.area}, ${user.city}',
            responseState: DonorResponseState.pending,
            deliveryStatus: user.whatsappOptIn
                ? WhatsAppDeliveryStatus.delivered
                : WhatsAppDeliveryStatus.sent,
            maskedPhone: user.phone,
          ),
        );
      }
    }

    results.sort((a, b) => a.approxDistanceKm.compareTo(b.approxDistanceKm));
    return results;
  }

  bool _isComponentCompatible({
    required BloodGroup donor,
    required BloodGroup recipient,
    required BloodComponent component,
  }) {
    if (component == BloodComponent.plasma) {
      // Plasma compatibility is inverse of RBCs (AB universal plasma donor),
      // kept simplified for preliminary discovery only.
      if (donor == BloodGroup.abPos || donor == BloodGroup.abNeg) return true;
      return donor == recipient;
    }
    return donor.canPotentiallyDonateTo(recipient);
  }

  @override
  bool hasPotentialDuplicate({
    required BloodGroup bloodGroup,
    required BloodComponent component,
    required String hospitalName,
    required List<BloodRequest> existingRequests,
  }) {
    final now = DateTime.now();
    return existingRequests.any((r) =>
        !r.status.isTerminal &&
        r.bloodGroup == bloodGroup &&
        r.component == component &&
        r.hospitalName.toLowerCase() == hospitalName.toLowerCase() &&
        now.difference(r.createdAt).inHours < 6);
  }
}
