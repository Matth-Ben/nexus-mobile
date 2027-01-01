// Tests de widget de `CharacterEquipmentRadialHub` (poupée d'équipement
// radiale de l'onglet "Équip.", ticket Project #7 #370) — vérifie en
// particulier la concordance PIXEL-EXACTE de la position des 6 cercles
// d'équipement avec les 6 cercles de caractéristiques de l'onglet
// "Personnage" (`CharacterRadialVitalsHub`/`character_radial_vitals_hub_test
// .dart`, groupe "écran 320dp" pour le même type de vérification), exigée
// par la spec DA (ticket #366 point 1 : "concordance pixel-exacte déjà
// vérifiée par la DA entre les 6 cercles de Perso et les 6 cercles
// d'Équip.") — réutilise EXACTEMENT [CharacterRadialVitalsHub.outerCircles]
// plutôt qu'une 2e formule de positionnement, voir sa doc de classe.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_circle.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_radial_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_radial_vitals_hub.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/tap_zone.dart';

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

final _fullyEquippedDetail = _baseDetail.copyWith(
  inventory: const [
    CharacterInventoryItem(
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
    ),
    CharacterInventoryItem(
      id: 'inv-armor',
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
    ),
    CharacterInventoryItem(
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
    ),
    CharacterInventoryItem(
      id: 'inv-acc-1',
      itemId: 4,
      name: 'Bottes elfiques',
      category: 'objet_magique',
      quantity: 1,
      equipped: true,
      isAttuned: true,
      isWearableAccessory: true,
    ),
    CharacterInventoryItem(
      id: 'inv-acc-2',
      itemId: 5,
      name: "Anneau de marche sur l'eau",
      category: 'objet_magique',
      quantity: 1,
      equipped: true,
      isWearableAccessory: true,
    ),
  ],
);

Future<void> _pumpAbilityHub(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: CharacterRadialVitalsHub(
            detail: _baseDetail,
            onTapPortrait: () {},
            onTapAdjustHp: () {},
            onTapClasses: () {},
          ),
        ),
      ),
    ),
  );
}

Future<void> _pumpEquipmentHub(
  WidgetTester tester,
  double width, {
  CharacterDetail? detail,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: CharacterEquipmentRadialHub(
            detail: detail ?? _fullyEquippedDetail,
            onTapPortrait: () {},
            onTapAdjustHp: () {},
            onTapClasses: () {},
          ),
        ),
      ),
    ),
  );
}

/// Centres des 6 cercles de caractéristique, dans l'ordre du `Stack`
/// (FOR/DEX/CON/INT/SAG/CHA — même ordre que `_kAbilityOffsets`) — prédicat
/// repris de `character_radial_vitals_hub_test.dart` ("cercle de
/// caractéristique : 66×66").
List<Offset> _abilityCircleCenters(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration! as BoxDecoration).shape == BoxShape.circle &&
        w.constraints == const BoxConstraints.tightFor(width: 66, height: 66),
  );
  return [
    for (final element in tester.widgetList(finder))
      tester.getCenter(find.byWidget(element)),
  ];
}

void main() {
  group('concordance pixel-exacte avec les 6 cercles de caractéristiques', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('à ${width}dp : les 6 cercles sont aux mêmes positions '
          'absolues que les cercles de caractéristique de '
          'CharacterRadialVitalsHub', (tester) async {
        await _pumpAbilityHub(tester, width);
        final abilityCenters = _abilityCircleCenters(tester);
        expect(abilityCenters, hasLength(6));

        await _pumpEquipmentHub(tester, width);
        final equipmentCenters = [
          for (var i = 0; i < 6; i++)
            tester.getCenter(find.byType(CharacterEquipmentCircle).at(i)),
        ];

        for (var i = 0; i < 6; i++) {
          expect(
            equipmentCenters[i].dx,
            closeTo(abilityCenters[i].dx, 0.5),
            reason: 'cercle $i, dx, largeur ${width}dp',
          );
          expect(
            equipmentCenters[i].dy,
            closeTo(abilityCenters[i].dy, 0.5),
            reason: 'cercle $i, dy, largeur ${width}dp',
          );
        }
      });
    }
  });

  testWidgets(
    'bloc central identique (portrait/anneau PV/bulle de niveau/pastille '
    'PV, V3Equip.dc.html:48) : mêmes clés que CharacterRadialVitalsHub',
    (tester) async {
      await _pumpEquipmentHub(tester, 390);

      expect(find.byKey(const Key('characterPortraitTap')), findsOneWidget);
      expect(find.byKey(const Key('characterLevelBubble')), findsOneWidget);
      expect(find.byKey(const Key('characterHpPill')), findsOneWidget);
      expect(find.text('24 / 30 PV'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    },
  );

  // La page d'« Équip. » n'a pas d'hôte : le bloc porte le sien (ticket Project
  // #7 #420).
  testWidgets('médaillon et pastille de PV : zone de toucher de 44 dans le '
      'bloc', (tester) async {
    await _pumpEquipmentHub(tester, 390);

    expect(
      tester.getSize(find.byKey(const Key('characterLevelBubbleTapTarget'))),
      const Size(44, 44),
    );
    final hpPill = find.ancestor(
      of: find.byKey(const Key('characterHpPill')),
      matching: find.byType(TapTargetExtender),
    );
    expect(tapZone(tester, hpPill).height, closeTo(44, 0.25));
  });

  testWidgets('6 cercles occupés : libellés et pastilles attendus', (
    tester,
  ) async {
    await _pumpEquipmentHub(tester, 390);

    expect(find.text('ARME PRINC.'), findsOneWidget);
    // str: 14 -> modificateur +2 (voir `_fullyEquippedDetail`, épée longue
    // = arme de corps à corps sans « finesse »).
    expect(find.text('1d8+2'), findsOneWidget);
    expect(find.text('ARMURE'), findsOneWidget);
    expect(find.text('CA 11'), findsOneWidget);
    expect(find.text('BOUCLIER'), findsOneWidget);
    expect(find.text('+2 CA'), findsOneWidget);
    // Bottes elfiques : harmonisée -> "HARMONISÉ" ; Anneau : non harmonisé
    // -> "ACCESSOIRE" (décision de Matthias du 21/12/2026, jamais
    // "HARMONISÉ" par défaut).
    expect(find.text('HARMONISÉ'), findsOneWidget);
    // Anneau (non harmonisé) ET le 3e cercle accessoire, vide (2 des 5
    // accessoires du catalogue "accessoire" possibles sont portés ici) :
    // les deux portent le libellé "ACCESSOIRE" (décision de Matthias du
    // 21/12/2026 : jamais "HARMONISÉ" par défaut, y compris pour un cercle
    // vide).
    expect(find.text('ACCESSOIRE'), findsNWidgets(2));
    expect(find.text('Libre'), findsOneWidget);
    expect(find.text('Bottes elfiques'), findsOneWidget);
    expect(find.text("Anneau de marche sur l'eau"), findsOneWidget);
  });

  testWidgets('6 cercles vides : libellés fixes conservés, pastille "Libre"', (
    tester,
  ) async {
    await _pumpEquipmentHub(tester, 390, detail: _baseDetail);

    expect(find.text('ARME PRINC.'), findsOneWidget);
    expect(find.text('ARMURE'), findsOneWidget);
    expect(find.text('BOUCLIER'), findsOneWidget);
    expect(find.text('ACCESSOIRE'), findsNWidgets(3));
    expect(find.text('HARMONISÉ'), findsNothing);
    expect(find.text('Libre'), findsNWidgets(6));
  });

  testWidgets(
    'plus de 3 accessoires portés : badge "+N" sur le 3e cercle seulement, '
    'sémantique annonçant le total réel',
    (tester) async {
      final overloaded = _baseDetail.copyWith(
        inventory: [
          for (var i = 0; i < 5; i++)
            CharacterInventoryItem(
              id: 'acc-$i',
              itemId: i,
              name: 'Accessoire $i',
              category: 'objet_magique',
              quantity: 1,
              equipped: true,
              isWearableAccessory: true,
            ),
        ],
      );
      await _pumpEquipmentHub(tester, 390, detail: overloaded);

      expect(find.text('+2'), findsOneWidget);
      expect(
        find.bySemanticsLabel('5 accessoires portés au total'),
        findsOneWidget,
      );
    },
  );
}
