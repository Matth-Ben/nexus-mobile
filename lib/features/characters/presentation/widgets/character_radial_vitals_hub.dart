import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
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

/// Côté d'un cercle de caractéristique (66×66, spec visuelle).
const double _kAbilityCircleSize = 66;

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
/// `CharacterAbilityScoreGrid` (tous deux encore utilisés tels quels par
/// `SharedCharacterViewScreen`, non touché par ce ticket — seul
/// `CharacterAbilityScoreGrid` y est réutilisé, `CharacterIdentityCard` et
/// `CharacterVitalsCard` ont été retirés, leur seul appelant étant cet
/// onglet).
///
/// Centre : portrait rond + anneau PV (3 seuils, voir [_gradientColorsFor])
/// + cadre bois + bulle de niveau superposée (tap -> [onTapClasses], ouvre
/// `showCharacterClassesSheet` — seul point d'entrée vers la montée de
/// niveau depuis cet onglet, y compris pour un personnage mono-classe) +
/// pastille PV flottante (tap -> [onTapAdjustHp]). 6 cercles de
/// caractéristiques, 3 de part et d'autre du centre (interprétation : la
/// spec visuelle ne donne pas de coordonnées pixel exactes pour cette
/// disposition "autour" du centre — ce choix en colonnes gauche/droite
/// garantit l'absence de chevauchement à toute largeur d'écran, à valider
/// par `direction-artistique` après implémentation comme prévu par le
/// critère d'acceptation du ticket).
class CharacterRadialVitalsHub extends StatelessWidget {
  const CharacterRadialVitalsHub({
    required this.detail,
    required this.onTapPortrait,
    required this.onTapAdjustHp,
    required this.onTapClasses,
    this.hpActionsDisabled = false,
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
  /// niveau ni les cercles de caractéristiques.
  final bool hpActionsDisabled;

  @override
  Widget build(BuildContext context) {
    final abilityCards = [
      for (final def in abilityScoreDefinitions)
        _AbilityCircle(
          definition: def,
          score: detail.abilityScores[def.key] ?? 10,
        ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  abilityCards[0],
                  const SizedBox(height: AppSpacing.sm),
                  abilityCards[1],
                  const SizedBox(height: AppSpacing.sm),
                  abilityCards[2],
                ],
              ),
            ),
            _CentralHub(
              detail: detail,
              onTapPortrait: onTapPortrait,
              onTapAdjustHp: hpActionsDisabled ? null : onTapAdjustHp,
              onTapClasses: onTapClasses,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  abilityCards[3],
                  const SizedBox(height: AppSpacing.sm),
                  abilityCards[4],
                  const SizedBox(height: AppSpacing.sm),
                  abilityCards[5],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CentralHub extends StatelessWidget {
  const _CentralHub({
    required this.detail,
    required this.onTapPortrait,
    required this.onTapAdjustHp,
    required this.onTapClasses,
  });

  final CharacterDetail detail;
  final VoidCallback onTapPortrait;
  final VoidCallback? onTapAdjustHp;
  final VoidCallback onTapClasses;

  @override
  Widget build(BuildContext context) {
    final ratio = detail.hpRatio;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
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
              Positioned(
                top: 6,
                right: 6,
                child: _LevelBubble(
                  level: detail.totalLevel,
                  onTap: onTapClasses,
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HpPill(detail: detail, onTap: onTapAdjustHp),
              if (detail.temporaryHp > 0) ...[
                const SizedBox(height: AppSpacing.xs),
                _TemporaryHpChip(amount: detail.temporaryHp),
              ],
              if (detail.currentHp == 0) ...[
                const SizedBox(height: AppSpacing.xs),
                const ZeroHpIndicator(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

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
    canvas.drawCircle(
      center,
      _kHpRingRadius,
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

/// Bulle de niveau (44×44, dégradé gold existant) superposée en haut-droite
/// du composite — tap -> `showCharacterClassesSheet` (seul point d'entrée
/// vers la montée de niveau depuis cet onglet, y compris en mono-classe).
/// "NIV." en police body (pas display) — décision de Matthias du
/// 12/12/2026, plancher 11px — valeur en body 800 avec `FittedBox` pour
/// tenir sur 2 chiffres sans déborder de la bulle.
class _LevelBubble extends StatelessWidget {
  const _LevelBubble({required this.level, required this.onTap});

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
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            key: const Key('characterLevelBubble'),
            width: _kLevelBubbleSize,
            height: _kLevelBubbleSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryButtonGradient,
              border: Border.all(color: AppColors.woodLight, width: 1.5),
            ),
            // `FittedBox` sur TOUTE la colonne (pas seulement le numéro) :
            // avec la métrique réelle de `WorkSans`, "NIV." (11px) + le
            // numéro (16px) dépassent légèrement les ~41dp disponibles dans
            // la bulle (44dp - bordure) — débordement vertical constaté en
            // test de widget. `BoxFit.scaleDown` ne réduit que si besoin,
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
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.woodDark,
                    ),
                  ),
                  Text(
                    '$level',
                    style: AppTypography.body(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.woodDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille PV flottante en pilule sous l'anneau — cœur coloré selon le
/// seuil (voir [_solidColorFor], jamais le texte directement, même
/// rationale de contraste que `character_inventory_stat_boxes_row.dart`) +
/// valeur "{current} / {max}" — clé `Key('characterHpPill')` pour les tests
/// de widget (le libellé visible "POINTS DE VIE" de l'ancien
/// `CharacterVitalsCard` n'existe plus dans ce nouveau design, seulement en
/// sémantique, voir [Semantics.label]).
class _HpPill extends StatelessWidget {
  const _HpPill({required this.detail, required this.onTap});

  final CharacterDetail detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = _solidColorFor(detail.hpRatio);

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
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.favorite, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          // Plafonné à x1,6 (`AppTypography.maxVitalsValueScaleFactor`,
          // décision du 10/11/2026) — même borne que l'ancienne
          // `CharacterVitalsCard._VitalsValueText` : la pastille n'est pas
          // dans une zone défilante (elle vit dans la `Row` du composite
          // radial, entre les 2 colonnes de caractéristiques), donc sans
          // plafond un agrandissement extrême du texte système pourrait la
          // faire déborder de l'espace restant entre les colonnes.
          Text(
            '${detail.currentHp} / ${detail.maxHp}',
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: AppTypography.maxVitalsValueScaleFactor),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      label:
          '${l10n.characterVitalsCardHpLabel} : '
          '${detail.currentHp} / ${detail.maxHp}',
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

class _TemporaryHpChip extends StatelessWidget {
  const _TemporaryHpChip({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.accentTeal, width: 1),
      ),
      child: Text(
        AppLocalizations.of(context)!
            .characterVitalsCardTemporaryHpChip(amount),
        style: AppTypography.body(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.accentTeal,
        ),
      ),
    );
  }
}

/// Cercle de caractéristique (66×66, forme CIRCULAIRE partout — décision de
/// Matthias du 12/12/2026, résout l'incohérence mono/multiclasse des
/// maquettes) : réutilise tel quel le mapping icône/couleur de
/// `ability_score_definitions.dart`. Modificateur en pastille flottante
/// SOUS le cercle (plutôt qu'inline comme l'ancienne
/// `CharacterAbilityScoreGrid`) — tap sur le cercle -> `showDiceRollSheet`,
/// comportement inchangé (voir la documentation de classe de
/// `character_ability_score_grid.dart::_AbilityScoreCard` pour le
/// rationale de ce jet toujours disponible, sans bonus de maîtrise).
class _AbilityCircle extends StatelessWidget {
  const _AbilityCircle({required this.definition, required this.score});

  final AbilityScoreDefinition definition;
  final int score;

  @override
  Widget build(BuildContext context) {
    final modifier = AbilityScoreRules.abilityModifier(score);

    return Column(
      mainAxisSize: MainAxisSize.min,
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
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    definition.icon,
                    size: 18,
                    color: definition.accentColor,
                  ),
                  Text(
                    definition.abbreviation.toUpperCase(),
                    style: AppTypography.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$score',
                      style: AppTypography.body(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.parchmentCardAlt,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.woodLight),
          ),
          child: Text(
            SignedModifierFormatter.format(modifier),
            style: AppTypography.body(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: modifier < 0
                  ? AppColors.accentBrick
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
