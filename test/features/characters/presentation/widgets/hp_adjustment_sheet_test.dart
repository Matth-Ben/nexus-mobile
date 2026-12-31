// Tests de widget de la feuille d'ajustement PV détaillée
// (`presentation/widgets/hp_adjustment_sheet.dart`, bouton crayon du bandeau
// PV) — feuille dans un `MaterialApp` minimal, aucun dépôt à injecter :
// `onApply` est un simple callback synchrone (comportement inchangé par le
// chantier "traduction de l'app" Phase B, lot "Characters — PV/XP/Repos/
// Montée de niveau", qui migre uniquement les textes affichés).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/features/characters/domain/hp_adjustment.dart';
import 'package:personnages/features/characters/presentation/widgets/hp_adjustment_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _initialState = HpState(currentHp: 10, maxHp: 20, temporaryHp: 0);

/// Bouton d'action du pied (ticket Project #7 #417), à droite d'ANNULER.
final _primaryButton = find.byWidgetPredicate(
  (widget) => widget is SheetButton && widget.role == SheetButtonRole.primary,
);

Future<HpState?> _open(
  WidgetTester tester, {
  HpState state = _initialState,
  Locale locale = const Locale('fr'),
}) async {
  HpState? applied;
  await tester.pumpWidget(
    MaterialApp(
      // `hp_adjustment_sheet.dart` lit `AppLocalizations.of(context)!`
      // (chantier "traduction de l'app" Phase B, lot "Characters — PV/XP/
      // Repos/Montée de niveau") : sans ces delegates, l'appel renverrait
      // `null` et le `!` planterait.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showHpAdjustmentSheet(
              context,
              state: state,
              onApply: (value) => applied = value,
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
  return applied;
}

void main() {
  testWidgets(
    'affiche le titre et les 3 segments Dégâts/Soins/PV temp., "Appliquer" '
    'désactivé tant qu\'aucun montant n\'est saisi',
    (tester) async {
      await _open(tester);

      expect(find.text('AJUSTER LES PV'), findsOneWidget);
      expect(find.text('DÉGÂTS'), findsOneWidget);
      expect(find.text('SOINS'), findsOneWidget);
      expect(find.text('PV TEMP.'), findsOneWidget);

      final button = tester.widget<SheetButton>(_primaryButton);
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('le bouton principal suit le mode actif (jamais la couleur '
      'seule) et la borne est affichée dans l\'aperçu', (tester) async {
    await _open(tester);

    expect(find.text('INFLIGER'), findsOneWidget);
    expect(find.text('Saisissez un montant · Max 9999'), findsOneWidget);
    await tester.tap(find.text('SOINS'));
    await tester.pump();
    expect(find.text('SOIGNER'), findsOneWidget);
    expect(find.text('INFLIGER'), findsNothing);
    await tester.tap(find.text('PV TEMP.'));
    await tester.pump();
    expect(find.text('AJOUTER'), findsOneWidget);
    await tester.tap(find.text('DÉGÂTS'));
    await tester.pump();
    expect(find.text('INFLIGER'), findsOneWidget);
  });

  testWidgets(
    'segment "Dégâts" (défaut) : augmenter le montant puis "Appliquer" '
    'transmet l\'état avec les PV retirés',
    (tester) async {
      HpState? applied;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showHpAdjustmentSheet(
                  context,
                  state: _initialState,
                  onApply: (value) => applied = value,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Augmenter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('INFLIGER'));
      await tester.pumpAndSettle();

      expect(applied?.currentHp, 9);
      expect(find.text('AJUSTER LES PV'), findsNothing);
    },
  );

  testWidgets('"Annuler" ferme la feuille sans appeler onApply', (
    tester,
  ) async {
    HpState? applied;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showHpAdjustmentSheet(
                context,
                state: _initialState,
                onApply: (value) => applied = value,
              ),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Augmenter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();

    expect(applied, isNull);
    expect(find.text('AJUSTER LES PV'), findsNothing);
  });

  group('saisie numérique', () {
    Future<List<HpState>> openSheet(
      WidgetTester tester, {
      HpState state = _initialState,
      Size? size,
      double textScale = 1,
    }) async {
      final applied = <HpState>[];
      if (size != null) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
      }
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showHpAdjustmentSheet(
                  context,
                  state: state,
                  onApply: applied.add,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      return applied;
    }

    testWidgets('saisir 27 puis Appliquer = 27 dégâts en un seul geste', (
      tester,
    ) async {
      final applied = await openSheet(
        tester,
        state: const HpState(currentHp: 40, maxHp: 50, temporaryHp: 0),
      );

      await tester.enterText(find.byType(TextField), '27');
      await tester.pump();
      await tester.tap(find.text('INFLIGER'));
      await tester.pumpAndSettle();

      expect(applied, hasLength(1));
      expect(applied.single.currentHp, 13);
    });

    testWidgets('dégâts supérieurs aux PV : bornés à 0', (tester) async {
      final applied = await openSheet(tester);

      await tester.enterText(find.byType(TextField), '500');
      await tester.pump();
      await tester.tap(find.text('INFLIGER'));
      await tester.pumpAndSettle();

      expect(applied.single.currentHp, 0);
    });

    testWidgets('soins supérieurs au manque : bornés au maximum', (
      tester,
    ) async {
      final applied = await openSheet(tester);

      await tester.tap(find.text('SOINS'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '500');
      await tester.pump();
      await tester.tap(find.text('SOIGNER'));
      await tester.pumpAndSettle();

      expect(applied.single.currentHp, 20);
    });

    testWidgets('PV temporaires : maximum non cumulé — « Ajouter » désactivé '
        'quand le montant ne dépasse pas l\'actuel (décision du 23/12/2026, '
        'ticket #378)', (tester) async {
      final applied = await openSheet(
        tester,
        state: const HpState(currentHp: 10, maxHp: 20, temporaryHp: 8),
      );

      await tester.tap(find.text('PV TEMP.'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '5');
      await tester.pump();
      expect(tester.widget<SheetButton>(_primaryButton).onPressed, isNull);
      await tester.tap(find.text('AJOUTER'));
      await tester.pumpAndSettle();
      expect(applied, isEmpty);

      await tester.enterText(find.byType(TextField), '9');
      await tester.pump();
      await tester.tap(find.text('AJOUTER'));
      await tester.pumpAndSettle();
      expect(applied.single.temporaryHp, 9);
    });

    testWidgets('PV temporaires absorbent d\'abord les dégâts', (tester) async {
      final applied = await openSheet(
        tester,
        state: const HpState(currentHp: 10, maxHp: 20, temporaryHp: 8),
      );

      await tester.enterText(find.byType(TextField), '12');
      await tester.pump();
      await tester.tap(find.text('INFLIGER'));
      await tester.pumpAndSettle();

      expect(applied.single.temporaryHp, 0);
      expect(applied.single.currentHp, 6);
    });

    testWidgets('champ vide ou 0 : Appliquer reste désactivé', (tester) async {
      await openSheet(tester);

      await tester.enterText(find.byType(TextField), '0');
      await tester.pump();
      expect(tester.widget<SheetButton>(_primaryButton).onPressed, isNull);
    });

    testWidgets('tient à 320 px de large avec texte système agrandi', (
      tester,
    ) async {
      await openSheet(tester, size: const Size(320, 640), textScale: 1.6);
      expect(tester.takeException(), isNull);
      expect(find.text('INFLIGER'), findsOneWidget);
    });
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement pour le
    // titre, les 3 segments et les 2 boutons.
    testWidgets('titre, segments et boutons en anglais', (tester) async {
      await _open(tester, locale: const Locale('en'));

      expect(find.text('ADJUST HP'), findsOneWidget);
      expect(find.text('DAMAGE'), findsOneWidget);
      expect(find.text('HEALING'), findsOneWidget);
      expect(find.text('TEMP. HP'), findsOneWidget);
      expect(find.text('CANCEL'), findsOneWidget);
      expect(find.text('INFLICT'), findsOneWidget);
      expect(find.text('Enter an amount · Max 9999'), findsOneWidget);

      await tester.tap(find.text('HEALING'));
      await tester.pump();
      expect(find.text('HEAL'), findsOneWidget);
      await tester.tap(find.text('TEMP. HP'));
      await tester.pump();
      expect(find.text('ADD'), findsOneWidget);
    });
  });

  group('montants rapides et aperçu en direct (ticket #378)', () {
    Future<List<HpState>> open(
      WidgetTester tester, {
      required HpState state,
      Locale locale = const Locale('fr'),
    }) async {
      final applied = <HpState>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showHpAdjustmentSheet(
                  context,
                  state: state,
                  onApply: applied.add,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      return applied;
    }

    String primary(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const Key('hpAdjustmentPreviewPrimary')))
        .textSpan!
        .toPlainText();

    Finder secondary() => find.byKey(const Key('hpAdjustmentPreviewSecondary'));

    String secondaryText(WidgetTester tester) =>
        tester.widget<Text>(secondary()).data!;

    Future<void> amount(WidgetTester tester, int value) async {
      await tester.enterText(find.byType(TextField), '$value');
      await tester.pump();
    }

    Future<void> mode(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    SheetButton applyButton(WidgetTester tester) =>
        tester.widget<SheetButton>(_primaryButton);

    testWidgets('puces de montant et aperçu centrés horizontalement (revue '
        'direction-artistique)', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 0),
      );
      await amount(tester, 8);
      final sheet = tester.getRect(find.byType(BottomSheet));
      // Puce du milieu (8) et ligne principale de l'aperçu : centrées sur la
      // feuille, pas calées à gauche.
      expect(
        tester.getCenter(find.byKey(const Key('hpQuickAmount8'))).dx,
        moreOrLessEquals(sheet.center.dx, epsilon: 1),
      );
      expect(
        tester
            .getCenter(find.byKey(const Key('hpAdjustmentPreviewPrimary')))
            .dx,
        moreOrLessEquals(sheet.center.dx, epsilon: 1),
      );
    });

    testWidgets('5 puces 1/5/8/10/20 ; un appui REMPLACE le montant et '
        'marque la puce sélectionnée', (tester) async {
      final handle = tester.ensureSemantics();
      final applied = await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 0),
      );
      for (final value in const [1, 5, 8, 10, 20]) {
        expect(find.byKey(Key('hpQuickAmount$value')), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('hpQuickAmount5')));
      await tester.pump();
      expect(find.widgetWithText(TextField, '5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('hpQuickAmount8')));
      await tester.pump();
      // Remplace (8), jamais additionne (13).
      expect(find.widgetWithText(TextField, '8'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const Key('hpQuickAmount8'))),
        matchesSemantics(
          label: 'Montant 8',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.byKey(const Key('hpQuickAmount5'))),
        matchesSemantics(
          label: 'Montant 5',
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Montants rapides'), findsOneWidget);

      await tester.tap(find.text('INFLIGER'));
      await tester.pumpAndSettle();
      expect(applied.single.currentHp, 23);
      handle.dispose();
    });

    testWidgets('puce : répond sur au moins 44×44, dessin de 30', (
      tester,
    ) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 0),
      );
      final chip = tester.getRect(find.byKey(const Key('hpQuickAmount5')));
      expect(chip.width, greaterThanOrEqualTo(44));
      expect(chip.height, 30);
      for (final dy in const [-21.0, 21.0]) {
        await tester.tap(find.byKey(const Key('hpQuickAmount1')));
        await tester.pump();
        expect(find.widgetWithText(TextField, '1'), findsOneWidget);
        await tester.tapAt(chip.center + Offset(0, dy));
        await tester.pump();
        expect(find.widgetWithText(TextField, '5'), findsOneWidget);
      }
    });

    testWidgets('montant 0 : « Saisissez un montant · Max 9999 »', (
      tester,
    ) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 0),
      );
      expect(primary(tester), 'Saisissez un montant · Max 9999');
      expect(secondary(), findsNothing);
    });

    testWidgets('dégâts sans PV temporaires : « 31 PV → 23 PV », libellé '
        'sémantique', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 0),
      );
      await amount(tester, 8);
      expect(primary(tester), '31 PV → 23 PV');
      expect(secondary(), findsNothing);
      expect(
        find.bySemanticsLabel('Aperçu : 31 points de vie, deviendront 23'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('dégâts avec PV temporaires (5 temp., 10 dégâts) : « 31 PV → '
        '26 PV · les 5 PV temporaires partent d\'abord », détail lu par un '
        'lecteur d\'écran', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 5),
      );
      await amount(tester, 10);
      expect(
        primary(tester),
        "31 PV → 26 PV · les 5 PV temporaires partent d'abord",
      );
      expect(secondary(), findsNothing);
      expect(
        find.bySemanticsLabel(
          'Aperçu : 31 points de vie, deviendront 26. '
          '5 PV temporaires absorbés (5 → 0)',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('dégâts qui emportent le seul PV temporaire : singulier', (
      tester,
    ) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 1),
      );
      await amount(tester, 5);
      expect(primary(tester), "31 PV → 27 PV · le PV temporaire part d'abord");
    });

    testWidgets('dégâts entièrement absorbés : « 31 PV (inchangés) · 4 PV '
        'temporaires absorbés (8 → 4) »', (tester) async {
      final handle = tester.ensureSemantics();
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 8),
      );
      await amount(tester, 4);
      expect(
        primary(tester),
        '31 PV (inchangés) · 4 PV temporaires absorbés (8 → 4)',
      );
      expect(secondary(), findsNothing);
      expect(
        find.bySemanticsLabel(
          'Aperçu : 31 PV (inchangés). 4 PV temporaires absorbés (8 → 4)',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('dégâts à 0 PV : « 0 PV (inchangés) »', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 0, maxHp: 31, temporaryHp: 0),
      );
      await amount(tester, 4);
      expect(primary(tester), '0 PV (inchangés)');
      expect(secondary(), findsNothing);
    });

    testWidgets('montant au maximum : « Max 9999 » en dernière note', (
      tester,
    ) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 2),
      );
      await amount(tester, 9999);
      expect(
        primary(tester),
        "31 PV → 0 PV · les 2 PV temporaires partent d'abord · Max 9999",
      );
    });

    testWidgets('un seul PV temporaire absorbé : singulier', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 8),
      );
      await amount(tester, 1);
      expect(
        primary(tester),
        '31 PV (inchangés) · 1 PV temporaire absorbé (8 → 7)',
      );
    });

    testWidgets('soins : « 18 PV → 26 PV » ; plafonné : « Maximum atteint '
        '(31) »', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 18, maxHp: 31, temporaryHp: 0),
      );
      await mode(tester, 'SOINS');
      await amount(tester, 8);
      expect(primary(tester), '18 PV → 26 PV');
      expect(secondary(), findsNothing);

      // Atteint le maximum sans le dépasser : pas plafonné.
      await amount(tester, 13);
      expect(primary(tester), '18 PV → 31 PV');
      expect(secondary(), findsNothing);

      await amount(tester, 20);
      expect(primary(tester), '18 PV → 31 PV · Maximum atteint (31)');
      expect(secondary(), findsNothing);
    });

    testWidgets('soins déjà au maximum : « 31 PV (déjà au maximum) »', (
      tester,
    ) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 0),
      );
      await mode(tester, 'SOINS');
      await amount(tester, 5);
      expect(primary(tester), '31 PV (déjà au maximum)');
      expect(secondary(), findsNothing);
    });

    testWidgets('PV temporaires, montant > actuel : « PV temporaires : 3 → 8 »'
        ', « Ajouter » actif', (tester) async {
      final applied = await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 3),
      );
      await mode(tester, 'PV TEMP.');
      await tester.tap(find.byKey(const Key('hpQuickAmount8')));
      await tester.pump();
      expect(primary(tester), 'PV temporaires : 3 → 8');
      expect(secondary(), findsNothing);
      expect(applyButton(tester).onPressed, isNotNull);
      await tester.tap(find.text('AJOUTER'));
      await tester.pumpAndSettle();
      expect(applied.single.temporaryHp, 8);
    });

    testWidgets('PV temporaires, montant ≤ actuel : « PV temporaires : 8 '
        '(inchangés) » + explication, « Ajouter » désactivé', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 8),
      );
      await mode(tester, 'PV TEMP.');
      for (final value in const [5, 8]) {
        await amount(tester, value);
        expect(primary(tester), 'PV temporaires : 8 (inchangés)');
        expect(
          secondaryText(tester),
          'Les PV temporaires ne se cumulent pas : vous gardez le total le '
          'plus élevé.',
        );
        expect(applyButton(tester).onPressed, isNull, reason: '$value');
      }
    });

    testWidgets('le changement de mode recalcule l\'aperçu', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 18, maxHp: 31, temporaryHp: 0),
      );
      await amount(tester, 10);
      expect(primary(tester), '18 PV → 8 PV');
      await mode(tester, 'SOINS');
      expect(primary(tester), '18 PV → 28 PV');
      await mode(tester, 'PV TEMP.');
      expect(primary(tester), 'PV temporaires : 0 → 10');
    });

    testWidgets('anglais', (tester) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 5),
        locale: const Locale('en'),
      );
      expect(primary(tester), 'Enter an amount · Max 9999');
      await amount(tester, 10);
      expect(primary(tester), '31 HP → 26 HP · the 5 temporary HP go first');
    });

    testWidgets('anglais : PV temporaires qui ne se cumulent pas', (
      tester,
    ) async {
      await open(
        tester,
        state: const HpState(currentHp: 31, maxHp: 31, temporaryHp: 8),
        locale: const Locale('en'),
      );
      await mode(tester, 'TEMP. HP');
      await amount(tester, 5);
      expect(
        secondaryText(tester),
        "Temporary HP don't stack: you keep the higher total.",
      );
    });
  });
}
