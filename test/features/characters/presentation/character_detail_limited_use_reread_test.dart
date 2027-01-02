// « Utiliser » depuis une fenêtre restée ouverte pendant que la fiche est relue
// (D476, ticket Nexus #444) : l'écriture, absolue, part de la fiche au moment
// de l'utilisation. Sinon la seconde utilisation réécrit la valeur de la
// première et ne coûte rien. Même règle que le lancer d'un sort
// (character_detail_spell_cast_reread_test.dart). Aussi : double appui,
// écriture lente ou refusée.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_feat_summary.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_detail_provider.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/fake_slot_repository.dart';
import '../../../support/sheet_button_finders.dart';

const _rage = CharacterClassFeature(
  id: 1,
  name: 'Rage',
  level: 1,
  usesMax: 3,
  restType: 'repos_long',
);
const _luck = CharacterFeatSummary(
  id: 2,
  name: 'Chanceux',
  description: 'Trois points de chance.',
  usesMax: 3,
  restType: 'repos_long',
);
const _hands = CharacterRacialTrait(
  id: 3,
  name: 'Mains guérisseuses',
  description: 'Soigne au toucher.',
  usesMax: 3,
  restType: 'repos_long',
);

const _names = ['Rage', 'Chanceux', 'Mains guérisseuses'];

CharacterDetail _detail({int? remaining}) => wizardDetail().copyWith(
  classFeatures: [
    if (remaining == null) _rage else _rage.copyWithUsesRemaining(remaining),
  ],
  feats: [
    if (remaining == null) _luck else _luck.copyWithUsesRemaining(remaining),
  ],
  racialTraits: [
    if (remaining == null) _hands else _hands.copyWithUsesRemaining(remaining),
  ],
);

/// Note les utilisations et les rend à la relecture, retenue entre [hold] et
/// [release].
class _Repository extends FakeSlotRepository {
  _Repository(super.current);

  final uses = <({String name, int id, int remaining})>[];
  Completer<void>? _gate;

  /// Retient les écritures ; [error] est levée ensuite.
  Completer<void>? writeGate;

  Future<void> _write() async {
    await writeGate?.future;
    if (error case final failure?) throw failure;
  }

  void hold() => _gate = Completer<void>();

  void release() {
    _gate!.complete();
    _gate = null;
  }

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    await _gate?.future;
    return current;
  }

  @override
  Future<WriteOutcome> useClassFeature({
    required String characterId,
    required int classFeatureId,
    required int usesRemaining,
  }) async {
    final name = current.classFeatures
        .firstWhere((feature) => feature.id == classFeatureId)
        .name;
    uses.add((name: name, id: classFeatureId, remaining: usesRemaining));
    await _write();
    current = current.copyWith(
      classFeatures: [
        for (final feature in current.classFeatures)
          if (feature.id == classFeatureId)
            feature.copyWithUsesRemaining(usesRemaining)
          else
            feature,
      ],
    );
    return outcome;
  }

  @override
  Future<WriteOutcome> useFeat({
    required String characterId,
    required int featId,
    required int usesRemaining,
  }) async {
    uses.add((name: 'Chanceux', id: featId, remaining: usesRemaining));
    await _write();
    current = current.copyWith(
      feats: [_luck.copyWithUsesRemaining(usesRemaining)],
    );
    return outcome;
  }

  @override
  Future<WriteOutcome> useRacialTrait({
    required String characterId,
    required int raceTraitLimitedUseId,
    required int usesRemaining,
  }) async {
    uses.add((
      name: 'Mains guérisseuses',
      id: raceTraitLimitedUseId,
      remaining: usesRemaining,
    ));
    await _write();
    current = current.copyWith(
      racialTraits: [_hands.copyWithUsesRemaining(usesRemaining)],
    );
    return outcome;
  }
}

Future<void> _pump(WidgetTester tester, _Repository repository) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [characterRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('fr'),
        home: CharacterDetailScreen(characterId: '1'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('APT.'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(InkWell, 'APTITUDES'));
  await tester.pumpAndSettle();
}

/// Relit la fiche : file vidée au retour du réseau, ou changement fait ailleurs.
Future<void> _reread(WidgetTester tester) async {
  ProviderScope.containerOf(tester.element(find.byType(CharacterDetailScreen)))
      .invalidate(characterDetailProvider('1'));
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
  expect(find.byType(SheetWindow), findsOneWidget);
}

Future<void> _tapUse(WidgetTester tester) async {
  await tester.tap(primarySheetButton('UTILISER'));
  await tester.pumpAndSettle();
}

bool _canUse(WidgetTester tester) =>
    tester.widget<SheetButton>(primarySheetButton('UTILISER')).onPressed !=
    null;

void main() {
  for (final name in _names) {
    group(name, () {
      testWidgets('double appui : une seule utilisation, la fiche reste '
          'ouverte', (tester) async {
        final repository = _Repository(_detail());
        await _pump(tester, repository);
        await _open(tester, name);
        final button = tester.getCenter(primarySheetButton('UTILISER'));
        await tester.tapAt(button);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tapAt(button);
        await tester.pumpAndSettle();

        expect(repository.uses.map((use) => use.remaining), [2]);
        expect(find.byType(CharacterDetailScreen), findsOneWidget);
      });

      testWidgets('écriture lente, fiche relue entre-temps : dépense '
          'affichée, rien d’autre ne part, la suivante coûte', (tester) async {
        final repository = _Repository(_detail())..writeGate = Completer();
        await _pump(tester, repository);
        await _open(tester, name);
        await _tapUse(tester);
        // Le serveur ne connaît pas encore la dépense.
        await _reread(tester);

        await _open(tester, name);
        expect(find.textContaining('2 / 3'), findsOneWidget);
        expect(_canUse(tester), isFalse);
        Navigator.of(tester.element(find.byType(SheetWindow))).pop();
        repository.writeGate!.complete();
        await tester.pumpAndSettle();

        await _open(tester, name);
        await _tapUse(tester);
        expect(repository.uses.map((use) => use.remaining), [2, 1]);
      });

      testWidgets('écriture refusée, fiche relue entre-temps : utilisation '
          'rendue, une seule fois', (tester) async {
        final repository = _Repository(_detail(remaining: 2))
          ..writeGate = Completer()
          ..error = const CharacterFailure('Refusé.');
        await _pump(tester, repository);
        await _open(tester, name);
        await _tapUse(tester);
        await _reread(tester);
        repository.writeGate!.complete();
        await tester.pumpAndSettle();
        expect(find.text('Refusé.'), findsOneWidget);

        repository.error = null;
        await _open(tester, name);
        await _tapUse(tester);
        await _open(tester, name);
        await _tapUse(tester);
        expect(repository.uses.map((use) => use.remaining), [1, 1, 0]);
        await _open(tester, name);
        expect(_canUse(tester), isFalse);
      });

      for (final online in [true, false]) {
        testWidgets('${online ? 'en ligne' : 'hors ligne'}, fiche relue '
            'fenêtre ouverte : la seconde utilisation coûte aussi', (
          tester,
        ) async {
          final repository = _Repository(_detail())
            ..outcome = online ? WriteOutcome.synced : WriteOutcome.queued;
          await _pump(tester, repository);

          if (online) repository.hold();
          await _open(tester, name);
          await _tapUse(tester);
          await _open(tester, name);
          if (online) repository.release();
          await _reread(tester);

          await _tapUse(tester);
          expect(repository.uses.map((use) => use.remaining), [2, 1]);
          expect(repository.uses.map((use) => use.name).toSet(), {name});
        });
      }

      testWidgets('dernière utilisation dépensée ailleurs : rien n’est écrit, '
          'le joueur est prévenu', (tester) async {
        final repository = _Repository(_detail(remaining: 1));
        await _pump(tester, repository);
        await _open(tester, name);
        repository.current = _detail(remaining: 0);
        await _reread(tester);

        await _tapUse(tester);
        expect(repository.uses, isEmpty);
        expect(
          find.text("Plus d'utilisation disponible : $name."),
          findsOneWidget,
        );
      });

      testWidgets('disparu de la fiche relue : rien n’est écrit, le joueur est '
          'prévenu', (tester) async {
        final repository = _Repository(_detail());
        await _pump(tester, repository);
        await _open(tester, name);
        repository.current = wizardDetail();
        await _reread(tester);

        await _tapUse(tester);
        expect(repository.uses, isEmpty);
        expect(
          find.text("Plus d'utilisation disponible : $name."),
          findsOneWidget,
        );
      });
    });
  }

  group('aptitude changée par un passage de niveau, fenêtre ouverte', () {
    const before = CharacterClassFeature(
      id: 10,
      name: 'Conduit divin',
      level: 2,
      usesMax: 1,
      restType: 'repos_court',
    );

    Future<_Repository> useAfterLevelUp(
      WidgetTester tester,
      CharacterClassFeature after,
    ) async {
      final repository = _Repository(
        wizardDetail().copyWith(classFeatures: const [before]),
      );
      await _pump(tester, repository);
      await _open(tester, 'Conduit divin');
      repository.current = wizardDetail().copyWith(classFeatures: [after]);
      await _reread(tester);
      await _tapUse(tester);
      return repository;
    }

    testWidgets('palier suivant : l’utilisation porte sur lui', (tester) async {
      final repository = await useAfterLevelUp(
        tester,
        const CharacterClassFeature(
          id: 11,
          name: 'Conduit divin',
          level: 2,
          usesMax: 2,
          usesRemaining: 2,
          restType: 'repos_court',
          lowerTiers: [(id: 10, usesMax: 1)],
        ),
      );
      expect(repository.uses, [(name: 'Conduit divin', id: 11, remaining: 1)]);
    });

    testWidgets('dépensée juste avant : comptée une fois, puis oubliée après '
        'une recharge faite ailleurs', (tester) async {
      CharacterClassFeature after(int remaining) => CharacterClassFeature(
        id: 11,
        name: 'Conduit divin',
        level: 2,
        usesMax: 2,
        usesRemaining: remaining,
        restType: 'repos_court',
        lowerTiers: const [(id: 10, usesMax: 1)],
      );
      final repository = _Repository(
        wizardDetail().copyWith(classFeatures: const [before]),
      );
      await _pump(tester, repository);
      repository.hold();
      await _open(tester, 'Conduit divin');
      await _tapUse(tester);
      repository
        ..current = wizardDetail().copyWith(classFeatures: [after(1)])
        ..release();
      await _reread(tester);
      repository.current = wizardDetail().copyWith(classFeatures: [after(2)]);
      await _reread(tester);

      await _open(tester, 'Conduit divin');
      await _tapUse(tester);
      expect(repository.uses.map((use) => (use.id, use.remaining)), [
        (10, 0),
        (11, 1),
      ]);
    });

    CharacterDetail levelledUp({int? remaining}) => wizardDetail().copyWith(
      classFeatures: [
        CharacterClassFeature(
          id: 11,
          name: 'Conduit divin',
          level: 2,
          usesMax: 2,
          usesRemaining: remaining,
          restType: 'repos_court',
          lowerTiers: const [(id: 10, usesMax: 1)],
        ),
        _rage,
      ],
    );

    /// Rechargé ailleurs : la dépense locale du palier masqué ne compte plus.
    Future<void> expectForgotten(
      WidgetTester tester,
      _Repository repository,
    ) async {
      repository.current = levelledUp(remaining: 2);
      await _reread(tester);
      await _open(tester, 'Conduit divin');
      await _tapUse(tester);
      expect(
        (repository.uses.last.id, repository.uses.last.remaining),
        (11, 1),
      );
    }

    for (final (outcome, shown) in [
      ('confirmée', '1 / 2'),
      ('mise en file', '1 / 2'),
      ('refusée', '2 / 2'),
    ]) {
      testWidgets('palier suivant arrivé pendant une écriture ensuite '
          '$outcome : $shown, puis la dépense est oubliée', (tester) async {
        final repository = _Repository(
          wizardDetail().copyWith(classFeatures: const [before, _rage]),
        )..writeGate = Completer();
        await _pump(tester, repository);
        await _open(tester, 'Conduit divin');
        await _tapUse(tester);
        repository.current = levelledUp();
        await _reread(tester);

        switch (outcome) {
          case 'confirmée':
            repository.current = levelledUp(remaining: 1);
          case 'mise en file':
            repository.outcome = WriteOutcome.queued;
          default:
            repository.error = const CharacterFailure('Refusé.');
        }
        repository.writeGate!.complete();
        await tester.pumpAndSettle();
        await _open(tester, 'Conduit divin');
        expect(find.textContaining(shown), findsOneWidget);
        Navigator.of(tester.element(find.byType(SheetWindow))).pop();

        repository.error = null;
        await expectForgotten(tester, repository);
      });
    }

    for (final outcome in [WriteOutcome.synced, WriteOutcome.queued]) {
      testWidgets('palier suivant arrivé pendant l’écriture d’une autre '
          'aptitude (${outcome.name}) : la dépense est oubliée ensuite', (
        tester,
      ) async {
        final repository = _Repository(
          wizardDetail().copyWith(classFeatures: const [before, _rage]),
        );
        await _pump(tester, repository);
        repository.hold();
        await _open(tester, 'Conduit divin');
        await _tapUse(tester);
        repository
          ..writeGate = Completer()
          ..outcome = outcome;
        await _open(tester, 'Rage');
        await _tapUse(tester);
        repository
          ..current = levelledUp(remaining: 1)
          ..release();
        await _reread(tester);
        repository.writeGate!.complete();
        await tester.pumpAndSettle();

        await expectForgotten(tester, repository);
      });
    }

    testWidgets(
      'palier suivant arrivé pendant une écriture qui finit en file : '
      'la dépense compte toujours',
      (tester) async {
        final repository =
            _Repository(wizardDetail().copyWith(classFeatures: const [before]))
              ..writeGate = Completer()
              ..outcome = WriteOutcome.queued;
        await _pump(tester, repository);
        await _open(tester, 'Conduit divin');
        await _tapUse(tester);
        const after = CharacterClassFeature(
          id: 11,
          name: 'Conduit divin',
          level: 2,
          usesMax: 2,
          restType: 'repos_court',
          lowerTiers: [(id: 10, usesMax: 1)],
        );
        repository.current = wizardDetail().copyWith(
          classFeatures: const [after],
        );
        await _reread(tester);
        // Réseau perdu : l'écriture part en file, le serveur ne sait rien.
        repository.writeGate!.complete();
        await tester.pumpAndSettle();
        repository.current = wizardDetail().copyWith(
          classFeatures: const [after],
        );

        await _open(tester, 'Conduit divin');
        expect(find.textContaining('1 / 2'), findsOneWidget);
        await _tapUse(tester);
        expect(repository.uses.map((use) => (use.id, use.remaining)), [
          (10, 0),
          (11, 0),
        ]);
      },
    );

    testWidgets(
      'devenue illimitée : rien à écrire, l’utilisation est confirmée',
      (tester) async {
        final repository = await useAfterLevelUp(
          tester,
          const CharacterClassFeature(
            id: 10,
            name: 'Conduit divin',
            level: 2,
            isUnlimited: true,
          ),
        );
        expect(repository.uses, isEmpty);
        expect(find.text('Conduit divin utilisée.'), findsOneWidget);
      },
    );
  });
}
