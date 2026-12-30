import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/weight_formatter.dart';

/// Carte « CHARGE » de l'onglet Sac (`V3Sac.dc.html:43-50`, ticket Project #7
/// #416) : poids total porté ([CharacterDetail.inventoryWeight]) rapporté à la
/// capacité de transport dérivée de la Force
/// ([CharacterDetail.carryingCapacity]), avec une alerte de surcharge quand le
/// poids la dépasse ([CharacterDetail.isOverloaded]).
///
/// Toujours affichée, même inventaire vide. Sens inversé d'une jauge de PV (un
/// ratio *élevé* est ici le cas défavorable) : sous 80 % sain, de 80 à 100 %
/// prudence, au-delà surcharge.
///
/// Titre, jauge et valeur sur une rangée. En grande police
/// ([AppTypography.isStackedText]), titre et valeur se partagent la rangée et
/// la jauge passe dessous, sur toute la largeur.
class CharacterInventoryCapacityGauge extends StatelessWidget {
  const CharacterInventoryCapacityGauge({required this.detail, super.key});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weight = detail.inventoryWeight;
    final capacity = detail.carryingCapacity;
    // `capacity` est toujours > 0 en pratique (score de Force minimal de 1,
    // jamais 0 côté création de personnage), mais gardé défensif plutôt que
    // de diviser par 0 sur une donnée de test/incohérente.
    final ratio = capacity <= 0 ? 0.0 : weight / capacity;
    final overloaded = detail.isOverloaded;
    final formattedWeight = WeightFormatter.format(weight);
    final formattedCapacity = WeightFormatter.format(capacity);
    final title = Text(
      l10n.characterInventoryCapacityGaugeTitle,
      style: AppTypography.cardTitle,
    );
    final value = Text(
      l10n.characterInventoryCapacityGaugeValueLabel(
        formattedWeight,
        formattedCapacity,
      ),
      style: AppTypography.quickAmount.copyWith(
        color: overloaded ? AppColors.accentBrick : null,
      ),
    );
    final bar = _CapacityGaugeBar(ratio: ratio);
    final stacked = AppTypography.isStackedText(context);

    return Semantics(
      label: overloaded
          ? l10n.characterInventoryCapacityGaugeSemanticsLabelOverloaded(
              formattedWeight,
              formattedCapacity,
            )
          : l10n.characterInventoryCapacityGaugeSemanticsLabel(
              formattedWeight,
              formattedCapacity,
            ),
      container: true,
      excludeSemantics: true,
      child: SheetCard(
        padding: SheetCardPadding.inline,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            if (stacked) ...[
              // `Wrap` : la valeur passe sous le titre si elle ne tient pas à
              // côté (×3 sur 320 dp).
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [title, value],
              ),
              bar,
            ] else
              Row(
                spacing: 10,
                children: [
                  title,
                  Expanded(child: bar),
                  // Une ligne de 14 comme sur la planche (13 ici) : les
                  // chiffres reposent à hauteur du bas de la jauge.
                  Padding(
                    padding: const EdgeInsets.only(bottom: 1),
                    child: value,
                  ),
                ],
              ),
            if (overloaded)
              Text(
                l10n.characterInventoryCapacityGaugeOverloadedWarning,
                style: AppTypography.rowNote.copyWith(
                  color: AppColors.accentBrick,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Piste de 8 sur toute la largeur offerte, même à 0 %.
class _CapacityGaugeBar extends StatelessWidget {
  const _CapacityGaugeBar({required this.ratio});

  /// Peut dépasser 1 (surcharge) — le remplissage visuel est plafonné à
  /// 100 %, seules la couleur et la valeur disent le dépassement.
  final double ratio;

  static final BorderRadius _radius = BorderRadius.circular(4);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: AppColors.gaugeTrack,
        borderRadius: _radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: _radius,
        border: Border.all(color: AppColors.woodLight),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: ratio.clamp(0, 1),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: _gradientFor(ratio)),
        ),
      ),
    );
  }

  static LinearGradient _gradientFor(double ratio) => LinearGradient(
    colors: ratio > 1
        ? const [AppColors.hpCriticalStart, AppColors.hpCriticalEnd]
        : ratio >= 0.8
        ? const [AppColors.hpCautionStart, AppColors.hpCautionEnd]
        : const [AppColors.hpHealthyStart, AppColors.hpHealthyEnd],
  );
}
