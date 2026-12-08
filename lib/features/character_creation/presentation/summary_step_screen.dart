import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/portrait_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/step_progress_bar.dart';
import '../../characters/domain/proficiency_bonus.dart';
import '../../characters/presentation/providers/character_detail_provider.dart';
import '../../characters/presentation/providers/character_providers.dart';
import '../domain/ability_score_definitions.dart';
import '../domain/ability_score_rules.dart';
import '../domain/asi_card_selection.dart';
import '../domain/character_creation_draft.dart';
import '../domain/class_catalog.dart';
import '../domain/class_feature_mechanic.dart';
import '../domain/class_starting_equipment.dart';
import '../domain/character_creation_failure.dart';
import '../domain/character_edit_planner.dart';
import '../domain/creation_step_help.dart';
import '../domain/direct_creation_ability_score_planner.dart';
import '../domain/direct_creation_asi_step_planner.dart';
import '../domain/direct_creation_class_build.dart';
import '../domain/direct_creation_hit_dice_formatter.dart';
import '../domain/direct_creation_hit_points_calculator.dart';
import '../domain/direct_creation_multiclass_validator.dart';
import '../domain/equipment_choice_tab.dart';
import '../domain/final_ability_scores_resolver.dart';
import '../domain/race_option.dart';
import '../domain/skill_proficiency_resolver.dart';
import '../domain/spellcasting_rules.dart';
import '../domain/subclass_choice_rules.dart';
import 'providers/character_creation_draft_provider.dart';
import 'providers/character_creation_providers.dart';
import 'providers/character_creation_return_route_provider.dart';
import 'providers/character_edit_session_provider.dart';
import 'providers/subclass_choice_providers.dart';
import 'widgets/abandon_creation_flow.dart';
import 'widgets/character_edit_flow.dart';
import 'widgets/creation_mode_title.dart';
import 'widgets/creation_step_body.dart';
import 'widgets/draft_autosave_footer.dart';
import 'widgets/step_help_sheet.dart';
import 'character_creation_failure_l10n.dart';

/// Étape 10/10 de l'assistant de création de personnage : récapitulatif
/// (`docs/cahier-des-charges/04-fonctionnalites-app-mobile.md` section 3
/// point 9, spec visuelle validée par l'agent `direction-artistique`) —
/// étape 9/9 avant le chantier "choix d'édition 2014/2024 par personnage"
/// (voir `EditionStepScreen`, qui a décalé d'un cran la numérotation
/// affichée de toutes les étapes, celle-ci incluse).
///
/// Dernière étape, et la seule de tout l'assistant qui écrit réellement en
/// base : "Créer le personnage" déclenche
/// `CharacterCreationRepository.createCharacter` (voir sa documentation pour
/// le détail de la séquence d'écriture et du compromis assumé en cas
/// d'échec partiel), toutes les étapes précédentes se contentant de mettre à
/// jour le brouillon en mémoire (`CharacterCreationDraftController`).
///
/// Capture aussi le seul champ de tout l'assistant qu'aucune étape 1-9 ne
/// capture : le nom du personnage (`CharacterCreationDraft.characterName`,
/// gap identifié et validé avec l'utilisateur). `characters.name` est `not
/// null default ''` en base (un nom vide passerait donc techniquement), mais
/// "Créer le personnage" reste désactivé tant que le nom (trim) est vide —
/// décision produit tranchée, un personnage sans nom serait une régression
/// visible immédiatement dans `CharacterListScreen`/`CharacterCard`.
///
/// En-tête bois plein portant le titre d'étape et la barre de progression,
/// copié depuis `equipment_step_screen.dart`/
/// `appearance_and_backstory_step_screen.dart` (étapes 7/8) — pas l'ancien
/// pattern de `background_step_screen.dart` (étape 3, dette déjà signalée
/// séparément).
///
/// Navigation d'édition (icône crayon d'une ligne de résumé) : implémentée en
/// dépilant (`context.pop()`) le nombre exact d'écrans séparant cette étape
/// de l'étape cible, plutôt que `context.go` (remplacerait toute la pile de
/// navigation par une pile à un seul écran, cassant le bouton "Retour" de
/// l'étape cible — vérifié dans les sources de `go_router` : `go()` restaure
/// une toute nouvelle `RouteMatchList` ne contenant que la destination) ou un
/// `popUntil` par prédicat sur le nom de route (fragile : `go_router` ne
/// garantit pas un `Route.settings.name` stable exploitable ici) — choix
/// technique signalé au chef de projet plutôt qu'une des deux mécaniques
/// suggérées à l'origine.
///
/// **Piège déjà corrigé une fois** (régression relevée par `qa-testeur`) :
/// l'étape 8/11 "Sorts" est absente de la pile pour une classe non lanceuse
/// de sorts (`SkillsAndToolsStepScreen._submit` la saute, poussant
/// directement l'étape 9/11) — la pile ne contient alors que 10 écrans au
/// lieu de 11. Le simple calcul `_totalSteps - stepNumber` suppose à tort
/// que les 11 étapes sont toujours présentes : il dépile une fois de trop
/// pour toute étape cible **avant** l'étape 8 absente (6 "Caractéristiques"
/// et 7 "Compétences"/"Outils"/"Langues"), même si aucune ligne ne cible
/// jamais l'étape 8 elle-même pour une telle classe (les lignes "Sorts
/// mineurs"/"Sorts niveau 1" sont masquées, voir
/// [_SummaryStepScreenState._buildContent]) — ce masquage ne suffisait donc
/// pas à rendre le calcul correct pour les étapes situées *avant* le trou.
/// Voir [_SummaryStepScreenState._editStep]. Numéros de `stepNumber` décalés
/// de +1 par le ticket Project #7 (nouvelle étape "Niveau" insérée après
/// "Classe") — voir le commentaire de [_editStep].
///
/// Porte aussi, comme les étapes 1-8, le pied de page [DraftAutosaveFooter]
/// avec son lien "Abandonner" — décision du chef de projet suite à une
/// remarque `code-reviewer` : la maquette actuelle de cette étape ne montre
/// pas ce pied de page, mais le retirer purement et simplement (comme
/// l'ancienne icône croix du bandeau, elle bien absente de la maquette)
/// aurait fait perdre silencieusement la capacité d'abandonner une création
/// depuis cet écran. Placé sous le bouton "Créer le personnage" plutôt que
/// sous une `Row` Retour/Suivant : cette étape n'a pas ce layout (voir
/// [_SummaryStepScreenState._buildContent]).
class SummaryStepScreen extends ConsumerStatefulWidget {
  const SummaryStepScreen({super.key});

  @override
  ConsumerState<SummaryStepScreen> createState() => _SummaryStepScreenState();
}

class _SummaryStepScreenState extends ConsumerState<SummaryStepScreen> {
  static const int _totalSteps = 11;

  late final TextEditingController _nameController;

  /// Dernier [SummaryStepData] reçu par [_buildContent], conservé pour que
  /// [_submit] (déclenché par un tap utilisateur, pas par une reconstruction
  /// de `build`) ait accès aux catalogues déjà chargés sans les regarder une
  /// seconde fois — même donnée que celle déjà affichée à l'écran au moment
  /// du tap.
  SummaryStepData? _data;

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Réhydrate le nom depuis le brouillon déjà en mémoire (retour en
    // arrière depuis une navigation d'édition) — `ref.read` (pas
    // `ref.watch`) : même rationale que les étapes précédentes.
    final draft = ref.read(characterCreationDraftControllerProvider);
    _nameController = TextEditingController(text: draft.characterName ?? '')
      ..addListener(_handleNameChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  /// Le nom saisi pilote à la fois l'activation de "Créer le personnage" et
  /// l'aperçu affiché dans la carte d'en-tête : un simple `setState` vide sur
  /// chaque frappe suffit à tenir les deux à jour, plutôt qu'un `ValueNotifier`
  /// dédié pour un champ unique sur cet écran.
  void _handleNameChanged() {
    if (mounted) setState(() {});
  }

  /// Commite le nom déjà saisi dans le brouillon avant toute navigation qui
  /// quitte cet écran (retour arrière, édition d'une étape antérieure) :
  /// contrairement aux étapes 1-8, l'étape 9 n'a pas de "Suivant" qui
  /// écrirait ce champ au brouillon avant de naviguer — voir la
  /// documentation de `CharacterCreationDraftController.setCharacterName`.
  void _persistNameToDraft() {
    final trimmed = _nameController.text.trim();
    ref
        .read(characterCreationDraftControllerProvider.notifier)
        .setCharacterName(trimmed.isEmpty ? null : trimmed);
  }

  /// Toujours poussée depuis `/characters/new/step-8` via `context.push` :
  /// `pop()` suffit, même rationale que les étapes précédentes.
  void _goBack() {
    if (_isSubmitting) return;
    _persistNameToDraft();
    context.pop();
  }

  /// Dépile jusqu'à l'étape [stepNumber] — voir la documentation de classe
  /// pour le rationale de cette mécanique plutôt que `context.go`/`popUntil`,
  /// et pour le piège déjà corrigé une fois (étape 6/9 absente de la pile
  /// pour une classe non lanceuse de sorts).
  void _editStep(int stepNumber) {
    if (_isSubmitting) return;
    _persistNameToDraft();

    final className = _data?.classOption.name;
    final editSession = ref.read(characterEditSessionControllerProvider);
    // Mode modification : étape Sorts absente au-delà du niveau 1 (voir
    // `SkillsAndToolsStepScreen._submit`).
    final isSpellcaster =
        className != null &&
        SpellcastingRules.isSpellcastingClass(className) &&
        (editSession?.canEditSpells ?? true);

    var popsNeeded = _totalSteps - stepNumber;
    // L'étape 8/11 "Sorts" est absente de la pile pour une classe non
    // lanceuse de sorts (voir la documentation de classe) : toute étape
    // cible strictement avant elle (6 ou 7) doit alors franchir un écran de
    // moins pour être atteinte. Ne s'applique jamais à `stepNumber == 8`
    // lui-même : aucune ligne ne le cible pour une telle classe (lignes
    // "Sorts mineurs"/"Sorts niveau 1" masquées, voir [_buildContent]).
    //
    // Ticket Project #7 "Créer des personnages de niveau supérieur à 1" :
    // tous les `stepNumber` ci-dessous et dans [rows] ont été décalés de +1
    // par rapport à l'ancien schéma en 10 étapes (nouvelle étape "Niveau"
    // insérée après "Classe"), [_totalSteps] étant passé de 10 à 11 en même
    // temps — la différence `_totalSteps - stepNumber` (et donc les deux
    // garde-fous ci-dessous) reste inchangée tant que les deux membres
    // bougent ensemble.
    if (!isSpellcaster && stepNumber <= 7) {
      popsNeeded -= 1;
    }
    // Mode modification : l'étape 9/11 "Équipement" n'est jamais empilée.
    if (editSession != null && stepNumber <= 8) {
      popsNeeded -= 1;
    }

    for (var i = 0; i < popsNeeded; i++) {
      if (!context.canPop()) break;
      context.pop();
    }
  }

  Future<void> _submit() async {
    final data = _data;
    final name = _nameController.text.trim();
    if (data == null || name.isEmpty || _isSubmitting) return;

    final editSession = ref.read(characterEditSessionControllerProvider);
    if (editSession != null) {
      await _saveEdit(editSession, data, name);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final repository = ref.read(characterCreationRepositoryProvider);
    final draft = ref.read(characterCreationDraftControllerProvider);

    try {
      final characterId = await repository.createCharacter(
        draft: draft,
        characterName: name,
        raceCatalog: data.raceCatalog,
        classOption: data.classOption,
        backgroundOption: data.backgroundOption,
        skillCatalog: data.skillCatalog,
        toolCatalog: data.toolCatalog,
        languageCatalog: data.languageCatalog,
        spellCatalog: data.spellCatalog,
        itemCatalog: data.itemCatalog,
        classCatalog: data.classCatalog,
      );

      // Portrait choisi à l'étape 8 : envoyé seulement maintenant, l'upload
      // Storage ayant besoin de l'identifiant du personnage. Best-effort —
      // le personnage est déjà créé, un échec ici ne doit pas le faire
      // paraître raté : simple message, le portrait reste ajoutable depuis
      // la fiche.
      final portraitBytes = draft.portraitBytes;
      var portraitFailed = false;
      if (portraitBytes != null) {
        try {
          await ref
              .read(characterRepositoryProvider)
              .uploadPortrait(characterId: characterId, bytes: portraitBytes);
        } catch (_) {
          portraitFailed = true;
        }
      }

      // Invalide la liste des personnages *avant* de naviguer, pour qu'elle
      // réaffiche immédiatement le nouveau personnage sans pull-to-refresh
      // manuel — voir `features/characters/presentation/providers/character_providers.dart`.
      ref.invalidate(charactersProvider);
      if (!mounted) return;
      // Retour paramétrable (ex. étape 3/4 "Rejoindre une histoire") si un
      // sous-flux en a posé un avant de lancer cet assistant — voir la
      // documentation de classe de `CharacterCreationReturnRouteController`.
      // Toujours consommé (jamais juste lu) : cette route de retour ne doit
      // servir qu'une seule fois.
      final returnRoute = ref
          .read(characterCreationReturnRouteControllerProvider.notifier)
          .consume();
      final messenger = ScaffoldMessenger.of(context);
      // `/characters` (liste des personnages), pas `/` : depuis l'inversion
      // accueil Groupes/Personnages (ticket Project #7 du 08/12/2026), `/`
      // est désormais `GroupListScreen` — voir la documentation de classe de
      // `CharacterCreationReturnRouteController`.
      context.go(returnRoute ?? '/characters');
      if (portraitFailed) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              "Personnage créé, mais le portrait n'a pas pu être envoyé. "
              'Ajoutez-le depuis la fiche.',
            ),
          ),
        );
      }
    } on CharacterCreationFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = failure.localized(context);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Une erreur est survenue. Réessayez.';
      });
    }
  }

  /// Mode modification : calcule les écritures à faire
  /// (`CharacterEditPlanner`) puis les enregistre, et revient sur la fiche.
  Future<void> _saveEdit(
    CharacterEditSession session,
    SummaryStepData data,
    String name,
  ) async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    _persistNameToDraft();
    final draft = ref.read(characterCreationDraftControllerProvider);
    final plan = CharacterEditPlanner.plan(
      snapshot: session.snapshot,
      original: session.originalDraft,
      edited: draft.copyWith(characterName: name),
      originalClass: session.originalClass,
      editedClass: data.classOption,
      originalBackground: session.originalBackground,
      editedBackground: data.backgroundOption,
      skillCatalog: data.skillCatalog,
      toolCatalog: data.toolCatalog,
      languageCatalog: data.languageCatalog,
      originalSpellCatalog: session.originalSpellCatalog,
      editedSpellCatalog: data.spellCatalog,
    );
    try {
      await ref
          .read(characterEditRepositoryProvider)
          .save(characterId: session.characterId, plan: plan);
      if (!mounted) return;
      ref.invalidate(characterDetailProvider(session.characterId));
      ref.invalidate(charactersProvider);
      final messenger = ScaffoldMessenger.of(context);
      finishCharacterEdit(context, ref);
      messenger.showSnackBar(
        const SnackBar(content: Text('Modifications enregistrées.')),
      );
    } on CharacterCreationFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = failure.localized(context);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Une erreur est survenue. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(summaryStepDataProvider);

    return Scaffold(
      body: dataAsync.when(
        data: (data) => Column(
          children: [
            _Header(
              onBack: _goBack,
              currentStep: 11,
              totalSteps: _totalSteps,
              onHelp: () =>
                  showStepHelpSheet(context, CreationStepHelp.summary),
            ),
            Expanded(child: _buildContent(data)),
          ],
        ),
        loading: () => Column(
          children: [
            _MinimalHeader(
              onBack: _goBack,
              onHelp: () =>
                  showStepHelpSheet(context, CreationStepHelp.summary),
            ),
            Expanded(
              child: CreationStatusBody(
                body: Center(
                  child: CircularProgressIndicator(color: AppColors.woodMedium),
                ),
                footer: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: DraftAutosaveFooter(
                    onAbandon: () => abandonCharacterCreation(context, ref),
                  ),
                ),
              ),
            ),
          ],
        ),
        error: (error, stackTrace) => Column(
          children: [
            _MinimalHeader(
              onBack: _goBack,
              onHelp: () =>
                  showStepHelpSheet(context, CreationStepHelp.summary),
            ),
            Expanded(
              child: CreationStatusBody(
                body: _ErrorState(
                  message: error is CharacterCreationFailure
                      ? error.localized(context)
                      : 'Impossible de charger le récapitulatif. Réessayez.',
                  // Invalide les providers *feuilles* plutôt que le seul
                  // `summaryStepDataProvider` — même bug déjà corrigé sur les
                  // étapes précédentes (voir leur documentation) : invalider
                  // seulement le provider combiné ne force pas un nouvel appel
                  // réseau sur celui des catalogues qui a échoué.
                  onRetry: () {
                    ref.invalidate(raceCatalogProvider);
                    ref.invalidate(classCatalogProvider);
                    ref.invalidate(backgroundCatalogProvider);
                    ref.invalidate(skillCatalogProvider);
                    ref.invalidate(toolCatalogProvider);
                    ref.invalidate(languageCatalogProvider);
                    ref.invalidate(itemCatalogProvider);
                    ref.invalidate(featCatalogProvider);
                    ref.invalidate(subclassChoiceCatalogProvider);
                    final classId = ref
                        .read(characterCreationDraftControllerProvider)
                        .classId;
                    if (classId != null) {
                      ref.invalidate(spellCatalogProvider(classId: classId));
                    }
                    ref.invalidate(summaryStepDataProvider);
                  },
                ),
                footer: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: DraftAutosaveFooter(
                    onAbandon: () => abandonCharacterCreation(context, ref),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(SummaryStepData data) {
    _data = data;
    final draft = ref.watch(characterCreationDraftControllerProvider);

    final editSession = ref.watch(characterEditSessionControllerProvider);
    // Mode modification : scores déjà finaux (voir `AbilityScoreStepScreen`).
    final finalAbilityScores = editSession != null
        ? draft.abilityScores ?? const <String, int>{}
        : FinalAbilityScoresResolver.resolve(
            baseScores: draft.abilityScores ?? const {},
            raceCatalog: data.raceCatalog,
            raceId: draft.raceId,
            subraceId: draft.subraceId,
            edition: draft.edition,
            racialBonusChoices: draft.racialBonusChoices,
          );

    final className = data.classOption.name;
    final spellsEditable = editSession?.canEditSpells ?? true;

    final subclassName = data.subclassName;

    // Ticket Project #7 PR 4/6 (volet A, `docs/spec-creation-niveau-n.md`
    // section 9) : classes du build (classe de départ EN PREMIER, puis les
    // classes additionnelles), uniquement en mode création (jamais en mode
    // modification — `editSession`, qui ne porte pas ces champs et a sa
    // propre fiche "Classe(s)" sur la vraie fiche personnage, hors de cet
    // assistant). Simplification assumée (signalée au chef de projet, voir
    // le rapport de la tâche) : le nom de sous-classe d'une classe
    // ADDITIONNELLE n'est pas résolu ici (contrairement à la classe de
    // départ, [subclassName] déjà résolu par `summaryStepData`) — seul
    // effet concret : la Résilience draconique (Ensorceleur, Lignage
    // draconique) ne majore pas l'aperçu des PV ci-dessous si l'Ensorceleur
    // est une classe ADDITIONNELLE du build (cas très marginal), alors que
    // la persistance réelle (`createCharacter`) la résout correctement pour
    // CHAQUE classe du build.
    final classBuilds = editSession != null
        ? const <DirectCreationClassBuild>[]
        : <DirectCreationClassBuild>[
            (
              className: data.classOption.name,
              hitDie: data.classOption.hitDie,
              subclassName: subclassName,
              level: draft.primaryClassLevel,
              isPrimary: true,
            ),
            for (final entry in draft.additionalClasses)
              (
                className:
                    _classNameFromCatalog(data.classCatalog, entry.classId) ??
                    'Classe #${entry.classId}',
                hitDie:
                    _classHitDieFromCatalog(data.classCatalog, entry.classId) ??
                    8,
                subclassName: null,
                level: entry.level,
                isPrimary: false,
              ),
          ];

    // Augmentations/dons (`draft.asiCardSelections`), bonus de maîtrise et PV
    // : appliqués uniquement en mode création (voir le commentaire
    // ci-dessus), avec la MÊME logique que `createCharacter` (voir
    // `domain/direct_creation_ability_score_planner.dart`), pour que
    // l'aperçu ne diverge jamais du personnage réellement créé.
    final asiCardItems = editSession != null
        ? const <AsiCardItem>[]
        : DirectCreationAsiStepPlanner.plan(
            draft: draft,
            classCatalog: data.classCatalog,
          );
    final chosenFeatIds = <String>{
      for (final item in asiCardItems)
        if (draft.asiCardSelections[item.cardKey]?.method ==
                AsiCardMethod.feat &&
            draft.asiCardSelections[item.cardKey]?.featId != null)
          '${draft.asiCardSelections[item.cardKey]!.featId}',
    };
    final featNamesById = <String, String>{
      for (final feat in data.feats)
        if (chosenFeatIds.contains('${feat.id}')) '${feat.id}': feat.name,
    };
    final abilityScorePlan = DirectCreationAbilityScorePlanner.apply(
      baseAbilityScores: finalAbilityScores,
      asiCardItems: asiCardItems,
      asiCardSelections: draft.asiCardSelections,
      featNamesById: featNamesById,
    );

    // Garde-fou RAW de multiclassage (`docs/regles-creation-niveau-n.md`
    // section 8.1, ticket Project #7 : correction du garde-fou central levé
    // par la PR 4/6 sans jamais être revérifié ailleurs dans l'assistant) —
    // calculé avec les scores FINAUX (bonus racial + dons/augmentations de
    // l'écran "Dons & augmentations" inclus, `abilityScorePlan.abilityScores`),
    // seul point du parcours où ils sont garantis connus (contrairement à
    // l'étape "Niveau", voir `ClassLevelRow.errorMessage`/`LevelStepScreen`).
    // `classBuilds` est toujours vide en mode modification (voir plus haut) :
    // `classesFailingMulticlassPrerequisite` retourne alors toujours une
    // liste vide (moins de 2 classes), sans effet sur ce mode. Même logique
    // revérifiée en défense en profondeur par
    // `CharacterCreationRepository.createCharacter`.
    final failingMulticlassClasses =
        DirectCreationMulticlassValidator.classesFailingMulticlassPrerequisite(
          classes: classBuilds,
          finalAbilityScores: abilityScorePlan.abilityScores,
        );
    final multiclassPrerequisiteMessage =
        DirectCreationMulticlassValidator.multiclassPrerequisiteFailureMessage(
          failingMulticlassClasses,
        );

    final totalAsiCount = asiCardItems.length;
    final proficiencyBonus = editSession != null
        ? null
        : ProficiencyBonusRules.forTotalLevel(draft.totalLevel);
    String? subraceNameForHpPreview;
    if (draft.subraceId != null) {
      for (final subrace in data.raceCatalog.subraces) {
        if (subrace.id == draft.subraceId) {
          subraceNameForHpPreview = subrace.name;
        }
      }
    }
    final maxHpPreview = editSession != null || classBuilds.isEmpty
        ? null
        : DirectCreationHitPointsCalculator.maxHp(
            classes: classBuilds,
            constitutionModifier: AbilityScoreRules.abilityModifier(
              abilityScorePlan.abilityScores['con'] ?? 10,
            ),
            subraceName: subraceNameForHpPreview,
            hasToughFeat: abilityScorePlan.hasToughFeat,
          );
    final hitDiceText = classBuilds.isEmpty
        ? null
        : DirectCreationHitDiceFormatter.format(classBuilds);

    // Résolution des noms de classe par `classes.id`, pour la ligne
    // "Classes" (même format, classe de départ en premier) et la boucle
    // "Sorts" généralisée ci-dessous.
    final classNameByIdMap = <int, String>{
      data.classOption.id: data.classOption.name,
      for (final entry in draft.additionalClasses)
        entry.classId:
            _classNameFromCatalog(data.classCatalog, entry.classId) ??
            'Classe #${entry.classId}',
    };

    // Ticket Project #7 PR 4/6 (section 5-6 de la spec visuelle) : boucle
    // "Sorts" généralisée (une ligne "Sorts — {Classe}" par classe lanceuse
    // du build, l'Occultiste inclus — `draft.multiclassSpellSelections`
    // couvre aussi ses sorts/cantrips "Arcanes mystiques" ordinaires, voir
    // `presentation/multiclass_spells_step_view.dart`), UNIQUEMENT si le
    // personnage a plus d'une classe ou un niveau > 1 — simplification
    // assumée (signalée au chef de projet) : même pour une seule classe
    // lanceuse à un niveau > 1, ces lignes utilisent le format généralisé
    // "Sorts — {Classe}" plutôt que l'ancien "Sorts mineurs"/"Sorts niveau
    // 1" (dont le quota ne serait de toute façon plus exact au-delà du
    // niveau 1, voir `domain/spellcasting_rules.dart`). Pour N == 1
    // mono-classe (cas majoritaire), comportement STRICTEMENT inchangé.
    final useGeneralizedSpellRows = editSession == null && draft.totalLevel > 1;
    final showCantripRow =
        !useGeneralizedSpellRows &&
        spellsEditable &&
        SpellcastingRules.cantripQuotaFor(className) > 0;
    final showLevelOneRow =
        !useGeneralizedSpellRows &&
        spellsEditable &&
        SpellcastingRules.levelOneSpellQuotaFor(className) > 0;
    final generalizedSpellRows = <({String title, String value})>[
      if (useGeneralizedSpellRows && spellsEditable)
        for (final entry in draft.multiclassSpellSelections.entries)
          (
            title:
                'Sorts — ${classNameByIdMap[entry.key] ?? 'Classe #${entry.key}'}',
            value:
                '${entry.value.cantrips.length + entry.value.spells.length} '
                'sélectionné(s)',
          ),
    ];

    // Octroi automatique de compétences par la race (ex. Satyre : Persuasion/
    // Représentation, jamais un choix) — fusionné ici avec `raceSkillChoices`
    // pour rester cohérent avec `createCharacter`, qui écrit les deux dans
    // `character_skill_proficiencies`/`character_race_choices`.
    RaceOption? raceOption;
    if (draft.raceId != null) {
      for (final race in data.raceCatalog.races) {
        if (race.id == draft.raceId) {
          raceOption = race;
          break;
        }
      }
    }

    final rows = <({String title, String value, int stepNumber})>[
      // Pas de ligne "Classe" dans ce récapitulatif (la classe n'apparaît que
      // dans l'en-tête) : la sous-classe ouvre donc la liste, avec le libellé
      // propre à la classe, et renvoie à l'étape 3 "Classe".
      if (draft.subclassId != null)
        (
          title: SubclassChoiceRules.titleFor(className),
          value: subclassName ?? SubclassChoiceRules.fallbackTitle,
          stepNumber: 3,
        ),
      // Ticket Project #7 PR 4/6, `docs/spec-creation-niveau-n.md` section 9
      // : nouvelles lignes, gardées même pour N == 1 par cohérence (voir la
      // note de la spec) — absentes en mode modification (`editSession`,
      // voir plus haut).
      if (editSession == null) ...[
        (
          title: 'Classes',
          value: [
            (className: data.classOption.name, level: draft.primaryClassLevel),
            for (final entry in draft.additionalClasses)
              (
                className: classNameByIdMap[entry.classId] ?? '',
                level: entry.level,
              ),
          ].map((entry) => '${entry.className} ${entry.level}').join(' / '),
          stepNumber: 4,
        ),
        (
          title: 'Niveau total',
          value: 'Niveau ${draft.totalLevel}',
          stepNumber: 4,
        ),
        // Lecture seule (pas d'icône crayon) : `stepNumber: -1` n'est jamais
        // atteignable par `_editStep`, voir [_SummaryRow]/`onTap`
        // ci-dessous, qui désactive le tap pour ces lignes calculées.
        (
          title: 'Bonus de maîtrise',
          value: '+${proficiencyBonus ?? 0}',
          stepNumber: -1,
        ),
        if (maxHpPreview != null)
          (
            title: 'Points de vie max',
            value: '$maxHpPreview PV',
            stepNumber: -1,
          ),
        if (hitDiceText != null)
          (title: 'Dés de vie', value: hitDiceText, stepNumber: -1),
        if (totalAsiCount > 0)
          (
            title: 'Dons & augmentations',
            value: '$totalAsiCount augmentation(s)',
            stepNumber: 6,
          ),
        // Ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md`
        // section 4 : nouvelles lignes du Groupe A (Manœuvres/Tirs
        // arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions),
        // une par classe du build qui déclenche effectivement une de ces 6
        // mécaniques (`data.classFeatureLoopItems`, résolution best-effort
        // — voir [summaryStepDataProvider]).
        for (final item in data.classFeatureLoopItems)
          if ((draft.classFeatureOptionChoices[item.classId] ?? const [])
              .isNotEmpty)
            (
              title: item.definition.title,
              value: _classFeatureSummaryValue(
                item.definition.kind,
                draft.classFeatureOptionChoices[item.classId]!.length,
              ),
              stepNumber: 4,
            ),
        // Invocations (Groupe B) : condition d'affichage = au moins une
        // invocation choisie (quota jamais partiellement atteint à ce
        // stade, l'écran dédié bloquant "Suivant" jusqu'au quota exact).
        if (draft.warlockInvocationChoices.isNotEmpty)
          (
            title: 'Invocations',
            value: '${draft.warlockInvocationChoices.length} invocation(s)',
            stepNumber: 8,
          ),
        // Expertise (Groupe C) : couvre AUSSI le niveau 1 du Roublard déjà
        // existant avant cette PR (décision du chef de projet du
        // 07/12/2026, section 4 de la spec visuelle) — noms des
        // compétences (et, le cas échéant, de la substitution outils de
        // voleur), jamais un simple compte.
        if (_expertiseSummaryNames(draft).isNotEmpty)
          (
            title: 'Expertise',
            value: _expertiseSummaryNames(draft).join(', '),
            stepNumber: 7,
          ),
      ],
      (
        title: 'Caractéristiques',
        value: _formatAbilityScores(finalAbilityScores),
        stepNumber: 6,
      ),
      (
        title: 'Compétences',
        value: SkillProficiencyResolver.resolveNames(
          classSkillNames: draft.classSkillChoices,
          backgroundSkillNames: data.backgroundOption.skillProficiencies,
          raceSkillNames: [
            ...draft.raceSkillChoices,
            ...?raceOption?.skillProficiencies,
          ],
        ).join(', '),
        stepNumber: 7,
      ),
      if (draft.classToolChoices.isNotEmpty || draft.raceToolChoices.isNotEmpty)
        (
          title: 'Outils',
          value: [
            ...draft.classToolChoices,
            ...draft.raceToolChoices,
          ].join(', '),
          stepNumber: 7,
        ),
      if (draft.backgroundLanguageChoices.isNotEmpty)
        (
          title: 'Langues',
          value: draft.backgroundLanguageChoices.join(', '),
          stepNumber: 7,
        ),
      if (showCantripRow)
        (
          title: 'Sorts mineurs',
          value: '${draft.classCantripChoices.length} sélectionné(s)',
          stepNumber: 8,
        ),
      if (showLevelOneRow)
        (
          title: 'Sorts niveau 1',
          value: '${draft.classLevelOneSpellChoices.length} sélectionné(s)',
          stepNumber: 8,
        ),
      for (final spellRow in generalizedSpellRows)
        (title: spellRow.title, value: spellRow.value, stepNumber: 8),
      // Mode modification : l'inventaire se gère depuis l'onglet Sac.
      if (editSession == null)
        (
          title: 'Équipement',
          value: _formatEquipmentSummary(draft, data),
          stepNumber: 9,
        ),
      (
        title: 'Histoire & portrait',
        value: _hasAnyAppearanceText(draft) ? 'Renseignés' : 'Non renseignés',
        stepNumber: 10,
      ),
    ];

    final trimmedName = _nameController.text.trim();
    // Bouton désactivé tant que le bandeau de prérequis de multiclassage
    // est affiché (`failingMulticlassClasses`, voir plus haut) — toujours
    // vide en mode modification/mono-classe, sans effet sur ces cas.
    final canSubmit =
        trimmedName.isNotEmpty &&
        !_isSubmitting &&
        failingMulticlassClasses.isEmpty;

    return SafeArea(
      top: false,
      child: CreationStepBody(
        listPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        items: [
          _NameFieldBlock(controller: _nameController, enabled: !_isSubmitting),
          const SizedBox(height: AppSpacing.md),
          _HeaderCard(
            portraitBytes: draft.portraitBytes,
            portraitUrl: editSession == null
                ? null
                : ref
                          .watch(
                            characterDetailProvider(editSession.characterId),
                          )
                          .value
                          ?.portraitUrl ??
                      editSession.snapshot.portraitUrl,
            name: trimmedName,
            subtitle: _formatHeaderSubtitle(draft, data),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            _SummaryRow(
              title: rows[i].title,
              value: rows[i].value,
              // Lignes calculées (`stepNumber: -1` — bonus de maîtrise/PV
              // max/dés de vie, ticket Project #7 PR 4/6) : jamais
              // d'icône crayon, voir `docs/spec-creation-niveau-n.md`
              // section 9 ("lecture seule, pas d'icône crayon — calculé").
              onTap: _isSubmitting || rows[i].stepNumber < 0
                  ? null
                  : () => _editStep(rows[i].stepNumber),
              showEditIcon: rows[i].stepNumber >= 0,
            ),
          ],
        ],
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            children: [
              // Bandeau de prérequis de multiclassage (voir
              // [failingMulticlassClasses] plus haut) : affiché dès que le
              // récapitulatif se construit, pas seulement après un essai de
              // validation — contrairement à [_errorMessage], jamais vidé
              // par un simple appui sur "Créer le personnage".
              if (multiclassPrerequisiteMessage.isNotEmpty) ...[
                AlertBanner(message: multiclassPrerequisiteMessage),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (_errorMessage != null) ...[
                AlertBanner(message: _errorMessage!),
                const SizedBox(height: AppSpacing.sm),
              ],
              InkWell(
                onTap: _isSubmitting ? null : _goBack,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    child: Text(
                      '‹ Retour',
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ).copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: editSession != null
                    ? 'Enregistrer les modifications'
                    : 'Créer le personnage',
                isLoading: _isSubmitting,
                onPressed: canSubmit ? _submit : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DraftAutosaveFooter(
                onAbandon: () => abandonCharacterCreation(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "For 16 · Dex 14 · ..." dans l'ordre canonique de
/// `ability_score_definitions.dart` — abréviations dupliquées depuis
/// `RaceSummaryFormatter._abilityAbbreviations` (privée, non réutilisable
/// telle quelle) plutôt que promues en constante partagée, même rationale de
/// duplication systématique que le reste de ce module (voir le commentaire
/// de classe de `RaceRowMapper`).
const Map<String, String> _abilityAbbreviations = {
  'str': 'For',
  'dex': 'Dex',
  'con': 'Con',
  'int': 'Int',
  'wis': 'Sag',
  'cha': 'Cha',
};

String _formatAbilityScores(Map<String, int> finalScores) {
  final parts = <String>[
    for (final definition in abilityScoreDefinitions)
      if (finalScores.containsKey(definition.key))
        '${_abilityAbbreviations[definition.key]} '
            '${finalScores[definition.key]}',
  ];
  return parts.join(' · ');
}

/// "{Race}{ (Sous-race)} · {Classe principale} · Niveau {N}", segments omis
/// proprement si non résolus (voir la spec visuelle). Une race personnalisée
/// (texte libre de l'étape 1, `raceCustomText`) compte comme "résolue" et
/// s'affiche telle quelle : décision prise faute de précision explicite du
/// brief sur ce cas, pour ne jamais laisser le segment race disparaître
/// silencieusement alors que le joueur a bien renseigné quelque chose à
/// l'étape 1.
///
/// Ticket Project #7 PR 4/6 : le segment classe ne liste QUE la classe de
/// départ ("classe principale"), jamais sa sous-classe ni les classes
/// additionnelles — déjà détaillées par la ligne "Classes" du récapitulatif
/// (`docs/spec-creation-niveau-n.md` section 9) — et "Niveau {N}" reflète
/// désormais `draft.totalLevel` plutôt que la constante "Niveau 1" d'avant
/// ce ticket (`draft.totalLevel` vaut toujours `1` en mode modification,
/// voir `editSession` : comportement strictement inchangé dans ce cas).
String _formatHeaderSubtitle(
  CharacterCreationDraft draft,
  SummaryStepData data,
) {
  String? raceSegment;
  if (draft.raceId != null) {
    for (final race in data.raceCatalog.races) {
      if (race.id == draft.raceId) {
        String? subraceName;
        if (draft.subraceId != null) {
          for (final subrace in data.raceCatalog.subraces) {
            if (subrace.id == draft.subraceId) {
              subraceName = subrace.name;
              break;
            }
          }
        }
        raceSegment = subraceName != null
            ? '${race.name} ($subraceName)'
            : race.name;
        break;
      }
    }
  } else if ((draft.raceCustomText?.trim().isNotEmpty) ?? false) {
    raceSegment = draft.raceCustomText!.trim();
  }

  final segments = [
    ?raceSegment,
    data.classOption.name,
    'Niveau ${draft.totalLevel}',
  ];
  return segments.join(' · ');
}

/// Nom de [classId] dans [classCatalog], `null` si absent — ticket Project
/// #7 PR 4/6, résolution des classes ADDITIONNELLES d'un build multiclasse
/// (mêmes nom/rationale que `data/character_creation_repository.dart
/// ::SupabaseCharacterCreationRepository._classNameFromCatalog`, dupliqué
/// ici plutôt que partagé — même convention que le reste de ce module).
String? _classNameFromCatalog(ClassCatalog classCatalog, int classId) {
  for (final option in classCatalog.classes) {
    if (option.id == classId) return option.name;
  }
  return null;
}

/// Même rationale que [_classNameFromCatalog], pour le dé de vie.
int? _classHitDieFromCatalog(ClassCatalog classCatalog, int classId) {
  for (final option in classCatalog.classes) {
    if (option.id == classId) return option.hitDie;
  }
  return null;
}

/// "Historique : {nom}" ou "Achat ({N} objets)" selon
/// `CharacterCreationDraft.equipmentChoiceTab` — voir la spec visuelle.
String _formatEquipmentSummary(
  CharacterCreationDraft draft,
  SummaryStepData data,
) {
  final tab = draft.equipmentChoiceTab ?? EquipmentChoiceTab.background;
  final classOption = ClassEquipmentOption.select(
    data.classOption.startingEquipment,
    draft.classEquipmentOption,
  );
  final base = tab == EquipmentChoiceTab.background
      ? 'Historique : ${data.backgroundOption.name}'
      : 'Achat (${draft.purchasedEquipment.length} objets)';
  return classOption == null
      ? base
      : 'Classe : option ${classOption.label} · $base';
}

/// `true` si au moins un des 9 champs texte de l'étape 8 est non-null (une
/// fois trim, un champ rempli puis entièrement effacé redevient déjà `null`
/// dans le brouillon — voir `CharacterCreationDraftController
/// .setAppearanceAndBackstory`, donc pas besoin de re-trim ici).
bool _hasAnyAppearanceText(CharacterCreationDraft draft) {
  final texts = <String?>[
    draft.appearanceText,
    draft.traitsText,
    draft.idealsText,
    draft.bondsText,
    draft.flawsText,
    draft.backstoryText,
    draft.alliesText,
    draft.featuresText,
    draft.treasureText,
  ];
  return texts.any((text) => text != null);
}

/// Libellé de la ligne "{titre}" du Groupe A (ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 4) — "{N} manœuvre(s)",
/// "{N} tir(s) arcanique(s)"... un libellé singulier/pluriel propre par
/// mécanique, jamais un simple "{N} sélectionné(s)" générique.
String _classFeatureSummaryValue(ClassFeatureMechanicKind kind, int count) {
  final noun = switch (kind) {
    ClassFeatureMechanicKind.maneuver => 'manœuvre(s)',
    ClassFeatureMechanicKind.arcaneShot => 'tir(s) arcanique(s)',
    ClassFeatureMechanicKind.rune => 'rune(s)',
    ClassFeatureMechanicKind.elementalDiscipline => 'discipline(s)',
    ClassFeatureMechanicKind.metamagic => 'option(s) de métamagie',
    ClassFeatureMechanicKind.infusion => 'infusion(s)',
  };
  return '$count $noun';
}

/// Noms des compétences en Expertise (ticket Project #7 PR 5/6, Groupe C) —
/// fusionne le niveau 1 du Roublard DÉJÀ existant avant cette PR
/// (`expertiseSkillChoices`) et le Groupe C (`expertiseLevelNSkillChoices`),
/// plus "Outils de voleur" si l'une des deux substitutions est active
/// (décision du chef de projet du 07/12/2026, section 4 de la spec
/// visuelle) — dédupliqué (`Set`) pour ne jamais afficher "Outils de
/// voleur" deux fois si les DEUX déclenchements (niveau 1 ET niveau >= 6)
/// l'utilisent.
List<String> _expertiseSummaryNames(CharacterCreationDraft draft) {
  return {
    ...draft.expertiseSkillChoices,
    ...draft.expertiseLevelNSkillChoices,
    if (draft.expertiseThievesToolsSubstitution ||
        draft.expertiseLevelNThievesToolsSubstitution)
      'Outils de voleur',
  }.toList();
}

/// Champ "Nom du personnage" en tête du contenu scrollable — reproduit
/// `_TextFieldBlock` de l'étape 8 (label 13/800 `textSecondary` majuscules,
/// thème `AppTheme.light.inputDecorationTheme` sans surcharge), mais
/// mono-ligne (pas de croissance libre comme les 9 champs texte de l'étape
/// 8) avec un texte d'aide discret sous le champ plutôt qu'un style
/// d'erreur — voir la documentation de classe de [SummaryStepScreen] pour le
/// rationale de cette désactivation douce plutôt qu'un message d'erreur.
class _NameFieldBlock extends StatelessWidget {
  const _NameFieldBlock({required this.controller, required this.enabled});

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NOM DU PERSONNAGE',
          style: AppTypography.body(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: controller,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            hintText: 'Ex. Halltesse Ambrelune',
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Requis pour retrouver facilement ton personnage',
          style: AppTypography.body(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

/// Carte d'en-tête : portrait (choisi à l'étape 8, vide sinon), nom saisi et
/// résumé race/classe/niveau — voir la spec visuelle.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.portraitBytes,
    this.portraitUrl,
    required this.name,
    required this.subtitle,
  });

  final Uint8List? portraitBytes;

  /// Portrait déjà enregistré (mode modification).
  final String? portraitUrl;
  final String name;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.goldEnd,
          width: AppBorders.cardEmphasis,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PortraitFrame(
            portraitUrl: portraitUrl,
            portraitBytes: portraitBytes,
            size: 64,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // Jamais `font.display` : c'est une donnée saisie, pas un
                  // titre décoratif — même exception déjà actée pour
                  // `CharacterCard.name`.
                  name.isEmpty ? 'Personnage sans nom' : name,
                  // Repli "Personnage sans nom" (avant toute saisie) rendu
                  // avec le même traitement que `hintStyle`
                  // (`app_theme.dart`, `InputDecorationTheme.hintStyle` :
                  // `textMuted`/poids normal) plutôt que le style plein d'un
                  // vrai nom déjà saisi — évite de laisser croire qu'un nom a
                  // déjà été renseigné (retour direction-artistique).
                  style: name.isEmpty
                      ? AppTypography.body(
                          fontSize: 16,
                          color: AppColors.textMuted,
                        )
                      : AppTypography.body(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTypography.body(
                    fontSize: 13,
                    color: AppColors.textSecondary,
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

/// Une ligne de résumé éditable — style visuel de `SelectableOptionTile` non
/// sélectionné, mais mise en page différente (titre à gauche, valeur à
/// droite, icône crayon) : voir la spec visuelle pour le rationale de ne pas
/// réutiliser `SelectableOptionTile` tel quel ici.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.title,
    required this.value,
    required this.onTap,
    this.showEditIcon = true,
  });

  final String title;
  final String value;
  final VoidCallback? onTap;

  /// `false` pour une ligne calculée/lecture seule (ticket Project #7 PR
  /// 4/6, `docs/spec-creation-niveau-n.md` section 9 : bonus de maîtrise/PV
  /// max/dés de vie) — masque l'icône crayon tout en gardant la même
  /// largeur de ligne (zone vide à la place, plutôt que de retirer
  /// l'espace, pour garder l'alignement des valeurs entre toutes les
  /// lignes du récapitulatif).
  final bool showEditIcon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.parchmentCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.woodLight,
              width: AppBorders.card,
            ),
          ),
          child: Row(
            children: [
              // Grande police (D192) : titre au-dessus de la valeur, sans
              // troncature (côte à côte, les deux ne tiennent pas sur 320 dp).
              if (AppTypography.isLargeText(context))
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        value,
                        style: AppTypography.body(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Text(
                  title,
                  style: AppTypography.body(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
              SizedBox(
                width: 44,
                height: 44,
                child: showEditIcon
                    ? const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.textMuted,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bandeau bois plein en tête d'écran, avec le titre d'étape et la barre de
/// progression — copié depuis `equipment_step_screen.dart`/
/// `appearance_and_backstory_step_screen.dart` (voir la documentation de
/// classe de [SummaryStepScreen]).
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.currentStep,
    required this.totalSteps,
    required this.onHelp,
  });

  final VoidCallback onBack;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.textOnWood,
                      ),
                    ),
                    const CreationModeTitle(),
                    const Spacer(),
                    IconButton(
                      onPressed: onHelp,
                      tooltip: 'Aide',
                      icon: const Icon(
                        Icons.help_outline,
                        color: AppColors.textOnWood,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // `Wrap` : à grande taille de police, « Étape N / M » passe sous le titre
                    // au lieu de déborder.
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          '11. Récapitulatif',
                          style: AppTypography.body(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOnWood,
                          ),
                        ),
                        Text(
                          'Étape $currentStep / $totalSteps',
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textOnWoodMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    StepProgressBar(
                      totalSteps: totalSteps,
                      currentStep: currentStep,
                    ),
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

/// Bandeau bois minimal (retour + "CRÉATION" uniquement), affiché pendant le
/// chargement/l'erreur — copie exacte du pattern des étapes précédentes.
class _MinimalHeader extends StatelessWidget {
  const _MinimalHeader({required this.onBack, required this.onHelp});

  final VoidCallback onBack;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.textOnWood,
                ),
              ),
              const CreationModeTitle(),
              const Spacer(),
              IconButton(
                onPressed: onHelp,
                tooltip: 'Aide',
                icon: const Icon(
                  Icons.help_outline,
                  color: AppColors.textOnWood,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
            SecondaryButton(label: 'Réessayer', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
