import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opscare/core/services/firebase_bootstrap.dart';
import 'package:opscare/features/tickets/domain/ticket.dart';
import 'package:uuid/uuid.dart';

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  if (FirebaseBootstrap.isConfigured) return FirestoreTicketRepository();
  return PreviewTicketRepository();
});

abstract interface class TicketRepository {
  Stream<List<Ticket>> watchTickets(String organizationId);
  Future<Ticket?> getTicket(String id);
  Future<String> createTicket(Ticket ticket);
  Future<void> transition(Ticket ticket, TicketStatus next, String actorId);
}

class FirestoreTicketRepository implements TicketRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Stream<List<Ticket>> watchTickets(String organizationId) => _db
      .collection('tickets')
      .where('organizationId', isEqualTo: organizationId)
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Ticket.fromMap(doc.id, doc.data()))
            .toList(),
      );

  @override
  Future<Ticket?> getTicket(String id) async {
    final doc = await _db.collection('tickets').doc(id).get();
    return doc.exists ? Ticket.fromMap(doc.id, doc.data()!) : null;
  }

  @override
  Future<String> createTicket(Ticket ticket) async {
    // A callable Cloud Function must replace the pending display number in the
    // same transaction as its organization-scoped counter increment.
    final ref = _db.collection('tickets').doc();
    await ref.set({...ticket.toMap(), 'ticketId': ref.id});
    return ref.id;
  }

  @override
  Future<void> transition(
    Ticket ticket,
    TicketStatus next,
    String actorId,
  ) async {
    final ticketRef = _db.collection('tickets').doc(ticket.id);
    final updateRef = _db.collection('ticket_updates').doc();
    await _db.runTransaction((transaction) async {
      final current = await transaction.get(ticketRef);
      if (!current.exists) throw StateError('Ticket no longer exists.');
      transaction.update(ticketRef, {
        'status': next.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(updateRef, {
        'ticketId': ticket.id,
        'organizationId': ticket.organizationId,
        'userId': actorId,
        'type': 'status_changed',
        'oldStatus': ticket.status.value,
        'newStatus': next.value,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}

class PreviewTicketRepository implements TicketRepository {
  final _tickets = <Ticket>[
    Ticket(
      id: 'preview-critical',
      ticketNumber: 'OPS-2026-00481',
      organizationId: 'preview-org',
      title: 'Water leakage near electrical room',
      description: 'Active leak visible beside the distribution board.',
      categoryId: 'Plumbing',
      priority: TicketPriority.critical,
      status: TicketStatus.inProgress,
      reporterId: 'preview-user',
      assignedTechnicianId: 'preview-tech',
      locationLabel: 'Building A • Level 1 • Electrical Room',
      createdAt: DateTime.now().subtract(const Duration(minutes: 52)),
      slaResolutionDeadline: DateTime.now().add(const Duration(minutes: 8)),
    ),
    Ticket(
      id: 'preview-light',
      ticketNumber: 'OPS-2026-00477',
      organizationId: 'preview-org',
      title: 'Flickering hallway light',
      description: 'Light beside meeting room flashes intermittently.',
      categoryId: 'Lighting',
      priority: TicketPriority.medium,
      status: TicketStatus.assigned,
      reporterId: 'preview-user',
      locationLabel: 'HQ • Level 2 • East Hallway',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  @override
  Stream<List<Ticket>> watchTickets(String organizationId) =>
      Stream.value(List.unmodifiable(_tickets));

  @override
  Future<Ticket?> getTicket(String id) async =>
      _tickets.where((ticket) => ticket.id == id).firstOrNull;

  @override
  Future<String> createTicket(Ticket ticket) async {
    final id = const Uuid().v4();
    _tickets.insert(
      0,
      Ticket(
        id: id,
        ticketNumber: 'LOCAL-PENDING',
        organizationId: ticket.organizationId,
        title: ticket.title,
        description: ticket.description,
        categoryId: ticket.categoryId,
        priority: ticket.priority,
        status: ticket.status,
        reporterId: ticket.reporterId,
        locationLabel: ticket.locationLabel,
        createdAt: ticket.createdAt,
      ),
    );
    return id;
  }

  @override
  Future<void> transition(
    Ticket ticket,
    TicketStatus next,
    String actorId,
  ) async {
    final index = _tickets.indexWhere((item) => item.id == ticket.id);
    if (index >= 0) _tickets[index] = ticket.copyWith(status: next);
  }
}

final ticketsProvider = StreamProvider<List<Ticket>>(
  (ref) => ref.watch(ticketRepositoryProvider).watchTickets('preview-org'),
);
