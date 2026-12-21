import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/firebase_auth_repository.dart';
import '../domain/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

class AuthController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState();

  void completeOnboarding() {
    state = state.copyWith(hasSeenOnboarding: true);
  }

  Future<bool> signIn({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await ref
          .read(authRepositoryProvider)
          .signInWithEmail(email: email, password: password);
      state = state.copyWith(user: profile, isLoading: false, clearError: true);
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _friendlyError(error),
      );
      return false;
    }
  }

  Future<bool> register({
    required String displayName,
    required String email,
    required String password,
    required bool acceptedPolicies,
    String? communityLabel,
  }) async {
    if (!acceptedPolicies) {
      state = state.copyWith(
        errorMessage: 'Please accept the Terms & Conditions and acknowledge the Privacy Policy.',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final profile = await ref
          .read(authRepositoryProvider)
          .registerWithEmail(
            displayName: displayName,
            email: email,
            password: password,
            acceptedPolicies: acceptedPolicies,
            communityLabel: communityLabel,
          );
      state = state.copyWith(user: profile, isLoading: false, clearError: true);
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _friendlyError(error),
      );
      return false;
    }
  }

  Future<bool> updateProfile({
    required String displayName,
    String? communityLabel,
  }) async {
    final current = state.user;
    if (current == null) return false;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateSafeProfile(
            uid: current.uid,
            displayName: displayName,
            communityLabel: communityLabel,
          );
      state = state.copyWith(user: updated, isLoading: false, clearError: true);
      return true;
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _friendlyError(error),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      state = state.copyWith(clearUser: true, isLoading: false);
    }
  }

  String _friendlyError(Object error) {
    final text = error.toString();
    final lower = text.toLowerCase();
    if (lower.contains('configuration not found') ||
        lower.contains('configuration-not-found') ||
        lower.contains('operation-not-allowed')) {
      return 'Email/Password sign-in is not enabled in Firebase Authentication yet. Enable it in Firebase Console → Authentication → Sign-in method.';
    }
    if (lower.contains('network')) {
      return 'Network error. Please check your connection and try again.';
    }
    if (lower.contains('wrong-password') ||
        lower.contains('invalid-credential') ||
        lower.contains('user-not-found')) {
      return 'Invalid email or password.';
    }
    if (lower.contains('email-already-in-use')) {
      return 'An account with this email already exists.';
    }
    if (lower.contains('weak-password')) {
      return 'Please choose a stronger password (at least 8 characters).';
    }
    if (lower.contains('too-many-requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthSessionState>(AuthController.new);
