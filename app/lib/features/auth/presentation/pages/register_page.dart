import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user_entity.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/password_strength_indicator.dart';
import '../widgets/phone_input_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPwdController = TextEditingController();
  final _studentIdController = TextEditingController();

  CountryDialCode _selectedCountry =
      supportedCountries.first; // Burkina Faso (+226) par défaut
  UserRole _selectedRole = UserRole.attendee; // Participant par défaut
  bool _obscurePwd = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  String _passwordText = '';

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      if (_passwordText != _passwordController.text) {
        setState(() {
          _passwordText = _passwordController.text;
        });
      }
    });
  }

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPwdController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  void _togglePwdVisibility() {
    final selection = _passwordController.selection;
    setState(() => _obscurePwd = !_obscurePwd);
    _passwordController.selection = selection;
  }

  void _toggleConfirmVisibility() {
    final selection = _confirmPwdController.selection;
    setState(() => _obscureConfirm = !_obscureConfirm);
    _confirmPwdController.selection = selection;
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez accepter les conditions d\'utilisation et la politique de confidentialité.',
          ),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final rawPhone = _phoneController.text.replaceAll(RegExp(r'[\s\-\.]'), '');
    final fullPhone = '${_selectedCountry.dialCode}$rawPhone';
    final fullName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
            .trim();

    context.read<AuthBloc>().add(
          AuthRegisterRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            fullName: fullName,
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            phoneNumber: fullPhone,
            termsAccepted: _acceptedTerms,
            role: _selectedRole,
            studentId: _studentIdController.text.trim().isEmpty
                ? null
                : _studentIdController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: screenWidth >= 900
          ? const Color(0xFFF8FAFC)
          : (screenWidth >= 600 ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC)),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go(AppConstants.routeEvents);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;

          // 1. DESKTOP LAYOUT (width >= 900): Two-column split layout
          if (screenWidth >= 900) {
            return Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _buildDesktopHeroPanel(),
                ),
                Expanded(
                  flex: 6,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 48, vertical: 36),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 580),
                        child: Container(
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Créer un compte',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1E293B),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Rejoignez la communauté EventPass en quelques secondes.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 28),
                              _buildFormContent(
                                  context, theme, colorScheme, isLoading),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          // 2. TABLET LAYOUT (600 <= width < 900): Centered Elevated Card
          if (screenWidth >= 600) {
            return Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Card(
                    elevation: 6,
                    shadowColor: Colors.black.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _RegisterHeader(),
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Créer votre compte',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Renseignez vos véritables coordonnées personnelles',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 22),
                              _buildFormContent(
                                  context, theme, colorScheme, isLoading),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          // 3. MOBILE LAYOUT (width < 600): Responsive mobile view
          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RegisterHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Créer votre compte',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Renseignez vos véritables coordonnées personnelles',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 22),
                        _buildFormContent(
                            context, theme, colorScheme, isLoading),
                      ],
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

  // ---------------------------------------------------------------------------
  // Reusable Form Content & Input Helpers
  // ---------------------------------------------------------------------------
  InputDecoration _inputDecoration({
    String? hintText,
    String? labelText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: Color(0xFF6D62FE), width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: Color(0xFFEF4444), width: 2),
      ),
      hintStyle: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 14,
      ),
      labelStyle: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 13,
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, ThemeData theme,
      ColorScheme colorScheme, bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ==========================================
          // SECTION 1: Informations personnelles
          // ==========================================
          const _SectionTitle(
            icon: Icons.person_outline_rounded,
            title: '1. Informations personnelles',
          ),
          const SizedBox(height: 12),

          // Nom & Prénom
          LayoutBuilder(
            builder: (context, constraints) {
              final nameFields = <Widget>[
                TextFormField(
                  controller: _lastNameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(hintText: 'Nom'),
                  validator: (v) {
                    if (v == null || v.trim().length < 2) {
                      return 'Nom obligatoire';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _firstNameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: _inputDecoration(hintText: 'Prénom'),
                  validator: (v) {
                    if (v == null || v.trim().length < 2) {
                      return 'Prénom obligatoire';
                    }
                    return null;
                  },
                ),
              ];

              if (constraints.maxWidth < 360) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    nameFields[0],
                    const SizedBox(height: 14),
                    nameFields[1],
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nameFields[0]),
                  const SizedBox(width: 12),
                  Expanded(child: nameFields[1]),
                ],
              );
            },
          ),
          const SizedBox(height: 14),

          // E-mail Address Field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hintText: 'Adresse e-mail personnelle',
              prefixIcon: const Icon(
                Icons.mail_outline_rounded,
                color: Color(0xFF64748B),
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Veuillez saisir votre adresse e-mail personnelle.';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                return 'Adresse e-mail invalide.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Phone Number with Country Selector
          PhoneInputField(
            controller: _phoneController,
            selectedCountry: _selectedCountry,
            onCountryChanged: (country) {
              setState(() => _selectedCountry = country);
            },
          ),
          const SizedBox(height: 22),

          // ==========================================
          // SECTION 2: Sécurité & Mot de passe
          // ==========================================
          const _SectionTitle(
            icon: Icons.shield_outlined,
            title: '2. Sécurité & Mot de passe',
          ),
          const SizedBox(height: 12),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePwd,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hintText: 'Mot de passe personnel',
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: Color(0xFF64748B),
              ),
              suffixIcon: IconButton(
                tooltip: _obscurePwd ? 'Afficher' : 'Masquer',
                icon: Icon(
                  _obscurePwd
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade500,
                ),
                onPressed: _togglePwdVisibility,
              ),
            ),
            validator: (v) {
              if (v == null || v.length < 8) {
                return 'Le mot de passe doit comporter au moins 8 caractères.';
              }
              if (!RegExp(r'[A-Z]').hasMatch(v)) {
                return 'Au moins une lettre majuscule requise.';
              }
              if (!RegExp(r'[a-z]').hasMatch(v)) {
                return 'Au moins une lettre minuscule requise.';
              }
              if (!RegExp(r'[0-9]').hasMatch(v)) {
                return 'Au moins un chiffre requis.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _confirmPwdController,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              hintText: 'Confirmer le mot de passe',
              prefixIcon: const Icon(
                Icons.lock_reset_rounded,
                color: Color(0xFF64748B),
              ),
              suffixIcon: IconButton(
                tooltip: _obscureConfirm ? 'Afficher' : 'Masquer',
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey.shade500,
                ),
                onPressed: _toggleConfirmVisibility,
              ),
            ),
            validator: (v) {
              if (v != _passwordController.text) {
                return 'Les deux mots de passe ne correspondent pas.';
              }
              return null;
            },
          ),
          if (_passwordText.isNotEmpty) ...[
            const SizedBox(height: 10),
            PasswordStrengthIndicator(password: _passwordText),
          ],
          const SizedBox(height: 22),

          // ==========================================
          // SECTION 3: Espace & Rôle
          // ==========================================
          const _SectionTitle(
            icon: Icons.badge_outlined,
            title: '3. Espace & Rôle',
          ),
          const SizedBox(height: 12),

          // Dropdown Role: isExpanded and isDense strictly prevent any overflow bug
          DropdownButtonFormField<UserRole>(
            value: _selectedRole,
            isExpanded: true,
            isDense: true,
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF1E293B)),
            decoration: _inputDecoration(
              labelText: 'Votre profil utilisateur',
              prefixIcon: const Icon(
                Icons.badge_outlined,
                color: Color(0xFF64748B),
              ),
            ),
            selectedItemBuilder: (BuildContext context) {
              return const [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Participant (Étudiant / Public)',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Organisateur (Club / BDE)',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ];
            },
            items: const [
              DropdownMenuItem(
                value: UserRole.attendee,
                child: Text(
                  'Participant (Étudiant / Public)',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              DropdownMenuItem(
                value: UserRole.organizer,
                child: Text(
                  'Organisateur (Club / BDE)',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedRole = val);
            },
          ),
          const SizedBox(height: 14),

          // Student ID / Matricule
          TextFormField(
            controller: _studentIdController,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(context),
            decoration: _inputDecoration(
              hintText: 'Numéro étudiant / Matricule (Optionnel)',
              prefixIcon: const Icon(
                Icons.school_outlined,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Terms of service
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _acceptedTerms,
                  activeColor: const Color(0xFF6D62FE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (val) {
                    setState(() => _acceptedTerms = val ?? false);
                  },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade800,
                          height: 1.35,
                        ),
                        children: const [
                          TextSpan(text: 'J\'accepte les '),
                          TextSpan(
                            text: 'Conditions Générales d\'Utilisation',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6D62FE),
                            ),
                          ),
                          TextSpan(text: ' et la '),
                          TextSpan(
                            text: 'Politique de Confidentialité',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6D62FE),
                            ),
                          ),
                          TextSpan(text: ' d\'Event Pass.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Submit Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6D62FE),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 2,
            ),
            onPressed: isLoading ? null : () => _submit(context),
            child: isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Créer mon compte',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(height: 18),

          // Link to Login
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Déjà inscrit ? ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
              ),
              TextButton(
                onPressed: () => context.go(AppConstants.routeLogin),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF6D62FE),
                ),
                child: const Text(
                  'Se connecter',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Desktop Hero Panel (Left Column)
  // ---------------------------------------------------------------------------
  Widget _buildDesktopHeroPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4F46E5),
            Color(0xFF6C63FF),
            Color(0xFF7C3AED),
            Color(0xFF4338CA),
          ],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned(
                top: -60,
                left: -60,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                right: -60,
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 56, vertical: 64),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight - 128),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.confirmation_num_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'EVENT PASS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                                Text(
                                  'Plateforme Événementielle Universitaire',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Vivez pleinement\nla vie de votre campus.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Réservez vos places, accédez instantanément à vos e-billets et entrez aux événements universitaires en toute fluidité.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 40),
                          _buildFeatureBullet(
                            icon: Icons.qr_code_2_rounded,
                            title: 'Billetterie 100% numérique',
                            subtitle:
                                'E-billets infalsifiables avec QR Code sécurisé HMAC.',
                          ),
                          const SizedBox(height: 18),
                          _buildFeatureBullet(
                            icon: Icons.bolt_rounded,
                            title: 'Contrôle d\'accès express',
                            subtitle:
                                'Validation en temps réel et mode hors-ligne synchronisé.',
                          ),
                          const SizedBox(height: 18),
                          _buildFeatureBullet(
                            icon: Icons.query_stats_rounded,
                            title: 'Gestion & Tableaux de bord',
                            subtitle:
                                'Statistiques d\'affluence et file d\'attente automatisée.',
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_user_rounded,
                                color: Color(0xFF10B981), size: 18),
                            SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                'Accès réservé et sécurisé aux membres du campus',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFeatureBullet({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6D62FE)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6D62FE), Color(0xFF865DF7)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_add_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              const Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EVENT PASS',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Inscription & Nouveau Pass',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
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
}
