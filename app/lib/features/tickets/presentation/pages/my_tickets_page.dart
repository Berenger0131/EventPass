import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/ticket_entity.dart';
import '../bloc/tickets_bloc.dart';
import '../bloc/tickets_event.dart';
import '../bloc/tickets_state.dart';

class MyTicketsPage extends StatefulWidget {
  const MyTicketsPage({super.key});

  @override
  State<MyTicketsPage> createState() => _MyTicketsPageState();
}

class _MyTicketsPageState extends State<MyTicketsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<String?> _filterValues = [null, 'issued', 'used', 'cancelled'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    context.read<TicketsBloc>().add(const TicketsFetchRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    final status = _filterValues[index];
    context.read<TicketsBloc>().add(TicketsFetchRequested(status: status));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Billets'),
        bottom: TabBar(
          controller: _tabController,
          onTap: _onTabChanged,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: 'Valides'),
            Tab(text: 'Utilisés'),
            Tab(text: 'Annulés'),
          ],
        ),
      ),
      body: BlocConsumer<TicketsBloc, TicketsState>(
        listener: (context, state) {
          if (state is TicketActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message), backgroundColor: Colors.green),
            );
          } else if (state is TicketsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is TicketsLoading || state is TicketActionInProgress) {
            return const AppLoadingWidget(
                message: 'Chargement de vos billets...');
          }

          if (state is TicketsError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () {
                final status = _filterValues[_tabController.index];
                context
                    .read<TicketsBloc>()
                    .add(TicketsFetchRequested(status: status));
              },
            );
          }

          if (state is TicketsLoaded) {
            if (state.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  final status = _filterValues[_tabController.index];
                  context.read<TicketsBloc>().add(
                      TicketsFetchRequested(status: status, isRefresh: true));
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.18),
                    AppEmptyWidget(
                      icon: Icons.confirmation_number_outlined,
                      title: 'Aucun billet trouvé',
                      subtitle:
                          'Vous n\'avez pas encore réservé de place pour cette catégorie.',
                      ctaLabel: 'Explorer les événements',
                      onCta: () => context.go('/events'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                final status = _filterValues[_tabController.index];
                context.read<TicketsBloc>().add(
                    TicketsFetchRequested(status: status, isRefresh: true));
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 750;
                  if (isWide) {
                    final crossAxisCount = constraints.maxWidth >= 1200 ? 3 : 2;
                    return GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 1.75,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: state.tickets.length,
                      itemBuilder: (context, index) {
                        final ticket = state.tickets[index];
                        return _TicketCard(
                          ticket: ticket,
                          margin: EdgeInsets.zero,
                          onTap: () {
                            context.push('/tickets/${ticket.id}', extra: ticket);
                          },
                        );
                      },
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    itemCount: state.tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = state.tickets[index];
                      return _TicketCard(
                        ticket: ticket,
                        onTap: () {
                          context.push('/tickets/${ticket.id}', extra: ticket);
                        },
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
    );
  }
}

class _TicketCard extends StatelessWidget {
  final TicketEntity ticket;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? margin;

  const _TicketCard({
    required this.ticket,
    required this.onTap,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color statusColor;
    switch (ticket.status) {
      case TicketStatusEnum.issued:
        statusColor = Colors.green;
        break;
      case TicketStatusEnum.used:
        statusColor = Colors.grey;
        break;
      case TicketStatusEnum.cancelled:
        statusColor = Colors.red;
        break;
    }

    String dateStr = '';
    if (ticket.eventStartDate != null) {
      dateStr = AppDateFormatter.formatShort(ticket.eventStartDate!);
    }

    return Card(
      elevation: 2,
      margin: margin ?? const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ticket.ticketNumber,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ticket.status.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                ticket.eventTitle,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              if (dateStr.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(dateStr,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade700)),
                  ],
                ),
                const SizedBox(height: 4),
              ],
              if (ticket.eventVenue != null &&
                  ticket.eventVenue!.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(ticket.eventVenue!,
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade700)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Voir le QR Code',
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.qr_code_2_rounded,
                      size: 18, color: colorScheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
