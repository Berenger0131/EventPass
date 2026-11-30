import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';

class MainScaffold extends StatefulWidget {
  final Widget child;
  final String location;

  const MainScaffold({
    super.key,
    required this.child,
    required this.location,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.logout_rounded, color: Colors.red),
            SizedBox(width: 8),
            Flexible(child: Text('Déconnexion')),
          ],
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter d\'Event Pass ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              minimumSize: const Size(100, 40),
            ),
            onPressed: () {
              Navigator.pop(dCtx);
              context.read<AuthBloc>().add(const AuthLogoutRequested());
              context.go('/login');
            },
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(UserRole role) {
    final loc = widget.location;
    if (loc.startsWith('/events')) return 0;

    switch (role) {
      case UserRole.attendee:
        if (loc.startsWith('/tickets')) return 1;
        if (loc.startsWith('/profile')) return 2;
        return 0;

      case UserRole.organizer:
        if (loc.startsWith('/dashboard')) return 1;
        if (loc.startsWith('/create-event')) return 2;
        if (loc.startsWith('/profile')) return 3;
        return 0;

      case UserRole.doorStaff:
        if (loc.startsWith('/scanner/outbox')) return 2;
        if (loc.startsWith('/scanner')) return 1;
        if (loc.startsWith('/profile')) return 3;
        return 0;

      case UserRole.admin:
        if (loc.startsWith('/admin/clubs')) return 1;
        if (loc.startsWith('/profile')) return 2;
        return 0;
    }
  }

  void _onItemTapped(int index, UserRole role) {
    switch (role) {
      case UserRole.attendee:
        switch (index) {
          case 0:
            context.go('/events');
            break;
          case 1:
            context.go('/tickets');
            break;
          case 2:
            context.go('/profile');
            break;
          case 3:
            _showLogoutDialog(context);
            break;
        }
        break;

      case UserRole.organizer:
        switch (index) {
          case 0:
            context.go('/events');
            break;
          case 1:
            context.go('/dashboard');
            break;
          case 2:
            context.go('/create-event');
            break;
          case 3:
            context.go('/profile');
            break;
          case 4:
            _showLogoutDialog(context);
            break;
        }
        break;

      case UserRole.doorStaff:
        switch (index) {
          case 0:
            context.go('/events');
            break;
          case 1:
            context.go('/scanner');
            break;
          case 2:
            context.go('/scanner/outbox');
            break;
          case 3:
            context.go('/profile');
            break;
          case 4:
            _showLogoutDialog(context);
            break;
        }
        break;

      case UserRole.admin:
        switch (index) {
          case 0:
            context.go('/events');
            break;
          case 1:
            context.go('/admin/clubs');
            break;
          case 2:
            context.go('/profile');
            break;
          case 3:
            _showLogoutDialog(context);
            break;
        }
        break;
    }
  }

  List<NavigationDestination> _getDestinations(UserRole role) {
    switch (role) {
      case UserRole.attendee:
        return const [
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Événements',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number_rounded),
            label: 'Mes Billets',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
          NavigationDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: 'Déconnexion',
          ),
        ];

      case UserRole.organizer:
        return const [
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Événements',
          ),
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Tableau de bord',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Créer événement',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
          NavigationDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: 'Déconnexion',
          ),
        ];

      case UserRole.doorStaff:
        return const [
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Événements',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner_rounded),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_sync_outlined),
            selectedIcon: Icon(Icons.cloud_sync_rounded),
            label: 'Outbox',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
          NavigationDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: 'Déconnexion',
          ),
        ];

      case UserRole.admin:
        return const [
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: 'Événements',
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user_rounded),
            label: 'Clubs & Événements',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
          NavigationDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: 'Déconnexion',
          ),
        ];
    }
  }

  List<NavigationRailDestination> _getRailDestinations(UserRole role) {
    switch (role) {
      case UserRole.attendee:
        return const [
          NavigationRailDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: Text('Événements'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number_rounded),
            label: Text('Mes Billets'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: Text('Profil'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: Text('Déconnexion'),
          ),
        ];

      case UserRole.organizer:
        return const [
          NavigationRailDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: Text('Événements'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: Text('Tableau de bord'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: Text('Créer événement'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: Text('Profil'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: Text('Déconnexion'),
          ),
        ];

      case UserRole.doorStaff:
        return const [
          NavigationRailDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: Text('Événements'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner_rounded),
            label: Text('Scanner'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.cloud_sync_outlined),
            selectedIcon: Icon(Icons.cloud_sync_rounded),
            label: Text('Outbox'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: Text('Profil'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: Text('Déconnexion'),
          ),
        ];

      case UserRole.admin:
        return const [
          NavigationRailDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event_rounded),
            label: Text('Événements'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user_rounded),
            label: Text('Clubs & Événements'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: Text('Profil'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.logout_rounded, color: Colors.red),
            selectedIcon: Icon(Icons.logout_rounded, color: Colors.red),
            label: Text('Déconnexion'),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final role =
            (state is AuthAuthenticated) ? state.user.role : UserRole.attendee;
        final selectedIndex = _calculateSelectedIndex(role);
        final screenWidth = MediaQuery.of(context).size.width;

        // Desktop & Tablet layout (width >= 800) -> Sidebar NavigationRail
        if (screenWidth >= 800) {
          final isWideDesktop = screenWidth >= 1100;
          final railDestinations = _getRailDestinations(role);
          final safeIndex =
              selectedIndex.clamp(0, railDestinations.length - 1);

          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  extended: isWideDesktop,
                  minWidth: 72,
                  minExtendedWidth: 220,
                  selectedIndex: safeIndex,
                  onDestinationSelected: (idx) => _onItemTapped(idx, role),
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  elevation: 1,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 24, horizontal: 12),
                    child: isWideDesktop
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF6C63FF),
                                      Color(0xFF8B5CF6)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6C63FF)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.confirmation_num_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'EVENT PASS',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                      fontSize: 16,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  Text(
                                    'Campus Ticketing',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFF8B5CF6)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.confirmation_num_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                  ),
                  destinations: railDestinations,
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: widget.child),
              ],
            ),
          );
        }

        // Mobile layout (width < 800) -> Material 3 NavigationBar at bottom
        final destinations = _getDestinations(role);
        return Scaffold(
          body: widget.child,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex.clamp(0, destinations.length - 1),
            onDestinationSelected: (idx) => _onItemTapped(idx, role),
            destinations: destinations,
          ),
        );
      },
    );
  }
}
