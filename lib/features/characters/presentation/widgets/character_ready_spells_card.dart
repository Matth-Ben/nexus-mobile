import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_badge.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_list_row.dart';
import '../../../../core/widgets/sheet_round_button.dart';
import '../../../../core/widgets/sheet_split_row.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_spell_entry.dart';
import '../../domain/character_spell_slot.dart';
import '../../domain/innate_spell_usage.dart';
import '../../domain/ready_spells_grouper.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/spell_cast_block_reason.dart';
import '../../domain/spell_damage_dice_extractor.dart';
import '../../domain/spell_row_subtitle_formatter.dart';
import 'character_spell_slots_card.dart';
import 'character_spells_section.dart';
import 'racial_spellcasting_ability_sheet.dart';
import 'spell_action_sheet.dart';
import 'spell_info_panel.dart';

/// Carte « SORTS PRÊTS » de l'onglet « Personnage » (`V3Perso.dc.html:190-267`,
/// tickets Project #7 #369 et #420) : attaque, DD et emplacements restants, puis
/// une ligne par sort prêt ([ReadySpellsGrouper] : définition exacte), par
/// niveau croissant, sans intertitre.
///
/// Gestes :
/// - toucher une ligne ouvre le panneau « Infos » ([showSpellInfoPanel]), comme
///   dans l'onglet « Sorts » ;
/// - toucher le bouton doré d'un sort de niveau 1 ou plus le lance par
///   [castSpellFlow] : aussitôt s'il n'y a qu'un emplacement possible, sinon
///   après la fenêtre de choix. Il est grisé quand [SpellCastBlockReason.of]
///   donne une raison, et c'est alors la ligne qui répond : « Infos » dit la
///   raison ;
/// - exception (décision de Matthias du 01/01/2027) : tant qu'un sort à deux
///   routes ([InnateSpellUsage.hasDualRoute]) garde son lancer gratuit, son
///   bouton ouvre « Infos », qui propose les deux, au lieu de dépenser
///   l'emplacement sans rien dire. Il n'est alors jamais grisé, même sans
///   emplacement ;
/// - un double appui, ou une rafale, ne compte que pour un : voir
///   [_CharacterReadySpellsCardState._pressPause].
///
/// Un seul groupe de classe : ses valeurs sont sur la première ligne, sans
/// sous-titre. Plusieurs classes lanceuses, ou un Legs fiélon 2024 (ticket Nexus
/// #403) : les emplacements une seule fois en haut, puis un sous-titre par
/// groupe avec **son** attaque et **son** DD, jamais fusionnés (RAW 5e).
///
/// [onTapManage] (« Gérer › », onglet « Sorts ») est toujours câblé, même en
/// lecture seule.
class CharacterReadySpellsCard extends StatefulWidget {
  const CharacterReadySpellsCard({
    required this.detail,
    required this.onTapManage,
    this.onCastSpell,
    this.onTogglePrepared,
    this.actionsDisabled = false,
    super.key,
  });

  /// Fiche *effective* : emplacements et usages déjà dépensés compris.
  final CharacterDetail detail;
  final VoidCallback onTapManage;

  /// Mêmes callbacks que `CharacterSpellsTabBody`. [onCastSpell] nul (vue
  /// partagée) : aucun bouton doré, panneau « Infos » en lecture seule.
  final CastSpellCallback? onCastSpell;
  final ToggleSpellFlagCallback? onTogglePrepared;

  /// Verrou des sorts pendant une écriture, voir
  /// `CharacterSpellsTabBody.actionsDisabled`.
  final bool actionsDisabled;

  /// `true` si cette carte doit être affichée : au moins une classe
  /// lanceuse, ou au moins un sort du Legs fiélon — voir
  /// [ReadySpellsGrouper.hasContent]. Un autre personnage non lanceur
  /// (Barbare, Guerrier, Moine, Roublard sans sous-classe lanceuse modélisée)
  /// ne doit JAMAIS afficher cette carte, même vide — spec
  /// `direction-artistique` du ticket #369.
  static bool hasContent(CharacterDetail detail) =>
      ReadySpellsGrouper.hasContent(detail);

  @override
  State<CharacterReadySpellsCard> createState() =>
      _CharacterReadySpellsCardState();
}

class _CharacterReadySpellsCardState extends State<CharacterReadySpellsCard> {
  /// Pause pendant laquelle un nouvel appui est ignoré, et la relance. Elle
  /// bloque les boutons dorés, et toute fenêtre ouverte par la carte
  /// ([_shield]). Elle part :
  /// - d'un appui sur une ligne ou un bouton doré. Le verrou de l'écriture ne
  ///   suffit pas : hors ligne elle se termine avant le second appui d'un double
  ///   appui, qui dépenserait un second emplacement ;
  /// - de la fin d'une écriture, qui peut durer plus que la pause de l'appui ;
  /// - de la fermeture d'une fenêtre : le second appui sur son « Lancer » tombe
  ///   sur la page, peut-être sur un bouton doré.
  static const Duration _pressPause = Duration(milliseconds: 600);

  bool _paused = false;
  Timer? _pauseEnd;

  /// Voile invisible au-dessus d'une fenêtre ouverte par la carte, le temps de
  /// la pause : le second appui d'un double appui toucherait l'un de ses
  /// boutons (« Lancer », « Ne plus préparer »), ou la refermerait. Un toucher
  /// simple relance la pause, pas un glissement : sinon un joueur qui défile
  /// aussitôt la fenêtre la verrait figée. Il part avec la fenêtre si le retour
  /// système la ferme avant.
  OverlayEntry? _shield;

  /// Une fenêtre est ouverte par-dessus la page.
  bool _covered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = ModalRoute.isCurrentOf(context) == false;
    if (covered == _covered) return;
    _covered = covered;
    if (covered) return;
    _removeShield();
    _startPause();
  }

  @override
  void didUpdateWidget(CharacterReadySpellsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actionsDisabled && !widget.actionsDisabled) _startPause();
  }

  @override
  void dispose() {
    _pauseEnd?.cancel();
    _removeShield();
    super.dispose();
  }

  /// Commence la pause, ou la reprend du début.
  void _startPause() {
    _paused = true;
    _pauseEnd?.cancel();
    _pauseEnd = Timer(_pressPause, () {
      _removeShield();
      setState(() => _paused = false);
    });
  }

  void _removeShield() {
    _shield
      ?..remove()
      ..dispose();
    _shield = null;
  }

  List<CharacterSpellSlot> get _slots => [
    ...widget.detail.spellSlots,
    ?widget.detail.pactSpellSlot,
  ];

  /// Le lancer gratuit de [spell] est disponible en plus de sa route
  /// « emplacement ».
  bool _offersFreeCast(CharacterSpellEntry spell) =>
      InnateSpellUsage.hasDualRoute(spell, _slots) &&
      InnateSpellUsage.hasUseAvailable(spell);

  /// Réponse à un appui : commence la pause, puis [action]. Si elle ouvre une
  /// fenêtre, le voile la couvre.
  void _press(VoidCallback action) {
    setState(_startPause);
    action();
    if (ModalRoute.of(context)?.isCurrent != false) return;
    _removeShield();
    final shield = _shield = OverlayEntry(
      builder: (_) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _startPause,
      ),
    );
    Overlay.of(context).insert(shield);
  }

  void _cast(CharacterSpellEntry spell) {
    final onCastSpell = widget.onCastSpell;
    if (_paused || onCastSpell == null) return;
    _press(() {
      if (_offersFreeCast(spell)) {
        _openInfoPanel(spell);
        return;
      }
      unawaited(
        castSpellFlow(
          context,
          spell: spell,
          spellSlots: widget.detail.spellSlots,
          pactSlot: widget.detail.pactSpellSlot,
          onCastSpell: onCastSpell,
        ),
      );
    });
  }

  void _openInfoPanel(CharacterSpellEntry spell) => unawaited(
    showSpellInfoPanel(
      context,
      spell: spell,
      spellSlots: widget.detail.spellSlots,
      pactSlot: widget.detail.pactSpellSlot,
      spellcastingStatsByClass: widget.detail.spellcastingStatsByClass,
      onCastSpell: widget.onCastSpell ?? (_, _) {},
      onTogglePrepared: widget.onTogglePrepared ?? (_) {},
      readOnly: widget.onCastSpell == null || widget.actionsDisabled,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = widget.detail;
    final allGroups = ReadySpellsGrouper.group(detail);
    // Calculé AVANT le filtrage des groupes vides : une classe seule à avoir
    // des sorts prêts garde son sous-titre si le personnage a d'autres
    // groupes.
    final showClassLabel = allGroups.length > 1;
    final readyGroups = [
      for (final group in allGroups)
        if (!group.isEmpty) group,
    ];
    // Aucun sort prêt : les valeurs de chaque classe restent affichées.
    final groups = readyGroups.isEmpty ? allGroups : readyGroups;
    final slots = CharacterSpellSlotsCard.availableSlots(
      detail.spellSlots,
      detail.pactSpellSlot,
    );
    final titles = [
      for (final group in groups)
        _titleOf(l10n, group, showClassLabel: showClassLabel),
    ];
    final headStats = titles.length == 1 && titles.single.isEmpty
        ? _stats(l10n, groups.single)
        : const <Widget>[];
    final hasHead = headStats.isNotEmpty || slots.isNotEmpty;

    return SheetCard(
      title: l10n.characterReadySpellsCardTitle,
      trailing: SheetCardLink(
        label: l10n.characterReadySpellsCardManageLink,
        onTap: widget.onTapManage,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHead) _HeadLine(stats: headStats, slots: slots),
          for (final (index, group) in groups.indexed) ...[
            if (titles[index] case final parts when parts.isNotEmpty)
              SheetCardGroupLabel(
                parts.join(' · '),
                semanticsLabel: parts.join(', '),
                first: index == 0 && !hasHead,
                trailing: _groupTrailing(l10n, group),
              )
            // Sorts d'origine inconnue d'un multiclassé, sans titre ni DD : un
            // écart les sépare de la classe du dessus.
            else if (index > 0)
              const SizedBox(height: AppSpacing.blockGap),
            ..._rows(group, isLastGroup: index == groups.length - 1),
          ],
          if (readyGroups.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                l10n.characterReadySpellsCardEmptyMessage,
                style: AppTypography.rowSubtitle,
              ),
            ),
        ],
      ),
    );
  }

  /// « LEGS FIÉLON · CHARISME », nom de la classe si [showClassLabel], ou rien.
  List<String> _titleOf(
    AppLocalizations l10n,
    ReadySpellsGroup group, {
    required bool showClassLabel,
  }) {
    final stats = group.stats;
    final legacy = group.legacySpellcasting;
    return [
      if (group.isFiendishLegacy) ...[
        l10n.characterReadySpellsCardFiendishLegacyTitle,
        if (legacy != null)
          racialSpellcastingAbilityLabel(l10n, legacy.abilityKey),
      ] else if (showClassLabel && stats != null)
        stats.className,
    ];
  }

  /// Pastilles « Attaque +7 » et « DD 15 », aucune si elles sont inconnues.
  List<Widget> _stats(AppLocalizations l10n, ReadySpellsGroup group) {
    final legacy = group.legacySpellcasting;
    final attackBonus = group.stats?.attackBonus ?? legacy?.attackBonus;
    final saveDc = group.stats?.saveDc ?? legacy?.saveDc;
    if (attackBonus == null || saveDc == null) return const [];
    return [
      SheetBadge(
        l10n.characterReadySpellsCardAttackBadge(
          SignedModifierFormatter.format(attackBonus),
        ),
        variant: SheetBadgeVariant.strong,
      ),
      SheetBadge(
        l10n.characterReadySpellsCardSaveDcBadge(saveDc),
        variant: SheetBadgeVariant.strong,
      ),
    ];
  }

  Widget? _groupTrailing(AppLocalizations l10n, ReadySpellsGroup group) {
    final stats = _stats(l10n, group);
    if (stats.isNotEmpty) return _HeadLine.statsWrap(stats);
    return group.isFiendishLegacy
        ? Text(
            l10n.innateSpellAbilityPendingValue,
            style: AppTypography.rowNote.copyWith(color: AppColors.accentBrick),
          )
        : null;
  }

  /// Seule la toute dernière ligne de la carte n'a pas de filet.
  Iterable<Widget> _rows(ReadySpellsGroup group, {required bool isLastGroup}) {
    final spells = [for (final level in group.levels) ...level.spells];
    return [
      for (final (index, spell) in spells.indexed)
        _ReadySpellRow(
          spell: spell,
          showDivider: !isLastGroup || index < spells.length - 1,
          onTap: () => _press(() => _openInfoPanel(spell)),
          castButton: widget.onCastSpell == null || spell.level == 0
              ? null
              : _CastButton(
                  spell: spell,
                  offersFreeCast: _offersFreeCast(spell),
                  blocked:
                      !_offersFreeCast(spell) &&
                      SpellCastBlockReason.of(
                            spell: spell,
                            spellSlots: _slots,
                          ) !=
                          null,
                  writing: widget.actionsDisabled,
                  onPausedPress: _paused ? _startPause : null,
                  onPressed: () => _cast(spell),
                ),
        ),
    ];
  }
}

/// Pastilles [stats] à gauche, [slots] à droite (`V3Perso.dc.html:195-199`).
/// S'ils ne tiennent pas côte à côte (trois niveaux, grande police), les
/// emplacements passent dessous, toujours calés à droite.
class _HeadLine extends StatelessWidget {
  const _HeadLine({required this.stats, required this.slots});

  final List<Widget> stats;
  final List<CharacterSpellSlot> slots;

  static const double _gap = 10;
  static const double _runGap = 4;

  static Widget statsWrap(List<Widget> stats) =>
      Wrap(spacing: _gap, runSpacing: _runGap, children: stats);

  @override
  Widget build(BuildContext context) {
    final levels = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: _gap,
      runSpacing: _runGap,
      children: [for (final slot in slots) SpellSlotLevel.compact(slot)],
    );
    final Widget line;
    if (slots.isEmpty) {
      line = statsWrap(stats);
    } else if (stats.isEmpty) {
      line = Align(alignment: Alignment.centerRight, child: levels);
    } else if (AppTypography.isStackedText(context)) {
      line = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: _runGap,
        children: [
          statsWrap(stats),
          Align(alignment: Alignment.centerRight, child: levels),
        ],
      );
    } else {
      line = SheetSplitRow(
        gap: _gap,
        wrapGap: _runGap,
        // Largeur minimale = largeur entière : les pastilles ne se coupent pas,
        // ce sont les emplacements qui passent dessous.
        start: IntrinsicWidth(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: stats,
          ),
        ),
        end: levels,
      );
    }
    return Padding(padding: const EdgeInsets.only(bottom: 4), child: line);
  }
}

/// Ligne d'un sort prêt (`V3Perso.dc.html:200-266`).
class _ReadySpellRow extends StatelessWidget {
  const _ReadySpellRow({
    required this.spell,
    required this.showDivider,
    required this.onTap,
    required this.castButton,
  });

  final CharacterSpellEntry spell;
  final bool showDivider;
  final VoidCallback onTap;
  final Widget? castButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final damage = SpellDamageDiceExtractor.extract(
      name: spell.name,
      description: spell.description,
    );
    final dice = damage == null ? null : '${damage.count}d${damage.sides}';
    return SheetListRow(
      marker: spell.level == 0
          ? SheetRowMarker.minorSpell(
              l10n.characterReadySpellsCardCantripMarker,
            )
          : SheetRowMarker.level('${spell.level}'),
      title: spell.name,
      // Concentration et dés sont dans le libellé de la ligne.
      titleBadge: spell.concentration
          ? const ExcludeSemantics(child: SpellConcentrationBadge())
          : null,
      subtitle: SpellRowSubtitleFormatter.formatReady(spell),
      trailing: [
        if (InnateSpellUsage.isLimited(spell)) InnateSpellUsageMark(spell),
        if (dice != null)
          ExcludeSemantics(
            child: SheetBadge(dice, variant: SheetBadgeVariant.filled),
          ),
      ],
      action: castButton,
      showDivider: showDivider,
      onTap: onTap,
      semanticsLabel: [
        spell.name,
        l10n.characterReadySpellsCardLevelSemanticsLabel(spell.level),
        if (spell.concentration)
          l10n.characterSpellsSectionConcentrationSemanticLabel,
        SpellRowSubtitleFormatter.formatReady(spell, separator: ', '),
        ?dice,
      ].where((part) => part.isNotEmpty).join(', '),
    );
  }
}

/// Bouton doré « lancer » (`V3Perso.dc.html:230`) : rond de 26, zone de 44 qui
/// passe devant les lignes dessinées dessous ([TapTargetExtender.overlap]).
///
/// - [blocked] : grisé, le toucher va à la ligne, zone de 44 comprise ;
/// - [writing] : grisé, le toucher est pris sans rien faire ;
/// - [onPausedPress] non nul : pause en cours, même chose sans changer le
///   dessin, et l'appui la relance ;
/// - [offersFreeCast] : il ouvre un choix au lieu de lancer, son libellé lu le
///   dit.
class _CastButton extends StatelessWidget {
  const _CastButton({
    required this.spell,
    required this.offersFreeCast,
    required this.blocked,
    required this.writing,
    required this.onPausedPress,
    required this.onPressed,
  });

  static const double _diameter = 26;

  final CharacterSpellEntry spell;
  final bool offersFreeCast;
  final bool blocked;
  final bool writing;
  final VoidCallback? onPausedPress;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onPausedPress = this.onPausedPress;
    return TapTargetExtender(
      // Active, la zone prend le toucher à la ligne même si le bouton est grisé.
      enabled: !blocked || writing || onPausedPress != null,
      overlap: (kMinTapTargetSize.height - _diameter) / 2,
      child: Listener(
        onPointerDown: onPausedPress == null ? null : (_) => onPausedPress(),
        child: SheetRoundButton.gold(
          glyph: SheetGlyph.wand,
          diameter: _diameter,
          glyphSize: 14,
          semanticLabel: offersFreeCast
              ? l10n.characterReadySpellsCardChooseCastSemanticsLabel(
                  spell.name,
                )
              : l10n.characterReadySpellsCardCastSemanticsLabel(spell.name),
          onPressed: blocked || writing ? null : onPressed,
        ),
      ),
    );
  }
}
