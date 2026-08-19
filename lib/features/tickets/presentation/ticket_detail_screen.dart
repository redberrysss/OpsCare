import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opscare/app/theme/app_theme.dart';
import 'package:opscare/core/widgets/ticket_card.dart';
import 'package:opscare/features/tickets/data/ticket_repository.dart';
import 'package:opscare/features/tickets/domain/ticket.dart';

class TicketDetailScreen extends ConsumerWidget {
  const TicketDetailScreen({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<Ticket?>(
    future: ref.read(ticketRepositoryProvider).getTicket(id),
    builder: (context, snapshot) {
      final ticket = snapshot.data;
      return Scaffold(
        appBar: AppBar(
          title: Text(ticket?.ticketNumber ?? 'Ticket'),
          backgroundColor: Colors.transparent,
        ),
        body: ticket == null
            ? Center(
                child: snapshot.connectionState == ConnectionState.waiting
                    ? const CircularProgressIndicator()
                    : const Text('This ticket is no longer available.'),
              )
            : _body(context, ticket),
        bottomNavigationBar: ticket == null
            ? null
            : SafeArea(
                minimum: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: () => _showActions(context, ref, ticket),
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('Update ticket'),
                ),
              ),
      );
    },
  );
  Widget _body(BuildContext context, Ticket ticket) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
    children: [
      Row(
        children: [
          PriorityBadge(ticket.priority),
          const SizedBox(width: 8),
          StatusBadge(ticket.status),
        ],
      ),
      const SizedBox(height: 14),
      Text(
        ticket.title,
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      Text(
        ticket.description,
        style: const TextStyle(height: 1.45, color: AppColors.muted),
      ),
      const SizedBox(height: 22),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              _row(
                Icons.location_on_outlined,
                'Location',
                ticket.locationLabel,
              ),
              const Divider(height: 26),
              _row(Icons.category_outlined, 'Category', ticket.categoryId),
              const Divider(height: 26),
              _row(
                Icons.person_outline_rounded,
                'Technician',
                ticket.assignedTechnicianId == null
                    ? 'Awaiting assignment'
                    : 'Ahmad Rahman',
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 22),
      const Text(
        'Activity',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 12),
      _Timeline(status: ticket.status),
    ],
  );
  Widget _row(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, color: AppColors.blue),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    ],
  );
  void _showActions(
    BuildContext context,
    WidgetRef ref,
    Ticket ticket,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Ticket actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Available actions are restricted by role and current status.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                final next = ticket.status == TicketStatus.assigned
                    ? TicketStatus.accepted
                    : TicketStatus.inProgress;
                await ref
                    .read(ticketRepositoryProvider)
                    .transition(ticket, next, 'preview-user');
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
              child: Text(
                ticket.status == TicketStatus.assigned
                    ? 'Accept task'
                    : 'Start work',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.status});
  final TicketStatus status;
  @override
  Widget build(BuildContext context) {
    final steps = [
      'Report submitted',
      'Assigned to technician',
      'Technician accepted',
      'Work in progress',
      'Awaiting resolution',
    ];
    final active = switch (status) {
      TicketStatus.submitted => 0,
      TicketStatus.assigned => 1,
      TicketStatus.accepted => 2,
      TicketStatus.inProgress => 3,
      TicketStatus.resolved ||
      TicketStatus.awaitingConfirmation ||
      TicketStatus.closed => 4,
      _ => 1,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: List.generate(
            steps.length,
            (index) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index <= active
                            ? AppColors.teal
                            : Colors.transparent,
                        border: Border.all(
                          color: index <= active
                              ? AppColors.teal
                              : AppColors.muted,
                        ),
                      ),
                      child: index < active
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    if (index < steps.length - 1)
                      Container(
                        width: 2,
                        height: 34,
                        color: index < active
                            ? AppColors.teal
                            : Theme.of(context).colorScheme.outlineVariant,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      steps[index],
                      style: TextStyle(
                        fontWeight: index == active
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: index <= active ? null : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
