// Style des barres du système derrière lesquelles l'app dessine (ticket Project
// #7 #419) : valeurs envoyées, surfaces qui posent le leur, fenêtres.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/scene_scaffold.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_dialog.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/core/widgets/system_bars.dart';
import 'package:personnages/core/widgets/wood_header_surface.dart';

import '../../support/system_bar_checks.dart';

void main() {
  group('style envoyé', () {
    Future<SystemUiOverlayStyle> send(
      WidgetTester tester,
      Widget bars, {
      double bottom = 24,
    }) async {
      useSystemBars(tester, bottom: bottom);
      await tester.pumpWidget(MaterialApp(home: bars));
      await tester.pump();
      return SystemChrome.latestStyle!;
    }

    const dark = SystemBars.onDark(child: SizedBox.expand());
    const light = SystemBars.onLight(child: SizedBox.expand());

    testWidgets('sur le bois : icônes claires, aucun fond', (tester) async {
      final style = await send(tester, dark);
      expect(sentIcons(), lightIcons);
      expect(style.statusBarColor, Colors.transparent);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    });

    testWidgets('sur le parchemin : icônes foncées, aucun fond', (
      tester,
    ) async {
      final style = await send(tester, light, bottom: 48);
      expect(sentIcons(), darkIcons);
      expect(style.systemNavigationBarColor, Colors.transparent);
    });

    // Android 9 et moins : l'app s'arrête au-dessus de la barre.
    testWidgets('barre de navigation hors de l\'app : bois, icônes claires', (
      tester,
    ) async {
      final style = await send(tester, light, bottom: 0);
      expect(sentIcons(), (top: Brightness.dark, bottom: Brightness.light));
      expect(style.systemNavigationBarColor, AppColors.woodDark);
    });

    testWidgets('iOS : luminosité du fond, à l\'inverse des icônes', (
      tester,
    ) async {
      var style = await send(tester, dark);
      expect(style.statusBarBrightness, Brightness.dark);
      style = await send(tester, light);
      expect(style.statusBarBrightness, Brightness.light);
    }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));
  });

  group('surfaces et fenêtres', () {
    late BuildContext page;

    Future<void> pumpPage(WidgetTester tester, Widget home) async {
      useSystemBars(tester, bottom: 24);
      await tester.pumpWidget(
        // Comme `AppBootstrap` : le style d'une page parchemin à la racine.
        SystemBars.onLight(
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                page = context;
                return home;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    const woodPage = Scaffold(
      body: WoodHeaderColumn(
        children: [WoodHeaderSurface(child: SizedBox(height: 60))],
      ),
    );

    testWidgets('page nue : celui de la racine', (tester) async {
      await pumpPage(tester, const Scaffold());
      expect(sentIcons(), darkIcons);
    });

    testWidgets('bandeau : clair en haut seulement', (tester) async {
      await pumpPage(tester, woodPage);
      expect(sentIcons(), woodHeaderIcons);
    });

    testWidgets('scène : clair en haut et en bas', (tester) async {
      await pumpPage(tester, const SceneScaffold(body: SizedBox.expand()));
      expect(sentIcons(), lightIcons);
    });

    testWidgets('fenêtre basse sur la scène : foncé en bas, puis le style '
        'revient', (tester) async {
      await pumpPage(tester, const SceneScaffold(body: SizedBox.expand()));
      showSheetWindow<void>(
        page,
        builder: (_) => const SheetWindow(title: 'Titre', content: Text('a')),
      );
      await tester.pumpAndSettle();
      expect(sentIcons(), woodHeaderIcons);

      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      expect(sentIcons(), lightIcons);
    });

    testWidgets('fenêtre basse sur une page à bandeau, même pleine : le style '
        'reste juste puis revient', (tester) async {
      await pumpPage(tester, woodPage);
      showSheetWindow<void>(
        page,
        builder: (_) => SheetWindow(
          title: 'Titre',
          content: Column(children: [for (var i = 0; i < 60; i++) Text('$i')]),
        ),
      );
      await tester.pumpAndSettle();
      expect(sentIcons(), woodHeaderIcons);

      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      expect(sentIcons(), woodHeaderIcons);
    });

    testWidgets('page ouverte puis fermée : le style revient', (tester) async {
      await pumpPage(tester, const Scaffold());
      Navigator.of(page).push(
        MaterialPageRoute<void>(
          builder: (_) => const SceneScaffold(body: SizedBox.expand()),
        ),
      );
      await tester.pumpAndSettle();
      expect(sentIcons(), lightIcons);
      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      expect(sentIcons(), darkIcons);
    });

    testWidgets('fenêtre centrée : style de la page, au-dessus de la barre', (
      tester,
    ) async {
      await pumpPage(tester, woodPage);
      for (final bar in navigationBarHeights) {
        useSystemBars(tester, bottom: bar);
        showDialog<void>(
          context: page,
          builder: (_) => SheetDialog(
            content: [for (var i = 0; i < 60; i++) Text('$i')],
            footer: SheetFooter(
              right: SheetButton(
                label: 'OK',
                role: SheetButtonRole.primary,
                onPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(sentIcons(), woodHeaderIcons);
        final box = tester.getRect(
          find
              .descendant(
                of: find.byType(SheetDialog),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(box.top, greaterThanOrEqualTo(47));
        expect(box.bottom, lessThanOrEqualTo(844 - bar));
        Navigator.of(page).pop();
        await tester.pumpAndSettle();
      }
    });
  });

  group('marge du bas', () {
    Future<EdgeInsets> marginIn(
      WidgetTester tester, {
      double keyboard = 0,
      bool safeArea = false,
    }) async {
      useSystemBars(tester, bottom: 48);
      tester.view
        ..viewInsets = FakeViewPadding(bottom: keyboard)
        ..padding = FakeViewPadding(top: 47, bottom: keyboard > 0 ? 0 : 48);
      late EdgeInsets margin;
      final reader = Builder(
        builder: (context) {
          margin = const EdgeInsets.all(20).aboveNavigationBar(context);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        MaterialApp(home: safeArea ? SafeArea(child: reader) : reader),
      );
      return margin;
    }

    testWidgets('la barre de navigation en plus', (tester) async {
      expect(await marginIn(tester), const EdgeInsets.fromLTRB(20, 20, 20, 68));
    });

    testWidgets('rien en plus clavier ouvert ni sous une `SafeArea`', (
      tester,
    ) async {
      expect(await marginIn(tester, keyboard: 300), const EdgeInsets.all(20));
      expect(await marginIn(tester, safeArea: true), const EdgeInsets.all(20));
    });
  });
}
