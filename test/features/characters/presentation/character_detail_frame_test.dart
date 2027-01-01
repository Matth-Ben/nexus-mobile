// Cadre de la fiche entière (`V3Perso.dc.html:20-29` et `268-292`, ticket
// Project #7 #419) : en-tête, barre d'onglets et bouton du dé ensemble, avec le
// personnage des planches et les vraies polices.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/wood_back_button.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_detail_tab_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../core/widgets/display_scale_helpers.dart';
import '../../../support/elyra_detail.dart';
import '../../../support/fake_slot_repository.dart';
import '../../../support/sheet_glyph_finders.dart';

const double _statusBar = 47;

final _header = find.byType(WoodBackHeader);
final _bar = find.byType(BottomTabBar<CharacterDetailTab>);

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  double statusBar = _statusBar,
  CharacterDetail? detail,
}) async {
  await useScaledView(
    tester,
    scale: scale,
    width: size.width,
    height: size.height,
  );
  tester.view
    ..viewPadding = FakeViewPadding(top: statusBar)
    ..padding = FakeViewPadding(top: statusBar);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        characterRepositoryProvider.overrideWithValue(
          FakeSlotRepository(detail ?? elyraDetail),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: const CharacterDetailScreen(characterId: '1'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, CharacterDetailTab tab) async {
  await tester.tap(
    find.descendant(of: _bar, matching: find.byType(InkWell)).at(tab.index),
  );
  await tester.pumpAndSettle();
}

/// Bouton atteint par chaque point de l'en-tête, hors barre d'état, relevé tous
/// les dp : `null` quand aucun ne l'est, échec quand deux le sont.
Map<Offset, String?> _headerZones(
  WidgetTester tester,
  Map<String, Finder> buttons,
) {
  final targets = {
    for (final MapEntry(key: name, value: button) in buttons.entries)
      name: tester.renderObject(
        find.descendant(of: button, matching: find.byType(InkWell)).first,
      ),
  };
  final header = tester.getRect(_header);
  final zones = <Offset, String?>{};
  for (var y = _statusBar + 0.5; y < header.bottom; y++) {
    for (var x = 0.5; x < header.right; x++) {
      final path = tester.hitTestOnBinding(Offset(x, y)).path;
      final hit = [
        for (final MapEntry(key: name, value: target) in targets.entries)
          if (path.any((entry) => _isIn(entry.target, target))) name,
      ];
      expect(hit.length, lessThan(2), reason: '($x, $y) : $hit');
      zones[Offset(x, y)] = hit.firstOrNull;
    }
  }
  return zones;
}

/// [target] est [ancestor] ou l'un de ses descendants.
bool _isIn(Object target, RenderObject ancestor) {
  RenderObject? node = target is RenderObject ? target : null;
  while (node != null && node != ancestor) {
    node = node.parent;
  }
  return node != null;
}

/// Zones de toucher, de gauche à droite : toute la hauteur de l'en-tête, sans
/// trou ni recouvrement.
Map<String, (double, double)> _columns(Map<Offset, String?> zones) {
  final columns = <String, (double, double)>{};
  final byColumn = <double, Set<String?>>{};
  for (final MapEntry(key: point, value: name) in zones.entries) {
    byColumn.putIfAbsent(point.dx, () => {}).add(name);
  }
  for (final MapEntry(key: x, value: names) in byColumn.entries) {
    expect(names, hasLength(1), reason: 'colonne $x : $names');
    final name = names.single;
    if (name == null) continue;
    final (left, right) = columns[name] ?? (x - 0.5, x - 0.5);
    expect(right, x - 0.5, reason: '$name : zone en deux morceaux');
    columns[name] = (left, x + 0.5);
  }
  return columns;
}

Rect _glyphOf(WidgetTester tester, SheetGlyph glyph) => tester.getRect(
  find.descendant(of: _header, matching: findSheetGlyph(glyph)),
);

void main() {
  testWidgets('« Perso » : en-tête de 50,4 sous la barre d\'état, retour à 16, '
      'nom et sous-titre à 48, icônes de 18 écartées de 14', (tester) async {
    await _pump(tester);

    final header = tester.getRect(_header);
    // 3 + nom + 2 + sous-titre + 11 + trait de 3.
    expect(header.height - _statusBar, closeTo(50.4, 1));

    final back = _glyphOf(tester, SheetGlyph.back);
    expect(back.left, 16);
    expect(back.size, const Size.square(20));

    final name = tester.getRect(
      find.descendant(of: _header, matching: find.text('Elyra Forgeciel')),
    );
    final subtitle = tester.getRect(
      find.text('Aasimar · Artificier · Niveau 5'),
    );
    expect(name.left, 48);
    expect(name.top, _statusBar + 3);
    expect(subtitle.left, 48);
    expect(subtitle.top - name.bottom, closeTo(2, 0.01));
    expect(header.bottom - 3 - subtitle.bottom, closeTo(11, 0.01));

    final icons = [
      for (final glyph in [SheetGlyph.info, SheetGlyph.link, SheetGlyph.more])
        _glyphOf(tester, glyph),
    ];
    expect([for (final icon in icons) icon.center.dx], [301, 333, 365]);
    for (final icon in icons) {
      expect(icon.size, const Size.square(18));
      expect(icon.center.dy, closeTo(back.center.dy, 0.01));
    }
  });

  testWidgets('« Perso » : zones de toucher de 48, 44, 32 et 44, sur toute la '
      'hauteur et sans recouvrement', (tester) async {
    await _pump(tester);

    final zones = _headerZones(tester, {
      'retour': find.byKey(WoodBackButton.buttonKey),
      'infos': findWoodHeaderButton(SheetGlyph.info),
      'partage': findWoodHeaderButton(SheetGlyph.link),
      'menu': find.descendant(
        of: _header,
        matching: find.byWidgetPredicate((w) => w is PopupMenuButton),
      ),
    });
    expect(_columns(zones), {
      'retour': (0.0, 48.0),
      'infos': (270.0, 314.0),
      'partage': (314.0, 346.0),
      'menu': (346.0, 390.0),
    });
  });

  testWidgets('« Sac » : zones de toucher de 48, 44 et 44, sur toute la '
      'hauteur et sans recouvrement', (tester) async {
    await _pump(tester);
    await _openTab(tester, CharacterDetailTab.inventory);

    expect(tester.getSize(_header).height, _statusBar + 45);
    final zones = _headerZones(tester, {
      'retour': find.byKey(WoodBackButton.buttonKey),
      'loupe': findWoodHeaderButton(SheetGlyph.search),
      'ajout': findWoodHeaderButton(SheetGlyph.plus),
    });
    expect(_columns(zones), {
      'retour': (0.0, 48.0),
      'loupe': (302.0, 346.0),
      'ajout': (346.0, 390.0),
    });
  });

  testWidgets('bouton du dé : 50, à 14 du bord droit et 16 au-dessus du trait, '
      'sur les cinq onglets', (tester) async {
    await _pump(tester);

    for (final tab in CharacterDetailTab.values) {
      await _openTab(tester, tab);
      final button = tester.getRect(find.byType(FreeDiceRollButton));
      expect(button.size, const Size.square(50), reason: '$tab');
      expect(390 - button.right, 14, reason: '$tab');
      expect(tester.getRect(_bar).top - button.bottom, 16, reason: '$tab');
    }
  });

  group('grande police, 320×568', () {
    for (final scale in [1.0, 1.5, 2.0, 3.0]) {
      testWidgets('x$scale : cinq onglets sans débordement, libellés entiers, '
          'boutons de l\'en-tête touchables', (tester) async {
        await _pump(
          tester,
          size: const Size(320, 568),
          scale: scale,
          statusBar: 20,
        );

        for (final tab in CharacterDetailTab.values) {
          await _openTab(tester, tab);
          expect(tester.takeException(), isNull, reason: '$tab');

          final labels = find.descendant(
            of: _bar,
            matching: find.byType(RichText),
          );
          expect(labels, findsNWidgets(CharacterDetailTab.values.length));
          for (final label in labels.evaluate()) {
            final paragraph = label.renderObject! as RenderParagraph;
            expect(paragraph.didExceedMaxLines, isFalse, reason: '$tab');
            expectNoSplitWord(paragraph);
          }

          final header = tester.getRect(_header);
          final back = tester.getRect(find.byKey(WoodBackButton.buttonKey));
          expect(back, Rect.fromLTRB(0, 20, 48, header.bottom));
          final title = find.descendant(
            of: _header,
            matching: find.byType(RichText),
          );
          for (final text in title.evaluate()) {
            final box = tester.getRect(find.byWidget(text.widget));
            expect(box.left, greaterThanOrEqualTo(back.right));
            expect(box.top, greaterThanOrEqualTo(23));
            expect(box.bottom, lessThanOrEqualTo(header.bottom - 14 + 0.01));
          }
          // La page garde la plus grande part de l'écran.
          expect(
            tester.getRect(_bar).top - header.bottom,
            greaterThan(568 * 0.6),
            reason: '$tab',
          );
        }
      });
    }
  });
}
