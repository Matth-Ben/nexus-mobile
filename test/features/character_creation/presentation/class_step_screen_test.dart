// Tests de widget de l'étape 2/9 de l'assistant de création ("Classe").
//
// Même principe que `race_step_screen_test.dart` : dépôt factice injecté via
// `overrideWithValue`, aucun appel réseau réel. Pas de sous-classe ni de
// "classe personnalisée" à tester ici (contrairement à Race) : "Suivant"
// s'active dès qu'une classe est sélectionnée.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/character_edit_snapshot.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_edit_session_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/core/widgets/selectable_option_tile.dart';
import 'package:personnages/core/widgets/step_progress_bar.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/character_creation/data/subclass_choice_repository.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/character_creation_failure.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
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
import 'package:personnages/features/character_creation/presentation/class_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/subclass_choice_providers.dart';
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

  ClassCatalog? catalogToReturn;
  Object? catalogErrorToThrow;
  Completer<ClassCatalog>? catalogCompleter;

  @override
  Future<RaceCatalog> fetchRaceCatalog() async =>
      const RaceCatalog(races: [], subraces: []);

  @override
  Future<ClassCatalog> fetchClassCatalog() async {
    if (catalogCompleter != null) {
      return catalogCompleter!.future;
    }
    if (catalogErrorToThrow != null) {
      throw catalogErrorToThrow!;
    }
    return catalogToReturn ?? const ClassCatalog(classes: []);
  }

  // Non exercé par ces tests (étape 2 "Classe" uniquement) : implémentation
  // minimale requise pour satisfaire `CharacterCreationRepository`.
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
  SubclassChoiceCatalog catalog = const SubclassChoiceCatalog(
    optionsByClassId: {},
  );
  Object? errorToThrow;
  Completer<SubclassChoiceCatalog>? completer;
  int calls = 0;

  @override
  Future<SubclassChoiceCatalog> fetchLevelOneSubclassChoices() async {
    calls++;
    if (completer != null) return completer!.future;
    if (errorToThrow != null) throw errorToThrow!;
    return catalog;
  }

  @override
  Future<SubclassChoiceCatalog> fetchSubclassChoices() async {
    if (errorToThrow != null) throw errorToThrow!;
    return catalog;
  }
}

const _magicien = ClassOption(
  id: 1,
  name: 'Magicien',
  description: 'Érudit de la magie arcanique.',
  hitDie: 6,
);

const _guerrier = ClassOption(
  id: 2,
  name: 'Guerrier',
  description: 'Maître du combat.',
  hitDie: 10,
);

/// `classes.id = 5`, le VRAI id du Guerrier (correctif D99,
/// `docs/dette-technique.md`) — distinct de [_guerrier] ci-dessus (id de
/// fixture 2, sans rapport avec les ids réels, utilisé par les tests
/// préexistants qui ne testent pas `ClassChoiceRules`).
const _realGuerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: 'Maître du combat.',
  hitDie: 10,
);

/// `classes.id = 8`, le VRAI id du Rôdeur (correctif D99,
/// `docs/dette-technique.md`) — même rationale que [_realGuerrier].
const _realRodeur = ClassOption(
  id: 8,
  name: 'Rôdeur',
  description: 'Traqueur.',
  hitDie: 10,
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

  tearDown(() {
    container.dispose();
  });

  // `initialLocation` reste l'étape "Race" (stub) : `ClassStepScreen` est
  // atteinte via un `push`, comme dans la vraie navigation
  // (`race_step_screen.dart` pousse `/characters/new/step-2`). Nécessaire pour
  // que `context.pop()` du bouton "Retour" ait bien une route précédente sur
  // la pile (contrairement à `RaceStepScreen`, `ClassStepScreen._goBack` n'a
  // pas de repli `context.go('/')` : elle suppose toujours être poussée).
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
          builder: (context, state) => const ClassStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/subclass',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape sous-classe'))),
        ),
        GoRoute(
          // Correctif D99 : stub de `ClassChoiceStepScreen`, testé dans son
          // propre fichier (`class_choice_step_screen_test.dart`) — ici on
          // vérifie seulement que `ClassStepScreen` pousse bien cette route.
          path: '/characters/new/class-choice',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Étape choix de classe')),
          ),
        ),
        GoRoute(
          path: '/characters/new/step-3',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape suivante'))),
        ),
        GoRoute(
          // Nouvelle étape "Niveau" (ticket Project #7) : stub texte DISTINCT
          // de '/characters/new/step-3' ci-dessus (code-reviewer, PR #322) —
          // en création (hors édition), `ClassStepScreen` pousse désormais
          // celle-ci à la place. Un texte identique aux deux stubs rendrait
          // les assertions ci-dessous incapables de prouver qu'une session de
          // modification évite bien cette étape (ou l'inverse en création) en
          // cas d'inversion accidentelle de la condition.
          path: '/characters/new/level',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Niveau'))),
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

  Future<void> pumpClassStep(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/step-2');
    await tester.pumpAndSettle();
  }

  testWidgets(
    'affiche un indicateur de chargement pendant la récupération, avec un '
    'pied de page "Abandonner" toujours accessible (régression corrigée : '
    'avant, seule l\'icône croix du bandeau, disparue avec '
    '`DraftAutosaveFooter`, permettait d\'abandonner depuis cet état)',
    (WidgetTester tester) async {
      fakeRepository.catalogCompleter = Completer<ClassCatalog>();

      await tester.pumpWidget(buildTestWidget());
      router.push('/characters/new/step-2');
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Voir race_step_screen_test.dart pour le rationale : le bandeau bois
      // complet ne doit apparaître qu'une fois les données chargées.
      expect(find.byType(StepProgressBar), findsNothing);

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
    },
  );

  testWidgets('affiche la liste des classes avec leur résumé', (
    WidgetTester tester,
  ) async {
    fakeRepository.catalogToReturn = const ClassCatalog(
      classes: [_magicien, _guerrier],
    );

    await pumpClassStep(tester);

    expect(find.text('Magicien'), findsOneWidget);
    expect(
      find.text('Érudit de la magie arcanique. · dé de vie d6'),
      findsOneWidget,
    );
    expect(find.text('Guerrier'), findsOneWidget);
    expect(find.text('Maître du combat. · dé de vie d10'), findsOneWidget);
  });

  testWidgets(
    'le titre d\'étape et la barre de progression sont sur le bandeau bois, '
    'pas sur le fond parchemin (non-régression de la dette de fond corrigée '
    'par l\'agent dev-flutter : le bois doit s\'étendre jusque sous '
    'StepProgressBar, comme les étapes 6/9 et 7/9)',
    (WidgetTester tester) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier],
      );

      await pumpClassStep(tester);

      final title = tester.widget<Text>(find.text('3. Classe'));
      expect(title.style?.color, AppColors.textOnWood);

      final stepLabel = tester.widget<Text>(find.text('Étape 3 / 11'));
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
    'affiche un état d\'erreur avec un bouton "Réessayer" si le catalogue '
    'échoue à charger',
    (WidgetTester tester) async {
      fakeRepository.catalogErrorToThrow = const CharacterCreationFailure(
        'Impossible de charger les classes disponibles. Réessayez.',
      );

      await pumpClassStep(tester);

      expect(
        find.text(
          'Impossible de charger les classes disponibles. '
          'Réessayez.',
        ),
        findsOneWidget,
      );

      fakeRepository.catalogErrorToThrow = null;
      fakeRepository.catalogToReturn = const ClassCatalog(classes: [_magicien]);

      await tester.tap(find.text('RÉESSAYER'));
      await tester.pumpAndSettle();

      expect(find.text('Magicien'), findsOneWidget);
    },
  );

  testWidgets('le bouton "Suivant" est désactivé tant qu\'aucune classe '
      'n\'est sélectionnée', (WidgetTester tester) async {
    fakeRepository.catalogToReturn = const ClassCatalog(classes: [_magicien]);

    await pumpClassStep(tester);

    await tester.tap(find.text('SUIVANT'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(readDraft(), const CharacterCreationDraft());
    expect(find.text('Étape suivante'), findsNothing);
  });

  testWidgets(
    'sélectionner une classe active "Suivant" et met à jour le brouillon',
    (WidgetTester tester) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier],
      );

      await pumpClassStep(tester);

      await tester.tap(find.text('Guerrier'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft(), const CharacterCreationDraft(classId: 2));
      expect(find.text('Étape Niveau'), findsOneWidget);
    },
  );

  testWidgets('changer de sélection avant de valider envoie la dernière classe '
      'choisie', (WidgetTester tester) async {
    fakeRepository.catalogToReturn = const ClassCatalog(
      classes: [_magicien, _guerrier],
    );

    await pumpClassStep(tester);

    await tester.tap(find.text('Magicien'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guerrier'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SUIVANT'));
    await tester.pumpAndSettle();

    expect(readDraft(), const CharacterCreationDraft(classId: 2));
  });

  testWidgets('le bouton "Retour" revient à l\'étape Race', (
    WidgetTester tester,
  ) async {
    fakeRepository.catalogToReturn = const ClassCatalog(classes: [_magicien]);

    await pumpClassStep(tester);

    await tester.tap(find.text('RETOUR'));
    await tester.pumpAndSettle();

    expect(find.text('Étape Race'), findsOneWidget);
  });

  testWidgets(
    'le bouton "Retour" utilise la variante "parchemin" du bouton secondaire '
    '(maquette 03_étape_2_classe.png)',
    (WidgetTester tester) async {
      fakeRepository.catalogToReturn = const ClassCatalog(classes: [_magicien]);

      await pumpClassStep(tester);

      final backButton = tester
          .widgetList<SecondaryButton>(find.byType(SecondaryButton))
          .firstWhere((button) => button.label == 'Retour');

      expect(backButton.surface, SecondaryButtonSurface.parchment);
    },
  );

  testWidgets(
    'une classe sans traduction résolue (id absent des tables translations) '
    'affiche un libellé générique et reste sélectionnable',
    (WidgetTester tester) async {
      const untranslated = ClassOption(
        id: 99,
        name: 'Classe #99',
        description: '',
        hitDie: 8,
      );
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, untranslated],
      );

      await pumpClassStep(tester);

      expect(find.text('Classe #99'), findsOneWidget);
      // Description vide -> `summaryLine` omet le segment description et le
      // séparateur ' · ' orphelin (voir `class_row_mapper_test.dart`).
      expect(find.text('dé de vie d8'), findsOneWidget);

      await tester.tap(find.text('Classe #99'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft(), const CharacterCreationDraft(classId: 99));
    },
  );

  testWidgets('un catalogue de classes vide n\'affiche aucune ligne et laisse '
      '"Suivant" désactivé, sans crash', (WidgetTester tester) async {
    fakeRepository.catalogToReturn = const ClassCatalog(classes: []);

    await pumpClassStep(tester);

    expect(find.byType(Text), findsWidgets);
    expect(find.text('Magicien'), findsNothing);
    expect(find.text('Guerrier'), findsNothing);

    await tester.tap(find.text('SUIVANT'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(readDraft(), const CharacterCreationDraft());
    expect(find.text('Étape suivante'), findsNothing);
  });

  testWidgets(
    'revenir sur l\'étape avec un brouillon déjà rempli affiche la classe '
    'déjà choisie (retour en arrière depuis une étape suivante, '
    'docs/cahier-des-charges/05-ux-navigation.md)',
    (WidgetTester tester) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier],
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setClass(classId: 2);

      await pumpClassStep(tester);

      final tiles = tester.widgetList<SelectableOptionTile>(
        find.byType(SelectableOptionTile),
      );
      expect(
        tiles.firstWhere((tile) => tile.title == 'Guerrier').selected,
        true,
      );
      expect(
        tiles.firstWhere((tile) => tile.title == 'Magicien').selected,
        false,
      );

      // "Suivant" doit déjà être actif : pas besoin de re-sélectionner.
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft(), const CharacterCreationDraft(classId: 2));
    },
  );

  group('choix nommé de classe au niveau 1 (correctif D99, '
      'docs/dette-technique.md)', () {
    testWidgets('Guerrier (classes.id = 5) : "Suivant" pousse '
        "'/characters/new/class-choice', pas la logique sous-classe", (
      WidgetTester tester,
    ) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _realGuerrier],
      );

      await pumpClassStep(tester);

      await tester.tap(find.text('Guerrier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft(), const CharacterCreationDraft(classId: 5));
      expect(find.text('Étape choix de classe'), findsOneWidget);
      expect(find.text('Étape sous-classe'), findsNothing);
      // Le catalogue de sous-classes n'a même pas besoin d'être résolu
      // pour cette classe : aucun appel réseau supplémentaire déclenché
      // par ce court-circuit.
    });

    testWidgets(
      'une classe non concernée (Magicien) continue de suivre la logique '
      'sous-classe existante, inchangée',
      (WidgetTester tester) async {
        fakeRepository.catalogToReturn = const ClassCatalog(
          classes: [_magicien],
        );

        await pumpClassStep(tester);

        await tester.tap(find.text('Magicien'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(find.text('Étape choix de classe'), findsNothing);
        expect(find.text('Étape Niveau'), findsOneWidget);
      },
    );
  });

  group('aide contextuelle / abandon (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section 3)', () {
    testWidgets('icône "?" du bandeau ouvre l\'aide de l\'étape 2 "Classe"', (
      tester,
    ) async {
      await pumpClassStep(tester);

      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();

      expect(find.text('3. CLASSE'), findsOneWidget);
    });

    testWidgets(
      'lien "Abandonner" du pied de page ouvre la confirmation d\'abandon',
      (tester) async {
        await pumpClassStep(tester);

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
      'lien "Abandonner" du pied de page reste accessible même en état '
      "d'erreur de chargement du catalogue (régression corrigée : avant, "
      'seul "Retour" restait disponible depuis cet état, sans aucun moyen '
      'de revenir à la confirmation d\'abandon)',
      (tester) async {
        fakeRepository.catalogErrorToThrow = const CharacterCreationFailure(
          'Impossible de charger les classes disponibles. Réessayez.',
        );

        await pumpClassStep(tester);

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

  // Le choix de sous-classe au niveau 1 (Clerc, Occultiste, Ensorceleur)
  // n'est plus traité sur CET écran (voir `SubclassStepScreen` et sa
  // suite de tests dédiée, `subclass_step_screen_test.dart`) : "Suivant"
  // s'active dès qu'une classe est choisie, quelle qu'elle soit, et
  // `ClassStepScreen._submit` décide seul de la navigation (étape
  // "Sous-classe" ou étape 3/9 directement) selon que le catalogue de
  // sous-classes indique cette classe comme concernée.
  group('navigation conditionnelle vers l\'étape "Sous-classe"', () {
    const clerc = ClassOption(
      id: 3,
      name: 'Clerc',
      description: 'Prêtre.',
      hitDie: 8,
    );
    const vie = SubclassChoiceOption(id: 31, name: 'Domaine de la Vie');
    const guerre = SubclassChoiceOption(id: 32, name: 'Domaine de la Guerre');

    void givenClericCatalog({List<SubclassChoiceOption>? options}) {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier, clerc],
      );
      fakeSubclassRepository.catalog = SubclassChoiceCatalog(
        optionsByClassId: {
          3: options ?? const [vie, guerre],
        },
      );
    }

    Future<void> pumpClassStepWithoutSettling(WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      router.push('/characters/new/step-2');
      await tester.pump();
      await tester.pump();
    }

    bool nextEnabled(WidgetTester tester) =>
        tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
        null;

    testWidgets(
      'classe non concernée : "Suivant" actif immédiatement, navigue vers '
      'l\'étape 3/9 sans passer par l\'étape "Sous-classe"',
      (tester) async {
        givenClericCatalog();
        await pumpClassStep(tester);

        await tester.tap(find.text('Guerrier'));
        await tester.pumpAndSettle();

        expect(nextEnabled(tester), isTrue);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 2);
        expect(readDraft().subclassId, isNull);
        expect(find.text('Étape Niveau'), findsOneWidget);
        expect(find.text('Étape sous-classe'), findsNothing);
      },
    );

    testWidgets(
      'classe concernée : "Suivant" actif immédiatement (le choix se fait '
      'sur sa propre étape), navigue vers "/characters/new/subclass" sans '
      'écrire de subclassId',
      (tester) async {
        givenClericCatalog();
        await pumpClassStep(tester);

        await tester.tap(find.text('Clerc'));
        await tester.pumpAndSettle();

        expect(nextEnabled(tester), isTrue);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 3);
        expect(readDraft().subclassId, isNull);
        expect(find.text('Étape sous-classe'), findsOneWidget);
        expect(find.text('Étape suivante'), findsNothing);
      },
    );

    testWidgets('catalogue en cours de chargement : "Suivant" reste actif, la '
        'navigation attend la réponse réseau avant de trancher (classe non '
        'concernée -> étape 3/9)', (tester) async {
      givenClericCatalog();
      fakeSubclassRepository.completer = Completer<SubclassChoiceCatalog>();
      await pumpClassStepWithoutSettling(tester);

      await tester.tap(find.text('Guerrier'));
      await tester.pump();

      expect(nextEnabled(tester), isTrue);

      await tester.tap(find.text('SUIVANT'));
      await tester.pump();
      expect(find.text('Étape suivante'), findsNothing);

      fakeSubclassRepository.completer!.complete(
        fakeSubclassRepository.catalog,
      );
      await tester.pumpAndSettle();

      expect(readDraft().classId, 2);
      expect(find.text('Étape Niveau'), findsOneWidget);
      expect(find.text('Étape sous-classe'), findsNothing);
    });

    testWidgets(
      'catalogue en cours de chargement : la navigation attend la réponse '
      'réseau avant de trancher (classe concernée -> étape "Sous-classe")',
      (tester) async {
        givenClericCatalog();
        fakeSubclassRepository.completer = Completer<SubclassChoiceCatalog>();
        await pumpClassStepWithoutSettling(tester);

        await tester.tap(find.text('Clerc'));
        await tester.pump();
        await tester.tap(find.text('SUIVANT'));
        await tester.pump();
        expect(find.text('Étape sous-classe'), findsNothing);

        fakeSubclassRepository.completer!.complete(
          fakeSubclassRepository.catalog,
        );
        await tester.pumpAndSettle();

        expect(readDraft().classId, 3);
        expect(readDraft().subclassId, isNull);
        expect(find.text('Étape sous-classe'), findsOneWidget);
      },
    );

    testWidgets(
      'catalogue indisponible (ni réseau ni cache) : "Suivant" actif, '
      'navigue directement vers l\'étape 3/9 (dégradé "aucune sous-classe '
      'requise")',
      (tester) async {
        givenClericCatalog();
        fakeSubclassRepository.errorToThrow = const CharacterCreationFailure(
          'x',
        );
        await pumpClassStep(tester);

        await tester.tap(find.text('Clerc'));
        await tester.pumpAndSettle();

        expect(nextEnabled(tester), isTrue);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 3);
        expect(readDraft().subclassId, isNull);
        expect(find.text('Étape Niveau'), findsOneWidget);
        expect(find.text('Étape sous-classe'), findsNothing);
      },
    );

    testWidgets(
      'liste d\'options vide (cas défensif) : "Suivant" actif, navigue '
      'malgré tout vers l\'étape "Sous-classe" (classe connue concernée)',
      (tester) async {
        givenClericCatalog(options: const []);
        await pumpClassStep(tester);

        await tester.tap(find.text('Clerc'));
        await tester.pumpAndSettle();

        expect(nextEnabled(tester), isTrue);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 3);
        expect(readDraft().subclassId, isNull);
        expect(find.text('Étape sous-classe'), findsOneWidget);
      },
    );

    testWidgets(
      'revenir sur l\'étape SANS changer de classe et retaper "Suivant" ne '
      'doit pas effacer un choix de sous-classe déjà fait sur '
      '`SubclassStepScreen`, ni les choix de sorts qui en dépendent '
      '(régression : `_submit` passait `subclassId: null` inconditionnellement)',
      (tester) async {
        givenClericCatalog();
        // Simule un retour en arrière depuis `SubclassStepScreen` (a écrit
        // subclassId) puis `SpellsStepScreen` (a écrit les choix de sorts).
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .setClass(classId: 3, subclassId: 31);
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .setSpells(
              classCantripChoices: const ['Lumière'],
              classLevelOneSpellChoices: const ['Soins'],
            );

        await pumpClassStep(tester);

        // "Clerc" doit déjà apparaître sélectionné (réhydratation) : on ne
        // retape aucune tuile, on retape directement "Suivant".
        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 3);
        expect(readDraft().subclassId, 31);
        expect(readDraft().classCantripChoices, ['Lumière']);
        expect(readDraft().classLevelOneSpellChoices, ['Soins']);
        expect(find.text('Étape sous-classe'), findsOneWidget);
      },
    );
  });

  group('mode modification (personnage existant)', () {
    void startEditSession({required int totalLevel}) {
      const draft = CharacterCreationDraft(classId: 2);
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
              ),
              originalDraft: draft,
            ),
          );
    }

    testWidgets('au-delà du niveau 1 : classe verrouillée, message affiché, '
        '"Suivant" passe directement à l\'étape 3 sans rien changer', (
      WidgetTester tester,
    ) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier],
      );
      startEditSession(totalLevel: 5);
      await pumpClassStep(tester);

      expect(find.textContaining("modifiées qu'au niveau 1"), findsOneWidget);

      await tester.tap(find.text('Magicien'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape suivante'), findsOneWidget);
      expect(readDraft().classId, 2);
    });

    testWidgets('au niveau 1 : la classe reste modifiable', (
      WidgetTester tester,
    ) async {
      fakeRepository.catalogToReturn = const ClassCatalog(
        classes: [_magicien, _guerrier],
      );
      startEditSession(totalLevel: 1);
      await pumpClassStep(tester);

      expect(find.textContaining("modifiées qu'au niveau 1"), findsNothing);

      await tester.tap(find.text('Magicien'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(readDraft().classId, 1);
    });

    testWidgets(
      'correctif D102 (docs/dette-technique.md) : au niveau 1, choisir le '
      'Guerrier (classes.id = 5, choix nommé de classe niveau 1 — '
      'ClassChoiceRules.isConcerned) pousse '
      "'/characters/new/class-choice' en mode modification, exactement "
      'comme à la création (voir le groupe "choix nommé de classe au '
      'niveau 1" ci-dessus) — `CharacterEditHydrator`/'
      '`CharacterEditPlanner`/`CharacterEditRepository` pré-remplissent et '
      'persistent désormais `classFeatureChoiceValue` au même titre que la '
      'classe elle-même',
      (WidgetTester tester) async {
        fakeRepository.catalogToReturn = const ClassCatalog(
          classes: [_magicien, _realGuerrier],
        );
        startEditSession(totalLevel: 1);
        await pumpClassStep(tester);

        await tester.tap(find.text('Guerrier'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 5);
        expect(find.text('Étape choix de classe'), findsOneWidget);
        expect(find.text('Étape suivante'), findsNothing);
      },
    );

    testWidgets(
      'correctif D102 (docs/dette-technique.md) : même constat pour le '
      'Rôdeur (classes.id = 8, choix nommé "Ennemi juré") — même garde-fou '
      'que le Guerrier ci-dessus, cas distinct exigé par le correctif',
      (WidgetTester tester) async {
        fakeRepository.catalogToReturn = const ClassCatalog(
          classes: [_magicien, _realRodeur],
        );
        startEditSession(totalLevel: 1);
        await pumpClassStep(tester);

        await tester.tap(find.text('Rôdeur'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(readDraft().classId, 8);
        expect(find.text('Étape choix de classe'), findsOneWidget);
        expect(find.text('Étape suivante'), findsNothing);
      },
    );

    testWidgets(
      'correctif D102 (docs/dette-technique.md) : au-delà du niveau 1, le '
      'choix nommé de classe reste hors de portée en édition (classe '
      'verrouillée, "Suivant" passe directement à l\'étape suivante, même '
      'garde-fou que le changement de classe/sous-classe)',
      (WidgetTester tester) async {
        fakeRepository.catalogToReturn = const ClassCatalog(
          classes: [_magicien, _realGuerrier],
        );
        startEditSession(totalLevel: 5);
        await pumpClassStep(tester);

        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();

        expect(find.text('Étape choix de classe'), findsNothing);
        expect(find.text('Étape suivante'), findsOneWidget);
      },
    );
  });

  // Grande police (D192) : x2,0 et x3,0 sur 320x568 dp avec les vraies polices.
  group('grande police : étape Classe', () {
    for (final scale in creationScaleFactors) {
      testWidgets('x$scale sur 320 dp', (tester) async {
        fakeRepository.catalogToReturn = const ClassCatalog(
          classes: [_magicien, _guerrier, _realGuerrier, _realRodeur],
        );
        await useCreationScaledView(tester, scale);
        await pumpClassStep(tester);
        await expectCreationStepFitsScaled(tester, scale: scale);
      });
    }
  });
}
