/// The eight standard lunar phases with Spanish labels matching the Fase Lunar design system.
enum LunarPhaseType {
  newMoon(
    displayName: 'Luna Nueva',
    shortLabel: 'Nueva',
    description: 'La Luna se alinea entre la Tierra y el Sol; su cara visible permanece en sombra.',
    isPrincipalMilestone: true,
    canonicalPhaseFraction: 0.0,
  ),
  waxingCrescent(
    displayName: 'Luna Creciente',
    shortLabel: 'Creciente',
    description: 'Un delgado arco luminoso comienza a crecer en el limbo derecho.',
    isPrincipalMilestone: false,
    canonicalPhaseFraction: 0.125,
  ),
  firstQuarter(
    displayName: 'Cuarto Creciente',
    shortLabel: 'C. Creciente',
    description: 'La mitad derecha del disco lunar está iluminada y la luminosidad sigue en aumento.',
    isPrincipalMilestone: true,
    canonicalPhaseFraction: 0.25,
  ),
  waxingGibbous(
    displayName: 'Luna Gibosa Creciente',
    shortLabel: 'Gibosa Crec.',
    description: 'Más de la mitad de la Luna brilla intensamente camino a la plenitud.',
    isPrincipalMilestone: false,
    canonicalPhaseFraction: 0.375,
  ),
  fullMoon(
    displayName: 'Luna Llena',
    shortLabel: 'Llena',
    description: 'El Sol ilumina por completo la cara visible de la Luna durante toda la noche.',
    isPrincipalMilestone: true,
    canonicalPhaseFraction: 0.5,
  ),
  waningGibbous(
    displayName: 'Luna Menguante Gibosa',
    shortLabel: 'Gibosa Meng.',
    description: 'La iluminación comienza a descender suavemente desde el borde derecho.',
    isPrincipalMilestone: false,
    canonicalPhaseFraction: 0.625,
  ),
  lastQuarter(
    displayName: 'Cuarto Menguante',
    shortLabel: 'C. Menguante',
    description: 'La mitad izquierda permanece iluminada mientras el ciclo lunar se acerca a su fin.',
    isPrincipalMilestone: true,
    canonicalPhaseFraction: 0.75,
  ),
  waningCrescent(
    displayName: 'Luna Menguante',
    shortLabel: 'Menguante',
    description: 'Un último destello decreciente en el borde izquierdo anuncia la próxima Luna Nueva.',
    isPrincipalMilestone: false,
    canonicalPhaseFraction: 0.875,
  );

  const LunarPhaseType({
    required this.displayName,
    required this.shortLabel,
    required this.description,
    required this.isPrincipalMilestone,
    required this.canonicalPhaseFraction,
  });

  final String displayName;
  final String shortLabel;
  final String description;
  final bool isPrincipalMilestone;
  final double canonicalPhaseFraction;
}
