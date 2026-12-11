// Tests de widget de la feuille « FORME DE L'ARME »
// (`presentation/widgets/pact_weapon_picker_sheet.dart`).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/features/characters/data/pact_weapon_repository.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/pact_weapon_option.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/pact_weapon_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/pact_weapon_picker_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

class _FakePactWeaponRepository implements PactWeaponRepository {
  _FakePactWeaponRepository({this.options = const [], this.failures = 0});

  final List<PactWeaponOption> options;

  /// Nombre d'appels à faire échouer avant de répondre normalement.
  int failures;
  int fetchCount = 0;
  Completer<void>? gate;

  @override
  Future<List<PactWeaponOption>> fetchEligibleWeapons() async {
    fetchCount++;
    await gate?.future;
    if (failures > 0) {
      failures--;
      throw const CharacterFailure('boom');
    }
    return options;
  }

  @override
  Future<WriteOutcome> setPactWeapon({
    required String characterId,
    required int itemId,
  }) => throw UnimplementedError('la feuille ne doit jamais écrire');
}

const _rapier = PactWeaponOption(
  id: 1,
  name: 'Rapière',
  damageDice: '1d8',
  damageType: 'perforant',
  properties: ['finesse'],
);
const _dagger = PactWeaponOption(
  id: 2,
  name: 'Dague',
  damageDice: '1d4',
  damageType: 'perforant',
  properties: ['finesse', 'légère', 'lancer'],
);
const _shortSword = PactWeaponOption(
  id: 3,
  name: 'Épée courte',
  damageDice: '1d6',
  damageType: 'perforant',
);

/// Homonyme 2024 (ticket Project #7 « Nexus : objets filtrés par édition et
/// armes classées par donnée ») — édition différente de [_dagger], doit
/// être exclue des options d'un personnage 2014 par `pactWeaponOptionsProvider`
/// ([ItemEditionFilter]).
const _dagger2024 = PactWeaponOption(
  id: 4,
  name: 'Dague 2024',
  damageDice: '1d4',
  damageType: 'perforant',
  edition: '2024',
);

/// Ouvre la feuille depuis un bouton ; le résultat (arme choisie ou `null`)
/// est stocké dans [result].
class _Harness {
  bool completed = false;
  PactWeaponOption? result;
}

Future<_Harness> _open(
  WidgetTester tester,
  _FakePactWeaponRepository repository, {
  int? currentWeaponId,
  Locale locale = const Locale('fr'),
  String edition = '2014',
}) async {
  final harness = _Harness();
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [pactWeaponRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        // `pact_weapon_picker_sheet.dart` lit `AppLocalizations.of(context)!`
        // (chantier "traduction de l'app" Phase B, lot "Characters —
        // classe/race/maîtrises") : sans ces delegates, l'appel renverrait
        // `null` et le `!` planterait. `fr` par défaut, `en` passé
        // explicitement par le groupe "locale anglaise" plus bas.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                harness.result = await showPactWeaponPickerSheet(
                  context,
                  currentWeaponId: currentWeaponId,
                  edition: edition,
                );
                harness.completed = true;
              },
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ouvrir'));
  await tester.pumpAndSettle();
  return harness;
}

void main() {
  testWidgets('titre, recherche, liste triée sans accents ni casse avec '
      'sous-titres', (tester) async {
    await _open(
      tester,
      _FakePactWeaponRepository(options: [_rapier, _shortSword, _dagger]),
    );

    expect(find.text("FORME DE L'ARME"), findsOneWidget);
    expect(find.text('Rechercher une arme...'), findsOneWidget);
    expect(find.text('1d8 perforant · finesse'), findsOneWidget);
    expect(find.text('1d6 perforant'), findsOneWidget);
    expect(
      find.text('1d4 perforant · finesse, légère, lancer'),
      findsOneWidget,
    );

    final dague = tester.getTopLeft(find.text('Dague')).dy;
    final epee = tester.getTopLeft(find.text('Épée courte')).dy;
    final rapiere = tester.getTopLeft(find.text('Rapière')).dy;
    expect(dague, lessThan(epee));
    expect(epee, lessThan(rapiere));
  });

  testWidgets(
    'un tap ferme la feuille et retourne l\'arme, sans confirmation',
    (tester) async {
      final harness = await _open(
        tester,
        _FakePactWeaponRepository(options: [_rapier, _dagger]),
      );

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();

      expect(find.text("FORME DE L'ARME"), findsNothing);
      expect(harness.completed, isTrue);
      expect(harness.result, _dagger);
    },
  );

  testWidgets('la forme courante est marquée sélectionnée (sémantique)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(
      tester,
      _FakePactWeaponRepository(options: [_rapier, _dagger]),
      currentWeaponId: 1,
    );

    expect(
      tester.getSemantics(find.text('Rapière')),
      matchesSemantics(
        isSelected: true,
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        label: 'Rapière\n1d8 perforant · finesse',
      ),
    );
    handle.dispose();
  });

  testWidgets('retaper la forme courante ferme en renvoyant la même arme', (
    tester,
  ) async {
    final harness = await _open(
      tester,
      _FakePactWeaponRepository(options: [_rapier, _dagger]),
      currentWeaponId: 1,
    );

    await tester.tap(find.text('Rapière'));
    await tester.pumpAndSettle();

    expect(harness.result, _rapier);
  });

  testWidgets('recherche sans accents ni casse ; aucun résultat', (
    tester,
  ) async {
    await _open(
      tester,
      _FakePactWeaponRepository(options: [_rapier, _dagger, _shortSword]),
    );

    await tester.enterText(find.byType(TextFormField), 'EPEE');
    await tester.pump();
    expect(find.text('Épée courte'), findsOneWidget);
    expect(find.text('Dague'), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'zzz');
    await tester.pump();
    expect(find.text('Aucune arme trouvée.'), findsOneWidget);
  });

  testWidgets(
    "filtre par édition (ticket Project #7) : un personnage '2014' ne voit "
    "que l'arme 2014, jamais son homonyme 2024",
    (tester) async {
      await _open(
        tester,
        _FakePactWeaponRepository(options: [_dagger, _dagger2024]),
        edition: '2014',
      );

      expect(find.text('Dague'), findsOneWidget);
      expect(find.text('Dague 2024'), findsNothing);
    },
  );

  testWidgets(
    "filtre par édition (ticket Project #7) : un personnage '2024' ne voit "
    "que l'arme 2024, jamais l'arme 2014",
    (tester) async {
      await _open(
        tester,
        _FakePactWeaponRepository(options: [_dagger, _dagger2024]),
        edition: '2024',
      );

      expect(find.text('Dague 2024'), findsOneWidget);
      expect(find.text('Dague'), findsNothing);
    },
  );

  testWidgets(
    "régression D… (relevée par regles-dnd) : un personnage '2024' voit "
    'la feuille 2014 (repli) quand AUCUNE arme 2024 n\'existe encore — '
    'jamais une liste vide',
    (tester) async {
      await _open(
        tester,
        _FakePactWeaponRepository(options: [_dagger]),
        edition: '2024',
      );

      expect(find.text('Dague'), findsOneWidget);
    },
  );

  testWidgets('liste vide : « Aucune arme disponible. »', (tester) async {
    await _open(tester, _FakePactWeaponRepository());

    expect(find.text('Aucune arme disponible.'), findsOneWidget);
  });

  testWidgets('chargement : indicateur de progression', (tester) async {
    final repository = _FakePactWeaponRepository(options: [_rapier])
      ..gate = Completer<void>();
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [pactWeaponRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPactWeaponPickerSheet(context),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Rapière'), findsOneWidget);
  });

  testWidgets('erreur : message et « Réessayer » relance le chargement', (
    tester,
  ) async {
    final repository = _FakePactWeaponRepository(
      options: [_rapier],
      failures: 1,
    );
    await _open(tester, repository);

    expect(
      find.text('Impossible de charger les armes. Réessayez.'),
      findsOneWidget,
    );
    expect(repository.fetchCount, 1);

    await tester.tap(find.widgetWithText(SecondaryButton, 'RÉESSAYER'));
    await tester.pumpAndSettle();

    expect(repository.fetchCount, 2);
    expect(find.text('Rapière'), findsOneWidget);
  });

  testWidgets('fermer sans choisir retourne null', (tester) async {
    final harness = await _open(
      tester,
      _FakePactWeaponRepository(options: [_rapier]),
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(harness.completed, isTrue);
    expect(harness.result, isNull);
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('titre et indice de recherche en anglais', (tester) async {
      await _open(
        tester,
        _FakePactWeaponRepository(options: [_rapier]),
        locale: const Locale('en'),
      );

      expect(find.text('WEAPON FORM'), findsOneWidget);
      expect(find.text('Search for a weapon...'), findsOneWidget);
    });

    testWidgets('liste vide et absence de résultat en anglais', (tester) async {
      await _open(
        tester,
        _FakePactWeaponRepository(),
        locale: const Locale('en'),
      );

      expect(find.text('No weapon available.'), findsOneWidget);
    });
  });

  // Ticket GitHub Project #7 ("Bug clavier global : recouvre le champ de
  // texte en bas d'écran", 11/12/2026) : `KeyboardSafeSheetHeight` protège
  // aussi ce champ de recherche par cohérence avec le reste du gabarit B
  // (même mécanisme partagé que les sheets à champ en bas de la liste),
  // même si en pratique ce champ, juste sous `SheetHeaderBar`, n'a jamais
  // été menacé par le clavier (il reste visible bien avant que la sheet ne
  // se réduise) — ce test documente l'absence de régression plutôt qu'une
  // vraie discrimination (contrairement à `add_reward_sheet_test.dart` par
  // exemple).
  testWidgets(
    'clavier ouvert (champ de recherche) : reste entièrement visible, '
    'aucune exception',
    (tester) async {
      final harness = await _open(tester, _FakePactWeaponRepository());
      tester.view.physicalSize = const Size(400, 600);
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();

      final searchField = find.byType(TextFormField);
      await tester.tap(searchField);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 400);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      const keyboardTop = 600 - 400;
      expect(
        tester.getBottomRight(searchField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
      expect(harness.completed, isFalse);
    },
  );
}
