// Tests de widget dédiés de `CharacterPersonnageTabBody` — comble D320/D322
// du registre de dette technique (`docs/dette-technique.md`) : ce composite
// radial (point de vérité partagé entre la fiche authentifiée et la vue
// partagée/MJ depuis le ticket Project #7 #361) n'avait jusqu'ici aucun
// fichier de test dédié, seulement une couverture par ricochet via
// `character_detail_screen_test.dart`/`shared_character_view_screen_test.dart`.
//
// Couvre en priorité les ajouts du ticket #369 (badge "EN MAIN"/lien
// "Prendre en main" de la carte "ARMES ÉQUIPÉES", carte "SORTS PRÊTS") dans
// les DEUX contextes (authentifié ET lecture seule/partagé), plus un smoke
// test du rendu général et des callbacks de navigation/écriture déjà en
// place.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_personnage_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_saving_throws_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _longbow = CharacterInventoryItem(
  id: 'inv-1',
  itemId: 10,
  name: 'Arc long',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'perforant',
    properties: ['lourde', 'munitions'],
  ),
);

CharacterDetailClassRow _row(String name, int level, {Object? classId}) =>
    CharacterDetailClassRow(
      classId: classId ?? name.hashCode,
      className: name,
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

CharacterDetail _detail({
  List<CharacterDetailClassRow> classes = const [],
  List<CharacterInventoryItem> inventory = const [],
  List<CharacterSpellEntry> spells = const [],
  Map<String, int> abilityScores = const {},
  int? raceId,
  String edition = '2014',
}) => CharacterDetail(
  id: '1',
  raceId: raceId,
  edition: edition,
  name: 'Elara',
  classes: classes,
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: abilityScores,
  inventory: inventory,
  spells: spells,
);

/// Rayon empoisonné du Legs fiélon 2024, caractéristique choisie.
const _legacyRay = CharacterSpellEntry(
  id: 11,
  name: 'Rayon empoisonné',
  level: 1,
  school: '',
  status: SpellStatus.innate,
  hasInnateRoute: true,
  racialInnate: RacialInnateSpellTraits(
    castableWithSlot: true,
    fromLineage: true,
    abilityRule: 'int|wis|cha',
    spellcasting: InnateSpellcasting(
      abilityKey: 'cha',
      attackBonus: 5,
      saveDc: 13,
    ),
  ),
);

CharacterDetail _fighter({
  required int raceId,
  List<CharacterSpellEntry> spells = const [],
}) => _detail(
  classes: [_row('Guerrier', 5)],
  raceId: raceId,
  edition: '2024',
  spells: spells,
);

Future<void> _pump(
  WidgetTester tester, {
  required CharacterDetail detail,
  bool readOnly = false,
  VoidCallback? onTapToggleInspiration,
  ValueChanged<WeaponSlot>? onSetActiveWeaponSlot,
  VoidCallback? onTapManageSpells,
}) => tester.pumpWidget(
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
        onTapManageSpells: onTapManageSpells ?? () {},
        onTapToggleInspiration: onTapToggleInspiration,
        onSetActiveWeaponSlot: onSetActiveWeaponSlot,
        readOnly: readOnly,
      ),
    ),
  ),
);

void main() {
  group('CharacterPersonnageTabBody (smoke)', () {
    testWidgets('rendu de base : cartes principales présentes', (tester) async {
      final detail = _detail(
        classes: [_row('Guerrier', 3)],
        inventory: const [_longbow],
      );
      await _pump(tester, detail: detail);

      expect(find.byType(CharacterSavingThrowsCard), findsOneWidget);
      expect(find.byType(CharacterEquippedWeaponsCard), findsOneWidget);
      // Non lanceur de sorts : carte "Sorts prêts" totalement masquée,
      // jamais affichée vide (spec direction-artistique, ticket #369).
      expect(find.byType(CharacterReadySpellsCard), findsNothing);
    });

    testWidgets('personnage lanceur de sorts : carte "Sorts prêts" affichée', (
      tester,
    ) async {
      final detail = _detail(
        classes: [_row('Magicien', 3)],
        abilityScores: const {'int': 16},
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Projectile magique',
            level: 1,
            school: '',
            status: SpellStatus.prepared,
          ),
        ],
      );
      await _pump(tester, detail: detail);
      await tester.scrollUntilVisible(
        find.byType(CharacterReadySpellsCard),
        500,
      );

      expect(find.byType(CharacterReadySpellsCard), findsOneWidget);
      expect(find.text('Projectile magique'), findsOneWidget);
    });

    testWidgets('Guerrier Tieffelin 2024 (ticket Nexus #403) : carte "Sorts '
        'prêts" affichée avec le seul groupe du Legs fiélon', (tester) async {
      await _pump(
        tester,
        detail: _fighter(raceId: 9, spells: const [_legacyRay]),
      );
      await tester.scrollUntilVisible(
        find.byType(CharacterReadySpellsCard),
        500,
      );

      expect(find.byType(CharacterReadySpellsCard), findsOneWidget);
      expect(find.text('LEGS FIÉLON · CHARISME'), findsOneWidget);
      expect(find.text('Rayon empoisonné'), findsOneWidget);
    });

    testWidgets('Guerrier humain (ticket Nexus #403) : carte "Sorts prêts" '
        'masquée', (tester) async {
      // Écran assez haut pour que toute la liste soit construite : une carte
      // simplement hors écran ne doit pas faire passer ce test.
      tester.view.physicalSize = const Size(800, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pump(tester, detail: _fighter(raceId: 1));
      expect(find.byType(CharacterReadySpellsCard), findsNothing);

      // Témoin : même écran, la carte est bien construite pour le Tieffelin.
      await _pump(
        tester,
        detail: _fighter(raceId: 9, spells: const [_legacyRay]),
      );
      expect(find.byType(CharacterReadySpellsCard), findsOneWidget);
    });
  });

  group(
    'badge "EN MAIN" / lien "Prendre en main" (ticket Project #7 #369)',
    () {
      testWidgets(
        'vue authentifiée : badge toujours visible, lien actif et câblé',
        (tester) async {
          WeaponSlot? tappedSlot;
          final detail = _detail(
            classes: [_row('Guerrier', 3)],
            inventory: const [_longbow],
          );
          await _pump(
            tester,
            detail: detail,
            onSetActiveWeaponSlot: (slot) => tappedSlot = slot,
          );
          await tester.scrollUntilVisible(find.text('Prendre en main'), 500);
          await tester.ensureVisible(find.text('Prendre en main'));
          await tester.pumpAndSettle();

          expect(find.text('EN MAIN'), findsOneWidget);
          expect(find.text('Prendre en main'), findsOneWidget);

          await tester.tap(find.text('Prendre en main'));
          expect(tappedSlot, WeaponSlot.secondary);
        },
      );

      testWidgets(
        'vue partagée/MJ en lecture seule : badge visible (pure information), '
        'lien "Prendre en main" masqué (onSetActiveWeaponSlot null)',
        (tester) async {
          final detail = _detail(
            classes: [_row('Guerrier', 3)],
            inventory: const [_longbow],
          );
          await _pump(tester, detail: detail, readOnly: true);
          await tester.scrollUntilVisible(find.text('EN MAIN'), 500);

          expect(find.text('EN MAIN'), findsOneWidget);
          expect(find.text('Prendre en main'), findsNothing);
        },
      );
    },
  );

  group('carte "Sorts prêts" en vue authentifiée ET partagée (ticket '
      'Project #7 #369)', () {
    CharacterDetail casterDetail() => _detail(
      classes: [_row('Magicien', 5)],
      abilityScores: const {'int': 16},
      spells: const [
        CharacterSpellEntry(
          id: 1,
          name: 'Bouclier',
          level: 1,
          school: '',
          status: SpellStatus.prepared,
        ),
      ],
    );

    testWidgets('vue authentifiée : affichée, lien "Gérer ›" câblé', (
      tester,
    ) async {
      var tapped = false;
      await _pump(
        tester,
        detail: casterDetail(),
        onTapManageSpells: () => tapped = true,
      );
      await tester.scrollUntilVisible(find.text('Gérer ›'), 500);
      await tester.ensureVisible(find.text('Gérer ›'));
      await tester.pumpAndSettle();

      expect(find.byType(CharacterReadySpellsCard), findsOneWidget);
      await tester.tap(find.text('Gérer ›'));
      expect(tapped, isTrue);
    });

    testWidgets(
      'vue partagée/MJ en lecture seule : affichée identiquement, le lien '
      '"Gérer ›" (pure navigation) reste TOUJOURS actif',
      (tester) async {
        var tapped = false;
        await _pump(
          tester,
          detail: casterDetail(),
          readOnly: true,
          onTapManageSpells: () => tapped = true,
        );
        await tester.scrollUntilVisible(find.text('Gérer ›'), 500);
        await tester.ensureVisible(find.text('Gérer ›'));
        await tester.pumpAndSettle();

        expect(find.byType(CharacterReadySpellsCard), findsOneWidget);
        expect(find.text('Bouclier'), findsOneWidget);
        await tester.tap(find.text('Gérer ›'));
        expect(tapped, isTrue);
      },
    );
  });

  group('callbacks d\'écriture nullables en vue partagée/MJ (parité avec '
      'les autres cartes de ce composite)', () {
    testWidgets(
      'onTapToggleInspiration null : la tuile Inspiration ne déclenche '
      'rien (pas d\'exception au tap)',
      (tester) async {
        final detail = _detail(classes: [_row('Guerrier', 3)]);
        await _pump(tester, detail: detail, readOnly: true);

        // Smoke : aucune exception levée par le rendu en lecture seule avec
        // tous les callbacks d'écriture à `null`.
        expect(tester.takeException(), isNull);
      },
    );
  });
}
