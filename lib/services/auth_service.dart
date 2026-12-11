import '../core/constants/blood_constants.dart';
import '../models/user_model.dart';

/// Abstraction for future Firebase/OAuth/REST Authentication integration.
abstract class AuthService {
  AppUser? authenticateDemo({
    required String identifier,
    required UserRole role,
    required List<AppUser> users,
  });

  bool verifySimulatedOtp(String code);
}

class MockAuthService implements AuthService {
  @override
  AppUser? authenticateDemo({
    required String identifier,
    required UserRole role,
    required List<AppUser> users,
  }) {
    final trimmed = identifier.trim().toLowerCase();
    for (final user in users) {
      if (user.role == role &&
          (user.email.toLowerCase() == trimmed ||
              user.phone.replaceAll(' ', '').toLowerCase() ==
                  trimmed.replaceAll(' ', ''))) {
        return user;
      }
    }
    // Fallback to first active user for the selected role in demo mode
    for (final user in users) {
      if (user.role == role && user.isActive) return user;
    }
    return null;
  }

  @override
  bool verifySimulatedOtp(String code) {
    final cleaned = code.trim();
    return cleaned.length == 6 && RegExp(r'^\d{6}$').hasMatch(cleaned);
  }
}
