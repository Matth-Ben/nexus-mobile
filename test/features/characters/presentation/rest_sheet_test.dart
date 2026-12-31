// Tests de widget de la feuille "Repos"
// (`presentation/widgets/rest_sheet.dart`) — même patron que
// `widgets/hp_adjustment_sheet_test.dart` (feuille dans un `MaterialApp`
// minimal, aucun dépôt à injecter : `onApply` est un simple callback
// synchrone).
//
// Couvre aussi la règle RAW 5e "dépenser un dé de vie" (repos court, spec
// visuelle direction-artistique) : ligne d'état, stepper borné, jet
// auto-résolu (jamais de bouton "Lancer" séparé), bascule roll/moyenne,
// relance du lot complet, plafonnement du gain à `maxHp`, et masquage
// complet de la section quand `hitDie` est `null` (cas défensif).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_info_tile.dart';
import 'package:personnages/core/widgets/sheet_note.dart';
import 'package:personnages/core/widgets/stepper_counter.dart';
import 'package:personnages/features/characters/domain/hit_dice_pool.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

void main() {
  // Pool mono-classe, construit depuis les mêmes paramètres plats
  // (`hitDie`/`hitDiceTotal`/`hitDiceSpent`) que l'API de [showRestSheet]
  // avant la prise en charge du multiclassage — garde tous les scénarios
  // mono-classe de ce fichier inchangés. `classId`/`className` arbitraires
  // (jamais affichés tant qu'un seul pool existe, voir `rest_sheet.dart`).
  List<HitDicePool> singlePool({
    int? hitDie,
    int hitDiceTotal = 0,
    int hitDiceSpent = 0,
  }) => hitDie == null
      ? const []
      : [
          HitDicePool(
            classId: 1,
            className: 'Classe de test',
            hitDie: hitDie,
            total: hitDiceTotal,
            spent: hitDiceSpent,
          ),
        ];

  Future<void> pumpSheet(
    WidgetTester tester, {
    required int currentHp,
    required int maxHp,
    int? hitDie,
    int hitDiceTotal = 0,
    int hitDiceSpent = 0,
    List<HitDicePool>? hitDicePools,
    int totalLevel = 0,
    int constitutionModifier = 0,
    RestType initialType = RestType.long,
    bool canChangePreparedSpells = false,
    bool hasPactMagic = false,
    int temporaryHp = 0,
    bool hasSpellSlots = false,
    required ValueChanged<RestSheetResult> onApply,
    Locale locale = const Locale('fr'),
  }) async {
    final pools =
        hitDicePools ??
        singlePool(
          hitDie: hitDie,
          hitDiceTotal: hitDiceTotal,
          hitDiceSpent: hitDiceSpent,
        );
    await tester.pumpWidget(
      MaterialApp(
        // `rest_sheet.dart` lit `AppLocalizations.of(context)!` (chantier
        // "traduction de l'app" Phase B, lot "Characters — PV/XP/Repos/
        // Montée de niveau") : sans ces delegates, l'appel renverrait `null`
        // et le `!` planterait. `fr` par défaut : les assertions de ce
        // fichier portent sur le texte français, sauf le groupe "locale
        // anglaise" plus bas.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showRestSheet(
                  context,
                  currentHp: currentHp,
                  maxHp: maxHp,
                  hitDicePools: pools,
                  totalLevel: totalLevel == 0 ? hitDiceTotal : totalLevel,
                  constitutionModifier: constitutionModifier,
                  initialType: initialType,
                  canChangePreparedSpells: canChangePreparedSpells,
                  hasPactMagic: hasPactMagic,
                  temporaryHp: temporaryHp,
                  hasSpellSlots: hasSpellSlots,
                  onApply: onApply,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  Future<void> openShortRest(
    WidgetTester tester, {
    required int currentHp,
    required int maxHp,
    int? hitDie,
    int hitDiceTotal = 0,
    int hitDiceSpent = 0,
    List<HitDicePool>? hitDicePools,
    int constitutionModifier = 0,
    required ValueChanged<RestSheetResult> onApply,
  }) async {
    await pumpSheet(
      tester,
      currentHp: currentHp,
      maxHp: maxHp,
      hitDie: hitDie,
      hitDiceTotal: hitDiceTotal,
      hitDiceSpent: hitDiceSpent,
      hitDicePools: hitDicePools,
      constitutionModifier: constitutionModifier,
      onApply: onApply,
    );
    await tester.tap(find.text('REPOS COURT'));
    await tester.pumpAndSettle();
  }

  Future<void> tapDiceIncrement(WidgetTester tester, [int times = 1]) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
    }
  }

  int diceStepperValue(WidgetTester tester) =>
      tester.widget<StepperCounter>(find.byType(StepperCounter)).value;

  /// Tuiles affichées, dans l'ordre : libellé -> valeur.
  Map<String, String> tilesOf(WidgetTester tester) => {
    for (final tile in tester.widgetList<SheetInfoTile>(
      find.byType(SheetInfoTile),
    ))
      tile.label: tile.value,
  };

  /// Rond « + » (ou « − ») d'un compteur : `onTap` nul quand il est désactivé.
  InkWell stepperInkWell(WidgetTester tester, String label, [int index = 0]) =>
      tester.widget<InkWell>(
        find.descendant(
          of: find.bySemanticsLabel(label).at(index),
          matching: find.byType(InkWell),
        ),
      );

  testWidgets(
    'affiche le titre, les PV actuels, et "Repos long" sélectionné par '
    'défaut avec son bloc d\'aide (PV après repos inclus)',
    (tester) async {
      await pumpSheet(tester, currentHp: 12, maxHp: 30, onApply: (_) {});

      expect(find.text('REPOS'), findsOneWidget);
      expect(find.text('PV actuels : 12 / 30'), findsOneWidget);
      expect(find.text('REPOS COURT'), findsOneWidget);
      expect(find.text('REPOS LONG'), findsOneWidget);

      expect(
        find.text(
          'Restaure les PV au maximum et recharge toutes les aptitudes.',
        ),
        findsOneWidget,
      );
      expect(find.text('PV APRÈS REPOS'), findsOneWidget);
      expect(find.text('30 / 30'), findsOneWidget);
      expect(tilesOf(tester), {'PV après repos': '30 / 30'});
      // Bloc d'aide "repos court" pas affiché tant que ce segment n'est pas
      // sélectionné.
      expect(find.textContaining('Dés de vie disponibles'), findsNothing);
    },
  );

  group('repos court — dés de vie disponibles (hitDie connu)', () {
    testWidgets(
      'affiche la ligne d\'état, le stepper "Dés à dépenser", et masque le '
      'bloc d\'aide du repos long',
      (tester) async {
        await openShortRest(
          tester,
          currentHp: 12,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 1,
          onApply: (_) {},
        );

        expect(find.text('Dés de vie disponibles : 3/4 (d8)'), findsOneWidget);
        expect(find.text('Dés à dépenser'), findsOneWidget);
        expect(find.byType(StepperCounter), findsOneWidget);
        expect(diceStepperValue(tester), 0);
        expect(find.textContaining('Restaure les PV'), findsNothing);
        expect(find.textContaining('emplacements de sorts'), findsNothing);
        // Aucun dé sélectionné : pas de bloc de jet, les tuiles sont déjà là.
        expect(find.text('LANCER LES DÉS'), findsNothing);
        expect(tilesOf(tester), {
          'PV après repos': '12 / 30',
          'PV restaurés': 'Aucun',
        });
      },
    );

    testWidgets(
      'stepper désactivé et message dédié quand 0 dé de vie disponible '
      '(reste affiché, jamais masqué)',
      (tester) async {
        await openShortRest(
          tester,
          currentHp: 12,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 4,
          onApply: (_) {},
        );

        expect(find.text('Dés de vie disponibles : 0/4 (d8)'), findsOneWidget);
        expect(find.byType(StepperCounter), findsOneWidget);
        expect(
          find.text(
            'Aucun dé de vie disponible. Le repos court reste gratuit — '
            'aucune action supplémentaire requise.',
          ),
          findsOneWidget,
        );

        expect(stepperInkWell(tester, 'Augmenter').onTap, isNull);
        expect(stepperInkWell(tester, 'Diminuer').onTap, isNull);
      },
    );

    testWidgets('stepper borné à [0, remaining] : "+" se désactive une fois le '
        'maximum atteint', (tester) async {
      await openShortRest(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDie: 8,
        hitDiceTotal: 4,
        hitDiceSpent: 2, // 2 dés disponibles.
        onApply: (_) {},
      );

      expect(diceStepperValue(tester), 0);
      await tapDiceIncrement(tester, 2);
      expect(diceStepperValue(tester), 2);

      expect(
        stepperInkWell(tester, 'Augmenter').onTap,
        isNull,
        reason: 'Plafonné à `remaining` (2 ici), jamais au-delà.',
      );

      // "-" ramène bien à 0, jamais en dessous.
      await tester.tap(find.bySemanticsLabel('Diminuer'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Diminuer'));
      await tester.pumpAndSettle();
      expect(diceStepperValue(tester), 0);
      expect(stepperInkWell(tester, 'Diminuer').onTap, isNull);
    });

    testWidgets(
      'jet auto-résolu dès la sélection d\'un dé (mode "Valeur moyenne", '
      'déterministe), sans bouton "Lancer" séparé',
      (tester) async {
        await openShortRest(
          tester,
          currentHp: 10,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 0,
          constitutionModifier: 2,
          onApply: (_) {},
        );

        await tapDiceIncrement(tester);
        await tester.tap(find.text('VALEUR MOYENNE'));
        await tester.pumpAndSettle();

        // d8 -> moyenne 5, tuile affiche la valeur brute du dé (sans le
        // modificateur, appliqué seulement au total).
        expect(find.text('5'), findsOneWidget);
        expect(
          find.text('(moitié du dé arrondie au supérieur, +1, par dé)'),
          findsOneWidget,
        );
        expect(find.text('Relancer les dés'), findsNothing);

        // Gain : 5 (moyenne) + 2 (modificateur Con) = 7, sous le plafond
        // (10 -> 17).
        expect(find.text('PV RESTAURÉS'), findsOneWidget);
        expect(tilesOf(tester), {
          'PV après repos': '17 / 30',
          'PV restaurés': '+7',
        });
      },
    );

    testWidgets(
      'bascule "Lancer les dés" <-> "Valeur moyenne" recalcule le gain '
      'affiché',
      (tester) async {
        await openShortRest(
          tester,
          currentHp: 10,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 0,
          constitutionModifier: 2,
          onApply: (_) {},
        );

        await tapDiceIncrement(tester);
        // Mode "Lancer les dés" par défaut : lien "Relancer les dés" visible.
        expect(find.text('Relancer les dés'), findsOneWidget);

        await tester.tap(find.text('VALEUR MOYENNE'));
        await tester.pumpAndSettle();
        expect(tilesOf(tester), {
          'PV après repos': '17 / 30',
          'PV restaurés': '+7',
        });
        expect(find.text('Relancer les dés'), findsNothing);

        await tester.tap(find.text('LANCER LES DÉS'));
        await tester.pumpAndSettle();
        expect(find.text('Relancer les dés'), findsOneWidget);
      },
    );

    testWidgets(
      '"Relancer les dés" relance le lot complet en un seul lien (jamais un '
      'lien par dé)',
      (tester) async {
        // hitDie = 1 : `rollHitDie` renvoie toujours 1 (déterministe, aucune
        // dépendance à une graine aléatoire réelle) — permet de vérifier la
        // structure (un seul lien, le lot entier reste de la bonne taille
        // après relance) sans jamais dépendre d'une valeur aléatoire.
        await openShortRest(
          tester,
          currentHp: 10,
          maxHp: 30,
          hitDie: 1,
          hitDiceTotal: 4,
          hitDiceSpent: 0,
          onApply: (_) {},
        );

        await tapDiceIncrement(tester, 3);
        expect(find.text('Relancer les dés'), findsOneWidget);
        expect(find.text('1'), findsNWidgets(3));

        await tester.tap(find.text('Relancer les dés'));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsNWidgets(3));
      },
    );

    testWidgets(
      'gain plafonné à maxHp : les tuiles reflètent le delta réel, jamais la '
      'somme brute des dés',
      (tester) async {
        await openShortRest(
          tester,
          currentHp: 27,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 0,
          constitutionModifier: 5,
          onApply: (_) {},
        );

        await tapDiceIncrement(tester);
        await tester.tap(find.text('VALEUR MOYENNE'));
        await tester.pumpAndSettle();

        // Brut : 5 (moyenne d8) + 5 (modificateur) = 10, mais seulement 3
        // PV de marge avant `maxHp`.
        expect(tilesOf(tester), {
          'PV après repos': '30 / 30',
          'PV restaurés': '+3',
        });
      },
    );

    testWidgets(
      'PV déjà au maximum : affiche la note dédiée sous les dés, gain à 0, '
      'sans empêcher la dépense de dés',
      (tester) async {
        await openShortRest(
          tester,
          currentHp: 30,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 0,
          constitutionModifier: 2,
          onApply: (_) {},
        );

        expect(find.byType(SheetNote), findsNothing);
        await tapDiceIncrement(tester);
        await tester.tap(find.text('VALEUR MOYENNE'));
        await tester.pumpAndSettle();

        expect(
          find.widgetWithText(
            SheetNote,
            'PV déjà au maximum : ce repos ne restaurera aucun PV '
            'supplémentaire.',
          ),
          findsOneWidget,
        );
        expect(tilesOf(tester), {
          'PV après repos': '30 / 30',
          'PV restaurés': 'Aucun',
        });
      },
    );

    testWidgets(
      '"Appliquer" transmet RestSheetResult(short, diceSpent, appliedGain) '
      'avec le gain réellement plafonné',
      (tester) async {
        RestSheetResult? applied;
        await openShortRest(
          tester,
          currentHp: 27,
          maxHp: 30,
          hitDie: 8,
          hitDiceTotal: 4,
          hitDiceSpent: 0,
          constitutionModifier: 5,
          onApply: (result) => applied = result,
        );

        await tapDiceIncrement(tester);
        await tester.tap(find.text('VALEUR MOYENNE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('APPLIQUER'));
        await tester.pumpAndSettle();

        expect(applied?.type, RestType.short);
        expect(applied?.diceSpent, 1);
        expect(applied?.appliedGain, 3);
      },
    );

    testWidgets('revenir sur "Repos long" avant "Appliquer" transmet toujours '
        'diceSpent=0/appliedGain=0, même avec des dés sélectionnés au '
        'préalable', (tester) async {
      RestSheetResult? applied;
      await openShortRest(
        tester,
        currentHp: 10,
        maxHp: 30,
        hitDie: 8,
        hitDiceTotal: 4,
        hitDiceSpent: 0,
        constitutionModifier: 2,
        onApply: (result) => applied = result,
      );

      await tapDiceIncrement(tester);
      await tester.tap(find.text('VALEUR MOYENNE'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('REPOS LONG'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.type, RestType.long);
      expect(applied?.diceSpent, 0);
      expect(applied?.appliedGain, 0);
    });
  });

  testWidgets(
    'hitDie null : la section "dés de vie" est entièrement masquée (cas '
    'défensif, comportement identique à avant cette fonctionnalité)',
    (tester) async {
      await openShortRest(
        tester,
        currentHp: 12,
        maxHp: 30,
        // hitDie volontairement omis (null par défaut).
        onApply: (_) {},
      );

      expect(find.textContaining('Dés de vie disponibles'), findsNothing);
      expect(find.text('Dés à dépenser'), findsNothing);
      expect(find.byType(StepperCounter), findsNothing);
      expect(find.text('DÉS DE VIE'), findsNothing);
      expect(tilesOf(tester), {
        'PV après repos': '12 / 30',
        'PV restaurés': 'Aucun',
      });
    },
  );

  testWidgets(
    '"Appliquer" est toujours activé (aucune saisie à valider), ferme la '
    'feuille et transmet le type sélectionné',
    (tester) async {
      RestType? applied;
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        onApply: (result) => applied = result.type,
      );

      final button = tester.widget<SheetButton>(
        find.widgetWithText(SheetButton, 'APPLIQUER'),
      );
      expect(button.onPressed, isNotNull);

      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied, RestType.short);
      expect(find.text('REPOS'), findsNothing);
    },
  );

  testWidgets(
    '"Appliquer" sans changer de segment transmet RestType.long (valeur '
    'par défaut)',
    (tester) async {
      RestType? applied;
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        onApply: (result) => applied = result.type,
      );

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied, RestType.long);
    },
  );

  testWidgets('initialType présélectionne le segment à l\'ouverture (recettage '
      'direction-artistique du 13/09 : boutons "Repos court"/"Repos long" de '
      '`character_vitals_card.dart`, qui ouvrent cette sheet déjà filtrée sur '
      'le type demandé)', (tester) async {
    RestType? applied;
    await pumpSheet(
      tester,
      currentHp: 12,
      maxHp: 30,
      initialType: RestType.short,
      onApply: (result) => applied = result.type,
    );

    // Pas besoin de retaper "REPOS COURT" : déjà présélectionné.
    await tester.tap(find.text('APPLIQUER'));
    await tester.pumpAndSettle();

    expect(applied, RestType.short);
  });

  testWidgets('"Annuler" ferme la feuille sans appeler onApply', (
    tester,
  ) async {
    var applyCallCount = 0;
    await pumpSheet(
      tester,
      currentHp: 12,
      maxHp: 30,
      onApply: (_) => applyCallCount++,
    );

    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();

    expect(applyCallCount, 0);
    expect(find.text('REPOS'), findsNothing);
  });

  group('repos long : garder ou changer les sorts préparés', () {
    testWidgets('question absente quand le personnage n\'a aucun sort à '
        'préparer', (tester) async {
      await pumpSheet(tester, currentHp: 12, maxHp: 30, onApply: (_) {});

      expect(find.text('GARDER MA LISTE'), findsNothing);
      expect(find.text('CHANGER MES SORTS'), findsNothing);
    });

    testWidgets('"Garder ma liste" par défaut : changePreparedSpells false', (
      tester,
    ) async {
      RestSheetResult? applied;
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        canChangePreparedSpells: true,
        onApply: (result) => applied = result,
      );

      expect(find.text('GARDER MA LISTE'), findsOneWidget);
      expect(find.text('CHANGER MES SORTS'), findsOneWidget);

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied!.type, RestType.long);
      expect(applied!.changePreparedSpells, isFalse);
    });

    testWidgets('"Changer mes sorts" : changePreparedSpells true', (
      tester,
    ) async {
      RestSheetResult? applied;
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        canChangePreparedSpells: true,
        onApply: (result) => applied = result,
      );

      await tester.tap(find.text('CHANGER MES SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied!.changePreparedSpells, isTrue);
    });

    testWidgets('repos court : question masquée, changePreparedSpells '
        'toujours false même après avoir choisi "Changer mes sorts"', (
      tester,
    ) async {
      RestSheetResult? applied;
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        canChangePreparedSpells: true,
        onApply: (result) => applied = result,
      );

      await tester.tap(find.text('CHANGER MES SORTS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();

      expect(find.text('CHANGER MES SORTS'), findsNothing);

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied!.type, RestType.short);
      expect(applied!.changePreparedSpells, isFalse);
    });
  });

  // Décision chef de projet du 10/10/2026 (dette des dés de vie
  // multiclassés) : un personnage avec plusieurs pools de dés de vie
  // (plusieurs classes dont le dé a pu être résolu) peut choisir, pool par
  // pool, combien de dés de CHAQUE classe il dépense/récupère — contenu
  // additif par rapport aux groupes ci-dessus (mono-classe, inchangés).
  group('repos court — plusieurs pools de dés de vie (multiclassé)', () {
    final guerrier = HitDicePool(
      classId: 10,
      className: 'Guerrier',
      hitDie: 10,
      total: 5,
      spent: 1,
    );
    final magicien = HitDicePool(
      classId: 20,
      className: 'Magicien',
      hitDie: 6,
      total: 3,
      spent: 0,
    );

    testWidgets('affiche une ligne d\'état + un stepper indépendant par '
        'classe, nommée', (tester) async {
      await openShortRest(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        onApply: (_) {},
      );

      expect(find.text('Guerrier'), findsOneWidget);
      expect(find.text('Dés de vie disponibles : 4/5 (d10)'), findsOneWidget);
      expect(find.text('Magicien'), findsOneWidget);
      expect(find.text('Dés de vie disponibles : 3/3 (d6)'), findsOneWidget);
      // Une seule fois, à droite du titre de la section.
      expect(find.text('Dés à dépenser'), findsOneWidget);
      expect(find.byType(StepperCounter), findsNWidgets(2));
      // Aucun dé sélectionné : pas de méthode de jet, gain nul.
      expect(find.text('LANCER LES DÉS'), findsNothing);
      expect(tilesOf(tester)['PV restaurés'], 'Aucun');
    });

    testWidgets('dépenser un dé de chaque classe transmet les deux entrées '
        'de hitDiceSpentByClassId, indépendamment', (tester) async {
      RestSheetResult? applied;
      await openShortRest(
        tester,
        currentHp: 10,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        constitutionModifier: 0,
        onApply: (result) => applied = result,
      );

      // Guerrier : 1 dé (premier stepper).
      await tester.tap(find.bySemanticsLabel('Augmenter').at(0));
      await tester.pumpAndSettle();
      // Magicien : 2 dés (second stepper).
      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();

      await tester.tap(find.text('VALEUR MOYENNE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.type, RestType.short);
      expect(applied?.hitDiceSpentByClassId, {'10': 1, '20': 2});
      expect(applied?.diceSpent, 3);
    });

    testWidgets('ne dépenser que la classe secondaire : seule son entrée '
        'apparaît dans hitDiceSpentByClassId', (tester) async {
      RestSheetResult? applied;
      await openShortRest(
        tester,
        currentHp: 10,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        onApply: (result) => applied = result,
      );

      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.hitDiceSpentByClassId, {'20': 1});
    });

    testWidgets('chaque stepper reste plafonné à SA PROPRE disponibilité, '
        'indépendamment de l\'autre classe', (tester) async {
      await openShortRest(
        tester,
        currentHp: 10,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        onApply: (_) {},
      );

      // Guerrier n'a que 4 disponibles (5 total, 1 déjà dépensé).
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.bySemanticsLabel('Augmenter').at(0));
        await tester.pumpAndSettle();
      }
      expect(stepperInkWell(tester, 'Augmenter').onTap, isNull);
      // Magicien (3 disponibles) reste libre d'incrémenter.
      expect(stepperInkWell(tester, 'Augmenter', 1).onTap, isNotNull);
    });
  });

  group('repos long — récupération des dés de vie multiclassés', () {
    testWidgets('récupération suffisante pour tout restaurer (plusieurs '
        'pools) : aucun choix affiché, répartition automatique transmise '
        'telle quelle', (tester) async {
      final guerrier = HitDicePool(
        classId: 10,
        className: 'Guerrier',
        hitDie: 10,
        total: 5,
        spent: 3,
      );
      final magicien = HitDicePool(
        classId: 20,
        className: 'Magicien',
        hitDie: 6,
        total: 5,
        spent: 2,
      );
      RestSheetResult? applied;
      // Niveau total 10 -> récupéré = 5, exactement le total dépensé (5).
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        totalLevel: 10,
        onApply: (result) => applied = result,
      );

      expect(find.textContaining('répartissez-les'), findsNothing);

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.type, RestType.long);
      expect(applied?.hitDiceRecoveredByClassId, {'10': 3, '20': 2});
    });

    testWidgets('récupération insuffisante avec plusieurs pools dépensés : '
        'affiche le choix, pré-rempli par défaut, répartition ajustable', (
      tester,
    ) async {
      final guerrier = HitDicePool(
        classId: 10,
        className: 'Guerrier',
        hitDie: 10,
        total: 5,
        spent: 3,
      );
      final magicien = HitDicePool(
        classId: 20,
        className: 'Magicien',
        hitDie: 6,
        total: 3,
        spent: 2,
      );
      RestSheetResult? applied;
      // Niveau total 8 -> récupéré = 4, insuffisant face aux 5 dépensés.
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        totalLevel: 8,
        onApply: (result) => applied = result,
      );

      expect(
        find.text(
          'Dés de vie récupérés : 4 — répartissez-les entre vos classes',
        ),
        findsOneWidget,
      );
      expect(find.text('Guerrier (d10)'), findsOneWidget);
      expect(find.text('3 dépensé(s)'), findsOneWidget);
      expect(find.text('Magicien (d6)'), findsOneWidget);
      expect(find.text('2 dépensé(s)'), findsOneWidget);
      // Répartition par défaut (ordre des pools) : Guerrier plafonné à son
      // propre dépensé (3), le reste du budget (1) va au Magicien.
      expect(find.text('Reste à répartir : 0'), findsOneWidget);

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.type, RestType.long);
      expect(applied?.hitDiceRecoveredByClassId, {'10': 3, '20': 1});
    });

    testWidgets('le joueur peut réaffecter le budget d\'un pool à l\'autre '
        '(décrémenter l\'un libère de la place pour l\'autre)', (tester) async {
      final guerrier = HitDicePool(
        classId: 10,
        className: 'Guerrier',
        hitDie: 10,
        total: 5,
        spent: 3,
      );
      final magicien = HitDicePool(
        classId: 20,
        className: 'Magicien',
        hitDie: 6,
        total: 3,
        spent: 2,
      );
      RestSheetResult? applied;
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        totalLevel: 8,
        onApply: (result) => applied = result,
      );

      // Répartition par défaut : Guerrier 3, Magicien 1 (voir le test
      // précédent). Diminue Guerrier d'un dé (libère 1 de budget), puis
      // l'affecte au Magicien.
      await tester.tap(find.bySemanticsLabel('Diminuer').at(0));
      await tester.pumpAndSettle();
      expect(find.text('Reste à répartir : 1'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Augmenter').at(1));
      await tester.pumpAndSettle();
      expect(find.text('Reste à répartir : 0'), findsOneWidget);

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.hitDiceRecoveredByClassId, {'10': 2, '20': 2});
    });

    testWidgets('un seul des deux pools a des dés dépensés : aucun choix '
        'affiché, rien à départager entre deux dés identiques', (tester) async {
      final guerrier = HitDicePool(
        classId: 10,
        className: 'Guerrier',
        hitDie: 10,
        total: 5,
        spent: 4,
      );
      final magicien = HitDicePool(
        classId: 20,
        className: 'Magicien',
        hitDie: 6,
        total: 3,
        spent: 0,
      );
      RestSheetResult? applied;
      // Niveau total 8 -> récupéré = 4, insuffisant face aux 4 dépensés du
      // Guerrier seul, mais un seul pool est concerné : pas de choix.
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDicePools: [guerrier, magicien],
        totalLevel: 8,
        onApply: (result) => applied = result,
      );

      expect(find.textContaining('répartissez-les'), findsNothing);

      await tester.tap(find.text('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(applied?.hitDiceRecoveredByClassId, {'10': 4});
    });
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement pour le
    // titre, la bascule et les PV actuels.
    testWidgets('titre, bascule et PV actuels en anglais', (tester) async {
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        onApply: (_) {},
        locale: const Locale('en'),
      );

      expect(find.text('REST'), findsOneWidget);
      expect(find.text('Current HP: 12 / 30'), findsOneWidget);
      expect(find.text('SHORT REST'), findsOneWidget);
      expect(find.text('LONG REST'), findsOneWidget);
    });
  });

  group('aide du repos court (ticket #378)', () {
    const shortHelp =
        'Recharge les aptitudes de classe, dons et traits raciaux qui se '
        'récupèrent au repos court. Vous pouvez dépenser des dés de vie pour '
        'regagner des PV.';
    const pactSuffix =
        'Vos emplacements de magie de pacte sont aussi '
        'rechargés.';

    String helpText(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('restSheetShortHelp'))).data!;

    testWidgets('sous la bascule, avant le bloc des dés de vie, absente au '
        'repos long', (tester) async {
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDie: 8,
        hitDiceTotal: 3,
        onApply: (_) {},
      );
      expect(find.byKey(const Key('restSheetShortHelp')), findsNothing);

      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();
      expect(helpText(tester), shortHelp);
      final helpBottom = tester
          .getBottomLeft(find.byKey(const Key('restSheetShortHelp')))
          .dy;
      expect(
        helpBottom,
        lessThan(
          tester.getTopLeft(find.textContaining('Dés de vie disponibles')).dy,
        ),
      );
      expect(
        helpBottom,
        greaterThan(tester.getBottomLeft(find.text('REPOS COURT')).dy),
      );
    });

    testWidgets('affichée aussi sans pool de dés de vie, sans la phrase sur '
        'leur dépense (qui serait fausse)', (tester) async {
      await openShortRest(tester, currentHp: 12, maxHp: 30, onApply: (_) {});
      expect(
        helpText(tester),
        'Recharge les aptitudes de classe, dons et traits raciaux qui se '
        'récupèrent au repos court.',
      );
      expect(find.byType(StepperCounter), findsNothing);
    });

    testWidgets('Occultiste : suffixe magie de pacte', (tester) async {
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDie: 8,
        hitDiceTotal: 3,
        hasPactMagic: true,
        onApply: (_) {},
      );
      await tester.tap(find.text('REPOS COURT'));
      await tester.pumpAndSettle();
      expect(helpText(tester), '$shortHelp $pactSuffix');
    });

    testWidgets('anglais : repos long et court', (tester) async {
      await pumpSheet(
        tester,
        currentHp: 12,
        maxHp: 30,
        hitDie: 8,
        hitDiceTotal: 3,
        hasPactMagic: true,
        hasSpellSlots: true,
        onApply: (_) {},
        locale: const Locale('en'),
      );
      expect(
        find.text(
          'Restores HP to maximum, resets spell slots and recharges all '
          'features.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('SHORT REST'));
      await tester.pumpAndSettle();
      expect(
        helpText(tester),
        'Recharges the class features, feats and racial traits that recover '
        'on a short rest. You can spend hit dice to regain HP. Your pact '
        'magic slots are also recharged.',
      );
    });
  });
}
