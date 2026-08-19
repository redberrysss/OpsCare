import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opscare/app/theme/app_theme.dart';
import 'package:opscare/features/tickets/data/ticket_repository.dart';
import 'package:opscare/features/tickets/domain/ticket.dart';

class ReportIssueScreen extends ConsumerStatefulWidget {
  const ReportIssueScreen({super.key});
  @override
  ConsumerState<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends ConsumerState<ReportIssueScreen> {
  int _step = 0;
  bool _saving = false;
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  String _category = 'Air Conditioning';
  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  bool get _valid => switch (_step) {
    0 =>
      _title.text.trim().length >= 5 && _description.text.trim().length >= 10,
    1 => _location.text.trim().length >= 3,
    _ => true,
  };
  Future<void> _next() async {
    if (!_valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete the required details to continue.'),
        ),
      );
      return;
    }
    if (_step < 3) {
      setState(() => _step++);
      return;
    }
    setState(() => _saving = true);
    final priority = PriorityAssistant.suggest(
      '${_title.text} ${_description.text}',
    );
    final id = await ref
        .read(ticketRepositoryProvider)
        .createTicket(
          Ticket(
            id: '',
            ticketNumber: 'Pending',
            organizationId: 'preview-org',
            title: _title.text,
            description: _description.text,
            categoryId: _category,
            priority: priority,
            status: TicketStatus.submitted,
            reporterId: 'preview-user',
            locationLabel: _location.text,
            createdAt: DateTime.now(),
          ),
        );
    ref.invalidate(ticketsProvider);
    if (mounted) context.go('/ticket/$id');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Report an issue'),
      backgroundColor: Colors.transparent,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: List.generate(
                    4,
                    (index) => Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                        decoration: BoxDecoration(
                          color: index <= _step
                              ? AppColors.teal
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'STEP ${_step + 1} OF 4',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _content(context),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Back'),
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _saving ? null : _next,
                    child: Text(_step == 3 ? 'Submit request' : 'Continue'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  Widget _content(BuildContext context) => switch (_step) {
    0 => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'What is the problem?',
          'Tell the maintenance team what you noticed.',
        ),
        TextField(
          controller: _title,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Short title *',
            hintText: 'e.g. Air conditioner is leaking',
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _description,
          onChanged: (_) => setState(() {}),
          minLines: 4,
          maxLines: 7,
          decoration: const InputDecoration(
            labelText: 'Description *',
            hintText: 'What happened, and when did it start?',
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            'Air Conditioning',
            'Electrical',
            'Plumbing',
            'Lighting',
            'Safety',
            'Other',
          ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (value) => setState(() => _category = value!),
        ),
      ],
    ),
    1 => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'Where is it?',
          'Add enough detail for a technician to find it quickly.',
        ),
        TextField(
          controller: _location,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Building • Floor • Room *',
            prefixIcon: Icon(Icons.location_on_outlined),
            hintText: 'HQ • Level 2 • Meeting Room 3',
          ),
        ),
      ],
    ),
    2 => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'Add evidence',
          'A clear photo helps the team arrive prepared.',
        ),
        Card(
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 38),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 34,
                      color: AppColors.blue,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Add photos',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'JPG or PNG • up to 10 MB',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    _ => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'Review and submit',
          'We will suggest a priority from the details you provided.',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title.text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(_description.text),
                const Divider(height: 28),
                Text(
                  _category,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  _location.text,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 14),
                Text(
                  'Suggested priority: ${PriorityAssistant.suggest('${_title.text} ${_description.text}').name.toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  };
  Widget _heading(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: AppColors.muted)),
      ],
    ),
  );
}
