// Cotes de l'onglet Sac (`V3Sac.dc.html`, ticket Project #7 #416, critères 1.6
// de la spec) : vraies polices, thème de l'app, mesures en dp. Le comportement
// (feuilles, filtre, recherche, ajout) est dans
// `character_inventory_tab_body_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/pill_filter_chips.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/sheet_message_card.dart';
import 'package:personnages/core/widgets/sheet_search_field.dart';
import 'package:personnages/core/widgets/stat_tile.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_capacity_gauge.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_header_actions.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';

CharacterInventoryItem _item(
  String name, {
  String? category = 'equipement_general',
  int quantity = 1,
  double? weight,
  bool equipped = false,
  bool attuned = false,
  bool invalid = false,
  bool requiresAttunement = false,
  bool consumable = false,
  bool custom = false,
  String? customKind,
  String? customArmorCategory,
  String? customWeaponRange,
  int magicBonus = 0,
  WeaponSlot? slot,
  CharacterInventoryWeaponProperties? weapon,
  CharacterInventoryArmorProperties? armor,
}) => CharacterInventoryItem(
  id: name,
  itemId: custom ? null : name.hashCode,
  name: name,
  category: custom ? null : category,
  quantity: quantity,
  equipped: equipped,
  totalWeight: weight,
  isAttuned: attuned,
  attunementInvalid: invalid,
  requiresAttunement: requiresAttunement || attuned,
  consumable: consumable,
  customKind: customKind,
  customArmorCategory: customArmorCategory,
  customWeaponRange: customWeaponRange,
  magicBonus: magicBonus,
  weaponSlot: slot,
  weaponProperties: weapon,
  armorProperties: armor,
);

const _hammerStats = CharacterInventoryWeaponProperties(
  damageDice: '1d8',
  damageType: 'contondant',
  properties: ['polyvalente'],
);
const _crossbowStats = CharacterInventoryWeaponProperties(
  damageDice: '1d8',
  damageType: 'perforant',
  properties: ['munitions', 'chargement', 'à deux mains'],
  rangeNormal: 24,
  rangeMax: 96,
);

/// Inventaire de la planche, dans le désordre (l'ordre de la carte « ÉQUIPÉ »
/// est celui de l'app, pas de la requête).
final _planche = [
  _item(
    'Bottes elfiques',
    category: 'objet_magique',
    weight: 0.5,
    equipped: true,
    attuned: true,
  ),
  _item(
    'Arbalète légère',
    category: 'arme',
    weight: 2.5,
    equipped: true,
    slot: WeaponSlot.secondary,
    weapon: _crossbowStats,
  ),
  _item('Potion de soins', quantity: 2, weight: 0.5, consumable: true),
  _item("Carreaux d'arbalète", quantity: 20, weight: 0.75),
  _item('Bouclier', category: 'bouclier', weight: 3, equipped: true),
  _item('Outils de voleur', category: 'outil', weight: 0.5),
  _item('Armure de cuir', category: 'armure', weight: 5, equipped: true),
  _item('Outils de bricoleur', category: 'outil', weight: 5),
  _item(
    "Anneau de marche sur l'eau",
    category: 'objet_magique',
    equipped: true,
    attuned: true,
  ),
  _item(
    'Marteau de guerre',
    category: 'arme',
    weight: 1,
    equipped: true,
    slot: WeaponSlot.principal,
    weapon: _hammerStats,
  ),
  _item("Paquetage d'explorateur", weight: 4),
  _item('Livre de prières', weight: 0.5),
];

/// Magnus des planches : FOR 18, soit 135 kg.
CharacterDetail _detail(
  List<CharacterInventoryItem> inventory, {
  int pp = 0,
  int ep = 0,
  int str = 18,
  List<KnownInfusion> infusions = const [],
}) => CharacterDetail(
  id: 'c1',
  name: 'Magnus',
  // Un Magicien ne maîtrise aucune armure.
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      className: 'Magicien',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 6,
      subclassName: 'Abjuration',
    ),
  ],
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: {'str': str},
  currencyPp: pp,
  currencyGp: 31,
  currencyEp: ep,
  currencySp: 12,
  currencyCp: 40,
  inventory: inventory,
  knownInfusions: infusions,
);

Future<void> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  double width = 390,
  double height = 2400,
  double scale = 1,
  bool readOnly = false,
  bool notProficient = false,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = CharacterInventoryTabController();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Column(
          children: [
            WoodBackHeader(
              title: 'SAC',
              titleContent: const CharacterInventoryHeaderTitle(),
              onBack: () {},
              flushTrailing: true,
              trailing: CharacterInventoryHeaderActions(
                controller: controller,
                showSearch: detail.inventory.isNotEmpty,
                showAdd: !readOnly,
              ),
            ),
            Expanded(
              child: CharacterInventoryTabBody(
                detail: detail,
                controller: controller,
                actionsDisabled: readOnly,
                showArmorProficiencyWarning: notProficient,
                onUseItem: (_) {},
                onToggleItemEquipped: (_) {},
                onRemoveItem: (_) {},
                onAdjustCurrency: (_, _) {},
                onAddInventoryItem: (_, _) {},
                onAddCustomInventoryItem: (
                  name,
                  quantity, {
                  description,
                  damageDice,
                  damageType,
                  properties = const [],
                  enrichment,
                }) {},
                onEquipWeaponToSlot: (_, _) {},
                onAddReward: () {},
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final _equipped = find.byKey(const ValueKey('inventorySectionHeader-equipped'));
final _bag = find.byKey(const ValueKey('inventorySectionHeader-bag'));
final _search = find.byKey(CharacterInventoryHeaderActions.searchKey);
final _add = find.byKey(CharacterInventoryHeaderActions.addKey);

Finder _rowOf(String name) => find.widgetWithText(SheetListRow, name);

Finder _tileOf(String name) =>
    find.descendant(of: _rowOf(name), matching: find.byType(SheetRowIconTile));

SheetListRow _row(WidgetTester tester, String name) =>
    tester.widget<SheetListRow>(_rowOf(name));

/// Pastilles à droite du nom ou dessous, sans les mini-badges du titre.
List<SheetBadge> _badgeWidgetsOf(WidgetTester tester, String name) => [
  for (final widget in _row(tester, name).trailing)
    ?switch (widget) {
      final SheetBadge badge => badge,
      ExcludeSemantics(child: final SheetBadge badge) => badge,
      _ => null,
    },
];

List<String> _badgesOf(WidgetTester tester, String name) => [
  for (final badge in _badgeWidgetsOf(tester, name)) badge.label,
];

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

/// `true` si un doigt posé en [point] atteint le widget trouvé par [target].
bool _hits(WidgetTester tester, Offset point, Finder target) {
  final result = HitTestResult();
  tester.binding.hitTestInView(result, point, tester.view.viewId);
  final box = tester.renderObject(target);
  return result.path.any((HitTestEntry entry) => entry.target == box);
}

void main() {
  setUpAll(loadAppFonts);

  group('cotes de la planche (critères 1.6)', () {
    testWidgets('1. en-tête : titre « SAC », « + » à 25 du bord, loupe à 57, '
        'zones 44×44 contiguës', (tester) async {
      await _pump(tester, _detail(_planche));

      final title = tester.widget<Text>(find.text('SAC'));
      expect(title.style!.fontFamily, 'PressStart2P');
      expect(title.style!.fontSize, 11);
      expect(title.style!.letterSpacing, 0);
      expect(title.style!.color, AppColors.textOnWood);

      Rect glyph(Finder zone) => tester.getRect(
        find.descendant(of: zone, matching: find.byType(SheetGlyphIcon)),
      );
      expect(390 - glyph(_add).center.dx, closeTo(25, 0.5));
      expect(390 - glyph(_search).center.dx, closeTo(57, 0.5));
      expect(glyph(_add).size, const Size.square(18));
      expect(glyph(_search).size, const Size.square(18));
      expect(glyph(_add).center.dy, glyph(_search).center.dy);

      final add = tester.getRect(_add);
      final search = tester.getRect(_search);
      expect(add, Rect.fromLTWH(346, add.top, 44, 44));
      expect(search, Rect.fromLTWH(302, add.top, 44, 44));
      for (final (zone, finder) in [(add, _add), (search, _search)]) {
        final button = find.descendant(
          of: finder,
          matching: find.byType(IconButton),
        );
        for (final point in [
          zone.deflate(0.5).topLeft,
          zone.deflate(0.5).bottomRight,
        ]) {
          expect(_hits(tester, point, button), isTrue, reason: '$point');
        }
      }
      expect(find.byIcon(Icons.filter_list), findsNothing);
    });

    testWidgets('2. tuiles de monnaie : x = 16, 12 sous l’en-tête, 44 de haut, '
        'largeurs égales de 114, écart 8, or seul doré', (tester) async {
      await _pump(tester, _detail(_planche));

      final tiles = find.byType(StatTile);
      expect(tiles, findsNWidgets(3));
      final header = tester.getRect(find.byType(WoodBackHeader));
      final rects = [for (var i = 0; i < 3; i++) tester.getRect(tiles.at(i))];
      expect(rects.first.left, 16);
      expect(rects.first.top - header.bottom, 12);
      expect(rects.last.right, 374);
      for (final rect in rects) {
        expect(rect.height, 44);
        expect(rect.width, closeTo(114, 0.5));
      }
      expect(rects[1].left - rects[0].right, closeTo(8, 0.01));
      expect(rects[2].left - rects[1].right, closeTo(8, 0.01));
      expect(
        [
          for (final tile in tester.widgetList<StatTile>(tiles))
            (tile.label, tile.value, tile.variant),
        ],
        [
          ("PIÈCES D'OR", '31', StatTileVariant.emphasized),
          ("PIÈCES D'ARGENT", '12', StatTileVariant.standard),
          ('PIÈCES DE CUIVRE', '40', StatTileVariant.standard),
        ],
      );
    });

    for (final (pp, ep, rows) in [
      (0, 3, [2, 2]),
      (3, 0, [2, 2]),
      (3, 3, [3, 2]),
    ]) {
      testWidgets(
        '2 bis. platine $pp, électrum $ep : rangées de $rows, chacune '
        'étirée, écart 8',
        (tester) async {
          await _pump(tester, _detail(_planche, pp: pp, ep: ep));
          final tiles = find.byType(StatTile);
          final rects = [
            for (var i = 0; i < tiles.evaluate().length; i++)
              tester.getRect(tiles.at(i)),
          ];
          expect(rects, hasLength(rows[0] + rows[1]));
          final first = rects.sublist(0, rows[0]);
          final second = rects.sublist(rows[0]);
          for (final row in [first, second]) {
            expect(row.first.left, 16);
            expect(row.last.right, closeTo(374, 0.01));
            expect({for (final rect in row) rect.top}, hasLength(1));
          }
          expect(second.first.top - first.first.bottom, 8);
          expect(
            [for (final t in tester.widgetList<StatTile>(tiles)) t.label],
            [
              if (pp > 0) 'PIÈCES DE PLATINE',
              "PIÈCES D'OR",
              if (ep > 0) "PIÈCES D'ÉLECTRUM",
              "PIÈCES D'ARGENT",
              'PIÈCES DE CUIVRE',
            ],
          );
        },
      );
    }

    testWidgets('3. 10 entre tous les blocs, 88 sous le dernier', (
      tester,
    ) async {
      await _pump(tester, _detail(_planche));
      final blocks = [
        tester.getRect(find.byType(StatTile).first),
        tester.getRect(find.byType(CharacterInventoryCapacityGauge)),
        tester.getRect(find.byWidgetPredicate((w) => w is PillFilterChips)),
        tester.getRect(_equipped),
        tester.getRect(_bag),
      ];
      for (var i = 1; i < blocks.length; i++) {
        expect(blocks[i].top - blocks[i - 1].bottom, closeTo(10, 0.01));
      }
      expect(
        tester.widget<ListView>(find.byType(ListView)).padding,
        const EdgeInsets.fromLTRB(16, 0, 16, 88),
      );
    });

    testWidgets('4. charge : 34 de haut, piste de 8 sur toute la largeur '
        'libre, même à 0 %, valeur posée au niveau du bas de la piste', (
      tester,
    ) async {
      Rect track() => tester.getRect(
        find
            .descendant(
              of: find.byType(CharacterInventoryCapacityGauge),
              matching: find.byType(FractionallySizedBox),
            )
            .first,
      );
      Future<void> check(List<CharacterInventoryItem> inventory) async {
        await _pump(tester, _detail(inventory));
        final card = tester.getRect(
          find.byType(CharacterInventoryCapacityGauge),
        );
        expect(card.height, closeTo(34, 0.5));
        final title = tester.getRect(find.text('CHARGE'));
        final value = tester.getRect(find.textContaining('/ 135 kg'));
        final digits = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.textContaining('/ 135 kg'),
            matching: find.byType(RichText),
          ),
        );
        final baseline =
            value.top +
            digits.getDryBaseline(digits.constraints, TextBaseline.alphabetic)!;
        expect(title.left - card.left, 14);
        expect(card.right - value.right, closeTo(14, 0.01));
        // Intérieur de la piste : bordure de 1 en moins de chaque côté.
        final bar = track().inflate(1);
        expect(bar.height, 8);
        expect(bar.left - title.right, closeTo(10, 0.01));
        expect(value.left - bar.right, closeTo(10, 0.01));
        expect(bar.center.dy, closeTo(card.center.dy, 0.5));
        // Planche : ligne de base des chiffres sur le bord bas de la piste.
        expect(baseline, inInclusiveRange(bar.bottom - 0.5, bar.bottom));
      }

      await check(_planche);
      await check(const []);
      expect(
        tester
            .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
            .widthFactor,
        0,
      );
    });

    testWidgets(
      '5. filtres : puce de 21,3, écart 6, styles T7, fondu à droite',
      (tester) async {
        await _pump(tester, _detail(_planche));
        final row = tester.getRect(
          find.byWidgetPredicate((w) => w is PillFilterChips),
        );
        expect(row.height, closeTo(21.3, 1));
        Finder chip(String name) =>
            find.byKey(ValueKey('inventoryFilterChip-$name'));
        final all = tester.getRect(chip('all'));
        final weapons = tester.getRect(chip('weapons'));
        expect(all.left, 16);
        expect(all.height, row.height);
        expect(weapons.left - all.right, 6);

        BoxDecoration decoration(String name) =>
            tester
                    .widget<Container>(
                      find.descendant(
                        of: chip(name),
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration;
        expect(decoration('all').gradient, AppColors.primaryButtonGradient);
        expect(decoration('all').border!.top.color, AppColors.woodLight);
        expect(decoration('all').border!.top.width, 1.5);
        expect(decoration('all').borderRadius, BorderRadius.circular(12));
        expect(decoration('weapons').gradient, isNull);
        expect(decoration('weapons').color, isNull);
        expect(decoration('weapons').border!.top.color, AppColors.dividerMuted);
        expect(
          tester.widget<Text>(find.text('Tout')).style!.color,
          AppColors.woodDark,
        );
        expect(
          tester.widget<Text>(find.text('Armes')).style,
          AppTypography.filterChip,
        );
        expect(
          tester
              .state<PillFilterChipsState<Object?>>(
                find.byWidgetPredicate((w) => w is PillFilterChips),
              )
              .showsEndFade,
          isTrue,
        );

        // Zone de tap : les 10 d'écart, sans agrandir la rangée.
        final weaponsInk = find.descendant(
          of: chip('weapons'),
          matching: find.byType(InkWell),
        );
        for (final point in [
          weapons.topCenter - const Offset(0, 9.5),
          weapons.bottomCenter + const Offset(0, 9.5),
        ]) {
          expect(_hits(tester, point, weaponsInk), isTrue, reason: '$point');
        }
      },
    );

    testWidgets('6 et 8. deux cartes de lignes ; « ÉQUIPÉ » de 6 lignes haute '
        'de 279,5', (tester) async {
      await _pump(tester, _detail(_planche));
      expect(find.byType(SheetListRow), findsNWidgets(12));
      // Charge, ÉQUIPÉ, DANS LE SAC.
      expect(find.byType(SheetCard), findsNWidgets(3));
      for (final card in [_equipped, _bag]) {
        expect(
          find.descendant(of: card, matching: find.byType(SheetListRow)),
          findsNWidgets(6),
        );
        expect(
          find.descendant(of: card, matching: find.text('6 objets')),
          findsOneWidget,
        );
        final box =
            tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: card,
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration;
        expect(box.borderRadius, BorderRadius.circular(8));
        expect(box.border!.top.width, 2);
        expect(tester.getSize(card).height, closeTo(279.5, 2));
        expect(tester.getSize(card).width, 358);
      }
    });

    testWidgets('7 et 9. lignes de 41 (40 pour la dernière), tuile 30×30 à 14 '
        'du bord, texte à 9, pastille ou poids à 14', (tester) async {
      await _pump(tester, _detail(_planche));
      for (final card in [_equipped, _bag]) {
        final rows = find.descendant(
          of: card,
          matching: find.byType(SheetListRow),
        );
        expect(
          [for (var i = 0; i < 6; i++) tester.getSize(rows.at(i)).height],
          [41, 41, 41, 41, 41, 40],
        );
        final edge = tester.getRect(card);
        for (var i = 0; i < 6; i++) {
          final row = tester.widget<SheetListRow>(rows.at(i));
          final tile = tester.getRect(_tileOf(row.title));
          expect(tile.size, const Size.square(30));
          expect(tile.left - edge.left, 14);
          expect(tester.getRect(find.text(row.title)).left - tile.right, 9);
          final end = tester.getRect(find.byWidget(row.trailing.single));
          expect(edge.right - end.right, closeTo(14, 0.01));
        }
      }
    });

    testWidgets('ordre, sous-titres, glyphes, couleurs et pastilles de la '
        'planche', (tester) async {
      await _pump(tester, _detail(_planche));
      List<(String, String?, Object?)> rowsOf(Finder card) => [
        for (final row in tester.widgetList<SheetListRow>(
          find.descendant(of: card, matching: find.byType(SheetListRow)),
        ))
          (
            row.title,
            row.subtitle,
            switch (row.trailing.single) {
              final SheetBadge badge => (badge.label, badge.variant),
              final Text text => text.data,
              _ => null,
            },
          ),
      ];
      const equippedBadge = ('ÉQUIPÉ', SheetBadgeVariant.gold);
      const attunedBadge = ('HARMONISÉ', SheetBadgeVariant.violet);
      expect(rowsOf(_equipped), [
        ('Marteau de guerre', 'Arme · 1 kg', equippedBadge),
        ('Armure de cuir', 'Armure · 5 kg', equippedBadge),
        ('Bouclier', 'Armure · 3 kg', equippedBadge),
        (
          'Arbalète légère',
          'Arme · 2,5 kg',
          ('SET 2', SheetBadgeVariant.outline),
        ),
        ('Bottes elfiques', 'Objet magique · 0,5 kg', attunedBadge),
        ("Anneau de marche sur l'eau", 'Objet magique', attunedBadge),
      ]);
      expect(rowsOf(_bag), [
        ('Potion de soins', 'Consommable · ×2', '0,5 kg'),
        ("Carreaux d'arbalète", 'Divers · ×20', '0,75 kg'),
        ('Outils de voleur', 'Outil · ×1', '0,5 kg'),
        ('Outils de bricoleur', 'Outil · ×1', '5 kg'),
        ("Paquetage d'explorateur", 'Divers · ×1', '4 kg'),
        ('Livre de prières', 'Divers · ×1', '0,5 kg'),
      ]);
      expect(
        tester.widget<Text>(find.text('0,75 kg')).style,
        AppTypography.rowTrailingText,
      );

      for (final (name, glyph, icon, color) in [
        ('Marteau de guerre', SheetGlyph.hammer, null, AppColors.accentBrick),
        ('Armure de cuir', SheetGlyph.tunic, null, AppColors.accentBlue),
        ('Bouclier', SheetGlyph.shield, null, AppColors.accentBlue),
        ('Arbalète légère', SheetGlyph.crossbow, null, AppColors.accentBrick),
        ('Bottes elfiques', null, Icons.auto_awesome, AppColors.accentViolet),
        ('Potion de soins', SheetGlyph.potion, null, AppColors.accentTeal),
        ('Outils de voleur', SheetGlyph.tool, null, AppColors.accentTeal),
        ('Livre de prières', SheetGlyph.bag, null, AppColors.woodMedium),
      ]) {
        final tile = tester.widget<SheetRowIconTile>(_tileOf(name));
        expect(
          (tile.glyph, tile.icon, tile.color),
          (glyph, icon, color),
          reason: name,
        );
        expect(tile.isDashed, isFalse);
      }
    });

    testWidgets('lecteur d’écran : chaque ligne est un bouton qui dit son état '
        'ou son poids', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _detail(_planche));
      for (final (name, end) in [
        ('Marteau de guerre', 'ÉQUIPÉ'),
        ('Arbalète légère', 'SET 2'),
        ('Bottes elfiques', 'HARMONISÉ'),
        ('Livre de prières', '0,5 kg'),
      ]) {
        final node = find.bySemanticsLabel(RegExp('^$name, [\\s\\S]*$end'));
        expect(node, findsOneWidget, reason: name);
        expect(
          tester.getSemantics(node),
          isSemantics(isButton: true, hasTapAction: true),
          reason: name,
        );
      }
      semantics.dispose();
    });

    testWidgets('lecteur d’écran : chaque état est lu une fois, aucun n’est '
        'perdu', (tester) async {
      final semantics = tester.ensureSemantics();
      CharacterInventoryItem weapon(
        String name, {
        WeaponSlot slot = WeaponSlot.principal,
        bool attuned = false,
        bool invalid = false,
        bool equipped = true,
      }) => _item(
        name,
        category: 'arme',
        weight: 1,
        equipped: equipped,
        slot: equipped ? slot : null,
        attuned: attuned,
        invalid: invalid,
        weapon: _hammerStats,
      );
      await _pump(
        tester,
        _detail([
          weapon('Dague'),
          weapon('Épée', attuned: true),
          weapon('Lance', attuned: true, invalid: true),
          weapon('Arc', slot: WeaponSlot.secondary),
          weapon('Fouet', slot: WeaponSlot.secondary, attuned: true),
          weapon(
            'Masse',
            slot: WeaponSlot.secondary,
            attuned: true,
            invalid: true,
          ),
          weapon('Pique', equipped: false, attuned: true),
          weapon('Hache', equipped: false, attuned: true, invalid: true),
        ]),
      );
      const words = ['équipé', 'set 2', 'harmonisé', 'invalide'];
      expect(
        {
          for (final name in [
            'Dague',
            'Épée',
            'Lance',
            'Arc',
            'Fouet',
            'Masse',
            'Pique',
            'Hache',
          ])
            name: [
              for (final word in words)
                word
                    .allMatches(
                      tester.getSemantics(find.text(name)).label.toLowerCase(),
                    )
                    .length,
            ],
        },
        {
          'Dague': [1, 0, 0, 0],
          'Épée': [0, 0, 1, 0],
          'Lance': [0, 0, 0, 1],
          'Arc': [0, 1, 0, 0],
          'Fouet': [0, 1, 1, 0],
          'Masse': [0, 1, 0, 1],
          'Pique': [0, 0, 1, 0],
          'Hache': [0, 0, 0, 1],
        },
      );
      semantics.dispose();
    });

    testWidgets('11. aucun texte en police pixel dans la page', (tester) async {
      await _pump(tester, _detail(_planche));
      // Le titre de l'en-tête seul.
      expect(
        [for (final p in displayParagraphs(tester)) p.text.toPlainText()],
        ['SAC'],
      );
      await _pump(tester, _detail(const []));
      expect(find.text('Inventaire vide'), findsOneWidget);
      expect(displayParagraphs(tester), hasLength(1));
    });
  });

  group('hors planche (tableau 1.3)', () {
    testWidgets(
      '10. non maîtrisé : ligne de 52, note brique, libellé long lu',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(
          tester,
          _detail([
            _item(
              'Harnois',
              category: 'armure',
              weight: 32.5,
              equipped: true,
              armor: const CharacterInventoryArmorProperties(
                acBase: 18,
                acDexBonus: 'aucun',
                stealthDisadvantage: true,
              ),
            ),
            _item('Corde'),
          ]),
          notProficient: true,
        );
        expect(_row(tester, 'Harnois').note, 'Non maîtrisé');
        // Dernière ligne de sa carte : 51.
        expect(tester.getSize(_rowOf('Harnois')).height, closeTo(51, 1));
        expect(
          tester.widget<Text>(find.text('Non maîtrisé')).style!.color,
          AppColors.accentBrick,
        );
        expect(
          find.bySemanticsLabel(
            RegExp('Harnois, Armure, 32,5 kg, non maîtrisé : désavantage'),
          ),
          findsOneWidget,
        );
        semantics.dispose();
      },
    );

    testWidgets('priorité des pastilles : INVALIDE, HARMONISÉ, SET 2, ÉQUIPÉ ; '
        'SET 2 puis l’autre, écart 5', (tester) async {
      CharacterInventoryItem weapon(
        String name, {
        WeaponSlot? slot = WeaponSlot.secondary,
        bool attuned = false,
        bool invalid = false,
        bool equipped = true,
      }) => _item(
        name,
        category: 'arme',
        weight: 1,
        equipped: equipped,
        slot: slot,
        attuned: attuned,
        invalid: invalid,
        weapon: _hammerStats,
      );
      await _pump(
        tester,
        _detail([
          weapon('A', slot: WeaponSlot.principal),
          weapon('B', slot: WeaponSlot.principal, attuned: true),
          weapon('C', slot: WeaponSlot.principal, attuned: true, invalid: true),
          weapon('D'),
          weapon('E', attuned: true),
          weapon('F', attuned: true, invalid: true),
          weapon('G', slot: null),
          weapon('H', slot: null, equipped: false, attuned: true),
          weapon(
            'I',
            slot: null,
            equipped: false,
            attuned: true,
            invalid: true,
          ),
        ]),
      );
      expect(
        {
          for (final name in 'ABCDEFGHI'.split(''))
            name: _badgesOf(tester, name),
        },
        {
          'A': ['ÉQUIPÉ'],
          'B': ['HARMONISÉ'],
          'C': ['INVALIDE'],
          'D': ['SET 2'],
          'E': ['SET 2', 'HARMONISÉ'],
          'F': ['SET 2', 'INVALIDE'],
          'G': ['ÉQUIPÉ'],
          'H': ['HARMONISÉ'],
          'I': ['INVALIDE'],
        },
      );
      final badges = find.descendant(
        of: _rowOf('E'),
        matching: find.byType(SheetBadge),
      );
      expect(
        tester.getRect(badges.at(1)).left - tester.getRect(badges.at(0)).right,
        closeTo(5, 0.01),
      );
      // Dans le sac, la pastille prend la place du poids, qui passe en
      // sous-titre.
      expect(_row(tester, 'H').subtitle, 'Arme · 1d8 · ×1 · 1 kg');
      expect(_row(tester, 'H').trailing, hasLength(1));
      // Brique, et note.
      expect(
        _badgeWidgetsOf(tester, 'C').single.variant,
        SheetBadgeVariant.brick,
      );
      expect(
        _row(tester, 'C').note,
        'Harmonisation invalide · bonus suspendus',
      );
      // Une arme équipée sans set reste avec le set principal.
      expect(
        tester.getRect(_rowOf('G')).top,
        lessThan(tester.getRect(_rowOf('D')).top),
      );
    });

    testWidgets('quantité, poids absent, dé, type de dégâts, CA, à '
        'harmoniser', (tester) async {
      await _pump(
        tester,
        _detail([
          _item(
            'Dague',
            category: 'arme',
            quantity: 2,
            weight: 1,
            equipped: true,
            slot: WeaponSlot.principal,
            weapon: _hammerStats,
          ),
          _item('Hache', category: 'arme', weight: 1, weapon: _hammerStats),
          _item('Corde'),
          _item(
            'Lame de feu',
            custom: true,
            customKind: 'arme',
            weapon: const CharacterInventoryWeaponProperties(
              damageDice: '2d6',
              damageType: 'feu',
              properties: [],
            ),
          ),
          _item(
            'Cotte runique',
            custom: true,
            customKind: 'armure',
            customArmorCategory: 'intermediaire',
            armor: const CharacterInventoryArmorProperties(
              acBase: 15,
              acDexBonus: 'plafonné à +2',
              stealthDisadvantage: false,
            ),
          ),
          _item(
            'Targe',
            custom: true,
            customKind: 'bouclier',
            armor: const CharacterInventoryArmorProperties(
              acBase: 2,
              acDexBonus: 'aucun',
              stealthDisadvantage: false,
            ),
          ),
          _item(
            'Cape',
            category: 'objet_magique',
            weight: 0.5,
            requiresAttunement: true,
          ),
        ]),
      );
      expect(
        {
          for (final row in tester.widgetList<SheetListRow>(
            find.byType(SheetListRow),
          ))
            row.title: row.subtitle,
        },
        {
          'Dague': 'Arme · ×2 · 1 kg',
          'Hache': 'Arme · 1d8 · ×1',
          'Corde': 'Divers · ×1',
          'Lame de feu': 'Arme · 2d6 · feu · ×1',
          'Cotte runique': 'Armure intermédiaire · CA 15 · ×1',
          'Targe': 'Armure · +2 CA · ×1',
          'Cape': 'Objet magique · ×1 · à harmoniser',
        },
      );
      expect(_row(tester, 'Corde').trailing, isEmpty);
      // Dé d'une arme équipée : lu, pas affiché.
      expect(
        _row(tester, 'Dague').semanticsLabel,
        'Dague, Arme, ×2, 1 kg, 1d8',
      );
      expect(
        _row(tester, 'Cape').semanticsLabel,
        'Cape, Objet magique, ×1, harmonisation requise, objet non harmonisé',
      );
    });

    testWidgets('objet personnalisé : tuile pointillée 30×30, dessin et '
        'couleur de son type, « + » sans type reconnu', (tester) async {
      await _pump(
        tester,
        _detail([
          _item(
            'Arc maison',
            custom: true,
            customKind: 'arme',
            customWeaponRange: 'distance',
            weapon: const CharacterInventoryWeaponProperties(
              damageDice: '1d6',
              damageType: null,
              properties: [],
            ),
          ),
          _item(
            'Élixir',
            custom: true,
            customKind: 'consommable',
            consumable: true,
          ),
          _item('Rubis', custom: true, customKind: 'tresor'),
          _item('Orbe', custom: true, customKind: 'autre'),
          _item('Bidule', custom: true),
        ]),
      );
      for (final (name, glyph, icon, color, subtitle) in [
        (
          'Arc maison',
          SheetGlyph.crossbow,
          null,
          AppColors.accentBrick,
          'Arme · 1d6 · ×1',
        ),
        (
          'Élixir',
          SheetGlyph.potion,
          null,
          AppColors.accentTeal,
          'Consommable · ×1',
        ),
        ('Rubis', null, Icons.diamond, AppColors.accentRose, 'Trésor · ×1'),
        (
          'Orbe',
          null,
          Icons.auto_awesome,
          AppColors.accentViolet,
          'Objet personnalisé · ×1',
        ),
        (
          'Bidule',
          null,
          Icons.add,
          AppColors.placeholder,
          'Objet personnalisé · ×1',
        ),
      ]) {
        final tile = tester.widget<SheetRowIconTile>(_tileOf(name));
        expect(
          (tile.isDashed, tile.glyph, tile.icon, tile.color),
          (true, glyph, icon, color),
          reason: name,
        );
        expect(tester.getSize(_tileOf(name)), const Size.square(30));
        expect(_row(tester, name).subtitle, subtitle);
        final painter = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: _tileOf(name),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter)
            .whereType<DashedBorderPainter>()
            .single;
        expect(painter.color, AppColors.placeholder);
        expect(painter.strokeWidth, 2);
        // Icône Material de 14, glyphe de la planche de 17.
        expect(tile.iconSize, icon == null ? 17 : 14, reason: name);
      }
    });

    testWidgets('monture, catégorie inconnue', (tester) async {
      await _pump(
        tester,
        _detail([
          _item('Poney', category: 'monture_vehicule'),
          _item('Chose', category: 'inconnue'),
        ]),
      );
      expect(_row(tester, 'Poney').subtitle, 'Monture/Véhicule · ×1');
      expect(_row(tester, 'Chose').subtitle, 'Équipement · ×1');
      expect(
        [
          for (final name in ['Poney', 'Chose'])
            tester.widget<SheetRowIconTile>(_tileOf(name)).icon,
        ],
        [Icons.pets, Icons.inventory_2_outlined],
      );
    });

    testWidgets('bonus magique et infusion : mini-badges violets collés au '
        'nom, ligne de 41 inchangée, nom de l’infusion lu', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        _detail(
          [_item('Épée +1', category: 'arme', magicBonus: 1), _item('Corde')],
          infusions: const [
            KnownInfusion(
              characterClassOptionId: 'o1',
              name: 'Arme améliorée',
              assignedInventoryItemId: 'Épée +1',
            ),
          ],
        ),
      );
      final row = _rowOf('Épée +1');
      expect(tester.getSize(row).height, 41);
      final badges = find.descendant(
        of: row,
        matching: find.byType(SheetBadge),
      );
      expect(
        [for (final b in tester.widgetList<SheetBadge>(badges)) b.label],
        ['+1', 'Infusion'],
      );
      expect(
        tester.getRect(badges.first).left -
            tester.getRect(find.text('Épée +1')).right,
        closeTo(SheetListRow.titleBadgeGap, 0.1),
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'Infusion : Arme améliorée[\s\S]*Bonus magique \+1'),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('charge de 80 à 100 % prudence, au-delà surcharge : valeur et '
        'message brique, 4 sous la rangée', (tester) async {
      LinearGradient gradient() =>
          (tester
                          .widget<DecoratedBox>(
                            find.descendant(
                              of: find.byType(FractionallySizedBox),
                              matching: find.byType(DecoratedBox),
                            ),
                          )
                          .decoration
                      as BoxDecoration)
                  .gradient!
              as LinearGradient;
      // FOR 10 : 75 kg.
      await _pump(tester, _detail([_item('Sac', weight: 60)], str: 10));
      expect(gradient().colors.first, AppColors.hpCautionStart);
      await _pump(tester, _detail([_item('Sac', weight: 75)], str: 10));
      expect(gradient().colors.first, AppColors.hpCautionStart);
      expect(find.textContaining('Surchargé'), findsNothing);
      await _pump(tester, _detail([_item('Sac', weight: 59)], str: 10));
      expect(gradient().colors.first, AppColors.hpHealthyStart);

      await _pump(tester, _detail([_item('Sac', weight: 76)], str: 10));
      expect(gradient().colors.first, AppColors.hpCriticalStart);
      final value = find.text('76 / 75 kg');
      expect(tester.widget<Text>(value).style!.color, AppColors.accentBrick);
      final warning = find.textContaining('Surchargé');
      expect(tester.widget<Text>(warning).style!.color, AppColors.accentBrick);
      // La rangée finit 1 sous la valeur.
      expect(
        tester.getRect(warning).top - (tester.getRect(value).bottom + 1),
        closeTo(4, 0.5),
      );
      expect(
        find.descendant(of: find.byType(SheetCard), matching: warning),
        findsOneWidget,
      );
    });

    testWidgets('inventaire vide : carte de message, ni filtres ni loupe', (
      tester,
    ) async {
      await _pump(tester, _detail(const []));
      expect(_search, findsNothing);
      expect(_add, findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is PillFilterChips), findsNothing);
      expect(tester.widget<Icon>(find.byIcon(Icons.backpack)).size, 32);
      expect(
        tester.widget<Text>(find.text('Inventaire vide')).style,
        AppTypography.rowTitle,
      );
      final card = tester.getRect(find.byType(SheetCard).last);
      expect(
        card.top -
            tester.getRect(find.byType(CharacterInventoryCapacityGauge)).bottom,
        10,
      );
      expect(card.width, 358);
    });
  });

  group('recherche, cotes (gabarit V3Apt:35-37)', () {
    testWidgets('champ de 34 en premier bloc, focus posé, croix de 44×44', (
      tester,
    ) async {
      await _pump(tester, _detail(_planche));
      await tester.tap(_search);
      await tester.pumpAndSettle();

      final field = tester.getRect(find.byType(SheetSearchField));
      final header = tester.getRect(find.byType(WoodBackHeader));
      expect(field.top - header.bottom, 12);
      expect(field.left, 16);
      expect(field.size, const Size(358, 34));
      expect(
        tester.getRect(find.byType(StatTile).first).top - field.bottom,
        10,
      );
      final glyph = tester.getRect(
        find.descendant(
          of: find.byType(SheetSearchField),
          matching: findSheetGlyph(SheetGlyph.search),
        ),
      );
      expect(glyph.size, const Size.square(14));
      expect(glyph.left - field.left, 12);
      final hint = tester.widget<Text>(find.text('Rechercher un objet'));
      expect(hint.style!.fontSize, 12);
      expect(hint.style!.color, AppColors.placeholder);
      expect(
        tester.getRect(find.text('Rechercher un objet')).left - glyph.right,
        closeTo(8, 0.5),
      );
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );

      final cross = find.ancestor(
        of: findSheetGlyph(SheetGlyph.close),
        matching: find.byType(InkWell),
      );
      final box = tester.getRect(cross);
      final zone = Rect.fromCenter(
        center: box.center,
        width: 44,
        height: 44,
      ).deflate(0.5);
      for (final point in [
        zone.topLeft,
        zone.topRight,
        zone.bottomLeft,
        zone.bottomRight,
      ]) {
        expect(_hits(tester, point, cross), isTrue, reason: '$point');
      }
    });

    testWidgets('sans résultat : message et lien 10/700 à zone de 44', (
      tester,
    ) async {
      await _pump(tester, _detail(_planche));
      await tester.tap(_search);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'licorne');
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('Aucun objet pour « licorne ».')).style,
        AppTypography.rowSubtitle,
      );
      final link = find.byKey(const Key('inventorySearchClear'));
      final rect = tester.getRect(link);
      expect(rect.width, greaterThanOrEqualTo(44));
      final card = tester.getRect(find.byType(SheetMessageCard));
      for (final y in [card.bottom - 44, card.bottom - 0.5]) {
        expect(_hits(tester, Offset(rect.center.dx, y), link), isTrue);
      }
    });
  });

  group('grande police et 320 dp', () {
    final long = [
      _item(
        'Épée longue de la garde royale oubliée',
        category: 'arme',
        weight: 1.5,
        equipped: true,
        attuned: true,
        invalid: true,
        magicBonus: 2,
        slot: WeaponSlot.secondary,
        weapon: _hammerStats,
      ),
      _item(
        'Armure de plates des grands jours',
        category: 'armure',
        weight: 32.5,
        equipped: true,
        requiresAttunement: true,
        armor: const CharacterInventoryArmorProperties(
          acBase: 18,
          acDexBonus: 'aucun',
          stealthDisadvantage: true,
        ),
      ),
      _item("Paquetage d'explorateur", quantity: 12, weight: 240),
    ];

    for (final width in [411.0, 390.0, 320.0]) {
      for (final scale in [1.5, 2.0, 3.0]) {
        testWidgets('12. x$scale sur $width dp : aucun débordement, aucun nom '
            'tronqué, tout reste cliquable', (tester) async {
          await _pump(
            tester,
            _detail(long, pp: 3, ep: 4, str: 10),
            width: width,
            scale: scale,
            height: 6000,
            notProficient: true,
          );
          expect(tester.takeException(), isNull);
          final rows = find.byType(SheetListRow);
          for (var i = 0; i < long.length; i++) {
            final row = tester.widget<SheetListRow>(rows.at(i));
            for (final text in [row.title, row.subtitle!, ?row.note]) {
              final paragraph = _paragraph(tester, text);
              expect(paragraph.didExceedMaxLines, isFalse, reason: text);
            }
            // À x3 sur 320 dp, « d'explorateur » est plus large que la ligne.
            if (width > 320 || scale < 3) {
              expectNoSplitWord(_paragraph(tester, row.title));
            }
            final box = tester.getRect(rows.at(i));
            expect(box.left, 30);
            expect(box.right, width - 30);
          }
          // Jauge sous le titre et la valeur, sur toute la largeur.
          final gauge = tester.getRect(find.byType(FractionallySizedBox));
          expect(gauge.width, width - 32 - 28 - 2);
          expect(
            gauge.top,
            greaterThan(tester.getRect(find.text('CHARGE')).bottom),
          );

          // Chaque ligne, chaque monnaie et le « + » ouvrent leur feuille.
          Future<void> opens(Finder target, Finder content) async {
            await tester.tap(target);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(content, findsOneWidget, reason: '$target');
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
            expect(content, findsNothing, reason: '$target');
          }

          for (final item in long) {
            await opens(find.text(item.name), find.text('Retirer'));
          }
          final tiles = find.byType(StatTile);
          expect(tiles, findsNWidgets(5));
          for (var i = 0; i < 5; i++) {
            await opens(tiles.at(i), find.textContaining('Ajuster les'));
          }
          await opens(_add, find.text('Depuis le catalogue'));

          await tester.tap(_search);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.enterText(find.byType(TextField), 'paquetage');
          await tester.pumpAndSettle();
          expect(rows, findsOneWidget);
          await tester.tap(findSheetGlyph(SheetGlyph.close));
          await tester.pumpAndSettle();
          expect(rows, findsNWidgets(3));
          await tester.enterText(find.byType(TextField), 'zzz');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const Key('inventorySearchClear')));
          await tester.pumpAndSettle();
          expect(rows, findsNWidgets(3));

          final last = find.byKey(const ValueKey('inventoryFilterChip-misc'));
          await tester.ensureVisible(last);
          await tester.pumpAndSettle();
          await tester.tap(last);
          await tester.pumpAndSettle();
          expect(rows, findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('320 dp à x1 : trois tuiles de 90,7, le nom long s’ellipse, sa '
        'pastille reste entière', (tester) async {
      await _pump(tester, _detail(_planche), width: 320);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StatTile).first).width,
        closeTo(90.7, 0.5),
      );
      for (final row in tester.widgetList<SheetListRow>(
        find.byType(SheetListRow),
      )) {
        for (final badge in _badgeWidgetsOf(tester, row.title)) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.byWidget(badge),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: row.title);
        }
      }
    });
  });

  // Arbitrage du 30/12/2026 : empilée si le nom ne tient pas en entier et qu'il
  // lui reste moins de 80 dp x l'échelle de police.
  testWidgets('nom long : la ligne chargée s’empile à 320 dp, pas à 390 ; une '
      'ligne ordinaire garde ses 41 à 320 dp', (tester) async {
    CharacterInventoryItem sword(
      String name, {
      WeaponSlot slot = WeaponSlot.principal,
      bool invalid = false,
      int magicBonus = 0,
    }) => _item(
      name,
      category: 'arme',
      weight: 1.5,
      equipped: true,
      attuned: invalid,
      invalid: invalid,
      magicBonus: magicBonus,
      slot: slot,
      weapon: _hammerStats,
    );
    const loaded = 'Épée longue de la garde royale';
    const ordinary = 'Marteau de guerre de la garde royale';
    final detail = _detail(
      [
        sword(loaded, slot: WeaponSlot.secondary, invalid: true, magicBonus: 3),
        sword(ordinary),
      ],
      infusions: [
        for (final name in [loaded, ordinary])
          KnownInfusion(
            characterClassOptionId: name,
            name: 'Arme améliorée',
            assignedInventoryItemId: name,
          ),
      ],
    );
    bool isStacked(String name) {
      final row = _rowOf(name);
      return tester
              .getRect(
                find.descendant(
                  of: row,
                  matching: find.byWidget(_badgeWidgetsOf(tester, name).first),
                ),
              )
              .top >=
          tester
              .getRect(
                find.descendant(
                  of: row,
                  matching: find.text(_row(tester, name).subtitle!),
                ),
              )
              .bottom;
    }

    for (final (width, stacked) in [(390.0, false), (320.0, true)]) {
      await _pump(tester, detail, width: width);
      expect(tester.takeException(), isNull);
      expect(_badgesOf(tester, loaded), ['SET 2', 'INVALIDE']);
      expect(isStacked(loaded), stacked, reason: '$width');
      expect(_paragraph(tester, loaded).didExceedMaxLines, !stacked);
      expect(_badgesOf(tester, ordinary), ['ÉQUIPÉ']);
      expect(isStacked(ordinary), isFalse, reason: '$width');
      expect(tester.getSize(_rowOf(ordinary)).height, 41);
      for (final label in ['SET 2', 'INVALIDE', 'ÉQUIPÉ', '+3']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.widgetWithText(SheetBadge, label),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: label);
      }
    }
  });

  group('lecture seule', () {
    testWidgets('13. ni « + » ni bouton d’écriture, loupe à la place du « + », '
        'toucher un objet ouvre le détail', (tester) async {
      await _pump(tester, _detail(_planche), readOnly: true);
      expect(_add, findsNothing);
      final glyph = tester.getRect(
        find.descendant(of: _search, matching: find.byType(SheetGlyphIcon)),
      );
      expect(390 - glyph.center.dx, closeTo(25, 0.5));
      expect(tester.getRect(_search).right, 390);
      for (final tile in tester.widgetList<StatTile>(find.byType(StatTile))) {
        expect(tile.onTap, isNull);
      }

      await tester.tap(find.text('Marteau de guerre'));
      await tester.pumpAndSettle();
      // Le panneau de détail, pas la feuille d'actions.
      expect(find.text('Retirer'), findsNothing);
      expect(find.text('MARTEAU DE GUERRE'), findsOneWidget);
      expect(find.text('Infos'), findsNothing);
    });
  });

  testWidgets('100 objets : chaque ligne construite une fois, une carte, '
      'aucune reconstruite au défilement', (tester) async {
    // Constructions de chaque ligne, et de sa disposition (`SheetAutoStack`
    // peut la refaire une fois si le titre manque de place).
    var rowBuilds = 0;
    var layoutBuilds = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is SheetListRow) rowBuilds++;
      if (element.widget.runtimeType.toString() == '_WidthStack') {
        layoutBuilds++;
      }
    };
    final items = [
      for (var i = 0; i < 100; i++)
        _item(
          'Objet numéro $i',
          category: i.isEven ? 'arme' : 'equipement_general',
          weight: 0.1,
          weapon: i.isEven ? _hammerStats : null,
        ),
    ];
    await _pump(tester, _detail(items), height: 844);
    expect((rowBuilds, layoutBuilds), (100, 100));
    expect(find.byType(SheetListRow, skipOffstage: false), findsNWidgets(100));
    expect(find.byType(SheetCard, skipOffstage: false), findsNWidgets(2));

    rowBuilds = layoutBuilds = 0;
    final before = _row(tester, 'Objet numéro 3');
    await tester.fling(find.byType(ListView), const Offset(0, -600), 2000);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_row(tester, 'Objet numéro 3'), same(before));
    expect((rowBuilds, layoutBuilds), (0, 0));
    await tester.drag(find.byType(ListView), const Offset(0, -6000));
    await tester.pumpAndSettle();
    expect(find.text('Objet numéro 99'), findsOneWidget);
    // Dernière ligne au-dessus du bouton de dé.
    expect(
      844 - tester.getRect(_rowOf('Objet numéro 99')).bottom,
      greaterThanOrEqualTo(88),
    );

    // La loupe remonte la page, même quand le haut n'est plus construit.
    await tester.tap(_search);
    await tester.pumpAndSettle();
    expect(find.byType(SheetSearchField), findsOneWidget);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      0,
    );
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );

    // Une frappe qui garde les 100 lignes, le pire cas de la recherche : une
    // construction par ligne, pas plus.
    await tester.enterText(find.byType(TextField), 'objet');
    await tester.pumpAndSettle();
    rowBuilds = layoutBuilds = 0;
    await tester.enterText(find.byType(TextField), 'objet n');
    await tester.pump();
    debugOnRebuildDirtyWidget = null;
    expect(find.byType(SheetListRow, skipOffstage: false), findsNWidgets(100));
    expect((rowBuilds, layoutBuilds), (100, 100));
  });
}
