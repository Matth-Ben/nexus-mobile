import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/portrait_frame.dart';
import '../../../../core/widgets/zero_hp_indicator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../character_creation/domain/ability_score_definitions.dart';
import '../../../character_creation/domain/ability_score_rules.dart';
import '../../domain/character_detail.dart';
import '../../domain/signed_modifier_formatter.dart';
import 'dice_roll_sheet.dart';

/// Rayon/épaisseur des 3 anneaux concentriques du composite radial — repris
/// tels quels de la spec visuelle direction-artistique (ticket Project #7
/// #340) : piste de fond 94,5r, anneau PV 87r/11 épaisseur, cadre bois 80r.
/// Le portrait (77r, voir [_kPortraitDiameter]) vient par-dessus, au centre.
const double _kTrackRadius = 94.5;
const double _kTrackStroke = 3;
const double _kHpRingRadius = 87;
const double _kHpRingStroke = 11;
const double _kFrameRadius = 80;
const double _kFrameStroke = 3;
const double _kPortraitDiameter = 154; // 77r.

/// Côté du canevas carré des anneaux (centré), assez grand pour contenir la
/// piste de fond (94,5r + sa moitié d'épaisseur) avec une marge.
const double _kRingCanvasSize = 200;

/// Côté de la bulle de niveau (44×44, spec visuelle).
const double _kLevelBubbleSize = 44;

/// Offset (dx, dy) du centre de la bulle de niveau par rapport au centre de
/// l'anneau de PV — correctif direction-artistique (ticket Project #7,
/// recettage #340) : l'ancien `Positioned(top: 6, right: 6)` dans
/// [_RingAndPortrait] plaçait son centre à (dx=+72, dy=-72), trop proche du
/// cercle de caractéristique INT (dx=+112.5, dy=-81.7, rayon 33 — voir
/// [_kAbilityOffsets]) : distance 41,7px < 55px (somme des rayons 22+33),
/// d'où le chevauchement qui masquait "NIV." derrière le cercle INT (peint
/// après dans le `Stack`, voir `CharacterRadialVitalsHub.build`). Un 1er
/// correctif (recettage #340, `dx=+50`/`dy=-115`) avait replacé la bulle
/// au-dessus de l'anneau mais décalée côté INT — 2e correctif (ticket Project
/// #7 #346, point 1, comparaison directe à la maquette "FicheV2Multi") :
/// recentrée (`dx=0`) et rapprochée de l'anneau (`dy=-98`, contre -115). Sans
/// collision avec aucun cercle de caractéristique : à dx=0, l'écart
/// horizontal avec FOR/INT (dx=±112,5) reste 112,5px, largement au-dessus du
/// seuil de collision 55px (somme des rayons 22+33) quel que soit dy — y
/// compris après le ticket #348 (point 1) qui ramène [_kAbilityCircleSize]
/// à sa valeur pixel-exacte de 66×66 (rayon 33, comme ci-dessus), après le
/// passage transitoire à 72×72 au ticket #346. Ajustement directionnel
/// validé par comparaison visuelle réelle sur émulateur (voir le rapport de
/// ce correctif), pas une valeur réextraite pixel-exacte d'une maquette.
const double _kLevelBubbleOffsetX = 0;
const double _kLevelBubbleOffsetY = -98;

/// Côté d'un cercle de caractéristique — 66×66 (ticket Project #7 #348,
/// point 1 : valeur pixel-exacte extraite du fichier source de la maquette,
/// `FicheV2Multi5.dc.html.html:159` : `width:66px; height:66px`). Le
/// passage à 72×72 au ticket #346 (point 2) était une sur-correction basée
/// sur une capture d'écran approximative — 66px est la valeur réelle de la
/// maquette, pas une régression à corriger à nouveau plus tard.
const double _kAbilityCircleSize = 66;
const double _kAbilityCircleHalf = _kAbilityCircleSize / 2;

/// Offsets des 6 cercles de caractéristique relatifs au centre de l'anneau
/// de PV — coordonnées exactes fournies par `direction-artistique` (ticket
/// Project #7 #340, correctif disposition radiale), vérifiées identiques
/// sur les 3 états de maquette (mono-classe PV haut, PV bas, multiclasse) :
/// `FicheV2.dc.html.html:90-119`, `FicheV2Classes.dc.html.html:107-148`,
/// `FicheV2PVBas.dc.html.html:90+`. Même disposition dans les 3 états, pas
/// une variante par état. Valeurs en pixels de l'artboard source (390px de
/// large) utilisées telles quelles, cohérent avec le reste de ce fichier
/// (rayons d'anneaux, diamètre du portrait) qui ne redimensionne jamais ses
/// constantes selon la largeur d'écran.
const double _kAbilityOffsetXTopBottom = 112.5;
const double _kAbilityOffsetYTopBottom = 81.7;
const double _kAbilityOffsetXMiddle = 139;

/// Offsets (dx, dy) des 6 cercles dans l'ordre [abilityScoreDefinitions] :
/// les 3 premiers (FOR/DEX/CON) à gauche de haut en bas, les 3 derniers
/// (INT/SAG/CHA) à droite de haut en bas — même ordre que l'ancienne
/// disposition en colonnes, seule la géométrie change.
const List<Offset> _kAbilityOffsets = [
  Offset(-_kAbilityOffsetXTopBottom, -_kAbilityOffsetYTopBottom),
  Offset(-_kAbilityOffsetXMiddle, 0),
  Offset(-_kAbilityOffsetXTopBottom, _kAbilityOffsetYTopBottom),
  Offset(_kAbilityOffsetXTopBottom, -_kAbilityOffsetYTopBottom),
  Offset(_kAbilityOffsetXMiddle, 0),
  Offset(_kAbilityOffsetXTopBottom, _kAbilityOffsetYTopBottom),
];

/// Largeur du canevas englobant (anneau + 6 cercles) : 2x la distance du
/// centre de l'anneau au bord extérieur du cercle le plus éloigné
/// (cercles du milieu, offset X le plus grand).
const double _kHubCanvasWidth =
    (_kAbilityOffsetXMiddle + _kAbilityCircleHalf) * 2;

/// Espace supplémentaire au-dessus de la marge ci-dessus pour que le haut de
/// la bulle de niveau (centre à [_kLevelBubbleOffsetY] du centre de l'anneau,
/// moins son demi-côté) ne soit jamais rogné par le `Stack` intérieur
/// (`Clip.hardEdge` par défaut) — correctif direction-artistique (ticket
/// Project #7, recettage #340), même rationale que
/// [_kAbilityModifierOverlapExtraHeight] pour les cercles du bas.
const double _kLevelBubbleTopExtraPadding = 26;

/// Marge au-dessus de l'anneau PV : les cercles du haut dépassent le bord
/// supérieur de l'anneau (94,5r de piste + leur propre rayon), il faut donc
/// un espace avant le canevas de l'anneau plutôt que de les laisser déborder
/// du canevas englobant — et [_kLevelBubbleTopExtraPadding] en plus pour la
/// bulle de niveau, désormais au-dessus de l'anneau plutôt qu'à son bord
/// (voir [_kLevelBubbleOffsetY]).
const double _kRingCanvasTopPadding =
    (_kAbilityOffsetYTopBottom + _kAbilityCircleHalf) -
    (_kRingCanvasSize / 2) +
    _kLevelBubbleTopExtraPadding;

/// Dépassement de la pastille de bonus/malus sous le bord bas de CHAQUE
/// cercle de caractéristique ([_AbilityCircle]) — ticket Project #7 #350,
/// point 1 : la pastille est désormais SUPERPOSÉE au cercle (`Positioned`
/// dans un `Stack` interne à [_AbilityCircle], `bottom: -8`, voir ce
/// widget), pas un élément de flux séparé comme avant ce correctif (d'où
/// l'ancien `_kAbilityModifierExtraHeight` de 28, retiré par ce correctif —
/// taillé pour un `SizedBox` + une puce en flux normal, bien plus haut que
/// ce simple dépassement de 8px). À ajouter à la hauteur du canevas
/// englobant pour que celle des
/// cercles du bas (les plus bas, voir [_kHubCanvasHeight]) ne soit jamais
/// rognée par le `Stack` englobant (`clipBehavior` par défaut
/// `Clip.hardEdge`) — la pastille elle-même n'est jamais rognée par SON
/// propre `Stack` interne (`Clip.none`), seul le canevas englobant compte
/// ici.
const double _kAbilityModifierOverlapExtraHeight = 8;

/// Bas des cercles de caractéristique du bas (ce sont eux qui dépassent le
/// plus, vérifié par le calcul : 112,5+81,7+33 > anneau 94,5r + marge) + le
/// dépassement de leur pastille de bonus/malus.
const double _kAbilityCirclesBottomExtent =
    _kRingCanvasTopPadding +
    (_kRingCanvasSize / 2) +
    _kAbilityOffsetYTopBottom +
    _kAbilityCircleHalf +
    _kAbilityModifierOverlapExtraHeight;

/// Marge de sécurité sous le bas de la pastille PV flottante ([_HpPillArea],
/// voir [_kHpPillAreaBottomExtent]) — même rationale que
/// [_kAbilityModifierOverlapExtraHeight] : un peu d'espace transparent en
/// trop en bas du canevas est invisible, une pastille rognée ne l'est pas.
/// Généreuse à dessein car ce contenu reste dynamique (icône + valeur PV +
/// badge PV temp. optionnel + [ZeroHpIndicator] optionnel sous la pastille,
/// voir [_HpPillArea.build]), contrairement aux cercles de caractéristique
/// (contenu fixe).
const double _kHpPillAreaExtraHeight = 56;

/// Bas de la pastille PV flottante dans le canevas englobant — ticket
/// Project #7 #350, point 3 : repositionnée en `Positioned` DANS ce canevas
/// (voir [CharacterRadialVitalsHub.build]), à `top: _kRingCanvasTopPadding +
/// _kRingCanvasSize - 16` (chevauchement de 16px avec le bas de l'anneau PV,
/// valeur exacte du fichier source de la maquette — voir la documentation
/// de ce ticket), donc ce bas = ce même `top` + la marge de sécurité
/// ci-dessus.
const double _kHpPillAreaBottomExtent =
    _kRingCanvasTopPadding + _kRingCanvasSize - 16 + _kHpPillAreaExtraHeight;

/// Hauteur du canevas englobant : le plus grand des deux dépassements sous
/// le centre de l'anneau PV — les cercles de caractéristique du bas (voir
/// [_kAbilityCirclesBottomExtent]) OU la pastille PV flottante (voir
/// [_kHpPillAreaBottomExtent], désormais DANS ce même canevas depuis le
/// ticket Project #7 #350 point 3, contre un `Transform.translate` fixe
/// hors canevas avant ce correctif).
const double _kHubCanvasHeight =
    _kAbilityCirclesBottomExtent > _kHpPillAreaBottomExtent
    ? _kAbilityCirclesBottomExtent
    : _kHpPillAreaBottomExtent;

/// Centre de l'anneau PV dans le canevas englobant.
const double _kRingCenterX = _kHubCanvasWidth / 2;
const double _kRingCenterY = _kRingCanvasTopPadding + (_kRingCanvasSize / 2);

/// Centre de la bulle de niveau dans le canevas englobant (coordonnées non
/// mises à l'échelle) — dérivé directement de [_kLevelBubbleOffsetX]/
/// [_kLevelBubbleOffsetY] relatifs au centre de l'anneau ([_kRingCenterX]/
/// [_kRingCenterY]), même mécanique que le placement visuel de la bulle
/// (voir la boucle `for` de `CharacterRadialVitalsHub.build`). Sert
/// uniquement au calcul de l'alignement de sa zone de tap fixe ci-dessous.
const double _kLevelBubbleCenterXInHub = _kRingCenterX + _kLevelBubbleOffsetX;
const double _kLevelBubbleCenterYInHub = _kRingCenterY + _kLevelBubbleOffsetY;

/// Alignement (`Alignment`, [-1,1]) de la zone de tap fixe (44×44,
/// [_LevelBubbleTapTarget]) de la bulle de niveau à l'intérieur du canevas
/// englobant — correctif direction-artistique (ticket Project #7 #340,
/// repli 320dp) : le `FittedBox` du canevas ne met à l'échelle QUE le
/// visuel de la bulle ([_LevelBubble]), jamais sa zone de tap, qui reste
/// fixe à 44×44 quel que soit le facteur d'échelle appliqué. Calculé pour
/// superposer EXACTEMENT le centre de cette zone à celui de la bulle
/// visuelle à l'échelle 1 (écrans offrant ≥344dp, `_kHubCanvasWidth` — passé
/// transitoirement à 350dp pendant l'agrandissement des cercles de
/// caractéristique au ticket Project #7 #346 point 2, revenu à 344dp au
/// ticket #348 point 1 qui ramène les cercles à leur taille pixel-exacte,
/// cas standard sans réduction) via la même formule que
/// `RenderPositionedBox` (`Align`) : `(1+a)/2 * (taille dispo - taille
/// enfant)`, résolue pour `a` à partir du centre visé. En dessous de
/// 344dp disponibles (cas 320dp, voir le test dédié), un léger écart de
/// superposition apparaît (la formule est calibrée pour l'échelle 1, pas
/// pour toutes les échelles) mais reste largement couvert par les 44×44 de
/// la zone de tap — vérifié par test aux deux largeurs plutôt que supposé.
const double _kLevelBubbleTapAlignX =
    2 *
        ((_kLevelBubbleCenterXInHub - (_kLevelBubbleSize / 2)) /
            (_kHubCanvasWidth - _kLevelBubbleSize)) -
    1;
const double _kLevelBubbleTapAlignY =
    2 *
        ((_kLevelBubbleCenterYInHub - (_kLevelBubbleSize / 2)) /
            (_kHubCanvasHeight - _kLevelBubbleSize)) -
    1;

/// Seuil de remplissage PV (vert/orange/rouge) — mêmes bornes que l'ancien
/// `CharacterVitalsCard._HpGauge._gradientFor` (fichier retiré par ce
/// chantier, ticket #340 : son contenu PV/caractéristiques/identité est
/// repris par ce composite radial). Exposé (pas privé) pour que la pastille
/// PV flottante colore son icône cœur avec le MÊME seuil que l'anneau,
/// jamais une 2e lecture de [CharacterDetail.hpRatio] divergente.
enum HpVisualThreshold { healthy, caution, critical }

HpVisualThreshold _thresholdFor(double ratio) {
  if (ratio > 0.5) return HpVisualThreshold.healthy;
  if (ratio >= 0.25) return HpVisualThreshold.caution;
  return HpVisualThreshold.critical;
}

/// Les 2 couleurs de dégradé pour [ratio] — reproduit EXACTEMENT les 3
/// seuils de l'ancien `_HpGauge._gradientFor` (jamais les couleurs
/// approximées d'un export SVG brut).
(Color, Color) _gradientColorsFor(double ratio) {
  switch (_thresholdFor(ratio)) {
    case HpVisualThreshold.healthy:
      return (AppColors.hpHealthyStart, AppColors.hpHealthyEnd);
    case HpVisualThreshold.caution:
      return (AppColors.hpCautionStart, AppColors.hpCautionEnd);
    case HpVisualThreshold.critical:
      return (AppColors.hpCriticalStart, AppColors.hpCriticalEnd);
  }
}

/// Couleur "pleine" (la plus saturée des 2 du dégradé) pour [ratio] — utilisée
/// par la pastille PV flottante (icône cœur), jamais pour du texte directement
/// (risque de contraste sur `parchmentCard`, même précédent documenté sur
/// `character_inventory_stat_boxes_row.dart`).
Color _solidColorFor(double ratio) => _gradientColorsFor(ratio).$2;

/// Composite radial de l'onglet "Personnage" (ticket Project #7 #340) :
/// remplace `CharacterIdentityCard` (portrait) + la partie
/// portrait/PV/caractéristiques de `CharacterVitalsCard`/
/// `CharacterAbilityScoreGrid` (ces 3 widgets ont été retirés, leur seul
/// appelant étant cet onglet). Depuis le ticket Project #7 #361, ce composite
/// est aussi réutilisé À L'IDENTIQUE par `SharedCharacterViewScreen` (vue
/// partagée/MJ en lecture seule d'un AUTRE joueur, via
/// `CharacterPersonnageTabBody`) — `CharacterAbilityScoreGrid` (grille de
/// caractéristiques séparée, pas les cercles radiaux) a été supprimée à
/// cette occasion, n'ayant alors plus aucun appelant.
///
/// Centre : portrait rond + anneau PV (3 seuils, voir [_gradientColorsFor])
/// + cadre bois + bulle de niveau superposée (tap -> [onTapClasses], ouvre
/// `showCharacterClassesSheet` — seul point d'entrée vers la montée de
/// niveau depuis cet onglet, y compris pour un personnage mono-classe) +
/// pastille PV flottante (tap -> [onTapAdjustHp]). 6 cercles disposés en
/// `Stack` autour de l'anneau, aux offsets exacts fournis par
/// `direction-artistique` (voir [_kAbilityOffsets] et consorts) — pas une
/// colonne gauche/droite indépendante : la géométrie vient de la maquette,
/// validée identique sur les 3 états (mono PV haut, PV bas, multiclasse) ET
/// sur l'onglet "Équip." (voir [outerCircles]).
///
/// [outerCircles] (ticket Project #7 #370, "extraction partagée" plutôt
/// qu'une 2e duplication de ce bloc — voir le rapport de ce ticket pour le
/// rationale) : `null` (défaut, tout appelant antérieur à ce ticket) rend
/// les 6 cercles de caractéristiques habituels ([abilityScoreDefinitions]) ;
/// `CharacterEquipmentRadialHub` (onglet "Équip.") passe ses propres 6
/// cercles d'équipement à la place, pour réutiliser EXACTEMENT ce même bloc
/// central (portrait/anneau PV/bulle de niveau/pastille PV) et la même
/// géométrie des 6 positions — jamais une 2e formule de positionnement, voir
/// la doc de classe de `domain/equipment_radial_resolver.dart
/// ::EquipmentRadialResolver`. Doit alors contenir
/// EXACTEMENT 6 éléments, dans le même ordre que [_kAbilityOffsets] (colonne
/// gauche haut/milieu/bas, puis colonne droite haut/milieu/bas) — un nombre
/// différent est un bug de l'appelant (`assert`, jamais vérifié en prod).
class CharacterRadialVitalsHub extends StatelessWidget {
  const CharacterRadialVitalsHub({
    required this.detail,
    required this.onTapPortrait,
    required this.onTapAdjustHp,
    required this.onTapClasses,
    this.hpActionsDisabled = false,
    this.outerCircles,
    super.key,
  });

  final CharacterDetail detail;
  final VoidCallback onTapPortrait;

  /// Ouvre la feuille d'ajustement PV détaillée — tap sur la pastille PV
  /// flottante (voir [_HpPill]), `null` si [hpActionsDisabled].
  final VoidCallback onTapAdjustHp;

  /// Ouvre `showCharacterClassesSheet` — tap sur la bulle de niveau, voir
  /// `character_detail_screen.dart`.
  final VoidCallback onTapClasses;

  /// Voir `CharacterVitalsCard.hpActionsDisabled` (documentation reprise à
  /// l'identique) — désactive uniquement la pastille PV, jamais la bulle de
  /// niveau ni les 6 cercles.
  final bool hpActionsDisabled;

  /// Voir la doc de classe ci-dessus — `null` = les 6 cercles de
  /// caractéristiques habituels.
  final List<Widget>? outerCircles;

  @override
  Widget build(BuildContext context) {
    final circles =
        outerCircles ??
        [
          for (final def in abilityScoreDefinitions)
            _AbilityCircle(
              definition: def,
              score: detail.abilityScores[def.key] ?? 10,
            ),
        ];
    assert(
      circles.length == _kAbilityOffsets.length,
      'outerCircles doit contenir exactement ${_kAbilityOffsets.length} '
      'éléments (un par position de _kAbilityOffsets), reçu '
      '${circles.length}.',
    );

    // `Stack` englobant le `FittedBox` (non-positionné, détermine seul la
    // taille du `Stack` — un `Positioned.fill` n'y participe jamais, voir
    // `RenderStack`) + la zone de tap fixe de la bulle de niveau
    // (`Positioned.fill` + `Align`, voir [_kLevelBubbleTapAlignX]) :
    // correctif direction-artistique (ticket #340, repli 320dp) pour que
    // cette zone garde 44×44dp indépendamment de l'échelle que le
    // `FittedBox` applique au visuel. Simple `Stack` (pas de `Column`
    // englobant) depuis le ticket Project #7 #350 point 3 : la pastille PV
    // flottante vit désormais DANS ce `Stack` (voir plus bas), elle n'est
    // plus un 2e enfant de flux séparé après lui.
    //
    // `alignment: Alignment.topCenter` — correctif ticket Project #7 #354,
    // point 1 : ce widget est utilisé dans un `ListView`
    // (`character_detail_screen.dart`) qui impose une largeur TIGHT au
    // `Stack` (voir `RenderStack.performLayout`, le `width` final retient
    // `constraints.minWidth`, pas seulement la taille du plus grand enfant
    // non positionné). Le `FittedBox` ci-dessous, lui, ne s'étire jamais
    // au-delà de sa largeur naturelle `_kHubCanvasWidth` (344dp, voir
    // `RenderFittedBox.performLayout` : sa taille est `constraints.
    // constrain(child.size)`, pas `constraints.biggest`) — sans alignement
    // explicite (défaut `AlignmentDirectional.topStart`), il restait donc
    // collé à gauche dès que la largeur disponible dépasse 344dp (la
    // quasi-totalité des écrans, le repli 320dp mis à part : en dessous de
    // 344dp disponibles, le `FittedBox` est de toute façon réduit à la
    // largeur disponible exacte par son `scaleDown`, d'où l'absence de ce
    // bug sur l'ancien test 320dp). Seul le centrage HORIZONTAL compte ici
    // (le vertical n'a aucun effet : toutes les positions verticales sont
    // déjà fixées via `Positioned`/`Transform` à l'intérieur du
    // `FittedBox`) ; le `Positioned.fill` de la zone de tap de la bulle de
    // niveau n'est pas affecté par cet alignement (il ne s'applique jamais
    // aux enfants pleinement positionnés, voir `RenderStack`).
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // `FittedBox(scaleDown)` : le canevas (anneau + 6 cercles) a une
        // largeur fixe (`_kHubCanvasWidth`, 344dp — passée
        // transitoirement à 350dp pendant l'agrandissement des cercles au
        // ticket Project #7 #346 point 2, revenue à 344dp au ticket #348
        // point 1) qui excède la largeur disponible sur un écran 320dp
        // (320 - 2x `AppSpacing.lg` = 276dp, contrainte d'écran minimal
        // suivie partout ailleurs dans ce dépôt, voir
        // `roll_damage_link_test.dart`) — sans ça, les contraintes
        // tight du `ListView` englobant comprimeraient le `SizedBox` et
        // les cercles déborderaient du `Stack` intérieur (rognés par
        // son `clipBehavior` par défaut `Clip.hardEdge`), correctif
        // direction-artistique (ticket #340). `scaleDown` ne réduit que
        // si besoin (aucun effet au-delà de 344dp disponibles).
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: _kHubCanvasWidth,
            height: _kHubCanvasHeight,
            child: Stack(
              children: [
                Positioned(
                  top: _kRingCanvasTopPadding,
                  left: _kRingCenterX - (_kRingCanvasSize / 2),
                  child: _RingAndPortrait(
                    detail: detail,
                    onTapPortrait: onTapPortrait,
                  ),
                ),
                for (var i = 0; i < circles.length; i++)
                  Positioned(
                    left:
                        _kRingCenterX +
                        _kAbilityOffsets[i].dx -
                        _kAbilityCircleHalf,
                    top:
                        _kRingCenterY +
                        _kAbilityOffsets[i].dy -
                        _kAbilityCircleHalf,
                    child: circles[i],
                  ),
                // Bulle de niveau (visuel seul, voir [_LevelBubble]) :
                // positionnée ici, au même niveau que les 6 cercles de
                // caractéristiques ci-dessus (même mécanique
                // `Positioned`, mise à l'échelle par le même
                // `FittedBox` englobant) — correctif direction-
                // artistique (ticket Project #7, recettage #340) :
                // n'est plus un enfant de [_RingAndPortrait] (son ancien
                // `Positioned(top/right)` chevauchait le cercle INT, voir
                // [_kLevelBubbleOffsetX]).
                Positioned(
                  left:
                      _kRingCenterX +
                      _kLevelBubbleOffsetX -
                      (_kLevelBubbleSize / 2),
                  top:
                      _kRingCenterY +
                      _kLevelBubbleOffsetY -
                      (_kLevelBubbleSize / 2),
                  child: _LevelBubble(level: detail.totalLevel),
                ),
                // Pastille PV flottante (+ PV temp., + indicateur 0 PV)
                // — ticket Project #7 #350, point 3 : repositionnée ICI,
                // DANS ce même `Stack`/`FittedBox` (comme les 6 cercles
                // et la bulle de niveau ci-dessus), avec un `top` dérivé
                // de la géométrie réelle de l'anneau PV plutôt qu'un
                // `Transform.translate` fixe appliqué hors du
                // `FittedBox` (voir [_kHpPillAreaBottomExtent] pour le
                // calcul, qui garantit que [_kHubCanvasHeight] ne la
                // rogne jamais) — elle suit désormais exactement la même
                // mise à l'échelle que l'anneau à toutes les largeurs
                // d'écran, y compris sous 344dp (repli 320dp).
                Positioned(
                  top: _kRingCanvasTopPadding + _kRingCanvasSize - 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _HpPillArea(
                      detail: detail,
                      onTapAdjustHp: hpActionsDisabled ? null : onTapAdjustHp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Align(
            alignment: const Alignment(
              _kLevelBubbleTapAlignX,
              _kLevelBubbleTapAlignY,
            ),
            child: _LevelBubbleTapTarget(
              level: detail.totalLevel,
              onTap: onTapClasses,
            ),
          ),
        ),
      ],
    );
  }
}

/// Anneau PV + portrait — géométrie fixe (200×200, voir
/// [_kRingCanvasSize]), placée dans le canevas englobant de
/// [CharacterRadialVitalsHub] via [_kRingCanvasTopPadding]/[_kRingCenterX].
/// Ne porte plus la pastille PV ni ses puces (voir [_HpPillArea]) : ce
/// découpage permet au canevas englobant (anneau + 6 cercles de
/// caractéristiques) d'avoir une taille entièrement déterministe, pendant
/// que la zone PV sous l'anneau reste dimensionnée dynamiquement par son
/// propre contenu (puce PV temp., indicateur 0 PV), comme avant ce
/// chantier. Ne porte plus non plus la bulle de niveau ([_LevelBubble],
/// visuel) ni son geste de tap ([_LevelBubbleTapTarget]) : la bulle
/// chevauchait le cercle de caractéristique INT à cet emplacement
/// (correctif direction-artistique, ticket Project #7, recettage #340) —
/// son visuel vit désormais au même niveau que les 6 cercles dans le
/// `Stack` de [CharacterRadialVitalsHub.build] (voir
/// [_kLevelBubbleOffsetX]/[_kLevelBubbleOffsetY]), sa zone de tap fixe
/// 44×44dp reste superposée en dehors du `FittedBox` comme avant (repli
/// 320dp).
class _RingAndPortrait extends StatelessWidget {
  const _RingAndPortrait({required this.detail, required this.onTapPortrait});

  final CharacterDetail detail;
  final VoidCallback onTapPortrait;

  @override
  Widget build(BuildContext context) {
    final ratio = detail.hpRatio;

    return SizedBox(
      width: _kRingCanvasSize,
      height: _kRingCanvasSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(_kRingCanvasSize, _kRingCanvasSize),
            painter: _HpRingsPainter(ratio: ratio),
          ),
          GestureDetector(
            key: const Key('characterPortraitTap'),
            onTap: onTapPortrait,
            child: PortraitFrame(
              portraitUrl: detail.portraitUrl,
              size: _kPortraitDiameter,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastille PV flottante + indicateur 0 PV sous l'anneau — extrait de
/// l'ancien `_CentralHub` (voir [_RingAndPortrait]) pour garder une hauteur
/// dynamique indépendante du canevas englobant déterministe anneau/cercles.
///
/// Le badge PV temp. vit désormais DANS la pastille PV elle-même (voir
/// [_HpPill]/[_TemporaryHpBadge], ticket Project #7 #348 point 3 : le
/// fichier source de la maquette, `FicheV2.dc.html.html:84-88`, montre une
/// seule pastille contenant cœur + valeur + badge, jamais deux pastilles
/// séparées côte à côte comme l'avait introduit le ticket #346 point 4) ;
/// seul l'indicateur 0 PV reste sur sa propre ligne sous cette pastille.
class _HpPillArea extends StatelessWidget {
  const _HpPillArea({required this.detail, required this.onTapAdjustHp});

  final CharacterDetail detail;
  final VoidCallback? onTapAdjustHp;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HpPill(detail: detail, onTap: onTapAdjustHp),
        if (detail.currentHp == 0) ...[
          const SizedBox(height: AppSpacing.xs),
          const ZeroHpIndicator(),
        ],
      ],
    );
  }
}

/// Peintre des 3 anneaux concentriques (piste de fond, anneau PV, cadre
/// bois) — voir [_kTrackRadius]/[_kHpRingRadius]/[_kFrameRadius].
///
/// L'anneau PV (voir [_kHpRingRadius]) est un ARC proportionnel à [ratio]
/// (ticket Project #7 #350, point 2 — recoupement de 3 fichiers source de
/// la maquette, PV hauts/bas/multiclasse : dans les 3 cas,
/// `arc_rempli / circonférence_totale ≈ ratio`, à l'arrondi près), PAS un
/// cercle complet recoloré selon le seuil comme avant ce correctif (qui ne
/// reflétait donc jamais la proportion réelle de PV restants, seulement leur
/// seuil de couleur). Démarre à midi (`-pi/2`, `transform="rotate(-90 96
/// 96)"` dans le fichier source) et tourne dans le sens horaire (`sweepAngle`
/// positif — convention de `Canvas.drawArc`, axe des Y vers le bas). La
/// piste de fond ([_kTrackRadius]) et le cadre bois ([_kFrameRadius]) restent
/// des cercles complets, inchangés par ce correctif.
class _HpRingsPainter extends CustomPainter {
  const _HpRingsPainter({required this.ratio});

  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    canvas.drawCircle(
      center,
      _kTrackRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kTrackStroke
        ..color = AppColors.gaugeTrack,
    );

    final (start, end) = _gradientColorsFor(ratio);
    final ringRect = Rect.fromCircle(center: center, radius: _kHpRingRadius);
    final clampedRatio = ratio.clamp(0, 1).toDouble();
    canvas.drawArc(
      ringRect,
      -math.pi / 2,
      2 * math.pi * clampedRatio,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kHpRingStroke
        ..shader = SweepGradient(colors: [start, end, start])
            .createShader(ringRect),
    );

    canvas.drawCircle(
      center,
      _kFrameRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kFrameStroke
        ..color = AppColors.woodLight,
    );
  }

  @override
  bool shouldRepaint(covariant _HpRingsPainter oldDelegate) =>
      oldDelegate.ratio != ratio;
}

/// Bulle de niveau (44×44, dégradé gold existant) superposée au-dessus de
/// l'anneau (voir [_kLevelBubbleOffsetX]/[_kLevelBubbleOffsetY], correctif
/// direction-artistique ticket Project #7 recettage #340 : ne chevauche plus
/// le cercle de caractéristique INT) — purement visuelle : le geste de tap
/// (->
/// `showCharacterClassesSheet`, seul point d'entrée vers la montée de
/// niveau depuis cet onglet, y compris en mono-classe) et la sémantique
/// d'accessibilité vivent désormais dans [_LevelBubbleTapTarget], superposé
/// par [CharacterRadialVitalsHub] en dehors du `FittedBox` qui met à
/// l'échelle ce visuel (correctif direction-artistique, ticket #340, repli
/// 320dp : une zone de tap mise à l'échelle avec le visuel descendrait sous
/// le plancher de 44dp sur un écran de 320dp de large). [ExcludeSemantics]
/// évite que ses `Text` ("NIV.", la valeur) soient annoncés séparément par
/// un lecteur d'écran, en plus du nœud sémantique de
/// [_LevelBubbleTapTarget]. "NIV." en police body (pas display) — décision
/// de Matthias du 12/12/2026 (plancher 11px), **annulée pour ce libellé
/// précis** par le ticket Project #7 #352 (point 1, spec direction-
/// artistique sourcée sur `FicheV2.dc.html.html:79` : `font-size:7px`) :
/// "NIV." revient à 7px, valeur pixel-exacte de la maquette. Le chiffre de
/// niveau est en body 800 avec `FittedBox` pour tenir sur 2 chiffres sans
/// déborder de la bulle.
class _LevelBubble extends StatelessWidget {
  const _LevelBubble({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExcludeSemantics(
      child: Container(
        key: const Key('characterLevelBubble'),
        width: _kLevelBubbleSize,
        height: _kLevelBubbleSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.primaryButtonGradient,
          border: Border.all(color: AppColors.woodDark, width: 2.5),
          // Ombre "à décalage net" (ticket Project #7 #348, point 6 —
          // `FicheV2.dc.html.html:78` : `box-shadow:0 2px 0 #3e2415`) :
          // absente avant ce correctif, alors que la maquette source en
          // porte une sur la bulle de niveau au même titre que la pastille
          // PV (voir [_HpPill]).
          boxShadow: AppShadows.levelAndHpPill,
        ),
        // `FittedBox` sur TOUTE la colonne (pas seulement le numéro) : gardé
        // par précaution après le retour de "NIV." à 7px (ticket #352,
        // point 1) même si la colonne ne devrait plus avoir à être réduite
        // d'une mesure significative pour tenir dans les ~41dp disponibles
        // (44dp - bordure) — `BoxFit.scaleDown` ne réduit que si besoin,
        // aucun changement visuel au-delà de ce qui déborderait sinon.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.characterLevelBubbleAbbreviation,
                style: AppTypography.body(
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                  color: AppColors.woodDark,
                ),
              ),
              Text(
                '$level',
                style: AppTypography.body(
                  fontSize: level.toString().length >= 2 ? 15 : 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zone de tap fixe (44×44dp) de la bulle de niveau, superposée par
/// [CharacterRadialVitalsHub] au-dessus du `FittedBox` (via
/// `Positioned.fill` + `Align(_kLevelBubbleTapAlignX, _kLevelBubbleTapAlignY)`,
/// voir ces constantes) — correctif direction-artistique (ticket Project #7
/// #340, repli 320dp) : sur un écran de 320dp de large, le `FittedBox`
/// réduit le canevas entier (anneau + 6 cercles) à l'échelle, ce qui
/// ferait descendre la bulle de niveau (44dp à l'échelle 1, le plus petit
/// élément tapable du composite) sous le plancher d'accessibilité de
/// 44dp — plutôt que de sortir son VISUEL du `FittedBox` (ce qui romprait
/// sa proportion avec le reste du canevas, contraire à la maquette), seule
/// cette zone de tap, invisible, reste fixe à 44×44dp quelle que soit
/// l'échelle appliquée au visuel ([_LevelBubble]). `HitTestBehavior.opaque`
/// : capte le tap même si l'utilisateur touche un pixel transparent de ce
/// carré (pas seulement le disque doré visible dessous, qui peut être plus
/// petit à l'échelle réduite).
class _LevelBubbleTapTarget extends StatelessWidget {
  const _LevelBubbleTapTarget({required this.level, required this.onTap});

  final int level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label:
          '${l10n.characterLevelBubbleAbbreviation} $level, '
          '${l10n.characterClassesSheetTitle}',
      child: SizedBox(
        key: const Key('characterLevelBubbleTapTarget'),
        width: _kLevelBubbleSize,
        height: _kLevelBubbleSize,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap),
      ),
    );
  }
}

/// Pastille PV flottante en pilule sous l'anneau — cœur coloré selon le
/// seuil (voir [_solidColorFor]) + valeur "{current} / {max}" + badge PV
/// temp. ([_TemporaryHpBadge], uniquement si `temporaryHp > 0`), tous les
/// trois DANS le même conteneur (ticket Project #7 #348, point 3 : le
/// fichier source de la maquette, `FicheV2.dc.html.html:84-88`, montre une
/// pastille fusionnée — le ticket #346 point 4 l'avait scindée en 2
/// pastilles côte à côte, ce qui ne correspond à aucun `box-shadow`/cadre
/// réel de la maquette) — clé `Key('characterHpPill')` pour les tests de
/// widget (le libellé visible "POINTS DE VIE" de l'ancien
/// `CharacterVitalsCard` n'existe plus dans ce nouveau design, seulement en
/// sémantique, voir [Semantics.label]). En seuil
/// [HpVisualThreshold.critical] (spec visuelle, correctif direction-
/// artistique ticket #340), le chiffre de PV actuel est AUSSI coloré en
/// [AppColors.accentBrick] (pas seulement l'icône cœur) — fond
/// `parchmentCard` sous-jacent inchangé, contraste déjà validé pour cette
/// même couleur ailleurs (`ZeroHpIndicator`).
class _HpPill extends StatelessWidget {
  const _HpPill({required this.detail, required this.onTap});

  final CharacterDetail detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ratio = detail.hpRatio;
    final color = _solidColorFor(ratio);
    final isCritical = _thresholdFor(ratio) == HpVisualThreshold.critical;

    final content = Container(
      key: const Key('characterHpPill'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
        // Ombre "à décalage net" (ticket Project #7 #348, point 6) — pas
        // l'ancienne `shadow.element-pop` (ombre diffuse floutée, retirée).
        boxShadow: AppShadows.levelAndHpPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 12 (contre 16, ticket Project #7 #348, point 3) — taille exacte
          // de l'icône cœur dans la maquette fusionnée.
          Icon(Icons.favorite, size: 12, color: color),
          // 6 (contre `AppSpacing.xs`, 4) — écart exact de la maquette entre
          // chaque élément de la pastille fusionnée (`gap:6px`,
          // `FicheV2.dc.html.html:84`).
          const SizedBox(width: 6),
          // Plafonné à x1,6 (`AppTypography.maxVitalsValueScaleFactor`,
          // décision du 10/11/2026) — même borne que l'ancienne
          // `CharacterVitalsCard._VitalsValueText` : la pastille n'est pas
          // dans une zone défilante (elle vit dans la `Row` du composite
          // radial, entre les 2 colonnes de caractéristiques), donc sans
          // plafond un agrandissement extrême du texte système pourrait la
          // faire déborder de l'espace restant entre les colonnes.
          Text(
            // Suffixe "PV" (ticket Project #7 #346, point 3) — la maquette
            // affiche "{current} / {max} PV", pas seulement le nombre.
            l10n.characterRadialHubHpPillValue(detail.currentHp, detail.maxHp),
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isCritical ? AppColors.accentBrick : AppColors.textPrimary,
            ),
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: AppTypography.maxVitalsValueScaleFactor),
          ),
          if (detail.temporaryHp > 0) ...[
            const SizedBox(width: 6),
            _TemporaryHpBadge(amount: detail.temporaryHp),
          ],
        ],
      ),
    );

    // Phrase complète du badge PV temp. ajoutée au label de LA PASTILLE
    // ENTIÈRE (pas sur un `Semantics` imbriqué dans [_TemporaryHpBadge]) :
    // `excludeSemantics: true` ci-dessous supprime le sous-arbre sémantique
    // de TOUS ses descendants, y compris un `Semantics` qu'on y nicherait
    // (vérifié en test de widget — `find.bySemanticsLabel` ne le trouvait
    // plus) — même clé `.arb` que l'ancienne pastille séparée
    // ([AppLocalizations.characterVitalsCardTemporaryHpChip]).
    final label = StringBuffer(
      '${l10n.characterVitalsCardHpLabel} : '
      '${detail.currentHp} / ${detail.maxHp}',
    );
    if (detail.temporaryHp > 0) {
      label.write(
        '. ${l10n.characterVitalsCardTemporaryHpChip(detail.temporaryHp)}',
      );
    }

    return Semantics(
      container: true,
      button: onTap != null,
      label: label.toString(),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: content,
        ),
      ),
    );
  }
}

/// Badge "+N" de PV temporaires, à l'intérieur de [_HpPill] (voir sa
/// documentation de classe) — fond `#5a7fa1`
/// ([AppColors.accentBlue]), texte clair ([AppColors.textOnWood]), radius
/// 8, padding `1px 6px` (`FicheV2.dc.html.html:87`). Affiche seulement
/// "+N" (pas "+N PV temp.") pour tenir dans le gabarit compact de la
/// maquette : la phrase complète reste portée en sémantique, mais sur le
/// label de [_HpPill] (voir sa documentation), PAS ici (purement visuel,
/// sans `Semantics` propre).
class _TemporaryHpBadge extends StatelessWidget {
  const _TemporaryHpBadge({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: AppColors.accentBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '+$amount',
          style: AppTypography.body(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnWood,
          ),
        ),
      ),
    );
  }
}

/// Cercle de caractéristique (voir [_kAbilityCircleSize], forme CIRCULAIRE
/// partout — décision de Matthias du 12/12/2026, résout l'incohérence
/// mono/multiclasse des maquettes) : réutilise tel quel le mapping icône/couleur de
/// `ability_score_definitions.dart`. Modificateur en pastille PILULE
/// superposée (`Positioned` dans un `Stack` interne, `bottom: -8`) au bas du
/// cercle — ticket Project #7 #350, point 1 : valeur pixel-exacte du
/// fichier source de la maquette (`FicheV2Multi5.dc.html.html:120`,
/// répétée pour chaque caractéristique) : `height:18px; border-radius:9px`
/// (une vraie pilule, radius = moitié de la hauteur), chevauchant le bas du
/// cercle de 10px et dépassant de 8px sous lui — contre l'ancien `Container`
/// à peine arrondi (`AppRadius.sm` = 3, quasiment des coins carrés sur 18px
/// de haut) empilé en flux normal SOUS le cercle (2px d'écart, pas de
/// superposition), erreur du ticket #340 jamais corrigée depuis. Tap sur le
/// cercle -> `showDiceRollSheet`, comportement inchangé (voir la
/// documentation de classe de `CharacterSkillsCard` pour le même choix et
/// son rationale : jamais désactivé, un jet de caractéristique brut sans
/// bonus de maîtrise) — la pastille de modificateur n'a elle-même aucun
/// geste propre, comme avant ce correctif.
class _AbilityCircle extends StatelessWidget {
  const _AbilityCircle({required this.definition, required this.score});

  final AbilityScoreDefinition definition;
  final int score;

  @override
  Widget build(BuildContext context) {
    final modifier = AbilityScoreRules.abilityModifier(score);

    // `Clip.none` : la pastille de modificateur (`Positioned(bottom: -8)`
    // ci-dessous) dépasse volontairement du cercle (66×66, voir
    // [_kAbilityCircleSize]) — le `Stack` englobant de
    // `CharacterRadialVitalsHub.build` compense ce dépassement via
    // [_kAbilityModifierOverlapExtraHeight], jamais ce `Stack`-ci qui ne
    // doit surtout pas la rogner lui-même.
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showDiceRollSheet(
              context,
              label: definition.label,
              modifier: modifier,
            ),
            child: Container(
              width: _kAbilityCircleSize,
              height: _kAbilityCircleSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.parchmentCard,
                border: Border.all(
                  color: AppColors.woodLight,
                  width: AppBorders.card,
                ),
                // Ombre "à décalage net" (ticket Project #7 #348, point 6)
                // — pas l'ancienne `shadow.element-pop` (ombre diffuse
                // floutée, retirée).
                boxShadow: AppShadows.abilityCircle,
              ),
              // Icône + abréviation CÔTE À CÔTE (`Row`), puis le score —
              // contre l'empilement vertical des 3 d'avant ce correctif
              // (icône seule, 18dp, au-dessus de l'abréviation) : à 66×66
              // (point 1), cet empilement déborde de ~2dp (3 lignes de
              // texte/icône ne tiennent plus dans les ~62dp intérieurs,
              // bordure déduite) — la maquette source elle-même met icône
              // (10dp) et abréviation (8,5px) sur la MÊME ligne
              // (`FicheV2Multi5.dc.html.html:160` : `gap:3px`), ce qui
              // tient largement et correspond pixel pour pixel à l'exemple
              // de cercle 66×66 qui a servi à fixer [_kAbilityCircleSize].
              //
              // `FittedBox` englobant TOUTE la colonne (bug confirmé en
              // revue de code, ticket Project #7 #361 : ce cercle n'avait
              // jamais été exercé à une échelle de police extrême avant que
              // ce composite ne soit réutilisé sur
              // `shared_character_view_screen.dart`, seul écran à la fois
              // sous `displayScaleFactors`/`displayScaleWidths` ET à monter
              // `CharacterRadialVitalsHub`) — même patron que [_LevelBubble]
              // ci-dessus : un `FittedBox` posé seulement sur la `Row`
              // interne ne suffit PAS, le `Container` ne lui donnant que des
              // contraintes LÂCHES (`Align`/`Center` internes à `Container`,
              // jamais tight) le long de l'axe principal du `Column` — sans
              // borne haute réelle à respecter, `RenderFittedBox` ne réduit
              // alors rien (facteur d'échelle 1), et seule la somme des
              // tailles naturelles de TOUS les enfants du `Column` peut
              // déborder le `Container` 66×66 qui, lui, est bien borné.
              // Envelopper tout le `Column` dans un seul `FittedBox` force sa
              // taille naturelle totale (calculée sans contrainte) à être
              // comparée — et réduite si besoin — à la taille réellement
              // disponible transmise par ce `Container`.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          definition.icon,
                          size: 10,
                          color: definition.accentColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          definition.abbreviation.toUpperCase(),
                          style: AppTypography.body(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$score',
                      style: AppTypography.body(
                        // 21 (ticket Project #7 #348, point 1) — valeur
                        // pixel-exacte extraite du fichier source de la
                        // maquette (`FicheV2Multi5.dc.html.html:159` :
                        // `font-size:21px; font-weight:800`), contre 20 au
                        // ticket #346 point 2 (comparaison depuis une
                        // capture d'écran) et 18 au ticket #340.
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -8,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              key: const Key('characterAbilityModifierPill'),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              // Pas d'`alignment:` ici (ticket Project #7 #356, point 1) :
              // avec un seul enfant `Text` et sans `width:` explicite, un
              // `Container` sans `alignment` se contracte directement sur
              // texte+padding. Un `alignment` non-null forcerait ce
              // `Container` à s'envelopper dans un `Align` interne qui
              // s'étire pour remplir toute la largeur finie (66dp) héritée
              // du `Positioned(left:0,right:0)` + `Center` englobants —
              // c'était la cause de la pastille trop large (≈66dp mesurés,
              // contre ≈30dp/ratio 0,46 attendu sur la maquette).
              decoration: BoxDecoration(
                color: AppColors.parchmentCardAlt,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: AppColors.gaugeTrackBorder,
                  width: 1.5,
                ),
              ),
              child: Text(
                SignedModifierFormatter.format(modifier),
                style: AppTypography.body(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: modifier < 0
                      ? AppColors.accentBrick
                      : AppColors.abilityModifierPillText,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
