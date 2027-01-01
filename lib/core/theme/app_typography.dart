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

  /// Taille de police système à partir de laquelle les tuiles de choix cessent
  /// de tronquer leurs libellés (retour à la ligne) et les étapes de
  /// l'assistant de création passent en mode « tout défile » (D192).
  static const double largeTextScale = 1.4;

  /// `true` quand la taille de police système atteint [largeTextScale].
  static bool isLargeText(BuildContext context) =>
      textScaleOf(context) >= largeTextScale;

  /// Taille de police système à partir de laquelle les lignes de la Fiche V3
  /// passent en mode empilé (pastilles et bouton sous le texte, sans ellipse ;
  /// ticket Project #7 #416).
  static const double stackedRowScale = 1.5;

  /// `true` quand la taille de police système atteint [stackedRowScale].
  static bool isStackedText(BuildContext context) =>
      textScaleOf(context) >= stackedRowScale;

  /// Taille de police système, mesurée sur un texte de 10 (l'agrandissement
  /// d'Android n'est pas linéaire).
  static double textScaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) / 10;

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

  /// Interligne naturel de Work Sans, soit le `line-height:normal` des
  /// planches : (ascendante 930 + descendante 243) / 1000 unités par em
  /// (table `hhea` de `assets/fonts/WorkSans-VariableFont_wght.ttf`).
  ///
  /// À écrire explicitement dans tout style de la Fiche V3 dont la planche
  /// n'impose pas d'interligne : un style sans `height` hérite du 1,43 que le
  /// thème Material donne à `bodyMedium`, et chaque texte gagne 2 à 3 dp de
  /// haut (titre de carte de 14 dp au lieu de 12, ticket Project #7 #416).
  static const double workSansNormalLineHeight = 1.173;

  /// Interligne naturel de Press Start 2P : (1000 + 0) / 1000 (table `hhea`
  /// de `assets/fonts/PressStart2P-Regular.ttf`). Même usage que
  /// [workSansNormalLineHeight].
  static const double pixelNormalLineHeight = 1;

  // Styles pixel de la Fiche V3 (ticket Project #7 #415, T10) : interlettrage
  // nul, comme dans les planches (le défaut 0,5 de [display] reste celui des
  // écrans antérieurs). Toujours en `style:` direct d'un `DisplayText`.
  // Interligne de la planche, [pixelNormalLineHeight] si elle n'en impose pas.

  /// Titre de l'en-tête bois d'une page (« APTITUDES »), 11 px.
  static TextStyle get pixelHeaderTitle =>
      display(fontSize: 11, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Titre d'une fenêtre (feuille modale), 10 px, interligne 1,5 réparti dessus
  /// et dessous comme dans les planches : cette police n'a pas de descendante,
  /// Flutter mettrait tout au-dessus.
  static TextStyle get pixelSheetTitle => display(
    fontSize: 10,
    letterSpacing: 0,
    height: 1.5,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Libellé de bouton (boutons de pied de fenêtre, T8), 8,5 px.
  static TextStyle get pixelButton =>
      display(fontSize: 8.5, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Libellé de segment de sélecteur segmenté (T6), 7,5 px.
  static TextStyle get pixelSegment =>
      display(fontSize: 7.5, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Libellé de segment long (T6, « 6,5 si long »), 6,5 px.
  static TextStyle get pixelSegmentCompact =>
      display(fontSize: 6.5, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Libellé d'onglet de la barre du bas, 6,5 px.
  static TextStyle get pixelTab =>
      display(fontSize: 6.5, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Action d'un message de bas d'écran (« ANNULER »), 8 px.
  static TextStyle get pixelSnackBarAction =>
      display(fontSize: 8, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Titre du lancer de dé plein écran (« DEXTÉRITÉ », « 2D6 + 3 »), 13 px.
  static TextStyle get pixelDiceTitle =>
      display(fontSize: 13, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Résultat chiffré du lancer de dé (« 17 », « +7 »), 34 px, interligne 1.
  static TextStyle get pixelDiceValue =>
      display(fontSize: 34, letterSpacing: 0, height: 1);

  /// Invite sous le dé (« TOUCHE LE DÉ »), 8 px, interligne 1,9.
  static TextStyle get pixelDiceHint =>
      display(fontSize: 8, letterSpacing: 0, height: 1.9);

  /// Issue du jet (« RÉUSSITE CRITIQUE », « ÉCHEC CRITIQUE »), 10 px.
  static TextStyle get pixelDiceOutcome =>
      display(fontSize: 10, letterSpacing: 0, height: pixelNormalLineHeight);

  /// Étiquette sous un dé ou mode de jet (« GARDÉ », « ÉCARTÉ »,
  /// « AVANTAGE »), 6,5 px.
  static TextStyle get pixelDiceTag =>
      display(fontSize: 6.5, letterSpacing: 0, height: pixelNormalLineHeight);

  // Styles Work Sans de la Fiche V3 (ticket Project #7 #415), valeurs des
  // planches : couleur par défaut [AppColors.textPrimary] sauf mention ;
  // interligne [workSansNormalLineHeight] et interlettrage nul sauf mention,
  // jamais omis : un style sans `letterSpacing` hérite du 0,25 que le thème
  // Material donne à `bodyMedium` (« Voir le sac › » de 60 dp au lieu de 57,
  // ticket Project #7 #416).

  /// Titre de carte (« JETS DE SAUVEGARDE ») : 10/800, interlettrage 0,3,
  /// [AppColors.textSecondary] (`#6B4226`). Jamais en police pixel (T10).
  static TextStyle get cardTitle => body(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Méta à droite d'un titre de carte : 10/700, [AppColors.textMuted].
  static TextStyle get cardMeta => body(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: workSansNormalLineHeight,
  );

  /// Libellé de groupe dans une carte : 9/800, interlettrage 0,4,
  /// [AppColors.textMuted] (`#8A5A34`).
  static TextStyle get groupLabel => body(
    fontSize: 9,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    color: AppColors.textMuted,
    height: workSansNormalLineHeight,
  );

  /// Texte de pastille/badge (T4) : 10/800. Jamais en police pixel (T10).
  static TextStyle get badge => body(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Texte de petit badge : 8/800, interligne 1,2 hérité du titre de ligne
  /// qui le porte (`V3Perso.dc.html:251`).
  static TextStyle get badgeMini => body(
    fontSize: 8,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.2,
  );

  /// Texte du mini-badge d'origine d'un sort (« Aasimar ») : 8,5/700,
  /// interligne 1,2 hérité du titre de ligne qui le porte
  /// (`V3Sorts.dc.html:85`, ticket Project #7 #416).
  static TextStyle get badgeOrigin => body(
    fontSize: 8.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.2,
  );

  /// Puce de nom (maîtrise, langue, `CharacterNameTagChip`) : 10,5/700
  /// (`V3AptSuite.dc.html:181`, ticket Project #7 #416).
  ///
  /// Avec un padding vertical de 3 et une bordure de 1, la puce fait 20 dp de
  /// haut.
  static TextStyle get nameTag => body(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Titre d'une ligne de liste (T3) : 12,5/700, interligne 1,2.
  static TextStyle get rowTitle => body(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.2,
  );

  /// Titre d'une ligne de liste compacte (T3, `V3AptAptitudes.dc.html:57`) :
  /// 12,5/500 (ticket Project #7 #416).
  static TextStyle get rowTitleCompact => body(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Sous-titre d'une ligne de liste (T3) : 10/400, interligne 1,3,
  /// [AppColors.textMuted].
  static TextStyle get rowSubtitle => body(
    fontSize: 10,
    letterSpacing: 0,
    height: 1.3,
    color: AppColors.textMuted,
  );

  /// Note sous le sous-titre d'une ligne de liste (anomalie, « Non
  /// maîtrisé ») : 10/700, interligne 1,3 (ticket Project #7 #416). Couleur
  /// donnée au point d'usage.
  static TextStyle get rowNote => body(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.3,
  );

  /// Valeur discrète à droite d'une ligne de liste (poids d'un objet,
  /// « 0,5 kg ») : 10,5/400, [AppColors.textMuted] (`V3Sac.dc.html:120`,
  /// ticket Project #7 #416).
  static TextStyle get rowTrailingText => body(
    fontSize: 10.5,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: workSansNormalLineHeight,
  );

  /// Caractéristique d'une compétence (« DEX ») : 9/700, [AppColors.textMuted]
  /// (`V3Apt.dc.html:46`, ticket Project #7 #417). Ligne de 10, comme le
  /// navigateur arrondit l'interligne naturel : Flutter en ferait 11 et, comme
  /// il peint la ligne de base au dp entier, les capitales seraient un demi-dp
  /// au-dessus du centre du pictogramme voisin.
  static TextStyle get skillAbility => body(
    fontSize: 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: 10 / 9,
  );

  /// Bonus d'une compétence (« +7 ») : 13/800 (`V3Apt.dc.html:47`, ticket
  /// Project #7 #417 ; le négatif passe en [AppColors.accentBrick] au point
  /// d'usage).
  static TextStyle get skillBonus => body(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Libellé à gauche d'une rangée de puces (« Armures ») : 10,5/700,
  /// [AppColors.textSecondary] (`V3Apt.dc.html:176`, ticket Project #7 #417).
  static TextStyle get tagRowLabel => body(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Niveau d'emplacements de sorts (« Niv. 1 ») : 11/700
  /// (`V3Sorts.dc.html:47`, ticket Project #7 #417).
  static TextStyle get spellSlotLevel => body(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Niveau d'emplacements de la carte « Sorts prêts » (« NIV. 1 ») : 9/800,
  /// [AppColors.textSecondary] (`V3Perso.dc.html:197`, ticket Project #7 #420).
  /// Ligne de 10, comme [skillAbility].
  static TextStyle get spellSlotLevelCompact => body(
    fontSize: 9,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: AppColors.textSecondary,
    height: 10 / 9,
  );

  /// Décompte des sorts préparés (« 4 / 6 ») : 12/800 (`V3Sorts.dc.html:56`,
  /// ticket Project #7 #417 ; limite dépassée : [AppColors.accentBrick] au
  /// point d'usage).
  static TextStyle get preparedCount => body(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Statut à la suite de [preparedCount] (« · encore 2 à choisir ») :
  /// 10,5/600, [AppColors.textMuted] (`V3Sorts.dc.html:56`, ticket Project #7
  /// #417).
  static TextStyle get preparedStatus => body(
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: workSansNormalLineHeight,
  );

  /// Champ de recherche d'une page : 12/400 (`V3Apt.dc.html:36`, ticket
  /// Project #7 #416). L'invite passe en [AppColors.placeholder].
  static TextStyle get searchInput =>
      body(fontSize: 12, letterSpacing: 0, height: workSansNormalLineHeight);

  /// Libellé de la barre d'arme (« ARME SECONDAIRE ») : 7,5/800,
  /// interlettrage 0,3, [AppColors.textSecondary] (`V3Equip.dc.html:119`,
  /// ticket Project #7 #416).
  static TextStyle get weaponBarLabel => body(
    fontSize: 7.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Nom de l'arme dans la barre d'arme : 12/700, interligne 1,2
  /// (`V3Equip.dc.html:120`, ticket Project #7 #416).
  static TextStyle get weaponBarName => body(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.2,
  );

  /// Dégâts dans la barre d'arme (« · 1d8+2 ») : 10,5/600,
  /// [AppColors.textMuted], interligne 1,2 hérité du nom
  /// (`V3Equip.dc.html:120`, ticket Project #7 #416).
  static TextStyle get weaponBarDamage => body(
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: 1.2,
  );

  /// Libellé d'une tuile de stat (T5) : 8/700, interlettrage 0,3,
  /// [AppColors.textSecondary] (`#6B4226`).
  static TextStyle get statLabel => body(
    fontSize: 8,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Valeur chiffrée d'une tuile de stat (T5) : 15/800, interligne 1,1.
  static TextStyle get statValue => body(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.1,
  );

  /// Valeur textuelle d'une tuile de stat (T5, « 13 pour du texte ») :
  /// 13/800, interligne 1,1 (`V3Equip.dc.html:36`, ticket Project #7 #416).
  static TextStyle get statValueText => body(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.1,
  );

  /// Suffixe signé d'une tuile de stat (bonus manuel de CA, sans équivalent
  /// sur les planches) : 11/700, [AppColors.accentTeal] (ticket Project #7
  /// #416).
  static TextStyle get statSuffix => body(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.accentTeal,
    height: workSansNormalLineHeight,
  );

  /// Texte du rond d'un sort mineur (« M ») : 9/800,
  /// [AppColors.abilityModifierPillText] (`#4A3120`, `V3Perso.dc.html:201`,
  /// ticket Project #7 #416).
  static TextStyle get markerMinorSpell => body(
    fontSize: 9,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: AppColors.abilityModifierPillText,
    height: workSansNormalLineHeight,
  );

  /// Texte du rond d'un niveau de sort (« 1 ») : 10/800,
  /// [AppColors.textOnWood] (`#F3E6C8`, `V3Perso.dc.html:225`, ticket Project
  /// #7 #416).
  static TextStyle get markerLevel => body(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: AppColors.textOnWood,
    height: workSansNormalLineHeight,
  );

  /// Libellé d'un jet de sauvegarde (« FOR ») : 8/700,
  /// [AppColors.textSecondary] (`V3Perso.dc.html:133`, ticket Project #7 #420).
  /// Ligne de 9, comme [skillAbility] : le navigateur arrondit l'interligne
  /// naturel.
  static TextStyle get saveLabel => body(
    fontSize: 8,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textSecondary,
    height: 9 / 8,
  );

  /// Valeur d'un jet de sauvegarde : 13/800, interligne 1,2.
  static TextStyle get saveValue => body(
    fontSize: 13,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.2,
  );

  /// Abréviation d'une caractéristique (« FOR ») : 8,5/700,
  /// [AppColors.textSecondary] (`#6B4226`).
  static TextStyle get abilityLabel => body(
    fontSize: 8.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Valeur d'une caractéristique : 21/800, interligne 1.
  ///
  /// Interligne réparti dessus et dessous comme dans les planches, ici et dans
  /// [modifierPill], [levelLabel] et [levelValue] (ticket Project #7 #420) :
  /// Flutter remonterait ce chiffre de 1 dp.
  static TextStyle get abilityValue => body(
    fontSize: 21,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Pastille de modificateur de caractéristique : 10/800, interligne 1,5
  /// (`line-height:15px`), [AppColors.abilityModifierPillText] (`#4A3120`,
  /// modificateur positif ou nul ; le négatif passe en [AppColors.accentBrick]
  /// au point d'usage).
  static TextStyle get modifierPill => body(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.5,
    color: AppColors.abilityModifierPillText,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Libellé « NIV. » de l'anneau de portrait : 7/700, interlettrage 0,5,
  /// interligne 1 ([minBodyFontSize]), [AppColors.woodDark] (`#3E2415`).
  static TextStyle get levelLabel => body(
    fontSize: 7,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    height: 1,
    color: AppColors.woodDark,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Valeur du niveau dans l'anneau de portrait : 17/800, interligne 1.
  static TextStyle get levelValue => body(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Pastille de PV sous le portrait : 13,5/800.
  static TextStyle get hpPill => body(
    fontSize: 13.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Badge de PV temporaires : 9,5/700.
  static TextStyle get tempHpBadge => body(
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Puce d'action (« Repos », « Histoire ») : 11/700,
  /// [AppColors.textSecondary] (`#6B4226`, `V3Perso.dc.html:120`).
  static TextStyle get actionChip => body(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Nom de la classe principale dans sa pastille : 11/700,
  /// [AppColors.woodDark] (`FicheV2Multi.dc.html:41`, ticket Project #7 #420).
  static TextStyle get classPillName => body(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.woodDark,
    height: workSansNormalLineHeight,
  );

  /// Nom d'une classe secondaire dans sa pastille : 11/600,
  /// [AppColors.abilityModifierPillText] (`#4A3120`,
  /// `FicheV2Multi.dc.html:45`, ticket Project #7 #420).
  static TextStyle get classPillNameSecondary => classPillName.copyWith(
    fontWeight: FontWeight.w600,
    color: AppColors.abilityModifierPillText,
  );

  /// Niveau dans le rond d'une pastille de classe : 9,5/800
  /// (`FicheV2Multi.dc.html:42`, ticket Project #7 #420). Couleur donnée au
  /// point d'usage.
  static TextStyle get classPillLevel => body(
    fontSize: 9.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Pastille de filtre (T7) : 10,5/700, [AppColors.textSecondary]
  /// (`#6B4226` ; l'état actif passe en [AppColors.woodDark] au point
  /// d'usage).
  static TextStyle get filterChip => body(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Nom du personnage dans l'en-tête bois : 16/800, interligne 1,15,
  /// [AppColors.textOnWood] (`#F3E6C8`).
  static TextStyle get headerName => body(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1.15,
    color: AppColors.textOnWood,
  );

  /// Sous-titre de l'en-tête bois (race · classe · niveau) : 11/400,
  /// [AppColors.textOnWoodMuted] (`#D9C39A`).
  static TextStyle get headerSub => body(
    fontSize: 11,
    letterSpacing: 0,
    color: AppColors.textOnWoodMuted,
    height: workSansNormalLineHeight,
  );

  /// Sous-titre d'une fenêtre : 11,5/400, [AppColors.textMuted].
  static TextStyle get sheetSubtitle => body(
    fontSize: 11.5,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: workSansNormalLineHeight,
  );

  /// Texte d'aide d'une fenêtre : 12/400, interligne 1,5,
  /// [AppColors.abilityModifierPillText] (`#4A3120`,
  /// `V3SheetRepos.dc.html:307`, ticket Project #7 #417).
  ///
  /// Interligne réparti dessus et dessous comme dans les planches, ici et dans
  /// les autres styles de fenêtre à interligne large.
  static TextStyle get sheetBody => body(
    fontSize: 12,
    letterSpacing: 0,
    height: 1.5,
    color: AppColors.abilityModifierPillText,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Aide discrète d'une fenêtre, sous un contrôle : 11/400,
  /// [AppColors.textMuted] (`V3SheetRepos.dc.html:314`, ticket Project #7
  /// #417).
  static TextStyle get sheetHint => body(
    fontSize: 11,
    letterSpacing: 0,
    color: AppColors.textMuted,
    height: workSansNormalLineHeight,
  );

  /// Sous-titre d'un groupe de lignes dans une fenêtre (« Guerrier (d10) »,
  /// « Non disponibles à ce repos : ») : 11/700, [AppColors.textMuted]
  /// (ticket Project #7 #417, sans équivalent sur les planches).
  static TextStyle get sheetGroupTitle =>
      sheetHint.copyWith(fontWeight: FontWeight.w700);

  /// Texte d'une note de fenêtre (`SheetNote`) : 11/400, interligne 1,35
  /// (ticket Project #7 #417, sans équivalent sur les planches).
  static TextStyle get sheetNote => body(
    fontSize: 11,
    letterSpacing: 0,
    height: 1.35,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Description sous le titre d'une ligne de fenêtre : 10,5/400, interligne
  /// 1,35, [AppColors.textMuted] (`V3SheetEtats.dc.html:305`, ticket Project
  /// #7 #417).
  static TextStyle get sheetRowDetail => body(
    fontSize: 10.5,
    letterSpacing: 0,
    height: 1.35,
    color: AppColors.textMuted,
  ).copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// Libellé d'une tuile d'information : 8,5/700, interlettrage 0,3,
  /// [AppColors.textSecondary] (`V3SheetRepos.dc.html:308`, ticket Project #7
  /// #417).
  static TextStyle get infoTileLabel => body(
    fontSize: 8.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
    height: workSansNormalLineHeight,
  );

  /// Valeur d'une tuile d'information : 12,5/700 (`V3SheetRepos.dc.html:308`,
  /// ticket Project #7 #417).
  static TextStyle get infoTileValue => body(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Montant saisi dans une fenêtre : 30/800 (`V3SheetPV.dc.html:310`, ticket
  /// Project #7 #417).
  static TextStyle get amountValue => body(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Valeur d'un compteur en capsule : 18/800, interligne 1
  /// (`V3DeLibre.dc.html:339`, ticket Project #7 #417).
  static TextStyle get compactStepperValue => body(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1,
  );

  /// Résultat d'un dé dans une fenêtre : 13/700 (ticket Project #7 #417, sans
  /// équivalent sur les planches).
  static TextStyle get dieResult => body(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Montant d'un bouton de saisie rapide (« −5 », « +1 ») : 11,5/800.
  static TextStyle get quickAmount => body(
    fontSize: 11.5,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Ligne d'aperçu d'un changement de PV (« 31 PV → 23 PV », centrée,
  /// `V3SheetPV.dc.html:314`) : 12,5/400. Pas pour une description, dont
  /// l'interligne est de 1,55 (`V3SheetObjet.dc.html:203`).
  static TextStyle get previewLine =>
      body(fontSize: 12.5, letterSpacing: 0, height: workSansNormalLineHeight);

  /// Entrée de menu : 13/700.
  static TextStyle get menuItem => body(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Nom dans un bloc d'identité : 15/800.
  static TextStyle get identityName => body(
    fontSize: 15,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Niveau d'une classe : 19/800, interligne 1.
  static TextStyle get classLevelValue => body(
    fontSize: 19,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1,
  );

  /// Surtitre du lancer de dé (« JET DE SAUVEGARDE ») : 10/700,
  /// interlettrage 2,2, [AppColors.diceOverline] (`#C9A25A`).
  static TextStyle get diceOverline => body(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.2,
    color: AppColors.diceOverline,
    height: workSansNormalLineHeight,
  );

  /// Libellé de la rangée de bonus du dé : 9,5/700, interlettrage 2.
  static TextStyle get diceBonusLabel => body(
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 2,
    height: workSansNormalLineHeight,
  );

  /// Valeur d'une tuile de bonus du dé : 17/800, interligne 1.
  static TextStyle get diceTileValue => body(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1,
  );

  /// Libellé d'une tuile de bonus du dé : 10/600.
  static TextStyle get diceTileLabel => body(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Somme détaillée du jet (« 14 + 2 + 3 ») : 14/700.
  static TextStyle get diceSum => body(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: workSansNormalLineHeight,
  );

  /// Ligne de mode sous le résultat (« Mode normal ») : 10,5/400,
  /// [AppColors.diceDetail] (`#B08C5E`).
  static TextStyle get diceDetail => body(
    fontSize: 10.5,
    letterSpacing: 0,
    color: AppColors.diceDetail,
    height: workSansNormalLineHeight,
  );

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
