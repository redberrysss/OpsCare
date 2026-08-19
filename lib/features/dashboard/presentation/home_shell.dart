import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opscare/app/theme/app_theme.dart';
import 'package:opscare/core/widgets/ticket_card.dart';
import 'package:opscare/features/tickets/data/ticket_repository.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _index,
      children: const [
        _EmployeeDashboard(),
        _RequestsView(),
        _SimplePage(
          icon: Icons.qr_code_scanner_rounded,
          title: 'Scan an asset',
          message: 'Point the camera at an OpsCare asset or room QR code.',
        ),
        _SimplePage(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          message: 'Assignment, SLA and ticket updates appear here.',
        ),
        _SimplePage(
          icon: Icons.person_outline_rounded,
          title: 'Profile',
          message: 'Manage your organization profile and preferences.',
        ),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (value) => setState(() => _index = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: 'Requests',
        ),
        NavigationDestination(
          icon: Icon(Icons.qr_code_scanner_rounded),
          label: 'Scan',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none_rounded),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: 'Alerts',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    ),
  );
}

class _EmployeeDashboard extends ConsumerWidget {
  const _EmployeeDashboard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(ticketsProvider);
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async => ref.invalidate(ticketsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MONDAY, 17 AUG',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Good afternoon, Khairul',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer,
                  child: const Text(
                    'KH',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spot an issue?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Report it in a few guided steps.',
                          style: TextStyle(color: Color(0xFFBFD2DF)),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/report'),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Report'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _SectionTitle(title: 'Quick actions'),
            const SizedBox(height: 12),
            Row(
              children: [
                _QuickAction(
                  Icons.qr_code_scanner_rounded,
                  'Scan asset',
                  () {},
                ),
                const SizedBox(width: 10),
                _QuickAction(Icons.assignment_outlined, 'My requests', () {}),
                const SizedBox(width: 10),
                _QuickAction(
                  Icons.emergency_outlined,
                  'Emergency',
                  () => context.push('/report'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const _SectionTitle(title: 'Recent requests', trailing: 'View all'),
            const SizedBox(height: 12),
            tickets.when(
              loading: () => const _TicketSkeleton(),
              error: (_, __) => const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Requests could not be loaded. Pull to try again.',
                  ),
                ),
              ),
              data: (items) => items.isEmpty
                  ? const _SimpleEmpty()
                  : Column(
                      children: items
                          .take(3)
                          .map(
                            (ticket) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: TicketCard(
                                ticket: ticket,
                                onTap: () =>
                                    context.push('/ticket/${ticket.id}'),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsView extends ConsumerWidget {
  const _RequestsView();
  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'My requests',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: SearchBar(
            leading: Icon(Icons.search_rounded),
            hintText: 'Search ticket or location',
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ref
              .watch(ticketsProvider)
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) =>
                    const Center(child: Text('Could not load requests')),
                data: (items) => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemBuilder: (_, index) => TicketCard(
                    ticket: items[index],
                    onTap: () => context.push('/ticket/${items[index].id}'),
                  ),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: items.length,
                ),
              ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});
  final String title;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      if (trailing != null)
        Text(
          trailing!,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
    ],
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SimplePage extends StatelessWidget {
  const _SimplePage({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.blue),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TicketSkeleton extends StatelessWidget {
  const _TicketSkeleton();
  @override
  Widget build(BuildContext context) => const Card(
    child: SizedBox(
      height: 130,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
}

class _SimpleEmpty extends StatelessWidget {
  const _SimpleEmpty();
  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(Icons.task_alt_rounded, color: AppColors.success, size: 38),
          SizedBox(height: 10),
          Text(
            'No open requests',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          Text(
            'Everything looks good.',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    ),
  );
}
