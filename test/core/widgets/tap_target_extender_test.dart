// Tests de `TapTargetExtender`/`TapTargetHost` (T13 de
// `docs/audit-maquettes-fiche-v3.md`, ticket Project #7 #416) : zone de tap
// de 44×44 sans agrandir le dessin de la cible.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';

/// Puce de 60×20 dont le tap incrémente [onTap].
Widget _chip(String label, VoidCallback onTap, {double width = 60}) =>
    TapTargetExtender(
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          key: ValueKey(label),
          width: width,
          height: 20,
          child: Text(label),
        ),
      ),
    );

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(40),
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('la taille de layout reste celle de l’enfant', (tester) async {
    await _pump(tester, _chip('a', () {}));

    expect(tester.getSize(find.byType(TapTargetExtender)), const Size(60, 20));
  });

  testWidgets('sans hôte : tap 10 dp au-dessus accepté dans les limites du '
      'parent', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      SizedBox(
        width: 100,
        height: 60,
        child: Center(child: _chip('a', () => taps++)),
      ),
    );

    final rect = tester.getRect(find.byKey(const ValueKey('a')));
    await tester.tapAt(rect.topCenter - const Offset(0, 10));
    expect(taps, 1);
    // Hors de la zone 44×44 (12 dp au-dessus de 20 dp de haut) : ignoré.
    await tester.tapAt(rect.topCenter - const Offset(0, 14));
    expect(taps, 1);
  });

  testWidgets('avec hôte : tap 10 dp au-dessus d’une puce de la 1re rangée '
      'd’un Wrap (hors du Wrap) déclenche son onTap', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: SizedBox(
            width: 140,
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final l in ['a', 'b', 'c']) _chip(l, () => taps.add(l)),
              ],
            ),
          ),
        ),
      ),
    );

    final a = tester.getRect(find.byKey(const ValueKey('a')));
    final wrap = tester.getRect(find.byType(Wrap));
    final above = a.topCenter - const Offset(0, 10);
    expect(wrap.contains(above), isFalse);
    await tester.tapAt(above);
    expect(taps, ['a']);
  });

  testWidgets('chevauchement : la puce dessinée sous le doigt, sinon la plus '
      'proche', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: SizedBox(
          width: 140,
          child: Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final l in ['a', 'b', 'c']) _chip(l, () => taps.add(l)),
            ],
          ),
        ),
      ),
    );

    // a et b sur la 1re rangée, c sur la 2e (60 + 5 + 60 = 125 <= 140).
    final b = tester.getRect(find.byKey(const ValueKey('b')));
    final c = tester.getRect(find.byKey(const ValueKey('c')));
    expect(c.top, greaterThan(b.bottom));

    // Dans l’écart de 5 entre les rangées, plus près de c : c.
    await tester.tapAt(Offset(c.center.dx, c.top - 1));
    // Sur le dessin de b : b, même si la zone gonflée de c le couvre.
    await tester.tapAt(b.center);
    expect(taps, ['c', 'b']);
  });

  testWidgets('puces étroites sur une même rangée : dans l’écart, la plus '
      'proche, une seule fois ; sur le dessin d’une voisine, la voisine', (
    tester,
  ) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              // 30 de large : 7 de zone gonflée de chaque côté, donc tout
              // l’écart et 2 dp de la voisine.
              for (final l in ['a', 'b'])
                _chip(l, () => taps.add(l), width: 30),
            ],
          ),
        ),
      ),
    );

    final a = tester.getRect(find.byKey(const ValueKey('a')));
    final b = tester.getRect(find.byKey(const ValueKey('b')));
    expect(b.left - a.right, 5);
    await tester.tapAt(Offset(a.right + 1, a.center.dy));
    await tester.tapAt(Offset(b.left - 1, b.center.dy));
    await tester.tapAt(Offset(b.left + 1, b.center.dy));
    expect(taps, ['a', 'b', 'b']);

    // Bords exacts des 44×44 autour de la puce de 30×20 : 7 et 12 dp.
    taps.clear();
    await tester.tapAt(Offset(a.left - 6.5, a.center.dy));
    await tester.tapAt(Offset(a.center.dx, a.top - 11.5));
    expect(taps, ['a', 'a']);
    await tester.tapAt(Offset(a.left - 7.5, a.center.dy));
    await tester.tapAt(Offset(a.center.dx, a.top - 12.5));
    expect(taps, ['a', 'a']);
  });

  testWidgets('avec hôte : un bouton Material voisin garde sa zone de 48, '
      'marges invisibles comprises', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _chip('lien', () => taps.add('lien')),
            IconButton(
              onPressed: () => taps.add('bouton'),
              icon: const Icon(Icons.close, size: 16),
            ),
          ],
        ),
      ),
    );

    final link = tester.getRect(find.byKey(const ValueKey('lien')));
    final button = tester.getRect(find.byType(IconButton));
    expect(button.top, link.bottom);
    // 2 dp sous le lien : dans sa zone gonflée, mais sur le bouton.
    await tester.tapAt(button.topCenter + const Offset(0, 2));
    expect(taps, ['bouton']);
  });

  testWidgets('avec hôte : un glissement parti de la zone gonflée fait '
      'défiler la page, sans tap', (tester) async {
    var taps = 0;
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      SizedBox(
        height: 200,
        child: SingleChildScrollView(
          controller: controller,
          child: TapTargetHost(
            child: Container(
              height: 800,
              alignment: Alignment.topLeft,
              padding: const EdgeInsets.only(top: 100),
              child: _chip('a', () => taps++),
            ),
          ),
        ),
      ),
    );

    final chip = tester.getRect(find.byKey(const ValueKey('a')));
    await tester.dragFrom(
      chip.topCenter - const Offset(0, 8),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(taps, 0);
  });

  testWidgets('avec hôte : une cible dessinée sous le doigt l’emporte sur une '
      'zone gonflée, même si ce n’est pas un TapTargetExtender', (
    tester,
  ) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _chip('lien', () => taps.add('lien')),
            const SizedBox(height: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps.add('ligne'),
              child: const SizedBox(
                key: ValueKey('ligne'),
                width: 60,
                height: 30,
              ),
            ),
          ],
        ),
      ),
    );

    final link = tester.getRect(find.byKey(const ValueKey('lien')));
    final row = tester.getRect(find.byKey(const ValueKey('ligne')));
    // 1 dp sous le haut de la ligne : dans la zone gonflée du lien (12 dp).
    final top = row.topCenter + const Offset(0, 1);
    expect(top.dy - link.bottom, lessThan(12));
    await tester.tapAt(top);
    expect(taps, ['ligne']);
    // Dans l’écart de 6, où rien n’est dessiné : le lien.
    await tester.tapAt(link.bottomCenter + const Offset(0, 3));
    expect(taps, ['ligne', 'lien']);
  });

  testWidgets('avec hôte : une ligne entière cliquable garde le toucher à côté '
      'd’une puce qu’elle contient', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps.add('ligne'),
          child: SizedBox(
            width: 200,
            height: 60,
            child: Center(child: _chip('puce', () => taps.add('puce'))),
          ),
        ),
      ),
    );

    final chip = tester.getRect(find.byKey(const ValueKey('puce')));
    await tester.tapAt(chip.topCenter - const Offset(0, 10));
    expect(taps, ['ligne']);
    await tester.tapAt(chip.center);
    expect(taps, ['ligne', 'puce']);
  });

  testWidgets('avec hôte : un bloc non cliquable laisse passer la zone '
      'gonflée, et un toucher loin de toute cible ne fait rien', (
    tester,
  ) async {
    final taps = <String>[];
    await _pump(
      tester,
      TapTargetHost(
        child: Container(
          width: 200,
          height: 100,
          color: const Color(0xFFFFFFFF),
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _chip('lien', () => taps.add('lien')),
              const Text('texte non cliquable'),
            ],
          ),
        ),
      ),
    );

    final link = tester.getRect(find.byKey(const ValueKey('lien')));
    // Sur le texte dessiné juste sous le lien : rien d’interactif, le lien.
    await tester.tapAt(link.bottomLeft + const Offset(10, 5));
    expect(taps, ['lien']);
    await tester.tapAt(link.bottomLeft + const Offset(10, 60));
    expect(taps, ['lien']);
  });

  testWidgets('overlap : ne prend rien à une autre cible étendue dont le '
      'centre est plus proche du doigt', (tester) async {
    final taps = <String>[];
    Widget link(String label, {double overlap = 0}) => TapTargetExtender(
      overlap: overlap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => taps.add(label),
        child: SizedBox(key: ValueKey(label), width: 60, height: 12),
      ),
    );
    await _pump(
      tester,
      TapTargetHost(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [link('en-tête'), link('lien', overlap: 11)],
        ),
      ),
    );
    final header = tester.getRect(find.byKey(const ValueKey('en-tête')));
    // Sur le dessin (son bord bas est à 6 du lien), puis entre les deux.
    for (final distance in [-6.0, -0.5, 2.5]) {
      await tester.tapAt(header.bottomCenter + Offset(0, distance));
    }
    expect(taps, ['en-tête', 'en-tête', 'en-tête']);
    taps.clear();
    await tester.tapAt(header.bottomCenter + const Offset(0, 3.5));
    expect(taps, ['lien']);
  });

  testWidgets('overlap : la zone gonflée mord sur une cible dessinée, d’au '
      'plus cette valeur ; 0 par défaut', (tester) async {
    final taps = <String>[];
    Widget row(String label) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => taps.add(label),
      child: SizedBox(key: ValueKey(label), width: 60, height: 40),
    );
    Widget build({required double overlap}) => TapTargetHost(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row('haut'),
          TapTargetExtender(
            overlap: overlap,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps.add('lien'),
              child: const SizedBox(
                key: ValueKey('lien'),
                width: 60,
                height: 20,
              ),
            ),
          ),
          row('bas'),
        ],
      ),
    );

    await _pump(tester, build(overlap: 0));
    final link = tester.getRect(find.byKey(const ValueKey('lien')));
    Future<void> tapAll(double distance) async {
      taps.clear();
      await tester.tapAt(link.topCenter - Offset(0, distance));
      await tester.tapAt(link.bottomCenter + Offset(0, distance));
    }

    await tapAll(1);
    expect(taps, ['haut', 'bas']);

    await _pump(tester, build(overlap: 8));
    await tapAll(7);
    expect(taps, ['lien', 'lien']);
    // Au-delà de 8, la ligne garde sa zone, même dans les 44×44 du lien.
    await tapAll(9);
    expect(taps, ['haut', 'bas']);

    // Plus grand que les 44×44 : la zone s’arrête à eux (12 dp).
    await _pump(tester, build(overlap: 30));
    await tapAll(11);
    expect(taps, ['lien', 'lien']);
    await tapAll(13);
    expect(taps, ['haut', 'bas']);
  });

  testWidgets('maxAbove : ce qui manque au-dessus est reporté dessous, zone '
      'toujours de 44', (tester) async {
    Future<({double above, double below})> zoneOf(double maxAbove) async {
      const key = ValueKey('x');
      await _pump(
        tester,
        TapTargetExtender(
          maxAbove: maxAbove,
          child: const SizedBox(key: key, width: 60, height: 20),
        ),
      );
      final zone = tester
          .renderObject<RenderTapTargetExtender>(find.byType(TapTargetExtender))
          .extendedRect;
      expect(zone.height, 44);
      expect(zone.width, 60);
      return (above: -zone.top, below: zone.bottom - 20);
    }

    expect(await zoneOf(double.infinity), (above: 12.0, below: 12.0));
    expect(await zoneOf(20), (above: 12.0, below: 12.0));
    expect(await zoneOf(5), (above: 5.0, below: 19.0));
  });

  testWidgets('enabled: false : aucune extension', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      SizedBox(
        width: 100,
        height: 60,
        child: Center(
          child: TapTargetExtender(
            enabled: false,
            child: GestureDetector(
              // `SizedBox` vide : sans `opaque`, rien ne reçoit le toucher.
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(key: ValueKey('x'), width: 60, height: 20),
            ),
          ),
        ),
      ),
    );

    final rect = tester.getRect(find.byKey(const ValueKey('x')));
    await tester.tapAt(rect.topCenter - const Offset(0, 10));
    expect(taps, 0);
    await tester.tapAt(rect.center);
    expect(taps, 1);
  });
}
