import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/rules/character_class.dart';
import '../../../core/rules/spell_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/bottom_bar_inset_reporter.dart';
import '../../../core/widgets/bottom_tab_bar.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/sheet_glyph.dart';
import '../../../core/widgets/undo_snack_bar.dart';
import '../../../core/widgets/wood_back_header.dart';
import '../../../core/widgets/wood_header_icon_button.dart';
import '../../../core/widgets/wood_header_surface.dart';
import '../../../l10n/app_localizations.dart';
import '../../character_creation/domain/ability_score_rules.dart';
import '../../xml_export/presentation/character_xml_export_action.dart';
import '../data/character_repository.dart';
import '../data/racial_spellcasting_ability_repository.dart';
import '../domain/armor_slot_rules.dart';
import '../domain/attunement_rules.dart';
import '../domain/character_class_feature.dart';
import '../domain/character_feat_summary.dart';
import '../domain/character_detail.dart';
import '../domain/character_failure.dart';
import '../domain/character_inventory_item.dart';
import '../domain/character_racial_trait.dart';
import '../domain/character_spell_entry.dart';
import '../domain/character_spell_slot.dart';
import '../domain/condition_type.dart';
import '../domain/spell_cast_block_reason.dart';
import '../domain/spell_status_formatter.dart';
import '../domain/currency_kind.dart';
import '../domain/custom_item_edit_rules.dart';
import '../domain/custom_item_enrichment.dart';
import '../domain/hit_dice_pool.dart';
import '../domain/hp_adjustment.dart';
import '../domain/innate_spell_usage.dart';
import '../domain/inventory_catalog_item.dart';
import '../domain/magical_tinkering_eligible_items.dart';
import '../domain/magical_tinkering_property.dart';
import '../domain/rest_type.dart';
import '../domain/reward_item_draft.dart';
import '../domain/weapon_slot.dart';
import '../domain/weapon_slot_rules.dart';
import '../domain/write_outcome.dart';
import 'providers/character_conditions_providers.dart';
import 'providers/character_detail_provider.dart';
import 'providers/character_last_opened_provider.dart';
import 'providers/character_providers.dart';
import 'providers/pact_weapon_providers.dart';
import '../../character_creation/presentation/widgets/character_edit_flow.dart';
import '../../character_creation/presentation/widgets/step_help_sheet.dart';
import '../domain/character_sheet_help.dart';
import 'widgets/add_reward_sheet.dart';
import 'widgets/armor_class_bonus_sheet.dart';
import 'widgets/character_death_confirmation_dialog.dart';
import 'widgets/character_delete_confirmation.dart';
import 'widgets/character_detail_tab_bar.dart';
import 'widgets/character_equipment_tab_body.dart';
import 'widgets/character_header_title_content.dart';
import 'widgets/character_inventory_header_actions.dart';
import 'widgets/character_inventory_tab_body.dart';
import 'widgets/character_personnage_tab_body.dart';
import 'widgets/custom_item_form_sheet.dart';
import 'widgets/character_sticky_banners.dart';
import 'widgets/character_skills_tab_body.dart';
import 'widgets/character_spells_tab_body.dart';
import 'widgets/character_story_screen.dart';
import 'widgets/conditions_sheet.dart';
import 'widgets/free_dice_roll_button.dart';
import 'widgets/hp_adjustment_sheet.dart';
import 'widgets/infusion_management_sheet.dart';
import 'widgets/magical_tinkering_item_picker_sheet.dart';
import 'widgets/pact_weapon_picker_sheet.dart';
import 'widgets/portrait_upload_sheet.dart';
import 'widgets/prepare_spells_sheet.dart';
import 'widgets/racial_spellcasting_ability_sheet.dart';
import 'widgets/rest_sheet.dart';
import 'widgets/spell_slot_correction_sheet.dart';
import 'widgets/spell_slot_used_snack_bar.dart';
import 'character_failure_l10n.dart';

/// « Annuler » après un archivage depuis la fiche (V5-6) :
/// `setArchived(isArchived: false)` puis invalidation de la fiche et de la
/// liste. Réussite silencieuse ; hors ligne, le personnage reste archivé
/// (jamais mis en file) et le message habituel est affiché ; erreur : message
/// générique existant. N'utilise que des valeurs capturées avant l'`await`
/// d'origine (la fiche peut être fermée entre-temps).
Future<void> _undoArchiveFromDetail({
  required CharacterRepository repository,
  required ProviderContainer container,
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required String characterId,
}) async {
  void say(String message) =>
      messenger.showSnackBar(SnackBar(content: Text(message)));
  try {
    final outcome = await repository.setArchived(
      characterId: characterId,
      isArchived: false,
    );
    if (outcome == WriteOutcome.rejectedOffline) {
      say(l10n.characterOfflineNotPersistedMessage);
      return;
    }
    container.invalidate(characterDetailProvider(characterId));
    container.invalidate(charactersProvider);
  } on CharacterFailure catch (failure) {
    say(failure.localizedWith(l10n));
  } catch (_) {
    say(l10n.characterCardActionSheetUpdateStatusGenericError);
  }
}

/// Actions du menu "…" du bandeau bois de l'onglet "Personnage" (recettage
/// direction-artistique du 13/09) — regroupe "Exporter en XML" (déjà
/// existant, précédemment sa propre icône) et les liens "Archiver ce
/// personnage"/"Désarchiver"/"Marquer comme mort"/"Ressusciter" (relogés
/// depuis le pied de `CharacterVitalsCard`, voir sa documentation de classe),
/// ainsi que "Supprimer le personnage" (demande utilisateur, seul menu
/// "paramètres" existant pour un personnage dans ce dépôt — voir
/// `_CharacterDetailScreenState._deleteCharacter`).
enum _CharacterHeaderMenuAction {
  /// "Modifier" : rouvre l'assistant de création en mode modification
  /// (`startCharacterEdit`, demande utilisateur du 2026-09-25).
  edit,
  exportXml,
  toggleArchived,
  toggleDead,
  delete,
}

/// Fiche personnage, route `/characters/:id` — remplace
/// `CharacterDetailPlaceholderScreen`. Les 5 onglets (voir
/// `CharacterDetailTab`) ont désormais tous un vrai contenu : "Personnage",
/// "Aptitudes", "Sorts", "Équip." (contenu provisoire, voir
/// `character_equipment_tab_body.dart`) et "Inventaire". "Histoire" n'est
/// plus l'un de ces onglets depuis le chantier "Fiche V3" (ticket Project
/// #7 #368) : son contenu reste accessible via le bouton "Histoire" de
/// l'onglet "Personnage" (`showCharacterStoryScreen`).
class CharacterDetailScreen extends ConsumerStatefulWidget {
  const CharacterDetailScreen({required this.characterId, super.key});

  final String characterId;

  @override
  ConsumerState<CharacterDetailScreen> createState() =>
      _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends ConsumerState<CharacterDetailScreen> {
  CharacterDetailTab _tab = CharacterDetailTab.character;

  /// Focus programmatique du champ de recherche de l'onglet "Aptitudes"
  /// (icône loupe du bandeau bois, recettage direction-artistique du
  /// 13/09) — voir `CharacterSkillsTabBody.searchFocusNode`.
  final FocusNode _skillsSearchFocusNode = FocusNode();

  /// Bascule le segment "Compétences" (s'il ne l'est pas déjà, ticket
  /// Project #7 #371) et remonte sa liste avant de déléguer le focus à
  /// [_skillsSearchFocusNode] — voir `CharacterSkillsSearchController`.
  final CharacterSkillsSearchController _skillsSearchController =
      CharacterSkillsSearchController();

  /// Relie la loupe de l'en-tête à l'onglet Sorts.
  final CharacterSpellsTabController _spellsController =
      CharacterSpellsTabController();

  /// Relie la loupe et le « + » de l'en-tête à l'onglet Sac.
  final CharacterInventoryTabController _inventoryController =
      CharacterInventoryTabController();

  @override
  void initState() {
    super.initState();
    // Tri « Dernière ouverture » de la liste (P18) : horodatage LOCAL écrit à
    // l'ouverture de la fiche (jamais synchronisé, voir
    // `CharacterLastOpened`). Best-effort : un échec d'écriture locale ne
    // doit jamais gêner l'ouverture de la fiche.
    unawaited(
      ref
          .read(characterLastOpenedProvider.notifier)
          .record(widget.characterId)
          .catchError((Object _) {}),
    );
  }

  @override
  void dispose() {
    // Le SnackBar « Annuler » vit au niveau du `ScaffoldMessenger` (au-dessus
    // de cet écran) : il ne doit pas survivre à la fiche dont il annule un
    // lancer.
    _dismissUndoSnackBar();
    _skillsSearchFocusNode.dispose();
    super.dispose();
  }

  /// SnackBar « Emplacement utilisé / Annuler » (P9) actuellement affiché,
  /// `null` sinon. Un seul à la fois, et seul le dernier lancer est annulable.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _undoSnackBar;

  /// Ferme le SnackBar d'annulation, s'il y en a un : nouveau lancer (de
  /// n'importe quel type), repos (qui réinitialise les emplacements) ou
  /// fermeture de l'écran.
  void _dismissUndoSnackBar() {
    final controller = _undoSnackBar;
    _undoSnackBar = null;
    controller?.close();
  }

  /// Affiche le SnackBar unique d'un lancer qui a consommé un emplacement
  /// ([isPact] : magie de pacte), avec l'action « Annuler » (P9). [queued] :
  /// lancer mis en file hors ligne, le message « sera synchronisé » est
  /// fusionné dans ce même SnackBar.
  void _showSlotUsedSnackBar(
    AppLocalizations l10n, {
    required int level,
    required bool isPact,
    required bool queued,
    required bool concentration,
  }) {
    if (!mounted) return;
    final message = isPact
        ? l10n.spellPactSlotUsedSnackBarMessage
        : l10n.spellSlotUsedSnackBarMessage(level);
    final concentrationMessage = concentration
        ? l10n.spellConcentrationRequiredMessage
        : null;
    final controller = showSpellSlotUsedSnackBar(
      context,
      message: message,
      undoLabel: l10n.spellSlotUsedSnackBarUndoLabel,
      announcement: l10n.spellSlotUsedSnackBarAnnouncement(
        concentrationMessage == null
            ? message
            : '$message. $concentrationMessage',
      ),
      concentrationMessage: concentrationMessage,
      offlineMessage: queued ? _offlineQueuedMessage(l10n) : null,
      onUndo: () => unawaited(_undoSlotUse(level: level, isPact: isPact)),
    );
    _undoSnackBar = controller;
    unawaited(
      controller.closed.then((_) {
        if (identical(_undoSnackBar, controller)) _undoSnackBar = null;
      }),
    );
  }

  /// « Annuler » après un lancer (P9) : rend UN emplacement du niveau
  /// consommé, en **+1 relatif sur la valeur effective actuelle** (jamais un
  /// retour à une valeur figée : un repos ou une correction survenus entre-
  /// temps ne sont pas écrasés), borné à 0 utilisé. Même écriture absolue
  /// `spell_slot` que le lancer, en ligne ou en file hors ligne.
  Future<void> _undoSlotUse({required int level, required bool isPact}) async {
    if (!mounted) return;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    CharacterSpellSlot? slot;
    if (isPact) {
      slot = effective.pactSpellSlot;
    } else {
      for (final candidate in effective.spellSlots) {
        if (!candidate.isPact && candidate.level == level) slot = candidate;
      }
    }
    if (slot == null) return;
    final newUsed = math.max(0, slot.used - 1);
    if (newUsed == slot.used) return;
    await _setSlotUsed(level: slot.level, isPact: isPact, newUsed: newUsed);
  }

  /// Écrit la valeur absolue [newUsed] de `slots_used` pour un niveau
  /// d'emplacement ([isPact] : pool de pacte) — annulation d'un lancer et
  /// correction manuelle (P9). Même patron optimiste et même file `spell_slot`
  /// que [_castSpell] (aucun nouveau kind) : surcouche locale immédiate,
  /// écriture (en file hors ligne), revert si elle échoue, réaffirmation si un
  /// repos a été appliqué entre-temps ([_restGeneration]).
  Future<void> _setSlotUsed({
    required int level,
    required bool isPact,
    required int newUsed,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final previousOverride = isPact
        ? _localPactSlotUsed
        : _localSpellSlotsUsed[level];
    final myRestGeneration = _restGeneration;
    setState(() {
      if (isPact) {
        _localPactSlotUsed = newUsed;
        _pactSlotQueued = false;
      } else {
        _localSpellSlotsUsed = {..._localSpellSlotsUsed, level: newUsed};
        _queuedSlotLevels.remove(level);
      }
    });

    void revert() {
      if (!mounted || _restGeneration != myRestGeneration) return;
      setState(() {
        if (isPact) {
          _localPactSlotUsed = previousOverride;
        } else {
          _localSpellSlotsUsed = _withRevertedOverride(
            _localSpellSlotsUsed,
            level,
            previousOverride,
          );
        }
      });
    }

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .castSpell(
            characterId: widget.characterId,
            slotLevel: level,
            slotsUsed: newUsed,
            isPactSlot: isPact,
          );
      if (_restGeneration != myRestGeneration) {
        if (isPact) {
          await _reassertPactSlotState();
        } else {
          await _reassertSpellSlotState(level);
        }
        return;
      }
      if (outcome == WriteOutcome.queued) {
        if (isPact) {
          _pactSlotQueued = true;
        } else {
          _queuedSlotLevels.add(level);
        }
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
    } on CharacterFailure catch (failure) {
      revert();
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      revert();
      _showSnackBar(l10n.spellSlotCorrectionErrorMessage);
    }
  }

  /// Ouvre la feuille « Corriger les emplacements » (P9).
  void _openSlotCorrection() {
    unawaited(
      showSpellSlotCorrectionSheet(
        context,
        characterId: widget.characterId,
        effectiveOf: _effectiveDetail,
        isBusy: () => _isApplyingRest,
        onSetUsed: (slot, newUsed) => unawaited(
          _setSlotUsed(
            level: slot.level,
            isPact: slot.isPact,
            newUsed: newUsed,
          ),
        ),
      ),
    );
  }

  /// État PV optimiste local, en avance sur la dernière valeur confirmée par
  /// le serveur (`detail.currentHp`/`temporaryHp`) — `null` tant qu'aucune
  /// écriture PV n'est en cours/pas encore confirmée.
  ///
  /// Corrige un bug confirmé en revue QA (voir
  /// `test/features/characters/presentation/character_detail_hp_stepper_race_test.dart`) :
  /// sans cet état, deux taps rapides sur le stepper "+"/"-" du bandeau PV
  /// calculaient tous les deux leur nouvelle valeur à partir du même
  /// `detail` (l'état du dernier build), capturé dans la closure du premier
  /// tap — le second aller-retour réseau réécrivait alors la même valeur
  /// que le premier au lieu d'incrémenter à nouveau, perdant silencieusement
  /// un point de soin/dégât. [_effectiveDetail] fusionne cet état local par
  ///-dessus le dernier `detail` connu pour que tout calcul ultérieur
  /// (accumulation d'un second tap, mais aussi l'affichage du bandeau PV)
  /// reparte de la valeur réellement voulue par le joueur, pas de la valeur
  /// serveur potentiellement obsolète le temps d'un aller-retour réseau.
  HpState? _localHpState;

  /// D193 : même principe que pour [_localHpState] (dernière
  /// écriture PV mise en file). N'est prise en compte que si aucune écriture
  /// PV n'est en vol ([_hpWritesInFlight]), pour ne jamais relâcher une
  /// valeur plus récente que celle de la file.
  bool _hpQueued = false;
  int _hpWritesInFlight = 0;

  /// D193 : identifiants de [_localInnateUsesSpent] / [_localFeatureUsesRemaining]
  /// dont la dernière écriture a été mise en file (voir [_queuedSlotLevels]).
  final Set<int> _queuedInnateSpellIds = {};
  final Set<int> _queuedFeatureIds = {};

  /// Équivalent EXACT de [_queuedFeatureIds] pour [_localFeatUsesRemaining]
  /// (ticket Project #7 #372).
  final Set<int> _queuedFeatIds = {};

  /// Équivalent EXACT de [_queuedFeatIds] pour
  /// [_localRaceTraitUsesRemaining] (ticket Project #7 #373).
  final Set<int> _queuedRaceTraitIds = {};

  /// Conditions optimistes locales (P6), affichées dès l'enregistrement du
  /// sélecteur d'états puis relâchées par le `ref.listen` de [build] dès que
  /// la fiche relue les porte ; remise à sa valeur précédente si l'écriture
  /// échoue ([_saveConditions]). `null` = rien en vol.
  List<ConditionType>? _localConditions;

  /// Compteur incrémenté par tout repos réussi ([_applyRest], court ou
  /// long) — sert à détecter qu'un ajustement resté en vol (PV via
  /// [_applyHpState], emplacement de sort via [_castSpell], ou utilisation
  /// d'aptitude via [_useClassFeature]) a été dépassé par un repos démarré
  /// entre-temps : sans ce garde-fou, l'écriture tardive de l'ajustement
  /// obsolète écrasait silencieusement en base le résultat du repos une fois
  /// son propre appel réseau enfin résolu (perte de données confirmée en
  /// revue QA, voir
  /// `test/features/characters/presentation/character_detail_rest_stale_hp_test.dart`/
  /// `character_detail_rest_stale_spell_slot_test.dart`/
  /// `character_detail_rest_stale_feature_uses_test.dart`).
  ///
  /// Un seul compteur partagé plutôt qu'un par domaine (PV/emplacements de
  /// sorts/aptitudes) : un repos (même court, qui ne touche ni les PV ni les
  /// emplacements de sorts) reste un événement qui peut invalider *au moins
  /// une* de ces trois surcouches optimistes (`character_feature_uses` est
  /// réinitialisée par les deux types de repos, voir `_resetFeatureUses`
  /// côté `CharacterRepository.applyRest`) — un domaine non concerné par un
  /// repos donné se contente alors d'une réaffirmation sans effet (même
  /// valeur réécrite), jamais incorrecte.
  ///
  /// Couvre aussi les usages des sorts innés ([_castInnateSpell], remis à
  /// zéro par le repos long seulement) pour une écriture RÉUSSIE restée en
  /// vol. Exception : le retour en arrière d'un lancer inné en échec ou non
  /// envoyé ne dépend PAS de ce jeton (un repos court l'avance sans purger
  /// [_localInnateUsesSpent]), voir `revertOverride` dans [_castInnateSpell].
  ///
  /// Volontairement distinct d'un compteur générique incrémenté par *tout*
  /// ajustement PV : deux taps rapides successifs sur le stepper
  /// (`character_detail_hp_stepper_race_test.dart`) sont un cas normal déjà
  /// géré par l'accumulateur [_localHpState], pas une raison de déclencher
  /// [_reassertCurrentHpState] — seul un repos change ces valeurs
  /// indépendamment de la valeur locale déjà affichée à ce moment-là.
  int _restGeneration = 0;

  /// `true` dès le début de l'appel réseau de [_castSpell] pour un sort
  /// niveau ≥ 1 (jamais pour un sort niveau 0, aucun appel réseau), `false`
  /// une fois résolu — désactive tout l'onglet "Sorts" le temps de cette
  /// fenêtre (voir `CharacterSpellsTabBody.actionsDisabled`).
  ///
  /// Ferme une course trouvée en revue de code : `CharacterRepository
  /// .castSpell` écrit une valeur *absolue* de `slots_used` (pas un
  /// incrément atomique côté serveur) — sans ce verrou, deux lancers
  /// rapprochés (même niveau ou non) pouvaient résoudre dans le désordre et
  /// laisser l'un écraser silencieusement le résultat de l'autre, perdant un
  /// emplacement consommé sans aucune erreur visible. Verrouiller tout
  /// l'onglet le temps d'un lancer (plutôt que suivre une clé par niveau) est
  /// le choix le plus simple qui reste correct dans tous les cas, même
  /// principe que [_isApplyingRest] pour le repos.
  bool _isCastingSpell = false;

  /// `true` dès le début de l'appel réseau de [_useClassFeature], `false`
  /// une fois résolu — même rationale et même verrouillage "toute la carte"
  /// que [_isCastingSpell], voir sa documentation (`CharacterRepository
  /// .useClassFeature` écrit lui aussi une valeur absolue de
  /// `uses_remaining`).
  bool _isUsingFeature = false;

  /// Équivalent EXACT de [_isUsingFeature] pour [_useFeat] (ticket Project
  /// #7 #372) — `CharacterRepository.useFeat` écrit lui aussi une valeur
  /// absolue de `uses_remaining`.
  bool _isUsingFeat = false;

  /// Équivalent EXACT de [_isUsingFeat] pour [_useRacialTrait] (ticket
  /// Project #7 #373) — `CharacterRepository.useRacialTrait` écrit lui
  /// aussi une valeur absolue de `uses_remaining`.
  bool _isUsingRaceTrait = false;

  /// `true` dès le début de l'appel réseau de [_useMagicalTinkering] (ticket
  /// Project #7 #374) — même rationale que [_isUsingFeature], verrouille
  /// toute la carte "APTITUDES DE CLASSE" (voir `actionsDisabled` de
  /// `CharacterSkillsTabBody`) le temps de l'investissement.
  bool _isUsingMagicalTinkering = false;

  /// `true` dès le début de l'appel réseau de toute écriture de l'onglet
  /// "Inventaire" (Utiliser/Équiper/Retirer un objet, ajuster une monnaie,
  /// ajouter un objet du catalogue/personnalisé, ajouter une récompense),
  /// `false` seulement une fois la fiche effectivement rafraîchie depuis le
  /// serveur (voir [_refreshCharacterDetail], appelée par chacune de ces
  /// méthodes juste avant de rendre la main à leur `finally`) — désactive
  /// tout l'onglet le temps de cette fenêtre (voir
  /// `CharacterInventoryTabBody.actionsDisabled`), même principe que
  /// [_isCastingSpell]/[_isUsingFeature].
  ///
  /// **Volontairement pas de garde-fou [_restGeneration] ici** (à la
  /// différence de [_castSpell]/[_useClassFeature]) : vérifié contre
  /// `CharacterRepository.applyRest`, aucun repos (court ou long) ne touche
  /// `character_inventory` ni les colonnes `characters.currency_*` — un
  /// repos ne peut donc jamais entrer en course avec une écriture de cet
  /// onglet, contrairement aux emplacements de sorts/utilisations
  /// d'aptitudes qu'un repos réinitialise.
  ///
  /// Pas d'état optimiste local (contrairement à [_localSpellSlotsUsed]/
  /// [_localFeatureUsesRemaining]) : **attention**, contrairement à ce
  /// qu'affirmait une version précédente de ce commentaire, le verrou ne
  /// suffit *pas* à lui seul à empêcher tout second tap concurrent de
  /// réconcilier une donnée périmée — `characterDetailProvider` a
  /// `skipLoadingOnRefresh: true` (réglage par défaut de Riverpod), donc
  /// juste après un simple `ref.invalidate`, `detailAsync.when(data: ...)`
  /// continue de renvoyer l'ancienne valeur tant que le refetch qu'il
  /// déclenche n'a pas résolu. Relâcher [_isWritingInventory] dès la fin de
  /// l'appel d'écriture (sans attendre ce refetch) laissait donc une
  /// fenêtre, même brève, où un second tap immédiat repartait encore du
  /// `detail` désormais périmé — perdant silencieusement un décrément de
  /// quantité par exemple (bug confirmé en revue de code, voir
  /// `character_detail_inventory_actions_test.dart`, test "double-tap
  /// ... après résolution du 1er appel"). [_refreshCharacterDetail] attend
  /// désormais la résolution effective du refetch avant de rendre la main,
  /// ce qui ferme cette fenêtre sans avoir besoin d'un état optimiste local
  /// dédié : au plus un seul appel d'écriture de cet onglet est jamais en
  /// vol à la fois, refetch inclus.
  bool _isWritingInventory = false;

  /// Invalide [characterDetailProvider] puis attend que le refetch qu'il
  /// déclenche résolve avant de retourner, plutôt qu'un simple
  /// `ref.invalidate` "tire et oublie" — voir la documentation de
  /// [_isWritingInventory] pour la fenêtre de donnée périmée que ceci ferme.
  /// Utilisée par toutes les écritures de l'onglet "Inventaire" (voir leur
  /// `finally`, qui ne relâche [_isWritingInventory] qu'après cet appel).
  ///
  /// Une erreur du refetch lui-même est volontairement avalée ici plutôt que
  /// remontée à l'appelant : `characterDetailProvider` la porte de toute
  /// façon pour le prochain `build()` (voir `detailAsync.error`), pas la
  /// peine de la traiter une deuxième fois côté appelant — ce helper existe
  /// uniquement pour fermer la fenêtre de staleness décrite ci-dessus, pas
  /// pour décider quel message d'erreur afficher (déjà décidé par
  /// l'appelant, qui vient de réussir ou d'échouer sa propre écriture).
  Future<void> _refreshCharacterDetail() async {
    ref.invalidate(characterDetailProvider(widget.characterId));
    try {
      await ref.read(characterDetailProvider(widget.characterId).future);
    } catch (_) {
      // Voir la documentation ci-dessus : ignoré volontairement.
    }
  }

  /// `true` dès le début de [_applyRest] (avant son appel réseau), `false`
  /// une fois résolu (succès ou échec) — désactive le stepper PV et le
  /// bouton crayon "Ajuster PV" de `CharacterVitalsCard` le temps de cette
  /// fenêtre (voir `CharacterVitalsCard.hpActionsDisabled`).
  ///
  /// Ferme la course résiduelle confirmée en revue de code (l'autre sens de
  /// celle déjà couverte par [_restGeneration]) : sans ce verrou, un
  /// ajustement PV pouvait démarrer *pendant* qu'un repos long écrit encore
  /// en base et résoudre *avant* lui — [_restGeneration] ne détecte alors
  /// aucun conflit (il n'a pas encore changé au moment où cet ajustement
  /// capture sa valeur), et l'écriture `current_hp = max_hp` du repos,
  /// arrivée après coup, écrase silencieusement le dégât/soin que le joueur
  /// venait d'appliquer. Verrouiller les déclencheurs plutôt que de tenter
  /// de réconcilier après coup l'ordre de résolution réseau (impossible à
  /// garantir de façon fiable côté client) ferme cette fenêtre sans
  /// dépendre de cet ordre.
  bool _isApplyingRest = false;

  /// État optimiste local des emplacements de sorts consommés
  /// (`character_spell_slots.slots_used`), en avance sur la dernière valeur
  /// serveur connue — `{niveau: slots_used}`, seuls les niveaux ayant un
  /// lancer de sort en vol ou récemment résolu y figurent (jamais tous les
  /// niveaux). Même principe que [_localHpState], généralisé à plusieurs clés
  /// indépendantes : voir [_castSpell]/[_effectiveDetail].
  Map<int, int> _localSpellSlotsUsed = {};

  /// Niveaux de [_localSpellSlotsUsed] dont le dernier lancer a été
  /// **réellement mis en file** hors ligne ([WriteOutcome.queued]) et non
  /// confirmé (D186). Pour ces niveaux, la superposition fait foi côté file
  /// (`SupabaseCharacterRepository._withPendingWrites`, source unique) : le
  /// remplacement local est relâché dès que `characterDetailProvider` livre
  /// une nouvelle fiche, qu'elle porte la valeur de la file (rouverture,
  /// relecture) ou la valeur serveur (écriture **abandonnée**, la file ne la
  /// superpose plus et le coordinateur invalide la fiche) — sans quoi l'écran
  /// gardait indéfiniment un compteur que la base n'a jamais reçu.
  final Set<int> _queuedSlotLevels = {};

  /// Équivalent de [_queuedSlotLevels] pour [_localPactSlotUsed].
  bool _pactSlotQueued = false;

  /// État optimiste local des utilisations restantes d'aptitudes de classe
  /// (`character_feature_uses.uses_remaining`) — `{class_feature_id:
  /// uses_remaining}`, même principe que [_localSpellSlotsUsed] mais pour
  /// [CharacterClassFeature.id]. Voir [_useClassFeature]/[_effectiveDetail].
  Map<int, int> _localFeatureUsesRemaining = {};

  /// Équivalent EXACT de [_localFeatureUsesRemaining] pour les dons à usage
  /// limité par repos (`character_feat_uses.uses_remaining`, ticket Project
  /// #7 #372) — `{feat_id: uses_remaining}`, [CharacterFeatSummary.id]. Voir
  /// [_useFeat]/[_effectiveDetail].
  Map<int, int> _localFeatUsesRemaining = {};

  /// Équivalent EXACT de [_localFeatUsesRemaining] pour les traits raciaux à
  /// usage limité par repos (`character_race_trait_uses.uses_remaining`,
  /// ticket Project #7 #373) — `{race_trait_limited_use_id: uses_remaining}`,
  /// [CharacterRacialTrait.id]. Voir [_useRacialTrait]/[_effectiveDetail].
  Map<int, int> _localRaceTraitUsesRemaining = {};

  /// État optimiste local des objets actifs de "Bricolage magique"
  /// (`character_magical_tinkering_properties`, ticket Project #7 #374) —
  /// `null` tant qu'aucun investissement n'est en vol ou récemment résolu
  /// (même convention que [_localPactSlotUsed] : un champ simple plutôt
  /// qu'une map, un seul jeu de propriétés actives possible par personnage).
  /// Contrairement à [_localFeatureUsesRemaining]/[_localFeatUsesRemaining]/
  /// [_localRaceTraitUsesRemaining], **jamais purgé par un repos** — cette
  /// aptitude n'est jamais réinitialisée au repos (voir [_useMagicalTinkering]),
  /// aucun jeton `_restGeneration` n'est donc nécessaire ici : un repos ne
  /// peut jamais entrer en course avec un investissement en vol, par
  /// construction RAW.
  List<MagicalTinkeringProperty>? _localMagicalTinkeringActiveProperties;

  /// État optimiste local des usages dépensés des sorts innés de niveau >= 1
  /// (`character_spells.innate_uses_spent`) — `{spell_id:
  /// innate_uses_spent}`, même principe que [_localFeatureUsesRemaining] mais
  /// pour [CharacterSpellEntry.id]. Voir [_castInnateSpell]/
  /// [_effectiveDetail]. Purgée par un repos long (seul à remettre ce
  /// compteur à zéro), jamais par un repos court.
  Map<int, int> _localInnateUsesSpent = {};

  /// Instantané de [_localInnateUsesSpent] pris par un repos LONG juste avant
  /// de la purger, non nul uniquement tant que ce repos est en vol — c'est
  /// depuis ce champ que le repos rétablit la surcouche s'il échoue.
  ///
  /// Un champ d'état plutôt qu'une variable locale de [_applyRest] : un
  /// lancer inné encore en vol qui échoue PENDANT ce repos doit aussi
  /// retirer son entrée de l'instantané (voir `revertOverride` dans
  /// [_castInnateSpell]), sans quoi un échec ultérieur du repos rétablirait
  /// une entrée « dépensé » pour un lancer jamais enregistré (ligne
  /// « Épuisé » alors que la base est à 0).
  Map<int, int>? _innateOverrideBeforeRest;

  /// État optimiste local des charges de pacte consommées
  /// (`character_pact_slots.slots_used`), en avance sur la dernière valeur
  /// serveur connue — `null` tant qu'aucun lancer via ce pool n'est en vol ou
  /// récemment résolu. Un champ simple plutôt qu'une map comme
  /// [_localSpellSlotsUsed] : un seul pool de pacte possible par personnage
  /// (`character_pact_slots`, clé primaire `character_id` seul — voir
  /// `domain/spell_slot_progression.dart`), jamais besoin de distinguer
  /// plusieurs niveaux. Voir [_castSpell]/[_effectiveDetail].
  int? _localPactSlotUsed;

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      // `/characters` (liste des personnages, parent logique de cet écran),
      // pas `/` : depuis l'inversion accueil Groupes/Personnages (ticket
      // Project #7 du 08/12/2026), `/` est désormais `GroupListScreen` —
      // voir `core/router/app_router.dart`.
      context.go('/characters');
    }
  }

  /// Fiche au moment d'une action, état local compris — jamais celle de
  /// l'ouverture d'une fenêtre, relue depuis (D476).
  CharacterDetail? _latestDetail() {
    if (!mounted) return null;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    return latest == null ? null : _effectiveDetail(latest);
  }

  /// Fusionne [_localHpState]/[_localSpellSlotsUsed]/
  /// [_localInnateUsesSpent]/[_localFeatureUsesRemaining] (s'ils existent)
  /// par-dessus [detail] :
  /// `max_hp` vient toujours de la dernière donnée serveur connue (jamais
  /// modifié localement), seuls `current_hp`/`temporary_hp` et les entrées
  /// couvertes par ces deux maps peuvent être en avance.
  CharacterDetail _effectiveDetail(CharacterDetail detail) {
    var result = detail;

    final localConditions = _localConditions;
    if (localConditions != null) {
      result = result.copyWith(conditions: localConditions);
    }

    final localHp = _localHpState;
    if (localHp != null) {
      result = result.copyWith(
        currentHp: localHp.currentHp,
        temporaryHp: localHp.temporaryHp,
      );
    }

    if (_localSpellSlotsUsed.isNotEmpty) {
      result = result.copyWith(
        spellSlots: [
          for (final slot in result.spellSlots)
            if (_localSpellSlotsUsed[slot.level] case final used?)
              CharacterSpellSlot(
                level: slot.level,
                total: slot.total,
                used: used,
              )
            else
              slot,
        ],
      );
    }

    final localPactUsed = _localPactSlotUsed;
    if (localPactUsed != null && result.pactSpellSlot != null) {
      final pact = result.pactSpellSlot!;
      result = result.copyWith(
        pactSpellSlot: CharacterSpellSlot(
          level: pact.level,
          total: pact.total,
          used: localPactUsed,
          isPact: true,
        ),
      );
    }

    if (_localInnateUsesSpent.isNotEmpty) {
      result = result.copyWith(
        spells: [
          for (final spell in result.spells)
            if (_localInnateUsesSpent[spell.id] case final spent?)
              spell.copyWithInnateUsesSpent(spent)
            else
              spell,
        ],
      );
    }

    if (_localFeatureUsesRemaining.isNotEmpty) {
      result = result.copyWith(
        classFeatures: [
          for (final feature in result.classFeatures)
            // Un palier masqué par un passage de niveau compte aussi.
            _localFeatureUsesRemaining.entries.fold(
              feature,
              (current, entry) =>
                  current.copyWithTierUses(entry.key, entry.value),
            ),
        ],
      );
    }

    // Ticket Project #7 #372 : équivalent EXACT du bloc ci-dessus pour les
    // dons à usage limité par repos.
    if (_localFeatUsesRemaining.isNotEmpty) {
      result = result.copyWith(
        feats: [
          for (final feat in result.feats)
            if (_localFeatUsesRemaining[feat.id] case final remaining?)
              feat.copyWithUsesRemaining(remaining)
            else
              feat,
        ],
      );
    }

    // Ticket Project #7 #373 : équivalent EXACT du bloc ci-dessus pour les
    // traits raciaux à usage limité par repos.
    if (_localRaceTraitUsesRemaining.isNotEmpty) {
      result = result.copyWith(
        racialTraits: [
          for (final trait in result.racialTraits)
            if (_localRaceTraitUsesRemaining[trait.id] case final remaining?)
              trait.copyWithUsesRemaining(remaining)
            else
              trait,
        ],
      );
    }

    // Ticket Project #7 #374 : "Bricolage magique" — jamais purgé par un
    // repos (voir la documentation de [_localMagicalTinkeringActiveProperties]).
    final localMagicalTinkering = _localMagicalTinkeringActiveProperties;
    if (localMagicalTinkering != null) {
      result = result.copyWith(
        magicalTinkeringActiveProperties: localMagicalTinkering,
      );
    }

    return result;
  }

  Future<void> _applyHpState(CharacterDetail detail, HpState newState) async {
    // Capturé en tout début de méthode, avant le premier `await` — jamais
    // après lui, sous peine du lint `use_build_context_synchronously` (voir
    // la doc de [_offlineQueuedMessage]).
    final l10n = AppLocalizations.of(context)!;
    final baseState = _hpStateOf(detail);
    if (newState.currentHp == baseState.currentHp &&
        newState.temporaryHp == baseState.temporaryHp) {
      return;
    }

    // Bascule optimiste immédiate (avant l'appel réseau) : c'est elle qui
    // permet à un second tap rapide de repartir de cette valeur plutôt que
    // du `detail` désormais obsolète capturé au premier tap.
    final previousLocal = _localHpState;
    final previousHpQueued = _hpQueued;
    // Capturé avant l'appel réseau : voir la documentation de
    // [_restGeneration] pour ce que compare ce jeton une fois l'appel
    // résolu.
    final myRestGeneration = _restGeneration;
    _hpWritesInFlight++;
    _hpQueued = false;
    setState(() => _localHpState = newState);

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .updateHp(
            characterId: widget.characterId,
            currentHp: newState.currentHp,
            temporaryHp: newState.temporaryHp,
          );
      if (_restGeneration != myRestGeneration) {
        // Un repos (court avec restauration de PV via des dés de vie, ou
        // long) a démarré (et déjà écrit son propre résultat en base)
        // pendant que cet appel réseau était en vol : l'écriture ci-dessus
        // vient malgré tout de réussir, avec des valeurs désormais
        // obsolètes. Regagne la cohérence serveur en réaffirmant l'état PV
        // actuellement affiché (déjà mis à jour par le repos) plutôt que de
        // laisser cette écriture obsolète stand — voir [_restGeneration].
        await _reassertCurrentHpState();
        return;
      }
      if (outcome == WriteOutcome.queued) {
        _hpQueued = true;
        // Aucune écriture serveur à attendre (mode hors-ligne, voir
        // `CharacterRepository.updateHp`) : le joueur ne doit jamais croire
        // à tort que son changement est déjà confirmé — l'état optimiste
        // local reste affiché tel quel, mais rien à invalider/rafraîchir
        // depuis le serveur pour l'instant (voir
        // `character_write_sync_coordinator.dart`, qui invalidera la fiche
        // une fois la synchro effectivement réussie).
        _showSnackBar(_offlineQueuedMessage(l10n));
        return;
      }
      _hpQueued = false;
      ref.invalidate(characterDetailProvider(widget.characterId));
      // L'état local optimiste n'est pas relâché ici : il reste affiché tel
      // quel jusqu'à ce que le rafraîchissement déclenché ci-dessus livre
      // effectivement une donnée serveur qui le confirme (voir le
      // `ref.listen` de `build()`) — le relâcher immédiatement provoquerait
      // un aller-retour visuel (retour bref à l'ancienne valeur le temps du
      // nouvel appel réseau) avant de remonter à la valeur déjà affichée.
    } on CharacterFailure catch (failure) {
      // L'écriture a échoué : cette tentative n'a jamais été persistée,
      // revient à l'état local d'avant pour ne pas laisser un futur tap
      // accumuler depuis une valeur fantôme jamais écrite en base — sauf si
      // un repos (court ou long) a entre-temps déjà établi un nouvel état
      // local plus récent : le revert écraserait alors son résultat avec la
      // valeur pré-repos (même garde-fou que le chemin de succès ci-dessus).
      _hpQueued = previousHpQueued;
      if (mounted && _restGeneration == myRestGeneration) {
        setState(() => _localHpState = previousLocal);
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _hpQueued = previousHpQueued;
      if (mounted && _restGeneration == myRestGeneration) {
        setState(() => _localHpState = previousLocal);
      }
      _showSnackBar(l10n.characterDetailHpUpdateErrorMessage);
    } finally {
      _hpWritesInFlight--;
    }
  }

  /// Réécrit en base l'état PV actuellement affiché (dernière valeur locale
  /// optimiste, ou dernière donnée serveur connue à défaut) — appelé
  /// uniquement quand un ajustement PV resté en vol vient de résoudre après
  /// qu'un repos (court avec restauration de PV via des dés de vie, ou long)
  /// a déjà écrit son propre résultat en base (voir [_restGeneration], appelé
  /// depuis [_applyHpState]).
  ///
  /// Si cette réaffirmation échoue à son tour, le bug d'origine (PV
  /// incohérents en base) peut resurgir sans que rien ne le signale —
  /// contrairement à un simple "best effort" silencieux, affiche donc un
  /// `SnackBar` d'erreur (même convention que le reste de cet écran) et
  /// force un rafraîchissement depuis la vraie source de vérité serveur
  /// (`ref.invalidate`) : sans ce rafraîchissement, `_localHpState`
  /// resterait affiché tel quel alors qu'il ne correspond plus forcément à
  /// ce qui est réellement en base.
  Future<void> _reassertCurrentHpState() async {
    if (!mounted) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    // `AsyncValue.value` (riverpod 3.x) est déjà nullable ici — équivalent
    // de `valueOrNull` des versions précédentes du package, absent de
    // celle-ci.
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final state = _hpStateOf(latest);
    // Verrouille aussi les déclencheurs pendant cette écriture (même
    // mécanisme que [_applyRest]) : sans ça, un nouveau repos (court ou
    // long) pourrait démarrer pendant que cette réaffirmation est encore en
    // vol, résoudre
    // avant elle, et se faire écraser à son tour par cette écriture
    // désormais obsolète — reproduction du bug d'origine un niveau plus
    // profond (trouvé en revue de code). Fermer cette fenêtre-ci suffit en
    // pratique : au-delà, il faudrait enchaîner plusieurs repos quasi
    // simultanés pendant qu'une réaffirmation est déjà en vol, ce que ce
    // verrou empêche justement de déclencher.
    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .updateHp(
            characterId: widget.characterId,
            currentHp: state.currentHp,
            temporaryHp: state.temporaryHp,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailHpSyncErrorMessage);
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Exécute le lancer de [spell] avec l'emplacement [slot] (voir
  /// `spell_action_sheet.dart::castSpellFlow` pour son calcul — `null` pour
  /// un sort niveau 0, rien à persister) : suit EXACTEMENT le même patron
  /// optimiste que [_applyHpState] (décrément immédiat de la pastille du
  /// niveau concerné, appel repository, `ref.invalidate` au succès), voir la
  /// spec de la tâche qui l'a introduit.
  ///
  /// La fiche est relue ici, au moment du lancer, et jamais transmise par
  /// l'appelant (ticket #420) : la fenêtre qui lance a pu rester ouverte
  /// pendant qu'une relecture confirmait un lancer précédent. Partir de la
  /// fiche de son ouverture réécrirait la même valeur absolue, et ce lancer ne
  /// coûterait rien. C'est la valeur *effective* ([_effectiveDetail]) : un
  /// second lancer rapide repart de la valeur déjà décrémentée par le premier,
  /// pas d'une valeur serveur obsolète.
  ///
  /// Branche sur [CharacterSpellSlot.isPact] : un emplacement de pacte
  /// (`character_pact_slots`) suit un chemin parallèle dédié
  /// ([_castPactSpell], `_localPactSlotUsed`) plutôt que
  /// [_localSpellSlotsUsed] — les deux tables restent toujours séparées (voir
  /// `domain/spell_slot_progression.dart`).
  ///
  /// Course concurrente avec un repos long (voir [_restGeneration]) : un
  /// repos long réinitialise aussi les emplacements de sorts, donc un lancer
  /// resté en vol peut voir son écriture (déjà résolue avec une valeur
  /// devenue obsolète) écraser silencieusement le résultat du repos une fois
  /// celui-ci déjà appliqué en base — même bug de fond que celui déjà corrigé
  /// sur [_applyHpState]/[_applyRest], fermé ici avec le même jeton plutôt
  /// qu'une nouvelle mécanique : en cas de mismatch,
  /// [_reassertSpellSlotState] réécrit l'état actuellement affiché (déjà à
  /// jour côté repos) par-dessus l'écriture obsolète.
  Future<void> _castSpell(
    CharacterSpellEntry spell,
    CharacterSpellSlot? slot,
  ) async {
    final detail = _latestDetail();
    if (detail == null) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    // Un nouveau lancer, de n'importe quel type, remplace le SnackBar
    // « Annuler » du précédent : seul le dernier lancer est annulable.
    _dismissUndoSnackBar();
    // Et tout autre message de lancer (ex. « Concentration requise », P3a).
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (slot == null) {
      // Sort inné de niveau >= 1 : lancé sans emplacement, mais son usage
      // (une fois par repos long) est dépensé et persisté.
      if (InnateSpellUsage.isLimited(spell)) {
        await _castInnateSpell(detail, spell);
        return;
      }
      // Sort niveau 0 : rien à persister (spec de la tâche).
      _showCastSnackBar(
        l10n.characterDetailCastSpellSuccessMessage(spell.name),
        concentration: spell.concentration,
        l10n: l10n,
      );
      return;
    }

    if (slot.isPact) {
      await _castPactSpell(detail, spell);
      return;
    }

    final slotLevel = slot.level;
    CharacterSpellSlot? current;
    for (final candidate in detail.spellSlots) {
      if (candidate.level == slotLevel) {
        current = candidate;
        break;
      }
    }
    // "Lancer" est désactivé en amont sans emplacement disponible (voir
    // `SpellCastEligibility`), mais le dernier a pu être dépensé ailleurs
    // depuis l'ouverture de la fenêtre.
    if (current == null || current.remaining == 0) {
      _showSnackBar(l10n.characterDetailNoSlotLeftMessage(slotLevel));
      return;
    }

    final newUsed = current.used + 1;
    final previousOverride = _localSpellSlotsUsed[slotLevel];
    final myRestGeneration = _restGeneration;
    setState(() {
      _localSpellSlotsUsed = {..._localSpellSlotsUsed, slotLevel: newUsed};
      _queuedSlotLevels.remove(slotLevel);
      _isCastingSpell = true;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .castSpell(
            characterId: widget.characterId,
            slotLevel: slotLevel,
            slotsUsed: newUsed,
          );
      if (_restGeneration != myRestGeneration) {
        await _reassertSpellSlotState(slotLevel);
        return;
      }
      if (outcome == WriteOutcome.queued) {
        // D11 du registre de dette technique (09/10/2026) : `castSpell` est
        // désormais réellement mise en file (`PendingCharacterWriteQueue`,
        // voir sa documentation) — contrairement au comportement antérieur
        // (jamais mis en file, traité comme un échec local avec revert),
        // l'état optimiste local posé ci-dessus reste affiché tel quel
        // (rien à annuler : il sera rejoué au retour du réseau), même
        // message honnête que [_applyHpState]/[_addXp]
        // ([_offlineQueuedMessage]). Aucune fiche à relire côté serveur pour
        // l'instant. Ce remplacement local n'est pourtant tenu que jusqu'à
        // la prochaine fiche livrée (D186, voir [_queuedSlotLevels]) : c'est
        // la file, superposée par le dépôt, qui fait ensuite foi.
        _queuedSlotLevels.add(slotLevel);
        _showSlotUsedSnackBar(
          l10n,
          level: slotLevel,
          isPact: false,
          queued: true,
          concentration: spell.concentration,
        );
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSlotUsedSnackBar(
        l10n,
        level: slotLevel,
        isPact: false,
        queued: false,
        concentration: spell.concentration,
      );
    } on CharacterFailure catch (failure) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localSpellSlotsUsed = _withRevertedOverride(
            _localSpellSlotsUsed,
            slotLevel,
            previousOverride,
          ),
        );
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localSpellSlotsUsed = _withRevertedOverride(
            _localSpellSlotsUsed,
            slotLevel,
            previousOverride,
          ),
        );
      }
      _showSnackBar(l10n.characterDetailCastSpellErrorMessage);
    } finally {
      if (mounted) setState(() => _isCastingSpell = false);
    }
  }

  /// Équivalent de la branche classique de [_castSpell] pour un emplacement
  /// de pacte (`character_pact_slots.slots_used`, `CharacterRepository
  /// .castSpell(isPactSlot: true)`) — même patron optimiste, mais avec
  /// [_localPactSlotUsed] (champ simple, un seul pool de pacte possible)
  /// plutôt qu'une entrée de [_localSpellSlotsUsed].
  Future<void> _castPactSpell(
    CharacterDetail detail,
    CharacterSpellEntry spell,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final pact = detail.pactSpellSlot;
    // Même cas que pour un emplacement classique, voir [_castSpell].
    if (pact == null || pact.remaining == 0) {
      _showSnackBar(l10n.characterDetailNoPactSlotLeftMessage);
      return;
    }

    final newUsed = pact.used + 1;
    final previousOverride = _localPactSlotUsed;
    final myRestGeneration = _restGeneration;
    setState(() {
      _localPactSlotUsed = newUsed;
      _pactSlotQueued = false;
      _isCastingSpell = true;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .castSpell(
            characterId: widget.characterId,
            slotLevel: pact.level,
            slotsUsed: newUsed,
            isPactSlot: true,
          );
      if (_restGeneration != myRestGeneration) {
        await _reassertPactSlotState();
        return;
      }
      if (outcome == WriteOutcome.queued) {
        // D11 : même règle que la branche classique ci-dessus (voir son
        // commentaire) — mise en file réelle désormais, état optimiste
        // conservé tel quel — jusqu'à la prochaine fiche livrée (D186, voir
        // [_pactSlotQueued]).
        _pactSlotQueued = true;
        _showSlotUsedSnackBar(
          l10n,
          level: pact.level,
          isPact: true,
          queued: true,
          concentration: spell.concentration,
        );
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSlotUsedSnackBar(
        l10n,
        level: pact.level,
        isPact: true,
        queued: false,
        concentration: spell.concentration,
      );
    } on CharacterFailure catch (failure) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(() => _localPactSlotUsed = previousOverride);
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(() => _localPactSlotUsed = previousOverride);
      }
      _showSnackBar(l10n.characterDetailCastSpellErrorMessage);
    } finally {
      if (mounted) setState(() => _isCastingSpell = false);
    }
  }

  /// Lancer d'un sort inné de niveau >= 1 (`domain/innate_spell_usage.dart`)
  /// : aucun emplacement consommé, mais un usage dépensé
  /// (`character_spells.innate_uses_spent`, `CharacterRepository
  /// .setInnateSpellUsesSpent`). Même patron optimiste que
  /// [_useClassFeature] — surcouche [_localInnateUsesSpent], verrou
  /// [_isCastingSpell], revert sur échec ou hors ligne (jamais mis en file),
  /// et même garde contre la course avec un repos ([_restGeneration],
  /// [_reassertInnateUsesState]) : un repos long remet ce compteur à zéro.
  /// La garde ne s'applique qu'à une écriture RÉUSSIE ; un lancer en échec
  /// ou non envoyé est toujours annulé localement, repos ou non.
  ///
  /// [detail] doit déjà être la valeur *effective* (voir [_effectiveDetail]),
  /// même règle que [_castSpell].
  Future<void> _castInnateSpell(
    CharacterDetail detail,
    CharacterSpellEntry spell,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    var current = spell;
    for (final candidate in detail.spells) {
      if (candidate.id == spell.id && InnateSpellUsage.isLimited(candidate)) {
        current = candidate;
        break;
      }
    }
    // "Lancer" est désactivé en amont une fois l'usage dépensé, mais il a pu
    // l'être ailleurs depuis l'ouverture de la fenêtre.
    if (!InnateSpellUsage.hasUseAvailable(current)) {
      _showSnackBar(SpellCastBlockReason.innateUseSpent.message);
      return;
    }

    final newSpent = current.innateUsesSpent + 1;
    final previousOverride = _localInnateUsesSpent[spell.id];
    final myRestGeneration = _restGeneration;
    _queuedInnateSpellIds.remove(spell.id);
    setState(() {
      _localInnateUsesSpent = {..._localInnateUsesSpent, spell.id: newSpent};
      _isCastingSpell = true;
    });

    // Retour en arrière du lancer non enregistré (échec ou hors ligne).
    // Volontairement SANS condition sur [_restGeneration], contrairement à
    // [_useClassFeature] : un repos court avance ce jeton mais ne purge pas
    // [_localInnateUsesSpent] — sauter le retour en arrière laisserait la
    // ligne « Épuisé » alors que rien n'est écrit en base.
    //
    // Selon l'état du repos long éventuel :
    // - repos long terminé avec succès : la surcouche est purgée, retirer la
    //   clé est sans effet ;
    // - repos long terminé en échec : la surcouche a été rétablie avec
    //   l'entrée de ce lancer, qui est retirée ici ;
    // - repos long ENCORE EN VOL : la surcouche est purgée mais l'entrée de
    //   ce lancer vit dans [_innateOverrideBeforeRest], que le repos
    //   rétablira s'il échoue — elle y est donc retirée aussi.
    //
    // HYPOTHÈSE : `InnateSpellUsage.usesPerLongRest == 1`. Un sort ne se
    // lance alors que sans entrée de surcouche, donc [previousOverride] est
    // toujours `null` et « revenir en arrière » revient à retirer la clé. Si
    // la constante passait à 2, [previousOverride] pourrait valoir 1 (premier
    // lancer déjà affiché) : après un repos long RÉUSSI, ce retour en arrière
    // réécrirait `{id: 1}` dans une surcouche que le repos vient de purger —
    // ligne « 1 dépensé » alors que la base est à 0. Il faudrait alors ne
    // rien rétablir une fois un repos long réussi passé.
    //
    // Aucun autre lancer ne peut avoir réécrit cette clé entre-temps
    // ([_isCastingSpell]).
    void revertOverride() {
      final beforeRest = _innateOverrideBeforeRest;
      if (beforeRest != null) {
        _innateOverrideBeforeRest = _withRevertedOverride(
          beforeRest,
          spell.id,
          previousOverride,
        );
      }
      if (!mounted) return;
      setState(
        () => _localInnateUsesSpent = _withRevertedOverride(
          _localInnateUsesSpent,
          spell.id,
          previousOverride,
        ),
      );
    }

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setInnateSpellUsesSpent(
            characterId: widget.characterId,
            spellId: spell.id,
            usesSpent: newSpent,
          );
      if (outcome == WriteOutcome.queued) {
        // D11 : mise en file réelle désormais (voir `CharacterRepository
        // .setInnateSpellUsesSpent`) — l'état optimiste local reste affiché
        // tel quel, rien à annuler. Testé AVANT la garde de course, comme
        // avant cette extension : un lancer mis en file pendant qu'un repos
        // est en vol n'a aucune valeur serveur fraîche à réaffirmer tant
        // qu'il reste hors ligne (la mise en file elle-même ne fait aucune
        // lecture serveur) — au pire, la prochaine synchronisation rejoue une
        // valeur légèrement périmée vis-à-vis d'un repos entre-temps réussi,
        // limite jugée acceptable (cas rare : repos et lancer hors ligne
        // quasi simultanés).
        _queuedInnateSpellIds.add(spell.id);
        _showCastSnackBar(
          _offlineQueuedMessage(l10n),
          concentration: spell.concentration,
          l10n: l10n,
        );
        return;
      }
      if (_restGeneration != myRestGeneration) {
        await _reassertInnateUsesState(spell.id);
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showCastSnackBar(
        l10n.characterDetailCastInnateSpellSuccessMessage(spell.name),
        concentration: spell.concentration,
        l10n: l10n,
      );
    } on CharacterFailure catch (failure) {
      revertOverride();
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      revertOverride();
      _showSnackBar(l10n.characterDetailCastSpellErrorMessage);
    } finally {
      if (mounted) setState(() => _isCastingSpell = false);
    }
  }

  /// Réécrit en base `character_spells.innate_uses_spent` de [spellId] avec
  /// l'état actuellement affiché (dernière valeur locale optimiste, ou
  /// dernière donnée serveur connue à défaut) — appelé uniquement quand un
  /// lancer de sort inné resté en vol vient de résoudre après qu'un repos a
  /// démarré (voir [_restGeneration], appelé depuis [_castInnateSpell]).
  /// Même principe que [_reassertFeatureUsesState] : après un repos long, la
  /// surcouche est purgée et l'usage est réécrit tel que le repos l'a laissé ;
  /// après un repos court (qui ne touche pas ce compteur), la surcouche est
  /// intacte et la même valeur est simplement réécrite.
  Future<void> _reassertInnateUsesState(int spellId) async {
    if (!mounted) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    CharacterSpellEntry? spell;
    for (final candidate in effective.spells) {
      if (candidate.id == spellId && InnateSpellUsage.isLimited(candidate)) {
        spell = candidate;
        break;
      }
    }
    if (spell == null) return;

    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .setInnateSpellUsesSpent(
            characterId: widget.characterId,
            spellId: spellId,
            usesSpent: spell.innateUsesSpent,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailInnateSpellSyncErrorMessage);
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Réécrit en base `character_spell_slots.slots_used` du niveau
  /// [slotLevel] avec l'état actuellement affiché (dernière valeur locale
  /// optimiste, ou dernière donnée serveur connue à défaut) — appelé
  /// uniquement quand un lancer de sort resté en vol vient de résoudre après
  /// qu'un repos long a déjà écrit son propre résultat en base (voir
  /// [_restGeneration], appelé depuis [_castSpell]). Même principe que
  /// [_reassertCurrentHpState] pour les PV.
  Future<void> _reassertSpellSlotState(int slotLevel) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    CharacterSpellSlot? slot;
    for (final candidate in effective.spellSlots) {
      if (candidate.level == slotLevel) {
        slot = candidate;
        break;
      }
    }
    if (slot == null) return;

    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .castSpell(
            characterId: widget.characterId,
            slotLevel: slotLevel,
            slotsUsed: slot.used,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(
        'Impossible de synchroniser les emplacements de sorts. Réessayez.',
      );
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Réécrit en base `character_pact_slots.slots_used` avec l'état
  /// actuellement affiché (dernière valeur locale optimiste, ou dernière
  /// donnée serveur connue à défaut) — appelé uniquement quand un lancer via
  /// la magie de pacte resté en vol vient de résoudre après qu'un repos a
  /// déjà écrit son propre résultat en base (voir [_restGeneration], appelé
  /// depuis [_castPactSpell]). Même principe que [_reassertSpellSlotState].
  Future<void> _reassertPactSlotState() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    final pact = effective.pactSpellSlot;
    if (pact == null) return;

    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .castSpell(
            characterId: widget.characterId,
            slotLevel: pact.level,
            slotsUsed: pact.used,
            isPactSlot: true,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(
        'Impossible de synchroniser les emplacements de sorts. Réessayez.',
      );
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Exécute l'utilisation de [feature] (aptitude de classe à usage limité) :
  /// même patron optimiste que [_castSpell]/[_applyHpState] (décrément
  /// immédiat, appel repository, `ref.invalidate` au succès, verrou
  /// [_isUsingFeature] le temps de l'appel). Pas de sheet de choix
  /// intermédiaire (un seul coût possible, contrairement au lancer de sort) :
  /// [feature] est déjà le choix retenu.
  ///
  /// Le restant est relu au moment de l'utilisation ([_latestDetail], D476) :
  /// [feature] peut dater de l'ouverture de la fenêtre. Plus rien à dépenser :
  /// aucune écriture, et le joueur est prévenu.
  ///
  /// Course concurrente avec un repos (voir [_restGeneration]) : un repos
  /// (court ou long) réinitialise `character_feature_uses.uses_remaining`
  /// (voir `CharacterRepository.applyRest`/`_resetFeatureUses`), donc une
  /// utilisation restée en vol peut voir son écriture (déjà résolue avec une
  /// valeur devenue obsolète) écraser silencieusement le résultat du repos
  /// une fois celui-ci déjà appliqué en base — même bug de fond que
  /// [_castSpell], fermé ici avec le même jeton plutôt qu'une nouvelle
  /// mécanique (trouvé par un test de mutation en revue QA).
  Future<void> _useClassFeature(CharacterClassFeature feature) async {
    final detail = _latestDetail();
    if (detail == null) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    // Le palier affiché a pu changer depuis (passage de niveau).
    final current = detail.classFeatures
        .where((candidate) => candidate.covers(feature.id))
        .firstOrNull;
    if (current != null && current.isUnlimited) {
      _showSnackBar(l10n.characterDetailFeatureUseSuccessMessage(current.name));
      return;
    }
    final remaining = current?.usesRemaining ?? current?.usesMax;
    if (current == null || remaining == null || remaining <= 0) {
      _showSnackBar(l10n.characterDetailNoUsesLeftMessage(feature.name));
      return;
    }

    final featureId = current.id;
    final newRemaining = remaining - 1;
    final previousOverride = _localFeatureUsesRemaining[featureId];
    final myRestGeneration = _restGeneration;
    _queuedFeatureIds.remove(featureId);
    setState(() {
      _localFeatureUsesRemaining = {
        ..._localFeatureUsesRemaining,
        featureId: newRemaining,
      };
      _isUsingFeature = true;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .useClassFeature(
            characterId: widget.characterId,
            classFeatureId: featureId,
            usesRemaining: newRemaining,
          );
      if (_restGeneration != myRestGeneration) {
        await _reassertFeatureUsesState(featureId);
        return;
      }
      if (outcome == WriteOutcome.queued) {
        // D11 : voir le commentaire équivalent de [_castSpell] — mise en
        // file réelle désormais, état optimiste conservé tel quel.
        _queuedFeatureIds.add(featureId);
        _showSnackBar(_offlineQueuedMessage(l10n));
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailFeatureUseSuccessMessage(feature.name));
    } on CharacterFailure catch (failure) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localFeatureUsesRemaining = _withRevertedOverride(
            _localFeatureUsesRemaining,
            featureId,
            previousOverride,
          ),
        );
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localFeatureUsesRemaining = _withRevertedOverride(
            _localFeatureUsesRemaining,
            featureId,
            previousOverride,
          ),
        );
      }
      _showSnackBar(l10n.characterDetailFeatureUseErrorMessage);
    } finally {
      if (mounted) setState(() => _isUsingFeature = false);
    }
  }

  /// Réécrit en base `character_feature_uses.uses_remaining` de [featureId]
  /// avec l'état actuellement affiché (dernière valeur locale optimiste, ou
  /// dernière donnée serveur connue à défaut) — appelé uniquement quand une
  /// utilisation d'aptitude restée en vol vient de résoudre après qu'un
  /// repos a déjà écrit son propre résultat en base (voir [_restGeneration],
  /// appelé depuis [_useClassFeature]). Même principe que
  /// [_reassertSpellSlotState]/[_reassertCurrentHpState].
  Future<void> _reassertFeatureUsesState(int featureId) async {
    if (!mounted) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    CharacterClassFeature? feature;
    for (final candidate in effective.classFeatures) {
      if (candidate.id == featureId) {
        feature = candidate;
        break;
      }
    }
    if (feature == null) return;
    final remaining = feature.usesRemaining ?? feature.usesMax;
    if (remaining == null) return;

    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .useClassFeature(
            characterId: widget.characterId,
            classFeatureId: featureId,
            usesRemaining: remaining,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailFeatureSyncErrorMessage);
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Action "Utiliser" un don à usage limité par repos (panneau "Infos" du
  /// don, `presentation/widgets/feat_info_panel.dart`, bouton "Utiliser") —
  /// ticket Project #7 #372, équivalent EXACT de [_useClassFeature] pour un
  /// don plutôt qu'une aptitude de classe (même garde-fou [_restGeneration],
  /// voir sa documentation).
  ///
  /// Restant relu au moment de l'utilisation, comme [_useClassFeature] (D476).
  Future<void> _useFeat(CharacterFeatSummary feat) async {
    final detail = _latestDetail();
    if (detail == null) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final current = detail.feats
        .where((candidate) => candidate.id == feat.id)
        .firstOrNull;
    final remaining = current?.usesRemaining ?? current?.usesMax;
    if (remaining == null || remaining <= 0) {
      _showSnackBar(l10n.characterDetailNoUsesLeftMessage(feat.name));
      return;
    }

    final newRemaining = remaining - 1;
    final previousOverride = _localFeatUsesRemaining[feat.id];
    final myRestGeneration = _restGeneration;
    _queuedFeatIds.remove(feat.id);
    setState(() {
      _localFeatUsesRemaining = {
        ..._localFeatUsesRemaining,
        feat.id: newRemaining,
      };
      _isUsingFeat = true;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .useFeat(
            characterId: widget.characterId,
            featId: feat.id,
            usesRemaining: newRemaining,
          );
      if (_restGeneration != myRestGeneration) {
        await _reassertFeatUsesState(feat.id);
        return;
      }
      if (outcome == WriteOutcome.queued) {
        // D11 : voir le commentaire équivalent de [_useClassFeature] — mise
        // en file réelle désormais, état optimiste conservé tel quel.
        _queuedFeatIds.add(feat.id);
        _showSnackBar(_offlineQueuedMessage(l10n));
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailFeatUseSuccessMessage(feat.name));
    } on CharacterFailure catch (failure) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localFeatUsesRemaining = _withRevertedOverride(
            _localFeatUsesRemaining,
            feat.id,
            previousOverride,
          ),
        );
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localFeatUsesRemaining = _withRevertedOverride(
            _localFeatUsesRemaining,
            feat.id,
            previousOverride,
          ),
        );
      }
      _showSnackBar(l10n.characterDetailFeatUseErrorMessage);
    } finally {
      if (mounted) setState(() => _isUsingFeat = false);
    }
  }

  /// Réécrit en base `character_feat_uses.uses_remaining` de [featId] avec
  /// l'état actuellement affiché — équivalent EXACT de
  /// [_reassertFeatureUsesState] pour un don plutôt qu'une aptitude de
  /// classe, voir sa documentation pour le rationale complet.
  Future<void> _reassertFeatUsesState(int featId) async {
    if (!mounted) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    CharacterFeatSummary? feat;
    for (final candidate in effective.feats) {
      if (candidate.id == featId) {
        feat = candidate;
        break;
      }
    }
    if (feat == null) return;
    final remaining = feat.usesRemaining ?? feat.usesMax;
    if (remaining == null) return;

    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .useFeat(
            characterId: widget.characterId,
            featId: featId,
            usesRemaining: remaining,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailFeatSyncErrorMessage);
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Action "Utiliser" un trait racial à usage limité par repos (panneau
  /// "Infos" du trait, `presentation/widgets/racial_trait_info_panel.dart`,
  /// bouton "Utiliser") — ticket Project #7 #373, équivalent EXACT de
  /// [_useFeat] pour un trait racial plutôt qu'un don (même garde-fou
  /// [_restGeneration], voir sa documentation).
  ///
  /// Restant relu au moment de l'utilisation, comme [_useClassFeature] (D476).
  Future<void> _useRacialTrait(CharacterRacialTrait trait) async {
    final detail = _latestDetail();
    if (detail == null) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final current = detail.racialTraits
        .where((candidate) => candidate.id == trait.id)
        .firstOrNull;
    final remaining = current?.usesRemaining ?? current?.usesMax;
    if (remaining == null || remaining <= 0) {
      _showSnackBar(l10n.characterDetailNoUsesLeftMessage(trait.name));
      return;
    }

    final newRemaining = remaining - 1;
    final previousOverride = _localRaceTraitUsesRemaining[trait.id];
    final myRestGeneration = _restGeneration;
    _queuedRaceTraitIds.remove(trait.id);
    setState(() {
      _localRaceTraitUsesRemaining = {
        ..._localRaceTraitUsesRemaining,
        trait.id: newRemaining,
      };
      _isUsingRaceTrait = true;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .useRacialTrait(
            characterId: widget.characterId,
            raceTraitLimitedUseId: trait.id,
            usesRemaining: newRemaining,
          );
      if (_restGeneration != myRestGeneration) {
        await _reassertRaceTraitUsesState(trait.id);
        return;
      }
      if (outcome == WriteOutcome.queued) {
        // D11 : voir le commentaire équivalent de [_useFeat] — mise en file
        // réelle désormais, état optimiste conservé tel quel.
        _queuedRaceTraitIds.add(trait.id);
        _showSnackBar(_offlineQueuedMessage(l10n));
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailRaceTraitUseSuccessMessage(trait.name));
    } on CharacterFailure catch (failure) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localRaceTraitUsesRemaining = _withRevertedOverride(
            _localRaceTraitUsesRemaining,
            trait.id,
            previousOverride,
          ),
        );
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      if (mounted && _restGeneration == myRestGeneration) {
        setState(
          () => _localRaceTraitUsesRemaining = _withRevertedOverride(
            _localRaceTraitUsesRemaining,
            trait.id,
            previousOverride,
          ),
        );
      }
      _showSnackBar(l10n.characterDetailRaceTraitUseErrorMessage);
    } finally {
      if (mounted) setState(() => _isUsingRaceTrait = false);
    }
  }

  /// Réécrit en base `character_race_trait_uses.uses_remaining` de
  /// [raceTraitLimitedUseId] avec l'état actuellement affiché — équivalent
  /// EXACT de [_reassertFeatUsesState] pour un trait racial plutôt qu'un
  /// don, voir sa documentation pour le rationale complet.
  Future<void> _reassertRaceTraitUsesState(int raceTraitLimitedUseId) async {
    if (!mounted) return;
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final latest = ref.read(characterDetailProvider(widget.characterId)).value;
    if (latest == null) return;
    final effective = _effectiveDetail(latest);
    CharacterRacialTrait? trait;
    for (final candidate in effective.racialTraits) {
      if (candidate.id == raceTraitLimitedUseId) {
        trait = candidate;
        break;
      }
    }
    if (trait == null) return;
    final remaining = trait.usesRemaining ?? trait.usesMax;
    if (remaining == null) return;

    setState(() => _isApplyingRest = true);
    try {
      await ref
          .read(characterRepositoryProvider)
          .useRacialTrait(
            characterId: widget.characterId,
            raceTraitLimitedUseId: raceTraitLimitedUseId,
            usesRemaining: remaining,
          );
    } on CharacterFailure catch (failure) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(l10n.characterDetailRaceTraitSyncErrorMessage);
    } finally {
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Action "Utiliser" de "Bricolage magique" (carte "APTITUDES DE CLASSE",
  /// ticket Project #7 #374) : ouvre le sélecteur d'objet
  /// (`magical_tinkering_item_picker_sheet.dart`), filtré aux objets
  /// NON magiques de l'inventaire ([MagicalTinkeringEligibleItems.filter]).
  /// Fermer sans choisir ne fait rien. [detail] doit déjà être la valeur
  /// *effective* (voir [_effectiveDetail]), même règle que
  /// [_useClassFeature].
  Future<void> _openMagicalTinkeringPicker(
    CharacterDetail detail,
    CharacterClassFeature feature,
  ) async {
    final eligibleItems = MagicalTinkeringEligibleItems.filter(
      detail.inventory,
    );
    final selected = await showMagicalTinkeringItemPickerSheet(
      context,
      eligibleItems: eligibleItems,
    );
    if (selected == null || !mounted) return;
    await _useMagicalTinkering(detail, selected);
  }

  /// Investit la propriété "Bricolage magique" dans [item] — supprime
  /// automatiquement le plus ancien effet actif si le plafond dynamique
  /// (`detail.magicalTinkeringState.cap`, modificateur d'Intelligence
  /// courant) est déjà atteint, SAUF si [item] est déjà actif
  /// (réinvestissement, voir `MagicalTinkeringState.isActiveFor`) : dans ce
  /// cas, seule sa date est mise à jour, jamais un nouvel objet éteint.
  ///
  /// **Jamais de jeton `_restGeneration`** (contrairement à
  /// [_useClassFeature]/[_useFeat]/[_useRacialTrait]) : ce compteur n'est
  /// JAMAIS réinitialisé par un repos (RAW confirmée par `regles-dnd`,
  /// voir le test négatif de `character_repository_rest_test.dart`), un
  /// repos ne peut donc jamais entrer en course avec cet appel.
  Future<void> _useMagicalTinkering(
    CharacterDetail detail,
    CharacterInventoryItem item,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final state = detail.magicalTinkeringState;
    final alreadyActive = state.isActiveFor(item.id);
    final removedInventoryItemId = !alreadyActive && state.isAtCap
        ? state.oldestInventoryItemId
        : null;
    final createdAt = DateTime.now();
    final previousOverride = _localMagicalTinkeringActiveProperties;
    final newActiveProperties = [
      for (final property in detail.magicalTinkeringActiveProperties)
        if (property.inventoryItemId != removedInventoryItemId &&
            property.inventoryItemId != item.id)
          property,
      MagicalTinkeringProperty(inventoryItemId: item.id, createdAt: createdAt),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    setState(() {
      _localMagicalTinkeringActiveProperties = newActiveProperties;
      _isUsingMagicalTinkering = true;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .investMagicalTinkeringProperty(
            characterId: widget.characterId,
            inventoryItemId: item.id,
            createdAt: createdAt,
            removedInventoryItemId: removedInventoryItemId,
          );
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
      _showSnackBar(
        l10n.characterDetailMagicalTinkeringUseSuccessMessage(item.name),
      );
    } on CharacterFailure catch (failure) {
      if (mounted) {
        setState(
          () => _localMagicalTinkeringActiveProperties = previousOverride,
        );
      }
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      if (mounted) {
        setState(
          () => _localMagicalTinkeringActiveProperties = previousOverride,
        );
      }
      _showSnackBar(l10n.characterDetailMagicalTinkeringUseErrorMessage);
    } finally {
      if (mounted) setState(() => _isUsingMagicalTinkering = false);
    }
  }

  /// Action "Utiliser" un objet consommable (sheet d'actions d'objet,
  /// `item_action_sheet.dart`) : décrémente [item.quantity] de 1, ou
  /// supprime la ligne côté serveur si la nouvelle quantité atteint 0
  /// (décision UX tranchée par le chef de projet — voir
  /// `CharacterRepository.useInventoryItem`). Hors ligne (T5b-3), l'usage est
  /// mis en file. Verrouille tout l'onglet le temps de l'appel réseau, refetch
  /// inclus (voir [_isWritingInventory]).
  Future<void> _useInventoryItem(CharacterInventoryItem item) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final newQuantity = item.quantity - 1;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .useInventoryItem(
            characterId: widget.characterId,
            inventoryId: item.id,
            newQuantity: newQuantity,
          );
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      // T5b-3 : hors ligne, l'usage est mis en file (la relecture superpose la
      // quantité effective, ou masque la ligne à 0) : message « sera
      // synchronisé », pas de confirmation serveur trompeuse.
      await _refreshCharacterDetail();
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : newQuantity <= 0
            ? '${item.name} utilisé — retiré de l\'inventaire.'
            : '${item.name} utilisé.',
      );
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar("Impossible d'utiliser cet objet. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Action "Équiper"/"Déséquiper" (sheet d'actions d'objet ou panneau
  /// "Infos") : bascule [item.equipped], aucune confirmation.
  ///
  /// Décision n° 37 : équiper une seconde armure ou un second bouclier est
  /// refusé ici, avant tout appel, sur la fiche affichée (état effectif, file
  /// hors ligne comprise) — message qui invite à déséquiper l'autre d'abord,
  /// aucune écriture. Le dépôt refait la même vérification (filet de
  /// sécurité, voir `CharacterRepository.setInventoryItemEquipped`).
  Future<void> _toggleInventoryItemEquipped(CharacterInventoryItem item) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final newEquipped = !item.equipped;
    if (newEquipped) {
      final inventory =
          ref
              .read(characterDetailProvider(widget.characterId))
              .value
              ?.inventory ??
          [item];
      final conflict = ArmorSlotRules.equipConflict(
        inventory: inventory,
        inventoryId: item.id,
      );
      if (conflict != null) {
        _showSnackBar(conflict.localizedWith(l10n));
        return;
      }
    }
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setInventoryItemEquipped(
            characterId: widget.characterId,
            inventoryId: item.id,
            equipped: newEquipped,
          );
      await _refreshCharacterDetail();
      // T5a : hors ligne, le réglage est mis en file (état effectif relu).
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : newEquipped
            ? l10n.characterDetailItemEquippedMessage(item.name)
            : l10n.characterDetailItemUnequippedMessage(item.name),
      );
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar('Impossible de mettre à jour cet objet. Réessayez.');
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Action « Rompre l'harmonisation » (feuille d'action ou panneau
  /// « Infos » d'objet, ticket Nexus #379, spec B4) : instantanée (décision
  /// 1, simplification documentée : RAW, une rupture volontaire demande un
  /// repos court), puis `UndoSnackBar` dont l'annulation rétablit
  /// `is_attuned = true`. Hors ligne, mise en file comme toute écriture
  /// d'état d'objet (T5a), le SnackBar le précise.
  Future<void> _endAttunement(CharacterInventoryItem item) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final outcome = await _writeItemAttunement(
      item,
      attuned: false,
      l10n: l10n,
    );
    if (outcome == null || !mounted) return;
    showUndoSnackBar(
      context,
      message: l10n.attunementEndedMessage(item.name),
      undoLabel: l10n.spellSlotUsedSnackBarUndoLabel,
      announcement: l10n.attunementEndedAnnouncement(item.name),
      extraMessages: [
        if (outcome == WriteOutcome.queued) _offlineQueuedMessage(l10n),
      ],
      onUndo: () =>
          unawaited(_writeItemAttunement(item, attuned: true, l10n: l10n)),
    );
  }

  /// Écrit `is_attuned` de [item] (rupture, annulation d'une rupture,
  /// harmonisation pendant un repos) puis relit la fiche ; `null` en cas
  /// d'échec (message déjà affiché). Verrouille l'onglet le temps de
  /// l'écriture, comme les autres actions d'objet.
  Future<WriteOutcome?> _writeItemAttunement(
    CharacterInventoryItem item, {
    required bool attuned,
    required AppLocalizations l10n,
    bool refresh = true,
  }) async {
    if (mounted) setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setInventoryItemAttuned(
            characterId: widget.characterId,
            inventoryId: item.id,
            attuned: attuned,
          );
      if (refresh) await _refreshCharacterDetail();
      return outcome;
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
      return null;
    } catch (_) {
      _showSnackBar('Impossible de mettre à jour cet objet. Réessayez.');
      return null;
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Ouvre la feuille « Repos » (bouton « Repos » de l'onglet Personnage, ou
  /// raccourci « S'harmoniser pendant un repos » d'un objet — ticket Nexus
  /// #379, spec B2 : segment « Repos court », objet [attuneItemId]
  /// présélectionné) avec sa section « HARMONISATION ».
  void _openRestSheet(
    CharacterDetail detail, {
    RestType initialType = RestType.long,
    String? attuneItemId,
  }) {
    final effective = _effectiveDetail(detail);
    showRestSheet(
      context,
      currentHp: effective.currentHp,
      maxHp: effective.maxHp,
      hitDicePools: HitDicePools.fromClasses(detail.classes),
      totalLevel: detail.totalLevel,
      constitutionModifier: AbilityScoreRules.abilityModifier(
        effective.abilityScores['con'] ?? 10,
      ),
      initialType: initialType,
      canChangePreparedSpells: detail.spells.any(
        SpellStatusFormatter.canTogglePrepared,
      ),
      // Même critère que `applyRestOnline` (une ligne de classe
      // « Occultiste ») pour la recharge de la magie de pacte.
      hasPactMagic: detail.classes.any(
        (row) => row.className == CharacterClass.warlock.frenchName,
      ),
      temporaryHp: effective.temporaryHp,
      hasSpellSlots:
          detail.spellSlots.any((slot) => slot.total > 0) ||
          (detail.pactSpellSlot?.total ?? 0) > 0,
      attunement: AttunementRules.restOptionsOf(effective),
      initialAttunementItemId: attuneItemId,
      onApply: (result) => _applyRestFromSheet(detail, result),
    );
  }

  /// Ticket Nexus #379 : la feuille d'action d'un objet ouverte depuis le
  /// bandeau « harmonisation invalide » de l'onglet Équipement (spec C6) —
  /// consommée par l'onglet Sac à son affichage.
  String? _pendingItemActionsId;

  /// Action "Retirer" (déjà confirmée par le dialogue de la sheet d'actions
  /// d'objet, voir `item_action_sheet.dart::removeItemFlow`).
  Future<void> _removeInventoryItem(CharacterInventoryItem item) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .removeInventoryItem(
            characterId: widget.characterId,
            inventoryId: item.id,
          );
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      // T5b-1 : hors ligne, le retrait est mis en file (la relecture masque la
      // ligne), traité comme un succès avec le message « sera synchronisé ».
      await _refreshCharacterDetail();
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : '${item.name} retiré de l\'inventaire.',
      );
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar('Impossible de retirer cet objet. Réessayez.');
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Ajustement de monnaie (stat box de tête d'onglet,
  /// `currency_adjustment_sheet.dart`) : [newAmount] est déjà le nouveau
  /// montant absolu, calculé par la sheet elle-même.
  Future<void> _adjustCurrency(CurrencyKind currency, int newAmount) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .adjustCurrency(
            characterId: widget.characterId,
            currency: currency,
            newAmount: newAmount,
          );
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      // T3 : mis en file hors ligne, la relecture superpose la valeur en
      // file (voir `SupabaseCharacterRepository._withPendingWrites`).
      await _refreshCharacterDetail();
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar("Impossible d'ajuster la monnaie. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Conversion de pièces (`currency_conversion_sheet.dart`) : [newTotals]
  /// contient les nouveaux soldes *absolus* des deux monnaies touchées
  /// (débit + crédit). Écrits en **un seul UPDATE** via
  /// `CharacterRepository.addReward` sans objet (qui met à jour plusieurs
  /// colonnes `currency_*` d'un coup) : jamais d'état intermédiaire où la
  /// pièce source serait débitée sans que la cible soit créditée.
  Future<void> _convertCurrency(Map<CurrencyKind, int> newTotals) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .addReward(
            characterId: widget.characterId,
            newCurrencyTotals: newTotals,
            items: const [],
          );
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      await _refreshCharacterDetail();
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar('Impossible de changer les pièces. Réessayez.');
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Ajout d'un objet du catalogue (sheet "Depuis le catalogue",
  /// `add_item_flow.dart`).
  Future<void> _addInventoryItem(
    InventoryCatalogItem item,
    int quantity,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .addInventoryItem(
            characterId: widget.characterId,
            itemId: item.id,
            quantity: quantity,
          );
      // T5b-2 : hors ligne, l'ajout est mis en file (la relecture superpose la
      // ligne complète), traité comme un succès avec le message « sera
      // synchronisé ».
      await _refreshCharacterDetail();
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : '${item.name} ajouté à l\'inventaire.',
      );
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar("Impossible d'ajouter cet objet. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Ajout d'un objet personnalisé (sheet "Objet personnalisé").
  Future<void> _addCustomInventoryItem(
    String customName,
    int quantity, {
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
    CustomItemEnrichment? enrichment,
  }) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .addCustomInventoryItem(
            characterId: widget.characterId,
            customName: customName,
            quantity: quantity,
            description: description,
            damageDice: damageDice,
            damageType: damageType,
            properties: properties,
            enrichment: enrichment,
          );
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      // T5b-1 : hors ligne, l'ajout est mis en file (la relecture superpose la
      // ligne), traité comme un succès avec le message « sera synchronisé ».
      await _refreshCharacterDetail();
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : '$customName ajouté à l\'inventaire.',
      );
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar("Impossible d'ajouter cet objet. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Modification / enrichissement d'un objet personnalisé (formulaire
  /// pré-rempli, P7 PR 4) : met à jour toutes ses colonnes `custom_*` (champs
  /// devenus sans objet remis à `NULL`), hors ligne comme en ligne. La quantité
  /// n'est pas touchée.
  ///
  /// Garde-fou : le type d'un objet **équipé** ne change pas (le formulaire
  /// l'empêche déjà ; contrôle redondant sur la fiche courante, au cas où
  /// l'objet aurait été équipé entre-temps).
  Future<void> _updateCustomInventoryItem(
    CharacterInventoryItem item,
    CustomItemFormResult result,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final latest =
        ref
            .read(characterDetailProvider(widget.characterId))
            .value
            ?.inventory
            .where((candidate) => candidate.id == item.id)
            .firstOrNull ??
        item;
    if (isCustomKindChangeBlocked(latest, result.enrichment.kind ?? '')) {
      _showSnackBar(l10n.customItemKindChangeBlockedEquipped);
      return;
    }
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .updateCustomInventoryItem(
            characterId: widget.characterId,
            inventoryId: item.id,
            customName: result.name,
            description: result.description,
            damageDice: result.damageDice,
            damageType: result.damageType,
            properties: result.properties,
            enrichment: result.enrichment,
          );
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      // Hors ligne, la modification est mise en file (la relecture superpose
      // l'instantané) : succès avec le message « sera synchronisé ».
      await _refreshCharacterDetail();
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : l10n.customItemUpdatedSnackbar,
      );
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar('Impossible de mettre à jour cet objet. Réessayez.');
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Action « Modifier » (surcharge de prix) d'un objet du **catalogue**
  /// (spec du prix d'un objet modifiable, §2b/§2d) : écrit
  /// `price_override_amount`/`price_override_currency` tels quels, aucune
  /// confirmation (même contrat que [_toggleInventoryItemAttuned]).
  /// [amount]/[currency] `null` ensemble : retrait de la surcharge.
  Future<void> _editInventoryItemPrice(
    CharacterInventoryItem item,
    num? amount,
    CurrencyKind? currency,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setInventoryItemPriceOverride(
            characterId: widget.characterId,
            inventoryId: item.id,
            amount: amount,
            currency: currency,
          );
      await _refreshCharacterDetail();
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar('Impossible de mettre à jour le prix. Réessayez.');
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Ajoute une récompense (`add_reward_sheet.dart`) : [currencyDeltas] sont
  /// des montants à *ajouter* (pas des valeurs absolues, contrairement à
  /// [_adjustCurrency]) — recalculés ici en valeurs absolues à partir de
  /// [detail] (dernière fiche connue au moment de l'ouverture de la sheet)
  /// avant l'appel repository, même principe que [_addXp] (delta calculé
  /// côté appelant, jamais côté repository).
  ///
  /// `CharacterRepository.addReward` enchaîne deux requêtes (UPDATE
  /// `characters` pour la monnaie, puis INSERT batché `character_inventory`
  /// pour les objets) : si la première réussit et la seconde échoue,
  /// l'exception qui remonte ici correspond à un échec *partiel* — la
  /// monnaie a déjà été persistée en base. Sans rafraîchir [detail] sur ce
  /// chemin d'échec (bug confirmé en revue de code), un retry immédiat avec
  /// les mêmes valeurs recalculait [newCurrencyTotals] depuis ce [detail]
  /// désormais périmé et ajoutait la monnaie une seconde fois en base —
  /// perte de cohérence silencieuse. [_refreshCharacterDetail] est donc
  /// appelée aussi bien au succès qu'à l'échec, pour que tout retry reparte
  /// d'un état serveur frais plutôt que du [detail] qui a causé le
  /// double-ajout (voir
  /// `character_detail_inventory_actions_test.dart`, test "retry après
  /// échec partiel").
  Future<void> _addReward(
    CharacterDetail detail,
    Map<CurrencyKind, int> currencyDeltas,
    List<RewardItemDraft> items,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final newCurrencyTotals = <CurrencyKind, int>{
      for (final entry in currencyDeltas.entries)
        entry.key: _currentCurrencyAmount(detail, entry.key) + entry.value,
    };

    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .addReward(
            characterId: widget.characterId,
            newCurrencyTotals: newCurrencyTotals,
            items: items,
          );
      // T5b-2 : hors ligne, le butin (monnaie + objets) est mis en file.
      await _refreshCharacterDetail();
      _showSnackBar(
        outcome == WriteOutcome.queued
            ? _offlineQueuedMessage(l10n)
            : 'Récompense ajoutée.',
      );
    } on CharacterFailure catch (failure) {
      await _refreshCharacterDetail();
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      await _refreshCharacterDetail();
      _showSnackBar("Impossible d'ajouter la récompense. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Action "Équiper"/"Changer de set" d'une arme (sheet d'actions d'objet,
  /// choix du set via `weapon_slot_picker_sheet.dart`) : calcule les armes à
  /// déséquiper au préalable dans [slot] (voir
  /// `WeaponSlotRules.itemsToAutoUnequip`, jamais dans l'autre set), les
  /// déséquipe séquentiellement, puis équipe [item] dans [slot]. Retaper le
  /// set déjà courant de [item] ne déclenche aucune écriture (même principe
  /// que [_changePactWeapon] retapant la forme courante).
  ///
  /// Enchaîne plusieurs requêtes (une par arme déséquipée, puis l'équipement
  /// final) : même risque d'échec partiel que [_addReward] (voir sa
  /// documentation) — [_refreshCharacterDetail] est donc appelée aussi bien
  /// au succès qu'à l'échec qu'à une interruption par [WriteOutcome.queued],
  /// pour repartir d'un état serveur frais même après un échec partiel (par
  /// exemple : le déséquipement d'une arme a réellement été persisté avant
  /// que la connexion tombe et que l'équipement final reparte en file
  /// d'attente hors-ligne).
  Future<void> _equipWeaponToSlot(
    CharacterDetail detail,
    CharacterInventoryItem item,
    WeaponSlot slot,
  ) async {
    if (item.equipped && item.weaponSlot == slot) return;

    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final toUnequip = WeaponSlotRules.itemsToAutoUnequip(
      inventory: detail.inventory,
      slot: slot,
      candidate: item,
    );

    setState(() => _isWritingInventory = true);
    try {
      final repository = ref.read(characterRepositoryProvider);
      // T5a : chaque arme est un état absolu par objet — hors ligne, chaque
      // écriture est mise en file (une ligne par objet), pas d'échange partiel.
      var queued = false;
      for (final weapon in toUnequip) {
        final outcome = await repository.setInventoryItemEquipped(
          characterId: widget.characterId,
          inventoryId: weapon.id,
          equipped: false,
        );
        queued = queued || outcome == WriteOutcome.queued;
      }
      final outcome = await repository.equipWeaponToSlot(
        characterId: widget.characterId,
        inventoryId: item.id,
        slot: slot,
      );
      queued = queued || outcome == WriteOutcome.queued;
      await _refreshCharacterDetail();
      if (queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
        return;
      }
      _showSnackBar(
        toUnequip.isEmpty
            ? '${item.name} équipé (${slot.label}).'
            : '${item.name} équipé (${slot.label}) — '
                  '${toUnequip.map((w) => w.name).join(', ')} '
                  'déséquipé(e)(s).',
      );
    } on CharacterFailure catch (failure) {
      await _refreshCharacterDetail();
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      await _refreshCharacterDetail();
      _showSnackBar("Impossible d'équiper cette arme. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  /// Carte « Arme de pacte » (Pacte de la lame) : ouvre la feuille « FORME DE
  /// L'ARME » puis enregistre la forme choisie (upsert
  /// `character_pact_weapons`, voir `PactWeaponRepository`). Retaper la forme
  /// courante ne déclenche aucune écriture. Verrouille l'onglet le temps de
  /// l'appel, refetch inclus (voir [_isWritingInventory]).
  Future<void> _changePactWeapon(CharacterDetail detail) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final picked = await showPactWeaponPickerSheet(
      context,
      currentWeaponId: detail.pactWeapon?.id,
      edition: detail.edition,
    );
    if (picked == null || !mounted) return;
    if (picked.id == detail.pactWeapon?.id) return;

    setState(() => _isWritingInventory = true);
    try {
      final outcome = await ref
          .read(pactWeaponRepositoryProvider)
          .setPactWeapon(characterId: widget.characterId, itemId: picked.id);
      if (outcome == WriteOutcome.rejectedOffline) {
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      await _refreshCharacterDetail();
      _showSnackBar("Forme de l'arme de pacte : ${picked.name}.");
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar("Impossible de changer la forme de l'arme. Réessayez.");
    } finally {
      if (mounted) setState(() => _isWritingInventory = false);
    }
  }

  int _currentCurrencyAmount(CharacterDetail detail, CurrencyKind currency) =>
      switch (currency) {
        CurrencyKind.platinum => detail.currencyPp,
        CurrencyKind.gold => detail.currencyGp,
        CurrencyKind.electrum => detail.currencyEp,
        CurrencyKind.silver => detail.currencySp,
        CurrencyKind.copper => detail.currencyCp,
      };

  /// Retourne [current] avec [key] remise à [previousValue] (ou retirée si
  /// `null`) — factorisé pour [_castSpell]/[_useClassFeature] (même logique
  /// de revert que le catch de [_applyHpState], généralisée à une map).
  Map<int, int> _withRevertedOverride(
    Map<int, int> current,
    int key,
    int? previousValue,
  ) {
    final updated = Map<int, int>.from(current);
    if (previousValue == null) {
      updated.remove(key);
    } else {
      updated[key] = previousValue;
    }
    return updated;
  }

  /// Retourne [current] privée des entrées pour lesquelles [isConfirmed]
  /// (`(key, value) -> bool`) répond vrai — voir le `ref.listen` de [build]
  /// (relâche [_localSpellSlotsUsed]/[_localFeatureUsesRemaining] une fois la
  /// donnée serveur alignée, même principe que [_localHpState]).
  Map<int, int> _confirmedEntriesRemoved(
    Map<int, int> current,
    bool Function(int key, int value) isConfirmed,
  ) {
    final result = <int, int>{};
    for (final entry in current.entries) {
      if (!isConfirmed(entry.key, entry.value)) {
        result[entry.key] = entry.value;
      }
    }
    return result;
  }

  /// Bascule `characters.is_dead` (lien "Marquer comme mort"/"Ressusciter",
  /// `CharacterVitalsCard`) — écriture simple, réversible, sans confirmation
  /// à double étape (spec de la tâche "Système de groupe",
  /// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2).
  ///
  /// Ticket Nexus #379 (décision 3, spec D) : marquer comme mort un
  /// personnage harmonisé demande confirmation — la mort rompt toutes ses
  /// harmonisations (`CharacterRepository.setDead`), sans restauration.
  Future<void> _toggleDead(CharacterDetail detail) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final attunedNames = [
      for (final item in detail.inventory)
        if (item.isAttuned) item.name,
    ];
    if (!detail.isDead && attunedNames.isNotEmpty) {
      final confirmed = await showCharacterDeathConfirmationDialog(
        context,
        characterName: detail.name,
        attunedCount: attunedNames.length,
        attunedItemNames: attunedNames,
      );
      if (confirmed != true || !mounted) return;
    }
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setDead(characterId: widget.characterId, isDead: !detail.isDead);
      if (!mounted) return;
      if (outcome == WriteOutcome.rejectedOffline) {
        // Voir la documentation de `CharacterRepository.setDead` : cette
        // écriture n'est jamais mise en file (même catégorie que
        // `castSpell`/`useClassFeature`), donc jamais synchronisée plus
        // tard — message honnête distinct de [_offlineQueuedMessage], même
        // convention que `_castSpell`/`_useClassFeature`.
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      ref.invalidate(characterDetailProvider(widget.characterId));
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterCardActionSheetUpdateStatusGenericError);
    }
  }

  /// Choix de la caractéristique d'incantation des sorts innés raciaux
  /// (ticket Nexus #384, bandeau de l'onglet « Sorts ») : sheet de choix,
  /// puis écriture directe (`RacialSpellcastingAbilityRepository`, jamais
  /// mise en file — même catégorie que [_toggleDead]) et relecture de la
  /// fiche.
  Future<void> _chooseRacialSpellcastingAbility(CharacterDetail detail) async {
    final l10n = AppLocalizations.of(context)!;
    final chosen = await showRacialSpellcastingAbilitySheet(
      context,
      options: detail.racialSpellcastingAbilityOptions,
    );
    if (chosen == null || !mounted) return;
    try {
      final result = await ref
          .read(racialSpellcastingAbilityRepositoryProvider)
          .setAbility(characterId: widget.characterId, abilityKey: chosen);
      if (!mounted) return;
      switch (result) {
        case RacialSpellcastingAbilityWriteResult.offline:
          _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        case RacialSpellcastingAbilityWriteResult.unavailable:
          _showSnackBar(l10n.racialSpellcastingAbilityUnavailableMessage);
        case RacialSpellcastingAbilityWriteResult.saved:
          ref.invalidate(characterDetailProvider(widget.characterId));
          _showSnackBar(l10n.racialSpellcastingAbilitySavedMessage);
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.racialSpellcastingAbilityErrorMessage);
    }
  }

  /// Bascule `characters.is_archived` (lien "Archiver ce
  /// personnage"/"Désarchiver", `CharacterVitalsCard`) — même contrat que
  /// [_toggleDead] (flag simple, réversible, sans confirmation à double
  /// étape), voir `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`
  /// section 2.
  Future<void> _toggleArchived(CharacterDetail detail) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    // Capturés avant l'`await` : le SnackBar « Annuler » survit à la fermeture
    // de la fiche (V5-6, même patron que l'archivage depuis la liste, P18).
    final repository = ref.read(characterRepositoryProvider);
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final characterId = widget.characterId;
    final archiving = !detail.isArchived;
    try {
      final outcome = await repository.setArchived(
        characterId: characterId,
        isArchived: archiving,
      );
      if (!mounted) return;
      if (outcome == WriteOutcome.rejectedOffline) {
        // Voir la documentation de `CharacterRepository.setArchived` : même
        // convention que [_toggleDead] (jamais mis en file d'attente).
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      ref.invalidate(characterDetailProvider(characterId));
      if (archiving) {
        showUndoSnackBar(
          context,
          message: l10n.characterListArchivedSnackBarMessage(detail.name),
          undoLabel: l10n.spellSlotUsedSnackBarUndoLabel,
          announcement: l10n.characterListArchivedSnackBarAnnouncement(
            detail.name,
          ),
          onUndo: () => unawaited(
            _undoArchiveFromDetail(
              repository: repository,
              container: container,
              messenger: messenger,
              l10n: l10n,
              characterId: characterId,
            ),
          ),
        );
      } else {
        // Remplace un éventuel SnackBar « archivé » encore affiché plutôt que
        // de se mettre en file derrière lui.
        messenger.hideCurrentSnackBar();
        _showSnackBar(
          l10n.characterDetailUnarchivedSnackBarMessage(detail.name),
        );
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterCardActionSheetUpdateStatusGenericError);
    }
  }

  /// Supprime définitivement le personnage (action "Supprimer le
  /// personnage" du menu "…") — déjà confirmée par
  /// [showDeleteCharacterConfirmationDialog] avant d'atteindre cette méthode
  /// (appelée par l'`onSelected` du menu, voir `build`). Contrairement à
  /// [_toggleDead]/[_toggleArchived] (flags réversibles), cette action est
  /// irréversible : au succès, revient à la liste des personnages (l'écran
  /// courant n'a plus de fiche à afficher) plutôt que de rafraîchir sur
  /// place.
  Future<void> _deleteCharacter(CharacterDetail detail) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDeleteCharacterConfirmationDialog(
      context,
      characterName: detail.name,
    );
    if (confirmed != true || !mounted) return;

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .deleteCharacter(characterId: widget.characterId);
      if (!mounted) return;
      if (outcome == WriteOutcome.rejectedOffline) {
        // Voir la documentation de `CharacterRepository.deleteCharacter` :
        // même convention que [_toggleDead]/[_toggleArchived] (jamais mis en
        // file), le personnage n'a donc pas été supprimé.
        _showSnackBar(l10n.characterOfflineNotPersistedMessage);
        return;
      }
      _goBack();
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterCardActionSheetDeleteGenericError);
    }
  }

  /// Bascule `characters.inspiration` (tuile "Inspiration",
  /// `CharacterStatPillsRow`) — même contrat que [_toggleDead]/
  /// [_toggleArchived], voir `docs/cahier-des-charges/`
  /// 11-fonctionnalites-a-ajouter.md, section "Onglet Personnage".
  Future<void> _toggleInspiration(CharacterDetail detail) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setInspiration(
            characterId: widget.characterId,
            inspiration: !detail.inspiration,
          );
      if (!mounted) return;
      ref.invalidate(characterDetailProvider(widget.characterId));
      // T5a : hors ligne, le réglage est mis en file (état effectif relu).
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterCardActionSheetUpdateStatusGenericError);
    }
  }

  /// Enregistre la sélection du sélecteur d'états (P6) : affichage optimiste
  /// immédiat sur la fiche, retour arrière si l'écriture échoue. Retourne
  /// `null` en cas de succès, sinon le message d'erreur que la feuille affiche
  /// (la sélection saisie y est conservée). Hors-ligne (P6b) : l'écriture est
  /// mise en file (`WriteOutcome.queued`), traitée comme un succès : feuille
  /// fermée, sélection conservée à l'écran, message « sera synchronisé ».
  Future<String?> _saveConditions(
    List<ConditionType> selection,
    List<String> unknownKeys,
  ) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final previous = _localConditions;
    setState(() => _localConditions = selection);
    String? error;
    var queued = false;
    try {
      final outcome = await ref
          .read(characterConditionsRepositoryProvider)
          .setConditions(
            characterId: widget.characterId,
            conditions: selection,
            unknownKeys: unknownKeys,
          );
      queued = outcome == WriteOutcome.queued;
    } on CharacterFailure catch (failure) {
      error = failure.code == CharacterErrorCode.accessDenied
          ? l10n.conditionsAccessDeniedMessage
          : failure.localizedWith(l10n);
    } catch (_) {
      error = l10n.conditionsSheetGenericError;
    }
    if (!mounted) return error;
    if (error != null) {
      setState(() => _localConditions = previous);
      return error;
    }
    ref.invalidate(characterDetailProvider(widget.characterId));
    if (queued) _showSnackBar(_offlineQueuedMessage(l10n));
    return null;
  }

  /// Ajustement manuel de CA (sheet "Ajustement de CA",
  /// `armor_class_bonus_sheet.dart`, tuile "CA" de `CharacterStatPillsRow`) :
  /// [bonus] est déjà la nouvelle valeur absolue signée, calculée par la
  /// sheet elle-même. Même contrat que [_toggleInspiration] (jamais mis en
  /// file hors-ligne, voir `CharacterRepository.setArmorClassBonus`) : pas
  /// de fusion optimiste locale dédiée — contrairement au stepper PV
  /// ([_applyHpState]), cette valeur ne change jamais que via cette sheet à
  /// bouton "Valider" unique (pas de double-tap rapproché possible pendant
  /// qu'elle est ouverte).
  Future<void> _adjustArmorClassBonus(int bonus) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setArmorClassBonus(characterId: widget.characterId, bonus: bonus);
      if (!mounted) return;
      ref.invalidate(characterDetailProvider(widget.characterId));
      // T5a : hors ligne, le réglage est mis en file (état effectif relu).
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterDetailArmorClassAdjustErrorMessage);
    }
  }

  /// Lien "Prendre en main" (`CharacterEquippedWeaponsCard`, ticket Project
  /// #7 #369) — même contrat que [_toggleInspiration]/[_adjustArmorClassBonus]
  /// (mis en file hors ligne, voir `CharacterRepository.setActiveWeaponSlot`).
  Future<void> _setActiveWeaponSlot(WeaponSlot slot) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setActiveWeaponSlot(characterId: widget.characterId, slot: slot);
      if (!mounted) return;
      ref.invalidate(characterDetailProvider(widget.characterId));
      // T5a : hors ligne, le réglage est mis en file (état effectif relu).
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterCardActionSheetUpdateStatusGenericError);
    }
  }

  /// Bascule `character_spells.status` ('connu' ↔ 'préparé') — rond d'une
  /// ligne de l'onglet « Sorts », lien "Préparer ce sort"/"Ne plus préparer"
  /// du panneau "Infos" (`spell_info_panel.dart`) et cases de
  /// `showPrepareSpellsSheet`, voir `domain/spell_status_formatter.dart`. Se
  /// termine une fois la fiche relue, ou à l'échec.
  Future<void> _toggleSpellPrepared(CharacterSpellEntry spell) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .setSpellPrepared(
            characterId: widget.characterId,
            spellId: spell.id,
            prepared: spell.status != SpellStatus.prepared,
          );
      if (!mounted) return;
      // T5a : hors ligne, le réglage est mis en file (état effectif relu).
      if (outcome == WriteOutcome.queued) {
        _showSnackBar(_offlineQueuedMessage(l10n));
      }
      await _refreshCharacterDetail();
    } on CharacterFailure catch (failure) {
      _showSnackBar(failure.localizedWith(l10n));
    } catch (_) {
      _showSnackBar(l10n.characterCardActionSheetUpdateStatusGenericError);
    }
  }

  /// Applique un repos (`RestSheet`) : écrit l'effet en base
  /// (`CharacterRepository.applyRest`), rafraîchit la fiche, puis affiche
  /// une confirmation — spec visuelle section 4 : contrairement à
  /// `_applyHpState`/`_addXp`, une confirmation explicite est nécessaire ici
  /// car l'effet n'est pas toujours visible sur la fiche (repos court,
  /// notamment).
  ///
  /// [className] (`CharacterRepository.applyRest`) est résolu ici depuis la
  /// classe primaire de [detail] — chaîne vide si le personnage n'a aucune
  /// classe, auquel cas aucun emplacement de sort n'est recalculé
  /// (comportement voulu, même repli que pour une classe non lanceuse). Les
  /// classes secondaires d'un personnage multiclassé sont résolues par le
  /// dépôt lui-même : le recalcul des emplacements au repos long porte sur
  /// toutes les classes, pas seulement sur celle nommée ici.
  ///
  /// Pour un repos long, dont le résultat sur les PV est connu à l'avance
  /// (`current_hp = max_hp`, `temporary_hp = 0`), bascule optimiste
  /// immédiate — même principe que [_applyHpState] — et fait avancer
  /// [_restGeneration] : marque comme obsolète tout ajustement PV encore en
  /// vol (voir la documentation de [_restGeneration]).
  ///
  /// [hitDiceSpentByClassId]/[appliedGain]/[hitDiceRecoveredByClassId]
  /// (`RestSheetResult`, voir `rest_sheet.dart`) portent l'effet de la
  /// dépense/récupération de dés de vie (règle RAW 5e), déjà entièrement
  /// calculé côté sheet — cette méthode ne fait qu'écrire le résultat déjà
  /// calculé, même principe que [_applyHpState]/`CharacterRepository
  /// .applyLevelUp`. [hitDiceSpentByClassId]/[appliedGain] toujours vide/0
  /// pour un repos long, [hitDiceRecoveredByClassId] toujours vide pour un
  /// repos court (voir `RestSheetResult`). Quand [appliedGain] est
  /// strictement positif, bascule optimiste immédiate de [_localHpState]
  /// pour ce repos court aussi — même rationale que pour le repos long
  /// ci-dessus, mais calculée à partir de [_hpStateOf] (qui fusionne déjà
  /// tout état optimiste PV encore en vol) plutôt que directement
  /// `detail.maxHp`, puisque le résultat dépend ici de la valeur courante
  /// des PV, pas seulement du maximum.
  ///
  /// Fait aussi passer [_isApplyingRest] à `true` le temps de l'appel réseau
  /// (`finally`, succès ou échec) : verrouille les actions PV de
  /// `CharacterVitalsCard` pendant toute la durée de ce repos, voir sa
  /// documentation pour le sens de course que ce verrou ferme (celui que
  /// [_restGeneration] seul ne couvre pas).
  Future<bool> _applyRest(
    CharacterDetail detail,
    RestType type, {
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
    String? attuneInventoryId,
  }) async {
    // Capturé avant le premier `await` — voir la doc de
    // [_offlineQueuedMessage].
    final l10n = AppLocalizations.of(context)!;
    final diceSpent = hitDiceSpentByClassId.values.fold(
      0,
      (sum, count) => sum + count,
    );
    final previousLocal = _localHpState;
    // Un repos (court ou long) recharge des aptitudes rechargeables, et un
    // repos long réinitialise en plus les emplacements de sorts : purge
    // toute surcouche optimiste locale correspondante *avant* l'appel réseau,
    // pour ne jamais laisser une valeur devenue obsolète masquer la donnée
    // fraîchement resynchronisée une fois `ref.invalidate` résolu (sans
    // cette purge, un lancer de sort/une utilisation d'aptitude encore
    // affiché localement resterait visible tel quel malgré le repos). Revert
    // vers ces valeurs pré-repos si l'appel échoue (voir le `catch`
    // ci-dessous), même principe que [previousLocal].
    final previousSpellSlotsOverride = _localSpellSlotsUsed;
    // P9 : un repos réinitialise les emplacements, le SnackBar « Annuler » du
    // dernier lancer n'a plus d'objet.
    _dismissUndoSnackBar();
    final previousFeatureUsesOverride = _localFeatureUsesRemaining;
    // Équivalent EXACT de [previousFeatureUsesOverride] pour les dons à
    // usage limité ([_localFeatUsesRemaining]) : même zéroisation optimiste
    // ci-dessous (repos court ET long), donc même nécessité de revert en cas
    // d'échec de l'appel réseau.
    final previousFeatUsesOverride = _localFeatUsesRemaining;
    // Équivalent EXACT de [previousFeatUsesOverride] pour les traits
    // raciaux à usage limité ([_localRaceTraitUsesRemaining], ticket
    // Project #7 #373) — même zéroisation optimiste ci-dessous (repos court
    // ET long), donc même nécessité de revert en cas d'échec de l'appel
    // réseau.
    final previousRaceTraitUsesOverride = _localRaceTraitUsesRemaining;
    // Magie de pacte : recharge au repos COURT ET long (RAW 5e unique à
    // l'Occultiste, contrairement aux emplacements classiques ci-dessus) —
    // purgée/revertie dans les deux branches ci-dessous, jamais seulement la
    // branche `RestType.long`.
    final previousPactSlotOverride = _localPactSlotUsed;
    // Sorts innés de niveau >= 1 : usage rendu par le repos LONG uniquement
    // — purgée/revertie dans la seule branche `RestType.long`, un repos court
    // la laisse intacte. L'instantané pré-repos est un champ d'état, pas une
    // variable locale : voir [_innateOverrideBeforeRest].
    if (type == RestType.long) {
      _innateOverrideBeforeRest = _localInnateUsesSpent;
    }
    // Avancé pour TOUT repos (court ou long), capturé avant l'appel réseau —
    // voir la documentation de [_restGeneration] : un repos court réinitialise
    // aussi `character_feature_uses`, ce jeton doit donc détecter les deux
    // types, pas seulement le repos long (correctif revue QA/code — un repos
    // court n'avançait auparavant pas ce jeton, laissant passer la course sur
    // [_useClassFeature]).
    _restGeneration++;
    final myRestGeneration = _restGeneration;
    // Un repos long touche toujours les PV (restauration au maximum) ; un
    // repos court seulement s'il restaure effectivement des PV via une
    // dépense de dés de vie (voir la documentation ci-dessus) — dans les
    // deux cas, [_localSpellSlotsUsed] doit être reverti avec [_localHpState]
    // en cas d'échec puisque le repos long touche les deux ensemble.
    final touchesHp = type == RestType.long || appliedGain > 0;
    // D193 : la superposition de la file ne rejoue pas un repos ; les PV
    // locaux posés ci-dessous ne doivent donc pas être relâchés par le
    // drapeau « mis en file » d'un ajustement PV antérieur.
    if (touchesHp) _hpQueued = false;
    if (type == RestType.long) {
      setState(() {
        _localHpState = HpState(
          currentHp: detail.maxHp,
          maxHp: detail.maxHp,
          temporaryHp: 0,
        );
        _localSpellSlotsUsed = {};
        _localFeatureUsesRemaining = {};
        _localFeatUsesRemaining = {};
        _localRaceTraitUsesRemaining = {};
        _localPactSlotUsed = null;
        _localInnateUsesSpent = {};
      });
    } else {
      setState(() {
        _localFeatureUsesRemaining = {};
        _localFeatUsesRemaining = {};
        _localRaceTraitUsesRemaining = {};
        _localPactSlotUsed = null;
        if (appliedGain > 0) {
          final baseState = _hpStateOf(detail);
          _localHpState = HpState(
            currentHp: math.min(
              baseState.currentHp + appliedGain,
              baseState.maxHp,
            ),
            maxHp: baseState.maxHp,
            temporaryHp: baseState.temporaryHp,
          );
        }
      });
    }
    setState(() => _isApplyingRest = true);

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .applyRest(
            characterId: widget.characterId,
            type: type,
            className: detail.primaryClass?.className ?? '',
            hitDiceSpentByClassId: hitDiceSpentByClassId,
            appliedGain: appliedGain,
            hitDiceRecoveredByClassId: hitDiceRecoveredByClassId,
          );
      if (outcome == WriteOutcome.restAlreadyPending) {
        // D187 : un repos est déjà en attente, rien n'a été écrit — passe par
        // la branche d'échec ci-dessous (retour à l'état d'avant le repos).
        throw CharacterFailure(l10n.characterDetailRestAlreadyPendingMessage);
      }
      if (outcome == WriteOutcome.queued) {
        // D11 du registre de dette technique (09/10/2026) : ce repos est
        // réellement mis en file (`PendingCharacterWriteQueue`, kind `rest`)
        // et sera rejoué tel quel au retour du réseau — voir la
        // documentation de `CharacterRepository.applyRest`. Tout l'état
        // optimiste local déjà posé ci-dessus (PV, emplacements de sorts,
        // aptitudes, pacte, sorts innés selon le type de repos) reste
        // affiché tel quel, rien à annuler ; aucune fiche à relire côté
        // serveur pour l'instant (même principe que [_applyHpState]).
        if (!mounted) return true;
        // Ticket Nexus #379 : l'harmonisation choisie suit le repos, mise en
        // file elle aussi (état d'objet, T5a).
        if (await _attuneAfterRest(detail, attuneInventoryId, l10n) != null) {
          await _refreshCharacterDetail();
        }
        _showSnackBar(_offlineQueuedMessage(l10n));
        return true;
      }
      // F13 : la confirmation part tout de suite, puis on attend la fiche
      // relue AVANT de rendre la main (et donc avant
      // de relâcher [_isApplyingRest], qui verrouille le bouton « Repos ») :
      // sans cela, `skipLoadingOnRefresh` laissait une fenêtre où un repos
      // enchaîné partait des pools de dés de vie périmés (voir
      // [_refreshCharacterDetail]).
      if (!mounted) return false;
      final recoveredDice = hitDiceRecoveredByClassId.values.fold(
        0,
        (sum, count) => sum + count,
      );
      // Ticket Nexus #379 (décision 1) : un objet harmonisé à ce repos.
      final attunedName = await _attuneAfterRest(
        detail,
        attuneInventoryId,
        l10n,
      );
      if (!mounted) return true;
      final restMessage = type == RestType.long
          ? (recoveredDice > 0
                ? l10n.characterDetailRestLongDoneWithHitDiceMessage(
                    recoveredDice,
                  )
                : l10n.characterDetailRestLongDoneMessage)
          : diceSpent > 0
          ? l10n.characterDetailRestShortDoneWithHitDiceMessage(
              appliedGain,
              diceSpent,
            )
          : l10n.characterDetailRestShortDoneMessage;
      _showSnackBar(
        attunedName == null
            ? restMessage
            : '$restMessage ${l10n.attunementItemAttunedMessage(attunedName)}',
      );
      await _refreshCharacterDetail();
      return true;
    } on CharacterFailure catch (failure) {
      if (touchesHp && mounted && _restGeneration == myRestGeneration) {
        setState(() {
          _localHpState = previousLocal;
          _localSpellSlotsUsed = previousSpellSlotsOverride;
        });
      }
      if (mounted && _restGeneration == myRestGeneration) {
        setState(() {
          _localFeatureUsesRemaining = previousFeatureUsesOverride;
          _localFeatUsesRemaining = previousFeatUsesOverride;
          _localRaceTraitUsesRemaining = previousRaceTraitUsesOverride;
          _localPactSlotUsed = previousPactSlotOverride;
          if (type == RestType.long) {
            _localInnateUsesSpent = _innateOverrideBeforeRest ?? {};
          }
        });
      }
      _showSnackBar(failure.localizedWith(l10n));
      return false;
    } catch (_) {
      if (touchesHp && mounted && _restGeneration == myRestGeneration) {
        setState(() {
          _localHpState = previousLocal;
          _localSpellSlotsUsed = previousSpellSlotsOverride;
        });
      }
      if (mounted && _restGeneration == myRestGeneration) {
        setState(() {
          _localFeatureUsesRemaining = previousFeatureUsesOverride;
          _localFeatUsesRemaining = previousFeatUsesOverride;
          _localRaceTraitUsesRemaining = previousRaceTraitUsesOverride;
          _localPactSlotUsed = previousPactSlotOverride;
          if (type == RestType.long) {
            _localInnateUsesSpent = _innateOverrideBeforeRest ?? {};
          }
        });
      }
      _showSnackBar(l10n.characterDetailRestFailedMessage);
      return false;
    } finally {
      // Repos long résolu (succès ou échec) : l'instantané n'a plus d'usage.
      if (type == RestType.long && _restGeneration == myRestGeneration) {
        _innateOverrideBeforeRest = null;
      }
      if (mounted) setState(() => _isApplyingRest = false);
    }
  }

  /// Harmonise l'objet [inventoryId] choisi dans la feuille de repos (ticket
  /// Nexus #379) une fois le repos accepté ; renvoie son nom si l'écriture a
  /// réussi ou a été mise en file, `null` sinon (rien choisi, objet disparu,
  /// échec — message déjà affiché). Sans relecture : l'appelant relit la
  /// fiche.
  Future<String?> _attuneAfterRest(
    CharacterDetail detail,
    String? inventoryId,
    AppLocalizations l10n,
  ) async {
    if (inventoryId == null) return null;
    CharacterInventoryItem? item;
    for (final candidate in detail.inventory) {
      if (candidate.id == inventoryId) item = candidate;
    }
    if (item == null) return null;
    final outcome = await _writeItemAttunement(
      item,
      attuned: true,
      l10n: l10n,
      refresh: false,
    );
    return outcome == null ? null : item.name;
  }

  /// `onApply` de la feuille "Repos" : applique le repos ([_applyRest]) puis,
  /// si le joueur a choisi "Changer mes sorts" au repos long
  /// (`RestSheetResult.changePreparedSpells`) et que le repos a réussi, ouvre
  /// la sheet "Préparer mes sorts" — demande utilisateur du 06/10/2026.
  /// Attend la fiche rafraîchie par le repos pour que les emplacements de
  /// sorts affichés dans cette sheet soient ceux d'après repos ; retombe sur
  /// [detail] si ce rafraîchissement échoue (les statuts de préparation, eux,
  /// ne sont jamais touchés par un repos).
  Future<void> _applyRestFromSheet(
    CharacterDetail detail,
    RestSheetResult result,
  ) async {
    final applied = await _applyRest(
      detail,
      result.type,
      hitDiceSpentByClassId: result.hitDiceSpentByClassId,
      appliedGain: result.appliedGain,
      hitDiceRecoveredByClassId: result.hitDiceRecoveredByClassId,
      attuneInventoryId: result.attuneInventoryId,
    );
    if (!applied || !result.changePreparedSpells || !mounted) return;

    CharacterDetail fresh;
    try {
      fresh = await ref.read(
        characterDetailProvider(widget.characterId).future,
      );
    } catch (_) {
      fresh = detail;
    }
    if (!mounted) return;
    final effective = _effectiveDetail(fresh);
    await showPrepareSpellsSheet(
      context,
      spells: effective.spells,
      spellSlots: effective.spellSlots,
      pactSlot: effective.pactSpellSlot,
      classLimits: effective.preparedSpellsByClass,
      spellcastingStatsByClass: effective.spellcastingStatsByClass,
      onTogglePrepared: _toggleSpellPrepared,
      onCastSpell: _castSpell,
    );
  }

  /// Ouvre le flux "Montée de niveau" ciblant [targetLevel] — déclenchement
  /// toujours manuel (lien du bandeau PV, voir `CharacterVitalsCard`), voir
  /// `level_up_screen.dart`.
  void _openLevelUp(int targetLevel) {
    context.push(
      '/characters/${widget.characterId}/level-up?level=$targetLevel',
    );
  }

  /// Message affiché quand une écriture réellement mise en file
  /// (`PendingCharacterWriteQueue`) retourne [WriteOutcome.queued] (mode
  /// hors-ligne) — `updateHp` (voir `_applyHpState`) et,
  /// depuis D11 du registre de dette technique (09/10/2026),
  /// `castSpell`/`setInnateSpellUsesSpent`/`useClassFeature`/`applyRest`
  /// (voir `_castSpell`/`_castPactSpell`/`_castInnateSpell`/
  /// `_useClassFeature`/`_applyRest`). Même registre que le reste des
  /// messages de cet écran, honnête sur le fait que le changement n'est pas encore confirmé côté
  /// serveur — mais, contrairement à `AppLocalizations
  /// .characterOfflineNotPersistedMessage`, promet une synchronisation
  /// future réelle : l'état optimiste local déjà posé par l'appelant n'est
  /// jamais annulé dans ce cas (voir chaque appelant).
  ///
  /// Prend [l10n] déjà résolu (plutôt qu'un `BuildContext`, chantier
  /// "traduction de l'app" Phase B, lot "Characters — fiche
  /// (identité/statistiques)") : chaque appelant le capture lui-même en tout
  /// début de méthode, *avant* son premier `await` — jamais après, sous
  /// peine du lint `use_build_context_synchronously` (`AppLocalizations
  /// .of(context)` lit `context` tout comme l'ancienne constante
  /// `offlineNotPersistedMessage` ne le faisait pas).
  String _offlineQueuedMessage(AppLocalizations l10n) =>
      l10n.characterDetailOfflineQueuedMessage;

  /// SnackBar d'un lancer réussi sans emplacement (sort mineur, sort inné) :
  /// pour un sort à concentration (P3a), la ligne « Concentration requise »
  /// est ajoutée au MÊME SnackBar (un seul à la fois, il remplace le
  /// précédent). Purement informatif : aucun état de concentration suivi.
  void _showCastSnackBar(
    String message, {
    required bool concentration,
    required AppLocalizations l10n,
  }) {
    if (!concentration) {
      _showSnackBar(message);
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            Text(l10n.spellConcentrationRequiredMessage),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  HpState _hpStateOf(CharacterDetail detail) {
    final effective = _effectiveDetail(detail);
    return HpState(
      currentHp: effective.currentHp,
      maxHp: effective.maxHp,
      temporaryHp: effective.temporaryHp,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Relâche l'état optimiste local dès que la donnée serveur fraîchement
    // rechargée le confirme exactement — jusque-là, `_effectiveDetail`
    // continue d'afficher/de faire autorité sur la valeur locale plutôt que
    // sur une valeur serveur potentiellement encore en retard d'un aller-
    // retour réseau (voir la documentation de [_localHpState]).
    ref.listen(characterDetailProvider(widget.characterId), (previous, next) {
      // D193 : pendant une relecture (`invalidate`), `whenData` rejoue la
      // fiche PRÉCÉDENTE (rafraîchissement sans perte de valeur) : relâcher
      // un remplacement local sur cette donnée périmée ferait revenir
      // brièvement l'ancienne valeur avant la fiche relue. Seule une fiche
      // réellement livrée compte.
      if (next.isLoading) return;
      next.whenData((detail) {
        var shouldSetState = false;

        final local = _localHpState;
        if (local != null &&
            ((_hpQueued && _hpWritesInFlight == 0) ||
                (detail.currentHp == local.currentHp &&
                    detail.temporaryHp == local.temporaryHp))) {
          _localHpState = null;
          _hpQueued = false;
          shouldSetState = true;
        }

        // Conditions (P6) : relâchées dès que la fiche relue les confirme.
        final localConditions = _localConditions;
        if (localConditions != null &&
            setEquals(detail.conditions.toSet(), localConditions.toSet())) {
          _localConditions = null;
          shouldSetState = true;
        }

        // Même principe que ci-dessus, généralisé aux maps
        // [_localSpellSlotsUsed]/[_localFeatureUsesRemaining] : ne relâche
        // que les entrées que [detail] confirme désormais exactement, jamais
        // toute la map d'un coup (un autre lancer/une autre utilisation peut
        // encore être en vol pour une autre clé).
        if (_localSpellSlotsUsed.isNotEmpty) {
          final remaining = _confirmedEntriesRemoved(
            _localSpellSlotsUsed,
            (level, used) =>
                _queuedSlotLevels.remove(level) ||
                detail.spellSlots.any(
                  (slot) => slot.level == level && slot.used == used,
                ),
          );
          if (remaining.length != _localSpellSlotsUsed.length) {
            _localSpellSlotsUsed = remaining;
            shouldSetState = true;
          }
        }

        if (_localFeatureUsesRemaining.isNotEmpty) {
          final remaining = _confirmedEntriesRemoved(
            _localFeatureUsesRemaining,
            (featureId, usesRemaining) =>
                _queuedFeatureIds.remove(featureId) ||
                detail.classFeatures.any(
                  (feature) => feature.id == featureId
                      ? feature.usesRemaining == usesRemaining
                      // Palier masqué depuis : sa dépense vient du serveur
                      // ou de la file, mais pas avant la fin de l'écriture.
                      : !_isUsingFeature && feature.covers(featureId),
                ),
          );
          if (remaining.length != _localFeatureUsesRemaining.length) {
            _localFeatureUsesRemaining = remaining;
            shouldSetState = true;
          }
        }

        // Ticket Project #7 #372 : équivalent EXACT du bloc ci-dessus pour
        // [_localFeatUsesRemaining]/[_queuedFeatIds].
        if (_localFeatUsesRemaining.isNotEmpty) {
          final remaining = _confirmedEntriesRemoved(
            _localFeatUsesRemaining,
            (featId, usesRemaining) =>
                _queuedFeatIds.remove(featId) ||
                detail.feats.any(
                  (feat) =>
                      feat.id == featId && feat.usesRemaining == usesRemaining,
                ),
          );
          if (remaining.length != _localFeatUsesRemaining.length) {
            _localFeatUsesRemaining = remaining;
            shouldSetState = true;
          }
        }

        // Ticket Project #7 #373 : équivalent EXACT du bloc ci-dessus pour
        // [_localRaceTraitUsesRemaining]/[_queuedRaceTraitIds].
        if (_localRaceTraitUsesRemaining.isNotEmpty) {
          final remaining = _confirmedEntriesRemoved(
            _localRaceTraitUsesRemaining,
            (raceTraitLimitedUseId, usesRemaining) =>
                _queuedRaceTraitIds.remove(raceTraitLimitedUseId) ||
                detail.racialTraits.any(
                  (trait) =>
                      trait.id == raceTraitLimitedUseId &&
                      trait.usesRemaining == usesRemaining,
                ),
          );
          if (remaining.length != _localRaceTraitUsesRemaining.length) {
            _localRaceTraitUsesRemaining = remaining;
            shouldSetState = true;
          }
        }

        // Même principe, pour [_localInnateUsesSpent] (sorts innés à charge).
        if (_localInnateUsesSpent.isNotEmpty) {
          final remaining = _confirmedEntriesRemoved(
            _localInnateUsesSpent,
            (spellId, spent) =>
                _queuedInnateSpellIds.remove(spellId) ||
                detail.spells.any(
                  (spell) =>
                      spell.id == spellId && spell.innateUsesSpent == spent,
                ),
          );
          if (remaining.length != _localInnateUsesSpent.length) {
            _localInnateUsesSpent = remaining;
            shouldSetState = true;
          }
        }

        // Même principe que ci-dessus, pour [_localPactSlotUsed] (champ
        // simple plutôt qu'une map, un seul pool de pacte possible).
        final localPactUsed = _localPactSlotUsed;
        if (localPactUsed != null &&
            (_pactSlotQueued || detail.pactSpellSlot?.used == localPactUsed)) {
          _localPactSlotUsed = null;
          _pactSlotQueued = false;
          shouldSetState = true;
        }

        if (shouldSetState) setState(() {});
      });
    });

    final detailAsync = ref.watch(characterDetailProvider(widget.characterId));
    // `AsyncValue.value` (riverpod 3.x) est déjà nullable — voir la
    // documentation de [_reassertCurrentHpState]. Utilisé ici pour activer
    // le bouton `trailing` "Ajouter une récompense" du bandeau bois
    // uniquement quand une fiche est effectivement chargée (jamais pendant
    // le chargement/une erreur).
    final currentDetail = detailAsync.value;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: WoodHeaderColumn(
        children: [
          WoodBackHeader(
            title: _tab.headerTitle(l10n),
            onBack: _goBack,
            titleContent: switch (_tab) {
              CharacterDetailTab.character when currentDetail != null =>
                CharacterHeaderTitleContent(detail: currentDetail),
              _ => null,
            },
            trailing: currentDetail == null
                ? null
                : switch (_tab) {
                    // "Modifier"/crayon volontairement absent ici : aucun
                    // écran/sheet d'édition de l'identité (nom, portrait...)
                    // n'existe encore dans ce dépôt (recherché avant
                    // d'inventer quoi que ce soit, voir le rapport de la
                    // tâche qui a introduit ce recettage) — à trancher par le
                    // chef de projet plutôt que d'improviser un nouvel écran.
                    CharacterDetailTab.character => Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        WoodHeaderIconButton(
                          glyph: SheetGlyph.info,
                          glyphRight: WoodHeaderIconButton.innerGlyphRight,
                          tooltip: l10n.characterDetailHelpTooltip,
                          onPressed: () => showStepHelpSheet(
                            context,
                            CharacterSheetHelp.personnage,
                          ),
                        ),
                        // 32 et non 44 : la planche espace les icônes de 14, et
                        // les zones voisines ne se recouvrent pas.
                        WoodHeaderIconButton(
                          glyph: SheetGlyph.link,
                          width: 32,
                          glyphRight: WoodHeaderIconButton.innerGlyphRight,
                          tooltip: l10n.characterCardActionSheetShare,
                          onPressed: () => context.push(
                            '/characters/${widget.characterId}/share',
                          ),
                        ),
                        SizedBox(
                          width: WoodHeaderIconButton.tapWidth,
                          child: PopupMenuButton<_CharacterHeaderMenuAction>(
                            tooltip: l10n.characterDetailMoreOptionsTooltip,
                            style: WoodHeaderIconButton.styleFor(),
                            icon: const SheetGlyphIcon(
                              SheetGlyph.more,
                              size: WoodHeaderIconButton.iconSize,
                              color: AppColors.textOnWood,
                            ),
                            onSelected: (action) => switch (action) {
                              _CharacterHeaderMenuAction.edit =>
                                startCharacterEdit(
                                  context,
                                  ref,
                                  characterId: widget.characterId,
                                ),
                              _CharacterHeaderMenuAction.exportXml =>
                                exportCharacterAsXml(context, currentDetail),
                              _CharacterHeaderMenuAction.toggleArchived =>
                                _toggleArchived(currentDetail),
                              _CharacterHeaderMenuAction.toggleDead =>
                                _toggleDead(currentDetail),
                              _CharacterHeaderMenuAction.delete =>
                                _deleteCharacter(currentDetail),
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: _CharacterHeaderMenuAction.edit,
                                child: Text(l10n.characterCardActionSheetEdit),
                              ),
                              PopupMenuItem(
                                value: _CharacterHeaderMenuAction.exportXml,
                                child: Text(l10n.characterDetailMenuExportXml),
                              ),
                              PopupMenuItem(
                                value:
                                    _CharacterHeaderMenuAction.toggleArchived,
                                child: Text(
                                  currentDetail.isArchived
                                      ? l10n.characterCardActionSheetUnarchive
                                      : l10n.characterCardActionSheetArchive,
                                ),
                              ),
                              PopupMenuItem(
                                value: _CharacterHeaderMenuAction.toggleDead,
                                child: Text(
                                  currentDetail.isDead
                                      ? l10n.characterCardActionSheetRevive
                                      : l10n.characterCardActionSheetMarkDead,
                                ),
                              ),
                              const PopupMenuDivider(),
                              PopupMenuItem(
                                value: _CharacterHeaderMenuAction.delete,
                                child: Text(
                                  l10n.characterCardActionSheetDelete,
                                  style: AppTypography.body(
                                    color: AppColors.accentBrick,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Rechargement en échec : la dernière fiche est encore en
                    // mémoire, mais l'écran d'erreur remplace l'onglet.
                    CharacterDetailTab.skills ||
                    CharacterDetailTab.spells ||
                    CharacterDetailTab.inventory when detailAsync.hasError =>
                      null,
                    CharacterDetailTab.skills => WoodHeaderIconButton(
                      glyph: SheetGlyph.search,
                      tooltip: l10n.characterDetailSearchTooltip,
                      onPressed: _skillsSearchController.requestFocus,
                    ),
                    CharacterDetailTab.spells =>
                      currentDetail.spells.isEmpty
                          ? null
                          : WoodHeaderIconButton(
                              glyph: SheetGlyph.search,
                              tooltip: l10n.characterDetailSearchTooltip,
                              onPressed: _spellsController.openSearch,
                            ),
                    CharacterDetailTab.inventory =>
                      CharacterInventoryHeaderActions(
                        controller: _inventoryController,
                        showSearch: currentDetail.inventory.isNotEmpty,
                        addEnabled: !_isWritingInventory,
                      ),
                    // Aucune icône sur l'onglet "Équip." (ticket Project #7
                    // #368, chantier "Fiche V3") : écran provisoire minimal,
                    // voir `character_equipment_tab_body.dart` — rien à
                    // câbler ici tant que son contenu réel n'est pas livré.
                    CharacterDetailTab.equipment => null,
                  },
          ),
          // Bloc sticky, hors zone défilante, visible aussi pendant
          // chargement/erreur de la fiche : bandeau de synchro hors-ligne
          // (T2 du chantier hors-ligne) puis, si le personnage a un combat
          // actif dans un groupe, le bandeau « Combat en cours ». Widget
          // isolé : un évènement de combat ne reconstruit pas la fiche.
          CharacterStickyBanners(characterId: widget.characterId),
          Expanded(
            child: detailAsync.when(
              data: (detail) => _buildTabBody(detail),
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.woodMedium),
              ),
              error: (error, stackTrace) => _ErrorState(
                message: error is CharacterFailure
                    ? error.localized(context)
                    : l10n.characterDetailLoadErrorMessage,
                onRetry: () =>
                    ref.invalidate(characterDetailProvider(widget.characterId)),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: detailAsync.maybeWhen(
        // Hauteur signalée au signal global de combat, posé au-dessus de la
        // barre d'onglets comme une `SnackBar`.
        data: (_) => BottomBarInsetReporter(
          child: BottomTabBar<CharacterDetailTab>(
            options: [
              for (final tab in CharacterDetailTab.values)
                BottomTabBarOption(
                  value: tab,
                  icon: tab.icon,
                  label: tab.label(l10n),
                ),
            ],
            value: _tab,
            onChanged: (tab) => setState(() => _tab = tab),
          ),
        ),
        orElse: () => null,
      ),
      // Bouton dé libre fixe (ticket "Bouton dé libre fixe", 11/12/2026) :
      // visible dès qu'une fiche est chargée, masqué pendant le chargement/
      // une erreur (même garde que `bottomNavigationBar` ci-dessus).
      floatingActionButton: currentDetail == null
          ? null
          : const FreeDiceRollButton(),
      floatingActionButtonLocation: FreeDiceRollButton.location,
    );
  }

  /// Verrou des sorts, commun à l'onglet « Sorts » et à la carte « Sorts
  /// prêts ».
  bool get _spellActionsDisabled =>
      _isApplyingRest || _isCastingSpell || _isUsingFeature;

  Widget _buildTabBody(CharacterDetail detail) {
    return switch (_tab) {
      CharacterDetailTab.skills => CharacterSkillsTabBody(
        detail: _effectiveDetail(detail),
        onUseFeature: _useClassFeature,
        onUseFeat: _useFeat,
        onUseTrait: _useRacialTrait,
        onOpenMagicalTinkering: (feature) =>
            _openMagicalTinkeringPicker(_effectiveDetail(detail), feature),
        onOpenInfusionManagement: (feature) => showInfusionManagementSheet(
          context,
          character: _effectiveDetail(detail),
        ),
        actionsDisabled:
            _isApplyingRest ||
            _isUsingFeature ||
            _isUsingFeat ||
            _isUsingRaceTrait ||
            _isUsingMagicalTinkering,
        searchFocusNode: _skillsSearchFocusNode,
        searchController: _skillsSearchController,
      ),
      CharacterDetailTab.spells => CharacterSpellsTabBody(
        detail: _effectiveDetail(detail),
        onCastSpell: _castSpell,
        onTogglePrepared: _toggleSpellPrepared,
        onCorrectSlots: _openSlotCorrection,
        onChooseRacialSpellcastingAbility: () =>
            _chooseRacialSpellcastingAbility(detail),
        actionsDisabled: _spellActionsDisabled,
        controller: _spellsController,
      ),
      CharacterDetailTab.inventory => CharacterInventoryTabBody(
        detail: detail,
        onUseItem: _useInventoryItem,
        onToggleItemEquipped: _toggleInventoryItemEquipped,
        onAttuneItemDuringRest: (item) => _openRestSheet(
          detail,
          initialType: RestType.short,
          attuneItemId: item.id,
        ),
        onEndItemAttunement: _endAttunement,
        openItemActionsRequest: _pendingItemActionsId,
        onItemActionsRequestHandled: () {
          if (mounted) setState(() => _pendingItemActionsId = null);
        },
        onRemoveItem: _removeInventoryItem,
        onAdjustCurrency: _adjustCurrency,
        onConvertCurrency: _convertCurrency,
        onAddInventoryItem: _addInventoryItem,
        onAddCustomInventoryItem: _addCustomInventoryItem,
        onUpdateCustomInventoryItem: _updateCustomInventoryItem,
        onEditItemPrice: _editInventoryItemPrice,
        onEquipWeaponToSlot: (item, slot) =>
            _equipWeaponToSlot(detail, item, slot),
        onAddReward: () => showAddRewardSheet(
          context,
          onApply: (deltas, items) => _addReward(detail, deltas, items),
          edition: detail.edition,
        ),
        actionsDisabled: _isWritingInventory,
        controller: _inventoryController,
        showArmorProficiencyWarning: true,
      ),
      CharacterDetailTab.equipment => CharacterEquipmentTabBody(
        detail: _effectiveDetail(detail),
        onTapPortrait: () => showPortraitUploadSheet(
          context,
          ref: ref,
          characterId: widget.characterId,
          portraitUrl: detail.portraitUrl,
        ),
        onTapAdjustHp: () => showHpAdjustmentSheet(
          context,
          state: _hpStateOf(detail),
          onApply: (newState) => _applyHpState(detail, newState),
        ),
        hpActionsDisabled: _isApplyingRest,
        onTapLevelUp: () => _openLevelUp(detail.totalLevel + 1),
        onSetActiveWeaponSlot: _setActiveWeaponSlot,
        onTapViewBag: () => setState(() => _tab = CharacterDetailTab.inventory),
        onOpenInvalidAttunementItem: (item) => setState(() {
          _pendingItemActionsId = item.id;
          _tab = CharacterDetailTab.inventory;
        }),
      ),
      CharacterDetailTab.character => CharacterPersonnageTabBody(
        vitalsDetail: _effectiveDetail(detail),
        onTapPortrait: () => showPortraitUploadSheet(
          context,
          ref: ref,
          characterId: widget.characterId,
          portraitUrl: detail.portraitUrl,
        ),
        onTapAdjustHp: () => showHpAdjustmentSheet(
          context,
          state: _hpStateOf(detail),
          onApply: (newState) => _applyHpState(detail, newState),
        ),
        onTapLevelUp: () => _openLevelUp(detail.totalLevel + 1),
        onTapToggleInspiration: () => _toggleInspiration(detail),
        onTapConditions: () => showConditionsSheet(
          context,
          initial: _effectiveDetail(detail).conditions,
          onSave: (selection) =>
              _saveConditions(selection, detail.unknownConditionKeys),
        ),
        onTapAdjustArmorClass: () => showArmorClassBonusSheet(
          context,
          currentBonus: detail.armorClassBonus,
          onApply: _adjustArmorClassBonus,
        ),
        // Bouton « Repos » unique (voir `CharacterVitalsCard.onTapRest`) :
        // `RestSheet` garde son défaut `RestType.long`, le joueur choisit
        // ensuite via sa propre bascule segmentée.
        onTapRest: () => _openRestSheet(detail),
        hpActionsDisabled: _isApplyingRest,
        onChangePactWeapon: () => _changePactWeapon(detail),
        onSetActiveWeaponSlot: _setActiveWeaponSlot,
        pactWeaponActionsDisabled: _isWritingInventory,
        onTapEquipment: () =>
            setState(() => _tab = CharacterDetailTab.equipment),
        onTapHistory: () => showCharacterStoryScreen(
          context,
          detail: detail,
          characterId: widget.characterId,
        ),
        onTapManageSpells: () =>
            setState(() => _tab = CharacterDetailTab.spells),
        onCastSpell: _castSpell,
        onTogglePrepared: _toggleSpellPrepared,
        spellActionsDisabled: _spellActionsDisabled,
      ),
    };
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.accentBrick,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: AppLocalizations.of(context)!
                  .connectionErrorStateRetryButton,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
