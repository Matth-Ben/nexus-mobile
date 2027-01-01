import 'package:flutter/widgets.dart';

/// Espacements et rayons de "Nexus JDR — Personnages", tokens issus de
/// `docs/cahier-des-charges/10-design-system.md` section 3.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;

  /// Marge haute du contenu d'une page de la Fiche V3 (ticket Project #7
  /// #415, T9 de `docs/audit-maquettes-fiche-v3.md`) : `V3Perso.dc.html:31`
  /// (`padding:12px 16px 0`). Comptée depuis le bois de l'en-tête, comme toute
  /// marge haute d'une page : `WoodHeaderColumn` peint le trait par-dessus.
  static const double pageTop = 12;

  /// Marge latérale du contenu d'une page de la Fiche V3 (même source que
  /// [pageTop]) : alias de [md].
  static const double pageSide = md;

  /// Écart vertical entre deux blocs d'une page de la Fiche V3
  /// (`V3Perso.dc.html:31`, `gap:10px`) : alias de [sm].
  static const double blockGap = sm;

  /// Marge basse du contenu défilant d'une page de la Fiche V3 (ticket Project
  /// #7 #417) : le bouton de dé flottant ([diceButton], à 16 du bas) ne couvre
  /// jamais la dernière ligne.
  static const double pageBottom = diceButton + 2 * pageSide;

  /// Diamètre du bouton de dé flottant (`V3Perso.dc.html:292`, ticket Project
  /// #7 #419).
  static const double diceButton = 50;

  /// Écart entre deux tuiles de stat d'une rangée (T5, ticket Project #7
  /// #416) : `V3Perso.dc.html:32` (`display:flex; gap:8px`).
  static const double statTileGap = 8;

  /// Écart entre deux puces de nom d'un `Wrap` (maîtrises, langues ; ticket
  /// Project #7 #416) : `V3AptSuite.dc.html:181` (`gap:5px`).
  static const double chipGap = 5;

  /// Marges d'une fenêtre de la Fiche V3 (ticket Project #7 #417) :
  /// `V3SheetPV.dc.html:295` (`padding:8px 18px 24px`). [sheetTop] se compte
  /// sous la bordure haute.
  static const double sheetSide = 18;
  static const double sheetTop = 8;
  static const double sheetBottom = 24;

  /// Marges du contenu d'une page de la Fiche V3 ([pageTop] en haut,
  /// [pageSide] sur les côtés, rien en bas), `V3Perso.dc.html:31`.
  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(
    pageSide,
    pageTop,
    pageSide,
    0,
  );
}

abstract final class AppRadius {
  static const double sm = 3;
  static const double md = 5;

  /// Rayon des cartes de la Fiche V3 (ticket Project #7 #415, T14) :
  /// `V3Perso.dc.html:33` (`border-radius:8px`, tuile de stat comprise).
  static const double card = 8;

  /// Rayon des tuiles (icône de ligne, boutons de pied, puces d'action) :
  /// `V3Perso.dc.html:120` (`border-radius:6px`).
  static const double tile = 6;

  /// Rayon des coins du haut d'une fenêtre (feuille modale) de la Fiche V3 :
  /// `V3SheetPV.dc.html:295` (`border-radius:18px 18px 0 0`).
  static const double sheet = 18;

  /// Rayon d'une sous-carte (carte posée dans une carte) :
  /// `V3AptAptitudes.dc.html:40` (`border-radius:7px`).
  static const double subCard = 7;

  /// Rayon des pastilles et badges de la Fiche V3 (T4 de l'audit,
  /// `border-radius:4px`).
  static const double badge = 4;

  /// Rayon d'un segment de sélecteur segmenté (T6 de l'audit,
  /// `border-radius:5px`) : alias de [md].
  static const double segment = md;

  /// Rayon de coin dédié au bouton "+" d'ajout de condition
  /// ([ConditionsAddSquareButton], ticket Project #7 #352, point 3 —
  /// `FicheV2Multi5.dc.html.html:166` : `border-radius:4px`) : alias de
  /// [badge] depuis le ticket #415 (même valeur, pas de doublon).
  static const double conditionsAddButton = badge;

  /// Rayon « pilule » (coins entièrement arrondis, quelle que soit la
  /// hauteur) du composant « puce de filtre pilule »
  /// (`core/widgets/pill_filter_chips.dart`, ticket Project #7 #377, spec
  /// `direction-artistique` #366 §8). Sert aussi aux pastilles à
  /// demi-hauteur de la Fiche V3 (ticket #415).
  static const double pill = 999;
}

/// Épaisseurs de bordure ("border.card"/"border.card-emphasis" du design
/// système). Les couleurs associées viennent de [AppColors].
abstract final class AppBorders {
  static const double card = 2;
  static const double cardEmphasis = 3;
  static const double cardEmphasisHalo = 1;
}
