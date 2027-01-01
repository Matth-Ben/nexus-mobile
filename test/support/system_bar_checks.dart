// Écrans sous la barre d'état et la barre de navigation du système (ticket
// Project #7 #419) : icônes demandées au système, dernier élément au-dessus de
// la barre de navigation.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/snack_bar_footer.dart';

/// Barre de navigation en gestes, puis avec les trois boutons.
const List<double> navigationBarHeights = [24, 48];

/// Écran à densité 1, barre d'état de 47 et barre de navigation de [bottom].
void useSystemBars(
  WidgetTester tester, {
  required double bottom,
  Size size = const Size(390, 844),
}) {
  final margins = FakeViewPadding(top: 47, bottom: bottom);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..viewPadding = margins
    ..padding = margins;
  addTearDown(tester.view.reset);
}

/// Icônes de la barre d'état et de la barre de navigation : `light` sur un fond
/// foncé, `dark` sur un fond clair.
typedef SystemBarIcons = ({Brightness? top, Brightness? bottom});

const SystemBarIcons lightIcons = (
  top: Brightness.light,
  bottom: Brightness.light,
);
const SystemBarIcons darkIcons = (
  top: Brightness.dark,
  bottom: Brightness.dark,
);

/// Bandeau de bois en haut, parchemin en bas.
const SystemBarIcons woodHeaderIcons = (
  top: Brightness.light,
  bottom: Brightness.dark,
);

/// Icônes du dernier style réellement envoyé au système.
SystemBarIcons sentIcons() => (
  top: SystemChrome.latestStyle?.statusBarIconBrightness,
  bottom: SystemChrome.latestStyle?.systemNavigationBarIconBrightness,
);

/// Vérifie les icônes, l'absence de fond derrière les deux barres, puis que
/// tout défile au-dessus de la barre de navigation, sans marge en double.
Future<void> expectSystemBars(
  WidgetTester tester, {
  required SystemBarIcons icons,
  Size size = const Size(390, 844),
}) async {
  final ends = <double>[];
  for (final bar in [0.0, ...navigationBarHeights]) {
    useSystemBars(tester, bottom: bar, size: size);
    await settle(tester);
    ends.add(await _lowestElement(tester));
    if (bar == 0) continue;

    expect(sentIcons(), icons, reason: 'icônes, barre de $bar');
    final style = SystemChrome.latestStyle!;
    expect(style.statusBarColor, Colors.transparent);
    expect(style.systemNavigationBarColor, Colors.transparent);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
    expect(
      ends.last,
      lessThanOrEqualTo(size.height - bar),
      reason: 'dernier élément, barre de $bar',
    );
  }
  const added = [24, 24];
  for (final (i, height) in added.indexed) {
    expect(
      ends[i] - ends[i + 1],
      inInclusiveRange(0, height),
      reason: 'marge comptée une seule fois : $ends',
    );
  }
}

/// Boîte visible du message, hors marges extérieures.
Rect messageBox(WidgetTester tester) => tester.getRect(
  find
      .descendant(of: find.byType(SnackBar), matching: find.byType(Material))
      .first,
);

/// Taille du texte [message] telle qu'affichée : police 12 de la planche, x
/// échelle du système, x réduction d'un message trop long.
double messageFontSize(WidgetTester tester, String message) {
  final text = find.text(message);
  final reduction =
      tester.getRect(text).width /
      tester.renderObject<RenderBox>(text).size.width;
  return MediaQuery.textScalerOf(tester.element(text)).scale(12) * reduction;
}

/// Montre un message de deux phrases et vérifie sa vraie place : à 10 au-dessus
/// du pied de la page, ou de la barre de navigation quand ce pied défile
/// ([pinned] à `false`), sans passer sous la barre d'état ni sous la taille de
/// la planche.
Future<void> expectMessageAboveFooter(
  WidgetTester tester, {
  bool pinned = true,
}) async {
  const message =
      'Emplacement de niveau 1 utilisé. Sera synchronisé dès le retour du '
      'réseau.';
  final footer = find.byType(SnackBarFooter);
  final messenger = ScaffoldMessenger.of(tester.element(footer));
  messenger.showSnackBar(const SnackBar(content: Text(message)));
  await settle(tester);
  expect(tester.takeException(), isNull);

  final view = tester.view;
  final limit = pinned
      ? tester.getRect(footer).top
      : (view.physicalSize.height - view.viewPadding.bottom) /
            view.devicePixelRatio;
  final box = messageBox(tester);
  expect(box.bottom, closeTo(limit - 10, 0.01));
  expect(box.top, greaterThanOrEqualTo(view.viewPadding.top));
  expect(messageFontSize(tester, message), greaterThanOrEqualTo(12));

  messenger.removeCurrentSnackBar();
  await settle(tester);
}

/// `pumpAndSettle` sans attendre un indicateur de chargement.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Défile tout jusqu'en bas et renvoie le bas du dernier texte, icône, champ ou
/// bouton visible.
Future<double> _lowestElement(WidgetTester tester) async {
  // Plusieurs passes : une liste paresseuse s'allonge en défilant.
  for (var pass = 0; pass < 4; pass++) {
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    )) {
      final position = state.position;
      if (position.axis == Axis.vertical && position.hasContentDimensions) {
        position.jumpTo(position.maxScrollExtent);
      }
    }
    await settle(tester);
  }
  var lowest = 0.0;
  for (final element
      in find
          .byWidgetPredicate(
            (widget) =>
                widget is RichText ||
                widget is TextField ||
                widget is InkResponse ||
                widget is ButtonStyleButton,
          )
          .evaluate()) {
    final rect = _visibleRect(element);
    if (rect.height > 0 && rect.bottom > lowest) lowest = rect.bottom;
  }
  expect(lowest, greaterThan(0), reason: 'aucun élément à mesurer');
  return lowest;
}

/// Partie de [element] que ses zones défilantes laissent voir.
Rect _visibleRect(Element element) {
  Rect rectOf(Element e) {
    final box = e.renderObject! as RenderBox;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  var rect = rectOf(element);
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget is Scrollable) rect = rect.intersect(rectOf(ancestor));
    return true;
  });
  return rect;
}
