import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/pill_filter_chips.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../core/widgets/sheet_split_row.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/prepared_spells_limit.dart';
import '../../domain/spell_preparation_filter.dart';

/// Carte « SORTS PRÉPARÉS » de l'onglet « Sorts » (`V3Sorts.dc.html:52-60`,
/// ticket Project #7 #417) : décompte et jauge de chaque classe qui prépare
/// ([PreparedSpellsCounter]), puis les pastilles de filtre « Tous »,
/// « Préparés » et « Non préparés ». Le ⓘ, hors planche, ouvre la note
/// [showSpellPreparationInfoSheet].
///
/// À ne pas monter si [classLimits] est vide (aucune classe ne prépare).
class SpellPreparationCard extends StatelessWidget {
  const SpellPreparationCard({
    required this.filter,
    required this.onFilterChanged,
    required this.classLimits,
    super.key,
  });

  /// Écart entre la dernière jauge et les pastilles (`margin-bottom:8px`).
  static const double _filterGap = 8;

  final SpellPreparationFilter filter;
  final ValueChanged<SpellPreparationFilter> onFilterChanged;

  /// Décompte et limite par classe qui prépare (`CharacterDetail
  /// .preparedSpellsByClass`, voir
  /// `domain/prepared_spells_limit.dart::PreparedSpellsLimit.limitsByClass`).
  ///
  /// Simple indicateur : n'empêche jamais de préparer un sort au-delà par
  /// lui-même (le blocage réel vit côté écriture,
  /// `CharacterRepository.setSpellPrepared`, et côté sélection dans
  /// `prepare_spells_sheet.dart`).
  final List<ClassPreparedSpells> classLimits;

  @override
  Widget build(BuildContext context) {
    return SheetCard(
      padding: SheetCardPadding.loose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: _filterGap,
        children: [
          PreparedSpellsCounter(
            counts: [
              for (final classLimit in classLimits)
                (
                  className: classLimit.className,
                  count: classLimit.preparedCount,
                  limit: classLimit.limit,
                ),
            ],
            onTapInfo: () => showSpellPreparationInfoSheet(
              context,
              classLimits: classLimits,
            ),
          ),
          PillFilterChips<SpellPreparationFilter>(
            options: [
              for (final option in SpellPreparationFilter.values)
                PillFilterChipOption(
                  key: ValueKey('spellPreparationFilterChip-${option.name}'),
                  value: option,
                  label: option.label,
                ),
            ],
            value: filter,
            onChanged: onFilterChanged,
          ),
        ],
      ),
    );
  }
}

/// ⓘ à côté du titre « SORTS PRÉPARÉS » : 12 dp, zone de tap de 44×44 par
/// [TapTargetExtender].
class _InfoButton extends StatelessWidget {
  const _InfoButton({required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapTargetExtender(
      // Nœud à part, à l'extérieur du `Tooltip` pour en garder le libellé.
      child: Semantics(
        container: true,
        button: true,
        child: Tooltip(
          message: tooltip,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: const Icon(
                Icons.info_outline_rounded,
                size: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sorts préparés et limite d'une classe.
typedef PreparedSpellsCount = ({String className, int count, int limit});

/// Décompte des sorts préparés (`V3Sorts.dc.html:54-58`, ticket Project #7
/// #417) : « SORTS PRÉPARÉS », « 4 / 6 · encore 2 à choisir » et une jauge.
/// Avec plusieurs classes qui préparent, le titre reste seul, puis chaque classe
/// a son nom, son décompte et sa jauge : leurs limites ne s'additionnent pas.
///
/// Au-delà de la limite, décompte et jauge passent en [AppColors.accentBrick] :
/// un signal, pas un blocage.
///
/// Partagé entre [SpellPreparationCard] et `showPrepareSpellsSheet`.
class PreparedSpellsCounter extends StatelessWidget {
  const PreparedSpellsCounter({
    required this.counts,
    this.onTapInfo,
    super.key,
  });

  /// Une classe par élément, jamais vide.
  final List<PreparedSpellsCount> counts;

  /// Ouvre la note d'explication ; `null` : pas de ⓘ.
  final VoidCallback? onTapInfo;

  /// Sous la rangée du titre (`margin-bottom:6px`).
  static const double _headerGap = 6;

  /// Entre le nom d'une classe et sa jauge.
  static const double _gaugeGap = 4;
  static const double _classGap = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (counts case [final only]) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: _headerGap,
        children: [
          _CountRow(
            start: _heading(context, l10n, alone: false),
            count: only,
            label: l10n.spellPreparationCardDefaultLabel,
          ),
          _PreparedGauge(only),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _heading(context, l10n, alone: true),
        for (final (index, count) in counts.indexed) ...[
          SizedBox(height: index == 0 ? _headerGap : _classGap),
          _CountRow(
            start: ExcludeSemantics(
              child: Text(count.className, style: AppTypography.nameTag),
            ),
            count: count,
            label: l10n.spellPreparationCardClassLabel(
              count.className.toUpperCase(),
            ),
          ),
          const SizedBox(height: _gaugeGap),
          _PreparedGauge(count),
        ],
      ],
    );
  }

  /// Signet, titre et ⓘ. [alone] à `false` : le décompte de la même rangée est
  /// lu avec le titre, qui se tait.
  Widget _heading(
    BuildContext context,
    AppLocalizations l10n, {
    required bool alone,
  }) {
    final onTapInfo = this.onTapInfo;
    final label = l10n.spellPreparationCardDefaultLabel;
    // Insécable tant qu'il tient en entier sur la carte : c'est le décompte qui
    // passe dessous quand la place manque, pas le titre qui se coupe en deux.
    final title = Text(
      AppTypography.isStackedText(context)
          ? label
          : label.replaceAll(' ', '\u00A0'),
      style: AppTypography.cardTitle,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetGlyphIcon(
          SheetGlyph.bookmark,
          size: 12,
          color: AppColors.goldEnd,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: alone
              ? Semantics(container: true, header: true, child: title)
              : ExcludeSemantics(child: title),
        ),
        if (onTapInfo != null) ...[
          const SizedBox(width: 5),
          _InfoButton(
            tooltip: l10n.spellPreparationCardInfoTooltip,
            onTap: onTapInfo,
          ),
        ],
      ],
    );
  }
}

/// [start] à gauche, décompte et statut calés à droite, ou dessous s'ils ne
/// tiennent pas : jamais d'ellipse sur un nombre.
class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.start,
    required this.count,
    required this.label,
  });

  final Widget start;
  final PreparedSpellsCount count;

  /// Ce que le décompte compte, pour un lecteur d'écran.
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (className: _, count: prepared, :limit) = count;
    final over = prepared > limit;
    final status = over
        ? l10n.spellPreparationCardOverLimitStatus(prepared - limit)
        : prepared == limit
        ? l10n.spellPreparationCardLimitReachedStatus
        : l10n.spellPreparationCardRemainingToPrepareStatus(limit - prepared);
    return SheetSplitRow(
      wrapGap: 2,
      start: start,
      end: Semantics(
        container: true,
        excludeSemantics: true,
        label:
            l10n.spellPreparationCardCounterSemanticLabel(
              label,
              prepared,
              limit,
            ) +
            (over ? l10n.spellPreparationCardCounterOverLimitSuffix : ''),
        child: Text.rich(
          TextSpan(
            text: '$prepared / $limit',
            style: AppTypography.preparedCount.copyWith(
              color: over ? AppColors.accentBrick : null,
            ),
            children: [
              TextSpan(
                text: ' · $status',
                style: over
                    ? AppTypography.preparedStatus.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBrick,
                      )
                    : AppTypography.preparedStatus,
              ),
            ],
          ),
          textAlign: TextAlign.end,
        ),
      ),
    );
  }
}

/// Jauge des sorts préparés (`V3Sorts.dc.html:58`) : 7 de haut, dégradé doré de
/// gauche à droite, pleine en [AppColors.accentBrick] au-delà de la limite.
class _PreparedGauge extends StatelessWidget {
  const _PreparedGauge(this.count);

  final PreparedSpellsCount count;

  static final BorderRadius _radius = BorderRadius.circular(4);

  @override
  Widget build(BuildContext context) {
    final (className: _, count: prepared, :limit) = count;
    final over = prepared > limit;
    return Container(
      height: 7,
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
        widthFactor: limit <= 0 ? 1 : (prepared / limit).clamp(0, 1),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: over ? AppColors.accentBrick : null,
            gradient: over
                ? null
                : const LinearGradient(
                    colors: [AppColors.goldStart, AppColors.goldEnd],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Ouvre la note "PRÉPARATION DES SORTS" (icône ⓘ de
/// [SpellPreparationCard]) — gabarit B ([SheetHeaderBar] + contenu
/// scrollable, même patron que `spell_info_panel.dart`) : rappel de la règle
/// 5e et de ce que fait l'app, demande utilisateur du 06/10/2026.
/// [classLimits] : limite(s) actuelle(s) du personnage, rappelée(s) dans la
/// note si non vide — une classe par élément, voir
/// `SpellPreparationCard.classLimits`.
Future<void> showSpellPreparationInfoSheet(
  BuildContext context, {
  List<ClassPreparedSpells> classLimits = const [],
}) {
  final l10n = AppLocalizations.of(context)!;
  final limitsSentence = switch (classLimits) {
    [] => '',
    [final only] => l10n.spellPreparationCardSingleLimitSentence(only.limit),
    _ => l10n.spellPreparationCardMultipleLimitsSentence(
      classLimits.map((c) => '${c.className} ${c.limit}').join(', '),
    ),
  };
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.8,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(title: l10n.spellPreparationCardTitle),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoEntry(
                        icon: Icons.bookmark,
                        title: l10n.spellPreparationCardInfoEntryPrepareTitle,
                        body: l10n.spellPreparationCardInfoEntryPrepareBody,
                      ),
                      _InfoEntry(
                        icon: Icons.format_list_numbered,
                        title: l10n.spellPreparationCardInfoEntryHowManyTitle,
                        body: l10n.spellPreparationCardInfoEntryHowManyBody(
                          limitsSentence,
                        ),
                      ),
                      _InfoEntry(
                        icon: Icons.auto_awesome,
                        title: l10n
                            .spellPreparationCardInfoEntryNoPreparationTitle,
                        body:
                            l10n.spellPreparationCardInfoEntryNoPreparationBody,
                      ),
                      _InfoEntry(
                        icon: Icons.local_fire_department,
                        title: l10n
                            .spellPreparationCardInfoEntryCastDoesNotUnprepareTitle,
                        body: l10n
                            .spellPreparationCardInfoEntryCastDoesNotUnprepareBody,
                      ),
                      _InfoEntry(
                        icon: Icons.hotel,
                        title:
                            l10n.spellPreparationCardInfoEntryChangeListTitle,
                        body: l10n.spellPreparationCardInfoEntryChangeListBody,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InfoEntry extends StatelessWidget {
  const _InfoEntry({
    required this.icon,
    required this.title,
    required this.body,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.accentTeal),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  body,
                  style: AppTypography.body(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
