import '../domain/auth_models.dart';

/// Current policy versions recorded upon user acceptance.
abstract final class LegalVersions {
  static const String termsVersion = '1.0 (Final Draft)';
  static const String privacyVersion = '1.0-draft';
}

abstract class AuthRepository {
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserProfile> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
    required bool acceptedPolicies,
    String? communityLabel,
  });

  Future<UserProfile> updateSafeProfile({
    required String uid,
    required String displayName,
    String? communityLabel,
  });

  Future<void> requestAccountDeletion({required String uid});

  Future<void> signOut();
}

/// Safe validators shared between Auth forms and unit tests.
abstract final class AuthValidators {
  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Display name is required.';
    if (trimmed.length < 2) return 'Enter at least 2 characters.';
    if (trimmed.length > 50) return 'Display name must be under 50 characters.';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email address is required.';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }
}
