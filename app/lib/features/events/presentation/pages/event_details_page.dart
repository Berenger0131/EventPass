import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:event_pass/core/utils/date_formatter.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/core/widgets/app_event_image.dart';
import 'package:event_pass/core/widgets/state_widgets.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/domain/usecases/get_event_by_id_usecase.dart';
import 'package:event_pass/features/tickets/presentation/bloc/tickets_bloc.dart';
import 'package:event_pass/features/tickets/presentation/bloc/tickets_event.dart';
import 'package:event_pass/features/tickets/presentation/bloc/tickets_state.dart';
import 'package:event_pass/injection.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../widgets/payment_options_modal.dart';

class EventDetailsPage extends StatefulWidget {
  final String eventId;
  final EventEntity? initialEvent;

  const EventDetailsPage({
    super.key,
    required this.eventId,
    this.initialEvent,
  });

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  EventEntity? _event;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialEvent != null) {
      _event = widget.initialEvent;
    } else {
      _loadEvent();
    }
  }

  Future<void> _loadEvent() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final getEventUseCase = getIt<GetEventByIdUseCase>();
    final result = await getEventUseCase(widget.eventId);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      switch (result) {
        case Success(:final data):
          _event = data;
        case Failure(:final message):
          _errorMessage = message;
      }
    });
  }

  void _openFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.8,
              maxScale: 3.5,
              child: AppEventImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatCountdown(DateTime date) {
    final diff = date.difference(DateTime.now());
    if (diff.isNegative) {
      return 'Événement en cours ou terminé';
    }
    if (diff.inDays > 0) {
      return 'Dans ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''} et ${diff.inHours % 24}h';
    }
    if (diff.inHours > 0) {
      return 'Dans ${diff.inHours}h ${diff.inMinutes % 60}m';
    }
    return 'Commence dans ${diff.inMinutes} minutes';
  }

  Future<void> _showPaymentSheet(EventEntity event) async {
    final authState = context.read<AuthBloc>().state;
    String? userPhone;
    if (authState is AuthAuthenticated) {
      userPhone = authState.user.phoneNumber;
    }

    await PaymentOptionsModal.show(
      context,
      event: event,
      initialPhone: userPhone,
      onConfirmed: (methodId, reference) {
        context.read<TicketsBloc>().add(
              TicketBookRequested(
                event.id,
                paymentMethod: methodId,
                paymentReference: reference,
              ),
            );
      },
    );
  }

  bool isMobileKeyBoard(String method) =>
      ['mobile_money', 'wave', 'orange_money', 'mtn_momo', 'moov_money'].contains(method);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail de l\'événement')),
        body: const AppLoadingWidget(message: 'Chargement des détails...'),
      );
    }

    if (_errorMessage != null || _event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail de l\'événement')),
        body: AppErrorWidget(
          message: _errorMessage ?? 'Événement introuvable',
          onRetry: _loadEvent,
        ),
      );
    }

    final event = _event!;
    final isFull = event.isFull;
    final spotsLeft = event.remainingSpots;
    final progress = event.occupancyRate;
    final dateStr = AppDateFormatter.formatLong(event.startDate);
    final countdownStr = _formatCountdown(event.startDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(event.title),
        actions: [
          // Favorite Button
          IconButton(
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _isFavorite ? Colors.redAccent : Colors.white,
            ),
            tooltip:
                _isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isFavorite
                        ? 'Événement ajouté à vos favoris !'
                        : 'Événement retiré de vos favoris.',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          // Share Button
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Partager',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Lien officiel de l\'événement copié dans le presse-papier !'),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<TicketsBloc, TicketsState>(
        listener: (context, state) {
          if (state is TicketActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF10B981),
              ),
            );
            if (state.ticket != null) {
              context.push('/tickets/${state.ticket!.id}', extra: state.ticket);
            }
          } else if (state is TicketsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, ticketState) {
          final isBooking = ticketState is TicketActionInProgress;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Grande affiche principale
                          GestureDetector(
                            onTap: () => _openFullScreenImage(
                                context, event.effectiveImageUrl),
                            child: Stack(
                              children: [
                                SizedBox(
                                  height: 220,
                                  width: double.infinity,
                                  child: AppEventImage(
                                    imageUrl: event.effectiveImageUrl,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              Colors.black.withValues(alpha: 0.3),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      event.formattedPrice,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 10,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.zoom_in_rounded,
                                            size: 15, color: Colors.white),
                                        SizedBox(width: 4),
                                        Text(
                                          'Agrandir',
                                          style: TextStyle(
                                              color: Colors.white, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Countdown Banner
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6C63FF)
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF6C63FF)
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.timer_outlined,
                                          size: 18, color: Color(0xFF6C63FF)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          countdownStr,
                                          style: const TextStyle(
                                            color: Color(0xFF4F46E5),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Club & Category Banner
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: colorScheme.primary
                                          .withValues(alpha: 0.1),
                                      child: Icon(Icons.groups_rounded,
                                          color: colorScheme.primary),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            event.clubName,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'Catégorie : ${event.category.toUpperCase()}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isFull
                                            ? Colors.red.withValues(alpha: 0.1)
                                            : Colors.green.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        isFull
                                            ? 'COMPLET'
                                            : '$spotsLeft places restantes',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: isFull
                                              ? Colors.red
                                              : Colors.green.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Event Title
                                Text(
                                  event.title,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Interactive Photo Gallery
                                if (event.galleryUrls.isNotEmpty) ...[
                                  Text(
                                    'Galerie de l\'événement (${event.galleryUrls.length} photos)',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 90,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: event.galleryUrls.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(width: 10),
                                      itemBuilder: (context, index) {
                                        final img = event.galleryUrls[index];
                                        return GestureDetector(
                                          onTap: () =>
                                              _openFullScreenImage(context, img),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: SizedBox(
                                              width: 120,
                                              child: Image.network(
                                                img,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    Container(
                                                  color: Colors.grey.shade300,
                                                  child: const Icon(Icons.image),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                ],

                                // Event Details Card (Date & Venue)
                                Card(
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today_rounded,
                                                color: Color(0xFF6C63FF)),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text('Date & Horaires',
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey)),
                                                  Text(dateStr,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const Divider(height: 20),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on_rounded,
                                                color: Color(0xFF6C63FF)),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Text(
                                                      'Lieu de rassemblement',
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey)),
                                                  Text(event.venue,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600)),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.map_outlined,
                                                  color: Color(0xFF6C63FF)),
                                              tooltip: 'Voir sur le plan du campus',
                                              onPressed: () {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                        'Localisation : ${event.venue} - Bâtiment universitaire'),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),

                                // Artistes / Intervenants
                                if (event.speakers.isNotEmpty) ...[
                                  Text(
                                    'Artistes & Intervenants invités',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: event.speakers.map((spk) {
                                      return Chip(
                                        avatar: const CircleAvatar(
                                          backgroundColor: Color(0xFF6C63FF),
                                          child: Icon(Icons.star,
                                              size: 12, color: Colors.white),
                                        ),
                                        label: Text(spk),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 18),
                                ],

                                // Description
                                Text(
                                  'À propos de l\'événement',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  event.description,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Gauge / Capacity Progress
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Jauge d\'occupation',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    Text(
                                      '${event.registeredCount} / ${event.capacity} inscrits (${(progress * 100).toInt()}%)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isFull
                                            ? Colors.red
                                            : Colors.grey.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 8,
                                    backgroundColor: Colors.grey.shade200,
                                    color: isFull
                                        ? Colors.red
                                        : progress > 0.8
                                            ? Colors.orange
                                            : colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Action Bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, authState) {
                          final role = authState is AuthAuthenticated
                              ? authState.user.role
                              : UserRole.attendee;
                          if (role != UserRole.attendee) {
                            return const SizedBox.shrink();
                          }
                          return isFull
                              ? ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.amber.shade800,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: isBooking
                                      ? null
                                      : () {
                                          context.read<TicketsBloc>().add(
                                                TicketJoinWaitlistRequested(event.id),
                                              );
                                        },
                                  icon: isBooking
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.queue_rounded),
                                  label:
                                      const Text('Rejoindre la file d\'attente (FIFO)'),
                                )
                              : ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: isBooking
                                      ? null
                                      : () {
                                          if (event.price > 0) {
                                            _showPaymentSheet(event);
                                          } else {
                                            context.read<TicketsBloc>().add(
                                                  TicketBookRequested(event.id),
                                                );
                                          }
                                        },
                                  icon: isBooking
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.confirmation_num_rounded),
                                  label: Text(
                                    event.price > 0
                                        ? 'Acheter un billet (${event.formattedPrice})'
                                        : 'Réserver ma place (Gratuit)',
                                  ),
                                );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
