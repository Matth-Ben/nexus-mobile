import 'package:flutter/material.dart';

/// Palette de couleurs de "Nexus JDR — Personnages", tokens issus de
/// `docs/cahier-des-charges/10-design-system.md` section 1.
///
/// Ne jamais coder une couleur en dur ailleurs dans l'app : passer par ces
/// constantes (ou par [AppTheme] pour les usages sémantiques Material comme
/// `colorScheme`/`textTheme`).
abstract final class AppColors {
  // Parchemin.
  static const Color parchmentBg = Color(0xFFF3E6C8);
  static const Color parchmentCard = Color(0xFFFBF3E0);
  static const Color parchmentCardAlt = Color(0xFFEADFC3);

  // Bois.
  static const Color woodDark = Color(0xFF3E2415);
  static const Color woodMedium = Color(0xFF6B4226);
  static const Color woodLight = Color(0xFF8A5A34);
  static const Color woodDeepBgStart = Color(0xFF241609);
  static const Color woodDeepBgEnd = Color(0xFF5A3C26);

  // Accents.
  static const Color goldStart = Color(0xFFE6B73A);
  static const Color goldEnd = Color(0xFFC9962C);
  static const Color accentBrick = Color(0xFFA13D2B);
  static const Color accentTeal = Color(0xFF3F7364);
  static const Color accentBlue = Color(0xFF5A7FA1);
  static const Color accentViolet = Color(0xFF7A6CA8);

  /// Texte/valeurs sur fond teinté violet (ticket Project #7 #348, point 5 :
  /// pastille d'état et bouton "+ état", valeur `#4F4379` extraite du fichier
  /// source de la maquette — `FicheV2Multi5.dc.html.html:161-186`). Distincte
  /// d'[accentViolet] (la bordure/le point, plus clairs) : la maquette
  /// n'utilise JAMAIS [accentViolet] pour du texte directement (contraste
  /// insuffisant sur [conditionAccentBackground]).
  static const Color accentVioletDark = Color(0xFF4F4379);

  /// Fond des pastilles d'état et de leur bouton d'ajout (ticket Project #7
  /// #348, point 5, même source) — UNE SEULE couleur pour tous les types de
  /// conditions (le mapping par catégorie D&D introduit au ticket #346 était
  /// une invention sans base dans la maquette, retiré par ce correctif).
  static const Color conditionAccentBackground = Color(0xFFEFE6F6);

  /// Accent "consommable" (ticket Project #7 "Icônes par catégorie d'objet +
  /// catégories manquantes", 11/12/2026) — badge de catégorie d'un objet
  /// personnalisé de type `consommable`
  /// (`domain/inventory_category_rules.dart`). Contraste vérifié par
  /// `direction-artistique` : 4,53:1 sur [parchmentCard].
  static const Color accentGreen = Color(0xFF4F7A3D);

  /// Accent "trésor", même ticket que [accentGreen] — badge de catégorie
  /// d'un objet personnalisé de type `tresor`. Contraste vérifié : 5,08:1 sur
  /// [parchmentCard].
  static const Color accentRose = Color(0xFFA14B6B);

  // Texte.
  static const Color textPrimary = Color(0xFF2B1A10);
  static const Color textSecondary = Color(0xFF6B4226);
  static const Color textMuted = Color(0xFF8A5A34);
  static const Color textOnWood = Color(0xFFF3E6C8);
  static const Color textOnWoodMuted = Color(0xFFD9C39A);

  // Jauge de PV.
  static const Color hpHealthyStart = Color(0xFF4D8A5F);
  static const Color hpHealthyEnd = Color(0xFF2F6B42);
  static const Color hpCautionStart = Color(0xFFD99A3E);
  static const Color hpCautionEnd = Color(0xFFB57A22);
  static const Color hpCriticalStart = Color(0xFFA13D2B);
  static const Color hpCriticalEnd = Color(0xFF7A2A1C);

  // Jauge (PV) — voir design système section 3 "Jauge (PV / XP)" (la
  // variante XP de cette section a été retirée de l'app mobile, ticket
  // Project #7 #341 ; ces deux couleurs de piste restent utilisées par la
  // jauge PV).
  static const Color gaugeTrack = Color(0xFFE0D2AB);
  static const Color gaugeTrackBorder = Color(0xFFA08862);

  /// Séparateur vertical entre le bouton "Repos" et le reste de la ligne
  /// d'états (ticket Project #7 #348, point 4 — `FicheV2Multi5
  /// .dc.html.html:163`) : couleur sans équivalent exact parmi les tokens
  /// déjà définis ci-dessus (plus claire que [gaugeTrackBorder]/[woodLight],
  /// qui partagent tous deux une teinte plus sombre) — pas une approximation,
  /// la seule autre occurrence de cette teinte dans la maquette (bordure des
  /// cartes/tuiles) reste hors périmètre de ce ticket.
  static const Color dividerMuted = Color(0xFFC9B28A);

  /// Ombre portée nette (zéro flou) des cercles de caractéristique (ticket
  /// Project #7 #348, point 6 — `FicheV2Multi5.dc.html.html:159` :
  /// `box-shadow: 0 2px 0 #d8c6a0`). Voir `AppShadows.hardPop`.
  static const Color abilityCircleShadow = Color(0xFFD8C6A0);

  /// Fond d'une case maîtrisée de la grille "Jets de sauvegarde" (ticket
  /// Project #7 #350, point 6 — `FicheV2.dc.html.html:140-165` :
  /// `background:#fdf0cf`). Aucun token existant ne correspond (plus clair
  /// que [statusUnconsciousBackground]/[alertBannerBackground], même
  /// famille de tons or/ambre que [goldEnd], sa bordure associée).
  static const Color savingThrowProficientBackground = Color(0xFFFDF0CF);

  /// Texte des pastilles de bonus/malus de caractéristique (ticket Project
  /// #7 #350, point 1 — `FicheV2Multi5.dc.html.html:120` : `color:#4a3120`),
  /// pour un modificateur positif ou nul. Distincte de [textSecondary]
  /// (`#6B4226`, utilisée par erreur avant ce correctif) et de [textPrimary]
  /// (`#2B1A10`) : aucun token existant ne correspond exactement à cette
  /// teinte. Le modificateur négatif reste en [accentBrick] (nuance
  /// distinctive déjà en place avant ce ticket, non remise en cause par le
  /// fichier source — qui ne montre qu'un exemple positif).
  static const Color abilityModifierPillText = Color(0xFF4A3120);

  /// Fond du "Bandeau d'alerte inline" (design système section 4) : "Utilisé
  /// pour signaler un champ d'import XML non reconnu ou une erreur de
  /// saisie". Premier usage à l'étape 7/9 "Équipement de départ" de
  /// l'assistant de création (budget d'achat dépassé).
  static const Color alertBannerBackground = Color(0xFFFDECE0);

  /// Fond de la pilule de statut "INCONSCIENT" (recettage direction-
  /// artistique du 13/09) — distinct du fond partagé [alertBannerBackground]
  /// désormais réservé à "MORT" (les deux statuts utilisaient jusqu'ici les
  /// mêmes tokens, jugé insuffisamment distinctif sur l'onglet "Membres" de
  /// l'écran "Groupe").
  static const Color statusUnconsciousBackground = Color(0xFFFBEBCB);

  /// Bordure/texte de la pilule "INCONSCIENT" — nuance ambre volontairement
  /// plus foncée que [goldEnd] (jugé insuffisamment contrasté pour du texte
  /// sur [statusUnconsciousBackground]), tout en restant dans la même
  /// famille de tons or/ambre que le reste de la palette.
  static const Color statusUnconsciousAccent = Color(0xFFA5721E);

  /// Fond du badge "EN MAIN" (set d'armes actif, ticket Project #7 #369,
  /// chantier "Fiche V3") — extrait directement de la maquette source
  /// `V3Perso.dc.html`/`V3PersoSuite.dc.html` (copie locale du chef de
  /// projet, `background:#e3efe9`) plutôt que deviné : au moment de ce
  /// ticket, la copie locale de `10-design-system.md` (`docs/cahier-des-
  /// charges/`, resynchronisée manuellement depuis claude.ai) ne porte pas
  /// encore ces 2 tokens teal malgré le ticket #366/la demande de Matthias
  /// du 21/12/2026 qui les dit déjà rédigés côté projet claude.ai — à
  /// vérifier/aligner par le chef de projet lors de la prochaine
  /// resynchronisation. Bordure : [accentTeal] (`#3F7364`, valeur déjà
  /// identique dans la maquette).
  static const Color activeSlotBadgeBackground = Color(0xFFE3EFE9);

  /// Texte du badge "EN MAIN" — voir [activeSlotBadgeBackground] pour le
  /// contexte/la source (`color:#2c5548`).
  static const Color activeSlotBadgeText = Color(0xFF2C5548);

  /// Fond mat désaturé de la variante "MORT" de la carte membre (recettage
  /// direction-artistique du 13/09) — voir `_DeadMemberCard` de
  /// `features/groups/presentation/widgets/group_members_tab_body.dart`.
  static const Color deadCardBackground = Color(0xFFE8E3D8);

  // Fiche V3 (ticket Project #7 #415, T14 de
  // `docs/audit-maquettes-fiche-v3.md`) : valeurs lues dans les planches
  // Claude Design. Les autres teintes des planches (#E0D2AB, #D9C39A,
  // #C9B28A, #FDF0CF, #4A3120) existent déjà ci-dessus.

  /// Séparateur de 1 px entre deux lignes d'une liste (T3 de l'audit,
  /// `border-bottom:1px solid #e6d9b6`), plus clair que [dividerMuted].
  static const Color rowDivider = Color(0xFFE6D9B6);

  /// Texte d'invite d'un champ vide (« Rechercher une compétence ») et
  /// contour d'une puce de maîtrise vide (`V3Apt.dc.html`) : alias de
  /// [gaugeTrackBorder] (`#A08862`), même teinte dans les planches.
  static const Color placeholder = gaugeTrackBorder;

  /// Bordure d'une pastille pleine en [accentBlue] (compteur de compagnon,
  /// `V3Compagnon.dc.html`, `border:1.5px solid #33526e`).
  static const Color accentBlueDark = Color(0xFF33526E);

  /// Fond des tuiles de bonus et des faces sombres du dé plein écran (T12 de
  /// l'audit, `V3DeAvant.dc.html`, `#24150A`).
  static const Color diceTileBg = Color(0xFF24150A);

  /// Teinte la plus sombre du dé plein écran : fin du dégradé du fond, filet
  /// intérieur des tuiles de bonus et liseré du jeton central (`#170C05`).
  static const Color diceFrameDeep = Color(0xFF170C05);

  /// Début (centre) du dégradé du fond du dé plein écran (`#3A2212`).
  static const Color diceFrameCenter = Color(0xFF3A2212);

  /// Surtitre du lancer de dé (« JET DE SAUVEGARDE »), `#C9A25A`.
  static const Color diceOverline = Color(0xFFC9A25A);

  /// Chiffre en police pixel dessiné sur les faces du dé, `#F6D77A`.
  static const Color diceFaceText = Color(0xFFF6D77A);

  /// Étincelles carrées d'un coup critique (`V3DeCritique.dc.html`),
  /// `#FFF1B8`.
  static const Color diceCritSpark = Color(0xFFFFF1B8);

  /// Icône d'une tuile de bonus et faces dorées du dé critique, `#B98725`.
  static const Color diceBonusIcon = Color(0xFFB98725);

  /// Texte atténué du lancer de dé : libellé « ÉCARTÉ » du dé non retenu
  /// (avantage) et signes « + » du détail du calcul, `#8A6A45`.
  static const Color diceMuted = Color(0xFF8A6A45);

  /// Ligne de mode sous le résultat (« Mode normal », « Avantage : le
  /// meilleur des deux dés », « 2 dés à 6 faces »), `#B08C5E`.
  static const Color diceDetail = Color(0xFFB08C5E);

  /// Échec critique du lancer de dé (valeur, contour du dé, libellé et dé
  /// naturel dans le détail), `#E0705A` : rouge éclairci lisible sur fond
  /// sombre, distinct d'[accentBrick] (fond parchemin).
  static const Color diceFailure = Color(0xFFE0705A);

  /// Piste du sélecteur segmenté sur fond sombre (ticket Project #7 #417,
  /// `V3DeAvant.dc.html:345`, `rgba(0,0,0,0.35)`).
  static const Color darkSegmentedTrack = Color(0x59000000);

  /// Fond d'un bouton secondaire sur fond sombre (ticket Project #7 #417,
  /// `V3DeResultat.dc.html:345`, `rgba(0,0,0,0.3)`).
  static const Color darkSecondaryButton = Color(0x4D000000);

  /// Voile derrière une fenêtre de la Fiche V3 (ticket Project #7 #417,
  /// `V3SheetPV.dc.html:294`, `rgba(20,12,6,0.55)`).
  static const Color sheetBarrier = Color(0x8C140C06);

  /// Ombre diffuse d'une fenêtre de la Fiche V3 (ticket Project #7 #417,
  /// `V3SheetPV.dc.html:295`, `rgba(0,0,0,0.35)`), voir `AppShadows.sheet`.
  /// Même valeur que [darkSegmentedTrack], rôle distinct.
  static const Color sheetShadow = Color(0x59000000);

  /// Fond d'un message de l'app (ticket Project #7 #419,
  /// `MainActionsRapides.dc.html:104`, `#2b1a10`). Même valeur que
  /// [textPrimary], rôle distinct.
  static const Color snackBarBg = Color(0xFF2B1A10);

  // Bouton primaire : ombre portée basse ("effet pressable").
  static const Color primaryButtonShadow = Color(0xFF7A4D1F);

  /// Ombre portée diffuse de la carte personnage (voir design système
  /// section 4, composant "Carte personnage" : "... ombre portée diffuse.").
  /// La valeur exacte n'y est pas chiffrée ; extension raisonnable en
  /// attendant confirmation du design system, comme documenté pour
  /// [textOnWoodMuted] sur l'écran de connexion.
  static const Color cardDiffuseShadow = Color(0x33000000);

  /// Fond dégradé des écrans "scène" (voir section 6 du design système :
  /// connexion, liste des personnages, récapitulatifs ponctuels).
  static const LinearGradient sceneBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [woodDeepBgStart, woodDeepBgEnd],
  );

  /// Dégradé du bouton primaire (voir section 4 du design système).
  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [goldStart, goldEnd],
  );
}
