import 'package:intl/intl.dart';

/// Centralized, resilient date formatting for EventPass.
/// Guarantees that date formatting never throws a runtime exception
/// (e.g. LocaleDataException on web or desktop).
class AppDateFormatter {
  AppDateFormatter._();

  static const List<String> _monthsFr = [
    '',
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.'
  ];

  static const List<String> _monthsFrFull = [
    '',
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre'
  ];

  static const List<String> _daysFr = [
    '',
    'lun.',
    'mar.',
    'mer.',
    'jeu.',
    'ven.',
    'sam.',
    'dim.'
  ];

  static const List<String> _daysFrFull = [
    '',
    'lundi',
    'mardi',
    'mercredi',
    'jeudi',
    'vendredi',
    'samedi',
    'dimanche'
  ];

  /// Short format: e.g. "jeu. 26 nov. • 18:53"
  static String formatShort(DateTime date) {
    try {
      return DateFormat('EEE d MMM • HH:mm', 'fr_FR').format(date);
    } catch (_) {
      try {
        final dayName = _daysFr[date.weekday];
        final monthName = _monthsFr[date.month];
        final hour = date.hour.toString().padLeft(2, '0');
        final minute = date.minute.toString().padLeft(2, '0');
        return '$dayName ${date.day} $monthName • $hour:$minute';
      } catch (_) {
        return '${date.day}/${date.month} • ${date.hour}h${date.minute.toString().padLeft(2, '0')}';
      }
    }
  }

  /// Long format: e.g. "jeudi 26 novembre 2026 • 18:53"
  static String formatLong(DateTime date) {
    try {
      return DateFormat('EEEE d MMMM yyyy • HH:mm', 'fr_FR').format(date);
    } catch (_) {
      try {
        final dayName = _daysFrFull[date.weekday];
        final monthName = _monthsFrFull[date.month];
        final hour = date.hour.toString().padLeft(2, '0');
        final minute = date.minute.toString().padLeft(2, '0');
        return '$dayName ${date.day} $monthName ${date.year} • $hour:$minute';
      } catch (_) {
        return '${date.day}/${date.month}/${date.year} • ${date.hour}h${date.minute.toString().padLeft(2, '0')}';
      }
    }
  }

  /// Form format: e.g. "jeu. 26 nov. 2026 à 18:53"
  static String formatDateTime(DateTime date) {
    try {
      return DateFormat('EEE d MMM yyyy à HH:mm', 'fr_FR').format(date);
    } catch (_) {
      try {
        final dayName = _daysFr[date.weekday];
        final monthName = _monthsFr[date.month];
        final hour = date.hour.toString().padLeft(2, '0');
        final minute = date.minute.toString().padLeft(2, '0');
        return '$dayName ${date.day} $monthName ${date.year} à $hour:$minute';
      } catch (_) {
        return '${date.day}/${date.month}/${date.year} à ${date.hour}h${date.minute.toString().padLeft(2, '0')}';
      }
    }
  }

  /// Timestamp format: e.g. "26/11 18:53:15"
  static String formatTimestamp(DateTime date) {
    try {
      return DateFormat('dd/MM HH:mm:ss').format(date);
    } catch (_) {
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final hour = date.hour.toString().padLeft(2, '0');
      final min = date.minute.toString().padLeft(2, '0');
      final sec = date.second.toString().padLeft(2, '0');
      return '$day/$month $hour:$min:$sec';
    }
  }
}
