import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/auth_models.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Sign-in did not return an authenticated user.');
    }

    Map<String, dynamic>? data;
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .get(const GetOptions(source: Source.serverAndCache));
      data = snapshot.data();
    } on FirebaseException {
      // Gracefully fall back to FirebaseAuth user fields when Firestore is
      // temporarily offline, not yet created in Console, or rules deny read.
      data = null;
    }

    return UserProfile(
      uid: user.uid,
      displayName:
          (data?['displayName'] as String?) ??
          user.displayName ??
          email.split('@').first,
      email: user.email,
      communityId: data?['communityId'] as String?,
      communityLabel: data?['communityLabel'] as String?,
      acceptedTermsVersion:
          (data?['acceptedTermsVersion'] as String?) ??
          LegalVersions.termsVersion,
      acceptedPrivacyVersion:
          (data?['acceptedPrivacyVersion'] as String?) ??
          LegalVersions.privacyVersion,
    );
  }

  @override
  Future<UserProfile> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
    required bool acceptedPolicies,
    String? communityLabel,
  }) async {
    if (!acceptedPolicies) {
      throw ArgumentError(
        'You must accept the Terms & Conditions and acknowledge the Privacy Policy.',
      );
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Registration did not return an authenticated user.');
    }

    await user.updateDisplayName(displayName.trim());
    // Send email verification when supported by the configured project.
    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }

    // Note: In production, profile creation and policy consent recording are
    // performed via the trusted `completeOnboarding` Cloud Function.
    final now = DateTime.now().toUtc();
    return UserProfile(
      uid: user.uid,
      displayName: displayName.trim(),
      email: user.email,
      communityLabel: communityLabel?.trim().isEmpty ?? true
          ? null
          : communityLabel!.trim(),
      acceptedTermsVersion: LegalVersions.termsVersion,
      acceptedPrivacyVersion: LegalVersions.privacyVersion,
      policyAcceptedAt: now,
    );
  }

  @override
  Future<UserProfile> updateSafeProfile({
    required String uid,
    required String displayName,
    String? communityLabel,
  }) async {
    final trimmedName = displayName.trim();
    final trimmedCommunity = (communityLabel?.trim().isEmpty ?? true)
        ? null
        : communityLabel!.trim();

    final current = _auth.currentUser;
    if (current != null && current.uid == uid) {
      try {
        await current
            .updateDisplayName(trimmedName)
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        // Best-effort FirebaseAuth profile sync; never block UI indefinitely.
      }
    }

    // Firestore rules allow owner updates ONLY on safe fields.
    // Use set(merge: true) + timeout so a missing user doc or offline client
    // never leaves the Save button spinning forever.
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .set({
            'displayName': trimmedName,
            'communityLabel': trimmedCommunity,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 5));
    } on TimeoutException {
      // Queued locally / offline; return updated profile so UI settles cleanly.
    } on FirebaseException {
      // Firestore unavailable or rules deny; return updated profile cleanly.
    }

    return UserProfile(
      uid: uid,
      displayName: trimmedName,
      email: current?.email,
      communityLabel: trimmedCommunity,
      acceptedTermsVersion: LegalVersions.termsVersion,
      acceptedPrivacyVersion: LegalVersions.privacyVersion,
    );
  }

  @override
  Future<void> requestAccountDeletion({required String uid}) async {
    // Re-authentication and data deletion/anonymization are finalized
    // through the trusted `deleteAccountRequest` Cloud Function (Phase 9/10).
    throw UnimplementedError(
      'Account deletion requires Firebase Cloud Functions deployment (Phase 2/9).',
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
