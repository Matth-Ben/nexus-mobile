// Écran Combat : bouton MJ « Tour suivant » (`advance_turn`, V2). Spec :
// `docs/combat-groupe.md` (V2) et ticket Project #7 « Combat V2 : tour
// suivant (advance_turn) et UI ».

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/combat/domain/combat_failure.dart';

import '../../../support/combat_fixtures.dart';
import 'combat_test_harness.dart';

void main() {
  setUpAll(loadCombatFonts);

  const nextTurnKey = Key('combatNextTurn');

  PrimaryButton nextTurnButton(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byKey(nextTurnKey));

  testWidgets(
    'tap unique : avance le tour, désactive le bouton puis met à jour '
    'le surlignage',
    (tester) async {
      final h = CombatHarness();
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(),
        participants: combatRoster(),
      );
      h.repo.writeGate = Completer<void>();
      await h.pumpScreen(tester);

      expect(find.text('Tour en cours'), findsNothing);
      expect(nextTurnButton(tester).onPressed, isNotNull);

      await tester.tap(find.byKey(nextTurnKey));
      await tester.pump();

      // Désactivé immédiatement, avant la réponse du serveur.
      expect(nextTurnButton(tester).isLoading, isTrue);
      expect(nextTurnButton(tester).onPressed, isNull);
      expect(h.repo.calls, ['advance:combat-1']);

      // Le serveur répondra avec Aria au tour suivant.
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(round: 1, currentParticipantId: 'aria'),
        participants: combatRoster(),
      );
      h.repo.writeGate!.complete();
      await tester.pumpAndSettle();

      expect(h.repo.calls, ['advance:combat-1']);
      expect(find.text('Tour en cours'), findsOneWidget);
      expect(nextTurnButton(tester).isLoading, isFalse);
      expect(nextTurnButton(tester).onPressed, isNotNull);
    },
  );

  testWidgets('tap pendant que le bouton est désactivé : aucun second appel', (
    tester,
  ) async {
    final h = CombatHarness();
    h.repo.snapshot = fakeSnapshot(
      combat: fakeCombat(),
      participants: combatRoster(),
    );
    h.repo.writeGate = Completer<void>();
    await h.pumpScreen(tester);

    await tester.tap(find.byKey(nextTurnKey));
    await tester.pump();
    expect(h.repo.calls, ['advance:combat-1']);

    // Second tap pendant l'appel en cours (bouton désactivé) : ignoré.
    await tester.tap(find.byKey(nextTurnKey), warnIfMissed: false);
    await tester.pump();
    expect(h.repo.calls, ['advance:combat-1']);

    h.repo.writeGate!.complete();
    await tester.pumpAndSettle();
    expect(h.repo.calls, ['advance:combat-1']);
  });

  testWidgets('échec réseau/serveur : snackbar et bouton réactivé', (
    tester,
  ) async {
    final h = CombatHarness();
    h.repo.snapshot = fakeSnapshot(
      combat: fakeCombat(),
      participants: combatRoster(),
    );
    h.repo.writeFailure = const CombatFailure(CombatFailureKind.notGroupOwner);
    await h.pumpScreen(tester);

    await tester.tap(find.byKey(nextTurnKey));
    await tester.pumpAndSettle();

    expect(find.text('Seul le MJ peut faire cela.'), findsOneWidget);
    expect(nextTurnButton(tester).isLoading, isFalse);
    expect(nextTurnButton(tester).onPressed, isNotNull);
  });

  testWidgets('absent pour un non-MJ', (tester) async {
    final h = CombatHarness(detail: fakeGroupDetail(asPlayer: true));
    h.repo.snapshot = fakeSnapshot(
      combat: fakeCombat(),
      participants: combatRoster(),
    );
    await h.pumpScreen(tester);
    expect(find.byKey(nextTurnKey), findsNothing);
  });

  testWidgets('absent hors combat actif', (tester) async {
    final h = CombatHarness();
    h.repo.snapshot = null;
    await h.pumpScreen(tester);
    expect(find.byKey(nextTurnKey), findsNothing);
  });

  testWidgets(
    'désactivé (avec indice) quand le MJ ne peut pas piloter (hors ligne)',
    (tester) async {
      final h = CombatHarness();
      h.repo.snapshot = fakeSnapshot(
        combat: fakeCombat(),
        participants: combatRoster(),
      );
      h.connectivity.connected = false;
      await h.pumpScreen(tester, settle: false);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      expect(nextTurnButton(tester).onPressed, isNull);
    },
  );
}
