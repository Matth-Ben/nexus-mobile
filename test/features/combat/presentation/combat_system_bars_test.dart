// Écran Combat bord à bord (ticket Project #7 #419) : chaque état s'arrête
// au-dessus de la barre de navigation, icônes lisibles.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/system_bars.dart';
import 'package:personnages/features/combat/domain/combat_enums.dart';
import 'package:personnages/features/combat/presentation/providers/combat_providers.dart';

import '../../../support/combat_fixtures.dart';
import '../../../support/grimoire_fixtures.dart';
import '../../../support/system_bar_checks.dart';
import 'combat_test_harness.dart';

const _phone = Size(390, 640);

/// Pour que l'état vide défile.
const _low = Size(390, 300);

/// Sous le style de la racine, comme `AppBootstrap`.
class _Harness extends CombatHarness {
  _Harness({bool asPlayer = false})
    : super(detail: fakeGroupDetail(asPlayer: asPlayer));

  @override
  Widget build({Widget? home}) => SystemBars.onLight(child: super.build());
}

void main() {
  setUpAll(loadCombatFonts);

  // Plus long que l'écran.
  final roster = [
    for (var i = 1; i <= 14; i++)
      fakeParticipant(
        'gob$i',
        name: 'Gobelin $i',
        initiative: 20 - i,
        sortOrder: i,
        kind: ParticipantKind.npc,
      ),
  ];

  for (final asPlayer in [false, true]) {
    final role = asPlayer ? 'joueur' : 'MJ';

    testWidgets('$role : liste des participants', (tester) async {
      final h = _Harness(asPlayer: asPlayer);
      h.repo.snapshot = fakeSnapshot(participants: roster);
      await h.pumpScreen(tester, size: _phone);
      await expectSystemBars(tester, icons: woodHeaderIcons, size: _phone);
    });

    testWidgets('$role : combat vide, puis terminé', (tester) async {
      // Le MJ a un bouton fixe en plus.
      final size = asPlayer ? _low : _phone;
      final h = _Harness(asPlayer: asPlayer);
      h.repo.snapshot = fakeSnapshot();
      await h.pumpScreen(tester, size: _phone);
      await expectSystemBars(tester, icons: woodHeaderIcons, size: size);

      h.repo.snapshot = null;
      await h.container.read(combatProvider(groupId).notifier).refresh();
      await settle(tester);
      expect(find.text('RETOUR AU GROUPE'), findsOneWidget);
      await expectSystemBars(tester, icons: woodHeaderIcons, size: size);
    });
  }

  for (final (size, scale) in const [
    (_phone, 1.0),
    (Size(320, 568), 2.0),
    (Size(320, 568), 3.0),
  ]) {
    testWidgets('MJ : message au-dessus des boutons, ${size.width} x$scale', (
      tester,
    ) async {
      final h = _Harness()..scale = scale;
      h.repo.snapshot = fakeSnapshot(participants: roster);
      await h.pumpScreen(tester, size: size);
      for (final bar in navigationBarHeights) {
        useSystemBars(tester, bottom: bar, size: size);
        await settle(tester);
        await expectMessageAboveFooter(tester);
      }
    });
  }

  testWidgets('aucun combat', (tester) async {
    await _Harness().pumpScreen(tester, size: _phone);
    expect(find.text('Aucun combat en cours'), findsOneWidget);
    await expectSystemBars(tester, icons: woodHeaderIcons, size: _low);
  });

  testWidgets('mené depuis Grimoire : préparation, puis ordre', (tester) async {
    const low = Size(390, 360);
    final h = _Harness(asPlayer: true);
    await h.pumpScreen(tester, size: low);
    h.grimoire.lastLink.emit(gCombatStart(1));
    h.grimoire.lastLink.emit(gInitiativeRequest(2, null));
    await settle(tester);
    expect(find.text('En préparation'), findsOneWidget);
    await expectSystemBars(tester, icons: woodHeaderIcons, size: low);

    h.grimoire.lastLink.emit(
      gOrder(3, [
        for (var i = 1; i <= 14; i++)
          grimoireParticipant('p$i', name: 'Gobelin $i', initiative: 20 - i),
      ]),
    );
    await settle(tester);
    expect(find.text('Gobelin 1'), findsOneWidget);
    await expectSystemBars(tester, icons: woodHeaderIcons, size: _phone);

    // Minuteries du suivi arrêtées avec le conteneur.
    await tester.pumpWidget(const SizedBox());
    h.container.dispose();
    await tester.pump(const Duration(milliseconds: 1));
  });
}
