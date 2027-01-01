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
  final detector = find.descendant(of: target, matching: find.byType(Listener));
  final listener = tester.renderObject(detector);
  final rect = tester.getRect(detector);
  final x = rect.left + rect.width / 4;
  final hits = [
    for (var y = rect.top - 60; y < rect.bottom + 60; y += _step)
      if (tester
          .hitTestOnBinding(Offset(x, y))
          .path
          .any((entry) => entry.target == listener))
        y,
  ];
  final zone = (
    top: hits.first,
    bottom: hits.last + _step,
    height: hits.length * _step,
  );
  expect(zone.height, zone.bottom - zone.top, reason: 'zone sans trou');
  return zone;
}
