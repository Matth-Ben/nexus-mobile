import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_message_card.dart';
import '../../../../core/widgets/sheet_search_field.dart';
import '../../../../core/widgets/sheet_segmented_control.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_class_feature.dart';
import '../../domain/character_detail.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/proficiency_token_resolver.dart';
import '../../domain/racial_spell_badge_resolver.dart';
import '../../domain/skill_bonus_calculator.dart';
import '../../domain/skill_name_filter.dart';
import 'character_class_features_card.dart';
import 'character_feats_card.dart';
import 'character_invocations_card.dart';
import 'character_languages_card.dart';
import 'character_proficiencies_card.dart';
import 'character_race_choices_card.dart';
import 'character_racial_traits_card.dart';
import 'character_skills_card.dart';
import 'class_feature_action_sheet.dart';
import 'proficiency_detail_panel.dart';

/// Les 2 vues du `SheetSegmentedControl` en tête de l'onglet Apt. (ticket
/// Project #7 #371, "Fiche V3") — voir la documentation de classe de
/// [CharacterSkillsTabBody].
enum _SkillsSubTab { skills, abilities }

/// Marges des listes des 2 vues (`V3Apt.dc.html:28`) : la zone de tap du
/// sélecteur prend une part de l'écart qui les en sépare.
const _listPadding = EdgeInsets.fromLTRB(
  AppSpacing.pageSide,
  AppSpacing.blockGap - SheetSegmentedControl.tapOverflow,
  AppSpacing.pageSide,
  AppSpacing.pageBottom,
);

/// Permet à `character_detail_screen.dart` (icône loupe du bandeau bois) de
/// demander l'affichage + le focus du champ de recherche "LES 18
/// COMPÉTENCES" depuis l'extérieur, y compris quand le segment "Aptitudes"
/// est actuellement affiché (ticket Project #7 #371, "Fiche V3") — un
/// `FocusNode` seul ne suffit plus depuis la scission en 2 segments : un
/// champ démonté (segment "Aptitudes" actif, `switch`/`Expanded` ne garde
/// que le segment affiché dans l'arbre) ne peut PAS devenir le focus
/// primaire tant qu'il n'est pas reconstruit — **vérifié empiriquement** en
/// écrivant ce correctif (`FocusNode.hasFocus` restait `false` après
/// `requestFocus()` sur le champ masqué, y compris en le gardant "vivant"
/// hors écran via un `IndexedStack`, tentative abandonnée : Flutter refuse
/// le focus primaire à un nœud dont l'ancêtre n'est pas correctement
/// affiché, comportement d'accessibilité correct qu'il ne faut pas
/// contourner). Ce contrôleur bascule donc explicitement le segment
/// AVANT de programmer le focus (au frame suivant, une fois le champ
/// reconstruit) plutôt que de déduire la bascule depuis l'état du
/// `FocusNode` lui-même.
///
/// Usage : `character_detail_screen.dart` possède un
/// [CharacterSkillsSearchController], le passe à
/// [CharacterSkillsTabBody.searchController], et appelle
/// [CharacterSkillsSearchController.requestFocus] depuis l'icône loupe —
/// jamais directement `FocusNode.requestFocus()` pour ce champ précis
/// (seul [CharacterSkillsTabBody] lui-même programme ce dernier appel, une
/// fois le segment "Compétences" remonté).
class CharacterSkillsSearchController {
  _CharacterSkillsSearchControllerTarget? _target;

  void _attach(_CharacterSkillsSearchControllerTarget target) {
    _target = target;
  }

  void _detach(_CharacterSkillsSearchControllerTarget target) {
    if (identical(_target, target)) _target = null;
  }

  /// Affiche le segment "Compétences" (s'il ne l'est pas déjà), puis au frame
  /// suivant remonte sa liste en haut et donne le focus au champ de recherche,
  /// qui défile avec elle. Ne fait
  /// rien si aucun [CharacterSkillsTabBody] n'est actuellement monté avec ce
  /// contrôleur (défensif : ne devrait pas arriver, l'icône qui appelle
  /// cette méthode n'est affichée que quand cet onglet l'est déjà).
  void requestFocus() => _target?._requestSearchFocus();
}

/// Interface interne implémentée par `_CharacterSkillsTabBodyState` —
/// jamais exposée au-delà de ce fichier, voir
/// [CharacterSkillsSearchController].
abstract class _CharacterSkillsSearchControllerTarget {
  void _requestSearchFocus();
}

/// Contenu de l'onglet "Aptitudes" de la fiche personnage (anciennement
/// "Compétences", voir `character_detail_tab_bar.dart::CharacterDetailTab
/// .skills`) — voir `docs/cahier-des-charges/04-fonctionnalites-app-mobile.md`,
/// section "Onglet Compétences".
///
/// Les sorts (aptitudes/emplacements) ont leur propre onglet "Sorts" — voir
/// `character_spells_tab_body.dart` — depuis la scission de cet onglet en 2.
///
/// **Scindé en 2 sous-onglets par un `SheetSegmentedControl`** (ticket Project
/// #7 #371, "Fiche V3") — bascule directe (les 2 groupes de cartes existaient
/// déjà côte à côte dans ce fichier, simple répartition, aucune carte
/// réécrite) :
/// - "Compétences" ([_SkillsSubTab.skills], segment par défaut — comportement
///   historique de cet écran avant ce chantier, et destination de l'icône
///   loupe du bandeau bois, voir [CharacterSkillsSearchController]) : les 18
///   compétences (+ recherche), maîtrises, langues connues (`V3Apt.dc.html`).
/// - "Aptitudes" ([_SkillsSubTab.abilities]) : aptitudes de classe, choix de
///   race, traits raciaux, dons, invocations connues — tout ce qui relève de
///   la classe/race/dons du personnage plutôt que du jet de dé pur. Choix
///   DA non explicité par le ticket pour [CharacterRaceChoicesCard]
///   (compétence/outil accordé par un trait racial) et
///   [CharacterInvocationsCard] (contenu magique de l'Occultiste) : classées
///   ici plutôt que dans "Compétences" (la première parce qu'elle relève de
///   la race au même titre que [CharacterRacialTraitsCard], la seconde parce
///   qu'elle relève de la classe au même titre que
///   [CharacterClassFeaturesCard]) — à ajuster facilement si
///   `direction-artistique` tranche différemment, voir le rapport de la
///   tâche qui a introduit cette scission.
///
/// [onUseFeature]/[actionsDisabled] délégués tels quels à
/// [CharacterClassFeaturesCard] — voir sa documentation de classe.
/// [onUseFeat]/[actionsDisabled] (ticket Project #7 #372) délégués de même à
/// [CharacterFeatsCard]. Le reste de l'onglet demeure en lecture seule.
///
/// `CharacterClassChoicesCard` (sous-classe/choix de classe résolus) n'est
/// plus insérée ici depuis le recettage du 13/09 — absente de la maquette
/// actuelle de cet onglet (widget conservé, juste son insertion sur cet
/// écran retirée) : signalé au chef de projet, voir le rapport de la tâche
/// qui a introduit ce retrait, faute d'un autre emplacement désigné pour ces
/// deux informations.
///
/// [CharacterRaceChoicesCard] (compétence(s)/outil(s) accordé(s) par un
/// trait racial à choix), à l'inverse, EST insérée ici (vue "Aptitudes",
/// juste après [CharacterRacialTraitsCard]) malgré l'absence de
/// `CharacterClassChoicesCard` ci-dessus — gap constaté en écrivant cette
/// carte (la consigne d'origine demandait de la monter "juste à côté" de
/// `CharacterClassChoicesCard`, qui n'existe en réalité plus sur cet écran) :
/// signalé au chef de projet plutôt que de reproduire silencieusement le
/// retrait sur cette nouvelle carte, faute d'indication contraire.
///
/// [CharacterRacialTraitsCard]/[CharacterFeatsCard] (audit chef de projet :
/// traits raciaux et dons choisis n'étaient affichés nulle part sur cette
/// fiche bien qu'existants en base) sont insérées dans la vue "Aptitudes",
/// juste après [CharacterClassFeaturesCard] — même garde `isNotEmpty` que
/// les autres cartes de cet onglet, carte entièrement masquée plutôt qu'un
/// message "Aucun(e)..." quand vide.
///
/// [CharacterRacialTraitsCard.raceId]/[CharacterRacialTraitsCard.lineageId]
/// transmis depuis [CharacterDetail] (ticket Project #7 #371, badge violet
/// "Sort(s) : {nom}") — voir sa documentation de classe.
///
/// `StatefulWidget` (depuis l'ajout du champ de recherche filtrant "LES 18
/// COMPÉTENCES", recettage du 13/09) : confort d'affichage purement local à
/// l'onglet, rien à persister (y compris le segment sélectionné : toujours
/// "Compétences" à l'ouverture de la fiche).
class CharacterSkillsTabBody extends StatefulWidget {
  const CharacterSkillsTabBody({
    required this.detail,
    required this.onUseFeature,
    required this.onUseFeat,
    this.onUseTrait,
    this.onOpenMagicalTinkering,
    this.onOpenInfusionManagement,
    this.actionsDisabled = false,
    this.searchFocusNode,
    this.searchController,
    super.key,
  });

  final CharacterDetail detail;
  final UseClassFeatureCallback onUseFeature;

  /// Action "Utiliser" de "Bricolage magique" (Artificier, plafond de
  /// concurrence, ticket Project #7 #374) — délégué tel quel à
  /// [CharacterClassFeaturesCard.onOpenMagicalTinkering], ouvre le
  /// sélecteur d'objet plutôt que de décompter [onUseFeature]. `null` par
  /// défaut : même convention que [onUseTrait] (comportement inchangé pour
  /// tout appelant qui ne le fournit pas encore, ex.
  /// `shared_character_view_screen.dart`).
  final ValueChanged<CharacterClassFeature>? onOpenMagicalTinkering;

  /// Action "Gérer" de "Infusion d'objets" (Artificier, ticket Project #7
  /// #375 — lève D93) — délégué tel quel à
  /// [CharacterClassFeaturesCard.onOpenInfusionManagement], même principe
  /// EXACT que [onOpenMagicalTinkering]. `null` par défaut : même convention
  /// (comportement inchangé pour tout appelant qui ne le fournit pas
  /// encore, ex. `shared_character_view_screen.dart`).
  final ValueChanged<CharacterClassFeature>? onOpenInfusionManagement;

  /// Action "Utiliser" un don à usage limité par repos (ticket Project #7
  /// #372) — délégué tel quel à [CharacterFeatsCard], même principe EXACT
  /// que [onUseFeature].
  final UseFeatSummaryCallback onUseFeat;

  /// Action "Utiliser" un trait racial à usage limité par repos (ticket
  /// Project #7 #373) — délégué tel quel à [CharacterRacialTraitsCard],
  /// même principe EXACT que [onUseFeat]. `null` par défaut : comportement
  /// historique inchangé (aucun bouton "Utiliser") pour tout appelant qui ne
  /// le fournit pas encore (ex. `shared_character_view_screen.dart`).
  final UseRacialTraitCallback? onUseTrait;
  final bool actionsDisabled;

  /// Focus programmatique du champ de recherche (icône loupe du bandeau
  /// bois, voir `character_detail_screen.dart`) — `null` crée un
  /// `FocusNode` entièrement interne, comportement inchangé pour les usages
  /// qui n'en ont pas besoin (ex. `shared_character_view_screen.dart`).
  /// N'appeler `requestFocus()` dessus que depuis CE widget lui-même
  /// (jamais directement par l'appelant externe) depuis l'introduction de
  /// [searchController] — voir sa documentation de classe pour le
  /// rationale complet.
  final FocusNode? searchFocusNode;

  /// `null` par défaut (comportement inchangé pour tout appelant qui n'en a
  /// pas besoin, ex. `shared_character_view_screen.dart`) — voir
  /// [CharacterSkillsSearchController].
  final CharacterSkillsSearchController? searchController;

  @override
  State<CharacterSkillsTabBody> createState() => _CharacterSkillsTabBodyState();
}

class _CharacterSkillsTabBodyState extends State<CharacterSkillsTabBody>
    implements _CharacterSkillsSearchControllerTarget {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _skillsScrollController = ScrollController();
  FocusNode? _ownedFocusNode;
  _SkillsSubTab _subTab = _SkillsSubTab.skills;

  FocusNode get _focusNode => widget.searchFocusNode ?? _ownedFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.searchFocusNode == null) _ownedFocusNode = FocusNode();
    widget.searchController?._attach(this);
  }

  /// Voir [CharacterSkillsSearchController.requestFocus] — bascule
  /// d'abord sur le segment "Compétences" (un champ masqué ne peut pas prendre
  /// le focus), puis attend le frame suivant (la reconstruction déclenchée par
  /// ce `setState` n'a pas encore eu lieu à cet instant).
  @override
  void _requestSearchFocus() {
    setState(() => _subTab = _SkillsSubTab.skills);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_skillsScrollController.hasClients) {
        unawaited(
          _skillsScrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          ),
        );
      }
      // Liste paresseuse : défilé trop loin, le champ n'est plus construit. Le
      // focus est alors pris à sa construction, pendant la remontée.
      _focusNode.requestFocus();
    });
  }

  void _clearSearch() => setState(_searchController.clear);

  @override
  void didUpdateWidget(CharacterSkillsTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchController != widget.searchController) {
      oldWidget.searchController?._detach(this);
      widget.searchController?._attach(this);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _skillsScrollController.dispose();
    widget.searchController?._detach(this);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        // Hôte limité au sélecteur : autour de tout l'onglet, les listes, qui
        // captent les touchers pour défiler, garderaient le bas de sa zone de
        // tap.
        TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageSide,
              AppSpacing.pageTop,
              AppSpacing.pageSide,
              SheetSegmentedControl.tapOverflow,
            ),
            child: SheetSegmentedControl<_SkillsSubTab>(
              value: _subTab,
              options: [
                SegmentedToggleOption(
                  value: _SkillsSubTab.skills,
                  label: l10n.characterSkillsTabBodySegmentSkills,
                ),
                SegmentedToggleOption(
                  value: _SkillsSubTab.abilities,
                  label: l10n.characterSkillsTabBodySegmentAbilities,
                ),
              ],
              onChanged: (value) => setState(() => _subTab = value),
            ),
          ),
        ),
        Expanded(
          // `IndexedStack` (jamais un `switch`/`Expanded(child: ...)` qui
          // démonterait le perdant) : garde la position de défilement de
          // chaque segment d'un aller-retour à l'autre — sans effet sur le
          // focus programmatique du champ de recherche (voir
          // [CharacterSkillsSearchController], qui bascule explicitement
          // [_subTab] avant de demander le focus plutôt que de compter sur
          // un champ masqué resté "vivant" : **vérifié empiriquement**,
          // Flutter refuse le focus primaire à un nœud dont l'ancêtre n'est
          // pas peint, offstage ou non — comportement d'accessibilité
          // correct, jamais à contourner). Les finders de test par défaut
          // (`skipOffstage: true`) ignorent déjà le segment masqué, aucun
          // impact sur les assertions `findsNothing` existantes.
          child: IndexedStack(
            index: _subTab.index,
            children: [
              _SkillsSubTabBody(
                detail: widget.detail,
                searchController: _searchController,
                focusNode: _focusNode,
                scrollController: _skillsScrollController,
                onSearchChanged: (_) => setState(() {}),
                onClearSearch: _clearSearch,
              ),
              _AbilitiesSubTabBody(
                detail: widget.detail,
                onUseFeature: widget.onUseFeature,
                onUseFeat: widget.onUseFeat,
                onUseTrait: widget.onUseTrait,
                onOpenMagicalTinkering: widget.onOpenMagicalTinkering,
                onOpenInfusionManagement: widget.onOpenInfusionManagement,
                actionsDisabled: widget.actionsDisabled,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Vue "Compétences" (`V3Apt.dc.html:33-198`, ticket Project #7 #417) : champ de
/// recherche permanent, qui défile avec la page, les 18 compétences, maîtrises,
/// langues connues. La recherche ne filtre que la carte des compétences, seule
/// remplacée par un message quand rien ne correspond.
class _SkillsSubTabBody extends StatelessWidget {
  const _SkillsSubTabBody({
    required this.detail,
    required this.searchController,
    required this.focusNode,
    required this.scrollController,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final CharacterDetail detail;
  final TextEditingController searchController;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final proficiencyBonus = ProficiencyBonusRules.forTotalLevel(
      detail.totalLevel,
    );
    final query = searchController.text.trim();
    final skillResults = SkillNameFilter.apply(
      results: SkillBonusCalculator.computeAll(
        skills: detail.skills,
        abilityScores: detail.abilityScores,
        proficiencyBonus: proficiencyBonus,
      ),
      query: query,
    );
    void openDetail(String token, ProficiencyTokenKind kind) =>
        showProficiencyDetailPanel(
          context,
          token: token,
          kind: kind,
          edition: detail.edition,
        );

    return ListView(
      controller: scrollController,
      padding: _listPadding.copyWith(top: 0),
      children: [
        // Hôte, écarts compris : la croix du champ, plus basse que 44, prend sa
        // zone de tap au-dessus et au-dessous de lui.
        TapTargetHost(
          child: Padding(
            padding: EdgeInsets.only(
              top: _listPadding.top,
              bottom: AppSpacing.blockGap,
            ),
            child: SheetSearchField(
              controller: searchController,
              focusNode: focusNode,
              hintText: l10n.characterSkillsTabBodySearchHint,
              clearTooltip: l10n.characterListSearchClearTooltip,
              onChanged: onSearchChanged,
            ),
          ),
        ),
        if (skillResults.isEmpty && query.isNotEmpty)
          SheetMessageCard(
            message: l10n.characterSkillsTabBodyNoMatchMessage(query),
            linkKey: const Key('skillsSearchClear'),
            linkLabel: l10n.characterListSearchClearTooltip,
            onTapLink: onClearSearch,
          )
        else
          CharacterSkillsCard(results: skillResults),
        if (detail.armorProficiencyNames.isNotEmpty ||
            detail.weaponProficiencyNames.isNotEmpty ||
            detail.toolProficiencyNames.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.blockGap),
          CharacterProficienciesCard(
            armorNames: detail.armorProficiencyNames,
            weaponNames: detail.weaponProficiencyNames,
            toolNames: detail.toolProficiencyNames,
            onTapArmor: (token) =>
                openDetail(token, ProficiencyTokenKind.armor),
            onTapWeapon: (token) =>
                openDetail(token, ProficiencyTokenKind.weapon),
          ),
        ],
        if (detail.knownLanguageNames.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.blockGap),
          CharacterLanguagesCard(names: detail.knownLanguageNames),
        ],
      ],
    );
  }
}

/// Vue "Aptitudes" : aptitudes de classe (avec la matrice d'états à 5 cas,
/// voir `CharacterClassFeaturesCard`), choix de race, traits raciaux, dons,
/// invocations connues — voir la documentation de classe de
/// [CharacterSkillsTabBody] pour le rationale du classement de
/// [CharacterRaceChoicesCard]/[CharacterInvocationsCard] ici plutôt que dans
/// "Compétences".
class _AbilitiesSubTabBody extends StatelessWidget {
  const _AbilitiesSubTabBody({
    required this.detail,
    required this.onUseFeature,
    required this.onUseFeat,
    required this.onUseTrait,
    required this.onOpenMagicalTinkering,
    required this.onOpenInfusionManagement,
    required this.actionsDisabled,
  });

  final CharacterDetail detail;
  final UseClassFeatureCallback onUseFeature;
  final UseFeatSummaryCallback onUseFeat;
  final UseRacialTraitCallback? onUseTrait;
  final ValueChanged<CharacterClassFeature>? onOpenMagicalTinkering;
  final ValueChanged<CharacterClassFeature>? onOpenInfusionManagement;
  final bool actionsDisabled;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: _listPadding,
      children: [
        if (detail.classFeatures.isNotEmpty) ...[
          CharacterClassFeaturesCard(
            features: detail.classFeatures,
            onUseFeature: onUseFeature,
            magicalTinkeringState: detail.magicalTinkeringState,
            onOpenMagicalTinkering: onOpenMagicalTinkering,
            onOpenInfusionManagement: onOpenInfusionManagement,
            actionsDisabled: actionsDisabled,
          ),
          const SizedBox(height: AppSpacing.blockGap),
        ],
        if (detail.racialTraits.isNotEmpty) ...[
          CharacterRacialTraitsCard(
            traits: detail.racialTraits,
            raceId: detail.raceId,
            lineageId: detail.lineageId,
            sheetInnateSpells: RacialSpellBadgeResolver.sheetInnateSpellRefs(
              detail.spells,
            ),
            characterLevel: detail.totalLevel,
            onUseTrait: onUseTrait,
            actionsDisabled: actionsDisabled,
          ),
          const SizedBox(height: AppSpacing.blockGap),
        ],
        if (CharacterRaceChoicesCard.hasContent(detail)) ...[
          CharacterRaceChoicesCard(detail: detail),
          const SizedBox(height: AppSpacing.blockGap),
        ],
        if (detail.feats.isNotEmpty) ...[
          CharacterFeatsCard(
            feats: detail.feats,
            onUseFeat: onUseFeat,
            actionsDisabled: actionsDisabled,
          ),
          const SizedBox(height: AppSpacing.blockGap),
        ],
        if (detail.knownInvocationNames.isNotEmpty)
          CharacterInvocationsCard(names: detail.knownInvocationNames),
      ],
    );
  }
}
