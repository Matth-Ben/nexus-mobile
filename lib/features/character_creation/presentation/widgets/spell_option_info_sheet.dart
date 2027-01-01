import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_menu_row.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../characters/domain/spell_components_formatter.dart';
import '../../domain/spell_option.dart';

/// Panneau d'information d'un sort à l'étape 6/9 "Sorts" de l'assistant de
/// création (demande utilisateur, 2026-09-24 : pouvoir lire la description
/// d'un sort avant de le choisir), ouvert depuis le bouton ⓘ de chaque sort.
///
/// Lecture seule — même habillage que `showSpellInfoPanel` de la fiche
/// personnage (`characters/presentation/widgets/spell_info_panel.dart`),
/// sans ses actions (lancer, préparer) qui n'ont pas de sens avant la
/// création du personnage.
Future<void> showSpellOptionInfoSheet(
  BuildContext context, {
  required SpellOption spell,
}) {
  return showSheetWindow<void>(
    context,
    builder: (_) => _SpellOptionInfoContent(spell: spell),
  );
}

class _SpellOptionInfoContent extends StatelessWidget {
  const _SpellOptionInfoContent({required this.spell});

  final SpellOption spell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final components = SpellComponentsFormatter.format(spell.components);
    final levelLabel = spell.level == 0
        ? 'Sort mineur'
        : 'Sort de niveau ${spell.level}';
    final rows = <(String, String)>[
      ("Temps d'incantation", spell.castingTime),
      // Déclencheur d'un sort de réaction (ticket Project #7,
      // `docs/spec-declencheur-reaction.md`) : ligne conditionnelle, absente
      // si `spell.reactionTrigger` est inconnu/vide — même traitement que la
      // ligne « Rituel » du panneau "Infos" de la fiche personnage
      // (`characters/presentation/widgets/spell_info_panel.dart`).
      if (spell.reactionTrigger != null && spell.reactionTrigger!.isNotEmpty)
        (l10n.spellOptionInfoSheetReactionTriggerLabel, spell.reactionTrigger!),
      ('Portée', spell.range),
      (
        'Composantes',
        '${components.label}${components.materialDescriptionSuffix ?? ''}',
      ),
      ('Durée', spell.duration),
      ('Concentration', spell.concentration ? 'Oui' : 'Non'),
    ];

    return SheetWindow(
      title: spell.name,
      subtitle: spell.school.isEmpty
          ? levelLabel
          : '$levelLabel · ${spell.school}',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetMenu(
            children: [
              for (final (label, value) in rows)
                _InfoRow(label: label, value: value),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('DESCRIPTION', style: AppTypography.cardTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(
            spell.description.isEmpty
                ? 'Description indisponible.'
                : spell.description,
            style: AppTypography.body(fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppTypography.body(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: AppTypography.body(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
