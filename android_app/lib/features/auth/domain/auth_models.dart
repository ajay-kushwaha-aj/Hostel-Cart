enum AccountStatus { active, suspended, deletionPending, deleted }

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    this.email,
    this.photoUrl,
    this.communityId,
    this.communityLabel,
    this.accountStatus = AccountStatus.active,
    required this.acceptedTermsVersion,
    required this.acceptedPrivacyVersion,
    this.policyAcceptedAt,
  });

  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;
  final String? communityId;
  final String? communityLabel;
  final AccountStatus accountStatus;
  final String acceptedTermsVersion;
  final String acceptedPrivacyVersion;
  final DateTime? policyAcceptedAt;

  UserProfile copyWith({
    String? displayName,
    String? communityLabel,
    String? communityId,
    AccountStatus? accountStatus,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      photoUrl: photoUrl,
      communityId: communityId ?? this.communityId,
      communityLabel: communityLabel ?? this.communityLabel,
      accountStatus: accountStatus ?? this.accountStatus,
      acceptedTermsVersion: acceptedTermsVersion,
      acceptedPrivacyVersion: acceptedPrivacyVersion,
      policyAcceptedAt: policyAcceptedAt,
    );
  }
}

class AuthSessionState {
  const AuthSessionState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.hasSeenOnboarding = false,
  });

  final UserProfile? user;
  final bool isLoading;
  final String? errorMessage;
  final bool hasSeenOnboarding;

  bool get isAuthenticated => user != null;

  AuthSessionState copyWith({
    UserProfile? user,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? hasSeenOnboarding,
  }) {
    return AuthSessionState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    );
  }
}
