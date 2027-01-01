// Messages de l'app (`MainActionsRapides.dc.html:104-108`, ticket Project #7
// #419) : habillage du thème, marges internes, action en pixel 8, très grande
// police, et place au-dessus d'un pied fixe. Sur les vrais écrans : voir
// `test/system_bars_screens_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';
import 'package:personnages/core/widgets/display_text.dart';
import 'package:personnages/core/widgets/footer_scroll_view.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/snack_bar_aware_scaffold_messenger.dart';
import 'package:personnages/core/widgets/snack_bar_footer.dart';
import 'package:personnages/core/widgets/undo_snack_bar.dart';

import '../../support/system_bar_checks.dart';
import 'display_scale_helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  late BuildContext page;
  late int undone;
  setUp(() => undone = 0);

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    Widget? home,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            SnackBarAwareScaffoldMessenger(child: child!),
        home: Builder(
          builder: (context) {
            page = context;
            return home ?? const Scaffold(body: SizedBox.expand());
          },
        ),
      ),
    );
  }

  Future<void> show(WidgetTester tester, String message) async {
    ScaffoldMessenger.of(page).showSnackBar(SnackBar(content: Text(message)));
    await tester.pumpAndSettle();
  }

  Future<void> showUndo(WidgetTester tester, String message) async {
    showUndoSnackBar(
      page,
      message: message,
      undoLabel: 'Annuler',
      announcement: message,
      onUndo: () => undone++,
    );
    await tester.pumpAndSettle();
  }

  Material material(WidgetTester tester) => tester.widget<Material>(_box);

  testWidgets('habillage de la planche, sans rien demander à l\'appel', (
    tester,
  ) async {
    await pump(tester);
    await show(tester, 'Groupe renommé.');

    final box = tester.getRect(_box);
    expect(box.left, 18);
    expect(box.right, 390 - 18);
    expect(box.bottom, 844 - 10);
    expect(material(tester).color, const Color(0xFF2B1A10));
    expect(
      (material(tester).shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(6),
    );
    expect(material(tester).elevation, 4);

    final text = tester.getRect(find.text('Groupe renommé.'));
    expect(text.topLeft - box.topLeft, const Offset(14, 12));
    expect(box.bottom - text.bottom, 12);
    final style = tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Groupe renommé.'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;
    expect(style.fontSize, 12);
    expect(style.fontFamily, 'WorkSans');
    expect(style.color, const Color(0xFFF3E6C8));
  });

  testWidgets('action en pixel 8, en or, à 14 du bord, cible de 44', (
    tester,
  ) async {
    await pump(tester);
    await showUndo(tester, 'Halltesse Ambrelune archivée');

    final box = tester.getRect(_box);
    final label = tester.widget<DisplayText>(
      find.widgetWithText(DisplayText, 'ANNULER'),
    );
    expect(label.style!.fontSize, 8);
    expect(label.style!.fontFamily, 'PressStart2P');
    expect(label.style!.letterSpacing, 0);
    expect(label.style!.height, 1);
    expect(label.style!.color, const Color(0xFFE6B73A));
    expect(tester.getRect(find.text('ANNULER')).right, box.right - 14);
    expect(
      tester.getRect(find.text('Halltesse Ambrelune archivée')).left,
      box.left + 14,
    );
    expect(box.height, 44);
    expect(tester.getSize(find.byType(InkWell)).height, 44);
  });

  testWidgets('le message reste annoncé par son propre nœud', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await show(tester, 'Groupe renommé.');
    final node = tester.getSemantics(find.text('Groupe renommé.'));
    expect(node.label, 'Groupe renommé.');
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });

  const long =
      'Email de confirmation envoyé. Vérifie ta boîte de réception pour '
      'finaliser le changement, puis reviens ici.';

  for (final scale in [1.0, 1.5, 2.0, 3.0]) {
    testWidgets('320x568 x$scale, texte long et action : rien de coupé, action '
        'sous le doigt', (tester) async {
      await pump(tester, size: const Size(320, 568), scale: scale);
      await showUndo(tester, long);
      expect(tester.takeException(), isNull);

      final box = tester.getRect(_box);
      final text = tester.getRect(find.text(long));
      final action = tester.getRect(find.byType(InkWell));
      expect(box.top, greaterThanOrEqualTo(0));
      expect(box.contains(text.topLeft), isTrue);
      expect(text.bottom, lessThanOrEqualTo(box.bottom));
      expect(text.overlaps(action), isFalse);
      expect(text.left, box.left + 14);
      expect(tester.getRect(find.text('ANNULER')).right, box.right - 14);
      expect(action.height, greaterThanOrEqualTo(44));
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.descendant(of: _box, matching: find.byType(RichText)),
      )) {
        expect(paragraph.didExceedMaxLines, isFalse);
        expectNoSplitWord(paragraph);
      }
      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  // La place retirée est celle qui est prise, sans reste : le message va jusqu'à
  // la barre d'état.
  for (final (name, bottom, home) in [
    ('sans rien en bas', 48, const Scaffold(body: SizedBox.expand())),
    (
      'avec barre d\'onglets et bouton du dé',
      48 + 57 + 66,
      Scaffold(
        body: const SizedBox.expand(),
        bottomNavigationBar: BottomTabBar<int>(
          options: const [
            BottomTabBarOption(
              value: 0,
              icon: SheetGlyph.hammer,
              label: 'PERSO',
            ),
          ],
          value: 0,
          onChanged: (_) {},
        ),
        floatingActionButton: const SizedBox.square(
          dimension: AppSpacing.diceButton,
        ),
      ),
    ),
  ]) {
    testWidgets('message sans fin, page $name : réduit, jamais hors de '
        'l\'écran', (tester) async {
      const size = Size(320, 568);
      await pump(tester, size: size, scale: 3, home: home);
      useSystemBars(tester, bottom: 48, size: size);
      await show(tester, '$long $long');
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      expect(box.top, 47);
      expect(box.bottom, 568 - bottom - 10);
      expect(
        tester.getRect(find.text('$long $long')).bottom,
        lessThanOrEqualTo(box.bottom - 12 + 0.01),
      );
    });
  }

  group('pied fixe', () {
    Widget footerPage(Widget? footer) => Scaffold(
      body: Column(
        children: [
          const Spacer(),
          if (footer != null)
            SnackBarFooter(key: ValueKey(footer.key), child: footer),
        ],
      ),
    );

    testWidgets(
      'pied de FooterScrollView : rien de réservé quand le clavier le '
      'fait défiler, puis au-dessus de lui quand il redevient fixe',
      (tester) async {
        await pump(
          tester,
          home: const Scaffold(
            body: FooterScrollView(
              raisesSnackBars: true,
              content: SizedBox(height: 1000),
              footer: SizedBox(height: 200),
            ),
          ),
        );
        await show(tester, 'Fait');
        expect(tester.getRect(_box).bottom, 844 - 200 - 10);

        tester.view.viewInsets = const FakeViewPadding(bottom: 560);
        await tester.pumpAndSettle();
        expect(tester.getRect(_box).bottom, 844 - 560 - 10);

        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpAndSettle();
        expect(tester.getRect(_box).bottom, 844 - 200 - 10);
      },
    );

    testWidgets('le message suit la hauteur du pied, change de pied et '
        'redescend sans lui', (tester) async {
      await pump(tester, home: footerPage(const SizedBox(height: 60)));
      await show(tester, 'Fait');
      expect(tester.getRect(_box).bottom, 844 - 60 - 10);

      await pump(tester, home: footerPage(const SizedBox(height: 90)));
      await tester.pumpAndSettle();
      expect(tester.getRect(_box).bottom, 844 - 90 - 10);

      await pump(
        tester,
        home: footerPage(const SizedBox(key: Key('autre'), height: 40)),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_box).bottom, 844 - 40 - 10);

      await pump(tester, home: footerPage(null));
      await tester.pumpAndSettle();
      expect(tester.getRect(_box).bottom, 844 - 10);
    });

    testWidgets(
      'fondu entre deux pieds : l\'ancien ne retire pas la hauteur du '
      'nouveau',
      (tester) async {
        Widget fading(double height) => Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: SnackBarFooter(
                key: ValueKey(height),
                child: SizedBox(width: 390, height: height),
              ),
            ),
          ),
        );
        await pump(tester, home: fading(60));
        await show(tester, 'Fait');
        expect(tester.getRect(_box).bottom, 844 - 60 - 10);

        await pump(tester, home: fading(90));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(SnackBarFooter), findsNWidgets(2));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBarFooter), findsOneWidget);
        expect(tester.getRect(_box).bottom, 844 - 90 - 10);
      },
    );

    testWidgets('le pied n\'agrandit ni le glissement qui ferme le message, ni '
        'son nœud d\'accessibilité', (tester) async {
      final handle = tester.ensureSemantics();

      /// Plus petit glissement qui ferme le message, à 2 près.
      Future<double> dismissDistance() async {
        for (var distance = 2.0; distance < 200; distance += 2) {
          await show(tester, 'Fait');
          await tester.drag(find.text('Fait'), Offset(0, distance));
          await tester.pumpAndSettle();
          if (find.text('Fait').evaluate().isEmpty) return distance;
          ScaffoldMessenger.of(page).removeCurrentSnackBar();
          await tester.pumpAndSettle();
        }
        fail('jamais fermé');
      }

      await pump(tester, home: footerPage(null));
      final alone = await dismissDistance();

      await pump(tester, home: footerPage(const SizedBox(height: 100)));
      await tester.pumpAndSettle();
      expect(await dismissDistance(), alone);

      await show(tester, 'Fait');
      final message = _globalRect(tester.getSemantics(find.text('Fait')));
      expect(message.bottom, 844 - 100);
      expect(message.top, tester.getRect(_box).top);
      handle.dispose();
    });

    testWidgets('message montré avant de changer de page : au-dessus du pied '
        'de la nouvelle', (tester) async {
      await pump(tester);
      await show(tester, 'Tu as quitté le groupe.');
      expect(tester.getRect(_box).bottom, 844 - 10);
      Navigator.of(page).push(
        MaterialPageRoute<void>(
          builder: (_) => footerPage(const SizedBox(height: 60)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(_box).bottom, 844 - 60 - 10);
    });
  });
}

/// Rectangle de [node] à l'écran (densité 1).
Rect _globalRect(SemanticsNode node) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    final transform = n.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return rect;
}

/// Boîte visible du message, hors marges extérieures.
final Finder _box = find
    .descendant(of: find.byType(SnackBar), matching: find.byType(Material))
    .first;
