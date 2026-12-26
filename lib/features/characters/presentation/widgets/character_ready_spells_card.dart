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
import 'racial_spellcasting_ability_sheet.dart';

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
/// Tieffelin 2024 (ticket Nexus #403) : un dernier groupe « LEGS FIÉLON ·
/// CHARISME » porte les sorts du legs absents des groupes de classe (pas de
/// doublon, ticket Nexus #405), avec le DD/l'attaque de la caractéristique
/// d'incantation raciale (ou la mention « Caractéristique à choisir »). Son
/// titre est toujours affiché, même seul, et sa présence fait apparaître le
/// sous-titre de la classe.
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

  /// `true` si cette carte doit être affichée : au moins une classe
  /// lanceuse, ou au moins un sort du Legs fiélon — voir
  /// [ReadySpellsGrouper.hasContent]. Un autre personnage non lanceur
  /// (Barbare, Guerrier, Moine, Roublard sans sous-classe lanceuse modélisée)
  /// ne doit JAMAIS afficher cette carte, même vide — spec
  /// `direction-artistique` du ticket #369.
  static bool hasContent(CharacterDetail detail) =>
      ReadySpellsGrouper.hasContent(detail);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allGroups = ReadySpellsGrouper.group(detail);
    // Calculé AVANT le filtrage des groupes vides : une classe seule à avoir
    // des sorts prêts garde son sous-titre si le personnage a d'autres
    // groupes.
    final showClassLabel = allGroups.length > 1;
    final groups = [
      for (final group in allGroups)
        if (!group.isEmpty) group,
    ];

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
          if (groups.isEmpty)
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
                showClassLabel: showClassLabel,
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

/// Un groupe non vide (les groupes vides sont filtrés par la carte) :
/// sous-titre (classe si [showClassLabel], ou « Legs fiélon » toujours),
/// pastilles Attaque/DD — ou mention « Caractéristique à choisir » pour un
/// legs sans caractéristique —, puis les sorts "prêts" groupés par niveau.
class _ReadySpellsGroupSection extends StatelessWidget {
  const _ReadySpellsGroupSection({
    required this.group,
    required this.showClassLabel,
  });

  final ReadySpellsGroup group;
  final bool showClassLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = group.stats;
    final legacy = group.legacySpellcasting;
    final titleParts = [
      if (group.isFiendishLegacy) ...[
        l10n.characterReadySpellsCardFiendishLegacyTitle,
        if (legacy != null)
          racialSpellcastingAbilityLabel(l10n, legacy.abilityKey),
      ] else if (showClassLabel && stats != null)
        stats.className,
    ];
    final attackBonus = stats?.attackBonus ?? legacy?.attackBonus;
    final saveDc = stats?.saveDc ?? legacy?.saveDc;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titleParts.isNotEmpty) ...[
          _GroupTitle(parts: titleParts),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (attackBonus != null && saveDc != null) ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _StatBadge(
                label: l10n.characterReadySpellsCardAttackBadge(
                  SignedModifierFormatter.format(attackBonus),
                ),
              ),
              _StatBadge(
                label: l10n.characterReadySpellsCardSaveDcBadge(saveDc),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ] else if (group.isFiendishLegacy) ...[
          Text(
            l10n.innateSpellAbilityPendingValue,
            style: AppTypography.body(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBrick,
            ),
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

/// Sous-titre d'un groupe : [parts] en majuscules séparées par « · » à
/// l'écran (« LEGS FIÉLON · CHARISME »), en casse normale séparées par une
/// virgule pour un lecteur d'écran. Passe à la ligne si besoin.
class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.parts});

  final List<String> parts;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      header: true,
      label: parts.join(', '),
      excludeSemantics: true,
      child: Text(
        parts.join(' · ').toUpperCase(),
        style: AppTypography.body(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.textSecondary,
        ),
      ),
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
          fontSize: 11,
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
