import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/presentation/auth_controller.dart';
import 'support_controller.dart';

class TicketDetailScreen extends ConsumerStatefulWidget {
  const TicketDetailScreen({required this.ticketId, super.key});

  final String ticketId;

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _replyController = TextEditingController();

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid =
        ref.watch(authControllerProvider).user?.uid ?? 'local_dev_user';
    final ticket = ref
        .watch(supportControllerProvider)
        .where((t) => t.id == widget.ticketId)
        .firstOrNull;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ticket')),
        body: const Center(child: Text('Ticket not found.')),
      );
    }

    final visibleMessages = ticket.messagesVisibleTo(currentUid);

    return Scaffold(
      appBar: AppBar(title: Text(ticket.ticketNumber)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ticket.subject, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(
                          '${ticket.category.label} • ${ticket.status.label} • Priority: ${ticket.priority.name.toUpperCase()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(ticket.description),
                        if ((ticket.contactName != null &&
                                ticket.contactName!.isNotEmpty) ||
                            (ticket.contactEmail != null &&
                                ticket.contactEmail!.isNotEmpty) ||
                            (ticket.contactPhone != null &&
                                ticket.contactPhone!.isNotEmpty)) ...[
                          const SizedBox(height: 14),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Text(
                            'Submitted Contact Details',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (ticket.contactName != null)
                            Text(
                              'Name: ${ticket.contactName}',
                              style: theme.textTheme.bodySmall,
                            ),
                          if (ticket.contactEmail != null)
                            Text(
                              'Email: ${ticket.contactEmail}',
                              style: theme.textTheme.bodySmall,
                            ),
                          if (ticket.contactPhone != null)
                            Text(
                              'Phone: ${ticket.contactPhone}',
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Conversation', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (visibleMessages.isEmpty)
                  Text(
                    'No replies yet.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                else
                  ...visibleMessages.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        color: m.senderUid == currentUid
                            ? colors.primaryContainer
                            : colors.surfaceContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.senderUid == currentUid
                                    ? 'You'
                                    : 'Support Agent',
                                style: theme.textTheme.labelMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(m.body),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      decoration: const InputDecoration(
                        hintText: 'Write a reply...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send reply',
                    onPressed: () {
                      final text = _replyController.text.trim();
                      if (text.isEmpty) return;
                      ref
                          .read(supportControllerProvider.notifier)
                          .addReply(
                            ticketId: ticket.id,
                            senderUid: currentUid,
                            body: text,
                          );
                      _replyController.clear();
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
