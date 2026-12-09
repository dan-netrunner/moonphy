import 'package:flutter/foundation.dart';

/// Immutable Tarot card returned by `https://tarotapi.dev/api/v1/cards/random`
/// enriched with its Rider-Waite-Smith image URL and user-localized text.
@immutable
class TarotCard {
  const TarotCard({
    required this.name,
    required this.nameShort,
    required this.type,
    required this.value,
    required this.meaningUp,
    required this.meaningRev,
    required this.description,
    required this.imageUrl,
    required this.isReversed,
    required this.languageCode,
    this.suit,
  });

  final String name;
  final String nameShort;
  final String type; // 'major' or 'minor'
  final String value;
  final String? suit;
  final String meaningUp;
  final String meaningRev;
  final String description;
  final String imageUrl;
  final bool isReversed;
  final String languageCode;

  bool get isMajorArcana => type.toLowerCase() == 'major';

  String get activeMeaning => isReversed ? meaningRev : meaningUp;
  String get alternateMeaning => isReversed ? meaningUp : meaningRev;

  TarotCard copyWith({
    String? name,
    String? meaningUp,
    String? meaningRev,
    String? description,
    bool? isReversed,
    String? languageCode,
  }) {
    return TarotCard(
      name: name ?? this.name,
      nameShort: nameShort,
      type: type,
      value: value,
      suit: suit,
      meaningUp: meaningUp ?? this.meaningUp,
      meaningRev: meaningRev ?? this.meaningRev,
      description: description ?? this.description,
      imageUrl: imageUrl,
      isReversed: isReversed ?? this.isReversed,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  static const String imageBaseUrl =
      'https://raw.githubusercontent.com/metabismuth/tarot-json/master/cards';

  /// Deterministic 78/78 mapping from `tarotapi.dev`'s `name_short` codes
  /// (`ar00..ar21`, `cu/pe/sw/wa` + `ac/02..10/pa/kn/qu/ki`) to public-domain
  /// Rider-Waite-Smith JPEGs hosted with `Access-Control-Allow-Origin: *`.
  static String imageUrlForShortName(String nameShort) {
    final fileName = imageFileNameForShortName(nameShort);
    return '$imageBaseUrl/$fileName';
  }

  static final RegExp _majorCodePattern = RegExp(r'^ar(0[0-9]|1[0-9]|2[01])$');
  static final RegExp _minorCodePattern = RegExp(
    r'^(cu|pe|sw|wa)(ac|0[2-9]|10|pa|kn|qu|ki)$',
  );

  static String imageFileNameForShortName(String nameShort) {
    final code = nameShort.trim().toLowerCase();
    final majorMatch = _majorCodePattern.firstMatch(code);
    if (majorMatch != null) {
      return 'm${majorMatch.group(1)}.jpg';
    }
    const suitPrefix = <String, String>{
      'cu': 'c',
      'pe': 'p',
      'sw': 's',
      'wa': 'w',
    };
    const rankMap = <String, String>{
      'ac': '01',
      'pa': '11',
      'kn': '12',
      'qu': '13',
      'ki': '14',
    };
    final minorMatch = _minorCodePattern.firstMatch(code);
    if (minorMatch != null) {
      final s = suitPrefix[minorMatch.group(1)!]!;
      final rawRank = minorMatch.group(2)!;
      final r = rankMap[rawRank] ?? rawRank;
      return '$s$r.jpg';
    }
    return 'm00.jpg';
  }

  /// Returns traditional localized Tarot card names for Spanish (`es`),
  /// Portuguese (`pt`), and French (`fr`), falling back to the original English
  /// name for `en` or unmapped codes.
  static String? traditionalLocalizedName(
    String nameShort,
    String languageCode,
  ) {
    final lang = languageCode.toLowerCase();
    if (lang == 'en') return null;
    final code = nameShort.trim().toLowerCase();

    if (code.startsWith('ar')) {
      return switch (lang) {
        'es' => _majorEs[code],
        'pt' => _majorPt[code],
        'fr' => _majorFr[code],
        _ => null,
      };
    }

    if (code.length >= 4) {
      final suitKey = code.substring(0, 2);
      final rankKey = code.substring(2);
      final suit = switch (lang) {
        'es' => _suitsEs[suitKey],
        'pt' => _suitsPt[suitKey],
        'fr' => _suitsFr[suitKey],
        _ => null,
      };
      final rank = switch (lang) {
        'es' => _ranksEs[rankKey],
        'pt' => _ranksPt[rankKey],
        'fr' => _ranksFr[rankKey],
        _ => null,
      };
      if (suit != null && rank != null) {
        return lang == 'fr' && suit == 'Épées'
            ? '$rank d’$suit'
            : '$rank de $suit';
      }
    }
    return null;
  }

  static const Map<String, String> _majorEs = {
    'ar00': 'El Loco',
    'ar01': 'El Mago',
    'ar02': 'La Suma Sacerdotisa',
    'ar03': 'La Emperatriz',
    'ar04': 'El Emperador',
    'ar05': 'El Sumo Sacerdote',
    'ar06': 'Los Enamorados',
    'ar07': 'El Carro',
    'ar08': 'La Fuerza',
    'ar09': 'El Ermitaño',
    'ar10': 'La Rueda de la Fortuna',
    'ar11': 'La Justicia',
    'ar12': 'El Colgado',
    'ar13': 'La Muerte',
    'ar14': 'La Templanza',
    'ar15': 'El Diablo',
    'ar16': 'La Torre',
    'ar17': 'La Estrella',
    'ar18': 'La Luna',
    'ar19': 'El Sol',
    'ar20': 'El Juicio',
    'ar21': 'El Mundo',
  };

  static const Map<String, String> _majorPt = {
    'ar00': 'O Louco',
    'ar01': 'O Mago',
    'ar02': 'A Sacerdotisa',
    'ar03': 'A Imperatriz',
    'ar04': 'O Imperador',
    'ar05': 'O Hierofante',
    'ar06': 'Os Enamorados',
    'ar07': 'O Carro',
    'ar08': 'A Força',
    'ar09': 'O Eremita',
    'ar10': 'A Roda da Fortuna',
    'ar11': 'A Justiça',
    'ar12': 'O Enforcado',
    'ar13': 'A Morte',
    'ar14': 'A Temperança',
    'ar15': 'O Diabo',
    'ar16': 'A Torre',
    'ar17': 'A Estrela',
    'ar18': 'A Lua',
    'ar19': 'O Sol',
    'ar20': 'O Julgamento',
    'ar21': 'O Mundo',
  };

  static const Map<String, String> _majorFr = {
    'ar00': 'Le Mat',
    'ar01': 'Le Bateleur',
    'ar02': 'La Papesse',
    'ar03': 'L’Impératrice',
    'ar04': 'L’Empereur',
    'ar05': 'Le Pape',
    'ar06': 'L’Amoureux',
    'ar07': 'Le Chariot',
    'ar08': 'La Force',
    'ar09': 'L’Hermite',
    'ar10': 'La Roue de Fortune',
    'ar11': 'La Justice',
    'ar12': 'Le Pendu',
    'ar13': 'L’Arcane sans Nom',
    'ar14': 'Tempérance',
    'ar15': 'Le Diable',
    'ar16': 'La Maison Dieu',
    'ar17': 'L’Étoile',
    'ar18': 'La Lune',
    'ar19': 'Le Soleil',
    'ar20': 'Le Jugement',
    'ar21': 'Le Monde',
  };

  static const Map<String, String> _suitsEs = {
    'cu': 'Copas',
    'pe': 'Oros',
    'sw': 'Espadas',
    'wa': 'Bastos',
  };
  static const Map<String, String> _suitsPt = {
    'cu': 'Copas',
    'pe': 'Ouros',
    'sw': 'Espadas',
    'wa': 'Paus',
  };
  static const Map<String, String> _suitsFr = {
    'cu': 'Coupes',
    'pe': 'Deniers',
    'sw': 'Épées',
    'wa': 'Bâtons',
  };

  static const Map<String, String> _ranksEs = {
    'ac': 'As',
    '02': 'Dos',
    '03': 'Tres',
    '04': 'Cuatro',
    '05': 'Cinco',
    '06': 'Seis',
    '07': 'Siete',
    '08': 'Ocho',
    '09': 'Nueve',
    '10': 'Diez',
    'pa': 'Sota',
    'kn': 'Caballero',
    'qu': 'Reina',
    'ki': 'Rey',
  };
  static const Map<String, String> _ranksPt = {
    'ac': 'Ás',
    '02': 'Dois',
    '03': 'Três',
    '04': 'Quatro',
    '05': 'Cinco',
    '06': 'Seis',
    '07': 'Sete',
    '08': 'Oito',
    '09': 'Nove',
    '10': 'Dez',
    'pa': 'Valete',
    'kn': 'Cavaleiro',
    'qu': 'Rainha',
    'ki': 'Rei',
  };
  static const Map<String, String> _ranksFr = {
    'ac': 'As',
    '02': 'Deux',
    '03': 'Trois',
    '04': 'Quatre',
    '05': 'Cinq',
    '06': 'Six',
    '07': 'Sept',
    '08': 'Huit',
    '09': 'Neuf',
    '10': 'Dix',
    'pa': 'Valet',
    'kn': 'Cavalier',
    'qu': 'Reine',
    'ki': 'Roi',
  };
}
