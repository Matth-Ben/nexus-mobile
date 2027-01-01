// `SheetWindow` et `showSheetWindow`, cadre des fenêtres de la Fiche V3 (ticket
// Project #7 #417, critères 1 à 9 de la spec du lot 2). Référence :
// `V3SheetPV.dc.html:294-300`, `V3SheetRepos.dc.html:301`. Thème et polices de
// l'app.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_shadows.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/tile_surface.dart';
import 'package:personnages/core/widgets/footer_scroll_view.dart';
import 'package:personnages/core/widgets/info_banner.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_segmented_control.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/l10n/app_localizations.dart';

import 'display_scale_helpers.dart';

const _screenHeight = 844.0;
const _statusBar = 50.0;

/// Hauteur du contenu par défaut.
const _contentHeight = 120.0;
const _content = SizedBox(key: Key('content'), height: _contentHeight);

/// Titre de quatre lignes sur un écran de 390.
const _longTitle =
    'Un titre de fenêtre bien trop long pour tenir sur trois lignes de la '
    'fenêtre, même à la plus petite des tailles de police';

SheetFooter _footer(BuildContext context, {VoidCallback? onApply}) =>
    SheetFooter(
      left: SheetButton(
        label: 'Annuler',
        role: SheetButtonRole.secondary,
        onPressed: () => Navigator.of(context).pop(),
      ),
      right: SheetButton(
        label: 'Appliquer',
        role: SheetButtonRole.primary,
        onPressed: onApply ?? () {},
      ),
    );

Future<void> _open(
  WidgetTester tester, {
  String title = 'Ajuster les PV',
  String? subtitle,
  Widget content = _content,
  bool withFooter = true,
  SheetFooter? footer,
  String? subtitleSemanticsLabel,
  bool closeEnabled = true,
  bool enableDrag = true,
  bool expand = false,
  double? topGap,
  VoidCallback? onApply,
  ValueChanged<Object?>? onClosed,
  double width = 390,
  double height = _screenHeight,
  double scale = 1,
  double safeBottom = 0,
  double keyboard = 0,
}) async {
  await useScaledView(tester, scale: scale, width: width, height: height);
  tester.view.viewPadding = FakeViewPadding(
    top: _statusBar,
    bottom: safeBottom,
  );
  tester.view.padding = FakeViewPadding(
    top: _statusBar,
    bottom: math.max(0, safeBottom - keyboard),
  );
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await showSheetWindow<Object>(
                context,
                enableDrag: enableDrag,
                builder: (context) => SheetWindow(
                  title: title,
                  subtitle: subtitle,
                  subtitleSemanticsLabel: subtitleSemanticsLabel,
                  content: content,
                  footer: withFooter
                      ? footer ?? _footer(context, onApply: onApply)
                      : null,
                  closeEnabled: closeEnabled,
                  expand: expand,
                  topGap: topGap ?? SheetWindow.defaultTopGap,
                ),
              );
              onClosed?.call(result);
            },
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

/// Fond peint de la fenêtre, bordure comprise.
Rect _sheet(WidgetTester tester) => tester.getRect(_decorated);

final _decorated = find
    .descendant(
      of: find.byType(SheetWindow),
      matching: find.byType(DecoratedBox),
    )
    .first;

final _close = find.byType(SheetRoundButton);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(SheetButton));

/// Barre arrondie en tête de fenêtre.
final _handle = find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is BoxDecoration &&
      (widget.decoration as BoxDecoration).color == AppColors.dividerMuted,
);

void main() {
  setUpAll(loadAppFonts);

  group('critère 1 : poignée et croix', () {
    testWidgets(
      'poignée de 40×4 centrée à 11 du haut, croix de 28 à 27 du haut '
      'et 18 du bord, contenu à 67',
      (tester) async {
        await _open(tester);
        final sheet = _sheet(tester);

        final handle = tester.getRect(_handle);
        expect(handle.size, const Size(40, 4));
        expect(handle.top - sheet.top, 11);
        expect(handle.center.dx, sheet.center.dx);

        final close = tester.getRect(_close);
        expect(close.size, const Size.square(28));
        expect(close.top - sheet.top, 27);
        expect(sheet.right - close.right, 18);

        final content = tester.getRect(find.byKey(const Key('content')));
        expect(content.top - sheet.top, 67);
        expect(content.left - sheet.left, 18);
        expect(sheet.right - content.right, 18);
        expect(sheet.width, 390);
      },
    );

    testWidgets('sous-titre à 63, contenu 12 dessous', (tester) async {
      await _open(tester, subtitle: 'PV actuels : 31 / 38');
      final sheet = _sheet(tester);
      final subtitle = tester.getRect(find.text('PV actuels : 31 / 38'));

      expect(subtitle.top - sheet.top, 63);
      expect(
        tester.getRect(find.byKey(const Key('content'))).top - subtitle.bottom,
        closeTo(12, 0.01),
      );
    });
  });

  group('critère 2 : bordure et ombres', () {
    testWidgets('bordure haute seule, coins de 18, ombre des planches, voile', (
      tester,
    ) async {
      await _open(tester);
      final decoration =
          tester.widget<DecoratedBox>(_decorated).decoration as BoxDecoration;

      expect(decoration.color, const Color(0xFFFBF3E0));
      expect(
        decoration.border,
        const Border(top: BorderSide(color: Color(0xFF8A5A34), width: 3)),
      );
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(18)),
      );
      expect(decoration.boxShadow, AppShadows.sheet);
      expect(
        tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color,
        const Color(0x8C140C06),
      );
    });

    testWidgets('pixels : filet sombre, bordure amincie dans les coins, rien '
        'sur les côtés ni en bas', (tester) async {
      const size = Size(390, 200);
      final decoration = await _decorationOf(tester);
      late final Color Function(double x, double y) at;
      await tester.runAsync(() async => at = await _paint(decoration, size));

      const border = Color(0xFF8A5A34);
      const parchment = Color(0xFFFBF3E0);
      // Au milieu : filet de 1, bordure de 3, parchemin.
      expect(at(195, -0.5), const Color(0xFF3E2415));
      for (final y in [0.5, 1.5, 2.5]) {
        expect(at(195, y), border, reason: 'y = $y');
      }
      expect(at(195, 3.5), parchment);
      // Côtés et bas : parchemin jusqu'au bord.
      for (final x in [0.5, 389.5]) {
        expect(at(x, 100), parchment, reason: 'x = $x');
      }
      expect(at(195, 199.5), parchment);
      // Coin : la bordure suit l'arrondi et finit à 0 sur le côté.
      expect(at(8, 4), border);
      expect(at(1, 17.5), parchment);
      // Hors du coin arrondi : ni bordure ni parchemin.
      for (final color in [border, parchment]) {
        expect(at(0.5, 0.5), isNot(color));
      }
    });
  });

  group('critère 3 : titre', () {
    testWidgets('police pixel 10 en majuscules, centré sur la croix, lu en '
        'casse normale comme un en-tête', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);

      final title = find.text('AJUSTER LES PV');
      final style = tester.renderObject<RenderParagraph>(
        find.descendant(of: title, matching: find.byType(RichText)),
      );
      expect(style.text.style!.fontFamily, 'PressStart2P');
      expect(style.text.style!.fontSize, 10);
      expect(tester.getCenter(title).dy, tester.getCenter(_close).dy);
      expect(tester.getRect(title).left - _sheet(tester).left, 18);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Ajuster les PV')),
        isSemantics(label: 'Ajuster les PV', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('trop long : trois lignes puis ellipse, croix en haut', (
      tester,
    ) async {
      await _open(tester, title: _longTitle);
      final sheet = _sheet(tester);

      final title = find.text(_longTitle.toUpperCase());
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: title, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(tester.getSize(title).height, 45);
      expect(tester.getRect(title).top - sheet.top, 27);
      expect(tester.getRect(_close).top - sheet.top, 27);
      expect(
        tester.getRect(find.byKey(const Key('content'))).top -
            tester.getRect(title).bottom,
        12,
      );
      expect(find.bySemanticsLabel(_longTitle), findsOneWidget);
    });
  });

  group('critère 4 : zone de toucher de la croix', () {
    for (final (name, offset) in [
      ('haut', const Offset(0, -21.5)),
      ('bas', const Offset(0, 21.5)),
      ('gauche', const Offset(-21.5, 0)),
      ('droite', const Offset(21.5, 0)),
    ]) {
      testWidgets('ferme à 7,5 de son dessin ($name), sans toucher le '
          'sélecteur', (tester) async {
        var changes = 0;
        await _open(tester, content: _segments((_) => changes++));
        await tester.tapAt(tester.getCenter(_close) + offset);
        await tester.pumpAndSettle();

        expect(find.byType(SheetWindow), findsNothing);
        expect(changes, 0);
      });
    }

    testWidgets('le sélecteur garde son débord de 2 au-dessus de sa piste', (
      tester,
    ) async {
      final changes = <int>[];
      await _open(tester, content: _segments(changes.add));
      final track = tester.getRect(find.byType(SheetSegmentedControl<int>));
      await tester.tapAt(Offset(track.right - 30, track.top - 1.5));
      await tester.pumpAndSettle();

      expect(changes, [1]);
      expect(find.byType(SheetWindow), findsOneWidget);
    });

    testWidgets('lue « Fermer », activable', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Fermer')),
        isSemantics(
          label: 'Fermer',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('critère 5 : fermetures, sans résultat', () {
    final closings = <String, Future<void> Function(WidgetTester)>{
      'croix': (tester) => tester.tap(_close),
      'voile': (tester) => tester.tapAt(const Offset(195, 100)),
      'glissement': (tester) =>
          tester.fling(_handle, const Offset(0, 300), 1500),
      'retour système': (tester) async {
        await tester.binding.handlePopRoute();
      },
      'ANNULER': (tester) => tester.tap(_button('ANNULER')),
    };
    for (final MapEntry(key: name, value: close) in closings.entries) {
      testWidgets(name, (tester) async {
        var applied = 0;
        final results = <Object?>[];
        await _open(tester, onApply: () => applied++, onClosed: results.add);
        await close(tester);
        await tester.pumpAndSettle();

        expect(find.byType(SheetWindow), findsNothing);
        expect(results, [null]);
        expect(applied, 0);
      });
    }
  });

  testWidgets('critère 6 : closeEnabled false, croix à 0,6 et inerte, voile et '
      'retour système sans effet', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, closeEnabled: false);

    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: _close, matching: find.byType(Opacity)),
          )
          .opacity,
      0.6,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Fermer')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    await tester.tap(_close);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(195, 100));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SheetWindow), findsOneWidget);
    handle.dispose();
  });

  testWidgets('fermeture bloquée et enableDrag false : le glissement ne ferme '
      'pas la fenêtre', (tester) async {
    await _open(tester, closeEnabled: false, enableDrag: false);
    await tester.fling(_handle, const Offset(0, 300), 1500);
    await tester.pumpAndSettle();

    expect(find.byType(SheetWindow), findsOneWidget);
    expect(_sheet(tester).bottom, _screenHeight);
  });

  testWidgets('sous-titre lu autrement qu\'il n\'est écrit', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(
      tester,
      subtitle: '2/4 objets infusés',
      subtitleSemanticsLabel: '2 objets infusés sur 4',
    );

    expect(find.text('2/4 objets infusés'), findsOneWidget);
    expect(find.bySemanticsLabel('2 objets infusés sur 4'), findsOneWidget);
    expect(find.bySemanticsLabel('2/4 objets infusés'), findsNothing);
    handle.dispose();
  });

  group('critère 7 : contenu trop haut', () {
    testWidgets('en-tête et pied fixes pendant le défilement, 20 sous la barre '
        'd\'état', (tester) async {
      await _open(
        tester,
        subtitle: 'Sous-titre',
        content: const SizedBox(key: Key('content'), height: 2000),
      );
      expect(_sheet(tester).top, _statusBar + 20);

      List<Rect> fixed() => [
        for (final finder in [
          _handle,
          find.text('AJUSTER LES PV'),
          _close,
          find.text('Sous-titre'),
          _button('ANNULER'),
          _button('APPLIQUER'),
        ])
          tester.getRect(finder),
      ];
      final before = fixed();
      final contentTop = tester.getTopLeft(find.byKey(const Key('content'))).dy;
      await tester.dragFrom(const Offset(195, 400), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.byKey(const Key('content'))).dy,
        lessThan(contentTop - 300),
      );
      expect(fixed(), before);
    });

    testWidgets('sans pied : le contenu défile jusqu\'à sa marge basse', (
      tester,
    ) async {
      await _open(
        tester,
        withFooter: false,
        content: const SizedBox(key: Key('content'), height: 2000),
      );
      final close = tester.getRect(_close);
      await tester.dragFrom(const Offset(195, 400), const Offset(0, -3000));
      await tester.pumpAndSettle();

      expect(
        _screenHeight - tester.getRect(find.byKey(const Key('content'))).bottom,
        24,
      );
      expect(tester.getRect(_close), close);
    });

    testWidgets('sans pied, contenu court : hauteur au contenu', (
      tester,
    ) async {
      await _open(tester, withFooter: false);
      expect(_sheet(tester).height, 67 + _contentHeight + 24);
    });
  });

  group('expand', () {
    for (final (topGap, top) in [(null, 70.0), (70.0, 120.0)]) {
      testWidgets('hauteur maximale, haut à $top (V3SheetHistoire:92, '
          'V3SheetEtats:295), pied en bas', (tester) async {
        await _open(tester, expand: true, topGap: topGap);
        expect(_sheet(tester), Rect.fromLTRB(0, top, 390, _screenHeight));
        expect(
          _screenHeight - tester.getRect(_button('ANNULER')).bottom,
          closeTo(24, 0.01),
        );
      });
    }
  });

  group('critère 8 : bas de l\'écran', () {
    for (final (safeBottom, margin) in [
      (0.0, 24.0),
      (16.0, 24.0),
      (34.0, 42.0),
    ]) {
      testWidgets('zone sûre de ${safeBottom.toInt()} : boutons à '
          '${margin.toInt()} du bas, fond jusqu\'au bord', (tester) async {
        await _open(tester, safeBottom: safeBottom);
        expect(
          _screenHeight - tester.getRect(_button('APPLIQUER')).bottom,
          margin,
        );
        expect(_sheet(tester).bottom, _screenHeight);
      });
    }
  });

  group('critère 9 : clavier ouvert', () {
    testWidgets('fenêtre posée sur le clavier, boutons 12 au-dessus', (
      tester,
    ) async {
      await _open(tester, keyboard: 300, safeBottom: 34);
      final apply = tester.getRect(_button('APPLIQUER'));
      expect(_screenHeight - 300 - apply.bottom, 12);
      expect(_sheet(tester).bottom, _screenHeight);
    });

    testWidgets('les boutons ne redescendent jamais pendant qu\'il monte', (
      tester,
    ) async {
      await _open(tester, safeBottom: 34);
      var bottom = tester.getRect(_button('APPLIQUER')).bottom;
      for (var keyboard = 0.0; keyboard <= 300; keyboard += 10) {
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await tester.pump();
        final next = tester.getRect(_button('APPLIQUER')).bottom;
        expect(next, lessThanOrEqualTo(bottom), reason: '$keyboard');
        bottom = next;
      }
      expect(bottom, _screenHeight - 312);
    });

    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('320×568, ×$scale : aucun débordement, titre sous la barre '
          'd\'état, action atteinte en défilant', (tester) async {
        var applied = 0;
        await _open(
          tester,
          width: 320,
          height: 568,
          scale: scale,
          keyboard: 260,
          subtitle: 'PV actuels : 31 / 38',
          onApply: () => applied++,
          content: const SizedBox(key: Key('content'), height: 400),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text('AJUSTER LES PV')).top,
          greaterThanOrEqualTo(_statusBar),
        );
        expect(tester.getRect(_close).size, const Size.square(28));

        await tester.ensureVisible(_button('APPLIQUER'));
        await tester.pumpAndSettle();
        final apply = tester.getRect(_button('APPLIQUER'));
        expect(apply.bottom, lessThanOrEqualTo(568 - 260));
        await tester.tapAt(apply.center);
        expect(applied, 1);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('champs et tuiles (ticket Project #7 #418, § 1.2 de la spec)', () {
    const samples = Column(
      children: [
        TextField(key: Key('champ')),
        InfoBanner(icon: Icons.info_outline, message: 'Une info'),
      ],
    );

    ({InputDecorationThemeData fields, Color tile}) surfaces(
      WidgetTester tester,
    ) {
      final context = tester.element(find.byKey(const Key('champ')));
      return (
        fields: Theme.of(context).inputDecorationTheme,
        tile: TileSurface.of(context),
      );
    }

    Color? bannerFill(WidgetTester tester) =>
        (tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: find.byType(InfoBanner),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color;

    testWidgets('en fenêtre : fond parchmentBg, bordure 1,5, rayon 6', (
      tester,
    ) async {
      await _open(tester, content: samples);
      final (:fields, :tile) = surfaces(tester);

      expect(tile, const Color(0xFFF3E6C8));
      expect(bannerFill(tester), const Color(0xFFF3E6C8));
      expect(fields.fillColor, const Color(0xFFF3E6C8));
      expect(fields.constraints, const BoxConstraints(minHeight: 44));
      for (final (border, color) in [
        (fields.enabledBorder, AppColors.woodLight),
        (fields.focusedBorder, AppColors.woodMedium),
        (fields.errorBorder, AppColors.accentBrick),
        (fields.focusedErrorBorder, AppColors.accentBrick),
        // `V3SheetHistoire.dc.html:126`.
        (fields.disabledBorder, AppColors.dividerMuted),
      ]) {
        expect(
          border,
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: color, width: 1.5),
          ),
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('hors fenêtre : inchangés', (tester) async {
      await useScaledView(tester, scale: 1, width: 390);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: samples),
        ),
      );
      final (:fields, :tile) = surfaces(tester);

      expect(tile, const Color(0xFFFBF3E0));
      expect(bannerFill(tester), const Color(0xFFFBF3E0));
      expect(fields.fillColor, const Color(0xFFFBF3E0));
      expect(
        fields.enabledBorder,
        const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(3)),
          borderSide: BorderSide(color: AppColors.woodLight, width: 2),
        ),
      );
      expect(fields.disabledBorder, isNull);
    });
  });

  group('pied à étages (ticket Project #7 #418, § 1.7 de la spec)', () {
    var links = 0;
    SheetFooter staged() => SheetFooter(
      message: const Text('Il manque un nom'),
      right: SheetButton(
        label: 'Enregistrer',
        role: SheetButtonRole.primary,
        onPressed: () {},
      ),
      caption: SheetFooterLink(
        label: 'Tout décocher',
        onPressed: () => links++,
      ),
    );
    // Défilement de la fenêtre entière, puis du contenu seul.
    ScrollPosition position(WidgetTester tester, int index) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(FooterScrollView),
                matching: find.byType(Scrollable),
              )
              .at(index),
        )
        .position;
    const tall = SizedBox(key: Key('content'), height: 900);

    testWidgets('assez de place : tout le pied reste fixe, sans barre de '
        'défilement ; le lien répond à 21 de son centre', (tester) async {
      links = 0;
      await _open(tester, footer: staged(), content: tall);

      expect(position(tester, 0).maxScrollExtent, 0);
      expect(position(tester, 1).maxScrollExtent, greaterThan(0));
      expect(_paintedScrollbars(tester), 0);
      expect(
        _screenHeight - tester.getRect(find.byType(SheetFooterLink)).bottom,
        24,
      );
      await tester.tapAt(
        tester.getCenter(find.text('Tout décocher')) + const Offset(0, 21),
      );
      expect(links, 1);
    });

    testWidgets('320×568, ×3, clavier : le pied entier défile avec le contenu, '
        'une barre le signale, le lien reste atteignable', (tester) async {
      links = 0;
      await _open(
        tester,
        width: 320,
        height: 568,
        scale: 3,
        keyboard: 260,
        footer: staged(),
        content: tall,
      );

      expect(position(tester, 0).maxScrollExtent, greaterThan(0));
      expect(position(tester, 1).maxScrollExtent, 0);
      expect(_paintedScrollbars(tester), 1);
      await tester.ensureVisible(find.text('Tout décocher'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tout décocher'));
      expect(links, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('largeurs et tailles de police', () {
    for (final width in [320.0, 360.0, 390.0, 411.0]) {
      for (final scale in [1.0, 1.5, 2.0, 3.0]) {
        testWidgets('${width.toInt()}, ×$scale : titre long sans mot coupé, '
            'croix de 28 à 18 du bord', (tester) async {
          await _open(
            tester,
            width: width,
            scale: scale,
            title: 'Objet personnalisé',
            subtitle: 'Un sous-titre assez long pour passer à la ligne',
          );
          // Titre plafonné à ×1,3 : 10 à l'échelle 1.
          expectDisplayTextSane(tester, minSize: 6.5, maxFactor: 1.5);
          final close = tester.getRect(_close);
          expect(close.size, const Size.square(28));
          expect(width - close.right, 18);
          expect(close.top - _sheet(tester).top, 27);
        });
      }
    }
  });
}

/// Barres de défilement réellement dessinées : une par zone qui déborde.
int _paintedScrollbars(WidgetTester tester) {
  var count = 0;
  for (final element
      in find
          .descendant(
            of: find.byType(RawScrollbar),
            matching: find.byType(CustomPaint),
          )
          .evaluate()) {
    final paint = element.widget as CustomPaint;
    if (paint.foregroundPainter case final ScrollbarPainter painter) {
      final box = element.renderObject! as RenderBox;
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, box.size);
      if (canvas.invocations.isNotEmpty) count++;
    }
  }
  return count;
}

SheetSegmentedControl<int> _segments(ValueChanged<int> onChanged) =>
    SheetSegmentedControl<int>(
      options: const [
        SegmentedToggleOption(value: 0, label: 'Un'),
        SegmentedToggleOption(value: 1, label: 'Deux'),
      ],
      value: 0,
      onChanged: onChanged,
    );

Future<BoxDecoration> _decorationOf(WidgetTester tester) async {
  await _open(tester);
  return tester.widget<DecoratedBox>(_decorated).decoration as BoxDecoration;
}

/// Peint [decoration] à [size] et renvoie la couleur d'un point, mesuré depuis
/// le coin haut gauche de la bordure. Marge de 10 autour, 4 pixels par dp.
Future<Color Function(double x, double y)> _paint(
  BoxDecoration decoration,
  Size size,
) async {
  const margin = 10.0;
  const ratio = 4.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(ratio)
    ..translate(margin, margin);
  decoration.createBoxPainter().paint(
    canvas,
    Offset.zero,
    ImageConfiguration(size: size, textDirection: TextDirection.ltr),
  );
  final picture = recorder.endRecording();
  final width = ((size.width + 2 * margin) * ratio).toInt();
  final height = ((size.height + 2 * margin) * ratio).toInt();
  final image = await picture.toImage(width, height);
  final data = (await image.toByteData())!;
  picture.dispose();
  image.dispose();
  return (x, y) {
    final column = ((x + margin) * ratio).floor();
    final row = ((y + margin) * ratio).floor();
    final offset = (row * width + column) * 4;
    return Color.fromARGB(
      data.getUint8(offset + 3),
      data.getUint8(offset),
      data.getUint8(offset + 1),
      data.getUint8(offset + 2),
    );
  };
}
