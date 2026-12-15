import 'package:flutter/material.dart';

/// Ombres portées de "Nexus JDR — Personnages", tokens issus de
/// `docs/cahier-des-charges/10-design-system.md` section 4.
///
/// Ne jamais dupliquer une valeur de `BoxShadow` en dur dans un widget :
/// passer par ces constantes.
abstract final class AppShadows {
  /// `shadow.element-pop` (ticket Project #7 #346, point 11 : "ombre portée
  /// manquante partout" sur l'onglet "Personnage") — décision de Matthias du
  /// 15/12/2026, codifie la mention jusqu'ici non chiffrée "ombre portée
  /// diffuse" du design système (section 4, "Carte personnage"). Appliquée à
  /// TOUT élément encadré "flottant" sur le parchemin (tuiles VIT/CA/INIT/
  /// INSP, cercles de caractéristique, pastille PV, carte "Jets de
  /// sauvegarde", cartes "Équipement"/"Aventures") — jamais sur un libellé de
  /// section nu (ex. "ÉQUIPEMENT" seul, sans cadre).
  static const List<BoxShadow> elementPop = [
    BoxShadow(
      // `wood.dark` à 25 % d'opacité (0x40 ≈ 25,1 % de 0xFF) — même famille
      // de couleur que [AppColors.cardDiffuseShadow] (noir pur, lui réservé
      // à la carte personnage de l'accueil), pas une nouvelle teinte.
      color: Color(0x403E2415),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
}
