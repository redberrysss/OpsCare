import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opscare/features/auth/presentation/login_screen.dart';
import 'package:opscare/features/dashboard/presentation/home_shell.dart';
import 'package:opscare/features/tickets/presentation/report_issue_screen.dart';
import 'package:opscare/features/tickets/presentation/ticket_detail_screen.dart';

final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeShell()),
      GoRoute(path: '/report', builder: (_, __) => const ReportIssueScreen()),
      GoRoute(
        path: '/ticket/:id',
        builder: (_, state) =>
            TicketDetailScreen(id: state.pathParameters['id']!),
      ),
    ],
  ),
);
