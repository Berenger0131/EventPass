import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/profile_local_storage.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/result.dart';
import '../../../../injection.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/password_strength_indicator.dart';
import '../widgets/phone_input_field.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _showEditProfileDialog(BuildContext context, UserEntity user) {
    final firstNameController =
        TextEditingController(text: user.firstName ?? '');
    final lastNameController = TextEditingController(text: user.lastName ?? '');
    final phoneController = TextEditingController(
      text: user.phoneNumber?.replaceAll(RegExp(r'^\+\d{1,4}'), '') ?? '',
    );
    CountryDialCode selectedCountry = supportedCountries.first;

    // Detect country from user phone
    if (user.phoneNumber != null) {
      for (final c in supportedCountries) {
        if (user.phoneNumber!.startsWith(c.dialCode)) {
          selectedCountry = c;
          phoneController.text = user.phoneNumber!.substring(c.dialCode.length);
          break;
        }
      }
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.edit_note_rounded, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Text('Modifier mon profil',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: lastNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: firstNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Prénom',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  PhoneInputField(
                    controller: phoneController,
                    selectedCountry: selectedCountry,
                    onCountryChanged: (c) {
                      setDialogState(() => selectedCountry = c);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(110, 42),
                ),
                onPressed: () {
                  final rawPhone =
                      phoneController.text.replaceAll(RegExp(r'[\s\-\.]'), '');
                  final phone = rawPhone.isNotEmpty
                      ? '${selectedCountry.dialCode}$rawPhone'
                      : null;
                  final fullName =
                      '${firstNameController.text.trim()} ${lastNameController.text.trim()}'
                          .trim();

                  context.read<AuthBloc>().add(
                        AuthUpdateProfileRequested(
                          firstName: firstNameController.text.trim(),
                          lastName: lastNameController.text.trim(),
                          fullName: fullName.isNotEmpty ? fullName : null,
                          phoneNumber: phone,
                        ),
                      );
                  Navigator.pop(dialogCtx);
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentPwdController = TextEditingController();
    final newPwdController = TextEditingController();
    final confirmPwdController = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    String newPasswordText = '';

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.lock_reset_rounded, color: Color(0xFF6C63FF)),
                SizedBox(width: 8),
                Text('Modifier le mot de passe',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: currentPwdController,
                    obscureText: obscureCurrent,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe actuel',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureCurrent
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setDialogState(
                              () => obscureCurrent = !obscureCurrent);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: newPwdController,
                    obscureText: obscureNew,
                    onChanged: (val) {
                      setDialogState(() => newPasswordText = val);
                    },
                    decoration: InputDecoration(
                      labelText: 'Nouveau mot de passe',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureNew
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setDialogState(() => obscureNew = !obscureNew);
                        },
                      ),
                    ),
                  ),
                  PasswordStrengthIndicator(password: newPasswordText),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPwdController,
                    obscureText: obscureConfirm,
                    decoration: InputDecoration(
                      labelText: 'Confirmer le nouveau mot de passe',
                      prefixIcon: const Icon(Icons.lock_reset_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setDialogState(
                              () => obscureConfirm = !obscureConfirm);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(120, 42),
                ),
                onPressed: () {
                  if (currentPwdController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Veuillez saisir votre mot de passe actuel.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  if (newPwdController.text.length < 8) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Le nouveau mot de passe doit comporter au moins 8 caractères.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  if (newPwdController.text != confirmPwdController.text) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Les nouveaux mots de passe ne correspondent pas.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  context.read<AuthBloc>().add(
                        AuthChangePasswordRequested(
                          currentPassword: currentPwdController.text,
                          newPassword: newPwdController.text,
                        ),
                      );
                  Navigator.pop(dialogCtx);
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAvatarPicker(BuildContext context, UserEntity user) {
    final imagePicker = ImagePicker();
    Uint8List? selectedBytes;
    String? selectedName;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomCtx) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            Future<void> pickImage(ImageSource source) async {
              try {
                final picked = await imagePicker.pickImage(
                  source: source,
                  maxWidth: 1200,
                  maxHeight: 1200,
                  imageQuality: 85,
                );
                if (picked == null) return;
                final bytes = await picked.readAsBytes();
                setSheetState(() {
                  selectedBytes = bytes;
                  selectedName = picked.name;
                });
              } catch (e) {
                if (!bottomCtx.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Impossible d\'ouvrir l\'image: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Modifier ma photo de profil',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 18),

                    // Avatar Preview
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                          width: 3,
                        ),
                      ),
                      child: ClipOval(
                        child: selectedBytes != null
                            ? Image.memory(
                                selectedBytes!,
                                width: 110,
                                height: 110,
                                fit: BoxFit.cover,
                              )
                            : _buildAvatarImageWidget(user, size: 110),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Source selection buttons (Galerie / Caméra)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: isSaving
                                ? null
                                : () => pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 20),
                            label: const Text('Galerie'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: isSaving
                                ? null
                                : () => pickImage(ImageSource.camera),
                            icon:
                                const Icon(Icons.camera_alt_outlined, size: 20),
                            label: const Text('Appareil'),
                          ),
                        ),
                      ],
                    ),

                    if (selectedBytes != null) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isSaving
                                  ? null
                                  : () {
                                      setSheetState(() {
                                        selectedBytes = null;
                                        selectedName = null;
                                      });
                                    },
                              child: const Text('Réinitialiser'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      setSheetState(() => isSaving = true);
                                      final result =
                                          await getIt<AuthRepository>()
                                              .uploadAvatar(
                                        bytes: selectedBytes!,
                                        filename: selectedName ?? 'avatar.jpg',
                                      );
                                      if (!bottomCtx.mounted) return;
                                      setSheetState(() => isSaving = false);
                                      Navigator.pop(bottomCtx);
                                      switch (result) {
                                        case Success():
                                          context
                                              .read<AuthBloc>()
                                              .add(const AuthCheckRequested());
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Photo de profil enregistrée avec succès !'),
                                              backgroundColor:
                                                  Color(0xFF10B981),
                                            ),
                                          );
                                        case Failure(:final message):
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Erreur d\'enregistrement: $message'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                      }
                                    },
                              icon: isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_rounded, size: 18),
                              label: Text(
                                isSaving
                                    ? 'Enregistrement...'
                                    : 'Enregistrer la photo',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    if (user.avatarUrl != null &&
                        user.avatarUrl!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                setSheetState(() => isSaving = true);
                                final result = await getIt<AuthRepository>()
                                    .deleteAvatar();
                                if (!bottomCtx.mounted) return;
                                setSheetState(() => isSaving = false);
                                Navigator.pop(bottomCtx);
                                switch (result) {
                                  case Success():
                                    context
                                        .read<AuthBloc>()
                                        .add(const AuthCheckRequested());
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Photo de profil supprimée avec succès.'),
                                        backgroundColor: Color(0xFF10B981),
                                      ),
                                    );
                                  case Failure(:final message):
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(message),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                }
                              },
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: Colors.red),
                        label: const Text('Supprimer ma photo',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _initials(UserEntity user) {
    final first = user.firstName?.trim().isNotEmpty == true
        ? user.firstName!.trim()[0]
        : (user.fullName.trim().isNotEmpty ? user.fullName.trim()[0] : 'U');
    final last = user.lastName?.trim().isNotEmpty == true
        ? user.lastName!.trim()[0]
        : '';
    return '${first.toUpperCase()}${last.toUpperCase()}';
  }

  Color _avatarColor(UserEntity user) {
    const colors = <Color>[
      Color(0xFF6C63FF),
      Color(0xFF2563EB),
      Color(0xFF059669),
      Color(0xFFD97706),
      Color(0xFFDB2777),
      Color(0xFF7C3AED),
    ];
    final value = user.id.codeUnits.fold<int>(0, (sum, code) => sum + code);
    return colors[value % colors.length];
  }

  String? _resolvedAvatarUrl(UserEntity user) {
    final url = user.avatarUrl;
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('data:image')) return url;
    final serverRoot = AppConstants.apiBaseUrl.replaceAll('/api/v1', '');
    return '$serverRoot$url';
  }

  Widget _buildAvatarImageWidget(UserEntity user, {double size = 92}) {
    // 1. Direct local file on disk if path is known
    if (user.avatarLocalPath != null && user.avatarLocalPath!.isNotEmpty) {
      final file = File(user.avatarLocalPath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackOrNetwork(user, size),
        );
      }
    }

    // 2. Query persistent storage database for durable file reference
    if (getIt.isRegistered<ProfileLocalStorage>()) {
      return FutureBuilder<File?>(
        future: getIt<ProfileLocalStorage>().getAvatarFile(user.id),
        builder: (context, snapshot) {
          if (snapshot.hasData &&
              snapshot.data != null &&
              snapshot.data!.existsSync()) {
            return Image.file(
              snapshot.data!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildFallbackOrNetwork(user, size),
            );
          }
          return _buildFallbackOrNetwork(user, size);
        },
      );
    }

    return _buildFallbackOrNetwork(user, size);
  }

  Widget _buildFallbackOrNetwork(UserEntity user, double size) {
    final avatarUrl = _resolvedAvatarUrl(user);
    if (avatarUrl == null) {
      return _buildFallbackAvatar(user, size);
    }
    if (avatarUrl.startsWith('data:image')) {
      try {
        final commaIdx = avatarUrl.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(avatarUrl.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _buildFallbackAvatar(user, size),
          );
        }
      } catch (_) {}
    }
    if (avatarUrl.startsWith('file://')) {
      final path = avatarUrl.replaceFirst('file://', '');
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackAvatar(user, size),
        );
      }
    }
    return CachedNetworkImage(
      imageUrl: avatarUrl,
      width: size,
      height: size,
      fit: BoxFit.cover,
      placeholder: (_, __) => _buildFallbackAvatar(user, size),
      errorWidget: (_, __, ___) => _buildFallbackAvatar(user, size),
    );
  }

  Widget _buildFallbackAvatar(UserEntity user, double size) {
    return Container(
      width: size,
      height: size,
      color: _avatarColor(user).withValues(alpha: 0.16),
      alignment: Alignment.center,
      child: Text(
        _initials(user),
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.bold,
          color: _avatarColor(user),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeController = getIt<ThemeController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Compte'),
        actions: [
          IconButton(
            tooltip: 'Préférences d\'affichage',
            icon: Icon(
              themeController.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              themeController.toggleTheme();
            },
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              showDialog(
                context: context,
                builder: (dCtx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text('Déconnexion'),
                  content: const Text(
                      'Êtes-vous sûr de vouloir vous déconnecter d\'Event Pass ?'),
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
                        context
                            .read<AuthBloc>()
                            .add(const AuthLogoutRequested());
                        context.go(AppConstants.routeLogin);
                      },
                      child: const Text('Déconnexion'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          final user = (state is AuthAuthenticated) ? state.user : null;

          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final createdDateStr = AppDateFormatter.formatShort(user.createdAt);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
                child: Column(
              children: [
                // -------------------------------------------------------------
                // Profile Avatar Card
                // -------------------------------------------------------------
                Center(
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: _buildAvatarImageWidget(user, size: 92),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: () => _showAvatarPicker(context, user),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Text(
                  user.fullName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),

                // E-mail + Verified Badge
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user.email,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      user.isEmailVerified
                          ? Icons.verified_rounded
                          : Icons.mail_outline_rounded,
                      size: 16,
                      color: user.isEmailVerified
                          ? const Color(0xFF10B981)
                          : Colors.orange,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Role Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    user.role.displayName.toUpperCase(),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // -------------------------------------------------------------
                // Informations du compte
                // -------------------------------------------------------------
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.phone_outlined,
                              color: Color(0xFF6C63FF)),
                          title: const Text('Numéro de téléphone'),
                          subtitle: Text(
                            user.phoneNumber ?? 'Non renseigné',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: user.phoneVerified
                                  ? const Color(0xFF10B981)
                                      .withValues(alpha: 0.1)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              user.phoneVerified ? 'Vérifié' : 'À vérifier',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: user.phoneVerified
                                    ? const Color(0xFF0F766E)
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.badge_outlined,
                              color: Color(0xFF6C63FF)),
                          title: const Text('Identifiant / Matricule'),
                          subtitle: Text(user.studentId ?? 'Non renseigné'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.calendar_today_rounded,
                              color: Color(0xFF6C63FF)),
                          title: const Text('Date d\'inscription'),
                          subtitle: Text('Membre depuis le $createdDateStr'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // -------------------------------------------------------------
                // Paramètres & Sécurité du profil
                // -------------------------------------------------------------
                Card(
                  elevation: 2,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit_outlined,
                            color: Colors.indigo),
                        title: const Text('Modifier mes coordonnées'),
                        subtitle:
                            const Text('Nom, prénom et numéro de téléphone'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showEditProfileDialog(context, user),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.lock_outline_rounded,
                            color: Colors.teal),
                        title: const Text('Modifier mon mot de passe'),
                        subtitle: const Text('Garder un mot de passe robuste'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showChangePasswordDialog(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          themeController.isDarkMode
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: Colors.amber.shade700,
                        ),
                        title: const Text('Thème de l\'application'),
                        subtitle: Text(
                          themeController.isDarkMode
                              ? 'Mode Sombre actif'
                              : 'Mode Clair actif',
                        ),
                        trailing: Switch(
                          value: themeController.isDarkMode,
                          onChanged: (_) => themeController.toggleTheme(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // -------------------------------------------------------------
                // Espaces dédiés selon le rôle
                // -------------------------------------------------------------
                if (user.role == UserRole.organizer) ...[
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                          color: colorScheme.primary.withValues(alpha: 0.3)),
                    ),
                    tileColor: colorScheme.primary.withValues(alpha: 0.05),
                    leading: const Icon(Icons.dashboard_rounded,
                        color: Color(0xFF6C63FF)),
                    title: const Text(
                      'Tableau de Bord Organisateur',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                        'Statistiques de vente, jauges et billetterie'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/dashboard'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    leading: const Icon(Icons.add_circle_outline_rounded,
                        color: Colors.deepPurple),
                    title: const Text('Créer un nouvel événement'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/create-event'),
                  ),
                  const SizedBox(height: 12),
                ],

                if (user.role == UserRole.doorStaff) ...[
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    leading: const Icon(Icons.qr_code_scanner_rounded,
                        color: Colors.green),
                    title: const Text('Ouvrir le Scanner de Billets'),
                    subtitle: const Text('Contrôle caméra & Anti-fraude'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/scanner'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    leading: const Icon(Icons.sync_rounded,
                        color: Colors.blueAccent),
                    title: const Text('Boîte d\'envoi Outbox'),
                    subtitle: const Text('Synchronisation hors-ligne'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/scanner/outbox'),
                  ),
                  const SizedBox(height: 12),
                ],

                if (user.role == UserRole.admin) ...[
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    leading: const Icon(Icons.admin_panel_settings_rounded,
                        color: Colors.deepPurple),
                    title: const Text('Administration des Clubs'),
                    subtitle: const Text('Supervision & validation campus'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/admin/clubs'),
                  ),
                  const SizedBox(height: 12),
                ],

                if (user.role == UserRole.attendee) ...[
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    leading: const Icon(Icons.confirmation_num_outlined,
                        color: Color(0xFF6C63FF)),
                    title: const Text('Mes Billets Numériques'),
                    subtitle: const Text(
                        'Consulter mes pass et QR codes HMAC-SHA256'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppConstants.routeTickets),
                  ),
                  const SizedBox(height: 12),
                ],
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
