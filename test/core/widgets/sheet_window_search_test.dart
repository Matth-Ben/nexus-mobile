// `SheetWindow.search` : recherche et compteur fixes au-dessus d'une liste
// (ticket Project #7 #418, § 2 de la spec ; aucune planche ne montre cette
// zone). Thème et polices de l'app.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_search_field.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/l10n/app_localizations.dart';

import 'display_scale_helpers.dart';

const double _statusBar = 24;
const double _keyboard = 270;
const double _rowHeight = 40;
const double _counterHeight = 20;

final _search = find.byType(SheetSearchField);
final _field = find.byType(EditableText);
final _counter = find.byKey(const Key('counter'));
final _button = find.byType(SheetButton);
final _message = find.byKey(const Key('message'));

Finder _row(int index) => find.byKey(ValueKey('row-$index'));

/// Rangées construites depuis l'ouverture de la fenêtre.
final Set<int> _built = {};

/// Dernière rangée touchée.
int? _tapped;

class _Window extends StatefulWidget {
  const _Window({
    required this.rowCount,
    required this.withFooter,
    required this.placeholder,
  });

  final int rowCount;
  final bool withFooter;
  final Widget? placeholder;

  @override
  State<_Window> createState() => _WindowState();
}

class _WindowState extends State<_Window> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = widget.placeholder;
    return SheetWindow.search(
      title: 'Ajouter des objets',
      search: SheetSearchField(
        controller: _controller,
        focusNode: _focusNode,
        hintText: 'Rechercher un objet...',
        clearTooltip: 'Effacer la recherche',
        onChanged: (_) => setState(() {}),
      ),
      counter: const SizedBox(key: Key('counter'), height: _counterHeight),
      list: placeholder != null
          ? SheetListPlaceholder(child: placeholder)
          : SliverList.builder(
              itemCount: widget.rowCount,
              itemBuilder: (context, index) {
                _built.add(index);
                return GestureDetector(
                  key: ValueKey('row-$index'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _tapped = index,
                  child: SizedBox(height: _rowHeight, child: Text('$index')),
                );
              },
            ),
      footer: widget.withFooter
          ? SheetFooter(
              right: SheetButton(
                label: 'Ajouter',
                role: SheetButtonRole.primary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          : null,
    );
  }
}

Future<void> _open(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  int rowCount = 100,
  bool withFooter = true,
  Widget? placeholder,
}) async {
  _built.clear();
  _tapped = null;
  await useScaledView(
    tester,
    scale: scale,
    width: size.width,
    height: size.height,
  );
  const statusBar = FakeViewPadding(top: _statusBar);
  tester.view
    ..padding = statusBar
    ..viewPadding = statusBar
    ..viewInsets = FakeViewPadding.zero;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showSheetWindow<void>(
              context,
              builder: (_) => _Window(
                rowCount: rowCount,
                withFooter: withFooter,
                placeholder: placeholder,
              ),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

/// Déroule ou replie le clavier en plusieurs images, comme le système.
Future<void> _moveKeyboard(WidgetTester tester, {required bool open}) async {
  const steps = 5;
  for (var step = 1; step <= steps; step++) {
    final part = open ? step / steps : 1 - step / steps;
    tester.view.viewInsets = FakeViewPadding(bottom: _keyboard * part);
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pumpAndSettle();
}

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// La recherche reste en place quand la liste défile.
Future<bool> _isFixed(WidgetTester tester) async {
  final position = _position(tester)..jumpTo(0);
  await tester.pump();
  final before = tester.getTopLeft(_search);
  position.jumpTo(30);
  await tester.pump();
  final after = tester.getTopLeft(_search);
  position.jumpTo(0);
  await tester.pump();
  return before == after;
}

Rect _window(WidgetTester tester) => tester.getRect(find.byType(SheetWindow));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('cotes : 12 sous l\'en-tête, 10 entre recherche, compteur et '
      'liste, 18 sur les côtés', (tester) async {
    await _open(tester);

    final close = tester.getRect(find.byType(SheetRoundButton));
    final search = tester.getRect(_search);
    final counter = tester.getRect(_counter);
    final row = tester.getRect(_row(0));
    expect(search.top - close.bottom, 12);
    expect(search.height, 34);
    expect(counter.top - search.bottom, 10);
    expect(row.top - counter.bottom, 10);
    for (final rect in [search, counter, row]) {
      expect(rect.left, 18);
      expect(rect.right, 390 - 18);
    }
  });

  testWidgets('hauteur maximale, même avec une liste courte', (tester) async {
    await _open(tester, rowCount: 1);
    expect(_window(tester).bottom, 844);
    expect(
      tester.getRect(find.byType(SheetRoundButton)).top,
      _statusBar + SheetWindow.defaultTopGap + 27,
    );
    expect(_position(tester).maxScrollExtent, 0);
  });

  group('fin de liste', () {
    testWidgets('sans pied : 24', (tester) async {
      await _open(tester, withFooter: false);
      final position = _position(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getRect(_row(99)).bottom, 844 - 24);
    });

    testWidgets('avec pied : 14, portés par le pied fixe', (tester) async {
      await _open(tester);
      final button = tester.getRect(_button);
      expect(button.bottom, 844 - 24);
      final position = _position(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getRect(_button), button);
      expect(button.top - tester.getRect(_row(99)).bottom, 14);
    });
  });

  testWidgets('la liste défile sous la zone fixe, qui la masque et garde ses '
      'appuis', (tester) async {
    await _open(tester);
    final search = tester.getRect(_search);
    final counter = tester.getRect(_counter);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, greaterThan(50));
    expect(tester.getRect(_search), search);
    expect(tester.getRect(_counter), counter);

    // Une rangée est sous le compteur : l'appui ne la traverse pas.
    await tester.tapAt(counter.center);
    await tester.pumpAndSettle();
    expect(_tapped, isNull);
    await tester.tapAt(Offset(195, counter.bottom + 30));
    expect(_tapped, isNotNull);
  });

  testWidgets('rebond iOS : la recherche ne suit pas la liste', (tester) async {
    await _open(tester);
    final search = tester.getRect(_search);
    final gesture = await tester.startGesture(const Offset(195, 500));
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 80));
    await tester.pump();
    expect(_position(tester).pixels, lessThan(0));
    expect(tester.getRect(_search), search);
    await gesture.up();
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  group('liste paresseuse', () {
    for (final (size, scale, keyboard) in [
      (const Size(390, 844), 1.0, false),
      (const Size(320, 568), 3.0, true),
    ]) {
      testWidgets('${size.width.toInt()}, ×$scale, clavier $keyboard : 1000 '
          'rangées, une poignée de construites', (tester) async {
        await _open(tester, size: size, scale: scale, rowCount: 1000);
        if (keyboard) await _moveKeyboard(tester, open: true);
        expect(_built.length, lessThan(40));
      });
    }
  });

  group('place pour la liste', () {
    for (final (size, scale, fixedWithKeyboard) in [
      (const Size(390, 844), 1.0, true),
      (const Size(320, 568), 1.0, false),
      (const Size(320, 568), 3.0, false),
    ]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()}, ×$scale : '
          'fixe sans clavier, ${fixedWithKeyboard ? 'fixe' : 'défile'} avec ; '
          'le champ garde saisie et focus', (tester) async {
        await _open(tester, size: size, scale: scale);
        expect(await _isFixed(tester), isTrue);

        await tester.tap(_search);
        await tester.enterText(_field, 'épée');
        await tester.pump();
        final state = tester.state<EditableTextState>(_field);

        Future<void> expectKept(String reason) async {
          expect(tester.takeException(), isNull, reason: reason);
          expect(tester.state(_field), same(state), reason: reason);
          expect(state.widget.focusNode.hasFocus, isTrue, reason: reason);
          expect(state.textEditingValue.text, 'épée', reason: reason);
        }

        await _moveKeyboard(tester, open: true);
        await expectKept('clavier ouvert');
        // Le champ en cours de saisie se voit en entier, au-dessus du clavier.
        final field = tester.getRect(_field);
        expect(_field.hitTestable(), findsOneWidget);
        expect(field.bottom, lessThan(size.height - _keyboard));
        expect(await _isFixed(tester), fixedWithKeyboard);

        await _moveKeyboard(tester, open: false);
        await expectKept('clavier replié');
        expect(await _isFixed(tester), isTrue);
      });
    }

    testWidgets(
      '320×568, ×3, clavier ouvert : pied fixe et touchable, dernière '
      'rangée atteignable',
      (tester) async {
        await _open(tester, size: const Size(320, 568), scale: 3);
        await tester.showKeyboard(_field);
        await _moveKeyboard(tester, open: true);
        final button = tester.getRect(_button);
        expect(button.bottom, 568 - _keyboard - 12);

        final position = _position(tester);
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(tester.getRect(_button), button);
        expect(_button.hitTestable(), findsOneWidget);
        // Les rangées ont laissé la place : la recherche a défilé.
        expect(_search.hitTestable(), findsNothing);
        await tester.tap(_row(99));
        expect(_tapped, 99);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('bascule pendant que la liste est défilée : aucune erreur, la '
        'zone revient', (tester) async {
      await _open(tester, size: const Size(320, 568));
      await tester.showKeyboard(_field);
      _position(tester).jumpTo(400);
      await tester.pump();
      await _moveKeyboard(tester, open: true);
      await _moveKeyboard(tester, open: false);
      expect(tester.takeException(), isNull);
      expect(_search.hitTestable(), findsOneWidget);
    });
  });

  group('champ touché, liste défilée', () {
    for (final keyboard in [false, true]) {
      testWidgets('recherche fixe, clavier $keyboard : ni le toucher ni la '
          'frappe ne déplacent la liste', (tester) async {
        await _open(tester);
        _position(tester).jumpTo(400);
        await tester.pump();

        await tester.tap(_field);
        if (keyboard) await _moveKeyboard(tester, open: true);
        await tester.pumpAndSettle();
        expect(_position(tester).pixels, 400, reason: 'toucher');

        await tester.enterText(_field, 'épée');
        await tester.pumpAndSettle();
        expect(_position(tester).pixels, 400, reason: 'frappe');
        expect(_search.hitTestable(), findsOneWidget);
      });
    }

    testWidgets('le clavier rend la recherche défilante : elle revient à '
        'l\'écran, au toucher puis à la frappe', (tester) async {
      await _open(tester, size: const Size(320, 568));
      _position(tester).jumpTo(400);
      await tester.pump();

      void expectFieldVisible(String reason) {
        expect(_field.hitTestable(), findsOneWidget, reason: reason);
        final list = tester.getRect(find.byType(CustomScrollView));
        final field = tester.getRect(_field);
        expect(field.top, greaterThanOrEqualTo(list.top), reason: reason);
        expect(field.bottom, lessThanOrEqualTo(list.bottom), reason: reason);
      }

      await tester.tap(_field);
      await _moveKeyboard(tester, open: true);
      expectFieldVisible('toucher');

      _position(tester).jumpTo(400);
      await tester.pump();
      expect(_search.hitTestable(), findsNothing);
      // Hors de l'écran, `enterText` ne trouve pas le champ, qui a le focus.
      tester.testTextInput.enterText('épée');
      await tester.pumpAndSettle();
      expectFieldVisible('frappe');
    });
  });

  group('états à la place de la liste', () {
    const short = SizedBox(key: Key('message'), width: 100, height: 40);

    testWidgets('centré entre la zone fixe et le pied, rien à défiler', (
      tester,
    ) async {
      await _open(tester, placeholder: short);
      final top = tester.getRect(_counter).bottom + 10;
      final bottom = tester.getRect(_button).top - 14;
      expect(tester.getCenter(_message).dy, closeTo((top + bottom) / 2, 0.5));
      expect(tester.getCenter(_message).dx, 195);
      expect(_position(tester).maxScrollExtent, 0);
    });

    testWidgets('sans pied : centré, rien à défiler', (tester) async {
      await _open(tester, placeholder: short, withFooter: false);
      final top = tester.getRect(_counter).bottom + 10;
      expect(tester.getCenter(_message).dy, closeTo((top + 844 - 24) / 2, 0.5));
      expect(_position(tester).maxScrollExtent, 0);
    });

    testWidgets('trop haut, 320×568, ×3, clavier : il défile en entier', (
      tester,
    ) async {
      await _open(
        tester,
        size: const Size(320, 568),
        scale: 3,
        placeholder: const SizedBox(key: Key('message'), height: 400),
      );
      await _moveKeyboard(tester, open: true);
      final position = _position(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_message).bottom,
        closeTo(tester.getRect(_button).top - 14, 0.5),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('lecteur d\'écran : recherche fixe hors de la zone qui défile, '
      'toujours lue après défilement', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester);
    _position(tester).jumpTo(400);
    await tester.pumpAndSettle();

    SemanticsNode? node = tester.getSemantics(_field);
    expect(node.flagsCollection.isTextField, isTrue);
    final scrollables = <SemanticsNode>[];
    while (node != null) {
      if (node.getSemanticsData().hasAction(SemanticsAction.scrollUp)) {
        scrollables.add(node);
      }
      node = node.parent;
    }
    expect(scrollables, isEmpty);
    semantics.dispose();
  });
}
