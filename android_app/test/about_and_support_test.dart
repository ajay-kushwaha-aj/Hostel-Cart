import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/core/config/app_metadata.dart';
import 'package:hostelcart/features/about/data/faq_data.dart';
import 'package:hostelcart/features/about/presentation/about_screen.dart';
import 'package:hostelcart/features/about/presentation/faq_screen.dart';
import 'package:hostelcart/features/support/presentation/support_controller.dart';
import 'package:hostelcart/features/support/presentation/raise_complaint_screen.dart';
import 'package:hostelcart/shared/widgets/brand_logo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const platformChannel = MethodChannel('com.hostelcart.hostelcart/platform');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(platformChannel, null);
  });

  group('AboutScreen', () {
    testWidgets(
      'displays logo, versions, last updated date, legal links, contact info, and searchable FAQs',
      (tester) async {
        final openedUrls = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(platformChannel, (call) async {
              if (call.method == 'getAppVersion') {
                return {'versionName': '1.0.0', 'buildNumber': '1'};
              }
              if (call.method == 'openUrl') {
                final args = call.arguments as Map<dynamic, dynamic>;
                openedUrls.add(args['url'] as String);
                return true;
              }
              return null;
            });

        final router = GoRouter(
          initialLocation: '/about',
          routes: [
            GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
            GoRoute(path: '/faq', builder: (_, _) => const FaqScreen()),
            GoRoute(
              path: '/legal/terms',
              builder: (_, _) => const Scaffold(body: Text('Terms Page')),
            ),
            GoRoute(
              path: '/legal/privacy',
              builder: (_, _) => const Scaffold(body: Text('Privacy Page')),
            ),
            GoRoute(
              path: '/support',
              builder: (_, _) => const Scaffold(body: Text('Support Page')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(child: MaterialApp.router(routerConfig: router)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(BrandLogo), findsOneWidget);
        expect(find.text('Current Version'), findsOneWidget);
        expect(find.text('Installed Version'), findsOneWidget);
        expect(find.text('Last Updated'), findsOneWidget);
        expect(find.text(AppMetadata.lastUpdatedDate), findsOneWidget);

        await tester.scrollUntilVisible(find.text('Terms & Conditions'), 200);
        expect(find.text('Terms & Conditions'), findsOneWidget);
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('FAQs'), findsOneWidget);
        expect(find.textContaining('Final Draft'), findsNothing);
        expect(find.textContaining('1.0-draft'), findsNothing);
        expect(find.textContaining('frequently asked questions'), findsNothing);

        await tester.scrollUntilVisible(
          find.text(AppMetadata.contactEmail),
          200,
        );
        await tester.tap(find.text(AppMetadata.contactEmail));
        await tester.pump();
        expect(
          openedUrls.any(
            (u) => u.startsWith('mailto:ajaykushwahaa.aj@gmail.com'),
          ),
          isTrue,
        );

        await tester.scrollUntilVisible(
          find.text(AppMetadata.portfolioDisplay),
          200,
        );
        await tester.tap(find.text(AppMetadata.portfolioDisplay));
        await tester.pump();
        expect(openedUrls.contains('https://ajaykushwaha.me'), isTrue);

        // FAQs should NOT be expanded inline on AboutScreen; tapping FAQs opens FaqScreen
        expect(find.text('What is HostelCart?'), findsNothing);
        await tester.scrollUntilVisible(find.text('FAQs'), -200);
        await tester.tap(find.text('FAQs'));
        await tester.pumpAndSettle();

        expect(kHostelCartFaqs.length, greaterThanOrEqualTo(15));
        await tester.enterText(find.byType(TextField), 'Checkout Manifest');
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Can the group organizer see the products and quantities added?',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.text(
            'Can the group organizer see the products and quantities added?',
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            'visible inside the group and the Checkout Manifest',
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('RaiseComplaintScreen', () {
    testWidgets('stores user contact details on submitted complaint ticket', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/support/new',
        routes: [
          GoRoute(
            path: '/support/new',
            builder: (_, _) => const RaiseComplaintScreen(),
          ),
          GoRoute(
            path: '/support/:ticketId',
            builder: (_, state) => Scaffold(
              body: Text('Opened ${state.pathParameters['ticketId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Ajay Kushwaha',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'ajaykushwahaa.aj@gmail.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone Number (Optional)'),
        '9876543210',
      );
      await tester.scrollUntilVisible(
        find.widgetWithText(TextFormField, 'Subject'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'Split calculation issue',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Describe your issue or complaint'),
        'The proportional split rounded differently in my test group.',
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Complaint'));
      await tester.pumpAndSettle();

      final tickets = container.read(supportControllerProvider);
      expect(tickets.length, 1);
      expect(tickets.first.contactName, 'Ajay Kushwaha');
      expect(tickets.first.contactEmail, 'ajaykushwahaa.aj@gmail.com');
      expect(tickets.first.contactPhone, '9876543210');
      expect(find.text('Opened tkt_1'), findsOneWidget);
    });
  });
}
