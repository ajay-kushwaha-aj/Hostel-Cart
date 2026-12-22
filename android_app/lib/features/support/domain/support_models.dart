enum TicketCategory {
  accountLogin('Account / Login'),
  groupInvitation('Group Invitation'),
  cartCalculation('Cart Calculation'),
  privacyIssue('Privacy Issue'),
  paymentCoordination('Payment Coordination'),
  checkoutIssue('Checkout Issue'),
  userMisconduct('User Misconduct'),
  technicalBug('Technical Bug'),
  accountDeletion('Account Deletion'),
  other('Other');

  const TicketCategory(this.label);

  final String label;

  bool get isSecurityOrPrivacyCritical =>
      this == TicketCategory.privacyIssue ||
      this == TicketCategory.userMisconduct;
}

enum TicketPriority { low, normal, high, critical }

enum TicketStatus {
  open('OPEN', 'Open'),
  inProgress('IN_PROGRESS', 'In Progress'),
  waitingForUser('WAITING_FOR_USER', 'Waiting for You'),
  resolved('RESOLVED', 'Resolved'),
  closed('CLOSED', 'Closed');

  const TicketStatus(this.wireValue, this.label);

  final String wireValue;
  final String label;
}

class TicketMessage {
  const TicketMessage({
    required this.id,
    required this.senderUid,
    required this.senderRole,
    required this.body,
    required this.isInternal,
    required this.createdAt,
  });

  final String id;
  final String senderUid;
  final String senderRole;
  final String body;
  final bool isInternal;
  final DateTime createdAt;
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.ticketNumber,
    required this.createdByUid,
    required this.category,
    required this.subject,
    required this.description,
    this.relatedGroupId,
    this.contactName,
    this.contactEmail,
    this.contactPhone,
    required this.priority,
    this.status = TicketStatus.open,
    this.assignedToUid,
    this.messages = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ticketNumber;
  final String createdByUid;
  final TicketCategory category;
  final String subject;
  final String description;
  final String? relatedGroupId;
  final String? contactName;
  final String? contactEmail;
  final String? contactPhone;
  final TicketPriority priority;
  final TicketStatus status;
  final String? assignedToUid;
  final List<TicketMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Filters out internal agent notes before showing to ticket creator.
  List<TicketMessage> messagesVisibleTo(
    String viewerUid, {
    bool isAgent = false,
  }) {
    if (isAgent) return messages;
    if (viewerUid != createdByUid) return const [];
    return messages.where((m) => !m.isInternal).toList();
  }

  SupportTicket copyWith({
    TicketPriority? priority,
    TicketStatus? status,
    String? assignedToUid,
    List<TicketMessage>? messages,
    DateTime? updatedAt,
  }) {
    return SupportTicket(
      id: id,
      ticketNumber: ticketNumber,
      createdByUid: createdByUid,
      category: category,
      subject: subject,
      description: description,
      relatedGroupId: relatedGroupId,
      contactName: contactName,
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assignedToUid: assignedToUid ?? this.assignedToUid,
      messages: messages ?? this.messages,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.recipientUid,
    required this.title,
    required this.body,
    this.read = false,
    required this.createdAt,
  });

  final String id;
  final String recipientUid;
  final String title;
  final String body;
  final bool read;
  final DateTime createdAt;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      recipientUid: recipientUid,
      title: title,
      body: body,
      read: read ?? this.read,
      createdAt: createdAt,
    );
  }
}
