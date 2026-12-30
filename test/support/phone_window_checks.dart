// Fenêtres et dialogues sur un vrai téléphone (ticket Project #7 #417) : marges
// système, clavier, et boutons du pied qu'un doigt peut réellement toucher.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/footer_scroll_view.dart';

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

  expect(tester.takeException(), isNull, reason: reason);
  expect(field.hitTestable(), findsOneWidget, reason: reason);
  _expectInside(tester.getRect(field), _window(tester), 'champ, $reason');
}

/// Tous les [buttons] répondent : sans défiler si le pied est fixe, après
/// défilement si tout défile. Renvoie `true` si le pied est fixe.
Future<bool> expectFooterReachable(
  WidgetTester tester,
  List<Finder> buttons, {
  String? reason,
}) async {
  final window = _window(tester);
  final screen = tester.view.physicalSize;
  _expectInside(
    window,
    Rect.fromLTRB(
      0,
      _systemMargin,
      screen.width,
      screen.height -
          math.max(tester.view.padding.bottom, tester.view.viewInsets.bottom),
    ),
    'fenêtre, $reason',
  );

  final page = tester.state<ScrollableState>(
    find
        .descendant(
          of: find.byType(FooterScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  final pinned = page.position.maxScrollExtent == 0;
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

Rect _window(WidgetTester tester) =>
    tester.getRect(find.byType(FooterScrollView));

void _expectInside(Rect inner, Rect outer, String reason) {
  expect(
    outer.inflate(0.01).expandToInclude(inner),
    outer.inflate(0.01),
    reason: '$reason : $inner dans $outer',
  );
}
