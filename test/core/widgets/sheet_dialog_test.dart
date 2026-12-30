// Cadre des dialogues centrés (ticket Project #7 #417) : contenu défilant, pied
// fixe tant qu'il laisse 96 au contenu. Les dialogues réels sont dans
// `test/features/sheet_footer_windows_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/footer_scroll_view.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_dialog.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';

import '../../support/sheet_button_finders.dart';
import 'display_scale_helpers.dart';

/// Hauteur prise autour du contenu, pied en rangée : marges de l'écran (2 × 24),
/// marges du dialogue (2 × 22), pied (14 + 46).
const double _aroundContent = 48 + 44 + 60;

final _cancel = secondarySheetButton('ANNULER');
final _delete = destructiveSheetButton('SUPPRIMER');

Future<List<bool?>> _open(
  WidgetTester tester, {
  required double height,
  required Widget content,
}) async {
  await useScaledView(tester, scale: 1, width: 390, height: height);
  final results = <bool?>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await showDialog<bool>(
              context: context,
              builder: (context) => SheetDialog(
                content: [content],
                footer: SheetFooter(
                  left: SheetButton(
                    label: 'Annuler',
                    role: SheetButtonRole.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  right: SheetButton(
                    label: 'Supprimer',
                    role: SheetButtonRole.destructive,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ),
            ),
          ),
          child: const Text('ouvrir'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ouvrir'));
  await tester.pumpAndSettle();
  return results;
}

/// Zones défilantes : l'ensemble, puis le contenu seul.
({ScrollPosition page, ScrollPosition content}) _positions(
  WidgetTester tester,
) {
  final states = tester
      .stateList<ScrollableState>(
        find.descendant(
          of: find.byType(FooterScrollView),
          matching: find.byWidgetPredicate(
            (widget) => widget is Scrollable && widget.axisDirection.isVertical,
          ),
        ),
      )
      .toList();
  return (page: states[0].position, content: states[1].position);
}

extension on AxisDirection {
  bool get isVertical => axisDirectionToAxis(this) == Axis.vertical;
}

void main() {
  const tall = SizedBox(key: Key('contenu'), height: 500, width: 100);

  testWidgets('96 visibles : le pied reste fixe, le contenu défile', (
    tester,
  ) async {
    await _open(tester, height: _aroundContent + 96, content: tall);

    final positions = _positions(tester);
    expect(positions.content.viewportDimension, 96);
    expect(positions.content.maxScrollExtent, 500 - 96);
    expect(positions.page.maxScrollExtent, 0);

    final before = tester.getRect(_delete);
    await tester.dragFrom(
      tester.getTopLeft(find.byType(FooterScrollView)) + const Offset(60, 48),
      const Offset(0, -80),
    );
    await tester.pumpAndSettle();
    expect(positions.content.pixels, greaterThan(0));
    expect(tester.getRect(_delete), before);
    expect(_delete.hitTestable(), findsOneWidget);
    expect(_cancel.hitTestable(), findsOneWidget);
  });

  testWidgets('95 visibles : tout défile, pied compris, en s’ouvrant en haut', (
    tester,
  ) async {
    await _open(tester, height: _aroundContent + 95, content: tall);

    final positions = _positions(tester);
    final viewport = tester.getRect(find.byType(FooterScrollView));
    expect(positions.content.maxScrollExtent, 0);
    expect(positions.page.maxScrollExtent, 500 + 60 - (95 + 60));
    expect(positions.page.pixels, 0);
    expect(tester.getRect(find.byKey(const Key('contenu'))).top, viewport.top);
    expect(_delete.hitTestable(), findsNothing);

    await tester.dragFrom(viewport.center, const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(tester.getRect(_delete).bottom, viewport.bottom);
    expect(_delete.hitTestable(), findsOneWidget);
    expect(_cancel.hitTestable(), findsOneWidget);
  });

  testWidgets('moins de 96, mais tout tient : rien ne défile', (tester) async {
    await _open(
      tester,
      height: _aroundContent + 40,
      content: const SizedBox(height: 40),
    );

    final positions = _positions(tester);
    expect(positions.page.maxScrollExtent, 0);
    expect(positions.content.maxScrollExtent, 0);
    expect(_delete.hitTestable(), findsOneWidget);
  });

  testWidgets('contenu court : hauteur naturelle, 14 et 22 autour du pied, '
      'aucune barre de défilement', (tester) async {
    await _open(
      tester,
      height: 844,
      content: const SizedBox(key: Key('contenu'), height: 200),
    );

    final frame = tester.getRect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Material && widget.color == AppColors.parchmentCard,
        ),
      ),
    );
    final button = tester.getRect(_delete);
    expect(frame.height, 200 + 60 + 44);
    expect(
      button.top - tester.getRect(find.byKey(const Key('contenu'))).bottom,
      14,
    );
    expect(frame.bottom - button.bottom, 22);
    expect(frame.right - button.right, 22);
    expect(_contentBar, isNot(_paintsThumb));
  });

  testWidgets('barre de défilement visible sans défiler quand le contenu '
      'dépasse', (tester) async {
    await _open(tester, height: 400, content: tall);
    expect(_contentBar, _paintsThumb);
  });

  testWidgets('toucher à côté et Retour ferment sans confirmer', (
    tester,
  ) async {
    final results = await _open(tester, height: 400, content: tall);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byType(SheetDialog), findsNothing);

    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SheetDialog), findsNothing);
    expect(results, [null, null]);
  });

  testWidgets('passer du pied fixe à tout défile garde la saisie et le focus', (
    tester,
  ) async {
    await _open(
      tester,
      height: 600,
      content: const Column(
        children: [SizedBox(height: 60), TextField(), SizedBox(height: 60)],
      ),
    );
    await tester.enterText(find.byType(TextField), 'saisie');
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    await tester.pumpAndSettle();
    expect(_positions(tester).page.maxScrollExtent, 0);

    tester.view.viewInsets = const FakeViewPadding(bottom: 370);
    await tester.pumpAndSettle();
    expect(_positions(tester).page.maxScrollExtent, greaterThan(0));
    expect(find.text('saisie'), findsOneWidget);
    expect(
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
  });

  testWidgets('hauteur imposée : le pied reste en bas', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            height: 400,
            child: FooterScrollView(
              content: SizedBox(height: 50),
              footer: SizedBox(key: Key('pied'), height: 100),
            ),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(FooterScrollView));
    expect(box.height, 400);
    expect(tester.getRect(find.byKey(const Key('pied'))).bottom, box.bottom);
  });
}

/// Barre du contenu, dans celle de l'ensemble.
final _contentBar = find
    .descendant(
      of: find.byType(FooterScrollView),
      matching: find.byType(RawScrollbar),
    )
    .last;

final _paintsThumb = paints..rrect(color: AppColors.woodLight);
