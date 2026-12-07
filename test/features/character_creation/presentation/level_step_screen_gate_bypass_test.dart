// Test de régression QA (ticket Project #7, PR #322) -- vérifie la
// correction des deux bugs enchaînés initialement rapportés par
// `qa-testeur` dans ce même fichier (voir l'historique git pour le repro
// original, qui démontrait un contournement du garde-fou central de
// `LevelStepScreen` -- "Suivant" désactivé tant que `totalLevel != 1" --
// en laissant le brouillon dans un état multiclasse incohérent).
//
// Corrigé dans `providers/character_creation_draft_provider.dart`
// (`setTotalLevel`/`addClass`) ET dans `level_step_screen.dart` (boutons
// désactivés plutôt que message d'erreur -- même pattern que le reste de
// `docs/spec-creation-niveau-n.md` section 7 : "jamais d'état invalide
// affichable quand une désactivation de bouton suffit").
//
// Invariant maintenant garanti à tout instant, après toute mutation du
// brouillon : `primaryClassLevel` + la somme des niveaux de
// `additionalClasses` ne dépasse JAMAIS `totalLevel`.
//
// Repro d'origine, désormais bloqué à chaque étape :
// 1. Niveau total 1 -> 2 (mono-classe, primaryClassLevel suit totalLevel
//    automatiquement, comportement normal, inchangé).
// 2. "+ Ajouter une classe" : DÉSORMAIS désactivé dès que le build est
//    déjà entièrement alloué (allocated == totalLevel) -- le joueur doit
//    d'abord libérer un niveau (ex. diminuer le niveau de la classe de
//    départ) avant de pouvoir ajouter une classe. `addClass()` est
//    également devenu un no-op défensif dans ce cas, pour protéger tout
//    appel direct en plus du bouton désactivé.
// 3. Une fois une classe additionnelle présente et le build entièrement
//    alloué, le bouton "-" de la tuile "Niveau total" se désactive à son
//    tour : `setTotalLevel()` ne peut plus descendre sous le nombre de
//    niveaux déjà alloués, donc "Suivant" ne peut plus se réactiver sur un
//    brouillon multiclasse caché sous un `totalLevel` trompeur.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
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
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/add_class_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/level_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';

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

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..catalogToReturn = const ClassCatalog(classes: [_guerrier, _roublard]);
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .setClass(classId: 1);
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() => GoRouter(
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
        path: '/characters/new/step-3',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Étape suivante'))),
      ),
    ],
  );

  Widget buildTestWidget() => UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: buildTestRouter()),
  );

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
      null;

  bool addClassButtonEnabled(WidgetTester tester) =>
      tester
          .widget<SecondaryButton>(
            find.widgetWithText(SecondaryButton, '+ AJOUTER UNE CLASSE'),
          )
          .onPressed !=
      null;

  void growTestViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  // Cible un `StepperButton` précis par son libellé d'accessibilité
  // ([StepperButton.semanticLabel]) plutôt que par icône : plusieurs
  // `StepperCounter` coexistent à l'écran dès que la section "Répartition
  // par classe" apparaît (tuile "Niveau total" + une `ClassLevelRow` par
  // classe), tous avec les mêmes icônes `Icons.add`/`Icons.remove`.
  Finder stepperButton(String semanticLabel) => find.byWidgetPredicate(
    (widget) =>
        widget is StepperButton && widget.semanticLabel == semanticLabel,
  );

  testWidgets(
    'CORRIGÉ : "+ Ajouter une classe" est désactivé quand le build est déjà '
    "entièrement alloué, empêchant la sur-allocation (allocated > totalLevel)",
    (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Niveau total 1 -> 2 (mono-classe) : primaryClassLevel suit
      // automatiquement, le build est déjà entièrement alloué.
      await tester.tap(stepperButton('Augmenter le niveau total'));
      await tester.pumpAndSettle();
      expect(readDraft().totalLevel, 2);
      expect(readDraft().primaryClassLevel, 2);

      expect(
        addClassButtonEnabled(tester),
        isFalse,
        reason:
            'Aucune place restante (allocated == totalLevel) : le bouton '
            'doit être désactivé plutôt que de permettre une sur-allocation '
            'immédiate, conformément au garde-fou "jamais de somme > N" '
            '(docs/spec-creation-niveau-n.md section 7).',
      );

      // Tenter de taper quand même sur le bouton désactivé ne doit avoir
      // aucun effet (onTap null) : on reste sur l'étape "Niveau", le
      // brouillon est inchangé.
      await tester.tap(find.text('+ AJOUTER UNE CLASSE'));
      await tester.pumpAndSettle();
      expect(find.byType(AddClassStepScreen), findsNothing);

      final draft = readDraft();
      final allocated =
          draft.primaryClassLevel +
          draft.additionalClasses.fold<int>(0, (sum, e) => sum + e.level);
      expect(allocated, draft.totalLevel);
      expect(draft.additionalClasses, isEmpty);
    },
  );

  testWidgets(
    'CORRIGÉ : une fois une classe ajoutée (après avoir libéré de la place), '
    'le bouton "-" du niveau total se désactive avant de pouvoir masquer un '
    'brouillon multiclasse sous un totalLevel trompeur',
    (tester) async {
      growTestViewport(tester);
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Niveau total 1 -> 2 (mono-classe) : primaryClassLevel suit à 2.
      await tester.tap(stepperButton('Augmenter le niveau total'));
      await tester.pumpAndSettle();

      // Build déjà entièrement alloué : impossible d'ajouter une classe
      // tant qu'on n'a pas libéré de place (voir le test précédent).
      expect(addClassButtonEnabled(tester), isFalse);

      // Libère une place en diminuant le niveau de la classe de départ.
      await tester.tap(stepperButton('Diminuer le niveau de Guerrier'));
      await tester.pumpAndSettle();
      expect(readDraft().primaryClassLevel, 1);
      expect(addClassButtonEnabled(tester), isTrue);

      // Ajoute le Roublard : le build redevient entièrement alloué
      // (1 Guerrier + 1 Roublard == totalLevel 2), sans jamais le dépasser.
      await tester.tap(find.text('+ AJOUTER UNE CLASSE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Roublard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AJOUTER'));
      await tester.pumpAndSettle();
      expect(readDraft().additionalClasses, hasLength(1));
      final allocatedAfterAdd =
          readDraft().primaryClassLevel +
          readDraft().additionalClasses.fold<int>(0, (sum, e) => sum + e.level);
      expect(allocatedAfterAdd, readDraft().totalLevel);

      // Tentative du bug d'origine : décrémenter le niveau total alors que
      // le build est entièrement alloué avec une classe additionnelle
      // présente. Le bouton "-" doit maintenant être désactivé.
      final decrementTotalLevel = stepperButton('Diminuer le niveau total');
      expect(
        tester.widget<StepperButton>(decrementTotalLevel).onPressed,
        isNull,
        reason:
            'Le bouton "-" du niveau total doit être désactivé : le build '
            'est entièrement alloué (2 niveaux sur 2 classes), le '
            'décrémenter ferait repasser totalLevel sous le nombre de '
            'niveaux déjà alloués, recréant le brouillon multiclasse caché '
            "qui contournait le garde-fou central (canProceed = totalLevel "
            '== 1) avant correction.',
      );

      await tester.tap(decrementTotalLevel, warnIfMissed: false);
      await tester.pumpAndSettle();

      final draft = readDraft();
      expect(
        draft.totalLevel,
        2,
        reason: 'Le "-" désactivé ne doit avoir eu aucun effet.',
      );
      expect(draft.additionalClasses, hasLength(1));
      expect(draft.primaryClassLevel, 1);
      expect(
        find.text('RÉPARTITION PAR CLASSE'),
        findsOneWidget,
        reason:
            'La section reste affichée : totalLevel == 2 toujours vrai, pas '
            'de masquage trompeur de la classe additionnelle.',
      );
      expect(
        nextEnabled(tester),
        isTrue,
        reason:
            'Garde-fou central levé (ticket Project #7 PR 4/6, une fois la '
            'persistance multiclasse implémentée) : "Suivant" est '
            'maintenant actif dès que le build est entièrement alloué '
            '(allocated == totalLevel), quel que soit N — plus de blocage '
            'systématique à totalLevel == 1.',
      );
    },
  );
}
