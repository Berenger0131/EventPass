import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/entities/event_entity.dart';
import '../../../auth/presentation/widgets/phone_input_field.dart';

class PaymentMethodOption {
  final String id;
  final String name;
  final String category;
  final String? badge;
  final String description;
  final IconData icon;
  final Color brandColor;
  final bool requiresPhone;
  final bool requiresCard;

  const PaymentMethodOption({
    required this.id,
    required this.name,
    required this.category,
    this.badge,
    required this.description,
    required this.icon,
    required this.brandColor,
    this.requiresPhone = false,
    this.requiresCard = false,
  });
}

const List<PaymentMethodOption> availablePaymentMethods = [
  PaymentMethodOption(
    id: 'wave',
    name: 'Wave',
    category: 'Mobile Money',
    badge: '⭐ 0% Frais',
    description: 'Paiement direct instantané via l\'application Wave',
    icon: Icons.waves_rounded,
    brandColor: Color(0xFF1BA5E1),
    requiresPhone: true,
  ),
  PaymentMethodOption(
    id: 'orange_money',
    name: 'Orange Money',
    category: 'Mobile Money',
    badge: 'Populaire',
    description: 'Validation USSD sécurisée sur votre mobile',
    icon: Icons.phone_android_rounded,
    brandColor: Color(0xFFFF7900),
    requiresPhone: true,
  ),
  PaymentMethodOption(
    id: 'mtn_momo',
    name: 'MTN MoMo',
    category: 'Mobile Money',
    badge: 'Instantané',
    description: 'Paiement direct MTN Mobile Money',
    icon: Icons.payments_rounded,
    brandColor: Color(0xFFEAB308),
    requiresPhone: true,
  ),
  PaymentMethodOption(
    id: 'moov_money',
    name: 'Moov Money',
    category: 'Mobile Money',
    description: 'Paiement Flooz / Moov Money sécurisé',
    icon: Icons.account_balance_wallet_rounded,
    brandColor: Color(0xFF0284C7),
    requiresPhone: true,
  ),
  PaymentMethodOption(
    id: 'card',
    name: 'Carte Bancaire',
    category: 'Cartes & Banques',
    badge: 'Visa / MC',
    description: 'Débit ou crédit Visa, Mastercard & CB',
    icon: Icons.credit_card_rounded,
    brandColor: Color(0xFF4F46E5),
    requiresCard: true,
  ),
  PaymentMethodOption(
    id: 'gim_uemoa',
    name: 'Carte GIM-UEMOA',
    category: 'Cartes & Banques',
    badge: 'Régional',
    description: 'Réseau interbancaire ouest-africain (8 pays)',
    icon: Icons.public_rounded,
    brandColor: Color(0xFF0D9488),
    requiresCard: true,
  ),
  PaymentMethodOption(
    id: 'apple_pay',
    name: 'Apple Pay',
    category: 'Wallets',
    badge: '1-Click',
    description: 'Paiement biométrique Touch ID / Face ID',
    icon: Icons.apple_rounded,
    brandColor: Color(0xFF1E293B),
  ),
  PaymentMethodOption(
    id: 'google_pay',
    name: 'Google Pay',
    category: 'Wallets',
    badge: 'Express',
    description: 'Règlement rapide sécurisé par Google',
    icon: Icons.g_mobiledata_rounded,
    brandColor: Color(0xFF2563EB),
  ),
  PaymentMethodOption(
    id: 'campus_desk',
    name: 'Guichet Campus',
    category: 'Sur place',
    badge: 'Sans carte',
    description: 'Réservation immédiate, règlement au bureau étudiant',
    icon: Icons.storefront_rounded,
    brandColor: Color(0xFF059669),
  ),
  PaymentMethodOption(
    id: 'bank',
    name: 'Virement bancaire',
    category: 'Cartes & Banques',
    description: 'Virement direct sur le compte universitaire',
    icon: Icons.account_balance_rounded,
    brandColor: Color(0xFF334155),
  ),
];

class PaymentOptionsModal extends StatefulWidget {
  final EventEntity event;
  final String? initialPhone;
  final void Function(String methodId, String reference) onConfirmed;

  const PaymentOptionsModal({
    super.key,
    required this.event,
    this.initialPhone,
    required this.onConfirmed,
  });

  static Future<void> show(
    BuildContext context, {
    required EventEntity event,
    String? initialPhone,
    required void Function(String methodId, String reference) onConfirmed,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PaymentOptionsModal(
        event: event,
        initialPhone: initialPhone,
        onConfirmed: onConfirmed,
      ),
    );
  }

  @override
  State<PaymentOptionsModal> createState() => _PaymentOptionsModalState();
}

class _PaymentOptionsModalState extends State<PaymentOptionsModal> {
  String _selectedMethodId = 'wave';
  String _selectedCategory = 'Tous';

  late final TextEditingController _phoneController;
  late final TextEditingController _cardNumberController;
  late final TextEditingController _cardExpiryController;
  late final TextEditingController _cardCvvController;
  late final TextEditingController _cardHolderController;

  CountryDialCode _selectedCountry = supportedCountries.first;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.initialPhone ?? '');
    _cardNumberController = TextEditingController();
    _cardExpiryController = TextEditingController();
    _cardCvvController = TextEditingController();
    _cardHolderController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  PaymentMethodOption get _currentMethod => availablePaymentMethods.firstWhere(
        (m) => m.id == _selectedMethodId,
        orElse: () => availablePaymentMethods.first,
      );

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final method = _currentMethod;
    String reference = '';

    if (method.requiresPhone) {
      final raw = _phoneController.text.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
      reference = '${_selectedCountry.dialCode}$raw';
    } else if (method.requiresCard) {
      final num = _cardNumberController.text.replaceAll(' ', '');
      final last4 = num.length >= 4 ? num.substring(num.length - 4) : num;
      reference = 'CARD-****-$last4';
    } else if (method.id == 'apple_pay') {
      reference = 'APAY-${DateTime.now().millisecondsSinceEpoch}';
    } else if (method.id == 'google_pay') {
      reference = 'GPAY-${DateTime.now().millisecondsSinceEpoch}';
    } else if (method.id == 'campus_desk') {
      reference = 'CAMPUS-DESK-PENDING';
    } else {
      reference = 'BANK-${DateTime.now().millisecondsSinceEpoch}';
    }

    Navigator.pop(context);
    widget.onConfirmed(method.id, reference);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ['Tous', 'Mobile Money', 'Cartes & Banques', 'Wallets', 'Sur place'];

    final filteredMethods = availablePaymentMethods.where((m) {
      if (_selectedCategory == 'Tous') return true;
      return m.category == _selectedCategory;
    }).toList();

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x330F172A),
                blurRadius: 32,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 44,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Header with Title & Price Badge
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6D62FE).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            color: Color(0xFF6D62FE),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Moyens de paiement',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Text(
                                widget.event.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6D62FE),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6D62FE).withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            widget.event.formattedPrice,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category Filter Chips
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, idx) {
                        final cat = categories[idx];
                        final isSel = _selectedCategory == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSel,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedCategory = cat);
                            }
                          },
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                            color: isSel ? Colors.white : const Color(0xFF475569),
                          ),
                          selectedColor: const Color(0xFF6D62FE),
                          backgroundColor: const Color(0xFFF1F5F9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSel ? const Color(0xFF6D62FE) : const Color(0xFFE2E8F0),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Main Scrollable Area
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Payment Methods List
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filteredMethods.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final option = filteredMethods[index];
                              final isSelected = option.id == _selectedMethodId;

                              return InkWell(
                                onTap: () => setState(() => _selectedMethodId = option.id),
                                borderRadius: BorderRadius.circular(16),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? option.brandColor.withValues(alpha: 0.07)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? option.brandColor
                                          : const Color(0xFFE2E8F0),
                                      width: isSelected ? 1.8 : 1,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: option.brandColor.withValues(alpha: 0.12),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    children: [
                                      // Brand Icon
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: option.brandColor.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          option.icon,
                                          color: option.brandColor,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),

                                      // Details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  option.name,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                    color: isSelected
                                                        ? const Color(0xFF1E293B)
                                                        : const Color(0xFF334155),
                                                  ),
                                                ),
                                                if (option.badge != null) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: option.brandColor.withValues(alpha: 0.15),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      option.badge!,
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w700,
                                                        color: option.brandColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              option.description,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF64748B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Radio Indicator
                                      Icon(
                                        isSelected
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.radio_button_off_rounded,
                                        color: isSelected
                                            ? option.brandColor
                                            : const Color(0xFFCBD5E1),
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),

                          // Dynamic Contextual Inputs
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: _buildContextualInput(),
                          ),
                          const SizedBox(height: 12),

                          // Trust Guarantee Banner
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.verified_user_rounded,
                                  color: Color(0xFF10B981),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Paiement sécurisé crypté SSL 256-bit • 0 frais cachés • Billet généré instantanément',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Pay Confirmation Button
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _currentMethod.brandColor == const Color(0xFF1E293B)
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFF6D62FE),
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 2,
                            ),
                            onPressed: _submit,
                            icon: const Icon(Icons.lock_rounded, size: 18),
                            label: Text(
                              _currentMethod.id == 'campus_desk'
                                  ? 'Confirmer la réservation au guichet'
                                  : 'Payer ${widget.event.formattedPrice} via ${_currentMethod.name}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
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

  Widget _buildContextualInput() {
    final method = _currentMethod;

    if (method.requiresPhone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone_android_rounded, size: 16, color: method.brandColor),
              const SizedBox(width: 6),
              Text(
                'Numéro de compte ${method.name}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PhoneInputField(
            controller: _phoneController,
            selectedCountry: _selectedCountry,
            onCountryChanged: (c) => setState(() => _selectedCountry = c),
            hintText: 'Numéro ${method.name}',
          ),
          const SizedBox(height: 6),
          Text(
            'Une confirmation de débit de ${widget.event.formattedPrice} vous sera demandée sur votre mobile.',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
        ],
      );
    }

    if (method.requiresCard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.credit_card_rounded, size: 16, color: method.brandColor),
              const SizedBox(width: 6),
              Text(
                'Coordonnées de la carte (${method.name})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Card Number
          TextFormField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
            decoration: InputDecoration(
              labelText: 'Numéro de carte (16 chiffres)',
              hintText: '4000 1234 5678 9010',
              prefixIcon: const Icon(Icons.payment_rounded, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
            ),
            validator: (v) {
              if (v == null || v.trim().length < 16) {
                return 'Numéro de carte invalide (16 chiffres requis)';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cardExpiryController,
                  keyboardType: TextInputType.datetime,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(5),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Exp (MM/AA)',
                    hintText: '12/28',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 4) ? 'Invalide' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _cardCvvController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: InputDecoration(
                    labelText: 'CVV',
                    hintText: '123',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 3) ? 'Invalide' : null,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (method.id == 'apple_pay' || method.id == 'google_pay') {
      return Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: method.brandColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(method.icon, color: method.brandColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Validation avec ${method.name}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Cliquez sur le bouton ci-dessous pour lancer l\'authentification biométrique sécurisée.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (method.id == 'campus_desk') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded, size: 16, color: method.brandColor),
              const SizedBox(width: 6),
              const Text(
                'Règlement au Guichet Étudiant',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Votre place sera bloquée et votre billet généré avec la mention « En attente de règlement ». Présentez-vous au stand associatif ou à l\'accueil avant le début de l\'événement pour régler en espèces ou par carte.',
            style: TextStyle(fontSize: 11, color: Color(0xFF475569), height: 1.4),
          ),
        ],
      );
    }

    // Default: Virement bancaire
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.account_balance_rounded, size: 16, color: method.brandColor),
            const SizedBox(width: 6),
            const Text(
              'Coordonnées bancaires pour virement',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('IBAN : BF84 0001 2345 6789 0123 4567 89',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              const Text('Banque : Banque Atlantique Campus', style: TextStyle(fontSize: 11)),
              const SizedBox(height: 2),
              Text('Référence obligatoire : EP-${widget.event.id.substring(0, 6).toUpperCase()}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF6D62FE), fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}
