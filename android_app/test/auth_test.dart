import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/auth/data/auth_repository.dart';
import 'package:hostelcart/features/auth/domain/auth_models.dart';
import 'package:hostelcart/features/auth/presentation/auth_controller.dart';
import 'package:hostelcart/features/auth/presentation/login_screen.dart';
import 'package:hostelcart/features/auth/presentation/register_screen.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthRepository implements AuthRepository {
  bool shouldFail = false;

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (shouldFail) {
      throw Exception('invalid-credential');
    }
    return UserProfile(
      uid: 'uid_1',
      displayName: 'Ajay',
      email: email,
      acceptedTermsVersion: LegalVersions.termsVersion,
      acceptedPrivacyVersion: LegalVersions.privacyVersion,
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
      throw ArgumentError('Policies required');
    }
    return UserProfile(
      uid: 'uid_2',
      displayName: displayName,
      email: email,
      communityLabel: communityLabel,
      acceptedTermsVersion: LegalVersions.termsVersion,
      acceptedPrivacyVersion: LegalVersions.privacyVersion,
      policyAcceptedAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<UserProfile> updateSafeProfile({
    required String uid,
    required String displayName,
    String? communityLabel,
  }) async {
    return UserProfile(
      uid: uid,
      displayName: displayName,
      communityLabel: communityLabel,
      acceptedTermsVersion: LegalVersions.termsVersion,
      acceptedPrivacyVersion: LegalVersions.privacyVersion,
    );
  }

  @override
  Future<void> requestAccountDeletion({required String uid}) async {}

  @override
  Future<void> signOut() async {}
}

void main() {
  group('AuthValidators', () {
    test('validates display name bounds', () {
      expect(AuthValidators.validateDisplayName(''), isNotNull);
      expect(AuthValidators.validateDisplayName('A'), isNotNull);
      expect(AuthValidators.validateDisplayName('Ajay'), isNull);
    });

    test('validates email format', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
      expect(AuthValidators.validateEmail('ajay@campus.edu'), isNull);
    });

    test('validates password length', () {
      expect(AuthValidators.validatePassword('short'), isNotNull);
      expect(AuthValidators.validatePassword('StrongPass123'), isNull);
    });
  });

  group('AuthController', () {
    test(
      'handles successful sign-in, invalid credentials, and sign-out',
      () async {
        final fakeRepo = _FakeAuthRepository();
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
        );
        addTearDown(container.dispose);

        final controller = container.read(authControllerProvider.notifier);

        fakeRepo.shouldFail = true;
        final failResult = await controller.signIn(
          email: 'ajay@campus.edu',
          password: 'wrongpassword',
        );
        expect(failResult, isFalse);
        expect(container.read(authControllerProvider).isAuthenticated, isFalse);
        expect(
          container.read(authControllerProvider).errorMessage,
          'Invalid email or password.',
        );

        fakeRepo.shouldFail = false;
        final okResult = await controller.signIn(
          email: 'ajay@campus.edu',
          password: 'StrongPass123',
        );
        expect(okResult, isTrue);
        expect(container.read(authControllerProvider).user?.uid, 'uid_1');

        await controller.signOut();
        expect(container.read(authControllerProvider).isAuthenticated, isFalse);
      },
    );

    test('blocks registration without accepting policies', () async {
      final fakeRepo = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
      );
      addTearDown(container.dispose);

      final controller = container.read(authControllerProvider.notifier);
      final blocked = await controller.register(
        displayName: 'Ajay',
        email: 'ajay@campus.edu',
        password: 'StrongPass123',
        acceptedPolicies: false,
      );
      expect(blocked, isFalse);
      expect(container.read(authControllerProvider).isAuthenticated, isFalse);

      final allowed = await controller.register(
        displayName: 'Ajay',
        email: 'ajay@campus.edu',
        password: 'StrongPass123',
        acceptedPolicies: true,
        communityLabel: 'Hostel Block A',
      );
      expect(allowed, isTrue);
      expect(
        container.read(authControllerProvider).user?.acceptedTermsVersion,
        LegalVersions.termsVersion,
      );
    });
  });

  group('Auth screens', () {
    testWidgets('LoginScreen renders and validates empty form', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())),
      );
      final signInBtn = find.widgetWithText(FilledButton, 'Sign In');
      await tester.ensureVisible(signInBtn);
      await tester.pump();
      await tester.tap(signInBtn);
      await tester.pump();
      expect(find.text('Email address is required.'), findsOneWidget);
      expect(
        find.text('Password must be at least 8 characters.'),
        findsOneWidget,
      );
    });

    testWidgets('RegisterScreen renders policy consent checkbox', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RegisterScreen())),
      );
      expect(find.text('Create Account'), findsWidgets);
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
    });

    test('maps configuration-not-found error to actionable message', () async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(_ConfigMissingAuthRepo()),
        ],
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(authControllerProvider.notifier)
          .register(
            displayName: 'Ajay',
            email: 'ajay@campus.edu',
            password: 'StrongPass123',
            acceptedPolicies: true,
          );
      expect(ok, isFalse);
      expect(
        container.read(authControllerProvider).errorMessage,
        contains('Firebase Console'),
      );
    });
  });
}

class _ConfigMissingAuthRepo implements AuthRepository {
  @override
  Future<UserProfile> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
    required bool acceptedPolicies,
    String? communityLabel,
  }) async {
    throw Exception(
      'firebase_auth/unknown An internal error has occurred. Configuration not found.',
    );
  }

  @override
  Future<void> requestAccountDeletion({required String uid}) async {}

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    throw Exception('Configuration not found');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<UserProfile> updateSafeProfile({
    required String uid,
    required String displayName,
    String? communityLabel,
  }) async {
    throw UnimplementedError();
  }
}
