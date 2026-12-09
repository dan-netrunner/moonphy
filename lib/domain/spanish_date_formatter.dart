import 'lunar_calculator.dart';

/// Deterministic multi-language date formatting helpers for Fase Lunar
/// (`es`, `en`, `pt`, `fr`), preserving Spanish defaults for compatibility.
class SpanishDateFormatter {
  const SpanishDateFormatter._();

  static const Map<String, List<String>> _monthsFull = {
    'es': [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ],
    'en': [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ],
    'pt': [
      'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
      'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
    ],
    'fr': [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ],
  };

  static const Map<String, List<String>> _monthsShort = {
    'es': [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
    ],
    'en': [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ],
    'pt': [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
    ],
    'fr': [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc',
    ],
  };

  static const Map<String, List<String>> _weekdaysFull = {
    'es': [
      'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo',
    ],
    'en': [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
    ],
    'pt': [
      'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo',
    ],
    'fr': [
      'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche',
    ],
  };

  static const Map<String, List<String>> _weekdayHeadersMap = {
    'es': ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'],
    'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'pt': ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'],
    'fr': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
  };

  static const List<String> weekdayHeaders = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  static String _lang(String code) =>
      _monthsFull.containsKey(code) ? code : 'en';

  static List<String> weekdayHeadersFor(String languageCode) =>
      _weekdayHeadersMap[_lang(languageCode)]!;

  /// Formats a date relative to [today] for the Daily Hero subtitle.
  static String heroSubtitle(
    DateTime date,
    DateTime today, {
    String languageCode = 'es',
  }) {
    final lang = _lang(languageCode);
    final target = LunarCalculator.normalizeDate(date);
    final ref = LunarCalculator.normalizeDate(today);
    final diffDays = target.difference(ref).inDays;

    final String prefix;
    if (diffDays == 0) {
      prefix = switch (lang) {
        'es' => 'Hoy',
        'pt' => 'Hoje',
        'fr' => 'Aujourd’hui',
        _ => 'Today',
      };
    } else if (diffDays == -1) {
      prefix = switch (lang) {
        'es' => 'Ayer',
        'pt' => 'Ontem',
        'fr' => 'Hier',
        _ => 'Yesterday',
      };
    } else if (diffDays == 1) {
      prefix = switch (lang) {
        'es' => 'Mañana',
        'pt' => 'Amanhã',
        'fr' => 'Demain',
        _ => 'Tomorrow',
      };
    } else {
      prefix = _weekdaysFull[lang]![target.weekday - 1];
    }

    final monthName = _monthsFull[lang]![target.month - 1];
    return switch (lang) {
      'en' => '$prefix, $monthName ${target.day}, ${target.year}',
      'fr' => '$prefix, ${target.day} $monthName ${target.year}',
      _ => '$prefix, ${target.day} de $monthName de ${target.year}',
    };
  }

  /// Compact date label for the 5-day strip (e.g. "10 Dic" or "Hoy" / "Today").
  static String stripLabel(
    DateTime date,
    DateTime today, {
    String languageCode = 'es',
  }) {
    final lang = _lang(languageCode);
    final target = LunarCalculator.normalizeDate(date);
    final ref = LunarCalculator.normalizeDate(today);
    if (target == ref) {
      return switch (lang) {
        'es' => 'Hoy',
        'pt' => 'Hoje',
        'fr' => 'Auj.',
        _ => 'Today',
      };
    }
    return shortDayMonth(target, languageCode: lang);
  }

  /// Short day + month label (e.g. "8 Dic" / "Dec 8").
  static String shortDayMonth(DateTime date, {String languageCode = 'es'}) {
    final lang = _lang(languageCode);
    final m = _monthsShort[lang]![date.month - 1];
    return lang == 'en' ? '$m ${date.day}' : '${date.day} $m';
  }

  /// Capitalized month + year header (e.g. "Diciembre 2026" / "December 2026").
  static String monthYear(
    int year,
    int month, {
    String languageCode = 'es',
  }) {
    final lang = _lang(languageCode);
    final name = _monthsFull[lang]![month - 1];
    final capitalized = '${name[0].toUpperCase()}${name.substring(1)}';
    return '$capitalized $year';
  }
}
