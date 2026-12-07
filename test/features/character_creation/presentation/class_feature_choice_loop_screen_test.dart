// Tests de widget de la boucle généralisée "Groupe A" (Manœuvres/Tirs
// arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions) — ticket
// Project #7 PR 5/6 (`docs/spec-choix-classe-avances.md` section 1).
//
// Même principe que `multiclass_choice_loop_screen_test.dart` : dépôts
// factices injectés via `overrideWithValue`, aucun appel réseau réel.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/data/subclass_choice_repository.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_option.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/class_feature_choice_loop_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/subclass_choice_providers.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  ClassCatalog catalogToReturn = const ClassCatalog(classes: []);

  /// Clé `'$optionType:$classId:$subclassId'` -> options renvoyées.
  Map<String, List<ClassFeatureOption>> classFeatureOptionsByKey = const {};

  @override
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) async =>
      classFeatureOptionsByKey['$optionType:$classId:$subclassId'] ?? const [];

  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async => const [];

  @override
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog() async =>
      const [];

  @override
  Future<RaceCatalog> fetchRaceCatalog() async =>
      const RaceCatalog(races: [], subraces: []);

  @override
  Future<ClassCatalog> fetchClassCatalog() async => catalogToReturn;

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

class _FakeSubclassChoiceRepository implements SubclassChoiceRepository {
  SubclassChoiceCatalog anyLevelCatalog = const SubclassChoiceCatalog(
    optionsByClassId: {},
  );

  @override
  Future<SubclassChoiceCatalog> fetchLevelOneSubclassChoices() async =>
      const SubclassChoiceCatalog(optionsByClassId: {});

  @override
  Future<SubclassChoiceCatalog> fetchSubclassChoices() async => anyLevelCatalog;
}

const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _artificier = ClassOption(
  id: 13,
  name: 'Artificier',
  description: '',
  hitDie: 8,
);

const _maitreDeGuerre = SubclassChoiceOption(id: 50, name: 'Maître de guerre');

const _parade = ClassFeatureOption(id: 1, name: 'Parade', description: '');
const _attaqueDesarmante = ClassFeatureOption(
  id: 2,
  name: 'Attaque désarmante',
  description: '',
);
const _ruseDeGuerre = ClassFeatureOption(
  id: 3,
  name: 'Ruse de guerre',
  description: '',
);

const _priseDeForce = ClassFeatureOption(
  id: 10,
  name: 'Botte réplique',
  description: '',
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late _FakeSubclassChoiceRepository fakeSubclassRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository();
    fakeSubclassRepository = _FakeSubclassChoiceRepository();
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
        subclassChoiceRepositoryProvider.overrideWithValue(
          fakeSubclassRepository,
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/level/class-choices',
      routes: [
        GoRoute(
          path: '/characters/new/level/class-choices',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Boucle sous-classe'))),
        ),
        GoRoute(
          path: '/characters/new/level/class-features',
          builder: (context, state) => const ClassFeatureChoiceLoopScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-3',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Historique'))),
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

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
      null;

  Future<void> pumpLoopScreen(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/level/class-features');
    await tester.pumpAndSettle();
  }

  testWidgets('mono-classe sans aucune des 6 mécaniques : redirige '
      'silencieusement vers "Historique", jamais affiché', (tester) async {
    fakeRepository.catalogToReturn = const ClassCatalog(classes: [_guerrier]);
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(
          const CharacterCreationDraft(classId: 5, primaryClassLevel: 1),
        );

    await pumpLoopScreen(tester);

    expect(find.text('Étape Historique'), findsOneWidget);
    expect(find.text('4. Manœuvres'), findsNothing);
  });

  testWidgets(
    'Guerrier Maître de guerre niveau 7 : écran "Manœuvres", quota = 5, '
    'jamais de badge (une seule itération)',
    (tester) async {
      fakeRepository.catalogToReturn = const ClassCatalog(classes: [_guerrier]);
      fakeRepository.classFeatureOptionsByKey = {
        'manoeuvre:null:50': [_parade, _attaqueDesarmante, _ruseDeGuerre],
      };
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          5: [_maitreDeGuerre],
        },
        availableFromLevelByClassId: {5: 3},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 5,
              subclassId: 50,
              primaryClassLevel: 7,
            ),
          );

      await pumpLoopScreen(tester);

      expect(find.text('4. Manœuvres'), findsOneWidget);
      expect(find.textContaining('Classe'), findsNothing);
      expect(find.text('Parade'), findsOneWidget);
      expect(find.text('Attaque désarmante'), findsOneWidget);
      expect(find.text('Ruse de guerre'), findsOneWidget);
      // Quota RAW = 5 mais seulement 3 options au catalogue (défensif) :
      // le quota AFFICHÉ est plafonné au nombre de candidats disponibles
      // (voir `_ItemBody._loadedBody`), donc "0 / 3" dès le départ.
      expect(find.text('0 / 3'), findsOneWidget);
      expect(nextEnabled(tester), isFalse);
      await tester.tap(find.text('Parade'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Attaque désarmante'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ruse de guerre'));
      await tester.pumpAndSettle();

      expect(find.text('3 / 3'), findsOneWidget);
      expect(nextEnabled(tester), isTrue);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(
        readDraft().classFeatureOptionChoices[5],
        containsAll(['Parade', 'Attaque désarmante', 'Ruse de guerre']),
      );
      expect(find.text('Étape Historique'), findsOneWidget);
    },
  );

  testWidgets(
    'build à 2 classes déclenchant chacune une mécanique du Groupe A : '
    'badge "Classe 1 sur 2" puis "2 sur 2"',
    (tester) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_guerrier, _artificier],
      );
      fakeRepository.classFeatureOptionsByKey = {
        'manoeuvre:null:50': [_parade],
        'infusion:13:null': [_priseDeForce],
      };
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          5: [_maitreDeGuerre],
        },
        availableFromLevelByClassId: {5: 3},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 5,
              subclassId: 50,
              primaryClassLevel: 3,
              additionalClasses: [ClassLevelEntry(classId: 13, level: 2)],
            ),
          );

      await pumpLoopScreen(tester);

      expect(find.textContaining('Classe 1 sur 2'), findsOneWidget);
      expect(find.text('Parade'), findsOneWidget);

      await tester.tap(find.text('Parade'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().classFeatureOptionChoices[5], ['Parade']);
      expect(find.textContaining('Classe 2 sur 2'), findsOneWidget);
      expect(find.text('Botte réplique'), findsOneWidget);

      await tester.tap(find.text('Botte réplique'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().classFeatureOptionChoices[13], ['Botte réplique']);
      expect(find.text('Étape Historique'), findsOneWidget);
    },
  );
}
