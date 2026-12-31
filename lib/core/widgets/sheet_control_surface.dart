/// Fond sur lequel est posé un contrôle de la Fiche V3 (`SheetButton`,
/// `SheetSegmentedControl`, ticket Project #7 #417).
enum SheetControlSurface {
  /// Fiche et fenêtres basses.
  parchment,

  /// Lancer de dé plein écran (`V3DeAvant.dc.html:345`,
  /// `V3DeResultat.dc.html:345`).
  dark;

  /// Opacité d'un contrôle désactivé, dessin entier compris
  /// (`Composants.dc.html:70`).
  static const double disabledOpacity = 0.6;
}
