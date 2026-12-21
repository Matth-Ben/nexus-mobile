// Tests unitaires de `EquipmentRadialResolver` (logique métier pure,
// ticket Project #7 #370) — résolution des 6 emplacements de la poupée
// d'équipement radiale de l'onglet "Équip." depuis un `CharacterDetail`.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/equipment_radial_resolver.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';

const _baseDetail = CharacterDetail(
  id: '1',
  name: 'Halltesse',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Guerrière',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['str', 'con'],
    ),
  ],
  currentHp: 24,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {},
);

const _sword = CharacterInventoryItem(
  id: 'inv-sword',
  itemId: 1,
  name: 'Épée longue',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'tranchant',
    properties: [],
  ),
);

const _crossbow = CharacterInventoryItem(
  id: 'inv-crossbow',
  itemId: 2,
  name: 'Arbalète légère',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.secondary,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'perforant',
    properties: ['munitions'],
  ),
);

const _leatherArmor = CharacterInventoryItem(
  id: 'inv-armor',
  itemId: 3,
  name: 'Armure de cuir',
  category: 'armure',
  quantity: 1,
  equipped: true,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: 11,
    acDexBonus: 'illimite',
    stealthDisadvantage: false,
  ),
);

const _shield = CharacterInventoryItem(
  id: 'inv-shield',
  itemId: 4,
  name: 'Bouclier',
  category: 'bouclier',
  quantity: 1,
  equipped: true,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: 2,
    acDexBonus: 'aucun',
    stealthDisadvantage: false,
  ),
);

CharacterInventoryItem _accessory(String id, {bool attuned = false}) =>
    CharacterInventoryItem(
      id: id,
      itemId: int.parse(id.split('-').last),
      name: 'Accessoire $id',
      category: 'objet_magique',
      quantity: 1,
      equipped: true,
      isAttuned: attuned,
      isWearableAccessory: true,
    );

void main() {
  group('EquipmentRadialResolver.resolve', () {
    test('personnage sans aucun équipement : les 6 cercles sont vides', () {
      final circles = EquipmentRadialResolver.resolve(_baseDetail);

      expect(circles, hasLength(6));
      expect(circles, everyElement(isA<EquipmentRadialCircle>()));
      for (final circle in circles) {
        expect(circle.item, isNull);
        expect(circle.overflowCount, 0);
      }
      expect(circles[0].kind, EquipmentRadialSlotKind.principalWeapon);
      expect(circles[1].kind, EquipmentRadialSlotKind.armor);
      expect(circles[2].kind, EquipmentRadialSlotKind.shield);
      expect(circles[3].kind, EquipmentRadialSlotKind.accessory);
      expect(circles[4].kind, EquipmentRadialSlotKind.accessory);
      expect(circles[5].kind, EquipmentRadialSlotKind.accessory);
    });

    test('arme équipée au set SECONDAIRE uniquement : le cercle "arme '
        'principale" reste vide (le set secondaire ne vit jamais dans la '
        'poupée, voir CharacterInactiveWeaponSetRow)', () {
      final detail = _baseDetail.copyWith(inventory: const [_crossbow]);

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[0].item, isNull);
    });

    test('arme équipée au set principal : le cercle "arme principale" la '
        'montre, même avec une arme secondaire équipée en plus', () {
      final detail = _baseDetail.copyWith(inventory: const [_crossbow, _sword]);

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[0].item?.id, _sword.id);
    });

    test('une arme équipée sans weaponSlot connu (null) est traitée comme '
        'principale, même convention que CharacterEquippedWeaponsCard', () {
      final weapon = CharacterInventoryItem(
        id: 'inv-natural',
        itemId: 5,
        name: 'Griffes',
        category: 'arme',
        quantity: 1,
        equipped: true,
      );
      final detail = _baseDetail.copyWith(inventory: [weapon]);

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[0].item?.id, 'inv-natural');
    });

    test('armure et bouclier équipés : résolus chacun dans leur cercle', () {
      final detail = _baseDetail.copyWith(
        inventory: const [_leatherArmor, _shield],
      );

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[1].item?.id, _leatherArmor.id);
      expect(circles[2].item?.id, _shield.id);
    });

    test('une arme équipée (non une armure/un bouclier) ne remplit jamais les '
        'cercles armure/bouclier', () {
      final detail = _baseDetail.copyWith(inventory: const [_sword]);

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[1].item, isNull);
      expect(circles[2].item, isNull);
    });

    test('1 à 3 accessoires portés : un cercle chacun, aucun dépassement', () {
      final detail = _baseDetail.copyWith(
        inventory: [
          _accessory('acc-1'),
          _accessory('acc-2'),
          _accessory('acc-3'),
        ],
      );

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[3].item?.id, 'acc-1');
      expect(circles[4].item?.id, 'acc-2');
      expect(circles[5].item?.id, 'acc-3');
      expect(circles[5].overflowCount, 0);
    });

    test('plus de 3 accessoires portés simultanément : le badge "+N" porte le '
        'dépassement sur le 3e cercle UNIQUEMENT, jamais un 4e cercle '
        '(ticket #366 point 1)', () {
      final detail = _baseDetail.copyWith(
        inventory: [
          _accessory('acc-1'),
          _accessory('acc-2'),
          _accessory('acc-3'),
          _accessory('acc-4'),
          _accessory('acc-5'),
        ],
      );

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles, hasLength(6));
      expect(circles[3].overflowCount, 0);
      expect(circles[4].overflowCount, 0);
      expect(circles[5].overflowCount, 2);
      expect(circles[3].item?.id, 'acc-1');
      expect(circles[4].item?.id, 'acc-2');
      expect(circles[5].item?.id, 'acc-3');
    });

    test('un objet non équipé (même isWearableAccessory) ne compte jamais', () {
      final unequipped = _accessory('acc-1')
          .copyWithPendingState(equipped: false);
      final detail = _baseDetail.copyWith(inventory: [unequipped]);

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[3].item, isNull);
    });

    test('un objet équipé mais pas isWearableAccessory ne remplit jamais un '
        'cercle accessoire (catalogue non repeuplé, comportement correct en '
        'attendant)', () {
      final notAccessory = _accessory('acc-1');
      final plain = CharacterInventoryItem(
        id: notAccessory.id,
        itemId: notAccessory.itemId,
        name: notAccessory.name,
        category: notAccessory.category,
        quantity: notAccessory.quantity,
        equipped: true,
      );
      final detail = _baseDetail.copyWith(inventory: [plain]);

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[3].item, isNull);
    });

    test('ordre des accessoires = ordre de CharacterDetail.inventory', () {
      final detail = _baseDetail.copyWith(
        inventory: [_accessory('acc-9', attuned: true), _accessory('acc-1')],
      );

      final circles = EquipmentRadialResolver.resolve(detail);

      expect(circles[3].item?.id, 'acc-9');
      expect(circles[3].item?.isAttuned, isTrue);
      expect(circles[4].item?.id, 'acc-1');
      expect(circles[4].item?.isAttuned, isFalse);
    });
  });
}
