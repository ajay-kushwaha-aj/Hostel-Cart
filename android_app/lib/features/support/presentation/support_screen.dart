import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import '../domain/support_models.dart';
import 'support_controller.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUid =
        ref.watch(authControllerProvider).user?.uid ?? 'local_dev_user';
    final myTickets = ref
        .watch(supportControllerProvider)
        .where((t) => t.createdByUid == currentUid)
        .toList();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colors.surfaceContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.support_agent_outlined, color: colors.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Need help with HostelCart?',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Submit a complaint with your details for any app issue, bug, group dispute, or privacy concern. Critical privacy/security reports are prioritized immediately; normal tickets receive a response within 2 business days.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => context.push('/support/new'),
                    icon: const Icon(Icons.report_problem_outlined),
                    label: const Text('Raise Complaint'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'My Tickets (${myTickets.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (myTickets.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No support tickets yet. Tap "Raise Complaint" if you need help.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < myTickets.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      onTap: () => context.push('/support/${myTickets[i].id}'),
                      leading: Icon(
                        myTickets[i].priority == TicketPriority.critical
                            ? Icons.priority_high
                            : Icons.support_agent_outlined,
                        color: myTickets[i].priority == TicketPriority.critical
                            ? colors.error
                            : colors.primary,
                      ),
                      title: Text(myTickets[i].subject),
                      subtitle: Text(
                        '${myTickets[i].ticketNumber} • ${myTickets[i].category.label} • ${myTickets[i].status.label}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
