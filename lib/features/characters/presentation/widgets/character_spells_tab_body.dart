import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/rules/class_spellcasting_rule.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_message_card.dart';
import '../../../../core/widgets/sheet_search_field.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_spell_entry.dart';
import '../../domain/innate_spell_usage.dart';
import '../../domain/spell_list_filter.dart';
import '../../domain/spell_name_filter.dart';
import '../../domain/spell_preparation_filter.dart';
import '../../domain/spell_status_formatter.dart';
import '../../domain/spells_by_level_grouper.dart';
import '../../domain/unsupported_caster_subclasses.dart';
import '../providers/spell_preparation_filter_preference_provider.dart';
import 'character_spell_slots_card.dart';
import 'character_spellcasting_tiles.dart';
import 'character_spells_section.dart';
import 'racial_spellcasting_ability_sheet.dart';
import 'spell_action_sheet.dart';
import 'spell_filter_bar.dart';
import 'spell_filter_sheet.dart';
import 'spell_preparation_card.dart';

/// Annonce d'accessibilité du nombre de sorts affichés (remplaçable dans les
/// tests).
typedef SpellCountAnnouncer = void Function(BuildContext context, String text);

void _defaultAnnouncer(BuildContext context, String text) {
  SemanticsService.sendAnnouncement(
    View.of(context),
    text,
    Directionality.of(context),
  );
}

/// Relie la loupe de l'en-tête bois à l'onglet Sorts affiché dessous
/// ([CharacterSpellsTabBody.controller]), même principe que
/// `CharacterInventoryTabController`. Sans onglet monté, ne fait rien.
class CharacterSpellsTabController {
  _CharacterSpellsTabBodyState? _target;

  /// Remonte la page et ouvre le champ de recherche.
  void openSearch() => _target?._openSearch();
}

/// Contenu de l'onglet « Sorts » de la fiche (`V3Sorts.dc.html`, ticket Project
/// #7 #417) : tuiles d'incantation, emplacements, sorts préparés, puis une carte
/// par niveau de sorts.
///
/// La recherche et les filtres de niveau, d'école et de concentration
/// (`domain/spell_list_filter.dart`) ne se montrent qu'à l'appui sur la loupe
/// de l'en-tête ([controller]). Fermer le champ efface les deux : jamais de
/// filtre actif sans que rien ne le dise. Ils vivent dans l'état local de
/// l'onglet, jamais écrits sur disque ni en base ; les filtres sont oubliés
/// quand la fiche affichée change de personnage. Ils se cumulent (ET) avec le
/// filtre de préparation. Les emplacements ne sont jamais filtrés.
///
/// **Le filtre de préparation, préférence globale à l'appareil (demande
/// utilisateur du 29/10/2026), est lu par `ref.watch` dans `build()`, jamais
/// par un `ref.read` figé en `initState`** :
/// `SpellPreparationFilterPreferenceController` retombe sur
/// [SpellPreparationFilter.all] tant que `sharedPreferencesProvider` n'a pas
/// résolu, ce qui est toujours le cas au premier `build()` d'un lecteur
/// anonyme (`shared_character_view_screen.dart`, rien n'y lit le provider
/// avant cet onglet).
class CharacterSpellsTabBody extends ConsumerStatefulWidget {
  const CharacterSpellsTabBody({
    required this.detail,
    required this.onCastSpell,
    required this.onTogglePrepared,
    this.onCorrectSlots,
    this.onChooseRacialSpellcastingAbility,
    this.actionsDisabled = false,
    this.controller,
    @visibleForTesting this.announcer,
    super.key,
  });

  final CharacterDetail detail;
  final CastSpellCallback onCastSpell;

  /// Bascule de préparation d'un sort. Son `Future` tient le rond du sort
  /// inactif jusqu'à la fiche à jour, ou à l'échec.
  final ToggleSpellFlagCallback onTogglePrepared;

  /// Ouvre la feuille « Corriger les emplacements » (P9, crayon de la carte
  /// EMPLACEMENTS). `null` masque le crayon (vue en lecture seule d'une fiche
  /// partagée : aucune écriture à proposer) ; [actionsDisabled] le désactive
  /// (repos ou écriture en cours).
  final VoidCallback? onCorrectSlots;

  /// Ouvre le choix de la caractéristique d'incantation des sorts innés
  /// raciaux (ticket Nexus #384) : bandeau affiché seulement si
  /// `CharacterDetail.needsRacialSpellcastingAbilityChoice` ; `null` le
  /// masque (vue en lecture seule d'une fiche partagée).
  final VoidCallback? onChooseRacialSpellcastingAbility;

  /// Voir [CharacterSpellsSection.actionsDisabled].
  final bool actionsDisabled;

  /// Loupe de l'en-tête bois.
  final CharacterSpellsTabController? controller;

  /// Annonce du nombre de sorts affichés après un changement de filtre
  /// (`null` : `SemanticsService`).
  final SpellCountAnnouncer? announcer;

  @override
  ConsumerState<CharacterSpellsTabBody> createState() =>
      _CharacterSpellsTabBodyState();
}

/// Identité d'une ligne de sort : la vue partagée peut porter deux entrées du
/// même sort, l'une innée et l'autre de classe.
typedef _SpellKey = (int id, bool innateRoute);

class _CharacterSpellsTabBodyState
    extends ConsumerState<CharacterSpellsTabBody> {
  bool _searchOpen = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  SpellListFilter _filter = SpellListFilter.none;
  int _visibleSpellCount = 0;

  /// Bascules de préparation en cours, par sort. La valeur identifie l'envoi :
  /// si le panneau « Infos » en lance un second, c'est lui qui libère le rond.
  final Map<int, Object> _toggles = {};

  /// Tri « préparés d'abord » figé tant que l'onglet reste affiché (décision
  /// du 31/12/2026) : un sort préparé d'un appui sur son rond ne bouge pas sous
  /// le doigt, un second appui au même endroit l'annule.
  ///
  /// [_sortedView] et [_sortedSpells] disent pour quoi il a été calculé ; il
  /// est refait dès que l'un des deux change. Quitter l'onglet détruit cet
  /// état, donc y revenir le refait aussi.
  Object? _sortedView;
  Set<_SpellKey> _sortedSpells = const {};
  Set<_SpellKey> _awaitingAtSort = const {};

  @override
  void initState() {
    super.initState();
    widget.controller?._target = this;
  }

  @override
  void didUpdateWidget(CharacterSpellsTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.controller, oldWidget.controller)) {
      _detach(oldWidget.controller);
      widget.controller?._target = this;
    }
    // Un autre personnage sous la même instance d'onglet : les filtres et les
    // envois de l'ancien ne doivent pas suivre.
    if (oldWidget.detail.id != widget.detail.id) {
      _filter = SpellListFilter.none;
      _toggles.clear();
    }
    // Plus aucun sort : le champ disparaît, il ne doit pas revenir avec son
    // texte au prochain ajout.
    if (widget.detail.spells.isEmpty && _searchOpen) {
      _resetSearch();
      _filter = SpellListFilter.none;
    }
  }

  @override
  void dispose() {
    _detach(widget.controller);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _detach(CharacterSpellsTabController? controller) {
    if (identical(controller?._target, this)) controller?._target = null;
  }

  /// Remonte la page, ouvre le champ de recherche en premier bloc et lui donne
  /// le focus. Déjà ouvert : y ramène.
  void _openSearch() {
    if (widget.detail.spells.isEmpty) return;
    setState(() => _searchOpen = true);
    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
      );
    }
    // Champ pas encore construit : le focus est pris à sa construction.
    _searchFocusNode.requestFocus();
  }

  void _resetSearch() {
    _searchOpen = false;
    _searchController.clear();
    _searchFocusNode.unfocus();
  }

  void _closeSearch() {
    setState(_resetSearch);
    _setFilter(SpellListFilter.none);
  }

  /// Persiste [filter] : `setFilter` affecte son `state` avant d'écrire sur le
  /// disque, l'affichage suit donc aussitôt.
  void _setPreparationFilter(SpellPreparationFilter filter) {
    unawaited(
      ref
          .read(spellPreparationFilterPreferenceControllerProvider.notifier)
          .setFilter(filter),
    );
  }

  /// Applique [filter] puis annonce le nombre de sorts affichés une fois
  /// l'arbre reconstruit.
  void _setFilter(SpellListFilter filter) {
    if (filter == _filter) return;
    setState(() => _filter = filter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final announce = widget.announcer ?? _defaultAnnouncer;
      announce(
        context,
        AppLocalizations.of(context)!
            .spellFilterResultCountAnnouncement(_visibleSpellCount),
      );
    });
  }

  Future<void> _openFilterSheet() async {
    // Sinon le champ reprend le focus, et le clavier revient, à la fermeture.
    _searchFocusNode.unfocus();
    final spells = widget.detail.spells;
    final result = await showSpellFilterSheet(
      context,
      current: _filter,
      levels: SpellListFilter.presentLevels(spells),
      schools: SpellListFilter.presentSchools(spells),
    );
    if (result != null && mounted) _setFilter(result);
  }

  /// Le rond, le décompte et la jauge ne changent qu'avec la fiche : aucun état
  /// optimiste, seulement le rond tenu inactif en attendant.
  ///
  /// L'envoi part même si l'onglet n'est plus là : le panneau « Infos » lui
  /// survit quand une relecture de la fiche échoue derrière lui.
  Future<void> _togglePrepared(CharacterSpellEntry spell) async {
    final sending = Object();
    if (mounted) setState(() => _toggles[spell.id] = sending);
    try {
      await widget.onTogglePrepared(spell);
    } finally {
      if (mounted && identical(_toggles[spell.id], sending)) {
        setState(() => _toggles.remove(spell.id));
      }
    }
  }

  static _SpellKey _keyOf(CharacterSpellEntry spell) =>
      (spell.id, spell.hasInnateRoute);

  /// Sorts visibles par niveau, dans l'ordre figé (voir [_sortedView]).
  /// [view] : filtres et recherche affichés.
  List<SpellLevelGroup> _sortedGroups(
    List<CharacterSpellEntry> visibleSpells, {
    required Object view,
  }) {
    final spells = {for (final spell in widget.detail.spells) _keyOf(spell)};
    if (view != _sortedView || !setEquals(spells, _sortedSpells)) {
      _sortedView = view;
      _sortedSpells = spells;
      _awaitingAtSort = {
        for (final spell in widget.detail.spells)
          if (InnateSpellUsage.awaitsPreparation(spell)) _keyOf(spell),
      };
    }
    return SpellsByLevelGrouper.group(
      visibleSpells,
      preparedFirst: true,
      awaitsPreparation: (spell) => _awaitingAtSort.contains(_keyOf(spell)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = widget.detail;
    final slots = CharacterSpellSlotsCard.availableSlots(
      detail.spellSlots,
      detail.pactSpellSlot,
    );
    final statsByClass = detail.spellcastingStatsByClass;
    final onChooseAbility = widget.onChooseRacialSpellcastingAbility;

    // Tous les sorts que le personnage possède sont affichés, y compris ceux
    // restant à préparer : pour les classes à préparation « liste complète »
    // (Clerc/Druide/Paladin), `CharacterRepository` a déjà fusionné toute la
    // liste de la classe dans `detail.spells`. C'est le filtre de
    // [SpellPreparationCard] qui les masque.
    final classLimits = detail.preparedSpellsByClass;
    final hasPreparation =
        classLimits.isNotEmpty &&
        detail.spells.any(SpellStatusFormatter.canTogglePrepared);
    final preferredFilter = ref.watch(
      spellPreparationFilterPreferenceControllerProvider,
    );
    // Sans la carte, rien ne montrerait qu'un filtre est actif.
    final preparationFilter = hasPreparation
        ? preferredFilter
        : SpellPreparationFilter.all;

    final head = [
      if (_searchOpen) _searchBlock(l10n),
      if (onChooseAbility != null &&
          detail.needsRacialSpellcastingAbilityChoice)
        RacialSpellcastingAbilityBanner(
          onChoose: onChooseAbility,
          enabled: !widget.actionsDisabled,
        ),
      if (statsByClass.isNotEmpty)
        CharacterSpellcastingTiles(statsByClass: statsByClass),
      if (slots.isNotEmpty)
        CharacterSpellSlotsCard(
          slots: slots,
          onCorrect: widget.onCorrectSlots,
          correctEnabled: !widget.actionsDisabled,
        ),
      if (hasPreparation)
        SpellPreparationCard(
          filter: preparationFilter,
          onFilterChanged: _setPreparationFilter,
          classLimits: classLimits,
        ),
    ];

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.only(bottom: AppSpacing.pageBottom),
      children: [
        // Hôte commun, marges et écarts compris : le crayon, le ⓘ, les puces et
        // la croix de la recherche, plus petits que 44, prennent leur zone de
        // tap autour d'eux.
        TapTargetHost(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageSide,
              AppSpacing.pageTop,
              AppSpacing.pageSide,
              head.isEmpty ? 0 : AppSpacing.blockGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.blockGap,
              children: head,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageSide),
          child: detail.spells.isEmpty
              ? _emptyCard(l10n, hasSlots: slots.isNotEmpty)
              : _spellCards(l10n, preparationFilter),
        ),
      ],
    );
  }

  /// Champ ouvert par la loupe, bouton « Filtres » à sa droite, puis les puces
  /// des filtres actifs.
  Widget _searchBlock(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.blockGap,
    children: [
      Row(
        spacing: 8,
        children: [
          Expanded(
            child: SheetSearchField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              hintText: l10n.characterSpellsTabBodySearchHint,
              clearTooltip: l10n.characterSpellsTabBodySearchClearTooltip,
              closeTooltip: l10n.characterSpellsTabBodySearchCloseTooltip,
              onChanged: (_) => setState(() {}),
              onClose: _closeSearch,
            ),
          ),
          SpellFilterButton(
            count: _filter.activeCount,
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      if (_filter.isActive)
        SpellActiveFiltersRow(filter: _filter, onChanged: _setFilter),
    ],
  );

  Widget _spellCards(
    AppLocalizations l10n,
    SpellPreparationFilter preparationFilter,
  ) {
    final detail = widget.detail;
    final query = _searchController.text;
    final visibleSpells = _filter.apply(
      preparationFilter.apply(
        SpellNameFilter.apply(spells: detail.spells, query: query),
      ),
    );
    _visibleSpellCount = visibleSpells.length;
    final groups = _sortedGroups(
      visibleSpells,
      view: (detail.id, preparationFilter, _filter, query),
    );
    if (groups.isEmpty) {
      return _noMatchCard(l10n, preparationFilter, query.trim());
    }
    return CharacterSpellsSection(
      groups: groups,
      spellSlots: detail.spellSlots,
      pactSlot: detail.pactSpellSlot,
      spellcastingStatsByClass: detail.spellcastingStatsByClass,
      raceName: detail.raceName,
      togglingSpellIds: _toggles.keys.toSet(),
      onCastSpell: widget.onCastSpell,
      onTogglePrepared: _togglePrepared,
      actionsDisabled: widget.actionsDisabled,
    );
  }

  /// Aucun sort sur la fiche.
  ///
  /// Un personnage qui a des emplacements (sous-classe lanceuse du
  /// Guerrier/Roublard, multiclassage...) est un lanceur même si sa classe n'en
  /// est pas un par défaut (`ClassSpellcastingRegistry`). Pour un tiers-lanceur
  /// que l'app ne gère pas (Chevalier occulte, Escroc arcanique — V2-5), le
  /// message dit la limite au lieu d'affirmer à tort que le personnage ne lance
  /// pas de sorts.
  Widget _emptyCard(AppLocalizations l10n, {required bool hasSlots}) {
    final classes = widget.detail.classes;
    final isSpellcaster =
        hasSlots ||
        classes.any(
          (row) =>
              ClassSpellcastingRegistry.ruleForFrenchName(row.className)
                  .isCaster,
        );
    if (isSpellcaster) {
      return SheetMessageCard(
        icon: Icons.auto_fix_high_outlined,
        title: l10n.characterSpellsTabBodyEmptyStateTitle,
        message: l10n.characterSpellsTabBodyEmptyStateBody,
      );
    }
    return SheetMessageCard(
      icon: Icons.auto_fix_high_outlined,
      message: UnsupportedCasterSubclasses.anyMatches(classes)
          ? l10n.characterSpellsTabBodyUnsupportedCasterMessage
          : l10n.characterSpellsTabBodyNonCasterMessage,
    );
  }

  /// Des sorts existent, mais aucun ne passe : le lien lève ce qui les cache,
  /// le filtre avancé d'abord, puis la recherche, puis le filtre de
  /// préparation.
  Widget _noMatchCard(
    AppLocalizations l10n,
    SpellPreparationFilter preparationFilter,
    String query,
  ) {
    if (_filter.isActive) {
      return Semantics(
        container: true,
        liveRegion: true,
        child: SheetMessageCard(
          message: l10n.spellFilterNoMatchMessage,
          linkKey: const Key('spellsFilterReset'),
          linkLabel: l10n.spellFilterNoMatchResetButton,
          onTapLink: () => _setFilter(SpellListFilter.none),
        ),
      );
    }
    final kind = switch (preparationFilter) {
      SpellPreparationFilter.all => l10n.characterSpellsTabBodyNoMatchAllLabel,
      SpellPreparationFilter.prepared =>
        l10n.characterSpellsTabBodyNoMatchPreparedLabel,
      SpellPreparationFilter.unprepared =>
        l10n.characterSpellsTabBodyNoMatchUnpreparedLabel,
    };
    if (query.isNotEmpty) {
      return SheetMessageCard(
        message: l10n.characterSpellsTabBodyNoMatchMessageQuery(kind, query),
        linkKey: const Key('spellsSearchClear'),
        linkLabel: l10n.characterSpellsTabBodySearchClearTooltip,
        onTapLink: () => setState(_searchController.clear),
      );
    }
    return SheetMessageCard(
      message: l10n.characterSpellsTabBodyNoMatchMessageEmpty(kind),
      linkKey: const Key('spellsFilterShowAll'),
      linkLabel: l10n.characterInventoryTabBodyShowAllButton,
      onTapLink: () => _setPreparationFilter(SpellPreparationFilter.all),
    );
  }
}
