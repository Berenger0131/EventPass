import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/core/widgets/state_widgets.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/domain/usecases/get_events_usecase.dart';
import 'package:event_pass/features/events/domain/repositories/events_repository.dart';
import 'package:event_pass/features/organizer/domain/entities/organizer_entities.dart';
import 'package:event_pass/features/organizer/domain/repositories/organizer_repository.dart';
import 'package:event_pass/injection.dart';
import 'package:event_pass/features/auth/domain/entities/user_entity.dart';
import 'package:event_pass/features/auth/presentation/bloc/auth_bloc.dart';

class OrganizerDashboardPage extends StatefulWidget {
  const OrganizerDashboardPage({super.key});

  @override
  State<OrganizerDashboardPage> createState() => _OrganizerDashboardPageState();
}

class _OrganizerDashboardPageState extends State<OrganizerDashboardPage> {
  List<EventEntity> _events = [];
  EventEntity? _selectedEvent;
  EventStatsEntity? _stats;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await getIt<GetEventsUseCase>()(limit: 100);
    if (!mounted) return;

    List<EventEntity> events = [];
    String? error;
    switch (result) {
      case Success(:final data):
        events = data;
      case Failure(:final message):
        error = message;
    }

    if (error == null &&
        getIt.isRegistered<AuthBloc>() &&
        getIt<AuthBloc>().state is AuthAuthenticated) {
      final auth = getIt<AuthBloc>().state as AuthAuthenticated;
      if (auth.user.role == UserRole.organizer) {
        final clubsResult = await getIt<OrganizerRepository>().getClubs();
        switch (clubsResult) {
          case Success(:final data):
            final ownedIds = data
                .where((club) => club.ownerId == auth.user.id)
                .map((club) => club.id)
                .toSet();
            events = events.where((event) {
              if (event.createdBy != null) {
                return event.createdBy == auth.user.id;
              }
              return ownedIds.contains(event.clubId);
            }).toList();
          case Failure(:final message):
            error = message;
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = error;
      _events = events;
      if (_events.isNotEmpty) {
        _selectedEvent = _events.first;
      } else {
        _selectedEvent = null;
        _stats = null;
      }
    });

    if (_selectedEvent != null) {
      await _loadStats(_selectedEvent!.id);
    }
  }

  Future<void> _loadStats(String eventId) async {
    final organizerRepo = getIt<OrganizerRepository>();
    final result = await organizerRepo.getEventStats(eventId);

    if (!mounted) return;

    setState(() {
      switch (result) {
        case Success(:final data):
          _stats = data;
        case Failure(:final message):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Impossible de charger les stats: $message'),
                backgroundColor: Colors.orange),
          );
      }
    });
  }

  Future<void> _deleteSelectedEvent() async {
    final event = _selectedEvent;
    if (event == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l’événement ?'),
        content: Text('Voulez-vous supprimer définitivement "${event.title}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final eventsRepo = getIt<EventsRepository>();
    final result = await eventsRepo.deleteEvent(event.id);
    if (!mounted) return;

    switch (result) {
      case Success():
        setState(() {
          _events.removeWhere((e) => e.id == event.id);
          _selectedEvent = _events.isEmpty ? null : _events.first;
        });
        if (_selectedEvent != null) _loadStats(_selectedEvent!.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Événement supprimé.'), backgroundColor: Colors.red),
        );
      case Failure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de Bord Club'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualiser',
            onPressed: () {
              if (_selectedEvent != null) {
                _loadStats(_selectedEvent!.id);
              } else {
                _loadEvents();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const AppLoadingWidget(message: 'Chargement du tableau de bord...')
          : _errorMessage != null
              ? AppErrorWidget(message: _errorMessage!, onRetry: _loadEvents)
              : _events.isEmpty
                  ? AppEmptyWidget(
                      icon: Icons.event_available_rounded,
                      title: 'Aucun événement créé',
                      subtitle:
                          'Aucun événement disponible pour afficher les ventes et billets.',
                      ctaLabel: null,
                      onCta: null,
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Event selector dropdown
                          Card(
                            elevation: 0,
                            color: colorScheme.primary.withValues(alpha: 0.05),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.2)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Row(
                                children: [
                                  Icon(Icons.event_note_rounded,
                                      color: colorScheme.primary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<EventEntity>(
                                        value: _selectedEvent,
                                        isExpanded: true,
                                        items: _events.map((e) {
                                          return DropdownMenuItem(
                                            value: e,
                                            child: Text(
                                              e.title,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (newEv) {
                                          if (newEv != null) {
                                            setState(
                                                () => _selectedEvent = newEv);
                                            _loadStats(newEv.id);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_selectedEvent != null) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.end,
                              children: [
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary
                                        .withValues(alpha: 0.12),
                                    foregroundColor: colorScheme.primary,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    minimumSize: const Size(88, 38),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: BorderSide(
                                          color: colorScheme.primary
                                              .withValues(alpha: 0.25)),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final updated = await context.push(
                                        '/create-event',
                                        extra: _selectedEvent);
                                    if (updated == true) {
                                      _loadEvents();
                                    }
                                  },
                                  icon: const Icon(Icons.edit_rounded,
                                      size: 16),
                                  label: const Text(
                                    'Modifier',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.red.shade50,
                                    foregroundColor: Colors.red.shade700,
                                    side: BorderSide(
                                        color: Colors.red.shade200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    minimumSize: const Size(88, 38),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    _deleteSelectedEvent();
                                  },
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      size: 16),
                                  label: const Text(
                                    'Supprimer',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),

                          // Live Check-in Gauge
                          if (_stats != null) ...[
                            Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Taux d\'entrées à la porte',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                  fontWeight: FontWeight.bold),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.green
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '${_stats!.checkInRate}%',
                                            style: const TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: _stats!.activeTickets > 0
                                            ? (_stats!.checkedInCount /
                                                    _stats!.activeTickets)
                                                .clamp(0.0, 1.0)
                                            : 0.0,
                                        minHeight: 14,
                                        backgroundColor: Colors.grey.shade200,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                colorScheme.primary),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${_stats!.checkedInCount} entrés sur ${_stats!.activeTickets} inscrits',
                                          style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 13),
                                        ),
                                        Text(
                                          '${_stats!.activeTickets - _stats!.checkedInCount} attendus',
                                          style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 4 Key Metric Cards Grid (Responsive 4 columns on Desktop, 2 on Mobile/Tablet)
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth >= 800;
                                return GridView.count(
                                  crossAxisCount: isWide ? 4 : 2,
                                  childAspectRatio: isWide ? 1.25 : 1.0,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  children: [
                                    _StatCard(
                                      title: 'Inscrits / Capacité',
                                      value:
                                          '${_stats!.registeredCount} / ${_stats!.capacity}',
                                      icon: Icons.how_to_reg_rounded,
                                      color: Colors.indigo,
                                      subtitle:
                                          '${_stats!.spotsLeft} places restantes',
                                    ),
                                    _StatCard(
                                      title: 'Scans Porte',
                                      value: '${_stats!.checkedInCount}',
                                      icon: Icons.qr_code_scanner_rounded,
                                      color: Colors.green,
                                      subtitle: 'Entrées anti-fraude',
                                    ),
                                    _StatCard(
                                      title: 'File d\'attente FIFO',
                                      value: '${_stats!.waitingListCount}',
                                      icon: Icons.people_outline_rounded,
                                      color: Colors.orange,
                                      subtitle: 'Auto-promotion prête',
                                    ),
                                    _StatCard(
                                      title: 'Annulations',
                                      value: '${_stats!.cancelledTickets}',
                                      icon: Icons.event_busy_rounded,
                                      color: Colors.red,
                                      subtitle: 'Places réallouées',
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
