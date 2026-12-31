import 'package:flutter/material.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/rules/spell_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_divider.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_spell_entry.dart';
import '../../domain/character_spell_slot.dart';
import '../../domain/innate_spell_usage.dart';
import '../../domain/spell_cast_block_reason.dart';
import '../../domain/spell_components_formatter.dart';
import '../../domain/spell_status_formatter.dart';
import '../../domain/spell_subtitle_formatter.dart';
import '../../domain/spellcasting_stats.dart';
import 'cast_innate_spell_confirmation_dialog.dart';
import 'spell_action_sheet.dart';

/// Ouvre le panneau "Infos" d'un sort — gabarit B ([SheetHeaderBar], contenu
/// scrollable, pied fixe) : détail technique complet (temps d'incantation,
/// portée, composantes, durée, concentration) puis description, avec un
/// bouton "Lancer" en pied qui délègue à [castSpellFlow]. Point d'entrée
/// direct depuis une ligne de sort de l'onglet "Sorts"
/// (`character_spells_section.dart::_SpellRow`) : plus de sheet
/// intermédiaire "Infos"/"Lancer" à traverser au préalable (retirée, "Lancer"
/// étant de toute façon déjà accessible ici).
///
/// [onTogglePrepared] : voir `domain/spell_status_formatter.dart`. Le tap
/// ferme directement la sheet (comme un simple lien "Marquer comme
/// mort"/"Archiver ce personnage" ailleurs sur la fiche) plutôt que de garder
/// la sheet ouverte à jour avec l'état réseau en cours — le prochain tap sur
/// la ligne de sort rouvrira ce panneau avec l'état déjà à jour, une fois le
/// tableau de sorts rafraîchi par l'appelant (voir
/// `character_detail_screen.dart::_toggleSpellPrepared`).
///
/// Sort à double route (D43 du registre de dette technique,
/// `docs/dette-technique.md` : à la fois inné — trait racial — et
/// connu/préparé — classe) : le pied porte alors DEUX actions "Lancer"
/// indépendantes (voir [_SpellInfoPanelContent]) — le bouton principal pour
/// la route ordinaire (délègue à [castSpellFlow] comme pour tout sort),
/// et un second bouton "Lancer (sort inné)" qui, après confirmation (décision
/// utilisateur du 09/10/2026, voir `cast_innate_spell_confirmation_dialog
/// .dart` — affichée par-dessus ce panneau encore ouvert), appelle directement
/// [onCastSpell] avec `slot: null`, SANS passer par [castSpellFlow] (qui ne
/// sait raisonner que sur la route ordinaire de ce sort une fois les deux
/// lignes fusionnées en une entrée, voir sa doc) — exactement le même patron
/// que [onTogglePrepared] ci-dessous : ferme directement la sheet, l'appelant
/// gère écriture optimiste + réseau.
///
/// [spellcastingStatsByClass] (`CharacterDetail.spellcastingStatsByClass`,
/// défaut liste vide) : affiche une ligne "Sauvegarde : [Carac] · DD [X]"
/// dans le bloc technique par classe lanceuse du personnage déduite pour CE
/// sort (voir [SpellcastingStatsCalculator.statsForSpell]) — ticket
/// Project #7 #376, même calcul DD que la carte "Sorts prêts" de l'onglet
/// "Personnage" (ticket #369, `character_ready_spells_card.dart`), jamais
/// recalculé ici. Un sort partagé entre PLUSIEURS classes lanceuses du
/// personnage affiche alors PLUSIEURS lignes (une par classe, son nom
/// précisé entre parenthèses) — RAW confirmé par `regles-dnd` (Sage Advice
/// Compendium) : pas de DD canonique unique dans ce cas, le joueur choisit
/// la caractéristique à chaque lancer. Aucune ligne de classe (liste vide, ou
/// aucune classe ne correspond à ce sort — sort multiclassé d'origine
/// inconnue) plutôt qu'un DD erroné. Dès que [CharacterSpellEntry.racialInnate]
/// est renseigné, une ligne au DD RACIAL s'ajoute aux lignes de classe, ou les
/// remplace si le sort n'est lancé que par sa route innée.
///
/// [readOnly] (`false` par défaut) retire tout élément d'action de ce
/// panneau — ni [_TogglePreparedLink], ni le pied "Lancer"/"Lancer (sort
/// inné)" (boutons et messages de blocage) — pour un affichage purement
/// informatif, même principe que `item_info_panel.dart::showItemInfoPanel
/// .readOnly` : vue de partage d'un personnage (lien public `/p/:token` ou
/// fiche d'un autre membre du groupe, `shared_character_view_screen.dart`),
/// où aucune action d'écriture n'a de sens.
Future<void> showSpellInfoPanel(
  BuildContext context, {
  required CharacterSpellEntry spell,
  required List<CharacterSpellSlot> spellSlots,
  CharacterSpellSlot? pactSlot,
  List<SpellcastingStats> spellcastingStatsByClass = const [],
  required CastSpellCallback onCastSpell,
  required ToggleSpellFlagCallback onTogglePrepared,
  bool readOnly = false,
}) async {
  final shouldCast = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _SpellInfoPanelContent(
      spell: spell,
      spellSlots: spellSlots,
      pactSlot: pactSlot,
      spellcastingStatsByClass: spellcastingStatsByClass,
      readOnly: readOnly,
      onTogglePrepared: () {
        onTogglePrepared(spell);
        Navigator.of(sheetContext).pop(false);
      },
      onCastInnate: () async {
        // Confirmation affichée par-dessus ce panneau "Infos" encore ouvert
        // (décision utilisateur du 09/10/2026, voir
        // `cast_innate_spell_confirmation_dialog.dart`) : annulée, le
        // panneau reste ouvert sans rien changer ; confirmée, comportement
        // inchangé (lancer puis fermer le panneau).
        final confirmed = await showCastInnateSpellConfirmationDialog(
          sheetContext,
          spell: spell,
        );
        if (confirmed != true || !sheetContext.mounted) return;
        onCastSpell(spell, null);
        Navigator.of(sheetContext).pop(false);
      },
    ),
  );
  if (shouldCast != true || !context.mounted) return;

  await castSpellFlow(
    context,
    spell: spell,
    spellSlots: spellSlots,
    pactSlot: pactSlot,
    onCastSpell: onCastSpell,
  );
}

class _SpellInfoPanelContent extends StatelessWidget {
  const _SpellInfoPanelContent({
    required this.spell,
    required this.spellSlots,
    this.pactSlot,
    this.spellcastingStatsByClass = const [],
    this.readOnly = false,
    required this.onTogglePrepared,
    required this.onCastInnate,
  });

  final CharacterSpellEntry spell;
  final List<CharacterSpellSlot> spellSlots;
  final CharacterSpellSlot? pactSlot;

  /// Voir la documentation de [showSpellInfoPanel].
  final List<SpellcastingStats> spellcastingStatsByClass;

  /// Voir la documentation de [showSpellInfoPanel].
  final bool readOnly;
  final VoidCallback onTogglePrepared;

  /// Lancer de la route innée séparée d'un sort à double route (D43) — voir
  /// la doc de [showSpellInfoPanel]. Jamais appelée tant que [innateDualRoute]
  /// est faux (le bouton qui l'utilise n'est alors pas construit).
  final VoidCallback onCastInnate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // `null` : sort lançable par sa route ORDINAIRE. Sinon la raison est
    // affichée sous le bouton "Lancer" désactivé (priorité "non préparé",
    // voir le domaine). Pour un sort SEULEMENT inné (pas de route ordinaire
    // du tout), [SpellCastBlockReason.of] retombe entièrement sur la route
    // innée — voir sa doc.
    final blockReason = SpellCastBlockReason.of(
      spell: spell,
      spellSlots: [...spellSlots, ?pactSlot],
    );
    final canCast = blockReason == null;
    final components = SpellComponentsFormatter.format(spell.components);

    // Sort inné de niveau >= 1 : lancé sans emplacement, une fois par repos
    // long (sort mineur inné : à volonté, rien de plus à afficher). Vrai
    // aussi bien pour un sort SEULEMENT inné que pour un sort à double route
    // (D43) : voir `domain/innate_spell_usage.dart::InnateSpellUsage
    // .isLimited`.
    final innateLimited = InnateSpellUsage.isLimited(spell);
    final innateSpent =
        innateLimited && !InnateSpellUsage.hasUseAvailable(spell);

    // Sort à double route (D43) : en plus de sa route ordinaire déjà traitée
    // par [blockReason] ci-dessus, ce sort garde une route innée gratuite
    // SÉPARÉE, affichée comme un second bouton "Lancer (sort inné)" en pied
    // (voir plus bas) — jamais pour un sort SEULEMENT inné (`status ==
    // SpellStatus.innate`), dont l'UNIQUE bouton "Lancer" ci-dessus est déjà
    // celui de cette route (voir [SpellCastBlockReason.of]).
    //
    // Sort inné lançable aussi avec un emplacement par sa route raciale (Legs
    // fiélon 2024, [InnateSpellUsage.hasSlotRoute]) — SEULEMENT inné (ticket
    // Nexus #384) ou connu mais non préparé par la classe (ticket Nexus
    // #403) : même présentation qu'un sort à double route — le bouton
    // principal lance avec un emplacement ([castSpellFlow]), le second bouton
    // lance la route gratuite 1/repos long.
    final innateSlotRoute = InnateSpellUsage.hasSlotRoute(spell, [
      ...spellSlots,
      ?pactSlot,
    ]);
    final innateDualRoute =
        innateLimited &&
        (spell.status != SpellStatus.innate || innateSlotRoute);
    final racialInnate = spell.racialInnate;
    final innateBlockReason = innateDualRoute
        ? SpellCastBlockReason.ofInnateRoute(spell)
        : null;

    // "Sauvegarde : [Carac] · DD [X]" (ticket #376) : même calcul DD que la
    // carte "Sorts prêts" de l'onglet "Personnage" (ticket #369), jamais
    // recalculé ici — voir la doc de [showSpellInfoPanel]. Liste vide (aucune
    // ligne) pour un sort purement inné ou un sort multiclassé d'origine
    // inconnue. Un sort partagé entre PLUSIEURS classes lanceuses du
    // personnage (RAW confirmé par `regles-dnd`, Sage Advice Compendium : pas
    // de DD canonique unique, le joueur choisit la caractéristique à chaque
    // lancer) rend ici PLUSIEURS éléments — voir
    // [SpellcastingStatsCalculator.statsForSpell].
    //
    // Sort inné racial connu de `racial_innate_spells` (ticket Nexus #384) :
    // sa ligne utilise la caractéristique d'incantation RACIALE, jamais celle
    // d'une classe — un sort seulement inné n'a donc aucune ligne de classe
    // (avant ce ticket, un personnage mono-classe lui prêtait à tort le DD de
    // sa classe), un sort à double route (D43) garde ses lignes de classe et
    // ajoute la ligne raciale. Exception (ticket Nexus #403) : connu mais non
    // préparé, mais tenu préparé par le legs, il n'est lancé que par ce
    // dernier (avec ou sans emplacement disponible), donc au seul DD racial.
    final castOnlyByInnateRoute =
        spell.status == SpellStatus.innate ||
        (InnateSpellUsage.isKeptPreparedByInnateRoute(spell) &&
            !SpellStatusFormatter.canCast(spell));
    final spellcastingStatsForSpell =
        racialInnate != null && castOnlyByInnateRoute
        ? const <SpellcastingStats>[]
        : SpellcastingStatsCalculator.statsForSpell(
            statsByClass: spellcastingStatsByClass,
            sourceClassIds: spell.sourceClassIds,
          );
    final racialSpellcasting = racialInnate?.spellcasting;
    final hasRacialSaveRow = racialInnate != null;
    final multipleSaveRows =
        spellcastingStatsForSpell.length + (hasRacialSaveRow ? 1 : 0) > 1;
    // Une ligne par classe d'origine valide. Mono-classe (l'immense majorité
    // des cas) : une seule ligne, format historique sans nom de classe. Sort
    // partagé entre plusieurs classes lanceuses : une ligne par classe, avec
    // son nom entre parenthèses pour lever l'ambiguïté (ex. "DD 13
    // (Magicien)" / "DD 14 (Occultiste)") — jamais une seule ligne « au
    // hasard » (voir la doc de [SpellcastingStatsCalculator.statsForSpell]).
    final saveRows = [
      for (final stats in spellcastingStatsForSpell)
        _SpellInfoRow(
          label: l10n.spellInfoPanelSaveLabel,
          value: multipleSaveRows
              ? l10n.spellInfoPanelSaveValueWithClass(
                  _abilityLabel(stats.abilityKey),
                  stats.saveDc,
                  stats.className,
                )
              : l10n.spellInfoPanelSaveValue(
                  _abilityLabel(stats.abilityKey),
                  stats.saveDc,
                ),
        ),
      if (hasRacialSaveRow)
        _SpellInfoRow(
          key: const ValueKey('spellInfoRacialSaveRow'),
          label: l10n.spellInfoPanelSaveLabel,
          value: racialSpellcasting == null
              ? l10n.innateSpellAbilityPendingValue
              : multipleSaveRows
              ? l10n.innateSpellSaveValueRacial(
                  _abilityLabel(racialSpellcasting.abilityKey),
                  racialSpellcasting.saveDc,
                )
              : l10n.spellInfoPanelSaveValue(
                  _abilityLabel(racialSpellcasting.abilityKey),
                  racialSpellcasting.saveDc,
                ),
          valueColor: racialSpellcasting == null ? AppColors.accentBrick : null,
        ),
    ];

    final infoRows = <Widget>[
      ...saveRows,
      if (innateLimited)
        _SpellInfoRow(
          label: l10n.spellInfoPanelUsagesLabel,
          value: InnateSpellUsage.usageLabel(spell),
          valueColor: innateSpent ? AppColors.accentBrick : null,
          valueWeight: innateSpent ? FontWeight.w700 : null,
        ),
      _SpellInfoRow(
        label: l10n.spellInfoPanelCastingTimeLabel,
        value: spell.castingTime,
      ),
      // Déclencheur d'un sort de réaction (ticket Project #7,
      // `docs/spec-declencheur-reaction.md`) : ligne conditionnelle, absente
      // si `spell.reactionTrigger` est inconnu/vide — même traitement que la
      // ligne « Rituel » plus bas, jamais de texte "Non renseigné".
      if (spell.reactionTrigger != null && spell.reactionTrigger!.isNotEmpty)
        _SpellInfoRow(
          label: l10n.spellInfoPanelReactionTriggerLabel,
          value: spell.reactionTrigger!,
        ),
      _SpellInfoRow(label: l10n.spellInfoPanelRangeLabel, value: spell.range),
      _SpellComponentsInfoRow(formatted: components),
      _SpellInfoRow(
        label: l10n.spellInfoPanelDurationLabel,
        value: spell.duration,
      ),
      _SpellInfoRow(
        label: l10n.spellInfoPanelConcentrationLabel,
        value: spell.concentration
            ? l10n.spellInfoPanelConcentrationYes
            : l10n.spellInfoPanelConcentrationNo,
        valueColor: spell.concentration
            ? AppColors.accentTeal
            : AppColors.textMuted,
        valueWeight: spell.concentration ? FontWeight.w700 : null,
      ),
      // Rituel : information seule (jamais d'action ici, voir le lot C) ;
      // `castingTime` n'est jamais modifié, le « +10 min » est un libellé fixe.
      if (spell.ritual)
        _SpellInfoRow(
          label: l10n.spellInfoPanelRitualLabel,
          value: l10n.spellInfoPanelRitualValue,
          valueWeight: FontWeight.w700,
        ),
    ];

    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: 0.88,
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            children: [
              SheetHeaderBar(title: spell.name.toUpperCase()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    readOnly ? AppSpacing.lg : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SpellSubtitleFormatter.format(spell),
                        style: AppTypography.body(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (spell.grantSource != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.spellInfoPanelGrantSourceNote(
                            spell.grantSource!.label.toLowerCase(),
                          ),
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      if (innateLimited) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.spellInfoPanelInnateNote(
                            InnateSpellUsage.usesPerLongRest,
                          ),
                          style: AppTypography.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      // « Lancé comme un sort de niveau N » (Représailles
                      // infernales du legs 2014, ticket Nexus #384).
                      if (racialInnate?.castAtSpellLevel != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.innateSpellCastAtLevelNote(
                            racialInnate!.castAtSpellLevel!,
                          ),
                          key: const ValueKey('spellInfoCastAtLevelNote'),
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      if (innateSlotRoute) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.innateSpellSlotRouteNote(spell.level),
                          key: const ValueKey('spellInfoSlotRouteNote'),
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      if (!readOnly &&
                          SpellStatusFormatter.canTogglePrepared(spell)) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _TogglePreparedLink(
                          prepared: spell.status == SpellStatus.prepared,
                          onTap: onTogglePrepared,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      for (var i = 0; i < infoRows.length; i++) ...[
                        infoRows[i],
                        if (i < infoRows.length - 1) const SheetActionDivider(),
                      ],
                      if (spell.concentration) ...[
                        const SizedBox(height: AppSpacing.sm),
                        InfoBanner(
                          key: const ValueKey('spellConcentrationHint'),
                          icon: Icons.psychology,
                          message: l10n.spellInfoPanelConcentrationHint,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      DisplayText(
                        l10n.spellInfoPanelDescriptionTitle,
                        style: AppTypography.display(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        spell.description,
                        style: AppTypography.body(fontSize: 14, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              // Pied "Lancer"/"Lancer (sort inné)" entièrement retiré en
              // lecture seule (voir [readOnly]) — pas seulement désactivé,
              // même principe que `item_info_panel.dart::showItemInfoPanel
              // .readOnly` retirant son bouton contextuel de pied.
              if (!readOnly)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SheetFooter(
                        right: SheetButton(
                          label: l10n.spellInfoPanelCastButton,
                          role: SheetButtonRole.primary,
                          onPressed: canCast
                              ? () => Navigator.of(context).pop(true)
                              : null,
                        ),
                      ),
                      if (blockReason != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: AppTypography.maxTextScaleFactor,
                          child: Text(
                            blockReason.message,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      // Second bouton, route innée indépendante d'un sort à
                      // double route (D43) — voir [innateDualRoute]. Pour un
                      // sort SEULEMENT inné, affiché uniquement si le legs
                      // 2024 le lance aussi avec un emplacement
                      // ([innateSlotRoute]) : sinon l'unique bouton "Lancer"
                      // ci-dessus est déjà celui-ci.
                      if (innateDualRoute) ...[
                        SheetFooter(
                          topMargin: SheetFooter.gap,
                          right: SheetButton(
                            label: l10n.spellInfoPanelCastInnateButton,
                            role: SheetButtonRole.secondary,
                            onPressed: innateBlockReason == null
                                ? onCastInnate
                                : null,
                          ),
                        ),
                        if (innateBlockReason != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: AppTypography.maxTextScaleFactor,
                            child: Text(
                              innateBlockReason.message,
                              textAlign: TextAlign.center,
                              style: AppTypography.body(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lien "Préparer ce sort"/"Ne plus préparer" — calque de
/// `character_vitals_card.dart::_DeathToggleLink`/`_RestLink` (`body` 700/13,
/// zone de tap 44px min-height), icône dépendante de l'état (comme
/// `_ArchiveToggleLink`) : `Icons.bookmark_add_outlined` pour préparer,
/// `Icons.bookmark_remove_outlined` pour retirer de la préparation.
class _TogglePreparedLink extends StatelessWidget {
  const _TogglePreparedLink({required this.prepared, required this.onTap});

  final bool prepared;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Icon(
              prepared
                  ? Icons.bookmark_remove_outlined
                  : Icons.bookmark_add_outlined,
              size: 14,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            // `Flexible` : le libellé passe à la ligne plutôt que de faire
            // déborder la `Row` sur petit écran avec un texte agrandi
            // (réglage d'accessibilité) — sans effet tant qu'il tient sur
            // une ligne.
            Flexible(
              child: Text(
                prepared
                    ? l10n.spellInfoPanelUnprepareLink
                    : l10n.spellInfoPanelPrepareLink,
                style: AppTypography.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne "libellé/valeur" du bloc technique (façon "Liste de réglages" du
/// design système, voir la spec visuelle) — libellé `body 600 12px
/// textSecondary` largeur ~110px, valeur `body 400 13px textPrimary` par
/// défaut (surchageable, ex. la ligne "Concentration").
class _SpellInfoRow extends StatelessWidget {
  const _SpellInfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.valueWeight,
    super.key,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final FontWeight? valueWeight;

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
              value,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: valueWeight ?? FontWeight.w400,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Variante de [_SpellInfoRow] pour la ligne "Composantes" : le suffixe
/// description du composant matériel (voir
/// [SpellComponentsFormatted.materialDescriptionSuffix]) a besoin d'une
/// couleur distincte (`textMuted`) au sein de la même valeur, impossible
/// avec un simple `Text` — voir la spec visuelle.
class _SpellComponentsInfoRow extends StatelessWidget {
  const _SpellComponentsInfoRow({required this.formatted});

  final SpellComponentsFormatted formatted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              l10n.spellInfoPanelComponentsLabel,
              style: AppTypography.body(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: formatted.label,
                style: AppTypography.body(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                children: [
                  if (formatted.materialDescriptionSuffix != null)
                    TextSpan(
                      text: formatted.materialDescriptionSuffix,
                      style: AppTypography.body(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Libellé français d'une caractéristique d'incantation depuis sa clé
/// ([SpellcastingStats.abilityKey], toujours 'int'/'wis'/'cha' en RAW 5e —
/// voir `ClassSpellcastingRegistry`) — mapping minimal dupliqué depuis
/// `character_creation/domain/ability_score_definitions.dart`/
/// `characters/domain/multiclass_prerequisites.dart::_abilityLabel`/
/// `characters/presentation/providers/level_up_provider.dart::_abilityLabel`
/// (même convention de duplication déjà établie dans ce dépôt, voir leur
/// documentation), jamais localisé : même limitation déjà acceptée pour ces
/// trois autres usages (nom de caractéristique affiché en français quelle
/// que soit la langue de l'appareil).
String _abilityLabel(String abilityKey) => switch (abilityKey) {
  'str' => 'Force',
  'dex' => 'Dextérité',
  'con' => 'Constitution',
  'int' => 'Intelligence',
  'wis' => 'Sagesse',
  'cha' => 'Charisme',
  _ => abilityKey,
};
