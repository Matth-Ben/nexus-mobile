// Tests de widget de la nouvelle étape "Niveau" (4/11) — ticket Project #7
// "Créer des personnages de niveau supérieur à 1 (assistant de création)".
//
// Fondations uniquement (voir la doc de classe de `LevelStepScreen`) :
// seul `totalLevel == 1` peut atteindre "Suivant" à ce stade — ces tests
// vérifient la mécanique interactive (stepper, répartition par classe,
// ajout/retrait de classe, classe de départ) sans jamais prétendre que
// l'assistant sait déjà construire un personnage de niveau > 1 de bout en
// bout.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/character_creation/data/subclass_choice_repository.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/add_class_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/level_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/multiclass_choice_loop_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/subclass_choice_providers.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async => const [];

  @override
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) async => const [];

  @override
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog() async =>
      const [];

  ClassCatalog? catalogToReturn;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async =>
      const RaceCatalog(races: [], subraces: []);

  @override
  Future<ClassCatalog> fetchClassCatalog() async =>
      catalogToReturn ?? const ClassCatalog(classes: []);

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() async =>
      const BackgroundCatalog(backgrounds: []);

  @override
  Future<ToolCatalog> fetchToolCatalog() async => const ToolCatalog(tools: []);

  @override
  Future<LanguageCatalog> fetchLanguageCatalog() async =>
      const LanguageCatalog(languages: []);

  @override
  Future<SpellCatalog> fetchSpellCatalog({required int classId}) async =>
      const SpellCatalog(spells: []);

  @override
  Future<ItemCatalog> fetchItemCatalog() async => const ItemCatalog(items: []);

  @override
  Future<SkillCatalog> fetchSkillCatalog() async =>
      const SkillCatalog(skills: []);

  @override
  Future<AlignmentCatalog> fetchAlignmentCatalog() async =>
      const AlignmentCatalog(alignments: []);

  @override
  Future<SubclassCatalog> fetchSubclassCatalog() async =>
      const SubclassCatalog(subclasses: []);

  @override
  Future<String> createCharacter({
    required CharacterCreationDraft draft,
    required String characterName,
    required RaceCatalog raceCatalog,
    required ClassOption classOption,
    required BackgroundOption backgroundOption,
    required SkillCatalog skillCatalog,
    required ToolCatalog toolCatalog,
    required LanguageCatalog languageCatalog,
    required SpellCatalog spellCatalog,
    required ItemCatalog itemCatalog,
    ClassCatalog classCatalog = const ClassCatalog(classes: []),
  }) async => throw UnimplementedError();
}

/// Catalogue de sous-classes TOUJOURS vide : aucun des deux tests qui
/// atteignent `MulticlassChoiceLoopScreen` (ticket Project #7 PR 2/6) ne
/// porte de classe concernée par un choix de sous-classe à N'IMPORTE QUEL
/// niveau — même rationale que `fetchSubclassCatalog` ci-dessus
/// (`SubclassCatalog`, API DIFFÉRENTE, pas `SubclassChoiceCatalog`).
class _FakeSubclassChoiceRepository implements SubclassChoiceRepository {
  @override
  Future<SubclassChoiceCatalog> fetchLevelOneSubclassChoices() async =>
      const SubclassChoiceCatalog(optionsByClassId: {});

  @override
  Future<SubclassChoiceCatalog> fetchSubclassChoices() async =>
      const SubclassChoiceCatalog(optionsByClassId: {});
}

const _guerrier = ClassOption(
  id: 1,
  name: 'Guerrier',
  description: 'Maître du combat.',
  hitDie: 10,
);

const _roublard = ClassOption(
  id: 2,
  name: 'Roublard',
  description: 'Discret et habile.',
  hitDie: 8,
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..catalogToReturn = const ClassCatalog(classes: [_guerrier, _roublard]);
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
        subclassChoiceRepositoryProvider.overrideWithValue(
          _FakeSubclassChoiceRepository(),
        ),
      ],
    );
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .setClass(classId: 1);
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/level',
      routes: [
        GoRoute(
          path: '/characters/new/level',
          builder: (context, state) => const LevelStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/level/add-class',
          builder: (context, state) => const AddClassStepScreen(),
        ),
        GoRoute(
          // Ticket Project #7 PR 2/6 : `LevelStepScreen._submit` pousse
          // désormais cette route plutôt que directement "Historique" —
          // écran RÉEL (pas un stub), pour exercer sa redirection
          // silencieuse (aucun élément en attente, voir sa doc de classe)
          // jusqu'à "Étape suivante" ci-dessous.
          path: '/characters/new/level/class-choices',
          builder: (context, state) => const MulticlassChoiceLoopScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-3',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape suivante'))),
        ),
      ],
    );
    return router;
  }

  Widget buildTestWidget() => UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: buildTestRouter()),
  );

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
      null;

  // Même rationale que `summary_step_screen_test.dart` : la `ListView` de
  // `CreationStepBody` ne construit que les éléments visibles — une fois la
  // section "Répartition par classe" et son bouton "+ Ajouter une classe"
  // affichés, le contenu dépasse la hauteur par défaut du banc de test.
  void growTestViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  // Cible un `StepperButton` précis par son libellé d'accessibilité
  // (plutôt que par icône : plusieurs `StepperCounter` coexistent à l'écran
  // dès que la section "Répartition par classe" apparaît) — même rationale
  // que `level_step_screen_gate_bypass_test.dart`.
  Finder stepperButton(String semanticLabel) => find.byWidgetPredicate(
    (widget) =>
        widget is StepperButton && widget.semanticLabel == semanticLabel,
  );

  // "+ Ajouter une classe" est désactivé tant qu'aucune place n'est
  // disponible (allocated == totalLevel, garde-fou bug QA ticket Project #7
  // PR #322) : la classe de départ absorbe tout le niveau total dès qu'il
  // dépasse 1 (section 8), donc il faut d'abord lui rendre un niveau avant
  // de pouvoir ajouter une classe additionnelle.
  Future<void> freeOneLevelFromPrimaryClass(WidgetTester tester) async {
    await tester.tap(stepperButton('Diminuer le niveau de Guerrier'));
    await tester.pumpAndSettle();
  }

  testWidgets('niveau 1 par défaut : aucune section "Répartition par classe", '
      '"Suivant" actif, navigue vers "Historique"', (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('RÉPARTITION PAR CLASSE'), findsNothing);
    expect(nextEnabled(tester), isTrue);

    await tester.tap(find.text('SUIVANT'));
    await tester.pumpAndSettle();

    expect(find.text('Étape suivante'), findsOneWidget);
  });

  testWidgets(
    'augmenter le niveau total à 5 affiche la répartition par classe — '
    '"Suivant" reste actif (ticket Project #7 PR 4/6 : garde-fou levé, '
    'mono-classe toujours entièrement alloué par construction)',
    (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byIcon(Icons.add).first);
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('5'), findsWidgets);
      expect(find.text('RÉPARTITION PAR CLASSE'), findsOneWidget);
      expect(find.text('5 / 5 niveaux répartis'), findsOneWidget);
      expect(find.text('Guerrier'), findsOneWidget);
      expect(nextEnabled(tester), isTrue);
      expect(readDraft().totalLevel, 5);
      // Mono-classe : la classe de départ absorbe tout le niveau sans
      // action supplémentaire (spec section 8).
      expect(readDraft().primaryClassLevel, 5);
    },
  );

  testWidgets(
    'revenir à 1 fait disparaître la répartition et réactive "Suivant"',
    (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      expect(find.text('RÉPARTITION PAR CLASSE'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.remove).first);
      await tester.pumpAndSettle();

      expect(find.text('RÉPARTITION PAR CLASSE'), findsNothing);
      expect(nextEnabled(tester), isTrue);
    },
  );

  testWidgets('"+ Ajouter une classe" ouvre un écran filtré (sans la classe de '
      'départ), et l\'ajout crée une nouvelle ligne au niveau 1', (
    tester,
  ) async {
    growTestViewport(tester);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await freeOneLevelFromPrimaryClass(tester);

    await tester.tap(find.text('+ AJOUTER UNE CLASSE'));
    await tester.pumpAndSettle();

    // Le Guerrier (classe de départ) n'est pas proposé à nouveau.
    expect(find.text('Guerrier'), findsNothing);
    expect(find.text('Roublard'), findsOneWidget);

    await tester.tap(find.text('Roublard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AJOUTER'));
    await tester.pumpAndSettle();

    expect(readDraft().additionalClasses, hasLength(1));
    expect(readDraft().additionalClasses.single.classId, 2);
    expect(readDraft().additionalClasses.single.level, 1);
    expect(find.text('Roublard'), findsOneWidget);
  });

  testWidgets(
    'le radio "Classe de départ" d\'une classe additionnelle échange sa '
    'désignation avec la classe de départ actuelle',
    (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      await freeOneLevelFromPrimaryClass(tester);
      await tester.tap(find.text('+ AJOUTER UNE CLASSE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Roublard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AJOUTER'));
      await tester.pumpAndSettle();

      expect(readDraft().classId, 1);
      expect(readDraft().additionalClasses.single.classId, 2);

      await tester.tap(find.text('Classe de départ').last);
      await tester.pumpAndSettle();

      expect(readDraft().classId, 2);
      expect(readDraft().additionalClasses.single.classId, 1);
    },
  );

  testWidgets(
    'l\'icône corbeille retire une classe additionnelle ; la classe de '
    'départ n\'en a pas',
    (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      await freeOneLevelFromPrimaryClass(tester);
      await tester.tap(find.text('+ AJOUTER UNE CLASSE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Roublard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AJOUTER'));
      await tester.pumpAndSettle();

      // Une seule icône corbeille (celle de la classe additionnelle).
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(readDraft().additionalClasses, isEmpty);
      expect(find.text('Roublard'), findsNothing);
    },
  );
}
