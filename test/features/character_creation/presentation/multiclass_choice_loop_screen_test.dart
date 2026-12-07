// Tests de widget de la boucle généralisée "Sous-classe"/"Choix nommé" —
// ticket Project #7 PR 2/6 (`docs/spec-creation-niveau-n.md` section 3).
//
// Même principe que les autres écrans de l'assistant : dépôts factices
// injectés via `overrideWithValue`, aucun appel réseau réel.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/character_creation/data/subclass_choice_repository.dart';
import 'package:personnages/features/character_creation/data/subclass_feature_choice_repository.dart';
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
import 'package:personnages/features/character_creation/domain/subclass_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_feature_choice.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/multiclass_choice_loop_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/subclass_choice_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/subclass_feature_choice_providers.dart';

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

/// Catalogue "any level" factice — les deux méthodes renvoient la MÊME
/// valeur ici (`fetchLevelOneSubclassChoices` n'est jamais appelée par
/// `MulticlassChoiceLoopScreen`, seule `fetchSubclassChoices` l'est, mais
/// l'interface exige les deux).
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

class _FakeSubclassFeatureChoiceRepository
    implements SubclassFeatureChoiceRepository {
  @override
  Future<SubclassFeatureChoice?> fetchFor(int subclassId) async => null;
}

const _magicien = ClassOption(
  id: 1,
  name: 'Magicien',
  description: '',
  hitDie: 6,
);
const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _clerc = ClassOption(id: 3, name: 'Clerc', description: '', hitDie: 8);

const _ecoleEvocation = SubclassChoiceOption(id: 11, name: 'École Évocation');
const _domaineVie = SubclassChoiceOption(id: 31, name: 'Domaine de la Vie');

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late _FakeSubclassChoiceRepository fakeSubclassRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier, _clerc],
      );
    fakeSubclassRepository = _FakeSubclassChoiceRepository();
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
        subclassChoiceRepositoryProvider.overrideWithValue(
          fakeSubclassRepository,
        ),
        subclassFeatureChoiceRepositoryProvider.overrideWithValue(
          _FakeSubclassFeatureChoiceRepository(),
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/level',
      routes: [
        GoRoute(
          path: '/characters/new/level',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Niveau'))),
        ),
        GoRoute(
          path: '/characters/new/level/class-choices',
          builder: (context, state) => const MulticlassChoiceLoopScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-3',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Historique'))),
        ),
        GoRoute(
          // Ticket Project #7 PR 5/6 : stub de la boucle "Groupe A",
          // destination alternative à '/characters/new/step-3' quand au
          // moins une des 6 mécaniques est déclenchée.
          path: '/characters/new/level/class-features',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Boucle Groupe A'))),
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
    router.push('/characters/new/level/class-choices');
    await tester.pumpAndSettle();
  }

  testWidgets('mono-classe niveau 1 (Magicien, aucun élément en attente) : '
      'redirige silencieusement vers "Historique", jamais affiché', (
    tester,
  ) async {
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(
          const CharacterCreationDraft(classId: 1, primaryClassLevel: 1),
        );

    await pumpLoopScreen(tester);

    expect(find.text('Étape Historique'), findsOneWidget);
    expect(find.text('3. Sous-classe'), findsNothing);
  });

  testWidgets('classe de départ Magicien niveau 5 (seuil 2) : sous-classe en '
      'attente, une seule itération (jamais de badge de progression)', (
    tester,
  ) async {
    fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
      optionsByClassId: {
        1: [_ecoleEvocation],
      },
      availableFromLevelByClassId: {1: 2},
    );
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .replaceWith(
          const CharacterCreationDraft(classId: 1, primaryClassLevel: 5),
        );

    await pumpLoopScreen(tester);

    // Régression du préfixe numérique du titre codé en dur à "3." (copié du
    // gabarit `SubclassStepScreen`) alors que `currentStep` vaut 4 pour cet
    // écran (deuxième écran de l'étape "Niveau", ne consomme pas de segment
    // propre — confirmation direction-artistique) : le titre doit refléter
    // `currentStep`, cohérent avec le badge "Étape 4 / 11" juste en dessous.
    expect(find.text('4. Sous-classe'), findsOneWidget);
    expect(find.text('3. Sous-classe'), findsNothing);
    expect(find.text('Étape 4 / 11'), findsOneWidget);

    expect(find.text('École Évocation'), findsOneWidget);
    expect(find.textContaining('sur'), findsNothing); // pas de badge
    expect(nextEnabled(tester), isFalse);

    await tester.tap(find.text('École Évocation'));
    await tester.pumpAndSettle();

    expect(nextEnabled(tester), isTrue);
    await tester.tap(find.text('SUIVANT'));
    await tester.pumpAndSettle();

    expect(readDraft().classId, 1);
    expect(readDraft().subclassId, 11);
    expect(find.text('Étape Historique'), findsOneWidget);
  });

  testWidgets(
    'build à 2 classes additionnelles en attente (Clerc : sous-classe, '
    'Guerrier : choix nommé) : badge "Classe 1 sur 2" puis "2 sur 2", '
    'écriture dans additionalClasses, navigation finale vers Historique',
    (tester) async {
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          3: [_domaineVie],
        },
        availableFromLevelByClassId: {3: 1},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            CharacterCreationDraft(
              classId: 1, // Magicien, classe de départ (non concernée ici)
              primaryClassLevel: 1,
              additionalClasses: const [
                // Clerc additionnel : sous-classe en attente (seuil 1).
                ClassLevelEntry(classId: 3, level: 2),
                // Guerrier additionnel : choix nommé en attente (toujours
                // niveau 1, indépendant du niveau de classe réel).
                ClassLevelEntry(classId: 5, level: 1),
              ],
            ),
          );

      await pumpLoopScreen(tester);

      expect(find.textContaining('Classe 1 sur 2'), findsOneWidget);
      expect(find.text('Domaine de la Vie'), findsOneWidget);

      await tester.tap(find.text('Domaine de la Vie'));
      await tester.pumpAndSettle();
      expect(readDraft().additionalClasses[0].subclassId, 31);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Classe 2 sur 2'), findsOneWidget);
      expect(find.textContaining('Style de combat'), findsWidgets);
      expect(nextEnabled(tester), isFalse);

      await tester.tap(find.text('Combat à deux mains'));
      await tester.pumpAndSettle();

      final selected = readDraft().additionalClasses[1].classFeatureChoiceValue;
      expect(selected, 'Combat à deux mains');
      expect(nextEnabled(tester), isTrue);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Historique'), findsOneWidget);
    },
  );

  testWidgets(
    '"Retour" sur la 2e itération revient à la 1ère (décrémente l\'index, '
    'ne dépile pas la route)',
    (tester) async {
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          3: [_domaineVie],
        },
        availableFromLevelByClassId: {3: 1},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            CharacterCreationDraft(
              classId: 1,
              primaryClassLevel: 1,
              additionalClasses: const [
                ClassLevelEntry(classId: 3, level: 2),
                ClassLevelEntry(classId: 5, level: 1),
              ],
            ),
          );

      await pumpLoopScreen(tester);
      await tester.tap(find.text('Domaine de la Vie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Classe 2 sur 2'), findsOneWidget);

      await tester.tap(find.text('RETOUR'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Classe 1 sur 2'), findsOneWidget);
      expect(find.text('Étape Niveau'), findsNothing);
    },
  );

  testWidgets(
    'build à 2 classes additionnelles, UNE SEULE atteint son seuil de '
    'sous-classe (l\'autre ni sous-classe ni choix nommé) : une seule '
    'itération affichée, jamais de badge de progression (qa-testeur, '
    'docs/spec-creation-niveau-n.md section 3 : "jamais de sélecteur à un '
    'seul choix")',
    (tester) async {
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          3: [_domaineVie],
        },
        availableFromLevelByClassId: {3: 1, 1: 2},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            CharacterCreationDraft(
              classId: 5, // Guerrier, classe de départ (choix nommé déjà
              // résolu plus tôt dans l'assistant, jamais re-proposé ici)
              primaryClassLevel: 1,
              additionalClasses: const [
                // Clerc additionnel : seuil 1 déjà atteint -> sous-classe
                // en attente.
                ClassLevelEntry(classId: 3, level: 2),
                // Magicien additionnel : seuil 2 PAS atteint (niveau 1) et
                // aucun choix nommé pour cette classe -> ZÉRO élément.
                ClassLevelEntry(classId: 1, level: 1),
              ],
            ),
          );

      await pumpLoopScreen(tester);

      // Une seule itération dans la boucle (le Clerc) : jamais de badge
      // "Classe X sur Y", même avec 2 classes additionnelles dans le build.
      expect(find.text('4. Sous-classe'), findsOneWidget);
      expect(find.textContaining('sur'), findsNothing);
      expect(find.text('Domaine de la Vie'), findsOneWidget);

      await tester.tap(find.text('Domaine de la Vie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().additionalClasses[0].subclassId, 31);
      // Navigation directe vers "Historique" : une seule itération, pas de
      // deuxième écran pour le Magicien (qui n'avait rien en attente).
      expect(find.text('Étape Historique'), findsOneWidget);
    },
  );

  testWidgets(
    'build à 3 classes (1 primaire + 2 additionnelles) qui atteignent '
    'TOUTES leur seuil/choix nommé : badge de progression présent et '
    'incrémente correctement "Classe 1 sur 3" -> "2 sur 3" -> "3 sur 3" '
    '(qa-testeur, docs/spec-creation-niveau-n.md section 3)',
    (tester) async {
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          1: [_ecoleEvocation],
          3: [_domaineVie],
        },
        availableFromLevelByClassId: {1: 2, 3: 1},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            CharacterCreationDraft(
              classId: 1, // Magicien, classe de départ, seuil 2 atteint
              primaryClassLevel: 5,
              additionalClasses: const [
                // Clerc additionnel : seuil 1 -> sous-classe en attente.
                ClassLevelEntry(classId: 3, level: 2),
                // Guerrier additionnel : choix nommé toujours en attente.
                ClassLevelEntry(classId: 5, level: 1),
              ],
            ),
          );

      await pumpLoopScreen(tester);

      expect(find.textContaining('Classe 1 sur 3'), findsOneWidget);
      expect(find.text('École Évocation'), findsOneWidget);
      await tester.tap(find.text('École Évocation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().classId, 1);
      expect(readDraft().subclassId, 11);

      expect(find.textContaining('Classe 2 sur 3'), findsOneWidget);
      expect(find.text('Domaine de la Vie'), findsOneWidget);
      await tester.tap(find.text('Domaine de la Vie'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().additionalClasses[0].subclassId, 31);

      expect(find.textContaining('Classe 3 sur 3'), findsOneWidget);
      expect(find.textContaining('Style de combat'), findsWidgets);
      await tester.tap(find.text('Combat à deux mains'));
      await tester.pumpAndSettle();

      expect(
        readDraft().additionalClasses[1].classFeatureChoiceValue,
        'Combat à deux mains',
      );
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Historique'), findsOneWidget);
    },
  );

  testWidgets(
    'ticket Project #7 PR 5/6 : une fois la sous-classe choisie, si elle '
    'déclenche le Groupe A (ici Maître de guerre -> Manœuvres), "Suivant" '
    'pousse la boucle "Groupe A" au lieu de "Historique"',
    (tester) async {
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          5: [SubclassChoiceOption(id: 50, name: 'Maître de guerre')],
        },
        availableFromLevelByClassId: {5: 3},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(classId: 5, primaryClassLevel: 7),
          );

      await pumpLoopScreen(tester);

      expect(find.text('Maître de guerre'), findsOneWidget);
      await tester.tap(find.text('Maître de guerre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().subclassId, 50);
      expect(find.text('Boucle Groupe A'), findsOneWidget);
      expect(find.text('Étape Historique'), findsNothing);
    },
  );

  testWidgets(
    'ticket Project #7 PR 5/6 : sous-classe sans mécanique du Groupe A '
    '(Champion) : "Suivant" pousse directement "Historique", comme avant',
    (tester) async {
      fakeSubclassRepository.anyLevelCatalog = const SubclassChoiceCatalog(
        optionsByClassId: {
          5: [SubclassChoiceOption(id: 53, name: 'Champion')],
        },
        availableFromLevelByClassId: {5: 3},
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(classId: 5, primaryClassLevel: 7),
          );

      await pumpLoopScreen(tester);

      await tester.tap(find.text('Champion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Historique'), findsOneWidget);
      expect(find.text('Boucle Groupe A'), findsNothing);
    },
  );
}
