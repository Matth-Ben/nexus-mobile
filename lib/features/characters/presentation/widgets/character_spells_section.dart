import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/rules/spell_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_badge.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_list_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_spell_entry.dart';
import '../../domain/character_spell_slot.dart';
import '../../domain/innate_spell_usage.dart';
import '../../domain/spell_damage_dice_extractor.dart';
import '../../domain/spell_row_subtitle_formatter.dart';
import '../../domain/spell_school.dart';
import '../../domain/spell_status_formatter.dart';
import '../../domain/spells_by_level_grouper.dart';
import '../../domain/spellcasting_stats.dart';
import 'spell_action_sheet.dart';
import 'spell_filter_labels.dart';
import 'spell_info_panel.dart';

/// Cartes de sorts de l'onglet « Sorts », une par niveau
/// (`V3Sorts.dc.html:61-180`, ticket Project #7 #417). Les emplacements vivent
/// dans `CharacterSpellSlotsCard`.
///
/// Toucher une ligne ouvre directement le panneau « Infos »
/// ([showSpellInfoPanel], qui porte son propre bouton « Lancer » en pied).
/// Toucher le rond d'un sort que sa classe prépare le prépare ou le dé-prépare
/// (décision de Matthias du 31/12/2026).
///
/// [groups] donne aussi l'ordre des lignes.
class CharacterSpellsSection extends StatelessWidget {
  const CharacterSpellsSection({
    required this.groups,
    required this.spellSlots,
    required this.onCastSpell,
    required this.onTogglePrepared,
    this.pactSlot,
    this.spellcastingStatsByClass = const [],
    this.raceName,
    this.togglingSpellIds = const {},
    this.actionsDisabled = false,
    super.key,
  });

  final List<SpellLevelGroup> groups;

  /// Emplacements de sorts par niveau : total à droite du titre de chaque
  /// carte, et calcul d'éligibilité de [showSpellInfoPanel].
  final List<CharacterSpellSlot> spellSlots;

  /// Magie de pacte de l'Occultiste (`CharacterDetail.pactSpellSlot`), `null`
  /// si non applicable — transmise à [showSpellInfoPanel] comme source
  /// d'emplacements supplémentaire pour le calcul d'éligibilité.
  final CharacterSpellSlot? pactSlot;

  /// `CharacterDetail.spellcastingStatsByClass`, transmis tel quel à
  /// [showSpellInfoPanel] (champ "Sauvegarde : [Carac] · DD [X]", ticket
  /// Project #7 #376) — liste vide par défaut, auquel cas ce champ reste
  /// simplement absent.
  final List<SpellcastingStats> spellcastingStatsByClass;

  /// `CharacterDetail.raceName` : badge d'origine d'un sort inné racial.
  /// `null` : le badge dit « Inné ».
  final String? raceName;

  /// Sorts dont la bascule de préparation est en cours d'envoi : leur rond est
  /// atténué et ne répond plus (un seul envoi à la fois par sort).
  final Set<int> togglingSpellIds;

  final CastSpellCallback onCastSpell;

  /// Bascule de préparation, depuis le rond d'une ligne ou le lien « Préparer
  /// ce sort » / « Ne plus préparer » du panneau « Infos » — voir
  /// `CharacterRepository.setSpellPrepared`. Jamais appelée pour un sort dont
  /// [SpellStatusFormatter.canTogglePrepared] est faux.
  final ToggleSpellFlagCallback onTogglePrepared;

  /// `true` pendant un repos ou un lancer (voir
  /// `character_detail_screen.dart::_isApplyingRest`), ou en permanence pour
  /// une vue en lecture seule (`shared_character_view_screen.dart`) : toucher
  /// une ligne ouvre toujours [showSpellInfoPanel], mais en `readOnly`, et
  /// aucun rond n'est un bouton.
  ///
  /// Un repos long réinitialise les emplacements : ce verrou, le même que
  /// celui du bandeau PV (`CharacterVitalsCard.hpActionsDisabled`), ferme la
  /// course avec un sort lancé pendant que le repos écrit encore en base (voir
  /// la documentation de `_castSpell`).
  final bool actionsDisabled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.blockGap,
    children: [
      for (final group in groups)
        SheetCard(
          title: _title(context, group),
          trailing: _meta(context, group),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, spell) in group.spells.indexed)
                _SpellRow(
                  spell: spell,
                  raceName: raceName,
                  showDivider: index < group.spells.length - 1,
                  toggling: togglingSpellIds.contains(spell.id),
                  onTogglePrepared: actionsDisabled
                      ? null
                      : () => onTogglePrepared(spell),
                  onTap: () => _openInfoPanel(context, spell),
                ),
            ],
          ),
        ),
    ],
  );

  /// « NIVEAU 1 », « SORTS MINEURS » en grande police : insécables, c'est le
  /// texte de droite qui passe dessous quand la place manque.
  String _title(BuildContext context, SpellLevelGroup group) =>
      AppTypography.isStackedText(context)
      ? group.label.replaceAll(' ', '\u00A0')
      : group.label;

  /// Sorts mineurs : « toujours prêts ». Autre niveau : nombre total de ses
  /// emplacements classiques, `null` s'il n'en a pas (magie de pacte seule).
  Widget? _meta(BuildContext context, SpellLevelGroup group) {
    final l10n = AppLocalizations.of(context)!;
    if (group.level == 0) {
      return SheetCardMeta(l10n.characterSpellsCantripsMeta);
    }
    for (final slot in spellSlots) {
      if (!slot.isPact && slot.level == group.level && slot.total > 0) {
        return SheetCardMeta(l10n.characterSpellsSlotTotalMeta(slot.total));
      }
    }
    return null;
  }

  void _openInfoPanel(BuildContext context, CharacterSpellEntry spell) {
    // Sinon le champ de recherche reprend le focus, et le clavier revient, à la
    // fermeture du panneau.
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(
      showSpellInfoPanel(
        context,
        spell: spell,
        spellSlots: spellSlots,
        pactSlot: pactSlot,
        spellcastingStatsByClass: spellcastingStatsByClass,
        onCastSpell: onCastSpell,
        onTogglePrepared: onTogglePrepared,
        readOnly: actionsDisabled,
      ),
    );
  }
}

/// Emplacements de sorts d'un niveau, en points de 9 (`V3Sorts.dc.html:47`) :
/// pleins pour les restants, vides pour les dépensés. [Semantics.label] porte
/// une phrase lisible (« 3 restants sur 4 »).
class SpellSlotDots extends StatelessWidget {
  const SpellSlotDots({
    required this.slot,
    this.filledColor = AppColors.goldEnd,
    super.key,
  });

  final CharacterSpellSlot slot;

  /// Couleur de remplissage des points pleins — `AppColors.goldEnd` par
  /// défaut (emplacements classiques), `AppColors.accentTeal` pour la magie
  /// de pacte de l'Occultiste.
  final Color filledColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = slot.total < 0 ? 0 : slot.total;
    final remaining = slot.remaining;
    final label = slot.isPact
        ? l10n.characterSpellsSectionPactSlotsSemanticLabel(
            remaining,
            total,
            slot.level,
          )
        : l10n.characterSpellsSectionSlotsSemanticLabel(remaining, total);

    return Semantics(
      label: label,
      // `container: true` : ce noeud de sémantique ne doit jamais fusionner
      // dans celui du `Text` voisin (le libellé de niveau, ex. "Niveau 1")
      // — sans quoi le libellé ci-dessus disparaîtrait, absorbé dans le
      // texte du parent.
      container: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            _SpellSlotDot(filled: i < remaining, filledColor: filledColor),
          ],
        ],
      ),
    );
  }
}

class _SpellSlotDot extends StatelessWidget {
  const _SpellSlotDot({required this.filled, required this.filledColor});

  final bool filled;
  final Color filledColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? filledColor : null,
        border: Border.all(
          color: filled ? AppColors.woodLight : AppColors.placeholder,
          width: 1.5,
        ),
      ),
    );
  }
}

class _SpellRow extends StatelessWidget {
  const _SpellRow({
    required this.spell,
    required this.raceName,
    required this.showDivider,
    required this.toggling,
    required this.onTogglePrepared,
    required this.onTap,
  });

  final CharacterSpellEntry spell;
  final String? raceName;
  final bool showDivider;

  /// Bascule de préparation en cours d'envoi.
  final bool toggling;

  /// `null` : le rond n'est pas un bouton.
  final VoidCallback? onTogglePrepared;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final school = SpellSchool.fromStored(spell.school);
    final dice = SpellDamageDiceExtractor.extract(
      name: spell.name,
      description: spell.description,
    );
    final (marker, action) = _status(l10n);
    return SheetListRow(
      marker: marker,
      leadingAction: action,
      title: spell.name,
      titleBadge: _titleBadge(l10n),
      subtitle: SpellRowSubtitleFormatter.format(
        spell,
        schoolLabel: school == null
            ? null
            : l10n.spellFilterSchoolLabel(school),
        ritualLabel: l10n.characterSpellsRitualSubtitle,
      ),
      trailing: [
        if (InnateSpellUsage.isLimited(spell)) InnateSpellUsageMark(spell),
        if (dice != null)
          SheetBadge(
            '${dice.count}d${dice.sides}',
            variant: SheetBadgeVariant.filled,
          ),
      ],
      showChevron: true,
      showDivider: showDivider,
      onTap: onTap,
    );
  }

  /// Rond de statut, et son action s'il prépare ou dé-prépare le sort. Le
  /// cadenas (toujours prêt) n'en a jamais : un sort que sa classe n'a pas
  /// préparé mais que le Legs fiélon 2024 tient prêt se prépare depuis le
  /// panneau « Infos ».
  (Widget, SheetRowLeadingAction?) _status(AppLocalizations l10n) {
    final prepared = spell.status == SpellStatus.prepared;
    if (!SpellStatusFormatter.canTogglePrepared(spell) ||
        (!prepared && InnateSpellUsage.isKeptPreparedByInnateRoute(spell))) {
      return (
        SheetRowMarker.teal(
          SheetGlyph.lock,
          semanticsLabel: l10n.characterSpellsMarkerAlwaysReady,
        ),
        null,
      );
    }
    final onTogglePrepared = this.onTogglePrepared;
    return (
      prepared
          ? SheetRowMarker.gold(
              SheetGlyph.bookmark,
              semanticsLabel: l10n.characterSpellsMarkerPrepared,
            )
          : SheetRowMarker.dashed(
              glyph: SheetGlyph.bookmarkOutline,
              semanticsLabel: l10n.characterSpellsMarkerUnprepared,
            ),
      onTogglePrepared == null
          ? null
          : SheetRowLeadingAction(
              key: ValueKey('spellPreparationToggle-${spell.id}'),
              tooltip: prepared
                  ? l10n.characterSpellsUnprepareAction(spell.name)
                  : l10n.characterSpellsPrepareAction(spell.name),
              enabled: !toggling,
              onTap: onTogglePrepared,
            ),
    );
  }

  /// « C » d'un sort à concentration (jamais déduit du texte de la durée), puis
  /// origine d'un sort inné : la race, ou « Inné » si elle n'est pas connue
  /// (import XML, ancien cache).
  Widget? _titleBadge(AppLocalizations l10n) {
    final raceName = this.raceName;
    final badges = [
      if (spell.concentration) const SpellConcentrationBadge(),
      if (spell.hasInnateRoute || spell.racialInnate != null)
        SheetBadge.origin(
          spell.racialInnate != null && raceName != null && raceName.isNotEmpty
              ? raceName
              : l10n.characterSpellsSectionInnateBadgeLabel,
          key: const ValueKey('spellOriginBadge'),
        ),
    ];
    return switch (badges) {
      [] => null,
      [final only] => only,
      _ => Wrap(
        spacing: SheetListRow.titleBadgeGap,
        runSpacing: 2,
        children: badges,
      ),
    };
  }
}

/// « C » d'un sort à concentration, collé à son nom : onglet « Sorts » et carte
/// « Sorts prêts ».
class SpellConcentrationBadge extends StatelessWidget {
  const SpellConcentrationBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: l10n.characterSpellsSectionConcentrationSemanticLabel,
      excludeSemantics: true,
      child: SheetBadge.concentration(
        l10n.characterSpellsSectionConcentrationBadgeLabel,
        key: const ValueKey('spellConcentrationMarker'),
      ),
    );
  }
}

/// Usage d'un sort inné de niveau >= 1 ([InnateSpellUsage.isLimited]), lancé
/// sans emplacement une fois par repos long : un point tant que l'usage est
/// disponible, « Épuisé » sinon.
class InnateSpellUsageMark extends StatelessWidget {
  const InnateSpellUsageMark(this.spell, {super.key});

  final CharacterSpellEntry spell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = InnateSpellUsage.usesRemaining(spell);
    final available = remaining > 0;
    return Semantics(
      label: available
          ? l10n.characterSpellsSectionInnateAvailableSemanticLabel(
              remaining,
              InnateSpellUsage.usesPerLongRest,
            )
          : l10n.characterSpellsSectionInnateExhaustedSemanticLabel,
      excludeSemantics: true,
      child: available
          ? const _SpellSlotDot(filled: true, filledColor: AppColors.goldEnd)
          : SheetBadge(
              l10n.characterSpellsSectionInnateExhaustedLabel,
              variant: SheetBadgeVariant.brick,
            ),
    );
  }
}
