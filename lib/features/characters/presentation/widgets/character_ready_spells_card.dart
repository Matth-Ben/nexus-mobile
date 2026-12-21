import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_spell_entry.dart';
import '../../domain/ready_spells_grouper.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/spellcasting_stats.dart';
import '../../domain/spells_by_level_grouper.dart';

/// Carte "SORTS PRÊTS" de l'onglet "Personnage" (ticket Project #7 #369,
/// chantier "Fiche V3") — maquette source `V3Perso.dc.html`/
/// `V3PersoSuite.dc.html` (copie locale, voir le chef de projet pour la
/// retrouver via `docs/cahier-des-charges/09-maquettes-captures.md` si
/// besoin de la ressynchroniser).
///
/// Même gabarit que [CharacterEquippedWeaponsCard] (conteneur
/// [AppColors.parchmentCard], titre body bold caps + lien de navigation à
/// droite) : en-tête "SORTS PRÊTS" + lien [onTapManage] ("Gérer ›", ouvre
/// l'onglet "Sorts", même convention que
/// [CharacterEquippedWeaponsCard.onTapViewBag] vers l'onglet "Inventaire") ;
/// puis, pour CHAQUE classe lanceuse du personnage
/// ([CharacterDetail.spellcastingStatsByClass]/[ReadySpellsGrouper.group]),
/// son propre DD de sauvegarde/bonus d'attaque ([SpellcastingStats], calcul
/// RAW validé par `regles-dnd` le 21/12/2026 : 8 + bonus de maîtrise + mod.
/// de la caractéristique d'incantation DE CETTE CLASSE, jamais une valeur
/// unique agrégée) au-dessus de SES sorts "prêts" (voir
/// [ReadySpellsGrouper] pour la définition exacte), groupés par niveau
/// ([SpellsByLevelGrouper]).
///
/// Mono-classe lanceuse (l'immense majorité des personnages) : un seul
/// groupe, SANS sous-titre de classe (juste la ligne DD/Attaque) — plusieurs
/// classes lanceuses (multiclassage, ex. Magicien/Occultiste) : un
/// sous-titre par classe au-dessus de chacun de ses groupes, jamais fusionné
/// (RAW 5e, PHB "Multiclassing").
///
/// Simplification volontaire par rapport à la maquette source (effort/
/// risque de ce ticket, signalée au chef de projet) : ni dégâts de sort
/// (`CharacterSpellEntry` ne porte aucun champ de dégâts générique
/// aujourd'hui, contrairement à une arme — voir `WeaponAttackCalculator`),
/// ni action "Lancer" directe (aucun callback de lancer demandé par le
/// périmètre du ticket #369, seul [onTapManage] navigue vers l'onglet
/// "Sorts" pour cette action), ni pastilles d'emplacements restants par
/// niveau (déjà portées par la carte "Emplacements de sorts" de l'onglet
/// "Sorts", `character_spells_tab_body.dart::_SpellSlotsCard` — éviter la
/// duplication visuelle d'une même donnée sur deux onglets).
///
/// [onTapManage] non-nullable (comme [onTapHistory]/[onTapViewBag] de
/// `character_personnage_tab_body.dart`) : une pure navigation de
/// consultation, câblée dans les deux contextes (fiche authentifiée ET vue
/// partagée/MJ en lecture seule), jamais une écriture.
class CharacterReadySpellsCard extends StatelessWidget {
  const CharacterReadySpellsCard({
    required this.detail,
    required this.onTapManage,
    super.key,
  });

  final CharacterDetail detail;
  final VoidCallback onTapManage;

  /// `true` si cette carte doit être affichée : au moins une classe du
  /// personnage lance des sorts ([CharacterDetail.spellcastingStatsByClass]
  /// non vide). Un personnage non lanceur (Barbare, Guerrier, Moine,
  /// Roublard sans sous-classe lanceuse modélisée) ne doit JAMAIS afficher
  /// cette carte, même vide — spec `direction-artistique` du ticket #369.
  static bool hasContent(CharacterDetail detail) =>
      ReadySpellsGrouper.hasAnyCasterClass(detail);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = ReadySpellsGrouper.group(detail);
    final hasAnyReadySpell = groups.any((group) => !group.isEmpty);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.characterReadySpellsCardTitle,
                  style: AppTypography.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              _ManageLink(onTap: onTapManage, l10n: l10n),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (!hasAnyReadySpell)
            Text(
              l10n.characterReadySpellsCardEmptyMessage,
              style: AppTypography.body(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            )
          else
            for (var i = 0; i < groups.length; i++) ...[
              _ReadySpellsGroupSection(
                group: groups[i],
                showClassLabel: groups.length > 1,
              ),
              if (i < groups.length - 1) const SizedBox(height: AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

/// Lien "Gérer ›" — même habillage que `_ViewBagLink` de
/// `character_equipped_weapons_card.dart` ([AppColors.textMuted]).
class _ManageLink extends StatelessWidget {
  const _ManageLink({required this.onTap, required this.l10n});

  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            l10n.characterReadySpellsCardManageLink,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Un groupe de classe lanceuse : sous-titre de classe (si multiclassé),
/// ligne DD/Attaque, puis les sorts "prêts" de cette classe groupés par
/// niveau. Rien n'est rendu si [ReadySpellsGroup.isEmpty] (groupe de secours
/// sans sort assigné, ou classe lanceuse sans aucun sort prêt pour l'instant)
/// — la carte entière garde son message vide global plutôt qu'un message par
/// classe.
class _ReadySpellsGroupSection extends StatelessWidget {
  const _ReadySpellsGroupSection({
    required this.group,
    required this.showClassLabel,
  });

  final ReadySpellsGroup group;
  final bool showClassLabel;

  @override
  Widget build(BuildContext context) {
    if (group.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final stats = group.stats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showClassLabel && stats != null) ...[
          Text(
            stats.className.toUpperCase(),
            style: AppTypography.body(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (stats != null) ...[
          Row(
            children: [
              _StatBadge(
                label: l10n.characterReadySpellsCardAttackBadge(
                  SignedModifierFormatter.format(stats.attackBonus),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _StatBadge(
                label: l10n.characterReadySpellsCardSaveDcBadge(stats.saveDc),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        for (var i = 0; i < group.levels.length; i++) ...[
          _SpellLevelGroupSection(level: group.levels[i]),
          if (i < group.levels.length - 1)
            const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

/// Pastille "Attaque +X"/"DD Y" — voir la maquette source (badge parchemin,
/// bordure bois).
class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.woodLight, width: 1.5),
      ),
      child: Text(
        label,
        style: AppTypography.body(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Un niveau de sort ("Sorts mineurs"/"Niveau N", voir
/// [SpellLevelGroup.label]) et ses sorts "prêts", séparés par
/// [SheetActionDivider] (même convention que `_WeaponSlotSection` de
/// `character_equipped_weapons_card.dart`).
class _SpellLevelGroupSection extends StatelessWidget {
  const _SpellLevelGroupSection({required this.level});

  final SpellLevelGroup level;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          level.label,
          style: AppTypography.body(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (var i = 0; i < level.spells.length; i++) ...[
          _ReadySpellRow(spell: level.spells[i]),
          if (i < level.spells.length - 1) ...[
            const SizedBox(height: AppSpacing.xs),
            const SheetActionDivider(),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ],
    );
  }
}

/// Une ligne de sort "prêt" : nom (+ pastille "C" de concentration), temps
/// d'incantation/portée en sous-titre. Pas d'action "Lancer" ici (voir la
/// documentation de classe de [CharacterReadySpellsCard]).
class _ReadySpellRow extends StatelessWidget {
  const _ReadySpellRow({required this.spell});

  final CharacterSpellEntry spell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final subtitle = [
      spell.castingTime,
      spell.range,
    ].where((part) => part.isNotEmpty).join(' · ');

    final semanticsLabel = StringBuffer(
      l10n.characterReadySpellsCardSpellSemanticsLabel(spell.name),
    );
    if (spell.concentration) {
      semanticsLabel.write(
        l10n.characterReadySpellsCardConcentrationSemanticsSuffix,
      );
    }
    if (subtitle.isNotEmpty) semanticsLabel.write(', $subtitle');

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticsLabel.toString(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        spell.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (spell.concentration) ...[
                      const SizedBox(width: AppSpacing.xs),
                      _ConcentrationTag(l10n: l10n),
                    ],
                  ],
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      fontSize: 11,
                      color: AppColors.textMuted,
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

/// Pastille "C" de concentration — même teinte violette que la pastille de
/// même nom du panneau "Infos" (`spell_info_panel.dart`).
class _ConcentrationTag extends StatelessWidget {
  const _ConcentrationTag({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: l10n.characterReadySpellsCardConcentrationTooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: AppColors.conditionAccentBackground,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: AppColors.accentViolet, width: 1),
        ),
        child: Text(
          l10n.characterReadySpellsCardConcentrationBadge,
          style: AppTypography.body(
            fontSize: 8,
            fontWeight: FontWeight.w800,
            color: AppColors.accentVioletDark,
          ),
        ),
      ),
    );
  }
}
