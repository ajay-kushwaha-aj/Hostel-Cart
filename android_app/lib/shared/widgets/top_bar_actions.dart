import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/support/presentation/support_controller.dart';

/// Shared top AppBar actions: Notifications bell (with unread dot) + Profile avatar.
class TopBarActions extends ConsumerWidget {
  const TopBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final unreadCount = ref
        .watch(notificationsControllerProvider)
        .where((n) => !n.read)
        .length;
    final user = ref.watch(authControllerProvider).user;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.push('/notifications'),
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            label: Text('$unreadCount'),
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
        IconButton(
          tooltip: 'Profile',
          onPressed: () => context.push('/profile'),
          icon: CircleAvatar(
            radius: 16,
            backgroundColor: colors.primaryContainer,
            child: (user?.displayName.isNotEmpty ?? false)
                ? Text(
                    user!.displayName[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimaryContainer,
                    ),
                  )
                : Icon(
                    Icons.person_outline,
                    size: 18,
                    color: colors.onPrimaryContainer,
                  ),
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}
