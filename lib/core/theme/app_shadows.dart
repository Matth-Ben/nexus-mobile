import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Ombres portées de "Nexus JDR — Personnages", tokens issus de
/// `docs/cahier-des-charges/10-design-system.md` section 4.
///
/// Ne jamais dupliquer une valeur de `BoxShadow` en dur dans un widget :
/// passer par ces constantes.
abstract final class AppShadows {
  /// Ombre "à décalage net" (`box-shadow: 0 Npx 0 #couleur`, zéro flou),
  /// façon relief pixel art — ticket Project #7 #348 (correction depuis le
  /// fichier source exact de la maquette, qui n'utilise JAMAIS de flou).
  /// Remplace l'ancien `elementPop` (ticket #346, `blurRadius: 4` à 25 %
  /// d'opacité) : ce style avait été déduit d'une capture d'écran de la
  /// maquette plutôt que de son fichier source, et ne correspond à AUCUN
  /// `box-shadow` réel une fois celui-ci consulté — une erreur de
  /// calibration, pas une codification à garder.
  ///
  /// [shadowColor] et [offsetY] viennent directement du fichier source pour
  /// chaque appelant (voir leur documentation respective) : jamais une
  /// nouvelle teinte inventée. Appliquée UNIQUEMENT aux cercles de
  /// caractéristique, à la bulle de niveau et à la pastille PV — la maquette
  /// ne porte aucune ombre sur les tuiles VIT/CA/INIT/INSP ni sur les cartes
  /// "Jets de sauvegarde"/"Équipement"/"Aventures" (portée réduite par
  /// rapport à `elementPop`, qui s'appliquait aussi à ces éléments-là).
  static List<BoxShadow> hardPop(Color shadowColor, {double offsetY = 2}) => [
    BoxShadow(color: shadowColor, offset: Offset(0, offsetY)),
  ];

  /// Cercle de caractéristique (`_AbilityCircle`,
  /// `character_radial_vitals_hub.dart`) — `0 2px 0 #d8c6a0`
  /// (`FicheV2Multi5.dc.html.html:159`).
  static final List<BoxShadow> abilityCircle = hardPop(
    AppColors.abilityCircleShadow,
  );

  /// Bulle de niveau et pastille PV (`character_radial_vitals_hub.dart`) —
  /// `0 2px 0 #3e2415` (`FicheV2.dc.html.html:78` et `:84`). Même couleur que
  /// [AppColors.woodDark].
  static final List<BoxShadow> levelAndHpPill = hardPop(AppColors.woodDark);

  /// Fenêtre de la Fiche V3 (ticket Project #7 #417, `V3SheetPV.dc.html:295`,
  /// `0 -1px 0 #3e2415, 0 -12px 30px rgba(0,0,0,0.35)`) : filet sombre net
  /// par-dessus une ombre diffuse. Flutter peint la première en dessous.
  ///
  /// Un flou CSS de 30 a un écart-type de 15, soit un `blurRadius` de 25
  /// (`Shadow.convertRadiusToSigma`).
  static final List<BoxShadow> sheet = [
    const BoxShadow(
      color: AppColors.sheetShadow,
      offset: Offset(0, -12),
      blurRadius: 25,
    ),
    ...hardPop(AppColors.woodDark, offsetY: -1),
  ];
}
