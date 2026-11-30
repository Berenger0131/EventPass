import 'package:flutter/material.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  final String password;

  const PasswordStrengthIndicator({
    super.key,
    required this.password,
  });

  bool get hasMinLength => password.length >= 8;
  bool get hasUppercase => RegExp(r'[A-Z]').hasMatch(password);
  bool get hasLowercase => RegExp(r'[a-z]').hasMatch(password);
  bool get hasDigit => RegExp(r'[0-9]').hasMatch(password);

  int get score {
    int s = 0;
    if (hasMinLength) s++;
    if (hasUppercase) s++;
    if (hasLowercase) s++;
    if (hasDigit) s++;
    return s;
  }

  Color _getColor(BuildContext context) {
    if (password.isEmpty) return Colors.grey.shade300;
    switch (score) {
      case 1:
      case 2:
        return const Color(0xFFEF4444); // Rouge / Faible
      case 3:
        return const Color(0xFFF59E0B); // Ambre / Moyen
      case 4:
        return const Color(0xFF10B981); // Vert / Robuste
      default:
        return Colors.grey.shade300;
    }
  }

  String get _label {
    if (password.isEmpty) return 'Entrez un mot de passe';
    switch (score) {
      case 1:
      case 2:
        return 'Robustesse : Faible';
      case 3:
        return 'Robustesse : Moyenne';
      case 4:
        return 'Robustesse : Forte & Sécurisée';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) {
      return const SizedBox.shrink();
    }

    final color = _getColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            Text(
              '$score/4 critères',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(4, (index) {
            final active = index < score;
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  color: active ? color : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _RuleChip(label: '8+ car.', valid: hasMinLength),
            _RuleChip(label: 'Majuscule', valid: hasUppercase),
            _RuleChip(label: 'Minuscule', valid: hasLowercase),
            _RuleChip(label: 'Chiffre', valid: hasDigit),
          ],
        ),
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  final String label;
  final bool valid;

  const _RuleChip({required this.label, required this.valid});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          valid ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 13,
          color: valid ? const Color(0xFF10B981) : Colors.grey.shade400,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: valid ? FontWeight.w600 : FontWeight.normal,
            color: valid ? const Color(0xFF0F766E) : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
