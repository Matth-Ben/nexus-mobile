// Lancer un sort depuis la carte « SORTS PRÊTS » de l'onglet « Personnage »
// (bouton doré, ticket Project #7 #420), sur l'écran réel : mêmes écritures,
// même verrou, même message d'annulation et même comportement hors ligne que
// l'onglet « Sorts ». Dépôt en mémoire qui journalise les écritures absolues.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/sheet_control_surface.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_personnage_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spell_slots_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/fake_slot_repository.dart';
import '../../../support/sheet_button_finders.dart';
import '../../../support/spell_row_finders.dart';

const _offlineMessage =
    'Hors ligne : sera synchronisé dès que la connexion revient.';

/// Une pause de plus que celle des boutons dorés après un appui.
const _afterPause = Duration(milliseconds: 700);

/// Retient l'écriture d'un lancer jusqu'à [release].
class _SlowRepository extends FakeSlotRepository {
  _SlowRepository(super.current);

  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) async {
    await _gate.future;
    return super.castSpell(
      characterId: characterId,
      slotLevel: slotLevel,
      slotsUsed: slotsUsed,
      isPactSlot: isPactSlot,
    );
  }
}

/// Écriture d'un lancer qui dure [delay], réussie ou non.
class _DelayedRepository extends FakeSlotRepository {
  _DelayedRepository(super.current, this.delay);

  final Duration delay;
  int attempts = 0;

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) async {
    attempts++;
    await Future<void>.delayed(delay);
    return super.castSpell(
      characterId: characterId,
      slotLevel: slotLevel,
      slotsUsed: slotsUsed,
      isPactSlot: isPactSlot,
    );
  }
}

/// Retient le repos jusqu'à [release].
class _SlowRestRepository extends FakeSlotRepository {
  _SlowRestRepository(super.current);

  final _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  }) async {
    await _gate.future;
    return super.applyRest(
      characterId: characterId,
      type: type,
      className: className,
    );
  }
}

/// Une fois [holdReads] posé, la fiche n'est plus jamais relue.
class _StaleRepository extends FakeSlotRepository {
  _StaleRepository(super.current);

  bool holdReads = false;

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) => holdReads
      ? Completer<CharacterDetail>().future
      : super.fetchCharacterDetail(characterId);
}

/// Retient aussi les lancers gratuits d'un sort inné.
class _InnateRepository extends FakeSlotRepository {
  _InnateRepository(super.current);

  final innateWrites = <({int spellId, int spent})>[];

  @override
  Future<WriteOutcome> setInnateSpellUsesSpent({
    required String characterId,
    required int spellId,
    required int usesSpent,
  }) async {
    final failure = error;
    if (failure != null) throw failure;
    innateWrites.add((spellId: spellId, spent: usesSpent));
    current = current.copyWith(
      spells: [
        for (final spell in current.spells)
          spell.id == spellId
              ? spell.copyWithInnateUsesSpent(usesSpent)
              : spell,
      ],
    );
    return outcome;
  }
}

/// Sort du Legs fiélon 2024, lançable gratuitement une fois par repos long ou
/// avec un emplacement.
const _ray = CharacterSpellEntry(
  id: 90,
  name: 'Rayon empoisonné',
  level: 3,
  school: '',
  status: SpellStatus.innate,
  hasInnateRoute: true,
  racialInnate: RacialInnateSpellTraits(
    castableWithSlot: true,
    fromLineage: true,
    abilityRule: 'int|wis|cha',
    spellcasting: InnateSpellcasting(
      abilityKey: 'cha',
      attackBonus: 5,
      saveDc: 13,
    ),
  ),
);

Finder _button(String name) => inSpellRow(name, find.byType(SheetRoundButton));
final _window = find.byType(SheetWindow);

/// Laisse passer [milliseconds] image par image : une écriture qui finit entre
/// deux appuis doit redessiner la page à ce moment-là.
Future<void> _elapse(WidgetTester tester, int milliseconds) async {
  for (var elapsed = 0; elapsed < milliseconds; elapsed += 10) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

int _remaining(WidgetTester tester, int level) => tester
    .widgetList<SpellSlotLevel>(find.byType(SpellSlotLevel))
    .singleWhere((row) => row.slot.level == level)
    .slot
    .remaining;

Future<T> _pump<T extends FakeSlotRepository>(
  WidgetTester tester,
  T repository,
) async {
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
  return repository;
}

CharacterDetailClassRow _class(int id, String name, {bool isPrimary = true}) =>
    CharacterDetailClassRow(
      classId: id,
      hitDie: 8,
      className: name,
      level: 3,
      isPrimary: isPrimary,
      savingThrowProficiencies: const [],
    );

/// Magicien 3, Occultiste 3 : deux emplacements de niveau 2 dans chaque réserve.
CharacterDetail _wizardWarlock() => wizardDetail().copyWith(
  classes: [_class(1, 'Magicien'), _class(2, 'Occultiste', isPrimary: false)],
  spells: const [
    CharacterSpellEntry(
      id: 5,
      name: 'Flou',
      level: 2,
      school: '',
      status: SpellStatus.prepared,
      sourceClassIds: {1},
    ),
  ],
  spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
  pactSpellSlot: const CharacterSpellSlot(
    level: 2,
    total: 2,
    used: 0,
    isPact: true,
  ),
);

/// Guerrier Tieffelin 2024 : le legs, sans aucun emplacement.
CharacterDetail _tieflingFighter() => wizardDetail().copyWith(
  raceId: 9,
  edition: '2024',
  classes: [_class(3, 'Guerrier')],
  spells: const [_ray],
  spellSlots: const [],
);

/// Magicien niveau 5 avec en plus un sort de niveau 1, lançable à trois niveaux.
CharacterDetail _wizardWithChoice() {
  final detail = wizardDetail();
  return detail.copyWith(spells: [...detail.spells, frostRay]);
}

void main() {
  testWidgets('un emplacement dépensé, les points suivent, ANNULER le rend', (
    tester,
  ) async {
    final repository = await _pump(tester, FakeSlotRepository(wizardDetail()));
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();

    expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
    expect(_remaining(tester, 3), 1);
    // Toujours sur l'onglet « Personnage ».
    expect(find.byType(CharacterPersonnageTabBody), findsOneWidget);
    expect(_window, findsNothing);

    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();
    expect(repository.writes.last, (level: 3, used: 0, isPact: false));
    expect(_remaining(tester, 3), 2);
  });

  testWidgets(
    'plusieurs niveaux possibles : l’emplacement choisi est dépensé',
    (tester) async {
      final repository = await _pump(
        tester,
        FakeSlotRepository(_wizardWithChoice()),
      );
      await tester.tap(_button('Rayon de givre'));
      await tester.pumpAndSettle();
      expect(repository.writes, isEmpty);

      await tester.pump(_afterPause);
      await tester.tap(
        find.descendant(of: _window, matching: find.textContaining('Niveau 2')),
      );
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();
      expect(repository.writes, [(level: 2, used: 1, isPact: false)]);
      expect(find.text('Emplacement de niveau 2 utilisé'), findsOneWidget);

      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();
      expect(repository.writes.last, (level: 2, used: 0, isPact: false));
      expect(
        [
          for (final l in [1, 2, 3]) _remaining(tester, l),
        ],
        [4, 3, 2],
      );
    },
  );

  for (final (choice, isPact, message) in [
    ('Niveau 2', false, 'Emplacement de niveau 2 utilisé'),
    ('Niveau 2 (pacte)', true, 'Emplacement de pacte utilisé'),
  ]) {
    testWidgets('multiclassé, même niveau dans les deux réserves : « $choice » '
        'dépense et ANNULER rend la bonne', (tester) async {
      final repository = await _pump(
        tester,
        FakeSlotRepository(_wizardWarlock()),
      );
      int remaining({required bool pact}) => tester
          .widgetList<SpellSlotLevel>(find.byType(SpellSlotLevel))
          .singleWhere((row) => row.slot.isPact == pact)
          .slot
          .remaining;

      await tester.tap(_button('Flou'));
      await tester.pumpAndSettle();
      await tester.pump(_afterPause);
      await tester.tap(
        find.descendant(of: _window, matching: find.text(choice)),
      );
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();
      expect(repository.writes, [(level: 2, used: 1, isPact: isPact)]);
      expect(find.text(message), findsOneWidget);
      expect(remaining(pact: isPact), 1);
      expect(remaining(pact: !isPact), 2);

      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();
      expect(repository.writes, hasLength(2));
      expect(repository.writes.last, (level: 2, used: 0, isPact: isPact));
      expect(remaining(pact: isPact), 2);
    });
  }

  testWidgets('magie de pacte : écriture dans la réserve de pacte', (
    tester,
  ) async {
    final repository = await _pump(tester, FakeSlotRepository(warlockDetail()));
    await tester.tap(_button('Rayon de givre'));
    await tester.pumpAndSettle();
    expect(repository.writes, [(level: 2, used: 1, isPact: true)]);
    expect(_remaining(tester, 2), 1);

    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();
    expect(repository.writes.last, (level: 2, used: 0, isPact: true));
    expect(_remaining(tester, 2), 2);
  });

  testWidgets('hors ligne : mis en file, message, annulation possible', (
    tester,
  ) async {
    final repository = FakeSlotRepository(wizardDetail())
      ..outcome = WriteOutcome.queued;
    await _pump(tester, repository);
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();

    expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
    expect(_remaining(tester, 3), 1);
    expect(find.textContaining(_offlineMessage), findsOneWidget);

    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();
    expect(repository.writes.last, (level: 3, used: 0, isPact: false));
    expect(_remaining(tester, 3), 2);
  });

  testWidgets('échec de l’écriture : l’emplacement revient', (tester) async {
    final repository = FakeSlotRepository(wizardDetail())
      ..error = const CharacterFailure('Refusé.');
    await _pump(tester, repository);
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();

    expect(_remaining(tester, 3), 2);
    expect(find.text('ANNULER'), findsNothing);
    expect(find.text('Refusé.'), findsOneWidget);
  });

  for (final outcome in WriteOutcome.values) {
    for (final gap in [0, 16, 60, 250, 500]) {
      testWidgets('double appui à $gap ms (${outcome.name}) : un seul '
          'emplacement', (tester) async {
        final repository = FakeSlotRepository(wizardDetail())
          ..outcome = outcome;
        await _pump(tester, repository);
        final center = tester.getCenter(_button('Boule de feu'));
        await tester.tapAt(center);
        if (gap > 0) await tester.pump(Duration(milliseconds: gap));
        await tester.tapAt(center);
        await tester.pumpAndSettle();

        expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
        expect(_remaining(tester, 3), 1);
      });
    }
  }

  for (final delay in [500, 700, 1500]) {
    for (final error in [null, const CharacterFailure('Refusé.')]) {
      testWidgets('écriture de $delay ms, '
          '${error == null ? 'réussie' : 'échouée'} : un appui juste après sa '
          'fin est ignoré, un appui posé ensuite lance', (tester) async {
        for (final afterEnd in [20, 120, 400]) {
          final reason = '$afterEnd ms après la fin';
          final repository = _DelayedRepository(
            wizardDetail(),
            Duration(milliseconds: delay),
          )..error = error;
          await _pump(tester, repository);
          final center = tester.getCenter(_button('Boule de feu'));
          await tester.tapAt(center);
          await _elapse(tester, delay + afterEnd);
          await tester.tapAt(center);
          await tester.pumpAndSettle();
          await tester.pump(Duration(milliseconds: delay));
          expect(repository.attempts, 1, reason: reason);
          expect(_remaining(tester, 3), error == null ? 1 : 2, reason: reason);

          await _elapse(tester, _afterPause.inMilliseconds);
          await tester.tapAt(center);
          await _elapse(tester, delay + 20);
          expect(repository.attempts, 2, reason: reason);
          expect(_remaining(tester, 3), error == null ? 0 : 2, reason: reason);
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  }

  for (final outcome in [WriteOutcome.synced, WriteOutcome.queued]) {
    for (final step in [150, 250, 350, 550]) {
      testWidgets('rafale de 6 appuis à $step ms (${outcome.name}) : un seul '
          'emplacement ; un appui posé ensuite en dépense un autre', (
        tester,
      ) async {
        final repository = FakeSlotRepository(wizardDetail())
          ..outcome = outcome;
        await _pump(tester, repository);
        final center = tester.getCenter(_button('Boule de feu'));
        for (var i = 0; i < 6; i++) {
          await tester.tapAt(center);
          await _elapse(tester, step);
        }
        expect(repository.writes, [(level: 3, used: 1, isPact: false)]);

        await _elapse(tester, _afterPause.inMilliseconds);
        await tester.tapAt(center);
        await tester.pumpAndSettle();
        expect(repository.writes, [
          (level: 3, used: 1, isPact: false),
          (level: 3, used: 2, isPact: false),
        ]);
      });
    }
  }

  testWidgets('rafale sur le dernier emplacement : « Infos » ne s’ouvre pas', (
    tester,
  ) async {
    final repository = await _pump(
      tester,
      FakeSlotRepository(wizardDetail(level3Used: 1)),
    );
    final center = tester.getCenter(_button('Boule de feu'));
    for (var i = 0; i < 6; i++) {
      await tester.tapAt(center);
      await _elapse(tester, 150);
    }
    expect(repository.writes, [(level: 3, used: 2, isPact: false)]);
    expect(_window, findsNothing);
  });

  testWidgets('double appui sur le dernier emplacement : ni second lancer, ni '
      '« Infos »', (tester) async {
    final repository = await _pump(
      tester,
      FakeSlotRepository(wizardDetail(level3Used: 1)),
    );
    final center = tester.getCenter(_button('Boule de feu'));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(repository.writes, [(level: 3, used: 2, isPact: false)]);
    expect(_window, findsNothing);

    // La pause finie, le bouton grisé laisse la ligne ouvrir « Infos ».
    await tester.pump(_afterPause);
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(repository.writes, hasLength(1));
    expect(_window, findsOneWidget);
  });

  testWidgets('deux lancers séparés : deux emplacements', (tester) async {
    final repository = await _pump(tester, FakeSlotRepository(wizardDetail()));
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();
    await tester.pump(_afterPause);
    await tester.tap(_button('Contresort'));
    await tester.pumpAndSettle();
    expect(repository.writes, [
      (level: 3, used: 1, isPact: false),
      (level: 3, used: 2, isPact: false),
    ]);
  });

  testWidgets('écriture lente : tous les boutons grisés et inertes jusqu’à la '
      'réponse', (tester) async {
    final repository = await _pump(tester, _SlowRepository(wizardDetail()));
    double opacity(String name) => tester
        .widget<Opacity>(
          find
              .descendant(of: _button(name), matching: find.byType(Opacity))
              .first,
        )
        .opacity;

    await tester.tap(_button('Boule de feu'));
    await tester.pump();
    // Bien après la pause qui suit un appui.
    await tester.pump(const Duration(seconds: 2));
    for (final name in ['Boule de feu', 'Contresort']) {
      expect(opacity(name), SheetControlSurface.disabledOpacity);
      await tester.tap(_button(name));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_window, findsNothing, reason: name);
    }

    repository.release();
    await tester.pumpAndSettle();
    expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
    expect(opacity('Contresort'), 1);
  });

  testWidgets('fiche pas encore relue : le second lancer part du premier', (
    tester,
  ) async {
    final repository = await _pump(tester, _StaleRepository(wizardDetail()));
    repository.holdReads = true;
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();
    expect(_remaining(tester, 3), 1);
    await tester.pump(_afterPause);
    await tester.tap(_button('Contresort'));
    await tester.pumpAndSettle();
    expect(repository.writes, [
      (level: 3, used: 1, isPact: false),
      (level: 3, used: 2, isPact: false),
    ]);
  });

  testWidgets('repos en cours d’écriture : boutons dorés et « Repos » inertes '
      'jusqu’à la réponse', (tester) async {
    final repository = await _pump(tester, _SlowRestRepository(wizardDetail()));
    await tester.tap(find.text('Repos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('APPLIQUER'));
    await tester.pumpAndSettle();
    expect(_window, findsNothing);
    // La pause qui suit une fenêtre refermée ne doit pas masquer le verrou.
    await tester.pump(_afterPause);

    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Repos'));
    await tester.pumpAndSettle();
    expect(_window, findsNothing);
    expect(repository.writes, isEmpty);

    repository.release();
    await tester.pumpAndSettle();
    expect(repository.restCount, 1);
    // La fin d'une écriture relance la pause.
    await tester.pump(_afterPause);
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();
    expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
  });

  testWidgets('plus d’emplacement : aucune écriture, « Infos » s’ouvre', (
    tester,
  ) async {
    final repository = await _pump(
      tester,
      FakeSlotRepository(wizardDetail(level3Used: 2)),
    );
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();
    expect(repository.writes, isEmpty);
    expect(_window, findsOneWidget);
  });

  for (final outcome in [WriteOutcome.synced, WriteOutcome.queued]) {
    testWidgets(
      'legs (${outcome.name}) : lancer gratuit choisi dans « Infos », '
      'puis l’emplacement directement',
      (tester) async {
        final detail = wizardDetail().copyWith(raceId: 9, edition: '2024');
        final repository = _InnateRepository(
          detail.copyWith(spells: [...detail.spells, _ray]),
        )..outcome = outcome;
        await _pump(tester, repository);

        await tester.tap(_button(_ray.name));
        await tester.pumpAndSettle();
        expect(_window, findsOneWidget);
        expect(repository.writes, isEmpty);
        expect(repository.innateWrites, isEmpty);

        await tester.pump(_afterPause);
        await tester.tap(secondarySheetButton('LANCER (SORT INNÉ)'));
        await tester.pumpAndSettle();
        await tester.tap(primarySheetButton('LANCER').last);
        await tester.pumpAndSettle();
        expect(repository.innateWrites, [(spellId: 90, spent: 1)]);
        expect(repository.writes, isEmpty);
        expect(_window, findsNothing);
        expect(_remaining(tester, 3), 2);
        expect(inSpellRow(_ray.name, find.text('Épuisé')), findsOneWidget);

        await tester.pump(_afterPause);
        await tester.tap(_button(_ray.name));
        await tester.pumpAndSettle();
        expect(_window, findsNothing);
        expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
        expect(repository.innateWrites, hasLength(1));
        expect(_remaining(tester, 3), 1);
      },
    );
  }

  group('legs sans aucun emplacement (guerrier)', () {
    testWidgets('confirmation, un seul usage dépensé, puis grisé', (
      tester,
    ) async {
      final repository = await _pump(
        tester,
        _InnateRepository(_tieflingFighter()),
      );
      await tester.tap(_button(_ray.name));
      await tester.pumpAndSettle();
      await tester.pump(_afterPause);
      await tester.tap(secondarySheetButton());
      await tester.pumpAndSettle();
      expect(repository.innateWrites, isEmpty);

      await tester.pump(_afterPause);
      await tester.tap(_button(_ray.name));
      await tester.pumpAndSettle();
      await tester.pump(_afterPause);
      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();
      expect(repository.innateWrites, [(spellId: 90, spent: 1)]);
      expect(inSpellRow(_ray.name, find.text('Épuisé')), findsOneWidget);

      await tester.pump(_afterPause);
      await tester.tap(_button(_ray.name));
      await tester.pumpAndSettle();
      // La ligne répond : « Infos » dit pourquoi, sans rien dépenser.
      expect(_window, findsOneWidget);
      expect(repository.innateWrites, hasLength(1));
      expect(repository.writes, isEmpty);
    });

    testWidgets('échec de l’écriture : l’usage revient', (tester) async {
      final repository = _InnateRepository(_tieflingFighter())
        ..error = const CharacterFailure('Refusé.');
      await _pump(tester, repository);
      await tester.tap(_button(_ray.name));
      await tester.pumpAndSettle();
      await tester.pump(_afterPause);
      await tester.tap(primarySheetButton());
      await tester.pumpAndSettle();
      expect(find.text('Refusé.'), findsOneWidget);
      expect(inSpellRow(_ray.name, find.text('Épuisé')), findsNothing);
    });
  });

  testWidgets('changer d’onglet pendant la pause : rien ne casse, le bouton '
      'répond au retour', (tester) async {
    final repository = await _pump(tester, FakeSlotRepository(wizardDetail()));
    await tester.tap(_button('Boule de feu'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('SAC'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CharacterPersonnageTabBody), findsNothing);
    await tester.pump(_afterPause);

    await tester.tap(find.text('PERSO'));
    await tester.pumpAndSettle();
    await tester.tap(_button('Boule de feu'));
    await tester.pumpAndSettle();
    expect(repository.writes, [
      (level: 3, used: 1, isPact: false),
      (level: 3, used: 2, isPact: false),
    ]);
  });

  testWidgets('« Infos » ouvert par la ligne lance aussi le sort', (
    tester,
  ) async {
    final repository = await _pump(tester, FakeSlotRepository(wizardDetail()));
    await tester.tap(find.text('Boule de feu'));
    await tester.pumpAndSettle();
    expect(repository.writes, isEmpty);
    await tester.pump(_afterPause);
    await tester.tap(primarySheetButton('LANCER'));
    await tester.pumpAndSettle();
    expect(repository.writes, [(level: 3, used: 1, isPact: false)]);
  });
}
