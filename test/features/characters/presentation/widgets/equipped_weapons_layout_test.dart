// Cotes de la carte « ARMES ÉQUIPÉES » (`V3Perso.dc.html:158-189`) et de la
// barre « ARME SECONDAIRE » (`V3Equip.dc.html:115-123`), ticket Project #7
// #416 : vraies polices, thème de l'app, mesures en dp. Leur comportement
// détaillé est dans `character_equipped_weapons_card_test.dart`,
// `weapon_attack_sheet_test.dart` et `character_equipment_tab_body_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/dice_type_badge.dart';
import 'package:personnages/core/widgets/sheet_action_divider.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/sheet_split_row.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_radial_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inactive_weapon_set_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_worn_equipment_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';

CharacterInventoryItem _weapon(
  String name, {
  String? dice = '1d8',
  String? type = 'contondant',
  List<String> properties = const ['polyvalente'],
  double? range,
  double? rangeMax,
  WeaponSlot slot = WeaponSlot.principal,
  bool hasData = true,
}) => CharacterInventoryItem(
  id: name,
  itemId: name.hashCode,
  name: name,
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: slot,
  weaponProperties: hasData
      ? CharacterInventoryWeaponProperties(
          damageDice: dice,
          damageType: type,
          properties: properties,
          rangeNormal: range,
          rangeMax: rangeMax,
        )
      : null,
);

final _hammer = _weapon('Marteau de guerre');

CharacterInventoryItem _crossbow({
  String name = 'Arbalète légère',
  WeaponSlot slot = WeaponSlot.secondary,
}) => _weapon(
  name,
  type: 'perforant',
  properties: const ['munitions', 'chargement', 'à deux mains'],
  range: 24,
  rangeMax: 96,
  slot: slot,
);

const _shieldItem = CharacterInventoryItem(
  id: 'bouclier',
  itemId: 9,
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

EquippedShield _shield({int? bonus = 2, bool notProficient = false}) =>
    (item: _shieldItem, armorClassBonus: bonus, notProficient: notProficient);

/// Magnus des planches : FOR 18 (+4), DEX 14 (+2), maîtrise +3.
const _scores = {'str': 18, 'dex': 14};

Widget _card({
  List<CharacterInventoryItem>? weapons,
  List<EquippedShield>? shields,
  WeaponSlot activeSlot = WeaponSlot.principal,
  ValueChanged<WeaponSlot>? onSetActiveSlot,
  Map<String, String> infusedItemNames = const {},
  List<String> proficiencies = const ['martiales', 'courantes'],
  bool readOnly = false,
  VoidCallback? onTapEquipment,
}) => CharacterEquippedWeaponsCard(
  weapons: weapons ?? [_hammer, _crossbow()],
  shields: shields ?? [_shield()],
  abilityScores: _scores,
  proficiencyBonus: 3,
  weaponProficiencyNames: proficiencies,
  activeSlot: activeSlot,
  infusedItemNames: infusedItemNames,
  onTapEquipment: onTapEquipment ?? () {},
  onSetActiveSlot: readOnly ? null : onSetActiveSlot ?? (_) {},
);

CharacterDetail _detail(
  List<CharacterInventoryItem> inventory, {
  WeaponSlot activeSlot = WeaponSlot.principal,
}) => CharacterDetail(
  id: 'c1',
  name: 'Magnus',
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      className: 'Guerrier',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['str', 'con'],
      hitDie: 10,
    ),
  ],
  currentHp: 30,
  maxHp: 38,
  temporaryHp: 0,
  abilityScores: _scores,
  weaponProficiencyNames: const ['martiales', 'courantes'],
  inventory: inventory,
  activeWeaponSlot: activeSlot,
);

/// Monte [child] avec les marges de page des planches (16).
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

/// [text] est affiché en entier.
void _expectWhole(WidgetTester tester, String text) {
  final paragraph = _paragraph(tester, text);
  expect(paragraph.didExceedMaxLines, isFalse, reason: text);
  expectNoSplitWord(paragraph);
}

Finder _rowOf(String name) => find.widgetWithText(SheetListRow, name);

SheetGlyph _glyphIn(WidgetTester tester, Finder scope) => tester
    .widget<SheetGlyphIcon>(
      find.descendant(of: scope, matching: find.byType(SheetGlyphIcon)).first,
    )
    .glyph;

/// `true` si un doigt posé en [point] atteint le widget trouvé par [target].
bool _hits(WidgetTester tester, Offset point, Finder target) {
  final result = HitTestResult();
  tester.binding.hitTestInView(result, point, tester.view.viewId);
  final box = tester.renderObject(target);
  return result.path.any((HitTestEntry entry) => entry.target == box);
}

/// Ligne de base de [text] à l'écran.
double _baselineOf(WidgetTester tester, String text) {
  final paragraph = _paragraph(tester, text);
  return paragraph.localToGlobal(Offset.zero).dy +
      paragraph.getDryBaseline(paragraph.constraints, TextBaseline.alphabetic)!;
}

void main() {
  setUpAll(loadAppFonts);

  group('carte « ARMES ÉQUIPÉES », cotes (spec 2.4)', () {
    testWidgets('planche marteau + bouclier + arbalète : ordre, textes, '
        'glyphes, hauteurs', (tester) async {
      await _pump(tester, _card());

      // 1. Lignes et tuiles.
      final rows = find.byType(SheetListRow);
      expect(
        [for (final row in tester.widgetList<SheetListRow>(rows)) row.title],
        ['Marteau de guerre', 'Bouclier', 'Arbalète légère'],
      );
      expect(
        [for (var i = 0; i < 3; i++) tester.getSize(rows.at(i)).height],
        [41, 41, 40],
      );
      for (final (name, glyph, color, subtitle) in [
        (
          'Marteau de guerre',
          SheetGlyph.hammer,
          AppColors.accentBrick,
          'Corps à corps · contondant',
        ),
        (
          'Bouclier',
          SheetGlyph.shield,
          AppColors.accentBlue,
          'Main secondaire',
        ),
        (
          'Arbalète légère',
          SheetGlyph.crossbow,
          AppColors.accentBrick,
          'Distance 24 / 96 m · perforant',
        ),
      ]) {
        final tile = find.descendant(
          of: _rowOf(name),
          matching: find.byType(SheetRowIconTile),
        );
        expect(tester.getSize(tile), const Size.square(30));
        expect(tester.widget<SheetRowIconTile>(tile).color, color);
        expect(_glyphIn(tester, tile), glyph, reason: name);
        expect(
          tester.widget<Text>(find.text(name)).style,
          AppTypography.rowTitle,
        );
        expect(
          tester.widget<Text>(find.text(subtitle)).style,
          AppTypography.rowSubtitle,
        );
        _expectWhole(tester, subtitle);
      }

      // 2. Hauteur de la carte de la planche.
      final card = tester.getRect(find.byType(SheetCard));
      expect(card.height, closeTo(191, 1));
      expect(
        tester.widget<SheetCard>(find.byType(SheetCard)).padding,
        SheetCardPadding.list,
      );

      // 3. Tout ce qui est à droite finit à 14 du bord extérieur.
      for (final finder in [
        find.text('Équipement ›'),
        find.widgetWithText(SheetBadge, 'EN MAIN'),
        find.text('Prendre en main'),
        find.widgetWithText(SheetBadge, '1d8+4'),
        find.widgetWithText(SheetBadge, '+2 CA'),
        find.widgetWithText(SheetBadge, '1d8+2'),
      ]) {
        expect(
          card.right - tester.getRect(finder).right,
          closeTo(14, 0.01),
          reason: '$finder',
        );
      }

      // 4. Pastilles.
      final attack = find.widgetWithText(SheetBadge, '+7');
      final damage = find.widgetWithText(SheetBadge, '1d8+4');
      expect(tester.getRect(damage).left - tester.getRect(attack).right, 5);
      double borderOf(Finder badge) {
        final container = tester.widget<Container>(
          find.descendant(of: badge, matching: find.byType(Container)).first,
        );
        return ((container.decoration! as BoxDecoration).border! as Border)
            .top
            .width;
      }

      expect(borderOf(attack), 1.5);
      expect(borderOf(damage), 1);
      expect(borderOf(find.widgetWithText(SheetBadge, '+2 CA')), 1);

      // 5. « SET PRINCIPAL » : 6 sous l'en-tête, sa marge de 3 s'y fond. Son
      // libellé est centré sur « EN MAIN » ; l'en-tête est à 11 du haut.
      final badgeInHand = tester.getRect(
        find.widgetWithText(SheetBadge, 'EN MAIN'),
      );
      expect(
        badgeInHand.top - tester.getRect(find.text('Équipement ›')).bottom,
        closeTo(6, 0.5),
      );
      // Le set secondaire suit le filet du bouclier, à 3 : le libellé (11)
      // est centré sur « Prendre en main » (12), un demi-point plus bas.
      expect(
        tester.getRect(find.text('SET SECONDAIRE')).top -
            tester.getRect(_rowOf('Bouclier')).bottom,
        3.5,
      );
      expect(
        tester.getRect(find.text('Prendre en main')).top -
            tester.getRect(_rowOf('Bouclier')).bottom,
        3,
      );

      // 6. Plus rien de l'ancien dessin.
      expect(find.byType(SheetActionDivider), findsNothing);
      expect(find.byType(DiceTypeBadge), findsNothing);
      expect(find.byIcon(Icons.info_outline), findsNothing);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
    });

    testWidgets('7. nom ou pastille : jet d’attaque ; tuile : détail', (
      tester,
    ) async {
      await _pump(tester, _card());
      Future<void> close(Finder inside) async {
        Navigator.of(tester.element(inside)).pop();
        await tester.pumpAndSettle();
      }

      for (final target in ['Marteau de guerre', '+7', '1d8+4']) {
        await tester.tap(find.text(target).first);
        await tester.pumpAndSettle();
        final attack = find.text("Bonus d'attaque");
        expect(attack, findsOneWidget, reason: target);
        await close(attack);
      }
      await tester.tap(
        find.descendant(
          of: _rowOf('Marteau de guerre'),
          matching: find.byType(SheetRowIconTile),
        ),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.text('Propriétés'), findsOneWidget);
      expect(find.text("Bonus d'attaque"), findsNothing);
      await close(find.text('Propriétés'));

      // Le bouclier n'a que son détail, tuile comprise.
      await tester.tap(find.text('+2 CA'));
      await tester.pumpAndSettle();
      expect(find.text('BOUCLIER'), findsOneWidget);
    });

    testWidgets('8. zones de tap : tuile 44 × 40 ; « Prendre en main » 44 de '
        'large au moins, 8 au-dessus et 8 au-dessous compris', (tester) async {
      await _pump(tester, _card());
      const key = ValueKey('weaponInfoButton-Marteau de guerre');
      final info = find.byKey(key);
      final row = tester.getRect(_rowOf('Marteau de guerre'));
      final tile = tester.getRect(
        find.descendant(
          of: _rowOf('Marteau de guerre'),
          matching: find.byType(SheetRowIconTile),
        ),
      );
      final zone = Rect.fromLTWH(tile.left - 5, row.top, 44, 40).deflate(0.5);
      for (final point in [
        zone.topLeft,
        zone.topRight,
        zone.bottomLeft,
        zone.bottomRight,
      ]) {
        expect(_hits(tester, point, info), isTrue, reason: '$point');
      }

      final link = find.ancestor(
        of: find.text('Prendre en main'),
        matching: find.byType(InkWell),
      );
      final rect = tester.getRect(link.first);
      expect(rect.width, greaterThanOrEqualTo(44));
      // Arbitrage du 30/12/2026 : la zone mord de 11 sur les lignes voisines.
      for (final point in [
        rect.topCenter - const Offset(0, 8),
        rect.bottomCenter + const Offset(0, 8),
      ]) {
        expect(_hits(tester, point, link.first), isTrue, reason: '$point');
      }
      // Au-delà, elles gardent leur zone.
      for (final point in [
        rect.topCenter - const Offset(0, 12),
        rect.bottomCenter + const Offset(0, 12),
      ]) {
        expect(_hits(tester, point, link.first), isFalse, reason: '$point');
      }
    });

    testWidgets('8 ter. toucher 8 au-dessus ou au-dessous du lien prend le set '
        'en main ; toucher une pastille voisine lance l’attaque', (
      tester,
    ) async {
      final taken = <WeaponSlot>[];
      await _pump(tester, _card(shields: const [], onSetActiveSlot: taken.add));
      final link = tester.getRect(
        find
            .ancestor(
              of: find.text('Prendre en main'),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await tester.tapAt(link.topCenter - const Offset(0, 8));
      await tester.tapAt(link.bottomCenter + const Offset(0, 8));
      expect(taken, [WeaponSlot.secondary, WeaponSlot.secondary]);

      // Pastilles des lignes d'au-dessus et d'au-dessous : jusqu'au bord le
      // plus proche du lien.
      final zone = link.inflate(11);
      for (final name in ['Marteau de guerre', 'Arbalète légère']) {
        final badges = find.descendant(
          of: _rowOf(name),
          matching: find.byType(SheetBadge),
        );
        expect(badges, findsNWidgets(2));
        for (var i = 0; i < 2; i++) {
          final badge = tester.getRect(badges.at(i));
          expect(badge.overlaps(zone), isFalse, reason: '$name $i');
          await tester.tapAt(
            Offset(
              badge.center.dx,
              badge.top > link.top ? badge.top + 1 : badge.bottom - 1,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text("Bonus d'attaque"), findsOneWidget);
          await tester.tapAt(const Offset(195, 5));
          await tester.pumpAndSettle();
        }
      }
      expect(taken, hasLength(2));
    });

    testWidgets(
      '8 quater. set secondaire en main : le bas du lien « Équipement '
      '› » et 3 dp dessous ouvrent Équip., sans changer de set',
      (tester) async {
        var opened = 0;
        final taken = <WeaponSlot>[];
        await _pump(
          tester,
          _card(
            activeSlot: WeaponSlot.secondary,
            onTapEquipment: () => opened++,
            onSetActiveSlot: taken.add,
          ),
        );
        final equipment = tester.getRect(find.text('Équipement ›'));
        final takeInHand = tester.getRect(find.text('Prendre en main'));
        expect(takeInHand.top - equipment.bottom, lessThan(8));
        await tester.tapAt(equipment.bottomCenter - const Offset(0, 0.5));
        await tester.tapAt(equipment.bottomCenter + const Offset(0, 3));
        expect(opened, 2);
        expect(taken, isEmpty);

        // Le lien du set garde son dessin et la ligne du dessous.
        await tester.tap(find.text('Prendre en main'));
        await tester.tapAt(takeInHand.bottomCenter + const Offset(0, 8));
        expect(taken, [WeaponSlot.principal, WeaponSlot.principal]);
        expect(opened, 2);
      },
    );

    testWidgets('8 bis. set secondaire vide : « Prendre en main » prend 44 de '
        'haut là où rien n’est cliquable', (tester) async {
      await _pump(
        tester,
        _card(weapons: const [], activeSlot: WeaponSlot.secondary),
      );
      // Set principal vide, inactif : seul son message est dessous.
      final link = find.ancestor(
        of: find.text('Prendre en main'),
        matching: find.byType(InkWell),
      );
      final rect = tester.getRect(link.first);
      expect(
        _hits(tester, rect.center + const Offset(0, 21), link.first),
        isTrue,
      );
    });

    testWidgets('9. set secondaire actif : bouclier et « EN MAIN » passent '
        'sous « SET SECONDAIRE », lien sur « SET PRINCIPAL »', (tester) async {
      WeaponSlot? taken;
      await _pump(
        tester,
        _card(
          activeSlot: WeaponSlot.secondary,
          onSetActiveSlot: (slot) => taken = slot,
        ),
      );
      double centerOf(String text) => tester.getCenter(find.text(text)).dy;
      final secondary = centerOf('SET SECONDAIRE');
      expect(centerOf('SET PRINCIPAL'), lessThan(secondary));
      expect(centerOf('Bouclier'), greaterThan(centerOf('Arbalète légère')));
      expect(centerOf('Arbalète légère'), greaterThan(secondary));
      expect(centerOf('EN MAIN'), closeTo(secondary, 1));
      expect(
        centerOf('Prendre en main'),
        closeTo(centerOf('SET PRINCIPAL'), 1),
      );
      // Dernière ligne de la carte : le bouclier, sans filet.
      expect(tester.getSize(_rowOf('Arbalète légère')).height, 41);
      expect(tester.getSize(_rowOf('Bouclier')).height, 40);
      await tester.tap(find.text('Prendre en main'));
      expect(taken, WeaponSlot.principal);
    });

    for (final width in [320.0, 390.0]) {
      for (final scale in [2.0, 3.0]) {
        testWidgets('10. x$scale sur ${width.toInt()} dp : aucun débordement, '
            'nom, attaque et dégâts entiers', (tester) async {
          await _pump(
            tester,
            _card(
              shields: [_shield(notProficient: true)],
              infusedItemNames: const {'Marteau de guerre': 'Arme améliorée'},
            ),
            width: width,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          for (final text in [
            'Marteau de guerre',
            '+7',
            '1d8+4',
            'Infusion',
            'Bouclier',
            '+2 CA',
            'Non maîtrisé',
            'Arbalète légère',
            '1d8+2',
            'EN MAIN',
            'Prendre en main',
          ]) {
            _expectWhole(tester, text);
          }
          // Badge et lien des sets sous leur libellé, calés à gauche, à 4.
          final label = tester.getRect(find.text('SET PRINCIPAL'));
          final badge = tester.getRect(
            find.widgetWithText(SheetBadge, 'EN MAIN'),
          );
          expect(badge.left, label.left);
          expect(badge.top - label.bottom, 4);
        });
      }
    }

    testWidgets('arme infusée sur 320 dp : une ligne à x1, empilée à x1.3', (
      tester,
    ) async {
      for (final (scale, stacked) in [(1.0, false), (1.3, true)]) {
        await _pump(
          tester,
          _card(
            infusedItemNames: const {'Marteau de guerre': 'Arme améliorée'},
          ),
          width: 320,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        final row = _rowOf('Marteau de guerre');
        final subtitle = tester.getRect(
          find.text('Corps à corps · contondant'),
        );
        expect(
          tester.getRect(find.text('+7')).top >= subtitle.bottom,
          stacked,
          reason: 'x$scale',
        );
        if (stacked) {
          _expectWhole(tester, 'Marteau de guerre');
        } else {
          expect(tester.getSize(row).height, 41);
        }
        for (final text in ['+7', '1d8+4', 'Infusion']) {
          _expectWhole(tester, text);
        }
      }
    });

    testWidgets('320 dp à x1 : le nom tient, seul le sous-titre long '
        's’ellipse', (tester) async {
      await _pump(tester, _card(), width: 320);
      expect(tester.takeException(), isNull);
      for (final text in ['Marteau de guerre', '+7', '1d8+4', '1d8+2']) {
        _expectWhole(tester, text);
      }
      expect(
        _paragraph(tester, 'Distance 24 / 96 m · perforant').didExceedMaxLines,
        isTrue,
      );
    });
  });

  group('carte « ARMES ÉQUIPÉES », hors planche (spec 2.2)', () {
    testWidgets('sous-titre d’une arme à distance selon sa portée, arme de '
        'lancer au corps à corps', (tester) async {
      for (final (weapon, subtitle) in [
        (
          _weapon(
            'Arc',
            type: 'perforant',
            properties: const ['munitions'],
            range: 24,
          ),
          'Distance 24 m · perforant',
        ),
        (
          _weapon('Arc', type: 'perforant', properties: const ['munitions']),
          'Distance · perforant',
        ),
        (
          _weapon(
            'Hachette',
            type: 'tranchant',
            properties: const ['lancer', 'légère'],
            range: 6,
            rangeMax: 18,
          ),
          'Corps à corps · tranchant',
        ),
      ]) {
        await _pump(tester, _card(weapons: [weapon]));
        expect(find.text(subtitle), findsOneWidget);
      }
    });

    testWidgets('arme sans données : « Arme », aucune pastille, la tuile et la '
        'ligne ouvrent le détail', (tester) async {
      await _pump(
        tester,
        _card(weapons: [_weapon('Relique', hasData: false)], shields: const []),
      );
      expect(find.text('Arme'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SheetListRow),
          matching: find.byType(SheetBadge),
        ),
        findsNothing,
      );
      await tester.tap(find.byType(SheetRowIconTile), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('RELIQUE'), findsOneWidget);
    });

    testWidgets('maîtrise non évaluée : note textMuted, lue avec la ligne', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final custom = CharacterInventoryItem(
        id: 'perso',
        name: 'Lame solaire',
        quantity: 1,
        equipped: true,
        customKind: 'arme',
        weaponProperties: const CharacterInventoryWeaponProperties(
          damageDice: '1d8',
          damageType: 'radiant',
          properties: [],
        ),
      );
      await _pump(tester, _card(weapons: [custom], shields: const []));
      final note = find.text('Maîtrise non évaluée');
      expect(
        tester.widget<Text>(note).style,
        AppTypography.rowNote.copyWith(color: AppColors.textMuted),
      );
      expect(tester.getSize(_rowOf('Lame solaire')).height, 52);
      expect(
        find.bySemanticsLabel(RegExp('Lame solaire.*Maîtrise non évaluée')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('bouclier non maîtrisé : note accentBrick, libellé long lu ; '
        'part de CA inconnue : pas de pastille', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _card(shields: [_shield(bonus: null, notProficient: true)]),
      );
      expect(
        tester.widget<Text>(find.text('Non maîtrisé')).style,
        AppTypography.rowNote.copyWith(color: AppColors.accentBrick),
      );
      expect(
        find.descendant(
          of: _rowOf('Bouclier'),
          matching: find.byType(SheetBadge),
        ),
        findsNothing,
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('fr'));
      expect(
        tester.getSemantics(find.text('Bouclier')).label,
        'Bouclier, Main secondaire, '
        '${l10n.characterInventoryItemCardNotProficientSemantics}',
      );
      handle.dispose();
    });

    testWidgets('bouclier infusé : mini-badge, nom de l’infusion lu et dans le '
        'détail', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _card(
          shields: [_shield(bonus: 3)],
          infusedItemNames: const {'bouclier': 'Défense améliorée'},
        ),
      );
      expect(find.text('+3 CA'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Bouclier')).label,
        'Bouclier, Main secondaire, Infusion : Défense améliorée\n+3 CA',
      );
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      expect(find.text('Défense améliorée'), findsOneWidget);
      handle.dispose();
    });

    testWidgets(
      'set actif avec le bouclier seul : pas de message de set vide ; '
      'l’autre set vide le montre, à 5 du haut',
      (tester) async {
        await _pump(tester, _card(weapons: const []));
        final message = find.text('Aucune arme dans ce set.');
        expect(message, findsOneWidget);
        expect(tester.widget<Text>(message).style, AppTypography.rowSubtitle);
        expect(
          tester.getRect(message).top,
          greaterThan(tester.getRect(find.text('SET SECONDAIRE')).bottom),
        );
        expect(find.text('Aucune arme équipée'), findsNothing);
        // 5 sous le message, 4 de la carte, 2 de bordure.
        expect(
          tester.getRect(find.byType(SheetCard)).bottom -
              tester.getRect(message).bottom,
          closeTo(11, 0.01),
        );
      },
    );

    testWidgets('lecture seule : « EN MAIN » et le lien vers Équip. restent, '
        '« Prendre en main » non', (tester) async {
      await _pump(tester, _card(readOnly: true));
      expect(find.text('EN MAIN'), findsOneWidget);
      expect(find.text('Équipement ›'), findsOneWidget);
      expect(find.text('Prendre en main'), findsNothing);
    });

    testWidgets('lecteur d’écran : « Prendre en main » et la tuile sont des '
        'boutons à part, avec une action', (tester) async {
      final handle = tester.ensureSemantics();
      WeaponSlot? taken;
      await _pump(tester, _card(onSetActiveSlot: (slot) => taken = slot));
      final link = find.semantics.byLabel('Prendre en main');
      expect(
        link.evaluate().single,
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(link.evaluate().single.isMergedIntoParent, isFalse);
      tester.semantics.tap(link);
      expect(taken, WeaponSlot.secondary);

      final info = tester.getSemantics(
        find.byTooltip('Détails : Marteau de guerre'),
      );
      expect(
        info,
        isSemantics(
          tooltip: 'Détails : Marteau de guerre',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(info.isMergedIntoParent, isFalse);
      handle.dispose();
    });
  });

  group('barre « ARME SECONDAIRE » (spec 3.4)', () {
    final bar = find.byType(CharacterInactiveWeaponSetRow);

    Finder disc() => find
        .descendant(
          of: bar,
          matching: find.byWidgetPredicate(
            (widget) => widget is SizedBox && widget.width == 32,
          ),
        )
        .first;

    Widget row(
      List<CharacterInventoryItem> inventory, {
      ValueChanged<WeaponSlot>? onSwap,
      WeaponSlot activeSlot = WeaponSlot.principal,
    }) => CharacterInactiveWeaponSetRow(
      detail: _detail(inventory, activeSlot: activeSlot),
      onSwap: onSwap,
    );

    testWidgets('1 et 2. 44 de haut dans tous les cas, rond de 32 à 6 des '
        'bords, rayon 20', (tester) async {
      for (final (name, inventory, readOnly) in [
        ('une arme', [_hammer, _crossbow()], false),
        ('set vide', [_hammer], false),
        ('deux armes', [_crossbow(), _crossbow(name: 'Dague')], false),
        ('lecture seule', [_hammer, _crossbow()], true),
        ('lecture seule, vide', [_hammer], true),
      ]) {
        await _pump(tester, row(inventory, onSwap: readOnly ? null : (_) {}));
        final outer = tester.getRect(bar);
        expect(outer.height, closeTo(44, 0.5), reason: name);
        final circle = tester.getRect(disc());
        expect(circle.size, const Size.square(32), reason: name);
        expect(circle.left - outer.left, 6, reason: name);
        expect(circle.top - outer.top, closeTo(6, 0.25), reason: name);
        expect(outer.bottom - circle.bottom, closeTo(6, 0.25), reason: name);
      }
      final decoration =
          tester
                  .widget<Container>(
                    find
                        .descendant(of: bar, matching: find.byType(Container))
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.color, AppColors.parchmentCard);
      expect(decoration.borderRadius, BorderRadius.circular(20));
      expect(
        decoration.border,
        Border.all(color: AppColors.woodLight, width: 2),
      );
      // Lecture seule : 12 à droite du texte, 2 de bordure.
      expect(
        tester.getRect(bar).right -
            tester
                .getRect(
                  find.descendant(of: bar, matching: find.byType(Expanded)),
                )
                .right,
        14,
      );
    });

    testWidgets('3. bouton de 26, rayon 13, à 8 du bord, zone de tap de 44 '
        'de haut', (tester) async {
      final swaps = <WeaponSlot>[];
      await _pump(tester, row([_hammer, _crossbow()], onSwap: swaps.add));
      final outer = tester.getRect(bar);
      final button = find.ancestor(
        of: find.text('Échanger'),
        matching: find.byType(InkWell),
      );
      final rect = tester.getRect(button);
      expect(rect.height, closeTo(26, 0.5));
      expect(outer.right - rect.right, 8);
      expect(
        tester.widget<InkWell>(button).borderRadius,
        BorderRadius.circular(13),
      );
      expect(
        tester.widget<Text>(find.text('Échanger')).style,
        AppTypography.filterChip,
      );
      final icon = tester.getRect(
        find.descendant(of: button, matching: find.byType(SheetGlyphIcon)),
      );
      expect(icon.size, const Size.square(12));
      expect(icon.left - rect.left, 12.5);
      expect(tester.getRect(find.text('Échanger')).left - icon.right, 5);

      await tester.tapAt(Offset(rect.center.dx, outer.top + 0.5));
      await tester.tapAt(Offset(rect.center.dx, outer.bottom - 0.5));
      expect(swaps, [WeaponSlot.secondary, WeaponSlot.secondary]);
      // Hors du bouton, la barre ne fait rien.
      await tester.tapAt(outer.centerLeft + const Offset(20, 0));
      await tester.tap(find.text('Arbalète légère'));
      expect(swaps, hasLength(2));
    });

    testWidgets('4. 10 avant et après la barre dans l’onglet « Équip. »', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: CharacterEquipmentTabBody(
              detail: _detail([_hammer, _crossbow()]),
              onTapPortrait: () {},
              onTapAdjustHp: () {},
              hpActionsDisabled: false,
              onTapViewBag: () {},
              onSetActiveWeaponSlot: (_) {},
            ),
          ),
        ),
      );
      final rect = tester.getRect(bar);
      expect(
        rect.top -
            tester.getRect(find.byType(CharacterEquipmentRadialHub)).bottom,
        10,
      );
      expect(
        tester.getRect(find.byType(CharacterWornEquipmentCard)).top -
            rect.bottom,
        10,
      );
    });

    testWidgets(
      '5. nom et dégâts : deux styles, à une espace l’un de l’autre ; '
      'à 320 dp seul le nom s’ellipse',
      (tester) async {
        await _pump(tester, row([_hammer, _crossbow()], onSwap: (_) {}));
        final name = find.text('Arbalète légère');
        final damage = find.text('· 1d8+2');
        expect(
          tester.widget<Text>(find.text('ARME SECONDAIRE')).style,
          AppTypography.weaponBarLabel,
        );
        expect(tester.widget<Text>(name).style, AppTypography.weaponBarName);
        expect(
          tester.widget<Text>(damage).style,
          AppTypography.weaponBarDamage,
        );
        final space = TextPainter(
          text: TextSpan(text: '\u00A0', style: AppTypography.weaponBarName),
          textDirection: TextDirection.ltr,
        )..layout();
        addTearDown(space.dispose);
        expect(
          tester.getRect(damage).left - tester.getRect(name).right,
          closeTo(space.width, 0.05),
        );
        expect(
          find.descendant(of: bar, matching: find.byType(SheetSplitRow)),
          findsOneWidget,
        );
        expect(
          _baselineOf(tester, '· 1d8+2'),
          closeTo(_baselineOf(tester, 'Arbalète légère'), 0.01),
        );

        const long = 'Arbalète lourde de la garde royale';
        await _pump(
          tester,
          row([_hammer, _crossbow(name: long)], onSwap: (_) {}),
          width: 320,
        );
        expect(tester.takeException(), isNull);
        expect(_paragraph(tester, long).didExceedMaxLines, isTrue);
        _expectWhole(tester, '· 1d8+2');
        _expectWhole(tester, 'Échanger');
        // Plus de 80 dp pour le nom : la barre garde ses 44.
        expect(tester.getSize(bar).height, closeTo(44, 0.5));
      },
    );

    testWidgets(
      '5 bis. moins de 80 dp x l’échelle pour un nom coupé : la barre '
      's’empile avant x1.5 ; un nom court reste sur une ligne',
      (tester) async {
        for (final (name, stacked) in [
          ('Arbalète lourde de la garde', true),
          ('Arc', false),
        ]) {
          await _pump(
            tester,
            row([_hammer, _crossbow(name: name)], onSwap: (_) {}),
            width: 320,
            scale: 1.3,
          );
          expect(tester.takeException(), isNull);
          expect(
            tester.getRect(find.text('Échanger')).top >=
                tester.getRect(find.text(name)).bottom,
            stacked,
            reason: name,
          );
          for (final text in [name, '· 1d8+2', 'Échanger']) {
            _expectWhole(tester, text);
          }
        }
      },
    );

    testWidgets('6. le glyphe suit le type d’arme ; set vide : marteau '
        'placeholder dans un rond pointillé sans fond', (tester) async {
      await _pump(tester, row([_hammer, _crossbow()]));
      expect(_glyphIn(tester, disc()), SheetGlyph.crossbow);
      final icon = tester.widget<SheetGlyphIcon>(
        find.descendant(of: disc(), matching: find.byType(SheetGlyphIcon)),
      );
      expect(icon.size, 17);
      expect(icon.color, AppColors.textSecondary);

      await _pump(
        tester,
        row([_hammer, _crossbow()], activeSlot: WeaponSlot.secondary),
      );
      expect(find.text('ARME PRINCIPALE'), findsOneWidget);
      expect(find.text('Marteau de guerre'), findsOneWidget);
      expect(_glyphIn(tester, disc()), SheetGlyph.hammer);

      await _pump(tester, row([_hammer], onSwap: (_) {}));
      final empty = tester.widget<SheetGlyphIcon>(
        find.descendant(of: disc(), matching: find.byType(SheetGlyphIcon)),
      );
      expect(empty.glyph, SheetGlyph.hammer);
      expect(empty.color, AppColors.placeholder);
      final dashed = tester
          .widgetList<CustomPaint>(
            find.descendant(of: disc(), matching: find.byType(CustomPaint)),
          )
          .map((paint) => paint.painter)
          .whereType<DashedBorderPainter>()
          .single;
      expect(dashed.color, AppColors.placeholder);
      expect(dashed.strokeWidth, 1.5);
      expect(
        tester.widget<Text>(find.text('Aucune arme équipée')).style,
        AppTypography.weaponBarName.copyWith(color: AppColors.textMuted),
      );
      expect(find.text('Échanger'), findsOneWidget);
    });

    testWidgets('deux armes : nombre, glyphe de la première, sans dégâts ; '
        'arme sans dé : nom seul', (tester) async {
      await _pump(
        tester,
        row([_crossbow(), _weapon('Dague', slot: WeaponSlot.secondary)]),
      );
      expect(find.text('2 armes équipées'), findsOneWidget);
      expect(_glyphIn(tester, disc()), SheetGlyph.crossbow);
      expect(find.textContaining('·'), findsNothing);

      await _pump(
        tester,
        row([
          _weapon(
            'Filet',
            dice: null,
            type: null,
            properties: const ['lancer'],
            slot: WeaponSlot.secondary,
          ),
        ]),
      );
      expect(find.text('Filet'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    for (final scale in [1.5, 2.0, 3.0]) {
      testWidgets('7. x$scale sur 320 dp : aucun débordement, dégâts sous le '
          'nom, « Échanger » entier, dessous à droite, cliquable', (
        tester,
      ) async {
        WeaponSlot? swapped;
        await _pump(
          tester,
          row([_hammer, _crossbow()], onSwap: (slot) => swapped = slot),
          width: 320,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        final outer = tester.getRect(bar);
        final circle = tester.getRect(disc());
        expect(circle.size, const Size.square(32));
        expect(circle.top - outer.top, 6);
        final name = tester.getRect(find.text('Arbalète légère'));
        final damage = tester.getRect(find.text('· 1d8+2'));
        expect(damage.top, name.bottom);
        for (final text in ['Arbalète légère', '· 1d8+2', 'Échanger']) {
          _expectWhole(tester, text);
        }
        final button = tester.getRect(
          find.ancestor(
            of: find.text('Échanger'),
            matching: find.byType(InkWell),
          ),
        );
        expect(button.top - damage.bottom, closeTo(4, 0.01));
        expect(outer.right - button.right, 8);
        await tester.tap(find.text('Échanger'));
        expect(swapped, WeaponSlot.secondary);
      });
    }

    testWidgets('lecteur d’écran : la barre se lit d’un bloc, « Échanger » est '
        'un bouton à part qui agit (D412)', (tester) async {
      final handle = tester.ensureSemantics();
      WeaponSlot? swapped;
      await _pump(
        tester,
        row([_hammer, _crossbow()], onSwap: (slot) => swapped = slot),
      );
      expect(
        tester.getSemantics(find.text('Arbalète légère')).label,
        'ARME SECONDAIRE\nArbalète légère\n1d8+2',
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('fr'));
      final button = find.semantics.byLabel(
        l10n.characterInactiveWeaponSetRowSwapSemantics('ARME SECONDAIRE'),
      );
      expect(
        button.evaluate().single,
        isSemantics(isButton: true, hasTapAction: true),
      );
      tester.semantics.tap(button);
      expect(swapped, WeaponSlot.secondary);
      handle.dispose();
    });
  });
}
