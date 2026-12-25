// Tests de widget de l'étape "Lignée" de l'assistant de création, second
// écran de l'étape 1/9 "Race" — atteinte uniquement depuis `RaceStepScreen`
// pour une race qui a des lignées 2024 sans sous-race (Drakéide, Tieffelin,
// Goliath). Même principe que `subrace_step_screen_test.dart` : dépôt
// factice injecté via `overrideWithValue`, aucun appel réseau réel.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/selectable_option_tile.dart';
import 'package:personnages/features/character_creation/data/lineage_choice_repository.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/lineage_choice_catalog.dart';
import 'package:personnages/features/character_creation/domain/lineage_option.dart';
import 'package:personnages/features/character_creation/presentation/lineage_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/lineage_choice_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

import 'creation_scale_checks.dart';

class _FakeLineageChoiceRepository implements LineageChoiceRepository {
  LineageChoiceCatalog catalog = const LineageChoiceCatalog(
    optionsByRaceId: {},
  );
  final Map<String, LineageChoiceCatalog> catalogsByEdition = {};
  final List<String> requestedEditions = [];
  Object? errorToThrow;
  Completer<LineageChoiceCatalog>? completer;

  @override
  Future<LineageChoiceCatalog> fetchLineageChoices({
    required String edition,
  }) async {
    requestedEditions.add(edition);
    if (completer != null) return completer!.future;
    if (errorToThrow != null) throw errorToThrow!;
    return catalogsByEdition[edition] ?? catalog;
  }
}

const _tieffelinCatalog = LineageChoiceCatalog(
  optionsByRaceId: {
    9: [
      LineageOption(id: 31, name: 'Abyssal', subtitle: 'Sorts innés abyssaux'),
      LineageOption(
        id: 32,
        name: 'Chtonien',
        subtitle: 'Sorts innés chtoniens',
      ),
      LineageOption(
        id: 33,
        name: 'Infernal',
        subtitle: 'Sorts innés infernaux',
      ),
    ],
  },
);

void main() {
  late _FakeLineageChoiceRepository fakeRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeLineageChoiceRepository();
    fakeRepository.catalog = _tieffelinCatalog;
    container = ProviderContainer(
      overrides: [
        lineageChoiceRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  // `initialLocation` reste l'étape "Race" (stub) : `LineageStepScreen` est
  // atteinte via un `push`, comme dans la vraie navigation
  // (`race_step_screen.dart` pousse `/characters/new/lineage`).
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
          path: '/characters/new/lineage',
          builder: (context, state) => const LineageStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-2',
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
      child: MaterialApp.router(
        // Choix de la caractéristique d'incantation (ticket Nexus #384) :
        // libellés lus dans `AppLocalizations`.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routerConfig: buildTestRouter(),
      ),
    );
  }

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  Future<void> pumpLineageStep(
    WidgetTester tester, {
    int raceId = 9,
    String? edition,
  }) async {
    if (edition != null) {
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setEdition(edition);
    }
    container
        .read(characterCreationDraftControllerProvider.notifier)
        .setRace(raceId: raceId, subraceId: null);
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/lineage');
    await tester.pumpAndSettle();
  }

  testWidgets(
    'charge les 3 lignées fiélonnes du Tieffelin, titre "1. Lignée"',
    (WidgetTester tester) async {
      await pumpLineageStep(tester);

      expect(find.text('2. Lignée'), findsOneWidget);
      expect(find.text('Abyssal'), findsOneWidget);
      expect(find.text('Chtonien'), findsOneWidget);
      expect(find.text('Infernal'), findsOneWidget);
    },
  );

  testWidgets(
    'bandeau "1. Ascendance" pour le Goliath (race sans sous-titre)',
    (WidgetTester tester) async {
      fakeRepository.catalog = const LineageChoiceCatalog(
        optionsByRaceId: {
          24: [LineageOption(id: 25, name: 'Géant des nuages')],
        },
      );

      await pumpLineageStep(tester, raceId: 24);

      expect(find.text('2. Ascendance'), findsOneWidget);
      expect(find.text('Géant des nuages'), findsOneWidget);
    },
  );

  testWidgets('"Suivant" est désactivé tant qu\'aucune lignée n\'est choisie', (
    WidgetTester tester,
  ) async {
    await pumpLineageStep(tester);

    await tester.tap(find.text('SUIVANT'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(readDraft(), const CharacterCreationDraft(raceId: 9));
    expect(find.text('Étape suivante'), findsNothing);
  });

  testWidgets(
    'sélectionner une lignée puis "Suivant" écrit le brouillon et navigue '
    "vers l'étape 2/9",
    (WidgetTester tester) async {
      await pumpLineageStep(tester);

      await tester.tap(find.text('Chtonien'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(
        readDraft(),
        const CharacterCreationDraft(raceId: 9, lineageId: 32),
      );
      expect(find.text('Étape suivante'), findsOneWidget);
    },
  );

  testWidgets('sélection exclusive : choisir une autre lignée désélectionne la '
      'précédente', (WidgetTester tester) async {
    await pumpLineageStep(tester);

    await tester.tap(find.text('Abyssal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chtonien'));
    await tester.pumpAndSettle();

    final tiles = tester.widgetList<SelectableOptionTile>(
      find.byType(SelectableOptionTile),
    );
    expect(tiles.firstWhere((tile) => tile.title == 'Chtonien').selected, true);
    expect(tiles.firstWhere((tile) => tile.title == 'Abyssal').selected, false);
  });

  testWidgets('le bouton "Retour" revient à l\'étape Race', (
    WidgetTester tester,
  ) async {
    await pumpLineageStep(tester);

    await tester.tap(find.text('RETOUR'));
    await tester.pumpAndSettle();

    expect(find.text('Étape Race'), findsOneWidget);
  });

  testWidgets(
    'réhydrate un brouillon déjà rempli (retour en arrière depuis une étape '
    'suivante)',
    (WidgetTester tester) async {
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setRace(raceId: 9, subraceId: null);
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .setLineage(33);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      router.push('/characters/new/lineage');
      await tester.pumpAndSettle();

      final tiles = tester.widgetList<SelectableOptionTile>(
        find.byType(SelectableOptionTile),
      );
      expect(
        tiles.firstWhere((tile) => tile.title == 'Infernal').selected,
        true,
      );

      final nextButton = tester.widget<PrimaryButton>(
        find.byType(PrimaryButton),
      );
      expect(nextButton.onPressed, isNotNull);
    },
  );

  testWidgets(
    'aucun raceId dans le brouillon (cas défensif, ex. deep-link direct) '
    'redirige vers l\'étape 1 "Race"',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      router.push('/characters/new/lineage');
      await tester.pumpAndSettle();

      expect(find.text('Étape Race'), findsOneWidget);
    },
  );

  testWidgets(
    'erreur de chargement : bouton "Réessayer" invalide le provider',
    (WidgetTester tester) async {
      fakeRepository.errorToThrow = Exception('boom');

      await pumpLineageStep(tester);

      expect(find.text('RÉESSAYER'), findsOneWidget);
    },
  );

  group('Drakéide : ascendances distinctes par édition (chantier '
      '"différenciation 2014/2024 pour les races", 24/10/2026)', () {
    testWidgets('édition 2014 : affiche les ascendances configurées pour '
        "l'édition '2014' (phb_ancestry), pas celles de '2024'", (
      WidgetTester tester,
    ) async {
      fakeRepository.catalogsByEdition['2014'] = const LineageChoiceCatalog(
        optionsByRaceId: {
          5: [LineageOption(id: 100, name: 'Dragon noir (2014)')],
        },
      );
      fakeRepository.catalogsByEdition['2024'] = const LineageChoiceCatalog(
        optionsByRaceId: {
          5: [LineageOption(id: 200, name: 'Dragon noir (2024)')],
        },
      );

      await pumpLineageStep(tester, raceId: 5, edition: '2014');

      expect(find.text('Dragon noir (2014)'), findsOneWidget);
      expect(find.text('Dragon noir (2024)'), findsNothing);
      expect(fakeRepository.requestedEditions, contains('2014'));
    });

    testWidgets('édition 2024 : affiche les ascendances configurées pour '
        "l'édition '2024', pas celles de '2014'", (WidgetTester tester) async {
      fakeRepository.catalogsByEdition['2014'] = const LineageChoiceCatalog(
        optionsByRaceId: {
          5: [LineageOption(id: 100, name: 'Dragon noir (2014)')],
        },
      );
      fakeRepository.catalogsByEdition['2024'] = const LineageChoiceCatalog(
        optionsByRaceId: {
          5: [LineageOption(id: 200, name: 'Dragon noir (2024)')],
        },
      );

      await pumpLineageStep(tester, raceId: 5, edition: '2024');

      expect(find.text('Dragon noir (2024)'), findsOneWidget);
      expect(find.text('Dragon noir (2014)'), findsNothing);
      expect(fakeRepository.requestedEditions, contains('2024'));
    });
  });

  // Grande police (D192) : x2,0 et x3,0 sur 320x568 dp avec les vraies polices.
  group('grande police : étape Lignée', () {
    for (final scale in creationScaleFactors) {
      testWidgets('x$scale sur 320 dp', (tester) async {
        await useCreationScaledView(tester, scale);
        container
            .read(characterCreationDraftControllerProvider.notifier)
            .setRace(raceId: 9, subraceId: null);
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        router.push('/characters/new/lineage');
        await tester.pumpAndSettle();
        await expectCreationStepFitsScaled(tester, scale: scale);
      });
    }
  });

  group(
    "caractéristique d'incantation des sorts innés (ticket Nexus #384)",
    () {
      const innateCatalog = LineageChoiceCatalog(
        optionsByRaceId: {
          9: [
            LineageOption(
              id: 31,
              name: 'Abyssal',
              hasInnateSpells: true,
              offersAbilityChoice: true,
            ),
            LineageOption(
              id: 32,
              name: 'Chtonien',
              hasInnateSpells: true,
              offersAbilityChoice: true,
            ),
            // Sorts innés à caractéristique fixe : aucun choix demandé.
            LineageOption(id: 34, name: 'Legs fixe', hasInnateSpells: true),
          ],
          24: [LineageOption(id: 25, name: 'Géant des nuages')],
        },
      );

      testWidgets(
        '2024, legs à sorts innés : Int/Sag/Cha proposés, « Suivant » '
        "désactivé tant que la caractéristique n'est pas choisie, puis "
        'écrite avec le legs',
        (WidgetTester tester) async {
          fakeRepository.catalog = innateCatalog;
          await pumpLineageStep(tester, edition: '2024');

          expect(
            find.text("Caractéristique d'incantation des sorts innés"),
            findsNothing,
          );
          await tester.tap(find.text('Abyssal'));
          await tester.pumpAndSettle();
          expect(
            find.text("Caractéristique d'incantation des sorts innés"),
            findsOneWidget,
          );
          final next = find.widgetWithText(PrimaryButton, 'SUIVANT');
          expect(tester.widget<PrimaryButton>(next).onPressed, isNull);

          await tester.ensureVisible(find.text('Sagesse'));
          await tester.tap(find.text('Sagesse'));
          await tester.pumpAndSettle();
          expect(tester.widget<PrimaryButton>(next).onPressed, isNotNull);
          await tester.tap(next);
          await tester.pumpAndSettle();

          expect(readDraft().lineageId, 31);
          expect(readDraft().racialSpellcastingAbility, 'wis');
          expect(find.text('Étape suivante'), findsOneWidget);
        },
      );

      testWidgets("choix devenu nécessaire et non fait : défilement jusqu'au "
          'titre du choix de caractéristique', (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        fakeRepository.catalog = LineageChoiceCatalog(
          optionsByRaceId: {
            9: [
              for (var id = 31; id < 39; id++)
                LineageOption(
                  id: id,
                  name: 'Legs $id',
                  hasInnateSpells: true,
                  offersAbilityChoice: true,
                ),
            ],
          },
        );
        await pumpLineageStep(tester, edition: '2024');

        final title = find.text(
          "Caractéristique d'incantation des sorts innés",
        );
        await tester.tap(find.text('Legs 31'));
        await tester.pumpAndSettle();

        expect(title, findsOneWidget);
        final rect = tester.getRect(title);
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.bottom, lessThanOrEqualTo(568));
      });

      testWidgets(
        'sorts innés à caractéristique fixe (pas de « | ») : aucun choix',
        (WidgetTester tester) async {
          fakeRepository.catalog = innateCatalog;
          await pumpLineageStep(tester, edition: '2024');

          await tester.tap(find.text('Legs fixe'));
          await tester.pumpAndSettle();
          expect(
            find.text("Caractéristique d'incantation des sorts innés"),
            findsNothing,
          );
          await tester.tap(find.text('SUIVANT'));
          await tester.pumpAndSettle();
          expect(readDraft().lineageId, 34);
          expect(readDraft().racialSpellcastingAbility, isNull);
        },
      );

      testWidgets('lignée sans sorts innés (Goliath) : aucun choix, aucune '
          'caractéristique écrite', (WidgetTester tester) async {
        fakeRepository.catalog = innateCatalog;
        await pumpLineageStep(tester, raceId: 24, edition: '2024');

        await tester.tap(find.text('Géant des nuages'));
        await tester.pumpAndSettle();
        expect(
          find.text("Caractéristique d'incantation des sorts innés"),
          findsNothing,
        );
        await tester.tap(find.text('SUIVANT'));
        await tester.pumpAndSettle();
        expect(readDraft().lineageId, 25);
        expect(readDraft().racialSpellcastingAbility, isNull);
      });

      testWidgets(
        '2014 : jamais de choix (Charisme fixe, voir RaceStepScreen)',
        (WidgetTester tester) async {
          fakeRepository.catalog = innateCatalog;
          await pumpLineageStep(tester, edition: '2014');

          await tester.tap(find.text('Abyssal'));
          await tester.pumpAndSettle();
          expect(
            find.text("Caractéristique d'incantation des sorts innés"),
            findsNothing,
          );
        },
      );
    },
  );
}
