// Pied des fenêtres de la Fiche V3 (ticket Project #7 #417, critères 13 à 21 de
// la spec et tableau de son § 2.4) : `V3SheetPV.dc.html:316`,
// `V3SheetClasses.dc.html:313`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';

import '../../support/tap_zone.dart';
import 'display_scale_helpers.dart';

/// Marges latérales des fenêtres dans ce ticket.
const _side = 22.0;

const _content = Key('contenu');

SheetButton _secondary(String label, {VoidCallback? onPressed}) => SheetButton(
  key: const Key('gauche'),
  label: label,
  role: SheetButtonRole.secondary,
  onPressed: onPressed ?? () {},
);

SheetButton _primary(
  String label, {
  VoidCallback? onPressed,
  bool isLoading = false,
  Widget? icon,
}) => SheetButton(
  key: const Key('droite'),
  label: label,
  role: SheetButtonRole.primary,
  isLoading: isLoading,
  icon: icon,
  onPressed: onPressed ?? () {},
);

Future<void> _pump(
  WidgetTester tester,
  SheetFooter footer, {
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          // Comme dans les fenêtres : colonne calée à gauche, largeur non
          // imposée au pied.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(key: _content, height: 50),
              footer,
            ],
          ),
        ),
      ),
    ),
  );
}

final _left = find.byKey(const Key('gauche'));
final _right = find.byKey(const Key('droite'));

int _linesOf(WidgetTester tester, String label, double scale) =>
    (tester.getSize(find.text(label)).height / (8.5 * 1.4 * scale)).round();

/// Rangée : même haut, même hauteur, parts égales, écart 10.
void _expectRow(WidgetTester tester, double width) {
  final left = tester.getRect(_left);
  final right = tester.getRect(_right);
  expect(left.top, right.top);
  expect(left.height, right.height);
  expect(left.height, greaterThanOrEqualTo(46));
  expect(left.width, moreOrLessEquals(right.width, epsilon: 0.01));
  expect(left.left, _side);
  expect(right.left - left.right, moreOrLessEquals(10, epsilon: 0.01));
  expect(right.right, moreOrLessEquals(width - _side, epsilon: 0.01));
}

/// Pile : bouton de droite en haut, pleine largeur, écart 10.
void _expectStack(WidgetTester tester, double width) {
  final left = tester.getRect(_left);
  final right = tester.getRect(_right);
  for (final rect in [left, right]) {
    expect(rect.left, _side);
    expect(rect.right, width - _side);
    expect(rect.height, greaterThanOrEqualTo(46));
  }
  expect(left.top - right.bottom, 10);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('critères 13 et 14 : parts égales, écart 10, 14 sous le contenu, '
      'action à droite', (tester) async {
    await _pump(
      tester,
      SheetFooter(left: _secondary('Annuler'), right: _primary('Infliger')),
    );

    _expectRow(tester, 390);
    expect(tester.getSize(_left), const Size(168, 46));
    expect(
      tester.getRect(_right).top - tester.getRect(find.byKey(_content)).bottom,
      14,
    );
  });

  testWidgets('marge haute réglable (deuxième pied d’une fenêtre à trois '
      'actions)', (tester) async {
    await _pump(
      tester,
      SheetFooter(
        topMargin: SheetFooter.gap,
        left: _secondary('Annuler'),
        right: _primary('Infliger'),
      ),
    );
    expect(
      tester.getRect(_right).top - tester.getRect(find.byKey(_content)).bottom,
      10,
    );
  });

  testWidgets('critère 15 : bouton seul, largeur du contenu, 14 au-dessus', (
    tester,
  ) async {
    await _pump(tester, SheetFooter(right: _primary('Monter de niveau')));

    final rect = tester.getRect(_right);
    expect(rect.size, const Size(390 - 2 * _side, 46));
    expect(rect.top - tester.getRect(find.byKey(_content)).bottom, 14);
  });

  group('rangée ou pile (critères 16 à 20, § 2.4)', () {
    const scales = [1.0, 1.3, 1.5, 2.0, 3.0];
    // Par couple de libellés et par écran, les tailles de police qui empilent.
    const all = [1.0, 1.3, 1.5, 2.0, 3.0];
    const cases = <(String, String, double, List<double>)>[
      ('Annuler', 'Infliger', 390, []),
      ('Annuler', 'Infliger', 320, []),
      ('Annuler', 'Appliquer', 390, []),
      ('Annuler', 'Appliquer', 320, []),
      ('Annuler', 'Enregistrer', 390, []),
      ('Annuler', 'Enregistrer', 320, [1.3, 1.5, 2.0, 3.0]),
      ('Réinitialiser', 'Appliquer', 390, [1.5, 2.0, 3.0]),
      ('Réinitialiser', 'Appliquer', 320, [1.3, 1.5, 2.0, 3.0]),
      ('Annuler', 'Ajouter la récompense', 390, []),
      ('Annuler', 'Dissoudre définitivement', 390, [1.5, 2.0, 3.0]),
      ('Annuler', 'Tout garder comme éléments personnalisés', 390, all),
    ];
    for (final (left, right, width, stacked) in cases) {
      testWidgets('$left / $right, écran ${width.toInt()} : '
          '${stacked.isEmpty ? 'toujours en rangée' : 'empilé à $stacked'}', (
        tester,
      ) async {
        double? cappedHeight;
        for (final scale in scales) {
          await _pump(
            tester,
            SheetFooter(left: _secondary(left), right: _primary(right)),
            width: width,
            scale: scale,
          );
          if (stacked.contains(scale)) {
            _expectStack(tester, width);
          } else {
            _expectRow(tester, width);
          }
          // Aucun débordement, aucun mot coupé, aucun texte sous 8,5.
          expect(expectDisplayTextSane(tester, minSize: 8.5), 2);
          for (final paragraph in displayParagraphs(tester)) {
            expect(paragraph.didExceedMaxLines, isFalse);
          }
          // ×2 et ×3 rendent comme ×1,5.
          final height = tester.getSize(find.byType(SheetFooter)).height;
          if (scale == 1.5) cappedHeight = height;
          if (scale > 1.5) expect(height, cappedHeight);
        }
      });
    }
  });

  testWidgets('critère 16 : ANNULER / AJOUTER LA RÉCOMPENSE, 2 lignes à '
      'droite, les deux boutons à 46', (tester) async {
    await _pump(
      tester,
      SheetFooter(
        left: _secondary('Annuler'),
        right: _primary('Ajouter la récompense'),
      ),
    );
    _expectRow(tester, 390);
    expect(_linesOf(tester, 'AJOUTER LA RÉCOMPENSE', 1), 2);
    expect(_linesOf(tester, 'ANNULER', 1), 1);
    expect(tester.getSize(_left).height, 46);
  });

  testWidgets('critère 19 : à ×1,5, le bouton d’une ligne prend la hauteur de '
      'son voisin de deux lignes (environ 48)', (tester) async {
    await _pump(
      tester,
      SheetFooter(
        left: _secondary('Annuler'),
        right: _primary('Ajouter la récompense'),
      ),
      scale: 1.5,
    );
    _expectRow(tester, 390);
    expect(
      tester.getSize(_left).height,
      moreOrLessEquals(2 * 8.5 * 1.4 * 1.5 + 12, epsilon: 1),
    );
  });

  testWidgets('l’icône compte dans la place du libellé', (tester) async {
    // 14 caractères : 119 pour 121 de place sur 320, 99 avec une icône.
    for (final (icon, stacked) in [
      (null, false),
      (const Icon(Icons.casino), true),
    ]) {
      await _pump(
        tester,
        SheetFooter(
          left: _secondary('Fermer'),
          right: _primary('Définitivement', icon: icon),
        ),
        width: 320,
      );
      (stacked ? _expectStack : _expectRow)(tester, 320);
      expectDisplayTextSane(tester, minSize: 8.5);
    }
  });

  testWidgets('critère 21 : pendant le chargement de l’un, aucun des deux ne '
      'répond, la hauteur du pied ne change pas', (tester) async {
    var taps = 0;
    SheetFooter footer({required bool isLoading}) => SheetFooter(
      left: _secondary('Annuler', onPressed: () => taps++),
      right: _primary(
        'Enregistrer',
        isLoading: isLoading,
        onPressed: () => taps++,
      ),
    );
    await _pump(tester, footer(isLoading: false));
    final height = tester.getSize(find.byType(SheetFooter)).height;
    await tester.tap(_left);
    await tester.tap(_right);
    expect(taps, 2);

    await _pump(tester, footer(isLoading: true));
    expect(tester.getSize(find.byType(SheetFooter)).height, height);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<SheetButton>(_left).onPressed, isNull);
    await tester.tap(_left);
    await tester.tap(_right);
    expect(taps, 2);
  });

  testWidgets('chargement du bouton de gauche : celui de droite est bloqué', (
    tester,
  ) async {
    await _pump(
      tester,
      SheetFooter(
        left: SheetButton(
          key: const Key('gauche'),
          label: 'Supprimer',
          role: SheetButtonRole.destructive,
          isLoading: true,
          onPressed: () {},
        ),
        right: _primary('Garder', icon: const Icon(Icons.casino)),
      ),
    );
    final right = tester.widget<SheetButton>(_right);
    expect(right.onPressed, isNull);
    expect(right.isLoading, isFalse);
    // La copie bloquée garde tout le reste.
    expect(right.role, SheetButtonRole.primary);
    expect(find.byIcon(Icons.casino), findsOneWidget);
  });

  group('étages (ticket Project #7 #418, § 1.7 de la spec)', () {
    SheetFooter staged({VoidCallback? onLink}) => SheetFooter(
      message: const Text('Il manque un nom', key: Key('message')),
      left: _secondary('Annuler'),
      right: _primary('Enregistrer'),
      caption: const Text('Légende', key: Key('légende')),
      secondRow: SheetFooter(
        right: SheetButton(
          key: const Key('second'),
          label: 'Retirer',
          role: SheetButtonRole.destructive,
          onPressed: () {},
        ),
        caption: SheetFooterLink(
          label: 'Tout décocher',
          onPressed: onLink ?? () {},
        ),
      ),
    );

    for (final width in [390.0, 320.0]) {
      for (final scale in [1.0, 1.5, 3.0]) {
        testWidgets('${width.toInt()}, ×$scale : 14 sous le contenu, puis 10 '
            'entre message, boutons, légende, seconde rangée et lien', (
          tester,
        ) async {
          await _pump(tester, staged(), width: width, scale: scale);
          expect(tester.takeException(), isNull);

          final content = tester.getRect(find.byKey(_content));
          final message = tester.getRect(find.byKey(const Key('message')));
          final buttons = tester
              .getRect(_left)
              .expandToInclude(tester.getRect(_right));
          final caption = tester.getRect(find.byKey(const Key('légende')));
          final second = tester.getRect(find.byKey(const Key('second')));
          final link = tester.getRect(find.byType(SheetFooterLink));
          expect(message.top - content.bottom, 14);
          expect(buttons.top - message.bottom, closeTo(10, 0.01));
          expect(caption.top - buttons.bottom, closeTo(10, 0.01));
          expect(second.top - caption.bottom, closeTo(10, 0.01));
          expect(link.top - second.bottom, closeTo(10, 0.01));
          expect(second.width, width - 2 * _side);
        });
      }
    }

    // Sans clé : avec la leur, les boutons seraient gardés quoi que fasse le
    // pied.
    SheetButton keyless(String label, SheetButtonRole role) =>
        SheetButton(label: label, role: role, onPressed: () {});
    for (final left in [null, keyless('Annuler', SheetButtonRole.secondary)]) {
      testWidgets('${left == null ? 'un bouton' : 'deux boutons'} : gardés '
          'quand un étage apparaît ou disparaît, pour un lecteur d\'écran posé '
          'dessus', (tester) async {
        final handle = tester.ensureSemantics();
        final right = keyless('Enregistrer', SheetButtonRole.primary);
        const message = Text('Il manque un nom');
        const caption = Text('Légende');
        final buttons = [
          for (final label in ['ENREGISTRER', if (left != null) 'ANNULER'])
            find.widgetWithText(SheetButton, label),
        ];

        await _pump(tester, SheetFooter(left: left, right: right));
        final elements = [for (final button in buttons) tester.element(button)];
        final nodes = [
          for (final button in buttons) tester.getSemantics(button).id,
        ];
        for (final (name, footer) in [
          ('message', SheetFooter(left: left, right: right, message: message)),
          (
            'légende à la place du message',
            SheetFooter(left: left, right: right, caption: caption),
          ),
          (
            'tous les étages',
            SheetFooter(
              left: left,
              right: right,
              message: message,
              caption: caption,
              secondRow: const SheetFooter(
                right: SheetButton(
                  label: 'Retirer',
                  role: SheetButtonRole.destructive,
                  onPressed: null,
                ),
              ),
            ),
          ),
          ('rien', SheetFooter(left: left, right: right)),
        ]) {
          await _pump(tester, footer);
          for (final (index, button) in buttons.indexed) {
            expect(tester.element(button), same(elements[index]), reason: name);
            expect(tester.getSemantics(button).id, nodes[index], reason: name);
          }
        }
        handle.dispose();
      });
    }

    testWidgets('lien : 13/700 textSecondary, centré, zone de toucher de 44 '
        'sans mordre sur les boutons, lu comme un bouton', (tester) async {
      final handle = tester.ensureSemantics();
      var links = 0;
      await useScaledView(tester, scale: 1, width: 390);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: TapTargetHost(
              child: Padding(
                padding: const EdgeInsets.all(_side),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SheetFooter(
                    right: _primary('Enregistrer'),
                    caption: SheetFooterLink(
                      label: 'Tout décocher',
                      icon: Icons.remove_circle_outline,
                      onPressed: () => links++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final text = tester.widget<Text>(find.text('Tout décocher')).style!;
      expect(text.fontSize, 13);
      expect(text.fontWeight, FontWeight.w700);
      expect(text.color, AppColors.textSecondary);

      final link = tester.getRect(
        find.descendant(
          of: find.byType(SheetFooterLink),
          matching: find.byType(InkWell),
        ),
      );
      expect(link.center.dx, 195);
      expect(link.height, lessThan(24));
      // Du bouton, qui garde toute sa zone, à 44 plus bas.
      final button = tester.getRect(_right);
      final zone = tapZone(tester, find.byType(SheetFooterLink));
      expect(zone.height, closeTo(44, 0.25));
      expect(zone.top, closeTo(button.bottom, 0.25));
      expect(tapZone(tester, _right).height, closeTo(button.height, 0.25));
      await tester.tapAt(Offset(195, zone.top + 0.5));
      expect(links, 1);
      await tester.tapAt(Offset(195, zone.bottom - 0.5));
      expect(links, 2);
      await tester.tapAt(button.bottomCenter + _justAbove);
      expect(links, 2);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Tout décocher')),
        isSemantics(
          label: 'Tout décocher',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('lien désactivé : estompé et inerte', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SheetFooter(
          right: _primary('Enregistrer'),
          caption: const SheetFooterLink(
            label: 'Tout décocher',
            onPressed: null,
          ),
        ),
      );
      expect(
        tester
            .widget<Opacity>(
              find.descendant(
                of: find.byType(SheetFooterLink),
                matching: find.byType(Opacity),
              ),
            )
            .opacity,
        0.6,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Tout décocher')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });
  });
}

const _justAbove = Offset(0, -2);
