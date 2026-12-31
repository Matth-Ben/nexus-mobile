import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/rules/spell_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/footer_scroll_view.dart';
import '../../../../core/widgets/selectable_option_tile.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_spell_entry.dart';
import '../../domain/character_spell_slot.dart';
import '../../domain/innate_spell_usage.dart';
import '../../domain/spell_cast_eligibility.dart';
import 'cast_innate_spell_confirmation_dialog.dart';
import 'character_spells_section.dart';
import 'spell_info_panel.dart';

/// Callback d'exécution d'un lancer de sort, appelé une fois l'emplacement
/// retenu (ou `null` pour un sort niveau 0, rien à persister, et pour un
/// sort inné de niveau >= 1, lancé sans emplacement) — délègue
/// toute la logique d'écriture (optimiste + réseau + message) à l'appelant,
/// voir `character_detail_screen.dart::_castSpell`.
///
/// Porte l'objet [CharacterSpellSlot] complet (pas seulement son `level`) :
/// un Occultiste multiclassé peut avoir un emplacement de pacte ET un
/// emplacement classique combiné au même `level` numérique simultanément (les
/// deux tables restent toujours séparées, voir
/// `domain/spell_slot_progression.dart`) — un simple `int` ne suffirait pas à
/// identifier sans ambiguïté quel pool a été choisi.
typedef CastSpellCallback = void Function(
  CharacterSpellEntry spell,
  CharacterSpellSlot? slot,
);

/// Callback de bascule "Préparer ce sort" — délègue toute la logique
/// d'écriture (optimiste + réseau + message) à l'appelant, même principe que
/// [CastSpellCallback], voir
/// `character_detail_screen.dart::_toggleSpellPrepared`.
///
/// Le `Future` se termine une fois la fiche à jour, ou à l'échec : le rond de
/// l'onglet « Sorts » attend jusque-là avant de répondre de nouveau.
typedef ToggleSpellFlagCallback = FutureOr<void> Function(
  CharacterSpellEntry spell,
);

/// Orchestre l'action "Lancer" (bouton en pied du panneau "Infos",
/// [showSpellInfoPanel] — seul point d'entrée depuis l'onglet "Sorts", voir
/// `character_spells_section.dart::_SpellRow`) : appelle directement
/// [onCastSpell] quand un seul emplacement est éligible (ou pour un sort
/// niveau 0, `slot: null`), ouvre sinon une sheet de choix
/// ([_SpellSlotChoiceSheetContent]). Pour un sort inné à charge limitée
/// (niveau >= 1, voir [InnateSpellUsage.isLimited]), également `slot: null`
/// mais précédé d'une confirmation (décision utilisateur du 09/10/2026, voir
/// `cast_innate_spell_confirmation_dialog.dart`) — jamais pour un sort
/// mineur inné à volonté (niveau 0) ni pour un sort ordinaire.
///
/// [pactSlot] (magie de pacte de l'Occultiste, `null` si non applicable —
/// voir `CharacterDetail.pactSpellSlot`) est fusionné avec [spellSlots] AVANT
/// de calculer l'éligibilité : RAW 5e, un sort connu peut être lancé avec
/// n'importe quel emplacement disponible (pacte OU classique) dont le niveau
/// est `>= niveau du sort`, aucune règle "ce sort doit utiliser le pool de sa
/// classe d'origine" — les deux pools sont donc de simples sources
/// d'emplacements interchangeables une fois fusionnées.
///
/// Éligibles = tous les emplacements `L >= spell.level` de la liste fusionnée,
/// indépendamment de `remaining` (voir [SpellCastEligibility.eligibleSlots])
/// — ne devrait jamais être appelée pour un sort dont aucun emplacement
/// éligible n'a `remaining > 0` (l'action "Lancer" est désactivée en amont
/// dans ce cas, voir [SpellCastEligibility.hasAvailableSlot]), mais reste
/// sans effet si la liste fusionnée ne contient aucun niveau éligible du tout
/// (garde-fou).
Future<void> castSpellFlow(
  BuildContext context, {
  required CharacterSpellEntry spell,
  required List<CharacterSpellSlot> spellSlots,
  CharacterSpellSlot? pactSlot,
  required CastSpellCallback onCastSpell,
}) async {
  if (spell.level <= 0) {
    onCastSpell(spell, null);
    return;
  }

  // Sort SEULEMENT inné (aucune ligne ordinaire concurrente, voir la doc de
  // `SpellCastBlockReason.of`) : se lance sans emplacement, donc jamais de
  // sheet de choix, même si le personnage a des emplacements (pas de
  // relance avec un emplacement dans cette version) — `slot: null`,
  // c'est l'appelant qui dépense l'usage
  // (`character_detail_screen.dart::_castSpell`). À charge limitée
  // (niveau >= 1, voir [InnateSpellUsage.isLimited]) : confirmation avant
  // de dépenser cet usage unique (décision utilisateur du 09/10/2026, voir
  // `cast_innate_spell_confirmation_dialog.dart`) — jamais pour un sort
  // mineur inné à volonté (niveau 0, sorti avant ce `if` par le garde-fou
  // `spell.level <= 0` ci-dessus).
  //
  // Un sort à double route (D43, `docs/dette-technique.md`) ne prend PAS
  // cette branche : `spell.status` y vaut déjà le statut ordinaire (voir
  // [InnateSpellUsage.isLimited], vrai pour les deux cas via
  // `CharacterSpellEntry.hasInnateRoute`) — ce flux reste donc celui de SA
  // route « emplacement » (celle de la classe, ou celle du legs s'il est connu
  // mais non préparé, ticket Nexus #403) ; sa route innée gratuite,
  // indépendante, est lancée par un appel direct à [onCastSpell] (`spell`,
  // `null`) depuis le panneau "Infos" (`spell_info_panel.dart`), jamais via
  // cette fonction — avec sa propre confirmation, voir sa doc.
  //
  // Sort inné lançable aussi avec un emplacement (Legs fiélon 2024, ticket
  // Nexus #384, [InnateSpellUsage.hasSlotRoute]) : ce flux est celui de sa
  // route « emplacement » (choix de l'emplacement ci-dessous, comme pour un
  // sort préparé de classe) ; sa route gratuite passe par le second bouton
  // du panneau "Infos", comme pour un sort à double route (D43).
  final combinedSlots = [...spellSlots, ?pactSlot];
  if (spell.status == SpellStatus.innate &&
      InnateSpellUsage.isLimited(spell) &&
      !InnateSpellUsage.hasSlotRoute(spell, combinedSlots)) {
    final confirmed = await showCastInnateSpellConfirmationDialog(
      context,
      spell: spell,
    );
    if (confirmed != true) return;
    onCastSpell(spell, null);
    return;
  }

  final eligible = SpellCastEligibility.eligibleSlots(
    spellSlots: combinedSlots,
    spellLevel: spell.level,
  );
  if (eligible.isEmpty) return;
  if (eligible.length == 1) {
    onCastSpell(spell, eligible.single);
    return;
  }

  final chosenSlot = await showModalBottomSheet<CharacterSpellSlot>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    isScrollControlled: true,
    // Pleine hauteur en très grande police : pas sous la barre d'état.
    useSafeArea: true,
    builder: (sheetContext) =>
        _SpellSlotChoiceSheetContent(spell: spell, eligible: eligible),
  );
  if (chosenSlot == null) return;
  onCastSpell(spell, chosenSlot);
}

class _SpellSlotChoiceSheetContent extends StatefulWidget {
  const _SpellSlotChoiceSheetContent({
    required this.spell,
    required this.eligible,
  });

  final CharacterSpellEntry spell;
  final List<CharacterSpellSlot> eligible;

  @override
  State<_SpellSlotChoiceSheetContent> createState() =>
      _SpellSlotChoiceSheetContentState();
}

class _SpellSlotChoiceSheetContentState
    extends State<_SpellSlotChoiceSheetContent> {
  /// Présélectionné par identité d'objet (pas par `level`, voir la doc de
  /// [_selectedSlot]) : le premier emplacement de [widget.eligible] (déjà
  /// trié par niveau croissant, voir `castSpellFlow`) avec `remaining > 0` —
  /// même règle de repli que [SpellCastEligibility.defaultSelectedLevel],
  /// réimplémentée ici plutôt que réutilisée : cette dernière ne retourne
  /// qu'un `int`, insuffisant pour distinguer deux emplacements partageant le
  /// même niveau numérique (un de pacte, un classique).
  late CharacterSpellSlot? _selectedSlot = _defaultSelectedSlot();

  CharacterSpellSlot? _defaultSelectedSlot() {
    for (final slot in widget.eligible) {
      if (slot.remaining > 0) return slot;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: FooterScrollView(
          content: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.spellActionSheetTitle(widget.spell.name),
                  style: AppTypography.body(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.spellActionSheetSubtitle,
                  style: AppTypography.body(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final slot in widget.eligible) ...[
                  _SpellSlotOptionRow(
                    slot: slot,
                    // Identité d'objet, jamais `==`/comparaison de `.level` :
                    // `widget.eligible` est construite une seule fois par
                    // `castSpellFlow` et transmise telle quelle, l'identité reste
                    // stable pendant la durée de vie de cette sheet — seule façon
                    // fiable de distinguer un emplacement de pacte d'un
                    // emplacement classique partageant le même niveau numérique.
                    selected: identical(_selectedSlot, slot),
                    onSelect: () => setState(() => _selectedSlot = slot),
                  ),
                  if (slot != widget.eligible.last)
                    const SizedBox(height: AppSpacing.xs),
                ],
              ],
            ),
          ),
          footer: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SheetFooter(
              left: SheetButton(
                label: l10n.spellActionSheetCancelButton,
                role: SheetButtonRole.secondary,
                onPressed: () => Navigator.of(context).pop(),
              ),
              right: SheetButton(
                label: l10n.spellActionSheetCastButton,
                role: SheetButtonRole.primary,
                onPressed: _selectedSlot != null
                    ? () => Navigator.of(context).pop(_selectedSlot)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une ligne de niveau d'emplacement de la sheet de choix — enveloppe
/// [SelectableOptionTile] (réutilisé tel quel) dans un
/// `ConstrainedBox(minHeight: 44)` : sans `subtitle` (seulement un `leading`
/// discret et un titre court "Niveau {L}"), le composant seul ne garantit
/// pas une zone de tap de 44px de haut (vérifié, contrairement à ses autres
/// usages du dépôt qui portent tous un `subtitle`) — voir la consigne
/// d'accessibilité de la tâche ("ne suppose pas").
class _SpellSlotOptionRow extends StatelessWidget {
  const _SpellSlotOptionRow({
    required this.slot,
    required this.selected,
    required this.onSelect,
  });

  final CharacterSpellSlot slot;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final exhausted = slot.remaining == 0;

    final Widget? leading;
    if (exhausted) {
      leading = Text(
        l10n.spellActionSheetSlotExhaustedLabel,
        style: AppTypography.body(fontSize: 11, color: AppColors.accentBrick),
      );
    } else if (slot.total > 0) {
      leading = SpellSlotDots(slot: slot);
    } else {
      leading = Text(
        l10n.spellActionSheetSlotRemainingLabel(slot.remaining, slot.total),
        style: AppTypography.body(fontSize: 11, color: AppColors.textMuted),
      );
    }

    final tile = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: SelectableOptionTile(
        // Suffixe "(pacte)" pour distinguer un emplacement de pacte d'un
        // emplacement classique quand les deux partagent le même niveau
        // numérique (voir la doc de [CastSpellCallback]).
        title: slot.isPact
            ? l10n.spellActionSheetPactSlotLevelLabel(slot.level)
            : l10n.spellActionSheetSlotLevelLabel(slot.level),
        selected: selected,
        leading: leading,
        // No-op explicite (pas `null`) pour un niveau épuisé : voir la spec
        // visuelle ("non sélectionnable... onTap no-op").
        onTap: exhausted ? () {} : onSelect,
      ),
    );

    return exhausted ? Opacity(opacity: 0.45, child: tile) : tile;
  }
}
