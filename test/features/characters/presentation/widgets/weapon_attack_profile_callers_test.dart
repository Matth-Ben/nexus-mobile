// Ticket Project #7 #378 (QA) : non-regression des appelants de
// WeaponAttackCalculator.statsFor / WeaponDamageBadgeFormatter.format qui
// recoivent desormais WeaponAttackProfile.fromDetail : meme modificateur de
// degats partout pour une meme arme (cercle d'equipement, set inactif,
// equipement porte), et cablage de WeaponAttackSituation.fromDetail par
// l'onglet Personnage (bouclier, etats, armure non maitrisee seulement sur la
// fiche du proprietaire).
//
// Cas : Moine niv1 FOR10 DEX16 (T9 de la spec regles-dnd du 23/12/2026),
// Baton de combat 1d6 : Arts martiaux -> Dexterite, "1d6+3" ; avec une
// armure ou un bouclier equipe, Arts martiaux ne s'applique plus -> Force,
// "1d6".

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_radial_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inactive_weapon_set_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_personnage_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_worn_equipment_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _quarterstaff = CharacterInventoryItem(
  id: 'inv-staff',
  itemId: 1,
  name: 'Bâton de combat',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d6',
    damageType: 'contondant',
    properties: ['polyvalente(1d8)'],
  ),
);

const _leather = CharacterInventoryItem(
  id: 'inv-leather',
  itemId: 2,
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
  itemId: 3,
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

CharacterDetail _monk({
  List<CharacterInventoryItem> inventory = const [_quarterstaff],
  WeaponSlot activeWeaponSlot = WeaponSlot.principal,
  List<ConditionType> conditions = const [],
}) => CharacterDetail(
  id: 'c-monk',
  name: 'Lin',
  classes: const [
    CharacterDetailClassRow(
      classId: 6,
      hitDie: 8,
      className: 'Moine',
      level: 1,
      isPrimary: true,
      savingThrowProficiencies: ['str', 'dex'],
    ),
  ],
  currentHp: 9,
  maxHp: 9,
  temporaryHp: 0,
  abilityScores: const {'str': 10, 'dex': 16},
  weaponProficiencyNames: const ['courantes', 'épées courtes'],
  inventory: inventory,
  activeWeaponSlot: activeWeaponSlot,
  conditions: conditions,
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  group("cercle d'équipement (hub radial)", () {
    testWidgets('Moine sans armure : « 1d6+3 » (Arts martiaux)', (
      tester,
    ) async {
      await _pump(
        tester,
        CharacterEquipmentRadialHub(
          detail: _monk(),
          onTapPortrait: () {},
          onTapAdjustHp: () {},
          onTapClasses: () {},
        ),
      );
      expect(find.text('1d6+3'), findsOneWidget);
    });

    testWidgets('Moine en armure : « 1d6 » (Force, Arts martiaux perdus)', (
      tester,
    ) async {
      await _pump(
        tester,
        CharacterEquipmentRadialHub(
          detail: _monk(inventory: const [_quarterstaff, _leather]),
          onTapPortrait: () {},
          onTapAdjustHp: () {},
          onTapClasses: () {},
        ),
      );
      expect(find.text('1d6+3'), findsNothing);
      expect(find.text('1d6'), findsOneWidget);
    });
  });

  group("set d'armes inactif", () {
    testWidgets('Moine, set principal inactif : « Bâton de combat · 1d6+3 »', (
      tester,
    ) async {
      await _pump(
        tester,
        CharacterInactiveWeaponSetRow(
          detail: _monk(activeWeaponSlot: WeaponSlot.secondary),
        ),
      );
      expect(find.text('Bâton de combat'), findsOneWidget);
      expect(find.text('· 1d6+3'), findsOneWidget);
    });
  });

  group('équipement porté', () {
    testWidgets('Moine sans armure : sous-titre « 1d6+3 contondant »', (
      tester,
    ) async {
      await _pump(
        tester,
        CharacterWornEquipmentCard(detail: _monk(), onTapViewBag: () {}),
      );
      expect(find.textContaining('1d6+3 contondant'), findsOneWidget);
    });

    testWidgets('Moine avec bouclier : « 1d6 contondant » (Force)', (
      tester,
    ) async {
      await _pump(
        tester,
        CharacterWornEquipmentCard(
          detail: _monk(inventory: const [_quarterstaff, _shield]),
          onTapViewBag: () {},
        ),
      );
      expect(find.textContaining('1d6+3'), findsNothing);
      expect(find.textContaining('1d6 contondant'), findsOneWidget);
    });
  });

  testWidgets('équipement porté : tap en haut de la 1re ligne, sous « Voir le '
      'sac › » : ouvre l’objet, pas le sac (ticket #416)', (tester) async {
    var bagTaps = 0;
    await _pump(
      tester,
      CharacterWornEquipmentCard(
        detail: _monk(),
        onTapViewBag: () => bagTaps++,
      ),
    );

    final bagLink = tester.getRect(find.byType(SheetCardLink));
    final row = tester.getRect(
      find
          .ancestor(
            of: find.text('Bâton de combat'),
            matching: find.byType(InkWell),
          )
          .first,
    );
    final point = Offset(bagLink.center.dx, row.top + 1);
    expect(row.contains(point), isTrue);
    expect(point.dy - bagLink.center.dy, lessThan(22));
    await tester.tapAt(point);
    await tester.pumpAndSettle();
    expect(bagTaps, 0);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  group('onglet « Personnage » : profil et situation transmis à la carte', () {
    Future<CharacterEquippedWeaponsCard> pumpTab(
      WidgetTester tester,
      CharacterDetail detail, {
      bool readOnly = false,
    }) async {
      tester.view.physicalSize = const Size(420, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: CharacterPersonnageTabBody(
              vitalsDetail: detail,
              onTapPortrait: () {},
              onTapAdjustHp: () {},
              hpActionsDisabled: false,
              onTapEquipment: () {},
              onTapHistory: () {},
              onTapManageSpells: () {},
              readOnly: readOnly,
            ),
          ),
        ),
      );
      return tester.widget<CharacterEquippedWeaponsCard>(
        find.byType(CharacterEquippedWeaponsCard),
      );
    }

    testWidgets('Moine : profil Arts martiaux et états transmis', (
      tester,
    ) async {
      final card = await pumpTab(
        tester,
        _monk(conditions: const [ConditionType.poisoned]),
      );
      expect(card.attackProfile.monkLevel, 1);
      expect(card.attackProfile.hasMartialArts, isTrue);
      expect(card.attackSituation.shieldEquipped, isFalse);
      expect(card.attackSituation.conditions, {ConditionType.poisoned});
    });

    testWidgets('bouclier équipé : situation « bouclier », Arts martiaux '
        'perdus', (tester) async {
      final card = await pumpTab(
        tester,
        _monk(inventory: const [_quarterstaff, _shield]),
      );
      expect(card.attackSituation.shieldEquipped, isTrue);
      expect(card.attackProfile.hasMartialArts, isFalse);
    });

    testWidgets('bouclier transmis avec sa part de la CA et sa maîtrise '
        '(ticket #416), évaluée sur la fiche du propriétaire seulement', (
      tester,
    ) async {
      final detail = _monk(inventory: const [_quarterstaff, _shield]);
      final owner = await pumpTab(tester, detail);
      expect(owner.shields, [
        (item: _shield, armorClassBonus: 2, notProficient: true),
      ]);
      expect(find.text('+2 CA'), findsOneWidget);
      expect(find.text('Non maîtrisé'), findsOneWidget);

      final shared = await pumpTab(tester, detail, readOnly: true);
      expect(shared.shields, [
        (item: _shield, armorClassBonus: 2, notProficient: false),
      ]);
    });

    testWidgets('bouclier non équipé ou armure : aucune ligne de bouclier', (
      tester,
    ) async {
      final card = await pumpTab(
        tester,
        _monk(inventory: const [_quarterstaff, _leather]),
      );
      expect(card.shields, isEmpty);
    });

    testWidgets('armure non maîtrisée (Moine en cuir) : évaluée sur la '
        'fiche du propriétaire, jamais en lecture seule', (tester) async {
      final owner = await pumpTab(
        tester,
        _monk(inventory: const [_quarterstaff, _leather]),
      );
      expect(owner.attackSituation.wearsNonProficientArmor, isTrue);

      final shared = await pumpTab(
        tester,
        _monk(inventory: const [_quarterstaff, _leather]),
        readOnly: true,
      );
      expect(shared.attackSituation.wearsNonProficientArmor, isFalse);
    });
  });
}
