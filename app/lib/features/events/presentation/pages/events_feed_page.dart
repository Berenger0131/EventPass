import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:event_pass/features/auth/domain/entities/user_entity.dart';
import 'package:event_pass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/features/events/domain/repositories/events_repository.dart';
import 'package:event_pass/injection.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../bloc/events_bloc.dart';
import '../bloc/events_event.dart';
import '../bloc/events_state.dart';
import '../widgets/event_card.dart';
import '../../domain/entities/event_entity.dart';

class EventsFeedPage extends StatefulWidget {
  const EventsFeedPage({super.key});

  @override
  State<EventsFeedPage> createState() => _EventsFeedPageState();
}

class _EventsFeedPageState extends State<EventsFeedPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = [
    'Tous',
    'Concert',
    'Soirée',
    'Conférence',
    'Sport',
    'Festival',
    'Formation',
    'Cérémonie',
  ];

  @override
  void initState() {
    super.initState();
    context.read<EventsBloc>().add(const EventsFetchRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deleteEvent(BuildContext context, EventEntity event) async {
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

    if (confirmed != true || !context.mounted) return;
    final result = await getIt<EventsRepository>().deleteEvent(event.id);
    if (!context.mounted) return;

    switch (result) {
      case Success():
        context.read<EventsBloc>().add(const EventsFetchRequested(isRefresh: true));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Événement supprimé.'), backgroundColor: Colors.red),
        );
      case Failure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
    }
  }

  VoidCallback? _deleteAction(BuildContext context, EventEntity event) {
    if (!getIt.isRegistered<AuthBloc>()) return null;
    final authState = getIt<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return null;
    final role = authState.user.role;
    if (role != UserRole.admin && role != UserRole.organizer) return null;
    return () => _deleteEvent(context, event);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Événements Campus'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualiser',
            onPressed: () {
              context
                  .read<EventsBloc>()
                  .add(const EventsFetchRequested(isRefresh: true));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un événement, lieu, club...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context
                              .read<EventsBloc>()
                              .add(const EventsSearchChanged(''));
                        },
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onChanged: (val) {
                context.read<EventsBloc>().add(EventsSearchChanged(val));
              },
            ),
          ),

          // Categories Horizontal Filter
          BlocBuilder<EventsBloc, EventsState>(
            buildWhen: (prev, curr) => curr is EventsLoaded,
            builder: (context, state) {
              final selected =
                  (state is EventsLoaded) ? state.selectedCategory : 'Tous';
              return SizedBox(
                height: 48,
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = cat == selected;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: colorScheme.primary,
                      labelStyle: TextStyle(
                        color:
                            isSelected ? Colors.white : colorScheme.onSurface,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                      onSelected: (_) {
                        context
                            .read<EventsBloc>()
                            .add(EventsCategoryChanged(cat));
                      },
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 4),

          // Events Feed Body with 4 States
          Expanded(
            child: BlocBuilder<EventsBloc, EventsState>(
              builder: (context, state) {
                if (state is EventsLoading) {
                  return const AppLoadingWidget(
                      message: 'Chargement des événements...');
                }

                if (state is EventsError) {
                  return AppErrorWidget(
                    message: state.message,
                    onRetry: () {
                      context
                          .read<EventsBloc>()
                          .add(const EventsFetchRequested());
                    },
                  );
                }

                if (state is EventsLoaded) {
                  if (state.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        context
                            .read<EventsBloc>()
                            .add(const EventsFetchRequested(isRefresh: true));
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                              height: MediaQuery.of(context).size.height * 0.2),
                          const AppEmptyWidget(
                            icon: Icons.event_busy_rounded,
                            title: 'Aucun événement trouvé',
                            subtitle:
                                'Essayez de changer de catégorie ou modifiez votre recherche.',
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<EventsBloc>()
                          .add(const EventsFetchRequested(isRefresh: true));
                    },
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        if (width >= 1050) {
                          // Desktop 2-column GridView for balanced card proportions
                          return GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.2,
                              crossAxisSpacing: 18,
                              mainAxisSpacing: 18,
                            ),
                            itemCount: state.events.length,
                            itemBuilder: (context, index) {
                              final event = state.events[index];
                              return EventCard(
                                event: event,
                                margin: EdgeInsets.zero,
                                onTap: () {
                                  context.push('/events/${event.id}');
                                },
                                onDelete: _deleteAction(context, event),
                              );
                            },
                          );
                        } else if (width >= 650) {
                          // Tablet 2-column Grid
                          return GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.1,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: state.events.length,
                            itemBuilder: (context, index) {
                              final event = state.events[index];
                              return EventCard(
                                event: event,
                                margin: EdgeInsets.zero,
                                onTap: () => context.push('/events/${event.id}'),
                                onDelete: _deleteAction(context, event),
                              );
                            },
                          );
                        }

                        // Mobile 1-column ListView
                        return ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 24, top: 4),
                          itemCount: state.events.length,
                          itemBuilder: (context, index) {
                            final event = state.events[index];
                            return EventCard(
                              event: event,
                              onTap: () {
                                context.push('/events/${event.id}');
                              },
                              onDelete: _deleteAction(context, event),
                            );
                          },
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
