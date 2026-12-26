enum CommunicationKind { notification, banner, popup }

enum CommunicationStatus { draft, active, sent, inactive }

class CommunicationItem {
  const CommunicationItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.message,
    required this.audience,
    required this.channel,
    required this.mediaUrl,
    required this.destination,
    required this.status,
    required this.createdAt,
    this.mediaType = 'image',
    this.order = 0,
    this.startAt,
    this.endAt,
    this.frequency = 'oncePerUser',
    this.priority = 0,
    this.dismissible = true,
    this.primaryAction = '',
    this.secondaryAction = '',
    this.deliveryStatus = '',
    this.failureReason = '',
    this.recipientIds = const [],
    this.recipientType = 'driver',
  });

  final String id;
  final CommunicationKind kind;
  final String title, message, audience, channel, mediaUrl, destination;
  final CommunicationStatus status;
  final DateTime createdAt;
  final String mediaType, frequency, primaryAction, secondaryAction;
  final int order, priority;
  final DateTime? startAt, endAt;
  final bool dismissible;
  final String deliveryStatus, failureReason;
  final List<String> recipientIds;
  final String recipientType;

  CommunicationItem withStatus(CommunicationStatus value) => CommunicationItem(
    id: id,
    kind: kind,
    title: title,
    message: message,
    audience: audience,
    channel: channel,
    mediaUrl: mediaUrl,
    destination: destination,
    status: value,
    createdAt: createdAt,
    mediaType: mediaType,
    order: order,
    startAt: startAt,
    endAt: endAt,
    frequency: frequency,
    priority: priority,
    dismissible: dismissible,
    primaryAction: primaryAction,
    secondaryAction: secondaryAction,
    deliveryStatus: deliveryStatus,
    failureReason: failureReason,
    recipientIds: recipientIds,
    recipientType: recipientType,
  );
}
