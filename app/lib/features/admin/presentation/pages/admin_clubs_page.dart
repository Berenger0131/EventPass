import 'dart:async';
import 'package:flutter/material.dart';
import 'package:event_pass/core/utils/date_formatter.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/core/widgets/app_event_image.dart';
import 'package:event_pass/core/widgets/state_widgets.dart';
import 'package:event_pass/features/organizer/domain/entities/organizer_entities.dart';
import 'package:event_pass/features/organizer/domain/repositories/organizer_repository.dart';
import 'package:event_pass/injection.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/domain/repositories/events_repository.dart';

class AdminClubsPage extends StatefulWidget {
  const AdminClubsPage({super.key});

  @override
  State<AdminClubsPage> createState() => _AdminClubsPageState();
}

class _AdminClubsPageState extends State<AdminClubsPage> {
  List<ClubEntity> _clubs = [];
  List<EventEntity> _events = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String _statusFilter = 'all'; // 'all', 'pending', 'verified'
  final Set<String> _processingClubIds = {};
  Timer? _refreshTimer;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadClubs();
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) _loadClubs(showLoader: false);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClubs({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final organizerRepo = getIt<OrganizerRepository>();
    final result = await organizerRepo.getClubs();

    if (getIt.isRegistered<EventsRepository>()) {
      final eventsRepo = getIt<EventsRepository>();
      final eventsResult = await eventsRepo.getEvents(limit: 100);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        switch (result) {
          case Success(:final data):
            _clubs = data;
          case Failure(:final message):
            _errorMessage = message;
        }

        switch (eventsResult) {
          case Success(:final data):
            _events = data;
          case Failure(:final message):
            _errorMessage ??= message;
        }
      });
    } else {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        switch (result) {
          case Success(:final data):
            _clubs = data;
          case Failure(:final message):
            _errorMessage = message;
        }
      });
    }
  }

  Future<void> _toggleClubVerification(ClubEntity club) async {
    if (_processingClubIds.contains(club.id)) return;
    setState(() => _processingClubIds.add(club.id));

    final newStatus = !club.isVerified;
    final organizerRepo = getIt<OrganizerRepository>();

    final result =
        await organizerRepo.updateClubVerification(club.id, newStatus);
    if (!mounted) return;

    setState(() => _processingClubIds.remove(club.id));

    switch (result) {
      case Success(:final data):
        setState(() {
          final index = _clubs.indexWhere((c) => c.id == club.id);
          if (index != -1) {
            _clubs[index] = data;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newStatus
                ? 'Club "${club.name}" validé avec succès !'
                : 'Validation du club "${club.name}" révoquée.'),
            backgroundColor: newStatus ? const Color(0xFF10B981) : Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      case Failure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $message'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  Future<void> _deleteClub(ClubEntity club) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Supprimer le club ?'),
          ],
        ),
        content: Text(
          'Voulez-vous vraiment supprimer définitivement le club "${club.name}" ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _processingClubIds.add(club.id));
    final organizerRepo = getIt<OrganizerRepository>();
    final result = await organizerRepo.deleteClub(club.id);

    if (!mounted) return;
    setState(() => _processingClubIds.remove(club.id));

    switch (result) {
      case Success():
        setState(() {
          _clubs.removeWhere((c) => c.id == club.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Le club "${club.name}" a été supprimé.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      case Failure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la suppression: $message'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _showCreateClubDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final logoUrlController = TextEditingController();
    String category = 'social';
    bool isVerified = true;
    bool isSubmitting = false;

    final categories = [
      {'val': 'academic', 'label': 'Académique'},
      {'val': 'sports', 'label': 'Sport'},
      {'val': 'arts', 'label': 'Arts & Culture'},
      {'val': 'technology', 'label': 'Technologie'},
      {'val': 'social', 'label': 'Vie de Campus / Social'},
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.add_business_rounded, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Text('Nouveau Club Étudiant',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom du club *',
                      hintText: 'Ex: Club Robotique Campus',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description du club *',
                      hintText: 'Ex: Activités et projets robotiques',
                      prefixIcon: Icon(Icons.description_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie *',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: categories
                        .map((c) => DropdownMenuItem(
                              value: c['val'],
                              child: Text(c['label']!),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => category = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: logoUrlController,
                    decoration: const InputDecoration(
                      labelText: 'URL du logo (Optionnel)',
                      hintText: 'https://...',
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Valider immédiatement',
                        style: TextStyle(fontSize: 14)),
                    subtitle: const Text(
                      'Le club sera directement actif sur la plateforme',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: isVerified,
                    onChanged: (v) => setModalState(() => isVerified = v),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: const Text('Annuler'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(130, 42),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        final desc = descriptionController.text.trim();
                        if (name.length < 2) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Le nom du club doit comporter au moins 2 caractères.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }
                        if (desc.length < 5) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'La description doit comporter au moins 5 caractères.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        setModalState(() => isSubmitting = true);
                        final organizerRepo = getIt<OrganizerRepository>();
                        final result = await organizerRepo.createClub(
                          name: name,
                          description: desc,
                          category: category,
                          logoUrl: logoUrlController.text.trim().isNotEmpty
                              ? logoUrlController.text.trim()
                              : null,
                        );

                        if (!ctx.mounted) return;
                        setModalState(() => isSubmitting = false);

                        switch (result) {
                          case Success(:final data):
                            // If immediate verification was checked, update status
                            if (isVerified && !data.isVerified) {
                              await organizerRepo.updateClubVerification(
                                  data.id, true);
                            }
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                            if (mounted) {
                              _loadClubs();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Club "${data.name}" créé avec succès !'),
                                  backgroundColor: const Color(0xFF10B981),
                                ),
                              );
                            }
                          case Failure(:final message):
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erreur: $message'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                        }
                      },
                icon: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_rounded, size: 18),
                label: Text(isSubmitting ? 'Création...' : 'Créer le club'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _validateEvent(EventEntity event) async {
    final result = await getIt<EventsRepository>()
        .updateEventStatus(event.id, 'published');
    if (!mounted) return;
    switch (result) {
      case Success(:final data):
        setState(() {
          final index = _events.indexWhere((e) => e.id == event.id);
          if (index != -1) _events[index] = data;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Événement "${event.title}" validé.'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      case Failure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
    }
  }

  Future<void> _deleteEvent(EventEntity event) async {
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

    final result = await getIt<EventsRepository>().deleteEvent(event.id);
    if (!mounted) return;
    switch (result) {
      case Success():
        setState(() => _events.removeWhere((e) => e.id == event.id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Événement supprimé.'), backgroundColor: Colors.red),
        );
      case Failure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
    }
  }

  List<ClubEntity> get _filteredClubs {
    var list = _clubs;
    if (_statusFilter == 'pending') {
      list = list.where((c) => !c.isVerified).toList();
    } else if (_statusFilter == 'verified') {
      list = list.where((c) => c.isVerified).toList();
    }

    if (_searchQuery.isEmpty) return list;

    final query = _searchQuery.toLowerCase();
    return list.where((club) {
      final matchName = club.name.toLowerCase().contains(query);
      final matchDescription =
          club.description.toLowerCase().contains(query);
      final matchCategory = club.category.toLowerCase().contains(query);
      return matchName || matchDescription || matchCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filtered = _filteredClubs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Supervision des Clubs (Admin)'),
        actions: [
          IconButton(
            tooltip: 'Ajouter un nouveau club',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: _showCreateClubDialog,
          ),
          IconButton(
            tooltip: 'Actualiser la liste',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadClubs,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        onPressed: _showCreateClubDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau Club'),
      ),
      body: _isLoading
          ? const AppLoadingWidget(message: 'Chargement des clubs...')
          : _errorMessage != null
              ? AppErrorWidget(message: _errorMessage!, onRetry: _loadClubs)
              : RefreshIndicator(
                  onRefresh: _loadClubs,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Search Bar
                            TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText:
                                    'Rechercher un club par nom ou catégorie...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear_rounded),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                      )
                                    : null,
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 16),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: (val) {
                                setState(() => _searchQuery = val.trim());
                              },
                            ),
                            const SizedBox(height: 10),

                            // 2. Filter chips row (scrollable horizontally to never overflow)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  FilterChip(
                                    selected: _statusFilter == 'all',
                                    label: Text('Tous (${_clubs.length})'),
                                    onSelected: (_) =>
                                        setState(() => _statusFilter = 'all'),
                                  ),
                                  const SizedBox(width: 8),
                                  FilterChip(
                                    selected: _statusFilter == 'pending',
                                    label: Text(
                                        'En attente (${_clubs.where((c) => !c.isVerified).length})'),
                                    onSelected: (_) => setState(
                                        () => _statusFilter = 'pending'),
                                  ),
                                  const SizedBox(width: 8),
                                  FilterChip(
                                    selected: _statusFilter == 'verified',
                                    label: Text(
                                        'Validés (${_clubs.where((c) => c.isVerified).length})'),
                                    onSelected: (_) => setState(
                                        () => _statusFilter = 'verified'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 3. Section Header: Supervision des clubs
                            Row(
                              children: [
                                const Icon(Icons.groups_rounded,
                                    size: 20, color: Color(0xFF10B981)),
                                const SizedBox(width: 8),
                                Text(
                                  'Supervision des clubs (${filtered.length})',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // 4. Clubs List / Grid
                            if (filtered.isEmpty)
                              AppEmptyWidget(
                                icon: Icons.domain_disabled_rounded,
                                title: _clubs.isEmpty
                                    ? 'Aucun club enregistré'
                                    : 'Aucun club ne correspond à votre filtre',
                                subtitle: _clubs.isEmpty
                                    ? 'Créez votre premier club pour lancer les activités.'
                                    : 'Essayez de réinitialiser la recherche ou le filtre.',
                                ctaLabel: _clubs.isEmpty ? 'Créer un club' : null,
                                onCta: _clubs.isEmpty
                                    ? _showCreateClubDialog
                                    : null,
                              )
                            else
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final isWide = constraints.maxWidth >= 720;
                                  if (isWide) {
                                    return GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 1.35,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 14,
                                      ),
                                      itemCount: filtered.length,
                                      itemBuilder: (context, index) {
                                        return _buildClubCard(filtered[index]);
                                      },
                                    );
                                  }
                                  return ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: filtered.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      return _buildClubCard(filtered[index]);
                                    },
                                  );
                                },
                              ),

                            // 5. Section: Supervision des événements
                            if (_events.isNotEmpty) ...[
                              const SizedBox(height: 28),
                              const Divider(height: 1, thickness: 1.5),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  const Icon(Icons.event_available_rounded,
                                      size: 20, color: Color(0xFF6C63FF)),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Supervision des événements',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6C63FF)
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_events.length}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF6C63FF),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final isWide = constraints.maxWidth >= 900;
                                  if (isWide) {
                                    return GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 1.05,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                      ),
                                      itemCount: _events.length,
                                      itemBuilder: (context, index) {
                                        return _buildSupervisionEventCard(
                                            _events[index]);
                                      },
                                    );
                                  }
                                  return ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: _events.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 14),
                                    itemBuilder: (context, index) {
                                      return _buildSupervisionEventCard(
                                          _events[index]);
                                    },
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildSupervisionEventCard(EventEntity event) {
    final theme = Theme.of(context);
    final isPublished = event.status == 'published';
    final dateStr = AppDateFormatter.formatShort(event.startDate);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Card(
          elevation: 2.5,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isPublished
                  ? const Color(0xFF10B981).withValues(alpha: 0.3)
                  : Colors.orange.withValues(alpha: 0.3),
              width: 1.2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Prominent Event Image Poster Header
              Stack(
                children: [
                  SizedBox(
                    height: 145,
                    width: double.infinity,
                    child: AppEventImage(
                      imageUrl: event.effectiveImageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Dark gradient overlay for bottom readability
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.1),
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Category Badge top-left
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        event.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),

                  // Status Badge top-right
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPublished
                            ? const Color(0xFF10B981)
                            : Colors.orange.shade700,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPublished
                                ? Icons.check_circle_rounded
                                : Icons.hourglass_top_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isPublished ? 'PUBLIÉ' : 'EN ATTENTE',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Date & Price bottom overlay
                  Positioned(
                    bottom: 8,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_month_rounded,
                                  size: 14, color: Colors.white),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  dateStr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(color: Colors.black, blurRadius: 4)
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            event.formattedPrice,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // 2. Event Information Section
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      event.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Club & Venue
                    Row(
                      children: [
                        Icon(Icons.groups_rounded,
                            size: 15, color: theme.colorScheme.primary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.clubName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.location_on_outlined,
                            size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            event.venue,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 3. Action Buttons (Large, identifiable, prominent)
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isPublished
                                ? const Color(0xFF0F766E)
                                : const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            minimumSize: const Size(120, 42),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () => _validateEvent(event),
                          icon: Icon(
                            isPublished
                                ? Icons.verified_rounded
                                : Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                          label: Text(
                            isPublished ? 'Validé' : 'Valider',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Tooltip(
                          message: 'Supprimer l’événement',
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                              side: BorderSide(color: Colors.red.shade300),
                              backgroundColor: Colors.red.shade50,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              minimumSize: const Size(100, 42),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _deleteEvent(event),
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 18),
                            label: const Text(
                              'Supprimer',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClubCard(ClubEntity club) {
    final isProcessing = _processingClubIds.contains(club.id);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: club.isVerified
                      ? const Color(0xFF10B981).withValues(alpha: 0.12)
                      : Colors.orange.withValues(alpha: 0.12),
                  child: Icon(
                    club.isVerified
                        ? Icons.verified_rounded
                        : Icons.pending_rounded,
                    color: club.isVerified
                        ? const Color(0xFF10B981)
                        : Colors.orange,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              club.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: club.isVerified
                                  ? const Color(0xFF10B981)
                                      .withValues(alpha: 0.12)
                                  : Colors.orange.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              club.isVerified ? 'VALIDÉ' : 'EN ATTENTE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: club.isVerified
                                    ? const Color(0xFF0F766E)
                                    : Colors.orange.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        club.description,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          club.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 18),

            // Action Buttons Row (Modern Supprimer button, no switch or revoquer)
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!club.isVerified)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      minimumSize: const Size(120, 42),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isProcessing
                        ? null
                        : () => _toggleClubVerification(club),
                    icon: isProcessing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check_circle_outline_rounded,
                            size: 16),
                    label: const Text(
                      'Valider le club',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Tooltip(
                  message: 'Supprimer ce club',
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                      backgroundColor: Colors.red.shade50,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      minimumSize: const Size(100, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isProcessing ? null : () => _deleteClub(club),
                    icon: isProcessing
                        ? SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.red.shade700),
                          )
                        : const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text(
                      'Supprimer',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
