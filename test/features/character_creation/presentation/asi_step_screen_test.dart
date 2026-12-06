// Tests de widget de l'écran "Dons & augmentations" — ticket Project #7 PR
// 3/6 (`docs/spec-creation-niveau-n.md` section 4).
//
// Même principe que les autres écrans de l'assistant : dépôt factice injecté
// via `overrideWithValue`, aucun appel réseau réel.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/asi_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  ClassCatalog classCatalogToReturn = const ClassCatalog(classes: []);
  RaceCatalog raceCatalogToReturn = const RaceCatalog(races: [], subraces: []);
  List<LevelUpFeatOption> featCatalogToReturn = const [];

  @override
  Future<ClassCatalog> fetchClassCatalog() async => classCatalogToReturn;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async => raceCatalogToReturn;

  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async =>
      featCatalogToReturn;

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
  }) async => throw UnimplementedError();
}

const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _roublard = ClassOption(
  id: 9,
  name: 'Roublard',
  description: '',
  hitDie: 8,
);

const _tough = LevelUpFeatOption(
  id: 1,
  name: 'Robuste physiquement',
  description: 'Don robuste.',
);
const _actor = LevelUpFeatOption(
  id: 2,
  name: 'Acteur',
  description: 'Don acteur.',
  increasableAbilities: ['cha'],
);
const _resilient = LevelUpFeatOption(
  id: 3,
  name: 'Résilient',
  description: 'Don résilient.',
  increasableAbilities: ['str', 'dex', 'con', 'int', 'wis', 'cha'],
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..classCatalogToReturn = const ClassCatalog(
        classes: [_guerrier, _roublard],
      )
      ..featCatalogToReturn = const [_tough, _actor, _resilient];
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/step-4',
      routes: [
        GoRoute(
          path: '/characters/new/step-4',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Étape Caractéristiques')),
          ),
        ),
        GoRoute(
          path: '/characters/new/asi',
          builder: (context, state) => const AsiStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-5',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape suivante'))),
        ),
      ],
    );
    return router;
  }

  Widget buildTestWidget() {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: buildTestRouter()),
    );
  }

  void setDraft(CharacterCreationDraft draft) {
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(draft);
  }

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
      null;

  Future<void> pumpAsiStep(WidgetTester tester) async {
    // Surface agrandie en hauteur (même rationale que
    // `ability_score_step_screen_test.dart`) : plusieurs cartes empilées ne
    // tiennent pas toutes dans la hauteur par défaut (~600 logiques), ce qui
    // ferait manquer certaines à `find.text(...)` (`ListView` ne construit
    // que les éléments visibles).
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/asi');
    await tester.pumpAndSettle();
  }

  const baseScores = {
    'str': 16,
    'dex': 10,
    'con': 14,
    'int': 8,
    'wis': 10,
    'cha': 10,
  };

  testWidgets(
    'aucune carte (0 ASI) : redirige silencieusement vers l\'étape suivante, '
    'jamais affiché',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 1,
          totalLevel: 1,
          abilityScores: baseScores,
        ),
      );

      await pumpAsiStep(tester);

      expect(find.text('Étape suivante'), findsOneWidget);
      expect(find.text('6. Dons & augmentations'), findsNothing);
    },
  );

  testWidgets(
    'une seule carte (niveau 4) : titre correct, bandeau toujours "Étape 6 '
    '/ 11", "Suivant" désactivé tant que le budget de 2 points n\'est pas '
    'entièrement réparti',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 4,
          totalLevel: 4,
          abilityScores: baseScores,
        ),
      );

      await pumpAsiStep(tester);

      expect(find.text('6. Dons & augmentations'), findsOneWidget);
      expect(find.text('Étape 6 / 11'), findsOneWidget);
      expect(
        find.text('Augmentation n°1 — Guerrier (niveau 4)'),
        findsOneWidget,
      );
      expect(nextEnabled(tester), isFalse);
    },
  );

  testWidgets(
    'mode allocation : répartir +2 sur une seule caractéristique active '
    '"Suivant" et écrit la sélection dans le brouillon',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 4,
          totalLevel: 4,
          abilityScores: baseScores,
        ),
      );

      await pumpAsiStep(tester);

      final plusButtons = find.descendant(
        of: find.ancestor(
          of: find.text('DEXTÉRITÉ'),
          matching: find.byType(Row),
        ),
        matching: find.byIcon(Icons.add),
      );
      await tester.tap(plusButtons);
      await tester.pumpAndSettle();
      await tester.tap(plusButtons);
      await tester.pumpAndSettle();

      expect(find.text('Tous les points sont répartis.'), findsOneWidget);
      expect(nextEnabled(tester), isTrue);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape suivante'), findsOneWidget);
      final selection = readDraft().asiCardSelections['5:4'];
      expect(selection, isNotNull);
      expect(selection!.abilityAllocations, {'dex': 2});
    },
  );

  testWidgets('mode don : un don sans augmentation de caractéristique suffit à '
      'compléter la carte', (tester) async {
    setDraft(
      const CharacterCreationDraft(
        classId: 5,
        primaryClassLevel: 4,
        totalLevel: 4,
        abilityScores: baseScores,
      ),
    );

    await pumpAsiStep(tester);

    await tester.tap(find.text('CHOISIR UN DON'));
    await tester.pumpAndSettle();

    expect(nextEnabled(tester), isFalse);

    await tester.tap(find.text('Robuste physiquement'));
    await tester.pumpAndSettle();

    expect(nextEnabled(tester), isTrue);

    await tester.tap(find.text('SUIVANT'));
    await tester.pumpAndSettle();

    final selection = readDraft().asiCardSelections['5:4'];
    expect(selection!.featId, 1);
    expect(selection.featAbility, isNull);
  });

  testWidgets(
    'mode don : un demi-don à une seule caractéristique possible se résout '
    'automatiquement, sans choix supplémentaire à faire',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 4,
          totalLevel: 4,
          abilityScores: baseScores,
        ),
      );

      await pumpAsiStep(tester);

      await tester.tap(find.text('CHOISIR UN DON'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Acteur'));
      await tester.pumpAndSettle();

      expect(nextEnabled(tester), isTrue);
      final selection = readDraft().asiCardSelections['5:4'];
      expect(selection!.featAbility, 'cha');
    },
  );

  testWidgets(
    'mode don : un demi-don à plusieurs caractéristiques possibles reste '
    'incomplet tant que le joueur ne choisit pas explicitement laquelle',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 4,
          totalLevel: 4,
          abilityScores: baseScores,
        ),
      );

      await pumpAsiStep(tester);

      await tester.tap(find.text('CHOISIR UN DON'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Résilient'));
      await tester.pumpAndSettle();

      expect(nextEnabled(tester), isFalse);
      expect(
        find.text('Caractéristique augmentée par Résilient (+1) :'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Sagesse'));
      await tester.pumpAndSettle();

      expect(nextEnabled(tester), isTrue);
      final selection = readDraft().asiCardSelections['5:4'];
      expect(selection!.featAbility, 'wis');
    },
  );

  testWidgets(
    'plafond à 20 : le bouton "+" se désactive dès que la caractéristique '
    'atteindrait 21, jamais de blocage du reste de la carte',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 4,
          totalLevel: 4,
          abilityScores: {
            'str': 19,
            'dex': 10,
            'con': 10,
            'int': 10,
            'wis': 10,
            'cha': 10,
          },
        ),
      );

      await pumpAsiStep(tester);

      final forceRow = find.ancestor(
        of: find.text('FORCE'),
        matching: find.byType(Row),
      );
      final forcePlus = find.descendant(
        of: forceRow,
        matching: find.byIcon(Icons.add),
      );

      await tester.tap(forcePlus);
      await tester.pumpAndSettle();
      // 19 + 1 = 20 : encore un point disponible dans le budget, mais le
      // bouton "+" de Force doit être désactivé (dépasserait 20).
      final stepper = tester.widget<StepperCounter>(
        find.descendant(of: forceRow, matching: find.byType(StepperCounter)),
      );
      expect(stepper.onIncrement, isNull);
    },
  );

  testWidgets(
    'multiclassage : 2 cartes (Guerrier niveau 4, Roublard niveau 4), '
    '"Suivant" désactivé tant que les DEUX cartes ne sont pas complètes',
    (tester) async {
      setDraft(
        const CharacterCreationDraft(
          classId: 5,
          primaryClassLevel: 4,
          totalLevel: 8,
          abilityScores: baseScores,
          additionalClasses: [ClassLevelEntry(classId: 9, level: 4)],
        ),
      );

      await pumpAsiStep(tester);

      expect(
        find.text('Augmentation n°1 — Guerrier (niveau 4)'),
        findsOneWidget,
      );
      expect(
        find.text('Augmentation n°2 — Roublard (niveau 4)'),
        findsOneWidget,
      );
      expect(nextEnabled(tester), isFalse);
    },
  );

  testWidgets('"Retour" dépile vers l\'étape précédente', (tester) async {
    setDraft(
      const CharacterCreationDraft(
        classId: 5,
        primaryClassLevel: 4,
        totalLevel: 4,
        abilityScores: baseScores,
      ),
    );

    await pumpAsiStep(tester);

    await tester.tap(find.text('RETOUR'));
    await tester.pumpAndSettle();

    expect(find.text('Étape Caractéristiques'), findsOneWidget);
  });
}
