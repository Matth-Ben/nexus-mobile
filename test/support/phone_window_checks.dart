// Fenêtres et dialogues sur un vrai téléphone (ticket Project #7 #417) : marges
// système, clavier, et boutons du pied qu'un doigt peut réellement toucher.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/footer_scroll_view.dart';
import 'package:personnages/core/widgets/sheet_dialog.dart';
import 'package:personnages/core/widgets/sheet_window.dart';

const List<Size> phoneSizes = [Size(320, 568), Size(360, 640), Size(390, 844)];

const double _systemMargin = 24;
const double _keyboardHeight = 270;

/// Marges système en haut et en bas. À densité 1.
void usePhoneMargins(WidgetTester tester) {
  const margins = FakeViewPadding(top: _systemMargin, bottom: _systemMargin);
  tester.view
    ..viewInsets = FakeViewPadding.zero
    ..viewPadding = margins
    ..padding = margins;
}

/// Focalise le champ de la fenêtre et déroule le clavier en plusieurs images,
/// comme le système, puis vérifie que le champ entier reste visible.
Future<void> openKeyboardAndExpectField(
  WidgetTester tester, {
  String? reason,
}) async {
  final field = find.byType(TextField);
  await openKeyboardOn(tester, field);

  expect(tester.takeException(), isNull, reason: reason);
  expect(field.hitTestable(), findsOneWidget, reason: reason);
  _expectInside(tester.getRect(field), _window(tester), 'champ, $reason');
}

/// Focalise [field] et déroule le clavier en plusieurs images.
Future<void> openKeyboardOn(WidgetTester tester, Finder field) async {
  await tester.showKeyboard(field);
  tester.view.padding = const FakeViewPadding(top: _systemMargin);
  const steps = 5;
  for (var step = 1; step <= steps; step++) {
    tester.view.viewInsets = FakeViewPadding(
      bottom: _keyboardHeight * step / steps,
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pumpAndSettle();
}

/// Le curseur de [field] est au-dessus du clavier et dans la partie visible de
/// ce qui défile : un champ de plusieurs lignes peut dépasser, pas l'endroit où
/// l'on écrit.
void expectCaretVisible(WidgetTester tester, Finder field, {String? reason}) {
  final editable = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );
  final state = tester.state<EditableTextState>(editable);
  final render = state.renderEditable;
  final caret = render.getLocalRectForCaret(
    state.textEditingValue.selection.extent,
  );
  _expectInside(
    caret.shift(render.localToGlobal(Offset.zero)),
    _visibleArea(tester, field),
    'curseur, $reason',
  );
}

/// [banner] se voit en entier, au-dessus du clavier et dans la partie visible
/// de ce qui défile. Plus haut que cette place, il se voit depuis son début.
void expectBannerVisible(WidgetTester tester, Finder banner, {String? reason}) {
  final visible = _visibleArea(tester, banner);
  final rect = tester.getRect(banner);
  if (rect.height <= visible.height) {
    _expectInside(rect, visible, 'bandeau, $reason');
    return;
  }
  expect(
    rect.top,
    closeTo(visible.top, 0.01),
    reason: 'début du bandeau, $reason : $rect dans $visible',
  );
}

/// Partie de l'écran où [finder] peut se voir : entre les barres du système,
/// au-dessus du clavier et dans toutes les zones défilantes qui l'entourent.
Rect _visibleArea(WidgetTester tester, Finder finder) {
  var visible = _safeArea(tester);
  tester.element(finder).visitAncestorElements((element) {
    if (element.widget is Scrollable) {
      final box = element.renderObject! as RenderBox;
      visible = visible.intersect(box.localToGlobal(Offset.zero) & box.size);
    }
    return true;
  });
  return visible;
}

Rect _safeArea(WidgetTester tester) {
  final screen = tester.view.physicalSize;
  return Rect.fromLTRB(
    0,
    _systemMargin,
    screen.width,
    screen.height -
        math.max(tester.view.padding.bottom, tester.view.viewInsets.bottom),
  );
}

/// Tous les [buttons] répondent : sans défiler si le pied est fixe, après
/// défilement si tout défile. Renvoie `true` si le pied est fixe.
Future<bool> expectFooterReachable(
  WidgetTester tester,
  List<Finder> buttons, {
  String? reason,
}) async {
  final safe = _safeArea(tester);
  final frame = _window(tester);
  // Le fond d'une `SheetWindow` descend sous la barre système, pas ses boutons.
  final bottom = tester.any(find.byType(SheetWindow))
      ? tester.view.physicalSize.height
      : safe.bottom;
  _expectInside(
    frame,
    Rect.fromLTRB(safe.left, safe.top, safe.right, bottom),
    'fenêtre, $reason',
  );
  final window = frame.intersect(safe);

  // Le pied d'une `SheetWindow.search` ne défile jamais.
  final view = _footerScrollView;
  final pinned =
      !tester.any(view) ||
      tester
              .state<ScrollableState>(
                find
                    .descendant(of: view, matching: find.byType(Scrollable))
                    .first,
              )
              .position
              .maxScrollExtent ==
          0;
  for (final button in buttons) {
    if (!pinned) {
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
    }
    expect(button.hitTestable(), findsOneWidget, reason: '$button, $reason');
    _expectInside(tester.getRect(button), window, '$button, $reason');
  }
  return pinned;
}

/// Celui de la fenêtre : la page en dessous peut avoir le sien.
Finder get _footerScrollView => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is SheetWindow || widget is SheetDialog,
  ),
  matching: find.byType(FooterScrollView),
);

Rect _window(WidgetTester tester) {
  final view = _footerScrollView;
  return tester.getRect(tester.any(view) ? view : find.byType(SheetWindow));
}

void _expectInside(Rect inner, Rect outer, String reason) {
  expect(
    outer.inflate(0.01).expandToInclude(inner),
    outer.inflate(0.01),
    reason: '$reason : $inner dans $outer',
  );
}
