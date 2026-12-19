import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostelcart/features/support/domain/support_models.dart';
import 'package:hostelcart/features/support/presentation/support_controller.dart';

void main() {
  group('SupportController & Notifications', () {
    test('auto-escalates privacy issues to CRITICAL and notifies creator', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ticket = container
          .read(supportControllerProvider.notifier)
          .createTicket(
            createdByUid: 'u1',
            category: TicketCategory.privacyIssue,
            subject: 'Unexpected visibility concern',
            description: 'Please review permissions on group g1.',
          );

      expect(ticket.priority, TicketPriority.critical);
      final notifications = container.read(notificationsControllerProvider);
      expect(notifications.length, 1);
      expect(notifications.first.recipientUid, 'u1');
    });

    test('denies user changing priority/status or adding internal notes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final controller = container.read(supportControllerProvider.notifier);
      final ticket = controller.createTicket(
        createdByUid: 'u1',
        category: TicketCategory.technicalBug,
        subject: 'Crash on screen',
        description: 'App closed unexpectedly.',
      );

      expect(
        () => controller.updateStatusOrPriority(
          ticketId: ticket.id,
          isAgentOrAdmin: false,
          priority: TicketPriority.critical,
        ),
        throwsStateError,
      );

      expect(
        () => controller.addReply(
          ticketId: ticket.id,
          senderUid: 'u1',
          body: 'Spoofed internal note',
          isAgent: false,
          isInternal: true,
        ),
        throwsStateError,
      );

      // Agent adds internal note + public reply -> creator sees only public reply
      controller.addReply(
        ticketId: ticket.id,
        senderUid: 'agent1',
        body: 'Internal investigation note',
        isAgent: true,
        isInternal: true,
      );
      controller.addReply(
        ticketId: ticket.id,
        senderUid: 'agent1',
        body: 'We are looking into your report.',
        isAgent: true,
        isInternal: false,
      );

      final updated = container
          .read(supportControllerProvider)
          .firstWhere((t) => t.id == ticket.id);
      expect(updated.messagesVisibleTo('u1').length, 1);
      expect(updated.messagesVisibleTo('outsider'), isEmpty);
      expect(updated.messagesVisibleTo('agent1', isAgent: true).length, 2);

      // Agent status update emits notification
      controller.updateStatusOrPriority(
        ticketId: ticket.id,
        isAgentOrAdmin: true,
        status: TicketStatus.resolved,
      );
      expect(container.read(notificationsControllerProvider).length, 2);
    });
  });
}
