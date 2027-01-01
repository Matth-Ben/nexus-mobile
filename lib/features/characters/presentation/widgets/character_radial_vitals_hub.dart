import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ability_glyph.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../core/widgets/zero_hp_indicator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../character_creation/domain/ability_score_definitions.dart';
import '../../../character_creation/domain/ability_score_rules.dart';
import '../../domain/character_detail.dart';
import '../../domain/signed_modifier_formatter.dart';
import 'dice_roll_sheet.dart';

// Géométrie du bloc (`V3Perso.dc.html:52-116`, identique dans `V3Equip.dc.html`,
// ticket Project #7 #420), en dp de la planche. Le canevas est large comme les
// six cercles ; une page de 358 le centre.
const double _kHubWidth = 344;
const double _kHubHeight = 246;
const Offset _kRingCenter = Offset(_kHubWidth / 2, 120);

/// Côté du dessin des anneaux, centré sur [_kRingCenter].
const double _kRingSize = 192;
const double _kTrackRadius = 94.5;
const double _kTrackBorder = 2.5;
const double _kHpRingRadius = 87;
const double _kHpRingStroke = 11;
const double _kFrameRadius = 80;
const double _kFrameBorder = 2;
const double _kPortraitDiameter = 154;

const double _kLevelBubbleSize = 44;

/// Centre du médaillon de niveau : 94 au-dessus de celui de l'anneau.
const Offset _kLevelBubbleCenter = Offset(_kHubWidth / 2, 26);

const double _kHpPillTop = 200;
const double _kHpPillHeight = 28;

/// Largeur maximale de la pastille PV dans le canevas : 4 de marge de chaque
/// côté entre les cercles du bas, séparés de 159.
const double _kHpPillMaxWidth = 151;

/// Écart sous le canevas quand la pastille PV en sort.
const double _kHpPillBelowGap = 6;

const double _kAbilityCircleSize = 66;

/// Centres des six cercles par rapport à [_kRingCenter] : colonne de gauche de
/// haut en bas (FOR, DEX, CON), puis colonne de droite (INT, SAG, CHA).
const List<Offset> _kAbilityOffsets = [
  Offset(-112.5, -81.7),
  Offset(-139, 0),
  Offset(-112.5, 81.7),
  Offset(112.5, -81.7),
  Offset(139, 0),
  Offset(112.5, 81.7),
];

/// Plafond d'agrandissement du texte d'un cercle de caractéristique : au-delà,
/// la pastille de modificateur sortirait du canevas.
const double _kAbilityMaxTextScale = 1.4;

/// Les deux couleurs du dégradé de l'anneau pour [ratio] : vert au-dessus de
/// 50 %, orange jusqu'à 25 %, rouge en dessous.
(Color, Color) _hpColorsFor(double ratio) {
  if (ratio > 0.5) return (AppColors.hpHealthyStart, AppColors.hpHealthyEnd);
  if (!_isCritical(ratio)) {
    return (AppColors.hpCautionStart, AppColors.hpCautionEnd);
  }
  return (AppColors.hpCriticalStart, AppColors.hpCriticalEnd);
}

bool _isCritical(double ratio) => ratio < 0.25;

/// Bloc central des onglets « Perso » et « Équip. » (`V3Perso.dc.html:51-116`,
/// tickets Project #7 #340 et #420) : portrait rond dans son anneau de PV,
/// médaillon de niveau, pastille de PV et six cercles autour. Aussi affiché en
/// lecture seule par la vue partagée/MJ.
///
/// Le bloc mesure 344×246. Sur une page plus étroite, tout le dessin est réduit
/// d'un bloc (0,837 à 320 dp de large) ; les zones de toucher du médaillon et
/// de la pastille gardent 44. À 0 PV, « À 0 PV » s'ajoute sous la pastille et le
/// bloc s'allonge.
///
/// En grande police ([AppTypography.isStackedText]), la pastille de PV passe
/// sous les cercles : entre CON et CHA elle les recouvrirait.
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

  /// Ouvre la fenêtre « Ajuster les PV » au toucher de la pastille de PV, sauf
  /// si [hpActionsDisabled].
  final VoidCallback onTapAdjustHp;

  /// Ouvre la fenêtre « Classes & niveaux » au toucher du médaillon : seul
  /// accès à la montée de niveau depuis cet onglet, y compris avec une seule
  /// classe.
  final VoidCallback onTapClasses;

  /// Rend la pastille de PV inerte (écriture des PV en cours, vue partagée),
  /// sans changer son dessin ni le reste du bloc.
  final bool hpActionsDisabled;

  /// Six cercles de 66×66 à la place des caractéristiques, dans l'ordre de
  /// [_kAbilityOffsets] (poupée d'équipement de l'onglet « Équip. »).
  final List<Widget>? outerCircles;

  @override
  Widget build(BuildContext context) {
    final circles =
        outerCircles ??
        [
          for (final definition in abilityScoreDefinitions)
            _AbilityCircle(
              definition: definition,
              score: detail.abilityScores[definition.key] ?? 10,
            ),
        ];
    assert(
      circles.length == _kAbilityOffsets.length,
      'outerCircles doit contenir exactement ${_kAbilityOffsets.length} '
      'éléments, reçu ${circles.length}.',
    );
    final hpPillBelow = AppTypography.isStackedText(context);

    // Hôte des zones de toucher : l'onglet « Équip. » n'en a pas pour sa page.
    return TapTargetHost(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = math.min(1.0, constraints.maxWidth / _kHubWidth);
          final hpPill = _HpPillArea(
            detail: detail,
            onTap: hpActionsDisabled ? null : onTapAdjustHp,
            canvasScale: hpPillBelow ? null : scale,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _canvas(
                      circles,
                      hpPill: hpPillBelow ? null : hpPill,
                    ),
                  ),
                  // Hors du `FittedBox`, pour garder 44 quand le dessin est
                  // réduit.
                  Positioned(
                    top: math.max(
                      0,
                      _kLevelBubbleCenter.dy * scale - _kLevelBubbleSize / 2,
                    ),
                    left: 0,
                    right: 0,
                    child: Center(
                      child: _LevelBubbleTapTarget(
                        level: detail.totalLevel,
                        onTap: onTapClasses,
                      ),
                    ),
                  ),
                ],
              ),
              if (hpPillBelow) ...[
                const SizedBox(height: _kHpPillBelowGap),
                hpPill,
              ],
            ],
          );
        },
      ),
    );
  }

  /// [hpPill] est `null` quand la pastille est sous le canevas.
  Widget _canvas(List<Widget> circles, {required Widget? hpPill}) => SizedBox(
    width: _kHubWidth,
    child: Stack(
      children: [
        // Hauteur de la planche ; seul [hpPill], à 0 PV, peut l'allonger.
        const SizedBox(width: _kHubWidth, height: _kHubHeight),
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: _kRingCenter,
            width: _kRingSize,
            height: _kRingSize,
          ),
          child: _RingAndPortrait(detail: detail, onTapPortrait: onTapPortrait),
        ),
        for (final (index, circle) in circles.indexed)
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: _kRingCenter + _kAbilityOffsets[index],
              width: _kAbilityCircleSize,
              height: _kAbilityCircleSize,
            ),
            child: circle,
          ),
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: _kLevelBubbleCenter,
            width: _kLevelBubbleSize,
            height: _kLevelBubbleSize,
          ),
          child: _LevelBubble(level: detail.totalLevel),
        ),
        if (hpPill != null)
          Padding(
            padding: const EdgeInsets.only(top: _kHpPillTop),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _kHpPillMaxWidth),
                child: hpPill,
              ),
            ),
          ),
      ],
    ),
  );
}

/// Anneaux et portrait, dans un carré de [_kRingSize].
class _RingAndPortrait extends StatelessWidget {
  const _RingAndPortrait({required this.detail, required this.onTapPortrait});

  final CharacterDetail detail;
  final VoidCallback onTapPortrait;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HpRingsPainter(ratio: detail.hpRatio),
      child: Center(
        child: GestureDetector(
          key: const Key('characterPortraitTap'),
          onTap: onTapPortrait,
          child: ClipOval(
            child: SizedBox.square(
              dimension: _kPortraitDiameter,
              child: _Portrait(url: detail.portraitUrl),
            ),
          ),
        ),
      ),
    );
  }
}

/// Image du personnage, ou la silhouette de la planche sans portrait, pendant
/// le chargement et en cas d'échec.
class _Portrait extends StatelessWidget {
  const _Portrait({required this.url});

  final String? url;

  static const Widget _silhouette = CustomPaint(painter: _SilhouettePainter());

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) return _silhouette;
    return Image.network(
      url,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null ? _silhouette : child,
      errorBuilder: (context, error, stackTrace) => _silhouette,
    );
  }
}

/// Silhouette claire sur un dégradé de bois (`V3Perso.dc.html:56, :62-63`).
/// Peinte dans le carré du portrait, dont le disque la découpe.
class _SilhouettePainter extends CustomPainter {
  const _SilhouettePainter();

  /// Bord du disque du portrait dans le repère 192×192 de la planche.
  static const double _origin = (_kRingSize - _kPortraitDiameter) / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final fill = Paint()..color = AppColors.textOnWoodMuted;
    canvas
      ..drawRect(
        bounds,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.woodDeepBgEnd, AppColors.woodDark],
          ).createShader(bounds),
      )
      ..save()
      ..translate(-_origin, -_origin)
      ..drawCircle(const Offset(96, 80), 23, fill)
      // M44 180c0-40 22-62 52-62s52 22 52 62z
      ..drawPath(
        Path()
          ..moveTo(44, 180)
          ..cubicTo(44, 140, 66, 118, 96, 118)
          ..cubicTo(126, 118, 148, 140, 148, 180)
          ..close(),
        fill,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SilhouettePainter oldDelegate) => false;
}

/// Anneau de PV entre deux disques cernés de [AppColors.woodDark]
/// (`V3Perso.dc.html:55-61`) : [AppColors.gaugeTrack] derrière, le cadre de
/// bois du portrait devant.
///
/// L'arc est proportionnel à [ratio], part de midi et tourne dans le sens
/// horaire ; son dégradé va du bas à gauche vers le haut à droite, comme celui
/// de la planche tourné de −90° avec son cercle.
class _HpRingsPainter extends CustomPainter {
  const _HpRingsPainter({required this.ratio});

  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    void disc(double radius, Color color, double border) => canvas
      ..drawCircle(center, radius, Paint()..color = color)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = border
          ..color = AppColors.woodDark,
      );

    disc(_kTrackRadius, AppColors.gaugeTrack, _kTrackBorder);

    final (start, end) = _hpColorsFor(ratio);
    final ring = Rect.fromCircle(center: center, radius: _kHpRingRadius);
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * ratio.clamp(0, 1).toDouble(),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kHpRingStroke
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [start, end],
        ).createShader(ring),
    );

    disc(_kFrameRadius, AppColors.woodLight, _kFrameBorder);
  }

  @override
  bool shouldRepaint(covariant _HpRingsPainter oldDelegate) =>
      oldDelegate.ratio != ratio;
}

/// Médaillon de niveau (`V3Perso.dc.html:65-68`) : dessin seul, le toucher et
/// le libellé lu sont portés par [_LevelBubbleTapTarget].
class _LevelBubble extends StatelessWidget {
  const _LevelBubble({required this.level});

  /// Au-delà, « NIV. » et les niveaux à deux chiffres passeraient sur le bord
  /// du médaillon, qui ne peut pas grandir.
  static const double _maxTextScale = 1.2;

  final int level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExcludeSemantics(
      child: Container(
        key: const Key('characterLevelBubble'),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.primaryButtonGradient,
          border: Border.all(color: AppColors.woodDark, width: 2.5),
          boxShadow: AppShadows.levelAndHpPill,
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTextScale,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 1,
            children: [
              Text(
                l10n.characterLevelBubbleAbbreviation,
                style: AppTypography.levelLabel,
              ),
              // 15 à deux chiffres (`FicheV2Multi5.dc.html:105`).
              Text(
                '$level',
                style: AppTypography.levelValue.copyWith(
                  fontSize: level >= 10 ? 15 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zone de toucher du médaillon, toujours de 44×44, y compris quand son dessin
/// est réduit avec le reste du bloc.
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
      child: SizedBox.square(
        key: const Key('characterLevelBubbleTapTarget'),
        dimension: _kLevelBubbleSize,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap),
      ),
    );
  }
}

/// Pastille de PV et, à 0 PV, l'état « À 0 PV » centré à 4 dessous.
class _HpPillArea extends StatelessWidget {
  const _HpPillArea({
    required this.detail,
    required this.onTap,
    required this.canvasScale,
  });

  final CharacterDetail detail;

  /// `null` : pastille inerte.
  final VoidCallback? onTap;

  /// Échelle du canevas qui contient la pastille, `null` si elle est dessous.
  final double? canvasScale;

  @override
  Widget build(BuildContext context) {
    final canvasScale = this.canvasScale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TapTargetExtender(
          enabled: onTap != null,
          minSize: kMinTapTargetSize / (canvasScale ?? 1),
          // Dans le canevas, le portrait est juste au-dessus : la zone descend.
          maxAbove: canvasScale == null ? double.infinity : 0,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppTypography.maxTextScaleFactor,
              child: _HpPill(detail: detail, onTap: onTap),
            ),
          ),
        ),
        if (detail.currentHp == 0) ...[
          const SizedBox(height: AppSpacing.xs),
          const ZeroHpIndicator(),
        ],
      ],
    );
  }
}

/// Pastille de PV (`V3Perso.dc.html:69-73`) : cœur de la couleur de l'anneau,
/// « 31 / 38 PV » et, s'il y en a, les PV temporaires. Sous 25 %, le chiffre
/// courant passe aussi en [AppColors.accentBrick].
class _HpPill extends StatelessWidget {
  const _HpPill({required this.detail, required this.onTap});

  final CharacterDetail detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ratio = detail.hpRatio;

    // « 31 » puis « / 38 PV », plus léger : la valeur localisée commence par
    // les PV courants.
    final current = '${detail.currentHp}';
    final value = l10n.characterRadialHubHpPillValue(
      detail.currentHp,
      detail.maxHp,
    );

    final content = Container(
      key: const Key('characterHpPill'),
      constraints: const BoxConstraints(minHeight: _kHpPillHeight),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.woodDark, width: 2.5),
        boxShadow: AppShadows.levelAndHpPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          SheetGlyphIcon(
            SheetGlyph.heart,
            size: 12,
            color: _hpColorsFor(ratio).$2,
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: current,
                  style: _isCritical(ratio)
                      ? const TextStyle(color: AppColors.accentBrick)
                      : null,
                ),
                TextSpan(
                  text: value.replaceFirst(current, ''),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            style: AppTypography.hpPill,
          ),
          if (detail.temporaryHp > 0)
            _TemporaryHpBadge(amount: detail.temporaryHp),
        ],
      ),
    );

    // Les PV temporaires se lisent en toutes lettres avec la pastille, leur
    // badge n'affiche que « +2 ».
    final temporaryHp = detail.temporaryHp > 0
        ? '. ${l10n.characterVitalsCardTemporaryHpChip(detail.temporaryHp)}'
        : '';
    return Semantics(
      container: true,
      button: onTap != null,
      label:
          '${l10n.characterVitalsCardHpLabel} : '
          '${detail.currentHp} / ${detail.maxHp}$temporaryHp',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: content,
        ),
      ),
    );
  }
}

/// « +2 » de PV temporaires dans [_HpPill] (`V3Perso.dc.html:72`).
class _TemporaryHpBadge extends StatelessWidget {
  const _TemporaryHpBadge({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.accentBlue,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '+$amount',
        style: AppTypography.tempHpBadge.copyWith(color: AppColors.textOnWood),
      ),
    );
  }
}

/// Cercle d'une caractéristique (`V3Perso.dc.html:74-80`) : pictogramme et
/// abréviation, valeur, puis le modificateur dans une pastille à cheval sur le
/// bord. Le toucher, sur l'un ou l'autre, lance un jet de caractéristique brut,
/// même en vue partagée ; un lecteur d'écran n'a que le bouton du cercle.
class _AbilityCircle extends StatelessWidget {
  const _AbilityCircle({required this.definition, required this.score});

  final AbilityScoreDefinition definition;
  final int score;

  /// Centre de la pastille de modificateur, 1 au-dessus du bas du cercle. Il ne
  /// bouge pas quand elle grandit avec la police, de 18 à [_pillMaxHeight].
  static const double _pillCenter = _kAbilityCircleSize - 1;
  static const double _pillMinHeight = 18;
  static const double _pillMaxHeight = 24;

  @override
  Widget build(BuildContext context) {
    final modifier = AbilityScoreRules.abilityModifier(score);
    void roll() =>
        showDiceRollSheet(context, label: definition.label, modifier: modifier);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _kAbilityMaxTextScale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: roll,
              child: Container(
                width: _kAbilityCircleSize,
                height: _kAbilityCircleSize,
                padding: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.parchmentCard,
                  border: Border.all(
                    color: AppColors.woodLight,
                    width: AppBorders.card,
                  ),
                  boxShadow: AppShadows.abilityCircle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 3,
                      children: [
                        AbilityGlyph(definition.key, size: 10),
                        Text(
                          definition.abbreviation.toUpperCase(),
                          style: AppTypography.abilityLabel,
                        ),
                      ],
                    ),
                    Text('$score', style: AppTypography.abilityValue),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: _pillCenter - _pillMaxHeight / 2,
            left: 0,
            right: 0,
            height: _pillMaxHeight,
            child: Center(
              // Zone à sa taille : elle sert à la part qui dépasse du cercle.
              child: TapTargetExtender(
                minSize: Size.zero,
                child: GestureDetector(
                  excludeFromSemantics: true,
                  onTap: roll,
                  child: Container(
                    key: const Key('characterAbilityModifierPill'),
                    constraints: const BoxConstraints(
                      minHeight: _pillMinHeight,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.parchmentCardAlt,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.woodLight,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      SignedModifierFormatter.format(modifier),
                      style: AppTypography.modifierPill.copyWith(
                        color: modifier < 0 ? AppColors.accentBrick : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
