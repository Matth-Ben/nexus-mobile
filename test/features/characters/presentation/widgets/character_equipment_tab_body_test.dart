// Tests de widget de `CharacterEquipmentTabBody` (onglet "Équip.", ticket
// Project #7 #370) — assemblage de la tuile de résumé, de la poupée
// radiale (géométrie couverte par `character_equipment_radial_hub_test
// .dart`), de la rangée du set d'armes inactif et de la carte "ÉQUIPEMENT
// PORTÉ".

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inactive_weapon_set_row.dart';
import 'package:personnages/l10n/app_localizations.dart';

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
  abilityScores: {'str': 14, 'dex': 12, 'con': 14},
);

const _sword = CharacterInventoryItem(
  id: 'inv-sword',
  itemId: 1,
  name: 'Épée longue',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  totalWeight: 1.5,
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
  totalWeight: 2,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'perforant',
    properties: ['munitions'],
  ),
);

const _armor = CharacterInventoryItem(
  id: 'inv-armor',
  itemId: 3,
  name: 'Armure de cuir',
  category: 'armure',
  quantity: 1,
  equipped: true,
  totalWeight: 5,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: 11,
    acDexBonus: 'illimite',
    stealthDisadvantage: true,
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  required CharacterDetail detail,
  VoidCallback? onTapViewBag,
  ValueChanged<WeaponSlot>? onSetActiveWeaponSlot,
}) async {
  tester.view.physicalSize = const Size(390, 1200);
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
          onTapViewBag: onTapViewBag ?? () {},
          onSetActiveWeaponSlot: onSetActiveWeaponSlot,
        ),
      ),
    ),
  );
}

void main() {
  group('tuile de résumé CA/Discrétion/Charge/Harmonisés', () {
    testWidgets('sans équipement : CA par défaut, discrétion normale, '
        'charge à 0, 0/3 harmonisés en textMuted', (tester) async {
      await _pump(tester, detail: _baseDetail);

      expect(find.text('CA'), findsOneWidget);
      expect(find.text('DISCRÉTION'), findsOneWidget);
      expect(find.text('Normale'), findsOneWidget);
      expect(find.text('CHARGE'), findsOneWidget);
      expect(find.text('0 kg'), findsOneWidget);
      expect(find.text('HARMONISÉS'), findsOneWidget);
      expect(find.text('0 / 3'), findsOneWidget);
    });

    testWidgets('une armure avec désavantage en Discrétion équipée : agrégat '
        '"Désavantage" (jamais agrégé avant ce ticket)', (tester) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(inventory: const [_armor]),
      );

      expect(find.text('Désavantage'), findsOneWidget);
    });

    testWidgets('3 objets harmonisés : bordure de la tuile en accentViolet', (
      tester,
    ) async {
      final detail = _baseDetail.copyWith(
        inventory: [
          for (var i = 0; i < 3; i++)
            CharacterInventoryItem(
              id: 'acc-$i',
              itemId: i,
              name: 'Accessoire $i',
              category: 'objet_magique',
              quantity: 1,
              equipped: true,
              isAttuned: true,
            ),
        ],
      );
      await _pump(tester, detail: detail);

      expect(find.text('3 / 3'), findsOneWidget);
      final tile = tester.widget<Container>(
        find
            .ancestor(of: find.text('3 / 3'), matching: find.byType(Container))
            .first,
      );
      final border = (tile.decoration! as BoxDecoration).border! as Border;
      expect(border.top.color, AppColors.accentViolet);
    });
  });

  group('rangée du set d\'armes inactif (action "Échanger")', () {
    testWidgets(
      'set principal actif par défaut : la rangée montre le set '
      'SECONDAIRE, "Échanger" appelle le callback avec WeaponSlot.secondary',
      (tester) async {
        WeaponSlot? swappedTo;
        await _pump(
          tester,
          detail: _baseDetail.copyWith(inventory: const [_sword, _crossbow]),
          onSetActiveWeaponSlot: (slot) => swappedTo = slot,
        );

        expect(find.text('ARME SECONDAIRE'), findsOneWidget);
        // "1d8+1" (dex: 12 -> modificateur +1, arme à distance) — l'arbalète
        // apparaît aussi dans la carte "ÉQUIPEMENT PORTÉ" plus bas (tout objet
        // équipé y est listé), d'où la recherche dans la barre seule.
        final bar = find.byType(CharacterInactiveWeaponSetRow);
        for (final text in ['Arbalète légère', '· 1d8+1']) {
          expect(
            find.descendant(of: bar, matching: find.text(text)),
            findsOneWidget,
          );
        }

        await tester.tap(find.text('Échanger'));

        expect(swappedTo, WeaponSlot.secondary);
      },
    );

    testWidgets('onSetActiveWeaponSlot null (vue partagée/MJ) : masque '
        '"Échanger" sans masquer la rangée', (tester) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(inventory: const [_sword, _crossbow]),
      );

      expect(find.text('ARME SECONDAIRE'), findsOneWidget);
      expect(find.text('Échanger'), findsNothing);
    });

    testWidgets('aucune arme dans le set inactif : message dédié', (
      tester,
    ) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(inventory: const [_sword]),
      );

      expect(find.text('Aucune arme équipée'), findsOneWidget);
    });
  });

  group('carte "ÉQUIPEMENT PORTÉ"', () {
    testWidgets('aucun équipement : message vide', (tester) async {
      await _pump(tester, detail: _baseDetail);

      expect(
        find.text('Aucun équipement porté pour le moment.'),
        findsOneWidget,
      );
    });

    testWidgets('liste chaque objet équipé avec son poids, "Voir le sac ›" '
        'appelle onTapViewBag', (tester) async {
      var tapped = false;
      await _pump(
        tester,
        detail: _baseDetail.copyWith(inventory: const [_sword, _armor]),
        onTapViewBag: () => tapped = true,
      );

      expect(find.text('ÉQUIPEMENT PORTÉ'), findsOneWidget);
      expect(find.text('Épée longue'), findsOneWidget);
      expect(find.text('Armure de cuir'), findsOneWidget);
      expect(find.text('1,5 kg'), findsOneWidget);
      expect(find.text('5 kg'), findsOneWidget);

      await tester.tap(find.text('Voir le sac ›'));

      expect(tapped, isTrue);
    });

    testWidgets('objet harmonisé : pastille "HARMONISÉ" au lieu du poids', (
      tester,
    ) async {
      const attunedRing = CharacterInventoryItem(
        id: 'inv-ring',
        itemId: 9,
        name: 'Anneau de protection',
        category: 'objet_magique',
        quantity: 1,
        equipped: true,
        isAttuned: true,
        totalWeight: 0,
        isWearableAccessory: true,
      );
      await _pump(
        tester,
        detail: _baseDetail.copyWith(inventory: const [attunedRing]),
      );

      // Apparaît 2 fois : la pastille du cercle accessoire de la poupée
      // radiale (nom de l'objet) ET la ligne de la carte "ÉQUIPEMENT
      // PORTÉ" (tout objet équipé y est listé) — les deux affichages sont
      // attendus, pas une régression.
      expect(find.text('Anneau de protection'), findsNWidgets(2));
      // "HARMONISÉ" apparaît aussi 2 fois : le libellé fixe du cercle
      // accessoire occupé par un objet harmonisé ET la pastille de la
      // carte "ÉQUIPEMENT PORTÉ" (`AppLocalizations
      // .characterEquipmentRadialCircleAttunedLabel`, réutilisé aux deux
      // endroits, voir sa doc).
      expect(find.text('HARMONISÉ'), findsNWidgets(2));
    });
  });
}
