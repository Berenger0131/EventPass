import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:event_pass/core/utils/result.dart';
import 'package:event_pass/core/widgets/app_event_image.dart';
import 'package:event_pass/features/events/domain/entities/event_entity.dart';
import 'package:event_pass/features/events/domain/usecases/create_event_usecase.dart';
import 'package:event_pass/features/events/domain/usecases/update_event_usecase.dart';
import 'package:event_pass/features/events/presentation/bloc/events_bloc.dart';
import 'package:event_pass/features/events/presentation/bloc/events_event.dart';
import 'package:event_pass/features/organizer/domain/entities/organizer_entities.dart';
import 'package:event_pass/features/organizer/domain/repositories/organizer_repository.dart';
import 'package:event_pass/injection.dart';

class CreateEventPage extends StatefulWidget {
  final EventEntity? eventToEdit;

  const CreateEventPage({super.key, this.eventToEdit});

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _venueController;
  late final TextEditingController _capacityController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _speakersController;

  List<ClubEntity> _clubs = [];
  ClubEntity? _selectedClub;
  late String _selectedCategory;

  late DateTime _startDate;
  late DateTime _endDate;

  bool _isLoading = false;
  bool _isLoadingClubs = true;
  String? _serverError;
  bool _showUrlField = false;

  bool get _isEditing => widget.eventToEdit != null;

  final List<Map<String, String>> _categories = [
    {
      'value': 'concert',
      'label': 'Concert (Artistes, scène musicale, public live)'
    },
    {
      'value': 'soiree',
      'label': 'Soirée (DJ, danse, ambiance festive nocturne)'
    },
    {'value': 'conference', 'label': 'Conférence (Intervenants, amphithéâtre)'},
    {'value': 'sport', 'label': 'Sport (Terrains, tournois, supporters)'},
    {
      'value': 'festival',
      'label': 'Festival (Scènes, animations, festivaliers)'
    },
    {
      'value': 'formation',
      'label': 'Formation (Ateliers pratiques, apprenants)'
    },
    {'value': 'ceremonie', 'label': 'Cérémonie (Remise des diplômes, gala)'},
    {'value': 'technology', 'label': 'Technologie & Hackathon'},
  ];

  @override
  void initState() {
    super.initState();
    final ev = widget.eventToEdit;

    _titleController = TextEditingController(text: ev?.title ?? '');
    _descriptionController =
        TextEditingController(text: ev?.description ?? '');
    _venueController = TextEditingController(text: ev?.venue ?? '');
    _capacityController =
        TextEditingController(text: ev != null ? '${ev.capacity}' : '100');
    _priceController =
        TextEditingController(text: ev != null ? '${ev.price}' : '0');
    _imageUrlController =
        TextEditingController(text: ev?.imageUrl ?? '');
    _speakersController =
        TextEditingController(text: ev?.speakers.join(', ') ?? '');

    _selectedCategory = ev?.category ?? 'concert';
    _startDate = ev?.startDate ??
        DateTime(2027, 1, 15, 20, 0); // Janvier par défaut
    _endDate = ev?.endDate ??
        DateTime(2027, 1, 15, 23, 30);

    _showUrlField = _imageUrlController.text.startsWith('http');

    _loadClubs();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _capacityController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _speakersController.dispose();
    super.dispose();
  }

  Future<void> _loadClubs() async {
    final organizerRepo = getIt<OrganizerRepository>();
    final result = await organizerRepo.getClubs();

    if (!mounted) return;

    setState(() {
      _isLoadingClubs = false;
      switch (result) {
        case Success(:final data):
          _clubs = data;
          if (_clubs.isNotEmpty) {
            if (_isEditing && widget.eventToEdit?.clubId != null) {
              _selectedClub = _clubs.firstWhere(
                (c) => c.id == widget.eventToEdit!.clubId,
                orElse: () => _clubs.first,
              );
            } else {
              _selectedClub = _clubs.first;
            }
          }
        case Failure(:final message):
          _serverError = message;
      }
    });
  }

  Future<void> _pickImageFromDevice(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final ext = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';
      final base64String = 'data:image/$ext;base64,${base64Encode(bytes)}';

      setState(() {
        _imageUrlController.text = base64String;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de charger l\'image: $e')),
      );
    }
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initialDate = isStart ? _startDate : _endDate;
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      helpText: isStart
          ? 'Date de début de l\'événement'
          : 'Date de fin de l\'événement',
      confirmText: 'Suivant (Heure)',
      cancelText: 'Annuler',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
      helpText: isStart ? 'Heure de début' : 'Heure de fin',
      confirmText: 'Valider',
      cancelText: 'Annuler',
    );
    if (time == null || !mounted) return;

    final picked =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);

    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(hours: 3));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEditing && _selectedClub == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez sélectionner un club organisateur')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _serverError = null;
    });

    final capacity = int.tryParse(_capacityController.text.trim()) ?? 100;
    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    final speakers = _speakersController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final imageVal = _imageUrlController.text.trim().isNotEmpty
        ? _imageUrlController.text.trim()
        : null;

    if (_isEditing) {
      final updateEventUseCase = getIt<UpdateEventUseCase>();
      final result = await updateEventUseCase(
        eventId: widget.eventToEdit!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        venue: _venueController.text.trim(),
        category: _selectedCategory,
        startDate: _startDate,
        endDate: _endDate,
        capacity: capacity,
        price: price,
        imageUrl: imageVal,
        speakers: speakers.isNotEmpty ? speakers : null,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      switch (result) {
        case Success():
          context
              .read<EventsBloc>()
              .add(const EventsFetchRequested(isRefresh: true));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Événement et dates modifiés avec succès !'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
          context.pop(true);
        case Failure(:final message):
          setState(() => _serverError = message);
      }
    } else {
      final createEventUseCase = getIt<CreateEventUseCase>();
      final result = await createEventUseCase(
        clubId: _selectedClub!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        venue: _venueController.text.trim(),
        category: _selectedCategory,
        startDate: _startDate,
        endDate: _endDate,
        capacity: capacity,
        price: price,
        imageUrl: imageVal,
        speakers: speakers.isNotEmpty ? speakers : null,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      switch (result) {
        case Success():
          context
              .read<EventsBloc>()
              .add(const EventsFetchRequested(isRefresh: true));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Événement créé et publié avec succès !'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
          context.pop(true);
        case Failure(:final message):
          setState(() => _serverError = message);
      }
    }
  }

  Widget _buildModernDateCard({
    required String label,
    required DateTime dateTime,
    required VoidCallback onTap,
  }) {
    final dayStr = DateFormat('EEE d MMM yyyy', 'fr_FR').format(dateTime);
    final hourStr = DateFormat('HH:mm').format(dateTime);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: Color(0xFF6C63FF),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dayStr,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$hourStr (Heure locale)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.edit_calendar_rounded,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier l\'événement' : 'Créer un événement'),
      ),
      body: _isLoadingClubs
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_serverError != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade300),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    color: Colors.red),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _serverError!,
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Club selector (only in creation mode)
                        if (!_isEditing) ...[
                          Text('Club Organisateur',
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<ClubEntity>(
                            value: _selectedClub,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.groups_rounded),
                            ),
                            items: _clubs.map((c) {
                              return DropdownMenuItem(
                                value: c,
                                child: Text(c.name,
                                    overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (c) => setState(() => _selectedClub = c),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Title
                        Text('Titre de l\'événement',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            hintText: 'Ex: Concert Acoustique de Janvier',
                            prefixIcon: Icon(Icons.title_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 3) {
                              return 'Le titre doit comporter au moins 3 caractères';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Category
                        Text('Catégorie',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.category_rounded),
                          ),
                          items: _categories.map((c) {
                            return DropdownMenuItem(
                              value: c['value'],
                              child: Text(c['label']!,
                                  overflow: TextOverflow.ellipsis),
                            );
                          }).toList(),
                          onChanged: (cat) {
                            if (cat != null) {
                              setState(() => _selectedCategory = cat);
                            }
                          },
                        ),
                        const SizedBox(height: 20),

                        // Affiche / Image selector from device
                        Text('Affiche de l\'événement',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),

                        if (_imageUrlController.text.trim().isNotEmpty) ...[
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: const Color(0xFFE2E8F0), width: 1.5),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: [
                                  SizedBox(
                                    height: 180,
                                    width: double.infinity,
                                    child: AppEventImage(
                                      imageUrl:
                                          _imageUrlController.text.trim(),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Row(
                                      children: [
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.black87,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            minimumSize: Size.zero,
                                          ),
                                          onPressed: () =>
                                              _pickImageFromDevice(
                                                  ImageSource.gallery),
                                          icon: const Icon(
                                              Icons.photo_library_rounded,
                                              size: 16),
                                          label: const Text('Changer',
                                              style: TextStyle(fontSize: 12)),
                                        ),
                                        const SizedBox(width: 6),
                                        IconButton.filled(
                                          style: IconButton.styleFrom(
                                            backgroundColor:
                                                Colors.red.shade700,
                                            foregroundColor: Colors.white,
                                          ),
                                          onPressed: () => setState(
                                              () => _imageUrlController.text = ''),
                                          icon: const Icon(Icons.close_rounded,
                                              size: 16),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: const Color(0xFFCBD5E1),
                                  width: 1.5),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.add_photo_alternate_rounded,
                                    size: 44, color: Color(0xFF6C63FF)),
                                const SizedBox(height: 8),
                                const Text(
                                  'Charger une image depuis votre appareil',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Aucun lien web requis — PNG ou JPG supportés',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF6C63FF),
                                        foregroundColor: Colors.white,
                                        minimumSize:
                                            const Size(150, 42),
                                      ),
                                      onPressed: () =>
                                          _pickImageFromDevice(
                                              ImageSource.gallery),
                                      icon: const Icon(
                                          Icons.photo_library_rounded,
                                          size: 18),
                                      label: const Text('Galerie / Fichiers'),
                                    ),
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize:
                                            const Size(130, 42),
                                      ),
                                      onPressed: () =>
                                          _pickImageFromDevice(
                                              ImageSource.camera),
                                      icon: const Icon(Icons.camera_alt_rounded,
                                          size: 18),
                                      label: const Text('Appareil Photo'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Subtle option to enter URL manually if needed
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => setState(
                                () => _showUrlField = !_showUrlField),
                            icon: Icon(
                              _showUrlField
                                  ? Icons.link_off_rounded
                                  : Icons.link_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _showUrlField
                                  ? 'Masquer le champ URL'
                                  : 'Ou saisir une URL web',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),

                        if (_showUrlField) ...[
                          TextFormField(
                            controller: _imageUrlController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'https://images.unsplash.com/...',
                              prefixIcon: Icon(Icons.link_rounded),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 12),

                        // Horaires / Calendrier moderne
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Horaires & Calendrier',
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            const Text(
                              'Cliquez pour modifier la date',
                              style: TextStyle(
                                  fontSize: 11, color: Color(0xFF6C63FF)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Two modern calendar cards side-by-side or stacked on mobile
                        LayoutBuilder(
                          builder: (context, c) {
                            final isWide = c.maxWidth >= 600;
                            if (isWide) {
                              return Row(
                                children: [
                                  Expanded(
                                    child: _buildModernDateCard(
                                      label: 'DÉBUT DE L\'ÉVÉNEMENT',
                                      dateTime: _startDate,
                                      onTap: () =>
                                          _pickDateTime(isStart: true),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _buildModernDateCard(
                                      label: 'FIN DE L\'ÉVÉNEMENT',
                                      dateTime: _endDate,
                                      onTap: () =>
                                          _pickDateTime(isStart: false),
                                    ),
                                  ),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                _buildModernDateCard(
                                  label: 'DÉBUT DE L\'ÉVÉNEMENT',
                                  dateTime: _startDate,
                                  onTap: () =>
                                      _pickDateTime(isStart: true),
                                ),
                                const SizedBox(height: 10),
                                _buildModernDateCard(
                                  label: 'FIN DE L\'ÉVÉNEMENT',
                                  dateTime: _endDate,
                                  onTap: () =>
                                      _pickDateTime(isStart: false),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 18),

                        // Venue
                        Text('Lieu de l\'événement',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _venueController,
                          decoration: const InputDecoration(
                            hintText: 'Ex: Amphithéâtre A, Stade Omnisports',
                            prefixIcon: Icon(Icons.place_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 2) {
                              return 'Le lieu est obligatoire';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Description
                        Text('Description détaillée',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText:
                                'Décrivez le programme, les artistes, le déroulement...',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 10) {
                              return 'La description doit comporter au moins 10 caractères';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Speakers
                        Text('Artistes & Intervenants invités',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _speakersController,
                          decoration: const InputDecoration(
                            hintText:
                                'Ex: DJ Sarah, Orchestre Jazz (séparés par virgule)',
                            prefixIcon: Icon(Icons.people_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Capacity & Price
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Capacité (> 50 places)',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _capacityController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      prefixIcon:
                                          Icon(Icons.people_alt_rounded),
                                    ),
                                    validator: (v) {
                                      final num = int.tryParse(v ?? '');
                                      if (num == null || num < 1) {
                                        return 'Minimum 1 place';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Prix du billet (F CFA)',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _priceController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      hintText: '0 = Gratuit',
                                      prefixIcon:
                                          Icon(Icons.payments_outlined),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // Submit button
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _isLoading ? null : _submit,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _isEditing
                                      ? 'Enregistrer les modifications'
                                      : 'Publier l\'événement',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
