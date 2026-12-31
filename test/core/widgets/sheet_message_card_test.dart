// Carte de message des pages de la Fiche V3 (ticket Project #7 #417). Son rendu
// dans le Sac est vérifié par `character_inventory_sac_layout_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_message_card.dart';

import 'display_scale_helpers.dart';

const _link = Key('link');

void main() {
  setUpAll(loadAppFonts);

  testWidgets('message seul : ni icône, ni titre, ni lien', (tester) async {
    await pumpScaled(
      tester,
      const SheetMessageCard(message: 'Aucun objet.'),
      scale: 1,
    );
    expect(
      tester.widget<Text>(find.text('Aucun objet.')).style,
      AppTypography.rowSubtitle,
    );
    expect(find.byType(Text), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    expect(find.byType(InkWell), findsNothing);
    expect(
      tester.widget<SheetCard>(find.byType(SheetCard)).padding,
      SheetCardPadding.grid,
    );
  });

  testWidgets('icône, titre, message et lien, du haut vers le bas', (
    tester,
  ) async {
    var taps = 0;
    await pumpScaled(
      tester,
      SheetMessageCard(
        icon: Icons.backpack_outlined,
        title: 'Rien ici',
        message: 'Ajoutez un objet.',
        linkKey: _link,
        linkLabel: 'Tout afficher',
        onTapLink: () => taps++,
      ),
      scale: 1,
    );
    final tops = [
      for (final finder in [
        find.byType(Icon),
        find.text('Rien ici'),
        find.text('Ajoutez un objet.'),
        find.text('Tout afficher'),
      ])
        tester.getRect(finder).top,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(displayParagraphs(tester), isEmpty);
    expect(
      tester.widget<Text>(find.text('Tout afficher')).style!.color,
      AppColors.textSecondary,
    );

    // Zone de tap de 44 de haut autour du lien, dans la carte.
    final link = tester.getRect(find.byKey(_link));
    for (final dy in [-21.0, 0.0, 21.0]) {
      await tester.tapAt(link.center + Offset(0, dy));
    }
    expect(taps, 3);
    expect(
      tester.getRect(find.byType(SheetCard)).bottom - link.center.dy,
      greaterThanOrEqualTo(22),
    );
  });

  testWidgets('lecteur d’écran : le lien est un bouton', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScaled(
      tester,
      SheetMessageCard(
        message: 'Aucun objet.',
        linkKey: _link,
        linkLabel: 'Effacer',
        onTapLink: () {},
      ),
      scale: 1,
    );
    expect(
      tester.getSemantics(find.byKey(_link)),
      isSemantics(label: 'Effacer', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('x3,0 sur 320 dp : rien de coupé', (tester) async {
    await pumpScaled(
      tester,
      SheetMessageCard(
        message: 'Aucune compétence pour « zzz ».',
        linkLabel: 'Effacer',
        onTapLink: () {},
      ),
      scale: 3,
      surface: const Size(320, 800),
    );
    expect(tester.takeException(), isNull);
  });

  test('lien sans action, ou action sans lien : refusé', () {
    expect(
      () => SheetMessageCard(message: 'a', linkLabel: 'b'),
      throwsAssertionError,
    );
    expect(
      () => SheetMessageCard(message: 'a', onTapLink: () {}),
      throwsAssertionError,
    );
  });
}
