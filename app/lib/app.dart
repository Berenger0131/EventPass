import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/storage/secure_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';

// Auth
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/profile_page.dart';
import 'features/auth/presentation/pages/register_page.dart';

// Events
import 'features/events/domain/entities/event_entity.dart';
import 'features/events/presentation/bloc/events_bloc.dart';
import 'features/events/presentation/pages/event_details_page.dart';
import 'features/events/presentation/pages/events_feed_page.dart';

// Tickets
import 'features/tickets/domain/entities/ticket_entity.dart';
import 'features/tickets/presentation/bloc/tickets_bloc.dart';
import 'features/tickets/presentation/pages/my_tickets_page.dart';
import 'features/tickets/presentation/pages/ticket_details_page.dart';

// CheckIn
import 'features/checkin/presentation/bloc/checkin_bloc.dart';
import 'features/checkin/presentation/pages/outbox_sync_page.dart';
import 'features/checkin/presentation/pages/scanner_page.dart';

// Organizer & Admin
import 'features/admin/presentation/pages/admin_clubs_page.dart';
import 'features/navigation/presentation/main_scaffold.dart';
import 'features/organizer/presentation/pages/create_event_page.dart';
import 'features/organizer/presentation/pages/organizer_dashboard_page.dart';

import 'injection.dart';

// ---------------------------------------------------------------------------
// Router Configuration
// ---------------------------------------------------------------------------

GoRouter buildRouter(SecureStorage secureStorage, AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppConstants.routeLogin,
    debugLogDiagnostics: false,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (BuildContext context, GoRouterState state) async {
      final authState = authBloc.state;

      if (authState is AuthInitial || authState is AuthLoading) {
        return null;
      }

      final isAuthenticated = authState is AuthAuthenticated;
      final isOnAuth = state.matchedLocation == AppConstants.routeLogin ||
          state.matchedLocation == AppConstants.routeRegister;

      if (!isAuthenticated && !isOnAuth) {
        return AppConstants.routeLogin;
      }

      if (isAuthenticated && isOnAuth) {
        return AppConstants.routeEvents;
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: AppConstants.routeLogin,
        name: 'login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppConstants.routeRegister,
        name: 'register',
        builder: (_, __) => const RegisterPage(),
      ),

      // App Shell with Bottom Navigation (All authenticated pages retain the bottom navigation bar)
      ShellRoute(
        builder: (context, state, child) {
          return MainScaffold(
            location: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: AppConstants.routeEvents,
            name: 'events',
            builder: (_, __) => const EventsFeedPage(),
          ),
          GoRoute(
            path: '/events/:id',
            name: 'event-details',
            builder: (context, state) {
              final eventId = state.pathParameters['id'] ?? '';
              final extraEvent = state.extra as EventEntity?;
              return EventDetailsPage(eventId: eventId, initialEvent: extraEvent);
            },
          ),
          GoRoute(
            path: AppConstants.routeTickets,
            name: 'tickets',
            builder: (_, __) => const MyTicketsPage(),
          ),
          GoRoute(
            path: '/tickets/:id',
            name: 'ticket-details',
            builder: (context, state) {
              final ticket = state.extra as TicketEntity;
              return TicketDetailsPage(ticket: ticket);
            },
          ),
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (_, __) => const OrganizerDashboardPage(),
          ),
          GoRoute(
            path: '/admin/clubs',
            name: 'admin-clubs',
            builder: (_, __) => const AdminClubsPage(),
          ),
          GoRoute(
            path: '/scanner',
            name: 'scanner',
            builder: (_, __) => const ScannerPage(),
          ),
          GoRoute(
            path: '/scanner/outbox',
            name: 'outbox-sync',
            builder: (_, __) => const OutboxSyncPage(),
          ),
          GoRoute(
            path: '/create-event',
            name: 'create-event',
            builder: (context, state) {
              final eventToEdit = state.extra as EventEntity?;
              return CreateEventPage(eventToEdit: eventToEdit);
            },
          ),
          GoRoute(
            path: AppConstants.routeProfile,
            name: 'profile',
            builder: (_, __) => const ProfilePage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.map_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Page introuvable : ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppConstants.routeLogin),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// EventPass App Widget
// ---------------------------------------------------------------------------

class EventPassApp extends StatelessWidget {
  const EventPassApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = getIt<AuthBloc>();
    final secureStorage = getIt<SecureStorage>();
    final themeController = getIt<ThemeController>();
    final router = buildRouter(secureStorage, authBloc);

    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<EventsBloc>(create: (_) => getIt<EventsBloc>()),
            BlocProvider<TicketsBloc>(create: (_) => getIt<TicketsBloc>()),
            BlocProvider<CheckInBloc>(create: (_) => getIt<CheckInBloc>()),
          ],
          child: MaterialApp.router(
            title: 'EventPass',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeController.themeMode,
            routerConfig: router,
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// GoRouterRefreshStream
// ---------------------------------------------------------------------------

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
