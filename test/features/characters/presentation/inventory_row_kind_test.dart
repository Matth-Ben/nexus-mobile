// Type d'un objet dans une ligne du Sac : clé de libellé, couleur, dessin
// (tableau 1.2 de la spec, ticket Project #7 #416).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/presentation/item_glyphs.dart';

InventoryRowKind _kind({
  String? category,
  String? customKind,
  bool consumable = false,
  String name = 'Objet',
}) => InventoryRowKind.of(
  CharacterInventoryItem(
    id: 'i',
    itemId: category == null ? null : 1,
    name: name,
    category: category,
    quantity: 1,
    equipped: false,
    consumable: consumable,
    customKind: customKind,
  ),
);

void main() {
  test('catalogue : une entrée par catégorie', () {
    expect(_kind(category: 'arme'), InventoryRowKind.weapon);
    expect(_kind(category: 'armure'), InventoryRowKind.armor);
    expect(_kind(category: 'bouclier'), InventoryRowKind.shield);
    expect(_kind(category: 'outil'), InventoryRowKind.tool);
    expect(_kind(category: 'equipement_general'), InventoryRowKind.general);
    expect(_kind(category: 'objet_magique'), InventoryRowKind.magic);
    expect(_kind(category: 'monture_vehicule'), InventoryRowKind.mount);
    expect(_kind(category: 'autre_chose'), InventoryRowKind.unknown);
  });

  test('consommable avant la catégorie, mais pas avant une arme', () {
    expect(
      _kind(category: 'equipement_general', consumable: true),
      InventoryRowKind.consumable,
    );
    expect(
      _kind(category: 'objet_magique', consumable: true),
      InventoryRowKind.consumable,
    );
    expect(_kind(category: 'arme', consumable: true), InventoryRowKind.weapon);
  });

  test('objets personnalisés : selon leur type, jamais selon leur nom', () {
    expect(_kind(customKind: 'arme'), InventoryRowKind.weapon);
    expect(_kind(customKind: 'armure'), InventoryRowKind.armor);
    expect(_kind(customKind: 'bouclier'), InventoryRowKind.shield);
    expect(
      _kind(customKind: 'consommable', consumable: true),
      InventoryRowKind.consumable,
    );
    expect(_kind(customKind: 'tresor'), InventoryRowKind.treasure);
    expect(_kind(customKind: 'autre'), InventoryRowKind.customOther);
    expect(_kind(name: 'Anneau de feu'), InventoryRowKind.customUnknown);
    expect(
      _kind(category: 'objet_magique', name: 'Anneau de feu'),
      InventoryRowKind.magic,
    );
  });

  test('un dessin, et un seul, sauf l\'arme (selon sa portée)', () {
    for (final kind in InventoryRowKind.values) {
      expect(
        [kind.glyph, kind.icon].nonNulls.length,
        kind == InventoryRowKind.weapon ? 0 : 1,
        reason: kind.name,
      );
    }
    expect(weaponGlyphOf(null), SheetGlyph.hammer);
  });

  test('couleurs de la planche', () {
    expect(InventoryRowKind.weapon.color, AppColors.accentBrick);
    expect(InventoryRowKind.armor.color, AppColors.accentBlue);
    expect(InventoryRowKind.shield.color, AppColors.accentBlue);
    expect(InventoryRowKind.consumable.color, AppColors.accentTeal);
    expect(InventoryRowKind.general.color, AppColors.woodMedium);
    expect(InventoryRowKind.magic.color, AppColors.accentViolet);
    expect(InventoryRowKind.magic.icon, Icons.auto_awesome);
  });
}
