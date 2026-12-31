import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_note.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/inventory_category_rules.dart';
import '../attunement_labels.dart';

/// Section « HARMONISATION » de la fenêtre de repos (ticket Nexus #379) :
/// compteur réel, choix unique d'UN objet à harmoniser (« Aucun objet » par
/// défaut), objets non disponibles avec leur raison, avertissements non
/// bloquants de l'objet choisi. Plafond atteint : une phrase seulement.
///
/// Lignes au gabarit de `V3SheetEtats.dc.html:303-306` (ticket Project #7
/// #417).
class RestAttunementSection extends StatelessWidget {
  const RestAttunementSection({
    required this.options,
    required this.selectedInventoryId,
    required this.onChanged,
    super.key,
  });

  /// Entre l'aide et la première ligne.
  static const double _helpGap = 4;
  static const double _noteGap = 8;

  final RestAttunementOptions options;
  final String? selectedInventoryId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final eligible = options.eligible;
    final blocked = options.blocked;
    RestAttunementEntry? selected;
    for (final entry in eligible) {
      if (entry.item.id == selectedInventoryId) selected = entry;
    }
    final selectedPrerequisite = selected == null
        ? null
        : attunementStatusPrerequisiteText(l10n, selected.status);

    return Column(
      key: const Key('restSheetAttunementSection'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetCardHeader(
          title: l10n.restSheetAttunementTitle,
          leading: const SheetGlyphIcon(
            SheetGlyph.link,
            color: AppColors.accentViolet,
            size: 12,
          ),
          trailing: SheetCardMeta(
            l10n.restSheetAttunementCount(options.count, options.cap),
            wraps: true,
          ),
        ),
        Text(l10n.restSheetAttunementHelp, style: AppTypography.sheetHint),
        const SizedBox(height: _helpGap),
        if (options.atCap)
          Text(
            l10n.restSheetAttunementCapReached(options.count, options.cap),
            key: const Key('restSheetAttunementCapReached'),
            style: AppTypography.sheetHint,
          )
        else ...[
          _AttunementRow(
            title: l10n.restSheetAttunementNoItem,
            selected: selected == null,
            showDivider: eligible.isNotEmpty,
            onTap: () => onChanged(null),
          ),
          for (final entry in eligible)
            _AttunementRow(
              key: ValueKey('restSheetAttunementTile-${entry.item.id}'),
              title: entry.item.name,
              detail: _detailOf(l10n, entry),
              icon: _iconOf(entry),
              selected: identical(entry, selected),
              showDivider: !identical(entry, eligible.last),
              onTap: () => onChanged(entry.item.id),
            ),
          if (blocked.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.restSheetAttunementUnavailableTitle,
              style: AppTypography.sheetGroupTitle,
            ),
            for (final entry in blocked) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                entry.item.name,
                style: AppTypography.rowTitle.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                attunementBlockExplanation(l10n, entry.status) ?? '',
                style: AppTypography.sheetRowDetail,
              ),
            ],
          ],
          if (selected != null &&
              selected.status.needsGmCheck &&
              selectedPrerequisite != null) ...[
            const SizedBox(height: _noteGap),
            SheetNote(
              icon: Icons.help_outline,
              message: l10n.attunementGmCheckWarning(selectedPrerequisite),
            ),
          ],
          if (selected?.status.sameNameAttunedItemName case final name?) ...[
            const SizedBox(height: _noteGap),
            SheetNote(
              icon: Icons.help_outline,
              message: l10n.attunementSameNameWarning(name),
            ),
          ],
        ],
      ],
    );
  }

  static String _detailOf(AppLocalizations l10n, RestAttunementEntry entry) {
    final prerequisite = attunementStatusPrerequisiteText(l10n, entry.status);
    if (prerequisite != null) {
      return l10n.attunementPrerequisiteLabel(prerequisite);
    }
    final item = entry.item;
    return InventoryCategoryRules.labelFor(
      item.customCategoryKey ?? item.category,
    );
  }

  static IconData _iconOf(RestAttunementEntry entry) {
    final key = entry.item.customCategoryKey ?? entry.item.category;
    return key == null
        ? Icons.inventory_2_outlined
        : InventoryCategoryRules.iconFor(key);
  }
}

/// Ligne de choix unique de [RestAttunementSection], touchable sur toute sa
/// largeur et lue comme une option d'un groupe exclusif.
class _AttunementRow extends StatelessWidget {
  const _AttunementRow({
    required this.title,
    required this.selected,
    required this.showDivider,
    required this.onTap,
    this.detail,
    this.icon,
    super.key,
  });

  static const double _minHeight = 44;
  static const double _verticalPadding = 7;
  static const double _iconSize = 20;

  final String title;
  final String? detail;

  /// `null` : place gardée vide, pour aligner les titres. En grande police
  /// ([AppTypography.isStackedText]), la place va au texte.
  final IconData? icon;

  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: _minHeight),
            padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
            decoration: showDivider
                ? const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.rowDivider),
                    ),
                  )
                : null,
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                if (!AppTypography.isStackedText(context))
                  SizedBox(
                    width: _iconSize,
                    child: icon == null
                        ? null
                        : Icon(
                            icon,
                            size: _iconSize,
                            color: AppColors.textSecondary,
                          ),
                  ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.rowTitle),
                      if (detail != null)
                        Text(detail, style: AppTypography.sheetRowDetail),
                    ],
                  ),
                ),
                _RadioMark(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Repère d'un choix unique : la case de `V3SheetEtats.dc.html:306` et sa coche,
/// en rond.
class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  static const double _diameter = 22;
  static const double _checkSize = 13;

  final bool selected;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _diameter,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.accentViolet : null,
        border: Border.all(
          color: selected ? AppColors.accentVioletDark : AppColors.woodLight,
          width: 1.5,
        ),
      ),
      child: selected
          ? const Center(
              child: SheetGlyphIcon(
                SheetGlyph.check,
                color: AppColors.parchmentBg,
                size: _checkSize,
              ),
            )
          : null,
    ),
  );
}
