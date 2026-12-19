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
                  Text(
                    'Support Response Targets',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Critical privacy/security tickets are prioritized as soon as operationally possible. Normal issues typically receive a response within 2 business days.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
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
                children: myTickets.map((ticket) {
                  return ListTile(
                    onTap: () => context.push('/support/${ticket.id}'),
                    leading: Icon(
                      ticket.priority == TicketPriority.critical
                          ? Icons.priority_high
                          : Icons.support_agent_outlined,
                      color: ticket.priority == TicketPriority.critical
                          ? colors.error
                          : colors.primary,
                    ),
                    title: Text(ticket.subject),
                    subtitle: Text(
                      '${ticket.ticketNumber} • ${ticket.category.label} • ${ticket.status.label}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
