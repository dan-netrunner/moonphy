import 'package:flutter/widgets.dart';

import '../domain/lunar_phase_type.dart';

/// Multi-language UI localization automatically matching the user's device or
/// browser locale (`es`, `en`, `pt`, `fr`).
class AppStrings {
  const AppStrings._(this.languageCode);

  final String languageCode;

  static AppStrings of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return forLocale(locale);
  }

  static AppStrings forLocale(Locale? locale) {
    final code = locale?.languageCode.toLowerCase() ?? 'en';
    return switch (code) {
      'es' || 'en' || 'pt' || 'fr' => AppStrings._(code),
      _ => const AppStrings._('en'),
    };
  }

  static AppStrings forLanguageCode(String code) {
    final normalized = code.toLowerCase();
    return switch (normalized) {
      'es' || 'en' || 'pt' || 'fr' => AppStrings._(normalized),
      _ => const AppStrings._('en'),
    };
  }

  String _pick({
    required String es,
    required String en,
    required String pt,
    required String fr,
  }) {
    return switch (languageCode) {
      'es' => es,
      'pt' => pt,
      'fr' => fr,
      _ => en,
    };
  }

  String get appTitle => 'Moonphy';

  String get navToday => _pick(
    es: 'Hoy',
    en: 'Today',
    pt: 'Hoje',
    fr: 'Aujourd’hui',
  );

  String get navHome => _pick(
    es: 'Inicio',
    en: 'Home',
    pt: 'Início',
    fr: 'Accueil',
  );

  String get navMonthlyCalendar => _pick(
    es: 'Calendario Mensual',
    en: 'Monthly Calendar',
    pt: 'Calendário Mensal',
    fr: 'Calendrier Mensuel',
  );

  String get navCalendarShort => _pick(
    es: 'Calendario',
    en: 'Calendar',
    pt: 'Calendário',
    fr: 'Calendrier',
  );

  String get navAbout => _pick(
    es: 'Acerca',
    en: 'About',
    pt: 'Sobre',
    fr: 'À propos',
  );

  String get themeSystem => _pick(
    es: 'Sistema',
    en: 'System',
    pt: 'Sistema',
    fr: 'Système',
  );

  String get themeLight => _pick(
    es: 'Claro',
    en: 'Light',
    pt: 'Claro',
    fr: 'Clair',
  );

  String get themeDark => _pick(
    es: 'Oscuro',
    en: 'Dark',
    pt: 'Escuro',
    fr: 'Sombre',
  );

  String get appearanceTitle => _pick(
    es: 'Apariencia',
    en: 'Appearance',
    pt: 'Aparência',
    fr: 'Apparence',
  );

  String get appearanceSubtitle => _pick(
    es: 'Elige el tema visual o sigue automáticamente la configuración de tu equipo.',
    en: 'Choose a visual theme or follow your device preference automatically.',
    pt: 'Escolha o tema visual ou siga automaticamente a configuração do dispositivo.',
    fr: 'Choisissez un thème ou suivez automatiquement les réglages de votre appareil.',
  );

  String get themeSystemDefault => _pick(
    es: 'Sistema (Por defecto)',
    en: 'System (Default)',
    pt: 'Sistema (Padrão)',
    fr: 'Système (Par défaut)',
  );

  String get themeSystemDesc => _pick(
    es: 'Se adapta automáticamente al tema del dispositivo',
    en: 'Automatically matches your device color scheme',
    pt: 'Adapta-se automaticamente ao tema do dispositivo',
    fr: 'S’adapte automatiquement au thème de l’appareil',
  );

  String get themeLightTitle => _pick(
    es: 'Tema Claro',
    en: 'Light Theme',
    pt: 'Tema Claro',
    fr: 'Thème Clair',
  );

  String get themeLightDesc => _pick(
    es: 'Lavanda luminoso de observatorio diurno',
    en: 'Luminous lavender daylight observatory',
    pt: 'Lavanda luminosa de observatório diurno',
    fr: 'Lavande lumineuse d’observatoire diurne',
  );

  String get themeDarkTitle => _pick(
    es: 'Tema Oscuro (Neón)',
    en: 'Dark Theme (Neon)',
    pt: 'Tema Escuro (Neón)',
    fr: 'Thème Sombre (Néon)',
  );

  String get themeDarkDesc => _pick(
    es: 'Índigo espacial con acentos neón cyberpunk',
    en: 'Deep space indigo with cyberpunk neon accents',
    pt: 'Índigo espacial com toques néon cyberpunk',
    fr: 'Indigo spatial aux accents néon cyberpunk',
  );

  String changeThemeTooltip(String activeLabel) => _pick(
    es: 'Cambiar tema ($activeLabel)',
    en: 'Switch theme ($activeLabel)',
    pt: 'Alterar tema ($activeLabel)',
    fr: 'Changer le thème ($activeLabel)',
  );

  // Main Hero CTA ("Ver mi futuro" replacing "Explorar Fase")
  String get seeMyFutureCta => _pick(
    es: 'Ver mi futuro',
    en: 'See my future',
    pt: 'Ver meu futuro',
    fr: 'Voir mon avenir',
  );

  String get prevDayTooltip => _pick(
    es: 'Día anterior',
    en: 'Previous day',
    pt: 'Dia anterior',
    fr: 'Jour précédent',
  );

  String get nextDayTooltip => _pick(
    es: 'Día siguiente',
    en: 'Next day',
    pt: 'Próximo dia',
    fr: 'Jour suivant',
  );

  String get prevMonthTooltip => _pick(
    es: 'Mes anterior',
    en: 'Previous month',
    pt: 'Mês anterior',
    fr: 'Mois précédent',
  );

  String get nextMonthTooltip => _pick(
    es: 'Mes siguiente',
    en: 'Next month',
    pt: 'Próximo mês',
    fr: 'Mois suivant',
  );

  // Telemetry Labels (Right column of Cyberpunk Neon layout)
  String get visibilityLabel => _pick(
    es: 'Visibilidad',
    en: 'Visibility',
    pt: 'Visibilidade',
    fr: 'Visibilité',
  );

  String get orbitalAgeLabel => _pick(
    es: 'Tiempo orbital',
    en: 'Orbital age',
    pt: 'Tempo orbital',
    fr: 'Âge orbital',
  );

  String get currentPhaseLabel => _pick(
    es: 'Fase actual',
    en: 'Current phase',
    pt: 'Fase atual',
    fr: 'Phase actuelle',
  );

  String illuminationValue(int percent) => _pick(
    es: 'Iluminación $percent%',
    en: 'Illumination $percent%',
    pt: 'Iluminação $percent%',
    fr: 'Illumination $percent%',
  );

  String lunarAgeValue(double ageDays) => _pick(
    es: 'Edad lunar ${ageDays.toStringAsFixed(1)} días',
    en: 'Lunar age ${ageDays.toStringAsFixed(1)} days',
    pt: 'Idade lunar ${ageDays.toStringAsFixed(1)} dias',
    fr: 'Âge lunaire ${ageDays.toStringAsFixed(1)} jours',
  );

  String cycleValue(bool isWaxing) {
    if (isWaxing) {
      return _pick(
        es: 'Ciclo Creciente',
        en: 'Waxing Cycle',
        pt: 'Ciclo Crescente',
        fr: 'Cycle Croissant',
      );
    }
    return _pick(
      es: 'Ciclo Menguante',
      en: 'Waning Cycle',
      pt: 'Ciclo Minguante',
      fr: 'Cycle Décroissant',
    );
  }

  String principalMilestoneBadge(String localTime) => _pick(
    es: 'Fase principal • $localTime',
    en: 'Principal phase • $localTime',
    pt: 'Fase principal • $localTime',
    fr: 'Phase principale • $localTime',
  );

  // Monthly Calendar Strings
  String daysCountBadge(int count) => _pick(
    es: '($count días)',
    en: '($count days)',
    pt: '($count dias)',
    fr: '($count jours)',
  );

  String get currentMonthBadge => _pick(
    es: 'Mes actual',
    en: 'Current month',
    pt: 'Mês atual',
    fr: 'Mois actuel',
  );

  String get backToCurrentMonth => _pick(
    es: 'Volver al mes actual',
    en: 'Back to current month',
    pt: 'Voltar ao mês atual',
    fr: 'Retour au mois actuel',
  );

  String get selectDayHint => _pick(
    es: 'Selecciona un día para ver su detalle lunar',
    en: 'Select a day to inspect its lunar detail',
    pt: 'Selecione um dia para ver seu detalhe lunar',
    fr: 'Sélectionnez un jour pour voir son détail lunaire',
  );

  String get selectedDayLabel => _pick(
    es: 'Día seleccionado',
    en: 'Selected day',
    pt: 'Dia selecionado',
    fr: 'Jour sélectionné',
  );

  String get viewInDailyCta => _pick(
    es: 'Ver en vista diaria',
    en: 'View in daily stage',
    pt: 'Ver na vista diária',
    fr: 'Voir en vue quotidienne',
  );

  String illuminationShort(int percent) => _pick(
    es: '$percent% iluminación',
    en: '$percent% illumination',
    pt: '$percent% iluminação',
    fr: '$percent% d’illumination',
  );

  String ageCompact(double ageDays) => _pick(
    es: 'Edad ${ageDays.toStringAsFixed(1)} d',
    en: 'Age ${ageDays.toStringAsFixed(1)} d',
    pt: 'Idade ${ageDays.toStringAsFixed(1)} d',
    fr: 'Âge ${ageDays.toStringAsFixed(1)} j',
  );

  // Localized Lunar Phase Names & Editorial Descriptions
  String phaseName(LunarPhaseType phase) {
    return switch (phase) {
      LunarPhaseType.newMoon => _pick(
        es: 'Luna Nueva',
        en: 'New Moon',
        pt: 'Lua Nova',
        fr: 'Nouvelle Lune',
      ),
      LunarPhaseType.waxingCrescent => _pick(
        es: 'Luna Creciente',
        en: 'Waxing Crescent',
        pt: 'Lua Crescente',
        fr: 'Premier Croissant',
      ),
      LunarPhaseType.firstQuarter => _pick(
        es: 'Cuarto Creciente',
        en: 'First Quarter',
        pt: 'Quarto Crescente',
        fr: 'Premier Quartier',
      ),
      LunarPhaseType.waxingGibbous => _pick(
        es: 'Luna Gibosa Creciente',
        en: 'Waxing Gibbous',
        pt: 'Lua Gibosa Crescente',
        fr: 'Lune Gibbeuse Croissante',
      ),
      LunarPhaseType.fullMoon => _pick(
        es: 'Luna Llena',
        en: 'Full Moon',
        pt: 'Lua Cheia',
        fr: 'Pleine Lune',
      ),
      LunarPhaseType.waningGibbous => _pick(
        es: 'Luna Menguante Gibosa',
        en: 'Waning Gibbous',
        pt: 'Lua Gibosa Minguante',
        fr: 'Lune Gibbeuse Décroissante',
      ),
      LunarPhaseType.lastQuarter => _pick(
        es: 'Cuarto Menguante',
        en: 'Last Quarter',
        pt: 'Quarto Minguante',
        fr: 'Dernier Quartier',
      ),
      LunarPhaseType.waningCrescent => _pick(
        es: 'Luna Menguante',
        en: 'Waning Crescent',
        pt: 'Lua Minguante',
        fr: 'Dernier Croissant',
      ),
    };
  }

  String phaseDescription(LunarPhaseType phase) {
    return switch (phase) {
      LunarPhaseType.newMoon => _pick(
        es: 'La Luna se alinea en silencio entre la Tierra y el Sol, iniciando un nuevo ciclo orbital en la penumbra.',
        en: 'The Moon aligns silently between Earth and Sun, opening a new orbital cycle in soft starlight.',
        pt: 'A Lua alinha-se em silêncio entre a Terra e o Sol, iniciando um novo ciclo orbital na penumbra.',
        fr: 'La Lune s’aligne en silence entre la Terre et le Soleil, ouvrant un nouveau cycle orbital.',
      ),
      LunarPhaseType.waxingCrescent => _pick(
        es: 'Un delicado arco luminoso despierta sobre el limbo derecho mientras la luz solar comienza su ascenso.',
        en: 'A slender arc of sunlight awakens along the right limb as lunar illumination begins to rise.',
        pt: 'Um delicado arco luminoso desperta no limbo direito enquanto a luz solar inicia sua ascensão.',
        fr: 'Un fin croissant de lumière s’éveille sur le bord droit tandis que l’éclat lunaire grandit.',
      ),
      LunarPhaseType.firstQuarter => _pick(
        es: 'La mitad derecha brilla con precisión geométrica, delineando cráteres nítidos a lo largo del terminador.',
        en: 'The right hemisphere shines in crisp balance, carving dramatic craters along the lunar terminator.',
        pt: 'A metade direita brilha em equilíbrio preciso, revelando crateras nítidas ao longo do terminador.',
        fr: 'La moitié droite rayonne avec précision, sculptant les cratères le long du terminateur lunaire.',
      ),
      LunarPhaseType.waxingGibbous => _pick(
        es: 'La luminosidad se expande casi por completo, inundando mares basálticos y tierras altas camino a la plenitud.',
        en: 'Sunlight sweeps across the lunar highlands and dark maria as the Moon nears full brilliance.',
        pt: 'A luminosidade expande-se sobre mares e planaltos lunares a caminho da plenitude.',
        fr: 'La lumière inonde les mers et plateaux lunaires alors que l’astre approche de sa plénitude.',
      ),
      LunarPhaseType.fullMoon => _pick(
        es: 'El Sol ilumina toda la cara visible de la Luna, desplegando su esplendor completo durante la noche.',
        en: 'The Sun illuminates the entire near side of the Moon, casting its full silver radiance through the night.',
        pt: 'O Sol ilumina totalmente a face visível da Lua, revelando seu esplendor completo durante a noite.',
        fr: 'Le Soleil illumine toute la face visible de la Lune, déployant son éclat complet dans la nuit.',
      ),
      LunarPhaseType.waningGibbous => _pick(
        es: 'La Luna desciende con serenidad y precisión orbital, revelando sus mares y cráteres a lo largo del terminador nocturno.',
        en: 'The Moon wanes with serene orbital precision, revealing its maria and craters along the night terminator.',
        pt: 'A Lua declina com serenidade e precisão orbital, revelando seus mares e crateras ao longo do terminador noturno.',
        fr: 'La Lune décroît avec sérénité et précision orbitale, révélant mers et cratères le long du terminateur.',
      ),
      LunarPhaseType.lastQuarter => _pick(
        es: 'La mitad izquierda permanece encendida con calma nocturna mientras el ciclo lunar se acerca a su cierre.',
        en: 'The left hemisphere glows in quiet balance as the synodic cycle approaches its final quarter.',
        pt: 'A metade esquerda permanece iluminada com serenidade enquanto o ciclo lunar aproxima-se do fim.',
        fr: 'La moitié gauche reste éclairée avec calme tandis que le cycle lunaire approche de sa fin.',
      ),
      LunarPhaseType.waningCrescent => _pick(
        es: 'Un último destello plateado en el borde izquierdo anuncia el retorno silencioso hacia la próxima Luna Nueva.',
        en: 'A final silver crescent along the left limb heralds the quiet return toward the next New Moon.',
        pt: 'Um último lampejo prateado na borda esquerda anuncia o retorno silencioso à próxima Lua Nova.',
        fr: 'Un ultime éclat argenté sur le bord gauche annonce le retour silencieux vers la Nouvelle Lune.',
      ),
    };
  }

  // Tarot Future Reading Dialog Strings
  String get tarotDialogSubtitle => _pick(
    es: 'ORÁCULO LUNAR • TAROT',
    en: 'LUNAR ORACLE • TAROT',
    pt: 'ORÁCULO LUNAR • TARÔ',
    fr: 'ORACLE LUNAIRE • TAROT',
  );

  String get tarotLoadingMessage => _pick(
    es: 'Consultando los arcanos...',
    en: 'Consulting the arcana...',
    pt: 'Consultando os arcanos...',
    fr: 'Consultation des arcanes...',
  );

  String get tarotErrorMessage => _pick(
    es: 'No fue posible conectar con el oráculo en este momento. Inténtalo de nuevo.',
    en: 'Could not reach the oracle right now. Please try again.',
    pt: 'Não foi possível conectar ao oráculo agora. Tente novamente.',
    fr: 'Impossible de contacter l’oracle pour le moment. Réessayez.',
  );

  String get tarotUprightBadge => _pick(
    es: 'Posición derecha',
    en: 'Upright',
    pt: 'Posição normal',
    fr: 'À l’endroit',
  );

  String get tarotReversedBadge => _pick(
    es: 'Posición invertida',
    en: 'Reversed',
    pt: 'Invertida',
    fr: 'Renversée',
  );

  String get tarotMajorArcana => _pick(
    es: 'Arcano Mayor',
    en: 'Major Arcana',
    pt: 'Arcano Maior',
    fr: 'Arcane Majeur',
  );

  String get tarotMinorArcana => _pick(
    es: 'Arcano Menor',
    en: 'Minor Arcana',
    pt: 'Arcano Menor',
    fr: 'Arcane Mineur',
  );

  String get tarotMeaningHeading => _pick(
    es: 'Significado de tu lectura',
    en: 'Reading meaning',
    pt: 'Significado da leitura',
    fr: 'Signification du tirage',
  );

  String get tarotAlternateMeaningHeading => _pick(
    es: 'Energía opuesta',
    en: 'Opposite energy',
    pt: 'Energia oposta',
    fr: 'Énergie opposée',
  );

  String get tarotDescriptionHeading => _pick(
    es: 'Descripción e iconografía',
    en: 'Card description & imagery',
    pt: 'Descrição e simbolismo',
    fr: 'Description et symbolisme',
  );

  String get tarotDrawAnother => _pick(
    es: 'Sacar otra carta',
    en: 'Draw another card',
    pt: 'Tirar outra carta',
    fr: 'Tirer une autre carte',
  );

  String get tarotDailyResetNote => _pick(
    es: 'Tu carta del día • Se renueva a las 00:00',
    en: 'Your daily card • Resets at 00:00',
    pt: 'Sua carta do dia • Renova às 00:00',
    fr: 'Votre carte du jour • Renouvelée à 00:00',
  );

  String get tarotRetry => _pick(
    es: 'Reintentar',
    en: 'Try again',
    pt: 'Tentar novamente',
    fr: 'Réessayer',
  );

  String get closeLabel => _pick(
    es: 'Cerrar',
    en: 'Close',
    pt: 'Fechar',
    fr: 'Fermer',
  );
}
