// En-tête bois (`V3Perso.dc.html:20-29`, ticket Project #7 #419) : cotes, zones
// de toucher, trait peint par-dessus la page, grande police.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/wood_back_button.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/core/widgets/wood_header_icon_button.dart';
import 'package:personnages/core/widgets/wood_header_surface.dart';

import '../../support/sheet_glyph_finders.dart';
import 'display_scale_helpers.dart';

/// Barre d'état des planches (390×844) : leur « 50 » est cet inset plus 3.
const double _statusBar = 47;

final _back = find.byKey(WoodBackButton.buttonKey);
final _header = find.byType(WoodBackHeader);
const _pageKey = Key('page');

Future<void> _pump(
  WidgetTester tester,
  WoodBackHeader header, {
  double width = 390,
  double height = 844,
  double scale = 1,
  List<Widget>? page,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: height);
  tester.view
    ..viewPadding = const FakeViewPadding(top: _statusBar)
    ..padding = const FakeViewPadding(top: _statusBar);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: WoodHeaderColumn(
          children: [
            header,
            ...?page,
            if (page == null)
              const Expanded(
                child: ColoredBox(
                  key: _pageKey,
                  color: AppColors.goldEnd,
                  child: SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

Rect _glyph(WidgetTester tester, Finder button) => tester.getRect(
  find.descendant(of: button, matching: find.byType(SheetGlyphIcon)),
);

void main() {
  testWidgets('sans trailing : titre affiché, retour fonctionnel', (
    tester,
  ) async {
    var backTapped = false;
    await _pump(
      tester,
      WoodBackHeader(title: 'FICHE', onBack: () => backTapped = true),
    );

    expect(find.text('FICHE'), findsOneWidget);
    await tester.tap(_back);
    expect(backTapped, isTrue);
  });

  testWidgets(
    'cotes d\'un onglet : 3 + 28 + 11, trait de 3, retour de 20 à 16, '
    'titre à 48, dernière icône de 18 centrée à 25 du bord',
    (tester) async {
      await _pump(
        tester,
        WoodBackHeader(
          title: 'APTITUDES',
          onBack: () {},
          trailing: WoodHeaderIconButton(
            glyph: SheetGlyph.search,
            tooltip: 'Rechercher',
            onPressed: () {},
          ),
        ),
      );

      expect(
        tester.getRect(_header),
        const Rect.fromLTRB(0, 0, 390, _statusBar + 45),
      );
      final back = _glyph(tester, _back);
      expect(
        tester
            .widget<SheetGlyphIcon>(
              find.descendant(of: _back, matching: find.byType(SheetGlyphIcon)),
            )
            .glyph,
        SheetGlyph.back,
      );
      // Centré sur les 28 du titre, qui commencent à 50.
      expect(back, const Rect.fromLTWH(16, 54, 20, 20));

      final title = tester.getRect(find.text('APTITUDES'));
      expect(title.left, 48);
      expect(title.top, 50 + 9);
      expect(title.height, 11);
      final style = tester.widget<Text>(find.text('APTITUDES')).style!;
      expect(style.fontFamily, 'PressStart2P');
      expect(style.fontSize, 11);
      expect(style.letterSpacing, 0);
      expect(style.color, AppColors.textOnWood);

      final search = _glyph(tester, findWoodHeaderButton(SheetGlyph.search));
      expect(search.size, const Size.square(18));
      expect(search.center, Offset(390 - 25, back.center.dy));
      expect(
        find.descendant(of: _header, matching: find.byType(Icon)),
        findsNothing,
      );
    },
  );

  testWidgets('bois et trait : couleurs de la planche, trait compris dans la '
      'boîte', (tester) async {
    await _pump(tester, WoodBackHeader(title: 'SORTS', onBack: () {}));

    final decoration =
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(WoodHeaderSurface),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;
    expect(decoration.color, AppColors.woodMedium);
    expect(
      decoration.border,
      const Border(bottom: BorderSide(color: AppColors.woodDark, width: 3)),
    );
  });

  testWidgets('la page commence sous le bois et passe sous le trait : ses '
      'marges se comptent depuis le bois', (tester) async {
    await _pump(tester, WoodBackHeader(title: 'SORTS', onBack: () {}));

    // 89 = bas du bois des planches, avant leur ombre de 3.
    expect(
      tester.getRect(find.byKey(_pageKey)),
      const Rect.fromLTRB(0, 89, 390, 844),
    );
    // Le trait se touche avant la page…
    final result = HitTestResult();
    tester.binding.hitTestInView(
      result,
      const Offset(200, 90.5),
      tester.view.viewId,
    );
    final page = tester.renderObject(find.byKey(_pageKey));
    expect(result.path.any((entry) => entry.target == page), isFalse);

    // … et se voit par-dessus elle.
    final boundary = find
        .ancestor(of: _header, matching: find.byType(RepaintBoundary))
        .first;
    await tester.runAsync(() async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(boundary)
          .toImage();
      final pixels = (await image.toByteData())!.buffer.asUint8List();
      Color colorAt(int x, int y) {
        final index = (y * image.width + x) * 4;
        return Color.fromARGB(
          pixels[index + 3],
          pixels[index],
          pixels[index + 1],
          pixels[index + 2],
        );
      }

      expect(colorAt(200, 88), AppColors.woodMedium);
      for (final y in [89, 90, 91]) {
        expect(colorAt(200, y), AppColors.woodDark, reason: '$y');
      }
      expect(colorAt(200, 92), AppColors.goldEnd);
      image.dispose();
    });
  });

  testWidgets(
    'zones de toucher : 48 pour le retour, 44 par icône, sur toute la '
    'hauteur et sans recouvrement',
    (tester) async {
      final taps = <String>[];
      await _pump(
        tester,
        WoodBackHeader(
          title: 'SAC',
          onBack: () => taps.add('retour'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WoodHeaderIconButton(
                glyph: SheetGlyph.search,
                glyphRight: WoodHeaderIconButton.innerGlyphRight,
                onPressed: () => taps.add('loupe'),
              ),
              WoodHeaderIconButton(
                glyph: SheetGlyph.plus,
                onPressed: () => taps.add('plus'),
              ),
            ],
          ),
        ),
      );

      const top = _statusBar;
      const zones = {
        'retour': Rect.fromLTRB(0, top, 48, top + 45),
        'loupe': Rect.fromLTRB(302, top, 346, top + 45),
        'plus': Rect.fromLTRB(346, top, 390, top + 45),
      };
      expect(tester.getRect(_back), zones['retour']);
      expect(
        tester.getRect(findWoodHeaderButton(SheetGlyph.search)),
        zones['loupe'],
      );
      expect(
        tester.getRect(findWoodHeaderButton(SheetGlyph.plus)),
        zones['plus'],
      );
      for (final MapEntry(key: name, value: zone) in zones.entries) {
        taps.clear();
        final inside = zone.deflate(0.5);
        for (final point in [
          inside.topLeft,
          inside.topRight,
          inside.bottomLeft,
          inside.bottomRight,
        ]) {
          await tester.tapAt(point);
        }
        expect(taps, List.filled(4, name));
      }
    },
  );

  testWidgets('icône Material sans planche : même taille et même place', (
    tester,
  ) async {
    var left = false;
    await _pump(
      tester,
      WoodBackHeader(
        title: 'GROUPE',
        onBack: () {},
        trailing: WoodHeaderIconButton.material(
          icon: Icons.logout,
          onPressed: () => left = true,
        ),
      ),
    );

    final icon = tester.getRect(find.byIcon(Icons.logout));
    expect(icon.size, const Size.square(18));
    expect(icon.center.dx, 390 - 25);
    await tester.tap(find.byIcon(Icons.logout));
    expect(left, isTrue);
  });

  testWidgets(
    'avec titleContent : remplace le titre par défaut à la même position, '
    'title reste l\'étiquette d\'accessibilité du bandeau',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      await _pump(
        tester,
        WoodBackHeader(
          title: 'FICHE',
          onBack: () {},
          titleContent: const Text('Halltesse Ambrelune'),
        ),
      );

      expect(find.text('Halltesse Ambrelune'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Halltesse Ambrelune')).dx, 48);
      expect(find.text('FICHE'), findsNothing);
      expect(find.bySemanticsLabel('FICHE'), findsOneWidget);
      semanticsHandle.dispose();
    },
  );

  testWidgets('bottom : suite du bandeau au-dessus d\'un seul trait', (
    tester,
  ) async {
    await _pump(
      tester,
      WoodBackHeader(
        title: 'PROFIL',
        onBack: () {},
        bottom: const SizedBox(key: Key('identité'), height: 100),
      ),
    );

    final identity = tester.getRect(find.byKey(const Key('identité')));
    expect(identity.top, tester.getRect(_back).bottom);
    expect(tester.getRect(_header).bottom, identity.bottom + 3);
    expect(tester.getRect(find.byKey(_pageKey)).top, identity.bottom);
    expect(find.byType(WoodHeaderSurface), findsOneWidget);
  });

  testWidgets('lecteur d\'écran : l\'en-tête d\'abord, même devant un bandeau '
      'court posé juste dessous', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      WoodBackHeader(
        title: 'SAC',
        onBack: () {},
        trailing: WoodHeaderIconButton(
          glyph: SheetGlyph.search,
          tooltip: 'Rechercher',
          onPressed: () {},
        ),
      ),
      page: const [
        Align(alignment: Alignment.centerLeft, child: Text('Hors ligne.')),
        Expanded(child: Text('Contenu')),
      ],
    );

    expect(
      [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty || node.tooltip.isNotEmpty)
            node.label.isEmpty ? node.tooltip : node.label,
      ],
      ['SAC', 'Rechercher', 'Hors ligne.', 'Contenu'],
    );
    handle.dispose();
  });

  group('grande police', () {
    const long = 'PARAMÈTRES DU GROUPE';

    testWidgets('taille normale : une ligne, même trop longue', (tester) async {
      await _pump(
        tester,
        WoodBackHeader(title: 'LES GARDIENS DE LA FORÊT', onBack: () {}),
        width: 320,
      );
      expect(tester.getSize(_header).height, _statusBar + 45);
    });

    for (final scale in [1.5, 2.0, 3.0]) {
      testWidgets('320×568, x$scale : deux lignes plafonnées à x1,3, aucun mot '
          'coupé, retour et icône touchables', (tester) async {
        final taps = <String>[];
        await _pump(
          tester,
          WoodBackHeader(
            title: long,
            onBack: () => taps.add('retour'),
            trailing: WoodHeaderIconButton(
              glyph: SheetGlyph.search,
              onPressed: () => taps.add('loupe'),
            ),
          ),
          width: 320,
          height: 568,
          scale: scale,
        );

        expect(expectDisplayTextSane(tester, maxFactor: 1.3), 1);
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(long), matching: find.byType(RichText)),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        // Interligne de 1,5 entre les deux lignes seulement.
        expect(paragraph.size.height, closeTo(14.3 * 2.5, 1));
        for (final zone in [
          tester.getRect(_back),
          tester.getRect(findWoodHeaderButton(SheetGlyph.search)),
        ]) {
          expect(zone.height, tester.getSize(_header).height - _statusBar);
          await tester.tapAt(zone.deflate(0.5).bottomCenter);
        }
        expect(taps, ['retour', 'loupe']);
      });
    }
  });
}
