import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typographie de "Nexus JDR — Personnages" : tokens `font.display`
/// (Press Start 2P) et `font.body` (Work Sans) de
/// `docs/cahier-des-charges/10-design-system.md` section 2.
///
/// Règle stricte héritée de `08-direction-artistique.md`, précisée par les
/// planches Fiche V3 (T10 de `docs/audit-maquettes-fiche-v3.md`, ticket
/// Project #7 #415) : `font.display` (police pixel) est réservé au titre
/// d'en-tête, aux titres de fenêtre, aux segments, boutons et onglets, et aux
/// chiffres et titres du lancer de dé, toujours en majuscules ; **jamais**
/// pour un titre de carte ni un badge (Work Sans : [cardTitle], [badge]), ni
/// pour une valeur que le joueur doit lire vite en jeu hors du dé (PV, DD,
/// montants). Cette classe ne transforme pas la casse automatiquement :
/// appeler `.toUpperCase()` sur le texte affiché au moment de l'usage.
///
/// Les styles nommés `pixel…` et Work Sans ci-dessous reprennent au pixel les
/// planches Claude Design de la Fiche V3 : les préférer à un appel ad hoc de
/// [display]/[body]. Un style `pixel…` se passe toujours directement en
/// `style:` d'un `DisplayText` (garde `display_usage_guard_test.dart`), qui
/// plafonne son agrandissement (x1,3 en palier title, x1,5 en palier
/// control) ; ajuster la couleur au point d'usage par `.copyWith(color: …)`.
///
/// Choix technique : polices embarquées en asset (`assets/fonts/`, déclarées
/// dans `pubspec.yaml`), jamais téléchargées à l'exécution (dette D22,
/// `docs/dette-technique.md` — ce fichier utilisait auparavant le package
/// `google_fonts`, qui ne pouvait afficher correctement les polices au tout
/// premier lancement sans réseau). Licence SIL Open Font License 1.1 pour les
/// deux polices — voir `assets/fonts/OFL-*.txt` et l'écran "Crédits &
/// licences" (`features/profile/presentation/profile_credits_screen.dart`).
///
/// Glyphes accentués de Press Start 2P (T11 de
/// `docs/audit-maquettes-fiche-v3.md`, décision du 28/12/2026) : l'asset est
/// le fichier officiel de `google/fonts` (même SHA-256), cmap correcte. Son
/// dessin officiel rend « É » comme un E écrasé sous l'accent, proche de
/// « é », et « Î » proche de « ± » ; les planches (police servie par Google
/// Fonts) ont les mêmes glyphes. Police gardée telle quelle : ne pas la
/// remplacer ni la retoucher pour ce motif. Le « MA±TRISES » de l'app
/// disparaît avec T10 (titres de carte en Work Sans, [cardTitle]).
abstract final class AppTypography {
  /// Plafond partagé d'agrandissement du texte, voir
  /// `docs/cahier-des-charges/10-design-system.md` section 7 (Accessibilité).
  /// Ne couvre PAS tout le texte de l'app : seulement un sous-arbre affiché dans
  /// un conteneur à taille contrainte qui ne peut pas grandir avec lui (titre
  /// borné en lignes, badge dans une ligne de largeur fixe, message sous un
  /// bouton de pied fixe). À utiliser via `MediaQuery.withClampedTextScaling(
  /// maxScaleFactor: AppTypography.maxTextScaleFactor, child: ...)` — jamais
  /// posé une fois pour toute l'app (romprait le redimensionnement libre du
  /// contenu défilant), ni comme substitut à un contenu qu'il faudrait plutôt
  /// rendre défilant.
  static const double maxTextScaleFactor = 2.0;

  /// Plafond de l'agrandissement du texte en police pixel [display] (titres et
  /// boutons), décision du 10/11/2026. Appliqué par `DisplayText` à son seul
  /// `Text`, jamais au sous-arbre ; le texte [body] n'est pas concerné.
  static const double maxDisplayScaleFactor = 1.3;

  /// Taille minimale (px, à x1,0) de la police pixel [display]. Le plancher
  /// de 11 px du 10/11/2026 est revu par la décision Q1 du 28/12/2026 (« la
  /// planche fait foi », `docs/audit-maquettes-fiche-v3.md`) : les planches
  /// Fiche V3 descendent à 6,5 px (onglets, segments longs). Sous 11 px, seules
  /// les tailles de [smallDisplayFontSizes] sont admises. Vérifié par le garde
  /// `display_usage_guard_test.dart`.
  static const double minDisplayFontSize = 6.5;

  /// Seules tailles de police pixel admises sous 11 px (décision Q1 du
  /// 28/12/2026), relevées dans les planches Fiche V3 : 6,5 (onglets,
  /// segments longs, étiquettes du dé), 7,5 (segments), 8 (indication du
  /// dé), 8,5 (boutons de pied), 10 (titre de fenêtre, issue du dé).
  static const List<double> smallDisplayFontSizes = [6.5, 7.5, 8, 8.5, 10];

  /// Taille minimale (px, à x1,0) de la police corps [body] (décision Q1 du
  /// 28/12/2026) : 7 px, libellé de niveau de l'anneau de portrait
  /// ([levelLabel], `V3Perso.dc.html`). Vérifié par le garde
  /// `display_usage_guard_test.dart`.
  static const double minBodyFontSize = 7;

  /// Plafond du palier "control" de `DisplayText` (libellés de boutons,
  /// onglets, segments), décision du 10/11/2026 : x1,5, avec retour à la ligne
  /// autorisé et hauteur élastique du conteneur.
  static const double maxControlScaleFactor = 1.5;

  /// Plafond du texte [body] jumelé à l'étiquette display PV de la carte
  /// de signes vitaux (x1,6), uniquement dans un conteneur de taille contrainte
  /// hors zone défilante, décision du 10/11/2026. Ne pas généraliser au corps.
  static const double maxVitalsValueScaleFactor = 1.6;

  /// Taille de police système à partir de laquelle les tuiles de choix cessent
  /// de tronquer leurs libellés (retour à la ligne) et les étapes de
  /// l'assistant de création passent en mode « tout défile » (D192).
  static const double largeTextScale = 1.4;

  /// `true` quand la taille de police système atteint [largeTextScale].
  static bool isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) / 10 >= largeTextScale;

  static TextStyle display({
    required double fontSize,
    Color color = AppColors.textPrimary,
    double letterSpacing = 0.5,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'PressStart2P',
      fontSize: fontSize,
      color: color,
      letterSpacing: letterSpacing,
      fontWeight: fontWeight,
      height: height,
    );
  }

  static TextStyle body({
    double fontSize = 14,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'WorkSans',
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // Styles pixel de la Fiche V3 (ticket Project #7 #415, T10) : interlettrage
  // nul, comme dans les planches (le défaut 0,5 de [display] reste celui des
  // écrans antérieurs). Toujours en `style:` direct d'un `DisplayText`.

  /// Titre de l'en-tête bois d'une page (« APTITUDES »), 11 px.
  static TextStyle get pixelHeaderTitle =>
      display(fontSize: 11, letterSpacing: 0);

  /// Titre d'une fenêtre (feuille modale), 10 px, interligne 1,5.
  static TextStyle get pixelSheetTitle =>
      display(fontSize: 10, letterSpacing: 0, height: 1.5);

  /// Libellé de bouton (boutons de pied de fenêtre, T8), 8,5 px.
  static TextStyle get pixelButton => display(fontSize: 8.5, letterSpacing: 0);

  /// Libellé de segment de sélecteur segmenté (T6), 7,5 px.
  static TextStyle get pixelSegment => display(fontSize: 7.5, letterSpacing: 0);

  /// Libellé de segment long (T6, « 6,5 si long »), 6,5 px.
  static TextStyle get pixelSegmentCompact =>
      display(fontSize: 6.5, letterSpacing: 0);

  /// Libellé d'onglet de la barre du bas, 6,5 px.
  static TextStyle get pixelTab => display(fontSize: 6.5, letterSpacing: 0);

  /// Titre du lancer de dé plein écran (« DEXTÉRITÉ », « 2D6 + 3 »), 13 px.
  static TextStyle get pixelDiceTitle =>
      display(fontSize: 13, letterSpacing: 0);

  /// Résultat chiffré du lancer de dé (« 17 », « +7 »), 34 px, interligne 1.
  static TextStyle get pixelDiceValue =>
      display(fontSize: 34, letterSpacing: 0, height: 1);

  /// Invite sous le dé (« TOUCHE LE DÉ »), 8 px, interligne 1,9.
  static TextStyle get pixelDiceHint =>
      display(fontSize: 8, letterSpacing: 0, height: 1.9);

  /// Issue du jet (« RÉUSSITE CRITIQUE », « ÉCHEC CRITIQUE »), 10 px.
  static TextStyle get pixelDiceOutcome =>
      display(fontSize: 10, letterSpacing: 0);

  /// Étiquette sous un dé ou mode de jet (« GARDÉ », « ÉCARTÉ »,
  /// « AVANTAGE »), 6,5 px.
  static TextStyle get pixelDiceTag => display(fontSize: 6.5, letterSpacing: 0);

  // Styles Work Sans de la Fiche V3 (ticket Project #7 #415), valeurs des
  // planches : couleur par défaut [AppColors.textPrimary] sauf mention.

  /// Titre de carte (« JETS DE SAUVEGARDE ») : 10/800, interlettrage 0,3,
  /// [AppColors.textSecondary] (`#6B4226`). Jamais en police pixel (T10).
  static TextStyle get cardTitle => body(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
  );

  /// Méta à droite d'un titre de carte : 10/700, [AppColors.textMuted].
  static TextStyle get cardMeta => body(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.textMuted,
  );

  /// Libellé de groupe dans une carte : 9/800, interlettrage 0,4,
  /// [AppColors.textMuted] (`#8A5A34`).
  static TextStyle get groupLabel => body(
    fontSize: 9,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    color: AppColors.textMuted,
  );

  /// Texte de pastille/badge (T4) : 10/800. Jamais en police pixel (T10).
  static TextStyle get badge => body(fontSize: 10, fontWeight: FontWeight.w800);

  /// Texte de petit badge : 8/800.
  static TextStyle get badgeMini =>
      body(fontSize: 8, fontWeight: FontWeight.w800);

  /// Titre d'une ligne de liste (T3) : 12,5/700, interligne 1,2.
  static TextStyle get rowTitle =>
      body(fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.2);

  /// Sous-titre d'une ligne de liste (T3) : 10/400, interligne 1,3,
  /// [AppColors.textMuted].
  static TextStyle get rowSubtitle =>
      body(fontSize: 10, height: 1.3, color: AppColors.textMuted);

  /// Libellé d'une tuile de stat (T5) : 8/700, interlettrage 0,3,
  /// [AppColors.textSecondary] (`#6B4226`).
  static TextStyle get statLabel => body(
    fontSize: 8,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
  );

  /// Valeur chiffrée d'une tuile de stat (T5) : 15/800, interligne 1,1.
  static TextStyle get statValue =>
      body(fontSize: 15, fontWeight: FontWeight.w800, height: 1.1);

  /// Valeur textuelle d'une tuile de stat (T5, « 13 pour du texte ») :
  /// 13/800.
  static TextStyle get statValueText =>
      body(fontSize: 13, fontWeight: FontWeight.w800);

  /// Valeur d'un jet de sauvegarde : 13/800, interligne 1,2.
  static TextStyle get saveValue =>
      body(fontSize: 13, fontWeight: FontWeight.w800, height: 1.2);

  /// Abréviation d'une caractéristique (« FOR ») : 8,5/700,
  /// [AppColors.textSecondary] (`#6B4226`).
  static TextStyle get abilityLabel => body(
    fontSize: 8.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  /// Valeur d'une caractéristique : 21/800, interligne 1.
  static TextStyle get abilityValue =>
      body(fontSize: 21, fontWeight: FontWeight.w800, height: 1);

  /// Pastille de modificateur de caractéristique : 10/800, interligne 1,5
  /// (`line-height:15px`), [AppColors.abilityModifierPillText] (`#4A3120`,
  /// modificateur positif ou nul ; le négatif passe en [AppColors.accentBrick]
  /// au point d'usage).
  static TextStyle get modifierPill => body(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    height: 1.5,
    color: AppColors.abilityModifierPillText,
  );

  /// Libellé « NIV. » de l'anneau de portrait : 7/700, interlettrage 0,5,
  /// interligne 1 ([minBodyFontSize]), [AppColors.woodDark] (`#3E2415`).
  static TextStyle get levelLabel => body(
    fontSize: 7,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    height: 1,
    color: AppColors.woodDark,
  );

  /// Valeur du niveau dans l'anneau de portrait : 17/800, interligne 1.
  static TextStyle get levelValue =>
      body(fontSize: 17, fontWeight: FontWeight.w800, height: 1);

  /// Pastille de PV sous le portrait : 13,5/800.
  static TextStyle get hpPill =>
      body(fontSize: 13.5, fontWeight: FontWeight.w800);

  /// Badge de PV temporaires : 9,5/700.
  static TextStyle get tempHpBadge =>
      body(fontSize: 9.5, fontWeight: FontWeight.w700);

  /// Puce d'action (« Repos », « Histoire ») : 11/700,
  /// [AppColors.textSecondary] (`#6B4226`, `V3Perso.dc.html:120`).
  static TextStyle get actionChip => body(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  /// Pastille de filtre (T7) : 10,5/700, [AppColors.textSecondary]
  /// (`#6B4226` ; l'état actif passe en [AppColors.woodDark] au point
  /// d'usage).
  static TextStyle get filterChip => body(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  /// Nom du personnage dans l'en-tête bois : 16/800, interligne 1,15,
  /// [AppColors.textOnWood] (`#F3E6C8`).
  static TextStyle get headerName => body(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.textOnWood,
  );

  /// Sous-titre de l'en-tête bois (race · classe · niveau) : 11/400,
  /// [AppColors.textOnWoodMuted] (`#D9C39A`).
  static TextStyle get headerSub =>
      body(fontSize: 11, color: AppColors.textOnWoodMuted);

  /// Sous-titre d'une fenêtre : 11,5/400, [AppColors.textMuted].
  static TextStyle get sheetSubtitle =>
      body(fontSize: 11.5, color: AppColors.textMuted);

  /// Montant d'un bouton de saisie rapide (« −5 », « +1 ») : 11,5/800.
  static TextStyle get quickAmount =>
      body(fontSize: 11.5, fontWeight: FontWeight.w800);

  /// Ligne d'aperçu (description tronquée) : 12,5/400.
  static TextStyle get previewLine => body(fontSize: 12.5);

  /// Entrée de menu : 13/700.
  static TextStyle get menuItem =>
      body(fontSize: 13, fontWeight: FontWeight.w700);

  /// Nom dans un bloc d'identité : 15/800.
  static TextStyle get identityName =>
      body(fontSize: 15, fontWeight: FontWeight.w800);

  /// Niveau d'une classe : 19/800, interligne 1.
  static TextStyle get classLevelValue =>
      body(fontSize: 19, fontWeight: FontWeight.w800, height: 1);

  /// Surtitre du lancer de dé (« JET DE SAUVEGARDE ») : 10/700,
  /// interlettrage 2,2, [AppColors.diceOverline] (`#C9A25A`).
  static TextStyle get diceOverline => body(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.2,
    color: AppColors.diceOverline,
  );

  /// Libellé de la rangée de bonus du dé : 9,5/700, interlettrage 2.
  static TextStyle get diceBonusLabel =>
      body(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 2);

  /// Valeur d'une tuile de bonus du dé : 17/800, interligne 1.
  static TextStyle get diceTileValue =>
      body(fontSize: 17, fontWeight: FontWeight.w800, height: 1);

  /// Libellé d'une tuile de bonus du dé : 10/600.
  static TextStyle get diceTileLabel =>
      body(fontSize: 10, fontWeight: FontWeight.w600);

  /// Somme détaillée du jet (« 14 + 2 + 3 ») : 14/700.
  static TextStyle get diceSum =>
      body(fontSize: 14, fontWeight: FontWeight.w700);

  /// Ligne de mode sous le résultat (« Mode normal ») : 10,5/400,
  /// [AppColors.diceDetail] (`#B08C5E`).
  static TextStyle get diceDetail =>
      body(fontSize: 10.5, color: AppColors.diceDetail);

  /// [TextTheme] Material construit à partir des deux tokens ci-dessus.
  ///
  /// Convention de mapping (à respecter pour tout nouvel écran plutôt que
  /// d'improviser un style ad hoc — les couleurs par défaut ci-dessous
  /// conviennent aux écrans "parchemin" ; sur fond "scène", surcharger la
  /// couleur via `.copyWith(color: AppColors.textOnWood)` au point d'usage) :
  /// - `headlineSmall`/`titleMedium`/`labelLarge` → `font.body` en gras
  ///   (titre de dialogue, menus, `TextButton`, chips) : un `ThemeData` ne peut
  ///   pas plafonner l'agrandissement du texte, donc tout style hérité par un
  ///   widget Material doit être en corps, qui grandit librement (décision du
  ///   10/11/2026, D192 PR 3).
  /// - `titleLarge` → `font.display` (titre d'AppBar, c'est-à-dire un titre
  ///   d'en-tête au sens de T10 ; aucun style du thème n'est en pixel pour
  ///   un titre de carte ou un badge). Aucun usage à ce jour ;
  ///   un `AppBar` qui l'hériterait devrait envelopper son titre dans un
  ///   `DisplayText` (plafonné) plutôt que laisser le `Text` brut.
  /// - `bodyLarge`/`bodyMedium`/`bodySmall` → `font.body` texte courant.
  /// - `titleSmall`/`labelMedium`/`labelSmall` → `font.body` en semi-gras
  ///   (labels de champ, valeurs importantes).
  static TextTheme get textTheme {
    return TextTheme(
      headlineSmall: body(fontSize: 17, fontWeight: FontWeight.w700),
      titleLarge: display(fontSize: 13),
      titleMedium: body(fontSize: 15, fontWeight: FontWeight.w700),
      titleSmall: body(fontSize: 14, fontWeight: FontWeight.w700),
      bodyLarge: body(fontSize: 16),
      bodyMedium: body(fontSize: 14),
      bodySmall: body(fontSize: 12, color: AppColors.textMuted),
      labelLarge: body(fontSize: 14, fontWeight: FontWeight.w700),
      labelMedium: body(fontSize: 12, fontWeight: FontWeight.w600),
      labelSmall: body(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }
}
