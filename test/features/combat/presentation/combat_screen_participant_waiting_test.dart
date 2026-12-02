// Écran Combat : mise en attente / remise active d'un participant
// (`set_participant_waiting`, V2). Spec : `docs/combat-groupe.md` (V2) et
// ticket Project #7 « Combat V2 : mise en attente et retrait ».

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/combat/domain/combat_enums.dart';

import '../../../support/combat_fixtures.dart';
import 'combat_test_harness.dart';

void main() {
  setUpAll(loadCombatFonts);

  Future<void> openRowMenu(WidgetTester tester, String participantId) async {
    await tester.tap(find.byKey(Key('combatRowMenu-$participantId')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'mise en attente d\'un actif : appel réseau correct, le menu propose '
    'ensuite « Remettre actif »',
    (tester) async {
      final h = CombatHarness();
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(),
        participants: combatRoster(),
      );
      h.repo.writeGate = Completer<void>();
      await h.pumpScreen(tester);

      await openRowMenu(tester, 'gob1');
      expect(find.text('Mettre en attente'), findsOneWidget);
      expect(
        find.text('Outil de table, pas une règle du Manuel des Joueurs.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Mettre en attente'));
      await tester.pump();

      expect(h.repo.calls, ['waiting:gob1:true']);

      // Le serveur confirme la mise en attente.
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(),
        participants: [
          for (final p in combatRoster())
            if (p.id == 'gob1')
              p.copyWith(status: ParticipantStatus.waiting)
            else
              p,
        ],
      );
      h.repo.writeGate!.complete();
      await tester.pumpAndSettle();

      expect(h.repo.calls, ['waiting:gob1:true']);
      expect(find.text('En attente'), findsOneWidget);

      await openRowMenu(tester, 'gob1');
      expect(find.text('Remettre actif'), findsOneWidget);
      expect(find.text('Mettre en attente'), findsNothing);
    },
  );

  testWidgets('remise active : appel réseau avec waiting=false', (
    tester,
  ) async {
    final h = CombatHarness();
    h.repo.snapshot = fakeSnapshot(
      combat: fakeCombat(),
      participants: [
        for (final p in combatRoster())
          if (p.id == 'gob1')
            p.copyWith(status: ParticipantStatus.waiting)
          else
            p,
      ],
    );
    await h.pumpScreen(tester);

    await openRowMenu(tester, 'gob1');
    await tester.tap(find.text('Remettre actif'));
    await tester.pumpAndSettle();

    expect(h.repo.calls, ['waiting:gob1:false']);
  });

  testWidgets('absente pour un participant retiré (aucun menu du tout)', (
    tester,
  ) async {
    final h = CombatHarness();
    h.repo.snapshot = fakeSnapshot(
      combat: fakeCombat(),
      participants: [
        ...combatRoster(),
        fakeParticipant(
          'gone',
          name: 'Parti',
          initiative: 3,
          sortOrder: 9,
          kind: ParticipantKind.npc,
          status: ParticipantStatus.removed,
        ),
      ],
    );
    await h.pumpScreen(tester);
    final removedHeader = find.text('Retirés (1)', skipOffstage: false);
    await tester.ensureVisible(removedHeader);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('combatRemovedToggle')));
    await tester.pumpAndSettle();

    expect(find.text('Parti'), findsOneWidget);
    expect(find.byKey(const Key('combatRowMenu-gone')), findsNothing);
  });

  testWidgets(
    'mise en attente du participant courant : le surlignage disparaît '
    'après refetch (current_participant_id -> null)',
    (tester) async {
      final h = CombatHarness();
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(currentParticipantId: 'gob1'),
        participants: combatRoster(),
      );
      h.repo.writeGate = Completer<void>();
      await h.pumpScreen(tester);

      expect(find.text('Tour en cours'), findsOneWidget);

      await openRowMenu(tester, 'gob1');
      await tester.tap(find.text('Mettre en attente'));
      await tester.pump();
      expect(h.repo.calls, ['waiting:gob1:true']);

      // Plus aucun participant actif : le serveur avance le tour à `null`
      // dans le même appel.
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(),
        participants: [
          for (final p in combatRoster())
            if (p.id == 'gob1')
              p.copyWith(status: ParticipantStatus.waiting)
            else
              p,
        ],
      );
      h.repo.writeGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('Tour en cours'), findsNothing);
    },
  );

  testWidgets('hors ligne : le menu de ligne (donc la bascule) est désactivé', (
    tester,
  ) async {
    final h = CombatHarness();
    h.repo.snapshot = fakeSnapshot(
      combat: fakeCombat(),
      participants: combatRoster(),
    );
    h.connectivity.connected = false;
    await h.pumpScreen(tester, settle: false);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    final rowKebab = tester.widget<IconButton>(
      find.byKey(const Key('combatRowMenu-gob1')),
    );
    expect(rowKebab.onPressed, isNull);
    expect(h.repo.calls, isEmpty);
  });
}
