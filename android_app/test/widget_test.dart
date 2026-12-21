import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/app.dart';
import 'package:hostelcart/shared/widgets/app_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'plays animated Splash, defaults to Sign-In, reaches 3-tab Home with greeting, top Notifications & Profile, Settings, and DPDP legal screens',
    (tester) async {
      await tester.pumpWidget(ProviderScope(child: HostelCartApp()));
      // Verify animated Splash renders first
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Shop Together. Save Together.'), findsOneWidget);
      // Let Splash animation complete and transition directly to Sign-In
      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Welcome back'), findsOneWidget);

      final guestBtn = find.text('Explore without signing in');
      await tester.ensureVisible(guestBtn);
      await tester.pump();
      await tester.tap(guestBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Create a Group'), findsOneWidget);
      expect(find.text('Join a Group'), findsOneWidget);
      // 3-tab floating pill bottom navigation (Notifications moved to top AppBar)
      expect(find.byType(AppShell), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppShell),
          matching: find.text('Home'),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(find.byTooltip('Profile'), findsOneWidget);

      // Open top-bar Notifications
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('All caught up'), findsOneWidget);
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 200));

      // Open Profile -> Settings
      await tester.tap(find.byTooltip('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('App Preferences'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Help & Community'), findsOneWidget);
      expect(find.text('Share HostelCart'), findsOneWidget);
      expect(find.text('My Orders'), findsNothing);
      expect(find.text('My Groups'), findsNothing);
      expect(find.text('Privacy Policy (DPDP Act)'), findsNothing);
      expect(find.text('Terms & Conditions'), findsNothing);
      expect(find.text('Account Deletion Request'), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Theme Mode'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Account Deletion Request'),
        300,
      );
      expect(find.text('Account Deletion Request'), findsOneWidget);
    },
  );

  testWidgets(
    'RegisterScreen renders Remember me and in-app legal links without overflow on compact 320x640 phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(ProviderScope(child: HostelCartApp()));
      await tester.pump(const Duration(milliseconds: 2500));
      await tester.pump(const Duration(milliseconds: 600));
      final createBtn = find.text('Create an Account');
      await tester.ensureVisible(createBtn);
      await tester.pump();
      await tester.tap(createBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Remember me'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Privacy Policy'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Privacy Policy'), findsWidgets);
      expect(find.text('Terms & Conditions'), findsWidgets);
    },
  );
}
