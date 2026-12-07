// Tests de widget de l'écran dédié "Invocations" (Occultiste, Groupe B) —
// ticket Project #7 PR 5/6 (`docs/spec-choix-classe-avances.md` section 2).
//
// Même principe que les autres écrans de l'assistant : dépôt factice injecté
// via `overrideWithValue`, aucun appel réseau réel. Poussé directement
// (plutôt que via toute la boucle `MulticlassSpellsStepView`, déjà testée
// séparément) : seul le comportement propre à `InvocationsStepScreen` est
// vérifié ici.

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
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/invocations_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/characters/domain/invocation_prerequisites.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  ClassCatalog classCatalogToReturn = const ClassCatalog(classes: []);
  Map<int, SpellCatalog> spellCatalogsByClassId = {};
  List<LevelUpInvocationOption> invocationCatalogToReturn = const [];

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
      invocationCatalogToReturn;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async =>
      const RaceCatalog(races: [], subraces: []);

  @override
  Future<ClassCatalog> fetchClassCatalog() async => classCatalogToReturn;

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
      spellCatalogsByClassId[classId] ?? const SpellCatalog(spells: []);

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

const _occultiste = ClassOption(
  id: 7,
  name: 'Occultiste',
  description: '',
  hitDie: 8,
);

SpellOption _spell(int id, String name) => SpellOption(
  id: id,
  name: name,
  level: 0,
  school: 'Évocation',
  castingTime: '1 action',
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..classCatalogToReturn = const ClassCatalog(classes: [_occultiste]);
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/step-6',
      routes: [
        GoRoute(
          path: '/characters/new/step-6',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Sorts'))),
        ),
        GoRoute(
          path: '/characters/new/step-6/invocations',
          builder: (context, state) => const InvocationsStepScreen(),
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

  Future<void> pumpInvocationsStep(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/step-6/invocations');
    await tester.pumpAndSettle();
  }

  testWidgets('Occultiste niveau 1 (quota nul, aucune classe concernée) : '
      'redirige silencieusement vers Équipement', (tester) async {
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(
          const CharacterCreationDraft(classId: 7, primaryClassLevel: 1),
        );

    await pumpInvocationsStep(tester);

    expect(find.text('Étape Équipement'), findsOneWidget);
    expect(find.text('8. Invocations'), findsNothing);
  });

  testWidgets('Occultiste niveau 9 : quota = 5, toggle jusqu\'au quota, écrit '
      'warlockInvocationChoices, navigue vers Équipement', (tester) async {
    fakeRepository.invocationCatalogToReturn = const [
      LevelUpInvocationOption(
        id: 1,
        name: 'Vue dans les ténèbres',
        description: '',
      ),
      LevelUpInvocationOption(id: 2, name: 'Pacte agile', description: ''),
      LevelUpInvocationOption(
        id: 3,
        name: 'Maître des malédictions',
        description: '',
      ),
    ];
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(
          const CharacterCreationDraft(
            classId: 7,
            totalLevel: 9,
            primaryClassLevel: 9,
            warlockPactKey: 'lame',
          ),
        );

    await pumpInvocationsStep(tester);

    expect(find.text('8. Invocations'), findsOneWidget);
    expect(find.text('Vue dans les ténèbres'), findsOneWidget);
    // Quota RAW = 5 mais seulement 3 candidats fournis : quota affiché
    // plafonné (même garde défensive que le Groupe A).
    expect(find.text('0 / 3'), findsOneWidget);
    expect(nextEnabled(tester), isFalse);

    await tester.tap(find.text('Vue dans les ténèbres'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pacte agile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maître des malédictions'));
    await tester.pumpAndSettle();

    expect(nextEnabled(tester), isTrue);
    expect(
      readDraft().warlockInvocationChoices,
      containsAll([
        'Vue dans les ténèbres',
        'Pacte agile',
        'Maître des malédictions',
      ]),
    );

    await tester.tap(find.text('SUIVANT'));
    await tester.pumpAndSettle();

    expect(find.text('Étape Équipement'), findsOneWidget);
  });

  testWidgets(
    'invocation avec prérequis de niveau non satisfait : affichée mais '
    'désactivée, raison affichée en sous-titre',
    (tester) async {
      fakeRepository.spellCatalogsByClassId = {
        7: SpellCatalog(spells: [_spell(1, 'Décharge occulte')]),
      };
      fakeRepository.invocationCatalogToReturn = const [
        LevelUpInvocationOption(
          id: 1,
          name: 'Lanceur de sorts aguerri',
          description: '',
          prerequisites: InvocationPrerequisites(level: 12),
        ),
      ];
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 7,
              totalLevel: 5,
              primaryClassLevel: 5,
              warlockPactKey: 'lame',
            ),
          );

      await pumpInvocationsStep(tester);

      expect(find.text('Lanceur de sorts aguerri'), findsOneWidget);
      expect(find.text('Niveau 12 requis'), findsOneWidget);

      await tester.tap(find.text('Lanceur de sorts aguerri'));
      await tester.pumpAndSettle();

      expect(
        readDraft().warlockInvocationChoices,
        isEmpty,
        reason: 'une invocation inéligible ne doit jamais être sélectionnable',
      );
    },
  );
}
