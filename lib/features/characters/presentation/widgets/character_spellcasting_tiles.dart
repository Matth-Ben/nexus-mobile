import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/spellcasting_stats.dart';
import 'racial_spellcasting_ability_sheet.dart';

/// Tuiles « ATTAQUE », « DD DE SAUVEGARDE » et « CARACTÉRISTIQUE » en tête de
/// l'onglet « Sorts » (`V3Sorts.dc.html:29-42`, ticket Project #7 #417).
///
/// Une rangée par caractéristique d'incantation : deux classes qui partagent la
/// même (Clerc et Druide) ont les mêmes valeurs, donc une seule rangée sans
/// libellé. Avec plusieurs caractéristiques, chaque rangée porte au-dessus
/// d'elle les classes concernées.
///
/// À ne pas monter si [statsByClass] est vide (non-lanceur, sorts raciaux
/// seuls).
class CharacterSpellcastingTiles extends StatelessWidget {
  const CharacterSpellcastingTiles({required this.statsByClass, super.key});

  /// `CharacterDetail.spellcastingStatsByClass`.
  final List<SpellcastingStats> statsByClass;

  /// Écart entre un libellé de classes et ses tuiles, hors marge basse de 1 du
  /// libellé.
  static const double _labelGap = 3;

  @override
  Widget build(BuildContext context) {
    final byAbility = <String, List<SpellcastingStats>>{};
    for (final stats in statsByClass) {
      (byAbility[stats.abilityKey] ??= []).add(stats);
    }
    if (byAbility.length == 1) return _tiles(context, statsByClass.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.blockGap,
      children: [
        for (final group in byAbility.values)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: _labelGap,
            children: [
              SheetCardGroupLabel(
                group.map((stats) => stats.className).join(' · '),
                first: true,
              ),
              _tiles(context, group.first),
            ],
          ),
      ],
    );
  }

  Widget _tiles(BuildContext context, SpellcastingStats stats) {
    final l10n = AppLocalizations.of(context)!;
    final attack = SignedModifierFormatter.format(stats.attackBonus);
    return Row(
      spacing: AppSpacing.statTileGap,
      children: [
        Expanded(
          child: StatTile(
            label: l10n.characterSpellsStatAttackLabel,
            value: attack,
            semanticsLabel: l10n.characterSpellsStatAttackSemantics(attack),
          ),
        ),
        Expanded(
          child: StatTile(
            label: l10n.characterSpellsStatSaveDcLabel,
            value: '${stats.saveDc}',
            semanticsLabel: l10n.characterSpellsStatSaveDcSemantics(
              stats.saveDc,
            ),
          ),
        ),
        Expanded(
          child: StatTile(
            label: l10n.characterSpellsStatAbilityLabel,
            value: _abbreviation(l10n, stats.abilityKey).toUpperCase(),
            semanticsLabel: l10n.characterSpellsStatAbilitySemantics(
              racialSpellcastingAbilityLabel(l10n, stats.abilityKey),
            ),
          ),
        ),
      ],
    );
  }

  /// Les trois caractéristiques d'incantation de `ClassSpellcastingRule`.
  static String _abbreviation(AppLocalizations l10n, String abilityKey) =>
      switch (abilityKey) {
        'int' => l10n.characterAbilityAbbreviationInt,
        'wis' => l10n.characterAbilityAbbreviationWis,
        'cha' => l10n.characterAbilityAbbreviationCha,
        _ => abilityKey,
      };
}
