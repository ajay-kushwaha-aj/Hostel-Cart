import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/app.dart';

void main() {
  testWidgets('renders HostelCart home screen and 4-tab bottom navigation', (
    tester,
  ) async {
    await tester.pumpWidget(ProviderScope(child: HostelCartApp()));
    await tester.pumpAndSettle();

    expect(find.text('HostelCart'), findsOneWidget);
    expect(find.text('Create a Group'), findsOneWidget);
    expect(find.text('Join a Group'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('switches tabs and opens profile screen', (tester) async {
    await tester.pumpWidget(ProviderScope(child: HostelCartApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Account Deletion Request'), findsOneWidget);
  });
}
