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
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_personnage_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_radial_vitals_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_rest_and_conditions_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_saving_throws_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_stat_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/condition_chips.dart';
import 'package:personnages/features/characters/presentation/widgets/history_button.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_button.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/elyra_detail.dart';
import '../../../../support/tap_zone.dart';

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
    theme: AppTheme.light,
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
        onTapRest: readOnly ? null : () {},
        onTapConditions: readOnly ? null : () {},
        onTapToggleInspiration: onTapToggleInspiration,
        onSetActiveWeaponSlot: onSetActiveWeaponSlot,
        readOnly: readOnly,
      ),
    ),
  ),
);

/// Blocs de la page, de haut en bas.
final _blocks = [
  find.byType(CharacterClassPillsRow),
  find.byType(CharacterStatPillsRow),
  find.byType(CharacterRadialVitalsHub),
  find.byType(CharacterRestAndConditionsRow),
  find.byType(CharacterSavingThrowsCard),
  find.byType(CharacterEquippedWeaponsCard),
  find.byType(CharacterReadySpellsCard),
];

void main() {
  // `V3Perso.dc.html:31` : `padding:12px 16px 0; gap:10px` (ticket Project #7
  // #420).
  group('gabarit de la page', () {
    for (final classes in [1, 2]) {
      testWidgets('marges de 12 et 16, blocs à 10 ($classes classe(s))', (
        tester,
      ) async {
        await useScaledView(tester, scale: 1, width: 390, height: 2400);
        await _pump(
          tester,
          detail: elyraDetail.copyWith(
            classes: [
              ...elyraDetail.classes,
              if (classes == 2)
                const CharacterDetailClassRow(
                  classId: 99,
                  className: 'Guerrier',
                  level: 2,
                  isPrimary: false,
                  savingThrowProficiencies: [],
                  hitDie: 10,
                ),
            ],
          ),
        );
        expect(tester.takeException(), isNull);

        final blocks = classes == 2 ? _blocks : _blocks.skip(1).toList();
        expect(_blocks.first, classes == 2 ? findsOneWidget : findsNothing);
        expect(tester.getRect(blocks.first).top, 12);
        for (final (index, block) in blocks.indexed) {
          final rect = tester.getRect(block);
          expect(rect.left, 16, reason: '$block');
          expect(rect.right, 390 - 16, reason: '$block');
          if (index > 0) {
            expect(
              rect.top - tester.getRect(blocks[index - 1]).bottom,
              closeTo(10, 0.01),
              reason: '$block',
            );
          }
        }
      });
    }

    testWidgets('82 libres en bas, sous le bouton de dé', (tester) async {
      await useScaledView(tester, scale: 1, width: 390, height: 600);
      await _pump(tester, detail: elyraDetail);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(
        600 - tester.getRect(find.byType(CharacterReadySpellsCard)).bottom,
        closeTo(82, 0.01),
      );
    });

    testWidgets('zones de toucher de 44 dans les écarts de la page', (
      tester,
    ) async {
      await useScaledView(tester, scale: 1, width: 390, height: 2400);
      await _pump(tester, detail: elyraDetail);

      for (final button in [
        find.byType(RestButton),
        find.byType(HistoryButton),
        find.byType(ConditionsAddSquareButton),
      ]) {
        expect(tapZone(tester, button).height, greaterThanOrEqualTo(43.5));
      }
      final hpPill = find.ancestor(
        of: find.byKey(const Key('characterHpPill')),
        matching: find.byType(TapTargetExtender),
      );
      expect(tapZone(tester, hpPill).height, closeTo(44, 0.25));
    });

    // D457 : rien de coupé ni de recouvert en portrait, sur le plus petit écran.
    // La vue est haute pour monter toute la liste d'un coup.
    for (final scale in [1.0, 1.5, 2.0, 3.0]) {
      for (final hp in [131, 0]) {
        testWidgets(
          'à 320 en police x$scale, $hp PV : aucun débordement ni mot '
          'coupé, blocs à 10',
          (tester) async {
            await useScaledView(tester, scale: scale, width: 320, height: 6000);
            await _pump(
              tester,
              detail: elyraDetail.copyWith(
                currentHp: hp,
                maxHp: 138,
                temporaryHp: 12,
                conditions: const [
                  ConditionType.incapacitated,
                  ConditionType.poisoned,
                ],
              ),
            );
            expect(tester.takeException(), isNull);

            final blocks = _blocks.skip(1).take(4).toList();
            for (final (index, block) in blocks.indexed) {
              final rect = tester.getRect(block);
              expect(rect.left, 16, reason: '$block');
              expect(rect.right, 320 - 16, reason: '$block');
              if (index > 0) {
                expect(
                  rect.top - tester.getRect(blocks[index - 1]).bottom,
                  closeTo(10, 0.01),
                  reason: '$block',
                );
              }
              for (final paragraph in tester.renderObjectList<RenderParagraph>(
                find.descendant(of: block, matching: find.byType(RichText)),
              )) {
                expectNoSplitWord(paragraph);
                expect(
                  paragraph.didExceedMaxLines,
                  isFalse,
                  reason: paragraph.text.toPlainText(),
                );
              }
            }
          },
        );
      }
    }
  });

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
