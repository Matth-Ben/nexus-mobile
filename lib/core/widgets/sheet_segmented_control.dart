import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'segmented_toggle.dart' show SegmentedToggleOption;
import 'sheet_control_surface.dart';
import 'tap_target_extender.dart';

export 'segmented_toggle.dart' show SegmentedToggleOption;

/// Sélecteur segmenté de la Fiche V3 (T6 de `docs/audit-maquettes-fiche-v3.md`,
/// ticket Project #7 #417) : `V3Apt.dc.html:29-32`,
/// `V3SheetPV.dc.html:303-307`, `V3SheetRepos.dc.html:303-313`. Piste de 40,
/// 2 à 4 segments de 30 à parts égales ; variante sombre de 43 et 34
/// (`V3DeAvant.dc.html:345`).
///
/// - Les libellés ont tous la même taille, 7,5 ou 6,5 selon leur longueur
///   ([_maxRegularCharacters]). Un libellé encore trop long rétrécit dans son
///   segment, sans coupure ; la piste ne change jamais de hauteur.
/// - Zone de tap : chaque segment prend sa part de la piste, bords et écarts
///   compris, sur 44 de haut. Les [tapOverflow] qui dépassent la piste ne
///   répondent que sous un [TapTargetHost] plus haut qu'elle, placé à
///   l'intérieur du défilement s'il y en a un (dette D406).
///
/// Contient un `LayoutBuilder` : ne pas placer sous un `IntrinsicHeight`.
///
/// `SegmentedToggle` reste le composant de la création, de la montée de niveau
/// et, jusqu'au ticket #429, du dé.
class SheetSegmentedControl<T> extends StatelessWidget {
  const SheetSegmentedControl({
    required this.options,
    required this.value,
    required this.onChanged,
    this.surface = SheetControlSurface.parchment,
    super.key,
  }) : assert(
         options.length >= 2 && options.length <= 4,
         '2 à 4 segments : au-delà, des pastilles ou une liste',
       );

  /// Dépassement de la zone de tap au-dessus et au-dessous de la piste claire.
  static const double tapOverflow = 2;

  /// Segments affichés, dans l'ordre.
  final List<SegmentedToggleOption<T>> options;

  /// Valeur du segment actif, `null` : aucun segment actif.
  final T? value;

  /// Appelé avec la valeur du segment tapé, jamais pour le segment déjà actif.
  /// `null` : sélecteur désactivé.
  final ValueChanged<T>? onChanged;

  final SheetControlSurface surface;

  /// Nombre de caractères (le libellé le plus long × le nombre de segments)
  /// jusqu'auquel les libellés sont en 7,5. Les planches montrent 7,5 à 24 et
  /// 6,5 à 33 ; à 28, un libellé en 7,5 tient encore sur un écran de 320.
  static const int _maxRegularCharacters = 28;

  bool get _isCompact {
    final longest = options
        .map((option) => option.label.toUpperCase().characters.length)
        .reduce(math.max);
    return longest * options.length > _maxRegularCharacters;
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final look = _SegmentedLook.of(surface);
    final isCompact = _isCompact;
    const gap = _SegmentedLook.gap;

    return Opacity(
      opacity: onChanged == null ? SheetControlSurface.disabledOpacity : 1,
      // Hôte de ses propres segments : bords et écarts de la piste répondent
      // même sans hôte autour du sélecteur.
      child: TapTargetHost(
        child: Container(
          padding: const EdgeInsets.all(gap),
          decoration: BoxDecoration(
            color: look.trackColor,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: AppColors.woodLight,
              width: look.borderWidth,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final count = options.length;
              final width = (constraints.maxWidth - gap * (count - 1)) / count;
              // Jusqu'au bord de la piste de chaque côté. Entre deux segments,
              // l'hôte choisit le plus proche : l'écart est partagé.
              final tapSize = Size(
                width + 2 * (gap + look.borderWidth),
                kMinTapTargetSize.height,
              );
              return Row(
                spacing: gap,
                children: [
                  for (final option in options)
                    Expanded(
                      child: TapTargetExtender(
                        minSize: tapSize,
                        enabled: onChanged != null,
                        child: _Segment(
                          label: option.label.toUpperCase(),
                          selected: option.value == value,
                          isCompact: isCompact,
                          look: look,
                          onTap: onChanged == null
                              ? null
                              : () {
                                  if (option.value != value) {
                                    onChanged(option.value);
                                  }
                                },
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Ce qui change entre les deux surfaces d'un [SheetSegmentedControl].
class _SegmentedLook {
  const _SegmentedLook._({
    required this.trackColor,
    required this.borderWidth,
    required this.segmentHeight,
    required this.inactiveColor,
  });

  factory _SegmentedLook.of(SheetControlSurface surface) => switch (surface) {
    SheetControlSurface.parchment => const _SegmentedLook._(
      trackColor: AppColors.parchmentCardAlt,
      borderWidth: AppBorders.card,
      segmentHeight: 30,
      inactiveColor: AppColors.textSecondary,
    ),
    SheetControlSurface.dark => const _SegmentedLook._(
      trackColor: AppColors.darkSegmentedTrack,
      borderWidth: 1.5,
      segmentHeight: 34,
      inactiveColor: AppColors.textOnWoodMuted,
    ),
  };

  /// Padding intérieur de la piste et écart entre deux segments
  /// (`V3Apt.dc.html:29`, `padding:3px; gap:3px`).
  static const double gap = 3;

  final Color trackColor;
  final double borderWidth;
  final double segmentHeight;
  final Color inactiveColor;
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.isCompact,
    required this.look,
    required this.onTap,
  });

  /// Marge latérale minimale du libellé dans le segment.
  static const double _labelMargin = 2;

  final String label;
  final bool selected;
  final bool isCompact;
  final _SegmentedLook look;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.woodDark : look.inactiveColor;
    final radius = BorderRadius.circular(AppRadius.segment);
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: DecoratedBox(
        decoration: selected
            ? BoxDecoration(
                gradient: AppColors.primaryButtonGradient,
                borderRadius: radius,
                boxShadow: AppShadows.hardPop(AppColors.primaryButtonShadow),
              )
            : const BoxDecoration(),
        // Au-dessus du doré, pour que l'encre d'appui et de focus s'y voie.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Container(
              height: look.segmentHeight,
              padding: const EdgeInsets.symmetric(horizontal: _labelMargin),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                // Palier title (×1,3) : la piste ne grandit pas.
                child: DisplayText(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: isCompact
                      ? AppTypography.pixelSegmentCompact.copyWith(color: color)
                      : AppTypography.pixelSegment.copyWith(color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
