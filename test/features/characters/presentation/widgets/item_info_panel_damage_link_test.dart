// Tests ciblés du lien "Lancer les dégâts" dans `ItemInfoBody` (ticket "Dé
// 3D façon Baldur's Gate 3", PR 2/2) — pas de reconstruction de la suite
// complète de `showItemInfoPanel` (aucune suite existante à ce jour, voir
// `character_inventory_item_card_dice_badge_test.dart` pour le même
// principe de test d'intégration léger). Couvre les 3 origines du panneau
// mentionnées par le ticket via le paramètre partagé `withoutCharacter`
// (carte "Armes équipées"/sheet d'actions : `withoutCharacter: false` ;
// butin de groupe : `withoutCharacter: true`).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_header_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/item_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _sword = CharacterInventoryItem(
  id: 'inv-1',
  itemId: 1,
  name: 'Épée longue',
  category: 'arme',
  quantity: 1,
  equipped: false,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'tranchant',
    properties: [],
  ),
);

const _net = CharacterInventoryItem(
  id: 'inv-2',
  itemId: 2,
  name: 'Filet',
  category: 'arme',
  quantity: 1,
  equipped: false,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: null,
    damageType: null,
    properties: [],
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required CharacterInventoryItem item,
  bool withoutCharacter = false,
  int? weaponDamageModifier,
}) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: ItemInfoBody(
            item: item,
            withoutCharacter: withoutCharacter,
            weaponDamageModifier: weaponDamageModifier,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('lien "Lancer les dégâts"', () {
    testWidgets('arme avec dé de dégâts : le lien apparaît sous la ligne '
        '"Dégâts"', (tester) async {
      await _pump(tester, item: _sword);

      expect(find.text('Dégâts'), findsOneWidget);
      expect(find.text('1d8 tranchant'), findsOneWidget);
      expect(find.text('Lancer les dégâts'), findsOneWidget);
    });

    testWidgets('arme sans dé de dégâts (ex. le filet) : ni ligne ni lien', (
      tester,
    ) async {
      await _pump(tester, item: _net);

      expect(find.text('Dégâts'), findsNothing);
      expect(find.text('Lancer les dégâts'), findsNothing);
    });

    testWidgets('withoutCharacter : le lien reste affiché, sans modificateur '
        '(dé brut, butin de groupe)', (tester) async {
      await _pump(
        tester,
        item: _sword,
        withoutCharacter: true,
        // Même avec un modificateur fourni par erreur par l'appelant,
        // `withoutCharacter` doit l'ignorer (voir `ItemInfoBody.build`).
        weaponDamageModifier: 3,
      );

      expect(find.text('Lancer les dégâts'), findsOneWidget);
      await tester.tap(find.text('Lancer les dégâts'));
      await tester.pumpAndSettle();
      final formulaPattern = RegExp(r'^1d8 \(\d+\) \+0 = \d+ tranchant$');
      expect(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .where(formulaPattern.hasMatch),
        hasLength(1),
      );
    });

    testWidgets('avec modificateur (personnage connu) : repris dans la '
        'feuille ouverte', (tester) async {
      await _pump(tester, item: _sword, weaponDamageModifier: 2);

      await tester.tap(find.text('Lancer les dégâts'));
      await tester.pumpAndSettle();
      expect(find.byType(DiceSheetHeaderBar), findsOneWidget);
      expect(find.text('DÉGÂTS'), findsOneWidget);
      final formulaPattern = RegExp(r'^1d8 \(\d+\) \+2 = \d+ tranchant$');
      expect(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .where(formulaPattern.hasMatch),
        hasLength(1),
      );
    });
  });
}
