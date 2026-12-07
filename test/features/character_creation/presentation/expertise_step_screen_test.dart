// Tests de widget de l'écran fusionné "Expertise" (Roublard niveau >= 6 et/
// ou Barde, Groupe C) — ticket Project #7 PR 5/6
// (`docs/spec-choix-classe-avances.md` section 3).
//
// Même principe que les autres écrans de l'assistant : dépôt factice injecté
// via `overrideWithValue`, aucun appel réseau réel.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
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
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/expertise_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  ClassCatalog classCatalogToReturn = const ClassCatalog(classes: []);
  BackgroundCatalog backgroundCatalogToReturn = const BackgroundCatalog(
    backgrounds: [],
  );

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

  @override
  Future<RaceCatalog> fetchRaceCatalog() async =>
      const RaceCatalog(races: [], subraces: []);

  @override
  Future<ClassCatalog> fetchClassCatalog() async => classCatalogToReturn;

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() async =>
      backgroundCatalogToReturn;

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

const _roublard = ClassOption(
  id: 9,
  name: 'Roublard',
  description: '',
  hitDie: 8,
);
const _barde = ClassOption(id: 4, name: 'Barde', description: '', hitDie: 8);

const _background = BackgroundOption(
  id: 1,
  name: 'Criminel',
  skillProficiencies: ['Discrétion', 'Escroquerie'],
  featureName: '',
  featureDescription: '',
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..backgroundCatalogToReturn = const BackgroundCatalog(
        backgrounds: [_background],
      );
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/step-5',
      routes: [
        GoRoute(
          path: '/characters/new/step-5',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Compétences'))),
        ),
        GoRoute(
          path: '/characters/new/step-5/expertise',
          builder: (context, state) => const ExpertiseStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-7',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Équipement'))),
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

  Future<void> pumpExpertiseStep(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/step-5/expertise');
    await tester.pumpAndSettle();
  }

  testWidgets('Roublard niveau 5 (seuil 6 pas atteint) : redirige '
      'silencieusement vers Équipement', (tester) async {
    fakeRepository.classCatalogToReturn = const ClassCatalog(
      classes: [_roublard],
    );
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(
          const CharacterCreationDraft(
            classId: 9,
            primaryClassLevel: 5,
            backgroundId: 1,
          ),
        );

    await pumpExpertiseStep(tester);

    expect(find.text('Étape Équipement'), findsOneWidget);
    expect(find.text('7. Expertise'), findsNothing);
  });

  testWidgets(
    'Roublard niveau 6 : quota = 2, tuile substitution outils de voleur en '
    'tête, toggle écrit le brouillon, navigue vers Équipement',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_roublard],
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 9,
              primaryClassLevel: 6,
              backgroundId: 1,
              classSkillChoices: ['Acrobaties', 'Perception'],
            ),
          );

      await pumpExpertiseStep(tester);

      expect(find.text('7. Expertise'), findsOneWidget);
      expect(find.text('Maîtrise des outils de voleur'), findsOneWidget);
      expect(find.text('Discrétion'), findsOneWidget);
      expect(find.text('Acrobaties'), findsOneWidget);
      expect(find.text('0 / 2'), findsOneWidget);
      expect(nextEnabled(tester), isFalse);

      await tester.tap(find.text('Maîtrise des outils de voleur'));
      await tester.pumpAndSettle();
      expect(readDraft().expertiseLevelNThievesToolsSubstitution, isTrue);

      await tester.tap(find.text('Discrétion'));
      await tester.pumpAndSettle();

      expect(readDraft().expertiseLevelNSkillChoices, ['Discrétion']);
      expect(nextEnabled(tester), isTrue);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Équipement'), findsOneWidget);
    },
  );

  testWidgets(
    'multiclasse Roublard 6 / Barde 10 : quota combiné = 6, jamais la '
    'substitution outils de voleur pour les emplacements du Barde (RAW)',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_roublard, _barde],
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 9,
              primaryClassLevel: 6,
              backgroundId: 1,
              classSkillChoices: ['Acrobaties', 'Perception', 'Intimidation'],
              additionalClasses: [ClassLevelEntry(classId: 4, level: 10)],
            ),
          );

      await pumpExpertiseStep(tester);

      expect(find.text('0 / 6'), findsOneWidget);
      expect(find.text('Maîtrise des outils de voleur'), findsOneWidget);
    },
  );
}
