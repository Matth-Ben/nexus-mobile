/// Espacements et rayons de "Nexus JDR — Personnages", tokens issus de
/// `docs/cahier-des-charges/10-design-system.md` section 3.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
}

abstract final class AppRadius {
  static const double sm = 3;
  static const double md = 5;

  /// Rayon de coin dédié au bouton "+" d'ajout de condition
  /// ([ConditionsAddSquareButton], ticket Project #7 #352, point 3 —
  /// `ConditionsAddFixedButton`, qui partageait ce token, a été retiré au
  /// ticket #358) : valeur pixel-exacte de la maquette
  /// (`FicheV2Multi5.dc.html.html:166` : `border-radius:4px`), distincte de
  /// [md] = 5 (aucun changement du token partagé, utilisé dans 106 fichiers
  /// du dépôt). N'utiliser CE token que pour ce widget.
  static const double conditionsAddButton = 4;

  /// Rayon « pilule » (coins entièrement arrondis, quelle que soit la
  /// hauteur) du composant « puce de filtre pilule »
  /// (`core/widgets/pill_filter_chips.dart`, ticket Project #7 #377, spec
  /// `direction-artistique` #366 §8).
  static const double pill = 999;
}

/// Épaisseurs de bordure ("border.card"/"border.card-emphasis" du design
/// système). Les couleurs associées viennent de [AppColors].
abstract final class AppBorders {
  static const double card = 2;
  static const double cardEmphasis = 3;
  static const double cardEmphasisHalo = 1;
}
