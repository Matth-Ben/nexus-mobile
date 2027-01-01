// Tests de widget de l'étape 4/9 de l'assistant de création
// ("Caractéristiques").
//
// Le dépôt de test (`_FakeCharacterCreationRepository`) est injecté via
// `overrideWithValue`, même principe que `race_step_screen_test.dart` :
// cette étape réutilise `raceCatalogProvider` (déjà chargé aux étapes
// précédentes) pour calculer les bonus raciaux, mais ne fait elle-même
// aucun nouvel appel réseau ni écriture — tout passe par le brouillon en
// mémoire (`character_creation_draft_provider.dart`).
//
// `initialLocation` reste l'étape "Historique" (stub) : `AbilityScoreStepScreen`
// est atteinte via un `push`, comme dans la vraie navigation
// (`background_step_screen.dart` pousse `/characters/new/step-4`) — même
// principe que `background_step_screen_test.dart`, nécessaire pour que le
// bouton "Retour" (`context.pop()`) ait effectivement une route à dépiler.
//
// Surface de test agrandie en hauteur (`tester.view.physicalSize`, largeur
// inchangée à 800 logiques comme le reste de la suite) : la hauteur par
// défaut (~600) ne suffit pas à afficher les 6 lignes de caractéristiques
// sans défilement, ce qui ferait manquer certaines lignes aux
// `find.text(...)` (`ListView` ne construit que les éléments visibles).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_edit_snapshot.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_edit_session_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/step_progress_bar.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/character_creation/domain/ability_score_method.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/character_creation_failure.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_option.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/character_creation/presentation/ability_score_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/widgets/draft_autosave_footer.dart';
import 'package:personnages/l10n/app_localizations.dart';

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

  RaceCatalog? catalogToReturn;
  Object? catalogErrorToThrow;
  Completer<RaceCatalog>? catalogCompleter;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async {
    if (catalogCompleter != null) {
      return catalogCompleter!.future;
    }
    if (catalogErrorToThrow != null) {
      throw catalogErrorToThrow!;
    }
    return catalogToReturn ?? const RaceCatalog(races: [], subraces: []);
  }

  // Non exercé par ces tests (étape 4 "Caractéristiques" n'utilise que le
  // catalogue de races) : implémentation minimale requise pour satisfaire
  // `CharacterCreationRepository`.
  @override
  Future<ClassCatalog> fetchClassCatalog() async =>
      const ClassCatalog(classes: []);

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

const _elfe = RaceOption(
  id: 1,
  name: 'Elfe',
  abilityBonuses: {'dex': 2},
  traits: [],
  source: '',
);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository()
      ..catalogToReturn = const RaceCatalog(races: [_elfe], subraces: []);
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/step-3',
      routes: [
        GoRoute(
          path: '/characters/new/step-3',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape historique'))),
        ),
        GoRoute(
          path: '/characters/new/step-4',
          builder: (context, state) => const AbilityScoreStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-5',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape suivante'))),
        ),
        GoRoute(
          path: '/characters/new/asi',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Étape Dons & augmentations')),
          ),
        ),
      ],
    );
    return router;
  }

  Widget buildTestWidget() {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routerConfig: buildTestRouter(),
      ),
    );
  }

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  /// Ligne de caractéristique (`_AbilityRow`) contenant le libellé en
  /// majuscules [label] (ex. 'SAGESSE'), pour scoper une recherche de
  /// bouton +/- ou de texte de modificateur à CETTE ligne plutôt qu'à
  /// l'écran entier — plusieurs lignes peuvent afficher le même
  /// modificateur (ex. deux caractéristiques à +1), une recherche globale
  /// par texte serait alors ambiguë.
  Finder rowFor(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(Row)).first;

  /// Monte l'écran (poussé depuis l'étape "Historique", voir plus haut) sur
  /// une surface assez grande pour afficher les 6 lignes de
  /// caractéristiques sans défilement.
  Future<void> pumpAbilityScoreStep(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/step-4');
    await tester.pumpAndSettle();
  }

  testWidgets(
    'affiche par défaut la méthode "Tableau" avec les 6 caractéristiques '
    'et leur modificateur, bonus racial inclus',
    (WidgetTester tester) async {
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setRace(raceId: 1, subraceId: null, raceCustomText: null);

      await pumpAbilityScoreStep(tester);

      expect(find.text('FORCE'), findsOneWidget);
      expect(find.text('DEXTÉRITÉ'), findsOneWidget);
      expect(find.text('CONSTITUTION'), findsOneWidget);
      expect(find.text('INTELLIGENCE'), findsOneWidget);
      expect(find.text('SAGESSE'), findsOneWidget);
      expect(find.text('CHARISME'), findsOneWidget);

      // Assignation par défaut : str=15, dex=14, con=13, int=12, wis=10,
      // cha=8. Force : 15, pas de bonus racial (Elfe ne bonifie que Dex) →
      // modificateur +2.
      expect(
        find.descendant(
          of: rowFor('FORCE'),
          matching: find.text('Modificateur +2'),
        ),
        findsOneWidget,
      );
      // Dextérité : 14 (base) + 2 (bonus racial Elfe) = 16 → modificateur +3.
      expect(
        find.descendant(
          of: rowFor('DEXTÉRITÉ'),
          matching: find.text('Modificateur +3'),
        ),
        findsOneWidget,
      );
      expect(find.text('15'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
    },
  );

  testWidgets(
    'le titre d\'étape et la barre de progression sont sur le bandeau bois, '
    'pas sur le fond parchemin (non-régression de la dette de fond corrigée '
    'par l\'agent dev-flutter : le bois doit s\'étendre jusque sous '
    'StepProgressBar, comme les étapes 6/9 et 7/9)',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      final title = tester.widget<Text>(find.text('6. Caractéristiques'));
      expect(title.style?.color, AppColors.textOnWood);

      final stepLabel = tester.widget<Text>(find.text('Étape 6 / 11'));
      expect(stepLabel.style?.color, AppColors.textOnWoodMuted);

      final woodBanner = find
          .ancestor(
            of: find.text('CRÉATION'),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ColoredBox && widget.color == AppColors.woodMedium,
            ),
          )
          .first;
      expect(
        find.descendant(of: woodBanner, matching: find.byType(StepProgressBar)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'le bouton "+" échange la valeur avec la caractéristique détenant la '
    'valeur immédiatement supérieure (méthode Tableau)',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      // Sagesse vaut 10 par défaut ; la valeur immédiatement supérieure
      // (12) est détenue par Intelligence.
      final plusButtonInSagesseRow = find.descendant(
        of: rowFor('SAGESSE'),
        matching: find.byIcon(Icons.add),
      );

      await tester.tap(plusButtonInSagesseRow);
      await tester.pumpAndSettle();

      // Sagesse passe à 12 (modificateur +1), Intelligence redescend à 10
      // (modificateur +0) : pas de race choisie dans ce test, aucun bonus
      // racial n'entre en jeu.
      expect(
        find.descendant(
          of: rowFor('SAGESSE'),
          matching: find.text('Modificateur +1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: rowFor('INTELLIGENCE'),
          matching: find.text('Modificateur +0'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'basculer sur "Points" réinitialise les scores à 8 et affiche les '
    'points restants',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      await tester.tap(find.text('POINTS'));
      await tester.pumpAndSettle();

      expect(find.text('Points restants : 27/27'), findsOneWidget);
      expect(
        find.text('8'),
        findsNWidgets(6),
        reason: 'les 6 caractéristiques repartent à 8 en achat par points',
      );
    },
  );

  testWidgets(
    'en méthode "Points", incrémenter une caractéristique décrémente les '
    'points restants du coût marginal',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      await tester.tap(find.text('POINTS'));
      await tester.pumpAndSettle();

      final plusButtonInForceRow = find.descendant(
        of: rowFor('FORCE'),
        matching: find.byIcon(Icons.add),
      );

      await tester.tap(plusButtonInForceRow);
      await tester.pumpAndSettle();

      expect(find.text('Points restants : 26/27'), findsOneWidget);
    },
  );

  testWidgets(
    'basculer sur "Dés" affiche un bouton "Relancer les dés" et des scores '
    'valides',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      await tester.tap(find.text('DÉS'));
      await tester.pumpAndSettle();

      expect(find.text('Relancer les dés'), findsOneWidget);

      // Relancer ne doit pas planter et doit garder 6 lignes affichées.
      await tester.tap(find.text('Relancer les dés'));
      await tester.pumpAndSettle();

      expect(find.text('FORCE'), findsOneWidget);
      expect(find.text('CHARISME'), findsOneWidget);
    },
  );

  testWidgets(
    '"Suivant" est toujours actif (pas de validation bloquante sur cette '
    'étape) et enregistre la méthode et les scores dans le brouillon',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape suivante'), findsOneWidget);
      final draft = readDraft();
      expect(draft.abilityScoreMethod, AbilityScoreMethod.standardArray);
      expect(draft.abilityScores, {
        'str': 15,
        'dex': 14,
        'con': 13,
        'int': 12,
        'wis': 10,
        'cha': 8,
      });
    },
  );

  testWidgets('le bouton "Retour" navigue vers l\'étape précédente', (
    WidgetTester tester,
  ) async {
    await pumpAbilityScoreStep(tester);

    await tester.tap(find.text('RETOUR'));
    await tester.pumpAndSettle();

    expect(find.text('Étape historique'), findsOneWidget);
  });

  testWidgets('revenir sur l\'étape avec un brouillon déjà rempli réhydrate la '
      'méthode et les scores déjà choisis (retour en arrière, '
      'docs/cahier-des-charges/05-ux-navigation.md)', (
    WidgetTester tester,
  ) async {
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .setAbilityScores(
          method: AbilityScoreMethod.pointBuy,
          scores: const {
            'str': 12,
            'dex': 12,
            'con': 12,
            'int': 12,
            'wis': 12,
            'cha': 12,
          },
        );

    await pumpAbilityScoreStep(tester);

    expect(find.text('Points restants : 3/27'), findsOneWidget);
    expect(find.text('12'), findsNWidgets(6));

    await tester.tap(find.text('SUIVANT'));
    await tester.pumpAndSettle();

    expect(readDraft().abilityScores, {
      'str': 12,
      'dex': 12,
      'con': 12,
      'int': 12,
      'wis': 12,
      'cha': 12,
    });
  });

  testWidgets(
    'un aller-retour Tableau -> Points -> Tableau repart proprement sur '
    "l'assignation par défaut du Tableau (pas de score dupliqué/invalide "
    'conservé de la méthode intermédiaire)',
    (WidgetTester tester) async {
      await pumpAbilityScoreStep(tester);

      // Permute d'abord Sagesse/Intelligence pour s'assurer que l'écran ne
      // repart pas juste "par coïncidence" de l'assignation par défaut :
      // Sagesse (10) <-> Intelligence (12).
      await tester.tap(
        find.descendant(
          of: rowFor('SAGESSE'),
          matching: find.byIcon(Icons.add),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: rowFor('SAGESSE'),
          matching: find.text('Modificateur +1'),
        ),
        findsOneWidget,
        reason: 'Sagesse doit valoir 12 après la permutation',
      );

      // Bascule sur "Points" : repart à 8 partout (déjà couvert par un
      // autre test), puis revient sur "Tableau".
      await tester.tap(find.text('POINTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TABLEAU'));
      await tester.pumpAndSettle();

      // Le retour sur "Tableau" doit repartir sur l'assignation par défaut
      // canonique (str=15, dex=14, con=13, int=12, wis=10, cha=8), PAS sur
      // la permutation faite avant de basculer, et pas non plus sur un état
      // incohérent hérité de "Points" (ex. un 8 qui resterait affiché sur
      // une caractéristique alors que le pool du Tableau ne permet pas six
      // fois la valeur 8).
      expect(
        find.descendant(
          of: rowFor('SAGESSE'),
          matching: find.text('Modificateur +0'),
        ),
        findsOneWidget,
        reason: 'Sagesse doit être revenue à sa valeur par défaut (10)',
      );
      expect(
        find.descendant(
          of: rowFor('INTELLIGENCE'),
          matching: find.text('Modificateur +1'),
        ),
        findsOneWidget,
        reason: 'Intelligence doit être revenue à sa valeur par défaut (12)',
      );
      // Le pool des 6 valeurs du Tableau standard est de nouveau entier :
      // aucune valeur du "Points" (8 partout) ne doit persister.
      expect(find.text('15'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('13'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
    },
  );

  group('édition 2024 (chantier différenciation 2014/2024 pour les races, '
      '24/10/2026) : le bonus racial fixe du catalogue est ignoré, choix '
      'libre systématique', () {
    testWidgets('le bonus racial FIXE de l\'Elfe (+2 Dex) n\'est PAS appliqué '
        'automatiquement : la carte "Bonus racial au choix" est affichée', (
      WidgetTester tester,
    ) async {
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setEdition('2024');
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setRace(raceId: 1, subraceId: null, raceCustomText: null);

      await pumpAbilityScoreStep(tester);

      expect(find.text('Bonus racial au choix'), findsOneWidget);
      // Dextérité reste à son score de base (14, modificateur +2) : le
      // bonus racial fixe de l'Elfe (+2 Dex) n'est pas ajouté tant que ce
      // n'est pas un choix du joueur.
      expect(
        find.descendant(
          of: rowFor('DEXTÉRITÉ'),
          matching: find.text('Modificateur +2'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      '"Suivant" reste bloqué tant que le choix libre +2/+1 n\'est pas '
      'entièrement réparti, même pour une race à bonus fixe en base',
      (WidgetTester tester) async {
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .setEdition('2024');
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .setRace(raceId: 1, subraceId: null, raceCustomText: null);

        await pumpAbilityScoreStep(tester);

        final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
        expect(button.onPressed, isNull);
      },
    );

    testWidgets('une fois le choix libre réparti (+2 Dex / +1 Con), "Suivant" '
        'enregistre ce choix dans racialBonusChoices, PAS le bonus fixe du '
        'catalogue', (WidgetTester tester) async {
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setEdition('2024');
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setRace(raceId: 1, subraceId: null, raceCustomText: null);

      await pumpAbilityScoreStep(tester);

      // Le motif "+2 / +1" affiche deux lignes de chips (une par bonus),
      // chacune listant les 6 caractéristiques : le premier "Dex" trouvé
      // est celui de la ligne "+2", le dernier "Con" celui de la ligne
      // "+1" — voir `widgets/racial_bonus_choice_card.dart::_buildFlexible`.
      await tester.tap(find.widgetWithText(FilterChip, 'Dex').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Con').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().racialBonusChoices, {'dex': 2, 'con': 1});
    });
  });

  group('ticket Project #7 PR 3/6 : routage conditionnel vers "Dons & '
      'augmentations"', () {
    testWidgets(
      'mono-classe niveau 1 (cas majoritaire) : "Suivant" va directement à '
      "l'étape suivante, jamais à l'écran Dons & augmentations",
      (WidgetTester tester) async {
        await pumpAbilityScoreStep(tester);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(find.text('Étape suivante'), findsOneWidget);
        expect(find.text('Étape Dons & augmentations'), findsNothing);
      },
    );

    testWidgets(
      'classe de départ niveau 4 (seuil ASI atteint) : "Suivant" va à '
      "l'écran Dons & augmentations plutôt qu'à l'étape suivante",
      (WidgetTester tester) async {
        final notifier = container.read(
          characterCreationDraftControllerProvider.notifier,
        );
        notifier.setClass(classId: 5);
        // `additionalClasses` encore vide à ce stade : `setTotalLevel`
        // met aussi à jour `primaryClassLevel` dans ce cas (voir sa doc de
        // classe), ce qui suffit à placer la classe de départ au niveau 4.
        notifier.setTotalLevel(4);

        await pumpAbilityScoreStep(tester);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(find.text('Étape Dons & augmentations'), findsOneWidget);
        expect(find.text('Étape suivante'), findsNothing);
      },
    );

    testWidgets(
      'classe additionnelle au seuil ASI (classe de départ niveau 1) : '
      "l'écran Dons & augmentations est tout de même déclenché",
      (WidgetTester tester) async {
        final notifier = container.read(
          characterCreationDraftControllerProvider.notifier,
        );
        notifier.setClass(classId: 5);
        notifier.setTotalLevel(5);
        notifier.setPrimaryClassLevel(1);
        notifier.addClass(9);
        notifier.setAdditionalClassLevel(index: 0, level: 4);

        await pumpAbilityScoreStep(tester);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(find.text('Étape Dons & augmentations'), findsOneWidget);
      },
    );

    testWidgets(
      'mode modification : jamais vers "Dons & augmentations", même à un '
      'niveau qui franchirait un seuil ASI',
      (WidgetTester tester) async {
        const draft = CharacterCreationDraft(
          raceId: 1,
          abilityScores: {
            'str': 16,
            'dex': 14,
            'con': 14,
            'int': 10,
            'wis': 12,
            'cha': 8,
          },
        );
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .replaceWith(draft);
        container
            .read(characterEditSessionControllerProvider.notifier)
            .start(
              CharacterEditSession(
                snapshot: CharacterEditSnapshot(
                  characterId: 'c1',
                  name: 'Brunhilde',
                  primaryClassId: 2,
                  primaryClassLevel: 8,
                  totalLevel: 8,
                  maxHp: 40,
                  currentHp: 40,
                  raceId: 1,
                ),
                originalDraft: draft,
              ),
            );

        await pumpAbilityScoreStep(tester);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(find.text('Étape suivante'), findsOneWidget);
        expect(find.text('Étape Dons & augmentations'), findsNothing);
      },
    );
  });

  group('aide contextuelle / abandon (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section 3)', () {
    testWidgets(
      'icône "?" du bandeau ouvre l\'aide de l\'étape 5 "Caractéristiques"',
      (tester) async {
        await pumpAbilityScoreStep(tester);

        await tester.tap(find.byIcon(Icons.help_outline));
        await tester.pumpAndSettle();

        expect(find.text('6. CARACTÉRISTIQUES'), findsOneWidget);
      },
    );

    testWidgets(
      'lien "Abandonner" du pied de page ouvre la confirmation d\'abandon, '
      'une fois le contenu réel chargé',
      (tester) async {
        await pumpAbilityScoreStep(tester);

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

    testWidgets('lien "Abandonner" du pied de page reste accessible pendant le '
        'chargement du catalogue de races (régression corrigée : avant, seule '
        'l\'icône croix du bandeau, disparue avec `DraftAutosaveFooter`, '
        'permettait d\'abandonner depuis cet état)', (tester) async {
      fakeRepository.catalogCompleter = Completer<RaceCatalog>();

      await tester.pumpWidget(buildTestWidget());
      router.push('/characters/new/step-4');
      await tester.pump();

      expect(find.byType(DraftAutosaveFooter), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(DraftAutosaveFooter),
          matching: find.text('Abandonner'),
        ),
      );
      // `pump(duration)` plutôt que `pumpAndSettle()` : voir
      // `race_step_screen_test.dart` pour le rationale (le
      // `CircularProgressIndicator` du `Completer` jamais résolu anime
      // indéfiniment, `pumpAndSettle()` ne convergerait jamais).
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Abandonner la création ?'), findsOneWidget);
    });

    testWidgets(
      'lien "Abandonner" du pied de page reste accessible même en état '
      "d'erreur de chargement du catalogue de races (régression corrigée : "
      'avant, seul "Retour" restait disponible depuis cet état, sans aucun '
      'moyen de revenir à la confirmation d\'abandon)',
      (tester) async {
        fakeRepository.catalogErrorToThrow = const CharacterCreationFailure(
          'Impossible de charger les bonus raciaux. Réessayez.',
        );

        await pumpAbilityScoreStep(tester);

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
  });

  group('mode modification (personnage existant)', () {
    const finalScores = {
      'str': 16,
      'dex': 14,
      'con': 14,
      'int': 10,
      'wis': 12,
      'cha': 8,
    };

    void startEditSession({int totalLevel = 5}) {
      const draft = CharacterCreationDraft(
        raceId: 1,
        abilityScores: finalScores,
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(draft);
      container
          .read(characterEditSessionControllerProvider.notifier)
          .start(
            CharacterEditSession(
              snapshot: CharacterEditSnapshot(
                characterId: 'c1',
                name: 'Brunhilde',
                primaryClassId: 2,
                primaryClassLevel: totalLevel,
                totalLevel: totalLevel,
                maxHp: 40,
                currentHp: 40,
                raceId: 1,
              ),
              originalDraft: draft,
            ),
          );
    }

    testWidgets(
      'saisie libre des scores finaux : pas de choix de méthode, bandeau '
      '« MODIFICATION », +/- modifient directement le score final',
      (WidgetTester tester) async {
        startEditSession();
        await pumpAbilityScoreStep(tester);

        expect(find.text('MODIFICATION'), findsOneWidget);
        expect(find.text('Tableau'), findsNothing);
        expect(find.textContaining('Scores finaux'), findsOneWidget);
        expect(find.text('Annuler les modifications'), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: rowFor('FORCE'),
            matching: find.byIcon(Icons.add),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().abilityScores, {...finalScores, 'str': 17});
        expect(readDraft().abilityScoreMethod, isNull);
      },
    );

    testWidgets('race modifiée : rappel des bonus raciaux avant/après', (
      WidgetTester tester,
    ) async {
      startEditSession();
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setRace(raceId: 99, subraceId: null);
      await pumpAbilityScoreStep(tester);

      expect(find.textContaining('Race modifiée'), findsOneWidget);
      expect(find.textContaining('avant : +2 Dex'), findsOneWidget);
    });
  });

  // Grande police (D192) : x2,0 et x3,0 sur 320x568 dp avec les vraies polices.
  group('grande police : étape Caractéristiques', () {
    for (final scale in creationScaleFactors) {
      testWidgets('x$scale sur 320 dp', (tester) async {
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .setRace(raceId: 1, subraceId: null, raceCustomText: null);
        await useCreationScaledView(tester, scale);
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/new/step-4');
        await tester.pumpAndSettle();
        await expectCreationStepFitsScaled(tester, scale: scale);
      });
    }
  });
}
