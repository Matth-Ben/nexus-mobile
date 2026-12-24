// Ticket Nexus #379 (QA) : état « harmonisation invalide » et plafond réel
// sur l'onglet « Équip. » — pastille de la carte ÉQUIPEMENT PORTÉ (C2),
// cercle Accessoire (C3), tuile HARMONISÉS (C4) et bandeau (C6).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';

CharacterDetail _detail({String className = 'Guerrier', int level = 5}) =>
    CharacterDetail(
      id: '1',
      name: 'Halltesse',
      classes: [
        CharacterDetailClassRow(
          classId: 1,
          hitDie: 8,
          className: className,
          level: level,
          isPrimary: true,
          savingThrowProficiencies: const ['str', 'con'],
        ),
      ],
      currentHp: 24,
      maxHp: 30,
      temporaryHp: 0,
      abilityScores: const {'str': 14, 'dex': 12, 'con': 14},
    );

CharacterInventoryItem _ring(
  String id, {
  bool invalid = false,
  bool accessory = true,
}) => CharacterInventoryItem(
  id: id,
  itemId: id.hashCode,
  name: 'Anneau $id',
  category: 'objet_magique',
  quantity: 1,
  equipped: true,
  requiresAttunement: true,
  isAttuned: true,
  attunementInvalid: invalid,
  totalWeight: 0,
  isWearableAccessory: accessory,
);

Future<void> _pump(
  WidgetTester tester, {
  required CharacterDetail detail,
  ValueChanged<CharacterInventoryItem>? onOpenInvalidAttunementItem,
}) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: CharacterEquipmentTabBody(
          detail: detail,
          onTapPortrait: () {},
          onTapAdjustHp: () {},
          hpActionsDisabled: false,
          onTapViewBag: () {},
          onOpenInvalidAttunementItem: onOpenInvalidAttunementItem,
        ),
      ),
    ),
  );
}

Color? _tileBorder(WidgetTester tester, String value) {
  final tile = tester.widget<Container>(
    find.ancestor(of: find.text(value), matching: find.byType(Container)).first,
  );
  final border = (tile.decoration! as BoxDecoration).border;
  return border is Border ? border.top.color : null;
}

void main() {
  testWidgets('un accessoire harmonisé invalide : « INVALIDE » sur le cercle '
      'et la carte (plus de « HARMONISÉ »), tuile en accentBrick, bandeau '
      'interactif qui ouvre l\'objet', (tester) async {
    final semantics = tester.ensureSemantics();
    final ring = _ring('a', invalid: true);
    CharacterInventoryItem? opened;
    await _pump(
      tester,
      detail: _detail().copyWith(inventory: [ring]),
      onOpenInvalidAttunementItem: (item) => opened = item,
    );

    expect(find.text('INVALIDE'), findsNWidgets(2));
    expect(find.text('HARMONISÉ'), findsNothing);
    expect(_tileBorder(tester, '1 / 3'), AppColors.accentBrick);
    expect(
      find.bySemanticsLabel('Objets harmonisés : 1 sur 3, dont 1 invalide'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('invalidAttunementBanner')), findsOneWidget);
    expect(find.textContaining('Une harmonisation n'), findsOneWidget);

    await tester.tap(find.text('Voir l\'objet'));
    await tester.pump();
    expect(opened?.id, 'a');
    semantics.dispose();
  });

  testWidgets('deux harmonisations invalides : bandeau au pluriel, non '
      'interactif', (tester) async {
    await _pump(
      tester,
      detail: _detail().copyWith(
        inventory: [
          _ring('a', invalid: true, accessory: false),
          _ring('b', invalid: true, accessory: false),
        ],
      ),
      onOpenInvalidAttunementItem: (_) {},
    );

    expect(
      find.textContaining('2 harmonisations ne sont plus valides'),
      findsOneWidget,
    );
    expect(find.text('Voir l\'objet'), findsNothing);
  });

  testWidgets('aucune harmonisation invalide : pas de bandeau', (tester) async {
    await _pump(tester, detail: _detail().copyWith(inventory: [_ring('a')]));

    expect(find.byKey(const Key('invalidAttunementBanner')), findsNothing);
    expect(find.text('INVALIDE'), findsNothing);
  });

  testWidgets('Artificier niveau 10 : plafond réel 4 (3 / 4 sans bordure de '
      'plafond atteint), puis 4 / 4 en accentViolet', (tester) async {
    final rings = [
      for (final id in ['a', 'b', 'c']) _ring(id, accessory: false),
    ];
    await _pump(
      tester,
      detail: _detail(
        className: 'Artificier',
        level: 10,
      ).copyWith(inventory: rings),
    );
    expect(find.text('3 / 4'), findsOneWidget);
    expect(_tileBorder(tester, '3 / 4'), isNot(AppColors.accentViolet));
    expect(_tileBorder(tester, '3 / 4'), isNot(AppColors.accentBrick));

    await _pump(
      tester,
      detail: _detail(
        className: 'Artificier',
        level: 10,
      ).copyWith(inventory: [...rings, _ring('d', accessory: false)]),
    );
    expect(_tileBorder(tester, '4 / 4'), AppColors.accentViolet);
  });

  testWidgets('plafond dépassé (4 / 3, ancien état ou niveau perdu) : '
      'tuile en accentBrick', (tester) async {
    await _pump(
      tester,
      detail: _detail().copyWith(
        inventory: [
          for (final id in ['a', 'b', 'c', 'd']) _ring(id, accessory: false),
        ],
      ),
    );
    expect(_tileBorder(tester, '4 / 3'), AppColors.accentBrick);
  });
}
