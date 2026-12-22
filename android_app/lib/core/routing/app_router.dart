import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/about/presentation/about_screen.dart';
import '../../features/about/presentation/faq_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/cart_items/domain/cart_item_models.dart';
import '../../features/cart_items/presentation/add_edit_item_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/cost_splitting/presentation/charge_split_screen.dart';
import '../../features/group_orders/domain/group_order_models.dart';
import '../../features/group_orders/presentation/create_group_screen.dart';
import '../../features/group_orders/presentation/group_detail_screen.dart';
import '../../features/group_orders/presentation/groups_screen.dart';
import '../../features/group_orders/presentation/join_group_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/invite/presentation/app_invite_screen.dart';
import '../../features/legal/presentation/legal_document_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/order_history/presentation/my_orders_screen.dart';
import '../../features/privacy/presentation/privacy_settings_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/support/presentation/raise_complaint_screen.dart';
import '../../features/support/presentation/support_screen.dart';
import '../../features/support/presentation/ticket_detail_screen.dart';
import '../../shared/widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter createAppRouter({String initialLocation = '/splash'}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 520),
          child: const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/groups/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final platformId = state.uri.queryParameters['platform'];
          final initialPlatform = platformId == null
              ? null
              : RetailerPlatform.values
                    .where((p) => p.id == platformId)
                    .firstOrNull;
          return CreateGroupScreen(initialPlatform: initialPlatform);
        },
      ),
      GoRoute(
        path: '/groups/join',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const JoinGroupScreen(),
      ),
      GoRoute(
        path: '/groups/:groupId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            GroupDetailScreen(groupId: state.pathParameters['groupId']!),
      ),
      GoRoute(
        path: '/groups/:groupId/items/add',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            AddEditItemScreen(groupId: state.pathParameters['groupId']!),
      ),
      GoRoute(
        path: '/groups/:groupId/items/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => AddEditItemScreen(
          groupId: state.pathParameters['groupId']!,
          existingItem: state.extra as CartItem?,
        ),
      ),
      GoRoute(
        path: '/groups/:groupId/privacy',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            PrivacySettingsScreen(groupId: state.pathParameters['groupId']!),
      ),
      GoRoute(
        path: '/groups/:groupId/split',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            ChargeSplitScreen(groupId: state.pathParameters['groupId']!),
      ),
      GoRoute(
        path: '/groups/:groupId/checkout',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            CheckoutScreen(groupId: state.pathParameters['groupId']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const MyOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/groups',
                builder: (context, state) => const GroupsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/invite',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AppInviteScreen(),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/faq',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FaqScreen(),
      ),
      GoRoute(
        path: '/legal/privacy',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => LegalDocumentScreen.privacyPolicy(),
      ),
      GoRoute(
        path: '/legal/terms',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => LegalDocumentScreen.terms(),
      ),
      GoRoute(
        path: '/support',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: '/support/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RaiseComplaintScreen(),
      ),
      GoRoute(
        path: '/support/:ticketId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            TicketDetailScreen(ticketId: state.pathParameters['ticketId']!),
      ),
    ],
  );
}
