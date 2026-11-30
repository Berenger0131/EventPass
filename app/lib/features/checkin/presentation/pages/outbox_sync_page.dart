import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/entities/checkin_entities.dart';
import '../bloc/checkin_bloc.dart';
import '../bloc/checkin_event.dart';
import '../bloc/checkin_state.dart';

class OutboxSyncPage extends StatefulWidget {
  const OutboxSyncPage({super.key});

  @override
  State<OutboxSyncPage> createState() => _OutboxSyncPageState();
}

class _OutboxSyncPageState extends State<OutboxSyncPage> {
  String _filter = 'all'; // 'all', 'pending', 'synced'

  @override
  void initState() {
    super.initState();
    context.read<CheckInBloc>().add(const CheckInOutboxLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique & Outbox (Doorstaff)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualiser',
            onPressed: () {
              context
                  .read<CheckInBloc>()
                  .add(const CheckInOutboxLoadRequested());
            },
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services_rounded),
            tooltip: 'Nettoyer les éléments synchronisés',
            onPressed: () {
              context
                  .read<CheckInBloc>()
                  .add(const CheckInClearSyncedRequested());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Éléments synchronisés nettoyés')),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<CheckInBloc, CheckInState>(
        listener: (context, state) {
          if (state is CheckInSyncCompleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    '${state.syncedCount} scan(s) synchronisés avec succès sur le serveur !'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is CheckInScanError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Erreur de synchronisation: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CheckInSyncing) {
            return const AppLoadingWidget(
                message: 'Synchronisation des scans avec le serveur...');
          }

          final outbox = (state is CheckInOutboxLoaded)
              ? state.outbox
              : (state is CheckInSyncCompleted
                  ? state.outbox
                  : <CheckInScanEntity>[]);

          if (outbox.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<CheckInBloc>()
                    .add(const CheckInOutboxLoadRequested());
              },
              child: ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  const AppEmptyWidget(
                    icon: Icons.cloud_done_rounded,
                    title: 'Aucun scan enregistré',
                    subtitle:
                        'Dès qu\'un billet est validé à la porte, il est automatiquement enregistré ici.',
                  ),
                ],
              ),
            );
          }

          final pending = outbox.where((i) => !i.isSynced).toList();
          final synced = outbox.where((i) => i.isSynced).toList();

          final filtered = _filter == 'pending'
              ? pending
              : (_filter == 'synced' ? synced : outbox);

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<CheckInBloc>()
                  .add(const CheckInOutboxLoadRequested());
            },
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  children: [
                    // Summary card
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.white,
                            child: const Icon(Icons.sync_rounded),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${outbox.length} entrée(s) enregistrée(s)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${pending.length} en attente • ${synced.length} synchronisée(s)',
                                  style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          if (pending.isNotEmpty)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                context
                                    .read<CheckInBloc>()
                                    .add(const CheckInOutboxSyncRequested());
                              },
                              icon: const Icon(Icons.upload_rounded, size: 18),
                              label: const Text('Synchroniser'),
                            ),
                        ],
                      ),
                    ),

                    // Filter chips row
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              selected: _filter == 'all',
                              label: Text('Tous (${outbox.length})'),
                              onSelected: (_) =>
                                  setState(() => _filter = 'all'),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              selected: _filter == 'pending',
                              label: Text('En attente (${pending.length})'),
                              onSelected: (_) =>
                                  setState(() => _filter = 'pending'),
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              selected: _filter == 'synced',
                              label:
                                  Text('Synchronisés (${synced.length})'),
                              onSelected: (_) =>
                                  setState(() => _filter = 'synced'),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Outbox list
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Text(
                                'Aucun scan dans ce filtre',
                                style:
                                    TextStyle(color: Colors.grey.shade600),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = filtered[index];
                                final dateStr =
                                    AppDateFormatter.formatTimestamp(
                                        item.deviceTimestamp);

                                return Card(
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12)),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: item.isSynced
                                          ? Colors.green
                                              .withValues(alpha: 0.1)
                                          : Colors.orange
                                              .withValues(alpha: 0.1),
                                      child: Icon(
                                        item.isSynced
                                            ? Icons.check_circle_rounded
                                            : Icons.pending_rounded,
                                        color: item.isSynced
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    ),
                                    title: Text(
                                      item.ticketNumber,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'monospace'),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Scanné à $dateStr',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600)),
                                        if (item.syncError != null)
                                          Text(
                                            'Erreur: ${item.syncError}',
                                            style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.red),
                                          ),
                                      ],
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: item.isSynced
                                            ? Colors.green
                                              .withValues(alpha: 0.1)
                                            : Colors.orange
                                              .withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        item.isSynced
                                            ? 'SYNCHRONISÉ'
                                            : 'EN ATTENTE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: item.isSynced
                                              ? Colors.green
                                              : Colors.orange,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
