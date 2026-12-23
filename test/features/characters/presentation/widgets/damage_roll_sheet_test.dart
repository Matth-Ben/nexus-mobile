// Tests de `showDamageRollSheet` (ticket "Dé 3D façon Baldur's Gate 3", PR
// 2/2) : 1-2 dés animés (sans mode/halo, contrairement au d20), repli
// groupé à 3 dés ou plus, paire de d10 d'un d100 (libellés Dizaines/
// Unités), lancer mixte séquentiel, sémantique composée, animations
// coupées.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice_roller.dart';
import 'package:personnages/features/characters/presentation/widgets/damage_roll_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_flight_layer.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_shader_cache.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_static_face.dart';
import 'package:personnages/l10n/app_localizations.dart';

/// Random figé : `nextInt(max)` renvoie `valeur - 1` dans l'ordre fourni,
/// quel que soit `max` (même convention que les autres tests de ce dossier).
class _Seq implements Random {
  _Seq(this._values);

  final List<int> _values;
  int drawn = 0;

  @override
  int nextInt(int max) => _values[drawn++] - 1;

  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0;
}

DieShaderCache _brokenShaders() =>
    DieShaderCache(loader: (_) async => throw StateError('shader absent'));

const _dieSurface = ValueKey('die-surface');

Future<void> _open(
  WidgetTester tester, {
  required List<DamageRollSpec> rolls,
  String label = 'Dégâts',
  bool disableAnimations = false,
  bool settle = true,
  Random? random,
  Random? flightRandom,
  List<String>? announcements,
  Locale locale = const Locale('fr'),
  bool floorTotalAtZero = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDamageRollSheet(
              context,
              label: label,
              rolls: rolls,
              floorTotalAtZero: floorTotalAtZero,
              random: random,
              announcer: (_, text) => announcements?.add(text),
              shaderCache: _brokenShaders(),
              flightRandom: flightRandom ?? Random(7),
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('1 dé animé', () {
    testWidgets('formule, type de dégâts, aucun mode ni halo', (tester) async {
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(
            count: 1,
            sides: 8,
            modifier: 2,
            damageType: 'tranchant',
          ),
        ],
        random: _Seq([6]),
      );

      expect(find.text('DÉGÂTS'), findsOneWidget);
      expect(find.text('1d8 (6) +2 = 8 tranchant'), findsOneWidget);
      expect(find.byKey(_dieSurface), findsOneWidget);
      // Jamais de sélecteur Normal/Avantage/Désavantage ni de mention de
      // mode (contrairement au d20).
      expect(find.textContaining('Normal'), findsNothing);
      expect(find.textContaining('Avantage'), findsNothing);
      expect(find.textContaining('NATUREL'), findsNothing);
      expect(find.byKey(const Key('damageRollNextButton')), findsNothing);
    });

    testWidgets('sans type de dégâts connu : type omis', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 8)],
        random: _Seq([5]),
      );
      expect(find.text('1d8 (5) +0 = 5'), findsOneWidget);
    });

    testWidgets('sémantique composée, annoncée une fois posé', (tester) async {
      final handle = tester.ensureSemantics();
      final announcements = <String>[];
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(
            count: 1,
            sides: 8,
            modifier: 2,
            damageType: 'tranchant',
          ),
        ],
        random: _Seq([6]),
        announcements: announcements,
      );

      expect(announcements, [
        'Dégâts : d8 6, plus 2, total 8, dégâts tranchant',
      ]);
      handle.dispose();
    });
  });

  group('2 dés animés', () {
    testWidgets('les deux dés sont rendus, aucune étiquette Retenu/Écarté', (
      tester,
    ) async {
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(count: 2, sides: 6, modifier: 1, damageType: 'feu'),
        ],
        random: _Seq([4, 5]),
      );

      expect(find.byKey(_dieSurface), findsNWidgets(2));
      expect(find.text('2d6 (4, 5) +1 = 10 feu'), findsOneWidget);
      expect(find.text('Retenu'), findsNothing);
      expect(find.text('Écarté'), findsNothing);
    });
  });

  group('repli groupé (3 dés ou plus)', () {
    testWidgets('pastilles compactes, total agrégé, aucune animation de '
        'suspense', (tester) async {
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(count: 8, sides: 6, modifier: 3, damageType: 'feu'),
        ],
        random: _Seq([4, 2, 6, 1, 3, 5, 2, 6]),
        settle: false,
      );
      // Affichage immédiat (pas de couche plein écran, pas de dé animé).
      expect(find.byType(DiceFlightLayer), findsNothing);
      expect(find.byKey(_dieSurface), findsNothing);
      expect(find.byType(DieStaticFace), findsNWidgets(8));
      expect(find.text('4'), findsOneWidget);
      expect(find.text('2'), findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(find.text('8d6 +3 = 32 feu'), findsOneWidget);
    });

    testWidgets('sémantique composée : un fragment par dé', (tester) async {
      final handle = tester.ensureSemantics();
      final announcements = <String>[];
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(count: 3, sides: 6, modifier: 3, damageType: 'feu'),
        ],
        random: _Seq([4, 2, 6]),
        announcements: announcements,
      );

      expect(announcements, [
        'Dégâts : d6 4, d6 2, d6 6, plus 3, total 15, dégâts feu',
      ]);
      handle.dispose();
    });

    testWidgets('chaque pastille est exclue de la sémantique', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 3, sides: 6)],
        random: _Seq([4, 2, 6]),
      );
      expect(
        find.descendant(
          of: find.byType(DieStaticFace).first,
          matching: find.byType(ExcludeSemantics),
        ),
        findsNothing, // DieStaticFace lui-même est à l'intérieur de l'ExcludeSemantics.
      );
      expect(find.byType(ExcludeSemantics), findsWidgets);
      handle.dispose();
    });
  });

  group('d100 (paire de d10)', () {
    testWidgets('libellés Dizaines/Unités, formule dizaines + unités', (
      tester,
    ) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 100, modifier: 0)],
        random: _Seq([8, 4]),
      );

      expect(find.byKey(_dieSurface), findsNWidgets(2));
      expect(find.text('Dizaines'), findsOneWidget);
      expect(find.text('Unités'), findsOneWidget);
      expect(find.text('d100 (80 + 4) +0 = 84'), findsOneWidget);
      // La pastille "dizaines" affiche le libellé relabellisé ("80"),
      // jamais le tirage brut du d10 sous-jacent ("8") -- voir
      // `DieNumberBadge.label`/`D100TensLabels.labelFor`. La pastille
      // "unités" affiche `value % 10` ("4" ici, coïncide avec le tirage brut
      // puisque ce n'est pas 10) -- voir le cas limite ci-dessous pour le
      // cas où ça diverge.
      expect(find.text('80'), findsOneWidget);
      expect(find.text('8'), findsNothing);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('cas limite 00 + 0 = 100', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 100)],
        random: _Seq([10, 10]),
      );
      expect(find.text('d100 (0 + 0) +0 = 100'), findsOneWidget);
      // Les deux pastilles sont relabellisées : "dizaines" en "00" (jamais
      // "0" seul, ambigu avec la face unités) via `D100TensLabels.labelFor`,
      // "unités" en "0" (`value % 10`, jamais le tirage brut "10" qui se
      // lirait à tort "00" + "10" = "110" à côté du total "100" -- bug
      // trouvé par qa-testeur en écrivant ce test, PR #330, corrigé dans
      // `DieFlightLabelKind.tensUnits`/`_isUnitsDie`).
      expect(find.text('00'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('10'), findsNothing);
    });

    testWidgets('anglais : Tens / Units', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 100)],
        random: _Seq([8, 4]),
        locale: const Locale('en'),
      );
      expect(find.text('Tens'), findsOneWidget);
      expect(find.text('Units'), findsOneWidget);
    });
  });

  group('lancer mixte séquentiel', () {
    testWidgets('bouton "suivant" après le premier lancer, second lancer à '
        'son tap', (tester) async {
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(count: 1, sides: 8, damageType: 'tranchant'),
          DamageRollSpec(count: 1, sides: 6, damageType: 'feu'),
        ],
        random: _Seq([6, 3]),
      );

      expect(find.text('1d8 (6) +0 = 6 tranchant'), findsOneWidget);
      expect(find.byKey(const Key('damageRollNextButton')), findsOneWidget);
      // `PrimaryButton` affiche son libellé en majuscules.
      expect(find.text('LANCER 1D6'), findsOneWidget);

      await tester.tap(find.byKey(const Key('damageRollNextButton')));
      await tester.pumpAndSettle();

      expect(find.text('1d6 (3) +0 = 3 feu'), findsOneWidget);
      // Dernier lancer : plus de bouton "suivant".
      expect(find.byKey(const Key('damageRollNextButton')), findsNothing);
    });

    testWidgets('mixte animé puis groupé : bascule correctement', (
      tester,
    ) async {
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(count: 1, sides: 8, damageType: 'tranchant'),
          DamageRollSpec(count: 3, sides: 6, damageType: 'feu'),
        ],
        random: _Seq([6, 4, 2, 6]),
      );

      expect(find.byKey(_dieSurface), findsOneWidget);
      await tester.tap(find.byKey(const Key('damageRollNextButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(_dieSurface), findsNothing);
      expect(find.byType(DieStaticFace), findsNWidgets(3));
      expect(find.text('3d6 +0 = 12 feu'), findsOneWidget);
    });
  });

  group('animations coupées', () {
    testWidgets('1 dé : pose immédiate', (tester) async {
      final announcements = <String>[];
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(count: 1, sides: 8, damageType: 'tranchant'),
        ],
        random: _Seq([6]),
        disableAnimations: true,
        settle: false,
        announcements: announcements,
      );
      expect(find.text('1d8 (6) +0 = 6 tranchant'), findsOneWidget);
      expect(announcements, hasLength(1));
    });

    testWidgets('repli groupé : pose immédiate sans fondu', (tester) async {
      final announcements = <String>[];
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 3, sides: 6, damageType: 'feu')],
        random: _Seq([4, 2, 6]),
        disableAnimations: true,
        settle: false,
        announcements: announcements,
      );
      expect(find.text('3d6 +0 = 12 feu'), findsOneWidget);
      expect(announcements, hasLength(1));
    });
  });

  group('plancher à 0 (ticket #378, décision du 23/12/2026)', () {
    testWidgets('T14 FOR6 Gourdin, dé = 1 : 1d4 (1) −2 = 0 et mention', (
      tester,
    ) async {
      final announcements = <String>[];
      await _open(
        tester,
        rolls: const [
          DamageRollSpec(
            count: 1,
            sides: 4,
            modifier: -2,
            damageType: 'contondant',
          ),
        ],
        random: _Seq([1]),
        announcements: announcements,
      );
      expect(find.text('1d4 (1) −2 = 0 contondant'), findsOneWidget);
      expect(
        find.text('Les dégâts ne descendent jamais sous 0.'),
        findsOneWidget,
      );
      expect(announcements.single, contains('total 0'));
      expect(
        announcements.single,
        endsWith('Les dégâts ne descendent jamais sous 0.'),
      );
    });

    testWidgets('total brut nul ou positif : aucune mention', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 4, modifier: -2)],
        random: _Seq([2]),
      );
      expect(find.text('1d4 (2) −2 = 0'), findsOneWidget);
      expect(
        find.text('Les dégâts ne descendent jamais sous 0.'),
        findsNothing,
      );
    });

    testWidgets('repli groupé : plancher appliqué aussi', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 3, sides: 4, modifier: -10)],
        random: _Seq([1, 2, 1]),
      );
      expect(find.text('3d4 −10 = 0'), findsOneWidget);
      expect(
        find.text('Les dégâts ne descendent jamais sous 0.'),
        findsOneWidget,
      );
    });

    testWidgets('floorTotalAtZero: false (lancer libre) : total négatif '
        'conservé, aucune mention', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 4, modifier: -2)],
        random: _Seq([1]),
        floorTotalAtZero: false,
      );
      expect(find.text('1d4 (1) −2 = -1'), findsOneWidget);
      expect(
        find.text('Les dégâts ne descendent jamais sous 0.'),
        findsNothing,
      );
    });

    testWidgets('anglais', (tester) async {
      await _open(
        tester,
        rolls: const [DamageRollSpec(count: 1, sides: 4, modifier: -2)],
        random: _Seq([1]),
        locale: const Locale('en'),
      );
      expect(find.text('Damage never goes below 0.'), findsOneWidget);
    });
  });
}
