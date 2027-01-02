import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const double _step = 0.25;

/// Hauteurs de l'écran où un doigt atteint [target], relevées tous les quarts de
/// pixel : ce qu'une cible voisine prend n'y est pas. [target] contient un seul
/// détecteur de geste.
///
/// Relevé au quart de sa largeur : le milieu d'un lien centré tombe entre les
/// deux boutons d'un pied, où rien ne prend l'appui.
({double top, double bottom, double height}) tapZone(
  WidgetTester tester,
  Finder target,
) {
  final rect = tester.getRect(_detectorOf(target));
  final x = rect.left + rect.width / 4;
  final (start, end) = _span(
    tester,
    target,
    from: rect.top - 60,
    to: rect.bottom + 60,
    at: (y) => Offset(x, y),
  );
  return (top: start, bottom: end, height: _rounded(end - start));
}

/// Comme [tapZone], en largeur, à mi-hauteur de [target].
({double left, double right, double width}) tapZoneAcross(
  WidgetTester tester,
  Finder target,
) {
  final rect = tester.getRect(_detectorOf(target));
  final (start, end) = _span(
    tester,
    target,
    from: rect.left - 60,
    to: rect.right + 60,
    at: (x) => Offset(x, rect.center.dy),
  );
  return (left: start, right: end, width: _rounded(end - start));
}

/// Au pas près, sans le reste des calculs en virgule flottante.
double _rounded(double length) => (length / _step).round() * _step;

Finder _detectorOf(Finder target) =>
    find.descendant(of: target, matching: find.byType(Listener));

(double, double) _span(
  WidgetTester tester,
  Finder target, {
  required double from,
  required double to,
  required Offset Function(double) at,
}) {
  final listener = tester.renderObject(_detectorOf(target));
  final hits = [
    for (var v = from; v < to; v += _step)
      if (tester
          .hitTestOnBinding(at(v))
          .path
          .any((entry) => entry.target == listener))
        v,
  ];
  final end = hits.first + hits.length * _step;
  expect(hits.last + _step, closeTo(end, 0.01), reason: 'zone sans trou');
  return (hits.first, end);
}
