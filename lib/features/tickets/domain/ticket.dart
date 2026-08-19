import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { employee, technician, manager, admin }

enum TicketPriority { low, medium, high, critical }

enum TicketStatus {
  submitted,
  acknowledged,
  assigned,
  accepted,
  inProgress,
  waitingForParts,
  waitingForVendor,
  resolved,
  awaitingConfirmation,
  closed,
  cancelled,
  reopened,
}

extension TicketStatusX on TicketStatus {
  String get value => switch (this) {
    TicketStatus.inProgress => 'in_progress',
    TicketStatus.waitingForParts => 'waiting_for_parts',
    TicketStatus.waitingForVendor => 'waiting_for_vendor',
    TicketStatus.awaitingConfirmation => 'awaiting_confirmation',
    _ => name,
  };
  String get label => value
      .split('_')
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');

  static TicketStatus parse(String value) => TicketStatus.values.firstWhere(
    (status) => status.value == value,
    orElse: () => TicketStatus.submitted,
  );
}

class Ticket {
  const Ticket({
    required this.id,
    required this.ticketNumber,
    required this.organizationId,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.priority,
    required this.status,
    required this.reporterId,
    required this.locationLabel,
    required this.createdAt,
    this.assignedTechnicianId,
    this.assetId,
    this.slaResolutionDeadline,
    this.mediaUrls = const [],
  });

  final String id;
  final String ticketNumber;
  final String organizationId;
  final String title;
  final String description;
  final String categoryId;
  final TicketPriority priority;
  final TicketStatus status;
  final String reporterId;
  final String? assignedTechnicianId;
  final String? assetId;
  final String locationLabel;
  final DateTime createdAt;
  final DateTime? slaResolutionDeadline;
  final List<String> mediaUrls;

  factory Ticket.fromMap(String id, Map<String, dynamic> map) => Ticket(
    id: id,
    ticketNumber: map['ticketNumber'] as String? ?? 'Pending',
    organizationId: map['organizationId'] as String? ?? '',
    title: map['title'] as String? ?? '',
    description: map['description'] as String? ?? '',
    categoryId: map['categoryId'] as String? ?? 'other',
    priority: TicketPriority.values.firstWhere(
      (value) => value.name == map['priority'],
      orElse: () => TicketPriority.medium,
    ),
    status: TicketStatusX.parse(map['status'] as String? ?? 'submitted'),
    reporterId: map['reporterId'] as String? ?? '',
    assignedTechnicianId: map['assignedTechnicianId'] as String?,
    assetId: map['assetId'] as String?,
    locationLabel: map['locationLabel'] as String? ?? 'Location not set',
    createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    slaResolutionDeadline: (map['slaResolutionDeadline'] as Timestamp?)
        ?.toDate(),
    mediaUrls: List<String>.from(map['mediaUrls'] as List? ?? const []),
  );

  Map<String, dynamic> toMap() => {
    'ticketId': id,
    'ticketNumber': ticketNumber,
    'organizationId': organizationId,
    'title': title.trim(),
    'description': description.trim(),
    'categoryId': categoryId,
    'priority': priority.name,
    'status': status.value,
    'reporterId': reporterId,
    'assignedTechnicianId': assignedTechnicianId,
    'assetId': assetId,
    'locationLabel': locationLabel,
    'createdAt': Timestamp.fromDate(createdAt),
    'slaResolutionDeadline': slaResolutionDeadline == null
        ? null
        : Timestamp.fromDate(slaResolutionDeadline!),
    'mediaUrls': mediaUrls,
  };

  Ticket copyWith({TicketStatus? status, TicketPriority? priority}) => Ticket(
    id: id,
    ticketNumber: ticketNumber,
    organizationId: organizationId,
    title: title,
    description: description,
    categoryId: categoryId,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    reporterId: reporterId,
    assignedTechnicianId: assignedTechnicianId,
    assetId: assetId,
    locationLabel: locationLabel,
    createdAt: createdAt,
    slaResolutionDeadline: slaResolutionDeadline,
    mediaUrls: mediaUrls,
  );
}

abstract final class PriorityAssistant {
  static TicketPriority suggest(String text) {
    final normalized = text.toLowerCase();
    if (_has(normalized, [
      'gas leak',
      'fire',
      'trapped',
      'electricity',
      'flood',
    ])) {
      return TicketPriority.critical;
    }
    if (_has(normalized, ['leak', 'sparking', 'smoke', 'security'])) {
      return TicketPriority.high;
    }
    if (_has(normalized, ['not cold', 'blocked', 'broken', 'no power'])) {
      return TicketPriority.medium;
    }
    return TicketPriority.low;
  }

  static bool _has(String value, List<String> terms) =>
      terms.any(value.contains);
}
