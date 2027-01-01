// Personnage des planches « Fiche V3 » (`V3Perso`, `V3Apt`, `V3Sorts`,
// `V3Equip`, `V3Sac`, `V3Histoire`), pour les tests d'écran entier : nom, valeurs
// et longueurs de texte réels.

import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_skill_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';

CharacterSkillRow _skill(int id, String name, String ability) =>
    CharacterSkillRow(
      id: id,
      name: name,
      abilityId: ability,
      proficiency:
          const {
            'Arcanes',
            'Histoire',
            'Perspicacité',
            'Religion',
          }.contains(name)
          ? 'competente'
          : 'aucune',
    );

CharacterSpellEntry _spell(
  int id,
  String name,
  int level,
  String school,
  String time,
  String range, {
  SpellStatus status = SpellStatus.known,
  bool concentration = false,
  String? dice,
  RacialInnateSpellTraits? racial,
}) => CharacterSpellEntry(
  id: id,
  name: name,
  level: level,
  school: school,
  castingTime: time,
  range: range,
  status: status,
  concentration: concentration,
  description: dice == null ? '' : 'La cible subit $dice dégâts.',
  racialInnate: racial,
);

CharacterInventoryItem _item(
  String name, {
  String category = 'equipement_general',
  int quantity = 1,
  double? weight,
  bool equipped = false,
  bool attuned = false,
  bool consumable = false,
  WeaponSlot? slot,
  CharacterInventoryWeaponProperties? weapon,
  CharacterInventoryArmorProperties? armor,
}) => CharacterInventoryItem(
  id: name,
  itemId: name.hashCode,
  name: name,
  category: category,
  quantity: quantity,
  equipped: equipped,
  totalWeight: weight,
  isAttuned: attuned,
  requiresAttunement: attuned,
  consumable: consumable,
  weaponSlot: slot,
  weaponProperties: weapon,
  armorProperties: armor,
);

const _prepared = SpellStatus.prepared;

final elyraDetail = CharacterDetail(
  id: '1',
  name: 'Elyra Forgeciel',
  raceName: 'Aasimar',
  backgroundName: 'Acolyte',
  alignmentName: 'Loyal bon',
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      className: 'Artificier',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['con', 'int'],
      hitDie: 8,
    ),
  ],
  currentHp: 31,
  maxHp: 38,
  temporaryHp: 2,
  inspiration: true,
  conditions: const [ConditionType.poisoned],
  abilityScores: const {
    'str': 10,
    'dex': 14,
    'con': 14,
    'int': 18,
    'wis': 12,
    'cha': 8,
  },
  skills: [
    _skill(1, 'Acrobaties', 'dex'),
    _skill(2, 'Arcanes', 'int'),
    _skill(3, 'Athlétisme', 'str'),
    _skill(4, 'Discrétion', 'dex'),
    _skill(5, 'Dressage', 'wis'),
    _skill(6, 'Escamotage', 'dex'),
    _skill(7, 'Histoire', 'int'),
    _skill(8, 'Intimidation', 'cha'),
    _skill(9, 'Investigation', 'int'),
    _skill(10, 'Médecine', 'wis'),
    _skill(11, 'Nature', 'int'),
    _skill(12, 'Perception', 'wis'),
    _skill(13, 'Perspicacité', 'wis'),
    _skill(14, 'Persuasion', 'cha'),
    _skill(15, 'Religion', 'int'),
    _skill(16, 'Représentation', 'cha'),
    _skill(17, 'Survie', 'wis'),
    _skill(18, 'Tromperie', 'cha'),
  ],
  armorProficiencyNames: const ['Légère', 'Intermédiaire', 'Boucliers'],
  weaponProficiencyNames: const ['Courantes'],
  toolProficiencyNames: const ['Outils de voleur', 'Outils de bricoleur'],
  knownLanguageNames: const ['Commun', 'Abyssal', 'Céleste'],
  spellSlots: const [
    CharacterSpellSlot(level: 1, total: 4, used: 1),
    CharacterSpellSlot(level: 2, total: 2, used: 0),
  ],
  spells: [
    _spell(
      1,
      'Acide fusant',
      0,
      'Invocation',
      '1 action',
      '18 mètres',
      dice: '2d6',
    ),
    _spell(
      2,
      'Aspersion empoisonnée',
      0,
      'Nécromancie',
      '1 action',
      '3 mètres',
      dice: '2d12',
    ),
    _spell(
      3,
      'Lumière',
      0,
      'Évocation',
      '1 action',
      'Contact',
      status: SpellStatus.innate,
      racial: const RacialInnateSpellTraits(),
    ),
    _spell(
      4,
      'Absorption des éléments',
      1,
      'Abjuration',
      '1 réaction',
      'Personnelle',
      status: _prepared,
      dice: '1d6',
    ),
    _spell(
      5,
      'Héroïsme',
      1,
      'Enchantement',
      '1 action',
      'Contact',
      status: _prepared,
      concentration: true,
    ),
    _spell(
      6,
      'Soins',
      1,
      'Évocation',
      '1 action',
      'Contact',
      status: _prepared,
      dice: '1d8',
    ),
    _spell(7, 'Graisse', 1, 'Invocation', '1 action', '18 mètres'),
    _spell(
      8,
      'Arme magique',
      2,
      'Transmutation',
      '1 action bonus',
      'Contact',
      status: _prepared,
      concentration: true,
    ),
  ],
  currencyGp: 31,
  currencySp: 12,
  currencyCp: 40,
  inventory: [
    _item(
      'Marteau de guerre',
      category: 'arme',
      weight: 1,
      equipped: true,
      slot: WeaponSlot.principal,
      weapon: const CharacterInventoryWeaponProperties(
        damageDice: '1d8',
        damageType: 'contondant',
        properties: ['polyvalente'],
      ),
    ),
    _item('Armure de cuir', category: 'armure', weight: 5, equipped: true),
    _item('Bouclier', category: 'bouclier', weight: 3, equipped: true),
    _item(
      'Arbalète légère',
      category: 'arme',
      weight: 2.5,
      equipped: true,
      slot: WeaponSlot.secondary,
      weapon: const CharacterInventoryWeaponProperties(
        damageDice: '1d8',
        damageType: 'perforant',
        properties: ['munitions', 'chargement', 'à deux mains'],
        rangeNormal: 24,
        rangeMax: 96,
      ),
    ),
    _item(
      'Bottes elfiques',
      category: 'objet_magique',
      weight: 0.5,
      equipped: true,
      attuned: true,
    ),
    _item(
      "Anneau de marche sur l'eau",
      category: 'objet_magique',
      equipped: true,
      attuned: true,
    ),
    _item('Potion de soins', quantity: 2, weight: 0.5, consumable: true),
    _item("Carreaux d'arbalète", quantity: 20, weight: 0.75),
    _item('Outils de voleur', category: 'outil', weight: 0.5),
    _item('Outils de bricoleur', category: 'outil', weight: 5),
    _item("Paquetage d'explorateur", weight: 4),
    _item('Livre de prières', weight: 0.5),
  ],
  appearanceText:
      "Grande, la peau cuivrée, des yeux d'or sans pupilles. Porte un tablier "
      'de cuir couvert de brûlures et un marteau gravé de runes.',
  traitsText:
      'Démonte tout ce qui lui tombe sous la main pour comprendre comment ça '
      'marche.',
  idealsText: 'Ce qui est brisé peut toujours être réparé.',
  bondsText: "Doit sa forge au temple qui l'a recueillie.",
  flawsText: 'Incapable de laisser une énigme sans réponse.',
  backstoryText:
      "Élevée par les forgerons d'un temple de montagne, Elyra a construit son "
      "défenseur d'acier avec les restes de la cloche brisée du sanctuaire.",
);
