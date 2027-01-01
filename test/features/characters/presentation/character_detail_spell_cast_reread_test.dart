// Lancer un sort depuis une fenêtre restée ouverte pendant que la fiche est
// relue (ticket Project #7 #420) : l'écriture, absolue, part de la fiche au
// moment du lancer, pas de celle affichée à l'ouverture de la fenêtre. Sinon le
// second lancer réécrit la valeur du premier et ne coûte rien.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_detail_provider.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/fake_slot_repository.dart';
import '../../../support/sheet_button_finders.dart';
import '../../../support/spell_row_finders.dart';

/// Un peu plus que la pause de la carte « Sorts prêts ».
const _afterPause = Duration(milliseconds: 700);

final _window = find.byType(SheetWindow);

/// Sort du Legs fiélon 2024 : un lancer gratuit par repos long, et tout
/// emplacement de son niveau.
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

/// Retient la relecture de la fiche entre [hold] et [release], et note les
/// écritures qui ne touchent pas un emplacement.
class _Repository extends FakeSlotRepository {
  _Repository(super.current);

  final innateWrites = <({int spellId, int spent})>[];
  final preparedWrites = <({int spellId, bool prepared})>[];
  Completer<void>? _gate;

  @override
  Future<WriteOutcome> setInnateSpellUsesSpent({
    required String characterId,
    required int spellId,
    required int usesSpent,
  }) async {
    innateWrites.add((spellId: spellId, spent: usesSpent));
    return outcome;
  }

  @override
  Future<WriteOutcome> setSpellPrepared({
    required String characterId,
    required int spellId,
    required bool prepared,
  }) async {
    preparedWrites.add((spellId: spellId, prepared: prepared));
    return outcome;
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
}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository, {
  required String tab,
}) async {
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
  await tester.tap(find.text(tab));
  await tester.pumpAndSettle();
}

/// Relit la fiche : file vidée au retour du réseau, ou changement fait ailleurs.
void _reread(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(CharacterDetailScreen)),
).invalidate(characterDetailProvider('1'));

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(_afterPause);
}

/// Ouvre « Infos » par la ligne du sort.
Future<void> _openInfo(WidgetTester tester, String spell) async {
  await tester.tap(find.text(spell));
  await _settle(tester);
  expect(_window, findsOneWidget);
}

/// Déclenche le lancer : bouton doré sur « Perso », « Infos » sur « Sorts ».
Future<void> _startCast(WidgetTester tester, String tab, String spell) async {
  if (tab == 'PERSO') {
    await tester.tap(inSpellRow(spell, find.byType(SheetRoundButton)));
  } else {
    await _openInfo(tester, spell);
    await tester.tap(primarySheetButton('LANCER'));
  }
  await _settle(tester);
}

void main() {
  for (final tab in ['PERSO', 'SORTS']) {
    for (final online in [true, false]) {
      group('onglet $tab, ${online ? 'en ligne' : 'hors ligne'} : la fiche est '
          'relue pendant qu’une fenêtre est ouverte', () {
        late _Repository repository;

        /// Premier lancer, puis [open], puis la relecture qui le confirme.
        Future<void> castThenReread(
          WidgetTester tester,
          Future<void> Function() open,
        ) async {
          final detail = wizardDetail();
          repository = _Repository(
            detail.copyWith(spells: [...detail.spells, frostRay]),
          )..outcome = online ? WriteOutcome.synced : WriteOutcome.queued;
          await _pump(tester, repository, tab: tab);
          if (online) repository.hold();
          await _startCast(tester, tab, 'Boule de feu');
          expect(repository.writes, [(level: 3, used: 1, isPact: false)]);

          await open();
          if (online) {
            repository.release();
          } else {
            _reread(tester);
          }
          await _settle(tester);
          expect(_window, findsOneWidget);
          expect(repository.writes, hasLength(1));
        }

        testWidgets('fenêtre de choix : le second lancer dépense un second '
            'emplacement', (tester) async {
          await castThenReread(
            tester,
            () => _startCast(tester, tab, 'Rayon de givre'),
          );
          await tester.tap(
            find.descendant(
              of: _window,
              matching: find.textContaining('Niveau 3'),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(primarySheetButton('LANCER'));
          await tester.pumpAndSettle();
          expect(repository.writes, [
            (level: 3, used: 1, isPact: false),
            (level: 3, used: 2, isPact: false),
          ]);
        });

        testWidgets('« Infos » : le second lancer dépense un second '
            'emplacement', (tester) async {
          await castThenReread(tester, () => _openInfo(tester, 'Contresort'));
          await tester.tap(primarySheetButton('LANCER'));
          await tester.pumpAndSettle();
          expect(repository.writes, [
            (level: 3, used: 1, isPact: false),
            (level: 3, used: 2, isPact: false),
          ]);
        });
      });
    }

    group('onglet $tab : la fiche a changé ailleurs pendant que la fenêtre est '
        'ouverte', () {
      /// Ouvre « Infos » de [spell], puis livre [changed].
      Future<_Repository> openThenChange(
        WidgetTester tester, {
        required CharacterDetail detail,
        required String spell,
        required CharacterDetail changed,
      }) async {
        final repository = _Repository(detail);
        await _pump(tester, repository, tab: tab);
        await _openInfo(tester, spell);
        repository.current = changed;
        _reread(tester);
        await _settle(tester);
        return repository;
      }

      testWidgets(
        'dernier emplacement dépensé : rien n’est écrit, le joueur est '
        'prévenu',
        (tester) async {
          final repository = await openThenChange(
            tester,
            detail: wizardDetail(level3Used: 1),
            spell: 'Contresort',
            changed: wizardDetail(level3Used: 2),
          );
          await tester.tap(primarySheetButton('LANCER'));
          await tester.pumpAndSettle();
          expect(repository.writes, isEmpty);
          expect(
            find.text("Plus d'emplacement de niveau 3 disponible."),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'magie de pacte : part de la réserve relue, et s’arrête quand '
        'elle est vide',
        (tester) async {
          CharacterDetail warlock(int used) => warlockDetail().copyWith(
            pactSpellSlot: CharacterSpellSlot(
              level: 2,
              total: 2,
              used: used,
              isPact: true,
            ),
          );
          for (final (used, writes) in [
            (1, [(level: 2, used: 2, isPact: true)]),
            (2, <SlotWrite>[]),
          ]) {
            final repository = await openThenChange(
              tester,
              detail: warlock(0),
              spell: 'Rayon de givre',
              changed: warlock(used),
            );
            await tester.tap(primarySheetButton('LANCER'));
            await tester.pumpAndSettle();
            expect(repository.writes, writes, reason: '$used déjà dépensés');
            expect(
              find.text("Plus d'emplacement de pacte disponible."),
              writes.isEmpty ? findsOneWidget : findsNothing,
              reason: '$used déjà dépensés',
            );
            await tester.pumpWidget(const SizedBox());
          }
        },
      );

      testWidgets('lancer gratuit d’un sort inné déjà dépensé : rien n’est '
          'écrit, le joueur est prévenu', (tester) async {
        CharacterDetail tiefling(int spent) => wizardDetail().copyWith(
          raceId: 9,
          edition: '2024',
          spells: [_ray.copyWithInnateUsesSpent(spent)],
        );
        final repository = await openThenChange(
          tester,
          detail: tiefling(0),
          spell: _ray.name,
          changed: tiefling(1),
        );
        await tester.tap(secondarySheetButton('LANCER (SORT INNÉ)'));
        await _settle(tester);
        await tester.tap(primarySheetButton('LANCER').last);
        await tester.pumpAndSettle();
        expect(repository.innateWrites, isEmpty);
        expect(
          find.text('Déjà utilisé : disponible après un repos long.'),
          findsOneWidget,
        );
      });

      testWidgets('« Ne plus préparer » un sort déjà retiré : il le reste, '
          'jamais l’inverse', (tester) async {
        final repository = await openThenChange(
          tester,
          detail: wizardDetail().copyWith(spells: const [counterspell]),
          spell: 'Contresort',
          changed: wizardDetail().copyWith(
            spells: const [
              CharacterSpellEntry(
                id: 2,
                name: 'Contresort',
                level: 3,
                school: 'Abjuration',
                status: SpellStatus.known,
              ),
            ],
          ),
        );
        await tester.tap(find.text('Ne plus préparer'));
        await tester.pumpAndSettle();
        expect(repository.preparedWrites, [(spellId: 2, prepared: false)]);
      });
    });
  }

  testWidgets('ANNULER après une relecture : rend un emplacement sur la valeur '
      'relue', (tester) async {
    final repository = _Repository(wizardDetail());
    await _pump(tester, repository, tab: 'PERSO');
    await _startCast(tester, 'PERSO', 'Boule de feu');
    // Un second emplacement dépensé ailleurs.
    repository.current = wizardDetail(level3Used: 2);
    _reread(tester);
    await _settle(tester);
    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();
    expect(repository.writes, [
      (level: 3, used: 1, isPact: false),
      (level: 3, used: 1, isPact: false),
    ]);
  });

  testWidgets('« Préparer mes sorts » restée ouverte : deux lancers, deux '
      'emplacements, et un troisième n’écrit rien', (tester) async {
    final repository = _Repository(wizardDetail());
    await _pump(tester, repository, tab: 'PERSO');
    await tester.tap(find.text('Repos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHANGER MES SORTS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('APPLIQUER'));
    await _settle(tester);
    expect(find.text('PRÉPARER MES SORTS'), findsOneWidget);

    for (var cast = 0; cast < 3; cast++) {
      await tester.tap(find.byTooltip('Description de Contresort'));
      await _settle(tester);
      await tester.tap(primarySheetButton('LANCER'));
      await _settle(tester);
    }
    expect(repository.writes, [
      (level: 3, used: 1, isPact: false),
      (level: 3, used: 2, isPact: false),
    ]);
  });
}
