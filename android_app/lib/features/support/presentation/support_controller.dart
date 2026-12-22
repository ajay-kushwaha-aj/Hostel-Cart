import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/support_models.dart';

class NotificationsController extends Notifier<List<AppNotification>> {
  int _seq = 1;

  @override
  List<AppNotification> build() => const [];

  void addPrivacySafeNotification({
    required String recipientUid,
    required String title,
    required String body,
  }) {
    final item = AppNotification(
      id: 'notif_${_seq++}',
      recipientUid: recipientUid,
      title: title,
      body: body,
      createdAt: DateTime.now().toUtc(),
    );
    state = [item, ...state];
  }

  void markRead(String notificationId) {
    state = state
        .map((n) => n.id == notificationId ? n.copyWith(read: true) : n)
        .toList();
  }
}

final notificationsControllerProvider =
    NotifierProvider<NotificationsController, List<AppNotification>>(
      NotificationsController.new,
    );

class SupportController extends Notifier<List<SupportTicket>> {
  int _ticketSeq = 1;
  int _msgSeq = 1;

  @override
  List<SupportTicket> build() => const [];

  SupportTicket createTicket({
    required String createdByUid,
    required TicketCategory category,
    required String subject,
    required String description,
    String? relatedGroupId,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
  }) {
    final cleanSubject = subject.trim();
    final cleanDescription = description.trim();
    if (cleanSubject.isEmpty || cleanDescription.isEmpty) {
      throw ArgumentError('Subject and description are required.');
    }

    final cleanName = contactName?.trim();
    final cleanEmail = contactEmail?.trim();
    final cleanPhone = contactPhone?.trim();

    final now = DateTime.now().toUtc();
    final seq = _ticketSeq++;
    // Server assigns priority — privacy/misconduct auto-escalated to CRITICAL.
    final priority = category.isSecurityOrPrivacyCritical
        ? TicketPriority.critical
        : TicketPriority.normal;

    final ticket = SupportTicket(
      id: 'tkt_$seq',
      ticketNumber: 'HC-${1000 + seq}',
      createdByUid: createdByUid,
      category: category,
      subject: cleanSubject,
      description: cleanDescription,
      relatedGroupId: (relatedGroupId?.trim().isEmpty ?? true)
          ? null
          : relatedGroupId!.trim(),
      contactName: (cleanName?.isEmpty ?? true) ? null : cleanName,
      contactEmail: (cleanEmail?.isEmpty ?? true) ? null : cleanEmail,
      contactPhone: (cleanPhone?.isEmpty ?? true) ? null : cleanPhone,
      priority: priority,
      createdAt: now,
      updatedAt: now,
    );

    state = [ticket, ...state];
    ref
        .read(notificationsControllerProvider.notifier)
        .addPrivacySafeNotification(
          recipientUid: createdByUid,
          title: 'Support ticket ${ticket.ticketNumber} created',
          body: 'We received your request and will respond per our support window.',
        );
    return ticket;
  }

  /// Users can reply to their own tickets, never mark internal or change status/priority.
  void addReply({
    required String ticketId,
    required String senderUid,
    required String body,
    bool isAgent = false,
    bool isInternal = false,
  }) {
    final cleanBody = body.trim();
    if (cleanBody.isEmpty) {
      throw ArgumentError('Message body cannot be empty.');
    }

    final index = state.indexWhere((t) => t.id == ticketId);
    if (index < 0) throw StateError('Ticket not found.');

    final ticket = state[index];
    if (!isAgent && ticket.createdByUid != senderUid) {
      throw StateError('You can only reply to your own support tickets.');
    }
    if (!isAgent && isInternal) {
      throw StateError('Only support agents can add internal notes.');
    }

    final msg = TicketMessage(
      id: 'msg_${_msgSeq++}',
      senderUid: senderUid,
      senderRole: isAgent ? 'SUPPORT_AGENT' : 'USER',
      body: cleanBody,
      isInternal: isInternal,
      createdAt: DateTime.now().toUtc(),
    );

    final updated = ticket.copyWith(
      messages: [...ticket.messages, msg],
      updatedAt: DateTime.now().toUtc(),
    );
    state = [
      for (final t in state)
        if (t.id == ticketId) updated else t,
    ];
  }

  /// Strictly authorized agents/admins may update status or priority.
  void updateStatusOrPriority({
    required String ticketId,
    required bool isAgentOrAdmin,
    TicketStatus? status,
    TicketPriority? priority,
  }) {
    if (!isAgentOrAdmin) {
      throw StateError('Users cannot change ticket priority or status.');
    }

    final index = state.indexWhere((t) => t.id == ticketId);
    if (index < 0) throw StateError('Ticket not found.');

    final ticket = state[index];
    final updated = ticket.copyWith(
      status: status ?? ticket.status,
      priority: priority ?? ticket.priority,
      updatedAt: DateTime.now().toUtc(),
    );
    state = [
      for (final t in state)
        if (t.id == ticketId) updated else t,
    ];

    if (status != null) {
      ref
          .read(notificationsControllerProvider.notifier)
          .addPrivacySafeNotification(
            recipientUid: ticket.createdByUid,
            title: 'Ticket ${ticket.ticketNumber} updated',
            body: 'Status changed to ${status.label}.',
          );
    }
  }
}

final supportControllerProvider =
    NotifierProvider<SupportController, List<SupportTicket>>(
      SupportController.new,
    );
