// Tests de widget de l'étape 9/9 de l'assistant de création
// ("Récapitulatif").
//
// Même principe que les étapes précédentes : dépôt factice injecté via
// `overrideWithValue`, aucun appel réseau réel. La pile de navigation est
// reconstruite en poussant successivement toutes les routes stub 2 à 9,
// comme la vraie navigation (chaque étape pousse la suivante) — nécessaire
// pour vérifier la mécanique "pop N fois" des icônes crayon
// (`SummaryStepScreen._editStep`, voir sa documentation).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/destructive_button.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/character_creation/data/subclass_choice_repository.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/character_creation_failure.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/class_skill_choices.dart';
import 'package:personnages/features/character_creation/domain/equipment_choice_tab.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_option.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_option.dart';
import 'package:personnages/features/character_creation/domain/race_tool_choice.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_option.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_choice_option.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_return_route_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/subclass_choice_providers.dart';
import 'package:personnages/features/character_creation/presentation/summary_step_screen.dart';
import 'package:personnages/features/characters/data/warlock_pact_spell_repository.dart';
import 'package:personnages/features/characters/domain/patron_extended_spells.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/character_creation/presentation/widgets/draft_autosave_footer.dart';

import 'creation_scale_checks.dart';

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

  RaceCatalog raceCatalogToReturn = const RaceCatalog(races: [], subraces: []);
  ClassCatalog classCatalogToReturn = const ClassCatalog(classes: []);
  BackgroundCatalog backgroundCatalogToReturn = const BackgroundCatalog(
    backgrounds: [],
  );
  SkillCatalog skillCatalogToReturn = const SkillCatalog(skills: []);
  ToolCatalog toolCatalogToReturn = const ToolCatalog(tools: []);
  LanguageCatalog languageCatalogToReturn = const LanguageCatalog(
    languages: [],
  );
  SpellCatalog spellCatalogToReturn = const SpellCatalog(spells: []);
  ItemCatalog itemCatalogToReturn = const ItemCatalog(items: []);

  Object? classCatalogErrorToThrow;
  Completer<ClassCatalog>? classCatalogCompleter;

  Object? createCharacterErrorToThrow;
  Completer<String>? createCharacterCompleter;
  CharacterCreationDraft? capturedDraft;
  String? capturedCharacterName;
  int createCharacterCallCount = 0;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async => raceCatalogToReturn;

  @override
  Future<ClassCatalog> fetchClassCatalog() async {
    if (classCatalogCompleter != null) {
      return classCatalogCompleter!.future;
    }
    if (classCatalogErrorToThrow != null) {
      throw classCatalogErrorToThrow!;
    }
    return classCatalogToReturn;
  }

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() async =>
      backgroundCatalogToReturn;

  @override
  Future<ToolCatalog> fetchToolCatalog() async => toolCatalogToReturn;

  @override
  Future<LanguageCatalog> fetchLanguageCatalog() async =>
      languageCatalogToReturn;

  @override
  Future<SpellCatalog> fetchSpellCatalog({required int classId}) async =>
      spellCatalogToReturn;

  @override
  Future<ItemCatalog> fetchItemCatalog() async => itemCatalogToReturn;

  @override
  Future<SkillCatalog> fetchSkillCatalog() async => skillCatalogToReturn;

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
  }) async {
    createCharacterCallCount++;
    capturedDraft = draft;
    capturedCharacterName = characterName;
    if (createCharacterCompleter != null) {
      return createCharacterCompleter!.future;
    }
    if (createCharacterErrorToThrow != null) {
      throw createCharacterErrorToThrow!;
    }
    return 'new-character-id';
  }
}

const _elfe = RaceOption(
  id: 1,
  name: 'Elfe',
  abilityBonuses: {'dex': 2},
  traits: [],
  source: '',
);

class _FakeSubclassChoiceRepository implements SubclassChoiceRepository {
  _FakeSubclassChoiceRepository(this.catalog, {this.fail = false});

  final SubclassChoiceCatalog catalog;
  final bool fail;

  @override
  Future<SubclassChoiceCatalog> fetchLevelOneSubclassChoices() async {
    if (fail) throw const CharacterCreationFailure('hors-ligne');
    return catalog;
  }

  @override
  Future<SubclassChoiceCatalog> fetchSubclassChoices() async {
    if (fail) throw const CharacterCreationFailure('hors-ligne');
    return catalog;
  }
}

class _FakeWarlockPactSpellRepository implements WarlockPactSpellRepository {
  @override
  Future<Map<int, List<PatronExtendedSpell>>> fetchPatronExtendedSpells({
    required List<int> subclassIds,
  }) async => const {};

  @override
  Future<List<SpellOption>> fetchAllCantrips() async => const [];

  @override
  Future<int?> findFamiliarSpellId() async => null;
}

const _magicien = ClassOption(
  id: 2,
  name: 'Magicien',
  description: '',
  hitDie: 6,
  skillChoices: ClassSkillChoices(count: 1, choices: ['Histoire']),
);

const _sage = BackgroundOption(
  id: 3,
  name: 'Sage',
  skillProficiencies: ['Arcanes'],
  featureName: '',
  featureDescription: '',
  equipment: ['Bourse (10 po)'],
);

const _histoireSkill = SkillOption(id: 10, name: 'Histoire', abilityId: 'int');
const _arcanesSkill = SkillOption(id: 11, name: 'Arcanes', abilityId: 'int');

const _elfiqueLanguage = LanguageOption(
  id: 20,
  name: 'Elfique',
  type: 'standard',
);

const _lumiereSpell = SpellOption(
  id: 30,
  name: 'Lumière',
  level: 0,
  school: 'Évocation',
  castingTime: '1 action',
);
const _boucherSpell = SpellOption(
  id: 31,
  name: 'Bouclier',
  level: 1,
  school: 'Abjuration',
  castingTime: '1 réaction',
);

/// Brouillon complet pour un Magicien (Elfe/Sage), lanceur de sorts, avec des
/// langues d'historique choisies — utilisé par la plupart des tests
/// ci-dessous, chacun ne surchargeant que ce qui l'intéresse via `copyWith`.
final _fullDraft = const CharacterCreationDraft(
  raceId: 1,
  classId: 2,
  backgroundId: 3,
  abilityScores: {
    'str': 8,
    'dex': 14,
    'con': 13,
    'int': 15,
    'wis': 10,
    'cha': 12,
  },
  classSkillChoices: ['Histoire'],
  backgroundLanguageChoices: ['Elfique'],
  classCantripChoices: ['Lumière'],
  classLevelOneSpellChoices: ['Bouclier'],
  equipmentChoiceTab: EquipmentChoiceTab.background,
  appearanceText: 'Grand et mince',
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..raceCatalogToReturn = const RaceCatalog(races: [_elfe], subraces: [])
      ..classCatalogToReturn = const ClassCatalog(classes: [_magicien])
      ..backgroundCatalogToReturn = const BackgroundCatalog(
        backgrounds: [_sage],
      )
      ..skillCatalogToReturn = const SkillCatalog(
        skills: [_histoireSkill, _arcanesSkill],
      )
      ..languageCatalogToReturn = const LanguageCatalog(
        languages: [_elfiqueLanguage],
      )
      ..spellCatalogToReturn = const SpellCatalog(
        spells: [_lumiereSpell, _boucherSpell],
      );
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    container.read(characterCreationDraftControllerProvider.notifier).state =
        _fullDraft;
  });

  tearDown(() {
    container.dispose();
  });

  // Pile complète, poussée pas à pas comme la vraie navigation (chaque
  // étape pousse la suivante) — nécessaire pour les tests de navigation
  // d'édition ("pop N fois").
  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new',
      routes: [
        GoRoute(
          path: '/characters/new',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Race'))),
        ),
        GoRoute(
          path: '/characters/new/step-2',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Classe'))),
        ),
        GoRoute(
          // Nouvelle étape "Niveau" (ticket Project #7), poussée en création
          // entre "Classe" et "Historique" — voir `pumpSummaryStep`, qui
          // simule la vraie navigation pour que la mécanique "pop N fois" des
          // icônes crayon ([_SummaryStepScreenState._editStep]) reste exacte
          // pour la ligne "Classe"/sous-classe (seule ligne ciblant une étape
          // *avant* ce nouvel écran).
          path: '/characters/new/level',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Niveau'))),
        ),
        GoRoute(
          path: '/characters/new/step-3',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Historique'))),
        ),
        GoRoute(
          path: '/characters/new/step-4',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Étape Caractéristiques')),
          ),
        ),
        GoRoute(
          path: '/characters/new/step-5',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Compétences'))),
        ),
        GoRoute(
          path: '/characters/new/step-6',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Sorts'))),
        ),
        GoRoute(
          path: '/characters/new/step-7',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Équipement'))),
        ),
        GoRoute(
          path: '/characters/new/step-8',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Histoire'))),
        ),
        GoRoute(
          path: '/characters/new/step-9',
          builder: (context, state) => const SummaryStepScreen(),
        ),
        GoRoute(
          // `/characters`, pas `/` : depuis l'inversion accueil Groupes/
          // Personnages (ticket Project #7 du 08/12/2026), le retour par
          // défaut après création navigue vers `context.go('/characters')`
          // — voir `core/router/app_router.dart`.
          path: '/characters',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Liste des personnages')),
          ),
        ),
        GoRoute(
          path: '/join/step-3',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text(
                'Étape 3 Rejoindre code=${state.uri.queryParameters['code']}',
              ),
            ),
          ),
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

  // Surface de test agrandie en hauteur — même rationale que
  // `ability_score_step_screen_test.dart` : le contenu de cet écran (champ
  // nom, carte d'en-tête, jusqu'à 8 lignes de résumé) dépasse la hauteur par
  // défaut du banc de test (~600 logiques), ce qui ferait manquer aux
  // `find.text(...)` les lignes non construites par la `ListView` (qui ne
  // construit que les éléments visibles).
  void growTestViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpSummaryStep(WidgetTester tester) async {
    growTestViewport(tester);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    for (final step in [
      'step-2',
      'level',
      'step-3',
      'step-4',
      'step-5',
      'step-6',
      'step-7',
      'step-8',
      'step-9',
    ]) {
      router.push('/characters/new/$step');
    }
    await tester.pumpAndSettle();
  }

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  testWidgets('affiche un indicateur de chargement pendant la récupération', (
    WidgetTester tester,
  ) async {
    fakeRepository.classCatalogCompleter = Completer<ClassCatalog>();

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/step-9');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets(
    'affiche un état d\'erreur avec un bouton "Réessayer" si un catalogue '
    'échoue à charger',
    (WidgetTester tester) async {
      fakeRepository.classCatalogErrorToThrow = const CharacterCreationFailure(
        'Impossible de charger les classes disponibles. Réessayez.',
      );

      await pumpSummaryStep(tester);

      expect(
        find.text('Impossible de charger les classes disponibles. Réessayez.'),
        findsOneWidget,
      );

      fakeRepository.classCatalogErrorToThrow = null;

      await tester.tap(find.text('RÉESSAYER'));
      await tester.pumpAndSettle();

      expect(find.text('NOM DU PERSONNAGE'), findsOneWidget);
    },
  );

  testWidgets('affiche la carte d\'en-tête et les lignes de résumé toujours '
      'affichées, avec le champ nom et son texte d\'aide', (
    WidgetTester tester,
  ) async {
    await pumpSummaryStep(tester);

    expect(find.text('NOM DU PERSONNAGE'), findsOneWidget);
    expect(
      find.text('Requis pour retrouver facilement ton personnage'),
      findsOneWidget,
    );
    expect(find.text('Elfe · Magicien · Niveau 1'), findsOneWidget);

    expect(find.text('Caractéristiques'), findsOneWidget);
    expect(find.text('Compétences'), findsOneWidget);
    expect(find.text('Équipement'), findsOneWidget);
    expect(find.text('Historique : Sage'), findsOneWidget);
    expect(find.text('Histoire & portrait'), findsOneWidget);
    expect(find.text('Renseignés'), findsOneWidget);
  });

  testWidgets(
    'masque "Outils" quand classToolChoices est vide, affiche "Langues" '
    'quand backgroundLanguageChoices est non vide',
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      expect(find.text('Outils'), findsNothing);
      expect(find.text('Langues'), findsOneWidget);
      expect(find.text('Elfique'), findsOneWidget);
    },
  );

  testWidgets(
    'la ligne "Compétences" inclut à la fois le choix de classe (étape 5) '
    'et la compétence accordée automatiquement par l\'historique (étape 3) '
    '— régression corrigée lors du recettage direction-artistique du 13/09 '
    '(auparavant seul le choix de classe était affiché)',
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      expect(find.text('Histoire, Arcanes'), findsOneWidget);
    },
  );

  testWidgets(
    'la ligne "Compétences" inclut le choix de compétence de race (étape 5) '
    'et l\'octroi automatique de la race (ex. Satyre), "Outils" inclut le '
    'choix d\'outil de race — régression : le récapitulatif ne les '
    'affichait jamais avant la création du personnage',
    (WidgetTester tester) async {
      const raceWithChoices = RaceOption(
        id: 42,
        name: 'Satyre',
        abilityBonuses: {},
        traits: [],
        source: '',
        skillProficiencies: ['Persuasion', 'Représentation'],
        toolChoice: RaceToolChoice(count: 1, choices: ['Flûte']),
      );
      fakeRepository.raceCatalogToReturn = const RaceCatalog(
        races: [_elfe, raceWithChoices],
        subraces: [],
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .state = _fullDraft.copyWith(
        raceId: 42,
        raceSkillChoices: const [],
        raceToolChoices: const ['Flûte'],
      );

      await pumpSummaryStep(tester);

      expect(
        find.text('Histoire, Arcanes, Persuasion, Représentation'),
        findsOneWidget,
      );
      expect(find.text('Flûte'), findsOneWidget);
    },
  );

  testWidgets(
    'affiche "Sorts mineurs"/"Sorts niveau 1" pour une classe lanceuse de '
    'sorts, avec le nombre sélectionné',
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      expect(find.text('Sorts mineurs'), findsOneWidget);
      expect(find.text('1 sélectionné(s)'), findsNWidgets(2));
    },
  );

  testWidgets(
    'masque "Sorts mineurs"/"Sorts niveau 1" pour une classe non lanceuse '
    'de sorts',
    (WidgetTester tester) async {
      const guerrier = ClassOption(
        id: 4,
        name: 'Guerrier',
        description: '',
        hitDie: 10,
        skillChoices: ClassSkillChoices(count: 1, choices: ['Athlétisme']),
      );
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [guerrier],
      );
      container.read(characterCreationDraftControllerProvider.notifier).state =
          _fullDraft.copyWith(classId: 4);

      await pumpSummaryStep(tester);

      expect(find.text('Sorts mineurs'), findsNothing);
      expect(find.text('Sorts niveau 1'), findsNothing);
    },
  );

  testWidgets(
    '"Créer le personnage" est désactivé tant que le nom est vide, activé '
    'dès qu\'un nom non blanc est saisi',
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      var button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.onPressed, isNull);

      await tester.enterText(find.byType(TextFormField), 'Halltesse Ambrelune');
      await tester.pump();

      button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.onPressed, isNotNull);

      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.pump();

      button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('réhydrate le nom déjà saisi depuis le brouillon', (
    WidgetTester tester,
  ) async {
    container.read(characterCreationDraftControllerProvider.notifier).state =
        _fullDraft.copyWith(characterName: 'Halltesse Ambrelune');

    await pumpSummaryStep(tester);

    // `findsWidgets` (pas `findsOneWidget`) : le nom apparaît à la fois dans
    // le champ de saisie et dans l'aperçu de la carte d'en-tête (mis à jour
    // en direct à chaque frappe, voir `_HeaderCard`).
    expect(find.text('Halltesse Ambrelune'), findsWidgets);
    final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets(
    '"Retour" commite le nom saisi dans le brouillon avant de revenir à '
    "l'étape précédente",
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      await tester.enterText(find.byType(TextFormField), 'Halltesse Ambrelune');
      await tester.tap(find.text('‹ Retour'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Histoire'), findsOneWidget);
      expect(readDraft().characterName, 'Halltesse Ambrelune');
    },
  );

  testWidgets(
    'tapoter le crayon d\'une ligne dépile jusqu\'à l\'étape correspondante '
    '(ex. "Compétences" -> étape 5)',
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      final competencesRow = find.ancestor(
        of: find.text('Compétences'),
        matching: find.byType(InkWell),
      );
      await tester.tap(competencesRow.first);
      await tester.pumpAndSettle();

      expect(find.text('Étape Compétences'), findsOneWidget);
    },
  );

  // Régression : pour une classe NON lanceuse de sorts, la navigation réelle
  // ne pousse jamais l'étape 7 (`skills_and_tools_step_screen.dart` saute
  // directement à `/characters/new/step-7`, voir son commentaire — le NOM de
  // route reste `step-7` malgré le décalage de numérotation affichée du
  // chantier "choix d'édition 2014/2024 par personnage", voir
  // `EditionStepScreen`). La pile reconstruite ci-dessous reproduit
  // fidèlement ce cas (step-6 omise), ce que `pumpSummaryStep` (toujours 8
  // étapes, step-6 incluse) ne fait jamais — voir le rapport QA de l'étape
  // 9/9 (10/10 depuis ce chantier) : `_editStep` calcule `popsNeeded =
  // _totalSteps - stepNumber` (une formule qui suppose que les 10 étapes
  // sont TOUTES présentes dans la pile), ce qui dépile un cran de trop pour
  // toute ligne ciblant une étape <= 6 dès que l'étape 7 est absente de la
  // pile.
  Future<void> pumpSummaryStepForNonCasterClass(WidgetTester tester) async {
    const guerrier = ClassOption(
      id: 4,
      name: 'Guerrier',
      description: '',
      hitDie: 10,
      skillChoices: ClassSkillChoices(count: 1, choices: ['Athlétisme']),
    );
    fakeRepository.classCatalogToReturn = const ClassCatalog(
      classes: [guerrier],
    );
    container.read(characterCreationDraftControllerProvider.notifier).state =
        _fullDraft.copyWith(classId: 4, classSkillChoices: ['Athlétisme']);

    growTestViewport(tester);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    for (final step in [
      'step-2',
      'step-3',
      'step-4',
      'step-5',
      // Pas de 'step-6' : jamais poussée en navigation réelle pour une
      // classe non lanceuse de sorts (voir
      // `skills_and_tools_step_screen.dart`).
      'step-7',
      'step-8',
      'step-9',
    ]) {
      router.push('/characters/new/$step');
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'RÉGRESSION : pour une classe non lanceuse de sorts (étape 7 absente de '
    'la pile), tapoter le crayon "Caractéristiques" dépile jusqu\'à l\'étape '
    '5 (Caractéristiques), pas l\'étape 4 (Historique)',
    (WidgetTester tester) async {
      await pumpSummaryStepForNonCasterClass(tester);

      final caracteristiquesRow = find.ancestor(
        of: find.text('Caractéristiques'),
        matching: find.byType(InkWell),
      );
      await tester.tap(caracteristiquesRow.first);
      await tester.pumpAndSettle();

      expect(
        find.text('Étape Caractéristiques'),
        findsOneWidget,
        reason:
            "_editStep dépile _totalSteps(10) - stepNumber(5) = 5 fois, "
            "alors que seuls 4 pops séparent l'étape 10 de l'étape 5 quand "
            "l'étape 7 est absente de la pile (classe non lanceuse) : le 5e "
            "pop atterrit sur l'étape 4 (Historique) au lieu de 5.",
      );
    },
  );

  testWidgets(
    'RÉGRESSION : pour une classe non lanceuse de sorts (étape 7 absente de '
    'la pile), tapoter le crayon "Compétences" dépile jusqu\'à l\'étape 6 '
    '(Compétences), pas l\'étape 5 (Caractéristiques)',
    (WidgetTester tester) async {
      await pumpSummaryStepForNonCasterClass(tester);

      final competencesRow = find.ancestor(
        of: find.text('Compétences'),
        matching: find.byType(InkWell),
      );
      await tester.tap(competencesRow.first);
      await tester.pumpAndSettle();

      expect(
        find.text('Étape Compétences'),
        findsOneWidget,
        reason:
            "même bug que le test précédent, décalé d'une étape : "
            "_editStep dépile 10 - 6 = 4 fois au lieu des 3 pops réellement "
            "nécessaires, atterrissant sur l'étape 5 (Caractéristiques) au "
            "lieu de 6.",
      );
    },
  );

  testWidgets(
    'tapoter le crayon de la ligne "Équipement" dépile jusqu\'à l\'étape 7',
    (WidgetTester tester) async {
      await pumpSummaryStep(tester);

      final equipementRow = find.ancestor(
        of: find.text('Équipement'),
        matching: find.byType(InkWell),
      );
      await tester.tap(equipementRow.first);
      await tester.pumpAndSettle();

      expect(find.text('Étape Équipement'), findsOneWidget);
    },
  );

  testWidgets(
    '"Créer le personnage" appelle createCharacter avec le nom saisi, '
    'affiche le chargement, invalide la liste et navigue vers '
    '"/characters"',
    (WidgetTester tester) async {
      final completer = Completer<String>();
      fakeRepository.createCharacterCompleter = completer;

      await pumpSummaryStep(tester);
      await tester.enterText(find.byType(TextFormField), 'Halltesse Ambrelune');
      await tester.pump();
      await tester.tap(find.text('CRÉER LE PERSONNAGE'));
      await tester.pump();

      expect(fakeRepository.createCharacterCallCount, 1);
      expect(fakeRepository.capturedCharacterName, 'Halltesse Ambrelune');
      var button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.isLoading, isTrue);

      completer.complete('new-character-id');
      await tester.pumpAndSettle();

      expect(find.text('Liste des personnages'), findsOneWidget);
    },
  );

  testWidgets(
    '"Créer le personnage" navigue vers la route de retour posée par un '
    'sous-flux (ex. étape 3/4 "Rejoindre une histoire") plutôt que "/", et '
    'la consomme (remise à null)',
    (WidgetTester tester) async {
      container
          .read(characterCreationReturnRouteControllerProvider.notifier)
          .set('/join/step-3?code=AB3F7K');

      await pumpSummaryStep(tester);
      await tester.enterText(find.byType(TextFormField), 'Halltesse Ambrelune');
      await tester.pump();
      await tester.tap(find.text('CRÉER LE PERSONNAGE'));
      await tester.pumpAndSettle();

      expect(find.text('Étape 3 Rejoindre code=AB3F7K'), findsOneWidget);
      expect(find.text('Liste des personnages'), findsNothing);
      expect(
        container.read(characterCreationReturnRouteControllerProvider),
        isNull,
      );
    },
  );

  testWidgets('un échec de createCharacter affiche le bandeau d\'alerte et '
      'réactive le bouton, sans naviguer', (WidgetTester tester) async {
    fakeRepository.createCharacterErrorToThrow = const CharacterCreationFailure(
      'Impossible de créer le personnage. Réessayez.',
    );

    await pumpSummaryStep(tester);
    await tester.enterText(find.byType(TextFormField), 'Halltesse Ambrelune');
    await tester.pump();
    await tester.tap(find.text('CRÉER LE PERSONNAGE'));
    await tester.pumpAndSettle();

    expect(
      find.text('Impossible de créer le personnage. Réessayez.'),
      findsOneWidget,
    );
    final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(button.isLoading, isFalse);
    expect(button.onPressed, isNotNull);
    expect(find.text('Étape Histoire'), findsNothing);
  });

  group('aide contextuelle / abandon (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section 3)', () {
    testWidgets(
      'icône "?" du bandeau ouvre l\'aide de l\'étape 10 "Récapitulatif"',
      (tester) async {
        await pumpSummaryStep(tester);

        await tester.tap(find.byIcon(Icons.help_outline));
        await tester.pumpAndSettle();

        expect(find.text('11. RÉCAPITULATIF'), findsOneWidget);
      },
    );

    testWidgets(
      'affiche un indicateur de chargement pendant la récupération, avec un '
      'pied de page "Abandonner" toujours accessible (même garantie que les '
      'étapes 1-8, cf. race_step_screen_test.dart)',
      (WidgetTester tester) async {
        fakeRepository.classCatalogCompleter = Completer<ClassCatalog>();

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/new/step-9');
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(DraftAutosaveFooter), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(DraftAutosaveFooter),
            matching: find.text('Abandonner'),
          ),
        );
        // `pump(duration)` plutôt que `pumpAndSettle()` : le `Completer` du
        // catalogue de classes n'est volontairement jamais résolu dans ce
        // test, donc le `CircularProgressIndicator` continue d'animer
        // indéfiniment sous le dialogue — `pumpAndSettle()` ne converge
        // jamais dans ce cas et lève un timeout (même rationale que
        // race_step_screen_test.dart).
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Abandonner la création ?'), findsOneWidget);
      },
    );

    testWidgets(
      'lien "Abandonner" du pied de page reste accessible même en état '
      "d'erreur de chargement du catalogue (même garantie que les étapes "
      '1-8, cf. race_step_screen_test.dart)',
      (tester) async {
        fakeRepository.classCatalogErrorToThrow =
            const CharacterCreationFailure(
              'Impossible de charger les classes disponibles. Réessayez.',
            );

        await pumpSummaryStep(tester);

        expect(find.byType(DraftAutosaveFooter), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(DraftAutosaveFooter),
            matching: find.text('Abandonner'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Abandonner la création ?'), findsOneWidget);
      },
    );

    testWidgets(
      'lien "Abandonner" du pied de page ouvre la confirmation d\'abandon ; '
      'confirmer réinitialise le brouillon et revient à la liste',
      (tester) async {
        await pumpSummaryStep(tester);

        expect(find.byType(DraftAutosaveFooter), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: find.byType(DraftAutosaveFooter),
            matching: find.text('Abandonner'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Abandonner la création ?'), findsOneWidget);

        // `find.byType(DestructiveButton)` plutôt que `find.text('Abandonner')`
        // : la dialogue de confirmation reste superposée au pied de page qui
        // porte lui-même le texte "Abandonner" (`DraftAutosaveFooter`), un
        // simple `find.text` serait donc ambigu (deux candidats) — même
        // rationale que `race_step_screen_test.dart`.
        await tester.tap(find.byType(DestructiveButton));
        await tester.pumpAndSettle();

        expect(readDraft(), const CharacterCreationDraft());
        expect(find.text('Liste des personnages'), findsOneWidget);
      },
    );
  });

  group('sous-classe choisie à la création', () {
    const clerc = ClassOption(
      id: 5,
      name: 'Clerc',
      description: '',
      hitDie: 8,
      skillChoices: ClassSkillChoices(count: 1, choices: ['Histoire']),
    );
    const occultiste = ClassOption(
      id: 6,
      name: 'Occultiste',
      description: '',
      hitDie: 8,
      skillChoices: ClassSkillChoices(count: 1, choices: ['Histoire']),
    );
    const catalog = SubclassChoiceCatalog(
      optionsByClassId: {
        5: [SubclassChoiceOption(id: 51, name: 'Domaine de la Vie')],
        6: [SubclassChoiceOption(id: 61, name: 'Le Grand Ancien')],
      },
    );

    Future<void> pumpWith(
      WidgetTester tester, {
      required ClassOption classOption,
      int? subclassId,
      bool subclassFetchFails = false,
    }) async {
      container.dispose();
      fakeRepository.classCatalogToReturn = ClassCatalog(
        classes: [classOption],
      );
      container = ProviderContainer(
        overrides: [
          characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
          subclassChoiceRepositoryProvider.overrideWithValue(
            _FakeSubclassChoiceRepository(catalog, fail: subclassFetchFails),
          ),
          warlockPactSpellRepositoryProvider.overrideWithValue(
            _FakeWarlockPactSpellRepository(),
          ),
        ],
      );
      container.read(characterCreationDraftControllerProvider.notifier).state =
          _fullDraft.copyWith(classId: classOption.id, subclassId: subclassId);
      await pumpSummaryStep(tester);
    }

    testWidgets('Clerc : ligne "Domaine divin" et sous-titre avec la '
        'sous-classe, sans troncature', (tester) async {
      await pumpWith(tester, classOption: clerc, subclassId: 51);

      expect(find.text('Domaine divin'), findsOneWidget);
      expect(find.text('Domaine de la Vie'), findsOneWidget);
      // Ticket Project #7 PR 4/6 : le sous-titre ne liste plus la
      // sous-classe (déjà détaillée par la ligne "Domaine divin"
      // ci-dessus et, désormais, par la nouvelle ligne "Classes" du
      // récapitulatif) — voir `docs/spec-creation-niveau-n.md` section 9.
      const subtitle = 'Elfe · Clerc · Niveau 1';
      expect(find.text(subtitle), findsOneWidget);
      expect(tester.widget<Text>(find.text(subtitle)).maxLines, isNull);

      // La ligne ouvre la liste (avant "Caractéristiques").
      expect(
        tester.getTopLeft(find.text('Domaine divin')).dy,
        lessThan(tester.getTopLeft(find.text('Caractéristiques')).dy),
      );
    });

    testWidgets('catalogue de sous-classes indisponible (hors-ligne sans '
        'cache) : le récapitulatif s affiche, ligne avec repli Sous-classe', (
      tester,
    ) async {
      await pumpWith(
        tester,
        classOption: clerc,
        subclassId: 51,
        subclassFetchFails: true,
      );

      expect(find.text('Domaine divin'), findsOneWidget);
      expect(find.text('Sous-classe'), findsOneWidget);
      expect(find.text('Elfe · Clerc · Niveau 1'), findsOneWidget);
    });

    testWidgets('Occultiste : libellé "Patron protecteur"', (tester) async {
      await pumpWith(tester, classOption: occultiste, subclassId: 61);

      expect(find.text('Patron protecteur'), findsOneWidget);
      expect(find.text('Le Grand Ancien'), findsOneWidget);
      // Ticket Project #7 PR 4/6 : voir le commentaire du test Clerc
      // ci-dessus (sous-titre sans la sous-classe).
      expect(find.text('Elfe · Occultiste · Niveau 1'), findsOneWidget);
    });

    testWidgets('le crayon de la ligne renvoie à l\'étape 2 Classe', (
      tester,
    ) async {
      await pumpWith(tester, classOption: clerc, subclassId: 51);

      await tester.tap(
        find
            .ancestor(
              of: find.text('Domaine divin'),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Étape Classe'), findsOneWidget);
    });

    testWidgets('classe sans sous-classe : aucune ligne, sous-titre inchangé', (
      tester,
    ) async {
      await pumpSummaryStep(tester);

      expect(find.text('Domaine divin'), findsNothing);
      expect(find.text('Patron protecteur'), findsNothing);
      expect(find.text('Origine magique'), findsNothing);
      expect(find.text('Sous-classe'), findsNothing);
      expect(find.text('Elfe · Magicien · Niveau 1'), findsOneWidget);
    });
  });

  // Ticket Project #7 PR 4/6, `docs/spec-creation-niveau-n.md` section 9 :
  // nouvelles lignes "Classes"/"Niveau total"/"Bonus de maîtrise"/"Points de
  // vie max"/"Dés de vie"/"Dons & augmentations" -- jusqu'ici vérifiées
  // seulement par lecture de code (aucun test de widget dédié), relevé par
  // `qa-testeur` en recettant cette PR. Couvre à la fois le cas multiclasse
  // ET le cas intermédiaire mono-classe niveau > 1, qui n'était testé ni par
  // les tests multiclasse existants (ci-dessous) ni par les tests mono-
  // classe niveau 1 (ci-dessus) avant cette PR.
  group('nouvelles lignes du récapitulatif étendu (section 9 de la spec '
      'visuelle)', () {
    testWidgets(
      'mono-classe niveau 5 (Magicien seul) : "Classes" liste une seule '
      'classe, PV max/dés de vie/bonus de maîtrise/augmentations calculés '
      'sur ce seul niveau, les anciennes lignes "Sorts mineurs"/"Sorts '
      'niveau 1" disparaissent (comportement généralisé dès que '
      'totalLevel > 1, même en mono-classe)',
      (tester) async {
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .state = _fullDraft.copyWith(
          totalLevel: 5,
          primaryClassLevel: 5,
        );

        await pumpSummaryStep(tester);

        expect(find.text('Classes'), findsOneWidget);
        expect(find.text('Magicien 5'), findsOneWidget);
        expect(find.text('Niveau total'), findsOneWidget);
        expect(find.text('Niveau 5'), findsOneWidget);
        expect(find.text('Bonus de maîtrise'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);
        expect(find.text('Points de vie max'), findsOneWidget);
        // Niveau 1 : 6 (dé de vie) + 1 (modificateur Con 13) = 7. 4 niveaux
        // supplémentaires à la valeur moyenne (ceil(6/2)+1=4, +1 Con = 5
        // chacun) : 4 x 5 = 20. Total 27 -- même calcul que
        // `DirectCreationHitPointsCalculator`, revérifié indépendamment ici.
        expect(find.text('27 PV'), findsOneWidget);
        expect(find.text('Dés de vie'), findsOneWidget);
        expect(find.text('5d6'), findsOneWidget);
        expect(find.text('Dons & augmentations'), findsOneWidget);
        expect(find.text('1 augmentation(s)'), findsOneWidget);

        expect(find.text('Sorts mineurs'), findsNothing);
        expect(find.text('Sorts niveau 1'), findsNothing);
      },
    );

    testWidgets(
      'multiclasse (Magicien 4 / Guerrier 1, niveau total 5) : "Classes" '
      "liste les deux classes dans l'ordre classe de départ puis "
      'additionnelle, "Dés de vie" un terme par classe, PV max cumulé sur '
      'les deux classes',
      (tester) async {
        const guerrier = ClassOption(
          id: 4,
          name: 'Guerrier',
          description: '',
          hitDie: 10,
          skillChoices: ClassSkillChoices(count: 1, choices: ['Athlétisme']),
        );
        fakeRepository.classCatalogToReturn = const ClassCatalog(
          classes: [_magicien, guerrier],
        );
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .state = _fullDraft.copyWith(
          totalLevel: 5,
          primaryClassLevel: 4,
          additionalClasses: const [ClassLevelEntry(classId: 4, level: 1)],
        );

        await pumpSummaryStep(tester);

        expect(find.text('Classes'), findsOneWidget);
        expect(find.text('Magicien 4 / Guerrier 1'), findsOneWidget);
        expect(find.text('Niveau total'), findsOneWidget);
        expect(find.text('Niveau 5'), findsOneWidget);
        expect(find.text('Bonus de maîtrise'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);
        expect(find.text('Points de vie max'), findsOneWidget);
        // Magicien (primaire) : 7 niveau 1 + 3 niveaux supplémentaires x 5 =
        // 22. Guerrier (additionnelle) : 1 niveau entier, valeur moyenne
        // ceil(10/2)+1=6, +1 Con = 7. Total 22 + 7 = 29.
        expect(find.text('29 PV'), findsOneWidget);
        expect(find.text('Dés de vie'), findsOneWidget);
        expect(find.text('4d6 + 1d10'), findsOneWidget);
        expect(find.text('Dons & augmentations'), findsOneWidget);
        expect(find.text('1 augmentation(s)'), findsOneWidget);
      },
    );

    testWidgets(
      'aucun seuil ASI atteint (mono-classe niveau 3) : la ligne "Dons & '
      'augmentations" reste absente, comme avant cette PR',
      (tester) async {
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .state = _fullDraft.copyWith(
          totalLevel: 3,
          primaryClassLevel: 3,
        );

        await pumpSummaryStep(tester);

        expect(find.text('Classes'), findsOneWidget);
        expect(find.text('Magicien 3'), findsOneWidget);
        expect(find.text('Dons & augmentations'), findsNothing);
      },
    );
  });

  // Ticket Project #7 (correction du garde-fou central levé par la PR 4/6,
  // `docs/regles-creation-niveau-n.md` section 8.1) : `_fullDraft` est un
  // Magicien (int 15, satisfait toujours son propre prérequis) ; `_fullDraft`
  // porte aussi dex 14/wis 10, utilisées ci-dessous pour construire un
  // Rôdeur additionnel qui échoue (dex 14 OK, wis 10 < 13) ou un Guerrier
  // additionnel qui réussit (dex 14 >= 13, clause OU).
  group('garde-fou de prérequis de multiclassage (RAW doc section 8.1)', () {
    const rodeur = ClassOption(
      id: 7,
      name: 'Rôdeur',
      description: '',
      hitDie: 10,
      skillChoices: ClassSkillChoices(count: 1, choices: ['Perception']),
    );
    const guerrierOk = ClassOption(
      id: 4,
      name: 'Guerrier',
      description: '',
      hitDie: 10,
      skillChoices: ClassSkillChoices(count: 1, choices: ['Athlétisme']),
    );

    testWidgets('build à 2 classes qui échoue le prérequis (Rôdeur, Sagesse '
        'manquante) : bandeau affiché listant la classe et le prérequis '
        'manquant, "Créer le personnage" désactivé même avec un nom saisi', (
      tester,
    ) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_magicien, rodeur],
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .state = _fullDraft.copyWith(
        totalLevel: 2,
        primaryClassLevel: 1,
        additionalClasses: const [ClassLevelEntry(classId: 7, level: 1)],
      );

      await pumpSummaryStep(tester);
      await tester.enterText(find.byType(TextFormField), 'Halltesse Ambrelune');
      await tester.pump();

      expect(
        find.text('Rôdeur : nécessite Dextérité 13 et Sagesse 13'),
        findsOneWidget,
      );
      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
      expect(button.onPressed, isNull);

      // Le bouton étant désactivé, le tapoter ne doit jamais appeler
      // `createCharacter` — défense en profondeur côté UI, revérifiée côté
      // dépôt par ailleurs (`character_creation_repository_test.dart`).
      await tester.tap(find.text('CRÉER LE PERSONNAGE'));
      await tester.pump();
      expect(fakeRepository.createCharacterCallCount, 0);
    });

    testWidgets(
      'build à 2 classes qui remplit le prérequis (Guerrier, clause OU '
      'satisfaite par Dextérité) : aucun bandeau, "Créer le personnage" '
      'activé et la création réussit',
      (tester) async {
        fakeRepository.classCatalogToReturn = const ClassCatalog(
          classes: [_magicien, guerrierOk],
        );
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .state = _fullDraft.copyWith(
          totalLevel: 2,
          primaryClassLevel: 1,
          additionalClasses: const [ClassLevelEntry(classId: 4, level: 1)],
        );

        await pumpSummaryStep(tester);
        await tester.enterText(
          find.byType(TextFormField),
          'Halltesse Ambrelune',
        );
        await tester.pump();

        expect(find.textContaining('nécessite'), findsNothing);
        var button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
        expect(button.onPressed, isNotNull);

        await tester.tap(find.text('CRÉER LE PERSONNAGE'));
        await tester.pumpAndSettle();

        expect(fakeRepository.createCharacterCallCount, 1);
        expect(find.text('Liste des personnages'), findsOneWidget);
      },
    );

    testWidgets(
      'build à 3 classes dont une seule échoue le prérequis (Rôdeur) : le '
      "bandeau ne cite QUE la classe en échec, jamais le Guerrier (qui "
      'remplit le sien) -- rapport `regles-dnd` limité à 2 classes, trou '
      'comblé ici',
      (tester) async {
        fakeRepository.classCatalogToReturn = const ClassCatalog(
          classes: [_magicien, guerrierOk, rodeur],
        );
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .state = _fullDraft.copyWith(
          totalLevel: 3,
          primaryClassLevel: 1,
          additionalClasses: const [
            ClassLevelEntry(classId: 4, level: 1),
            ClassLevelEntry(classId: 7, level: 1),
          ],
        );

        await pumpSummaryStep(tester);
        await tester.enterText(
          find.byType(TextFormField),
          'Halltesse Ambrelune',
        );
        await tester.pump();

        expect(
          find.text('Rôdeur : nécessite Dextérité 13 et Sagesse 13'),
          findsOneWidget,
        );
        // Ni Magicien (classe de départ, int 15 ok) ni Guerrier (clause OU
        // satisfaite par Dextérité) ne doivent apparaître dans le message.
        expect(find.textContaining('Magicien :'), findsNothing);
        expect(find.textContaining('Guerrier :'), findsNothing);

        final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
        expect(button.onPressed, isNull);

        await tester.tap(find.text('CRÉER LE PERSONNAGE'));
        await tester.pump();
        expect(fakeRepository.createCharacterCallCount, 0);
      },
    );
  });

  // Grande police (D192) : x2,0 et x3,0 sur 320x568 dp avec les vraies polices.
  group('grande police : étape Récapitulatif', () {
    for (final scale in creationScaleFactors) {
      testWidgets('x$scale sur 320 dp', (tester) async {
        await useCreationScaledView(tester, scale);
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        for (final step in [
          'step-2',
          'step-3',
          'step-4',
          'step-5',
          'step-6',
          'step-7',
          'step-8',
          'step-9',
        ]) {
          router.push('/characters/new/$step');
        }
        await tester.pumpAndSettle();
        await expectCreationStepFitsScaled(
          tester,
          scale: scale,
          navLabel: 'CRÉER LE PERSONNAGE',
        );
      });
    }
  });
}
