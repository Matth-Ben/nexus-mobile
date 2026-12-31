// Sélecteur segmenté de la Fiche V3 (ticket Project #7 #417, critères 1 à 10 de
// la spec) : `V3Apt.dc.html:29-32`, `V3SheetPV.dc.html:303-307`,
// `V3SheetRepos.dc.html:303-313`, `V3DeAvant.dc.html:345` (variante sombre).
//
// Thème et polices de l'app : sous un `MaterialApp` nu ou avec la police de
// test, une taille ou un interligne hérité de Material passerait inaperçu.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_control_surface.dart';
import 'package:personnages/core/widgets/sheet_segmented_control.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';

import 'display_scale_helpers.dart';

/// Marge latérale des fenêtres et de l'onglet Compétences dans ce ticket.
const _side = 22.0;

/// Monte un sélecteur de [labels], dont les valeurs sont leurs index, dans un
/// hôte plus haut que lui.
Future<List<int>> _pump(
  WidgetTester tester,
  List<String> labels, {
  int? value = 0,
  bool enabled = true,
  SheetControlSurface surface = SheetControlSurface.parchment,
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  final calls = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: TapTargetHost(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _side,
                vertical: 20,
              ),
              child: SheetSegmentedControl<int>(
                options: [
                  for (final (index, label) in labels.indexed)
                    SegmentedToggleOption(value: index, label: label),
                ],
                value: value,
                onChanged: enabled ? calls.add : null,
                surface: surface,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return calls;
}

final _track = find.byType(SheetSegmentedControl<int>);
final _segments = find.descendant(of: _track, matching: find.byType(InkWell));

List<Rect> _segmentRects(WidgetTester tester) => [
  for (var i = 0; i < _segments.evaluate().length; i++)
    tester.getRect(_segments.at(i)),
];

BoxDecoration _trackDecoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _track, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

/// Fond d'un segment (le premier `DecoratedBox` autour de son `InkWell`).
BoxDecoration _segmentDecoration(WidgetTester tester, int index) =>
    tester
            .widget<DecoratedBox>(
              find
                  .ancestor(
                    of: _segments.at(index),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

TextStyle _styleOf(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!;

/// Réduction appliquée par le `FittedBox` d'un libellé (1 : aucune).
double _shrinkOf(WidgetTester tester, String label) => tester
    .renderObject(find.text(label))
    .getTransformTo(null)
    .getMaxScaleOnAxis();

void main() {
  setUpAll(loadAppFonts);

  testWidgets('critère 1 : piste de 40, bordure 2, rayon 8, fond carte', (
    tester,
  ) async {
    await _pump(tester, ['Compétences', 'Aptitudes']);

    expect(tester.getSize(_track), const Size(390 - 2 * _side, 40));
    expect(
      _trackDecoration(tester),
      BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.woodLight, width: 2),
      ),
    );
  });

  for (final labels in [
    ['Compétences', 'Aptitudes'],
    ['Dégâts', 'Soins', 'PV temp.'],
    ['Aucun', '+1', '+2', '+3'],
  ]) {
    testWidgets('critère 2 : ${labels.length} segments de 30, égaux, à 3 l’un '
        'de l’autre et à 5 du bord de la piste', (tester) async {
      await _pump(tester, labels);

      final track = tester.getRect(_track);
      final rects = _segmentRects(tester);
      expect(rects, hasLength(labels.length));
      final width =
          (track.width - 10 - 3 * (labels.length - 1)) / labels.length;
      for (final rect in rects) {
        expect(rect.height, 30);
        expect(rect.top - track.top, 5);
        expect(rect.width, moreOrLessEquals(width, epsilon: 0.01));
      }
      expect(rects.first.left - track.left, 5);
      expect(track.right - rects.last.right, moreOrLessEquals(5));
      for (var i = 1; i < rects.length; i++) {
        expect(
          rects[i].left - rects[i - 1].right,
          moreOrLessEquals(3, epsilon: 0.01),
        );
      }
    });
  }

  testWidgets('critère 3 : segment actif doré, rayon 5, ombre de 2 et 1 de '
      'fond sous l’ombre ; l’inactif n’a rien', (tester) async {
    await _pump(tester, ['Repos court', 'Repos long'], value: 1);

    expect(
      _segmentDecoration(tester, 1),
      BoxDecoration(
        gradient: AppColors.primaryButtonGradient,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [
          BoxShadow(color: AppColors.primaryButtonShadow, offset: Offset(0, 2)),
        ],
      ),
    );
    expect(_segmentDecoration(tester, 0), const BoxDecoration());
    final innerBottom = tester.getRect(_track).bottom - 2;
    expect(innerBottom - (_segmentRects(tester)[1].bottom + 2), 1);
  });

  testWidgets('critère 4 : couleurs, une ligne, texte centré', (tester) async {
    await _pump(tester, ['Compétences', 'Aptitudes']);

    expect(_styleOf(tester, 'COMPÉTENCES').color, AppColors.woodDark);
    expect(_styleOf(tester, 'APTITUDES').color, AppColors.textSecondary);
    final rects = _segmentRects(tester);
    for (final (index, label) in ['COMPÉTENCES', 'APTITUDES'].indexed) {
      final text = tester.getRect(find.text(label));
      expect(
        (text.center - rects[index].center).distance,
        lessThan(0.5),
        reason: label,
      );
      // Chasse fixe, une ligne d'interligne 1, aucun interlettrage hérité.
      expect(text.width, moreOrLessEquals(label.length * 7.5, epsilon: 0.5));
      expect(text.height, lessThanOrEqualTo(8));
    }
  });

  group('critères 5 et 6 : taille du texte', () {
    const cases = <(List<String>, double)>[
      (['Compétences', 'Aptitudes'], 7.5),
      (['Dégâts', 'Soins', 'PV temp.'], 7.5),
      (['Repos court', 'Repos long'], 7.5),
      (['Lancer les dés', 'Valeur moyenne'], 7.5),
      (['Corps à corps', 'Distance'], 7.5),
      (['Aucun', '+1', '+2', '+3'], 7.5),
      (['Garder ma liste', 'Changer mes sorts'], 6.5),
      (['Keep my list', 'Change my spells'], 6.5),
      (['Normal', 'Avantage', 'Désavantage'], 6.5),
      (['Légère', 'Intermédiaire', 'Lourde'], 6.5),
    ];
    for (final (labels, size) in cases) {
      testWidgets('${labels.join(' / ')} : $size, quels que soient le segment '
          'actif et l’écran', (tester) async {
        for (final width in [390.0, 320.0]) {
          for (var value = 0; value < labels.length; value++) {
            await _pump(tester, labels, value: value, width: width);
            for (final label in labels) {
              expect(
                _styleOf(tester, label.toUpperCase()).fontSize,
                size,
                reason: '$label, segment $value, écran $width',
              );
            }
          }
        }
      });
    }

    testWidgets('sur 320 à ×1, aucun libellé en 7,5 ne rétrécit ; en 6,5, '
        'seul « Intermédiaire » le peut, de 5 % au plus', (tester) async {
      for (final (labels, size) in cases) {
        await _pump(tester, labels, width: 320);
        for (final label in labels) {
          final shrink = _shrinkOf(tester, label.toUpperCase());
          expect(
            shrink,
            label == 'Intermédiaire' ? greaterThan(0.95) : 1,
            reason: '$label ($size)',
          );
        }
      }
    });
  });

  testWidgets('critère 7 : aucune valeur, aucun segment doré', (tester) async {
    await _pump(tester, ['Courante', 'De guerre'], value: null);

    for (var i = 0; i < 2; i++) {
      expect(_segmentDecoration(tester, i), const BoxDecoration());
    }
    expect(_styleOf(tester, 'COURANTE').color, AppColors.textSecondary);
    expect(_styleOf(tester, 'DE GUERRE').color, AppColors.textSecondary);
  });

  group('critère 8 : zone de tap', () {
    testWidgets('44 de haut : 1 dp au-dessus et au-dessous de la piste', (
      tester,
    ) async {
      final calls = await _pump(tester, ['Dégâts', 'Soins', 'PV temp.']);
      final track = tester.getRect(_track);
      final rects = _segmentRects(tester);

      await tester.tapAt(Offset(rects[1].center.dx, track.top - 1));
      await tester.tapAt(Offset(rects[2].center.dx, track.bottom + 1));
      expect(calls, [1, 2]);

      await tester.tapAt(Offset(rects[1].center.dx, track.top - 3));
      await tester.tapAt(Offset(rects[1].center.dx, track.bottom + 3));
      expect(calls, [1, 2]);
    });

    testWidgets('chaque écart est partagé entre ses voisins, les bords vont '
        'aux segments extrêmes', (tester) async {
      final calls = await _pump(tester, [
        'Aucun',
        '+1',
        '+2',
        '+3',
      ], value: null);
      final track = tester.getRect(_track);
      final rects = _segmentRects(tester);

      for (final dy in [track.top + 1, track.center.dy, track.bottom - 1]) {
        for (final (index, rect) in rects.indexed) {
          calls.clear();
          await tester.tapAt(Offset(rect.left + 0.5, dy));
          await tester.tapAt(Offset(rect.right - 0.5, dy));
          await tester.tapAt(Offset(rect.left - 1.2, dy));
          await tester.tapAt(Offset(rect.right + 1.2, dy));
          expect(calls, List.filled(4, index), reason: 'segment $index, $dy');
        }
      }
      calls.clear();
      await tester.tapAt(Offset(track.left + 0.5, track.center.dy));
      await tester.tapAt(Offset(track.right - 0.5, track.center.dy));
      expect(calls, [0, 3]);
    });

    testWidgets('taper le segment actif ne fait rien', (tester) async {
      final calls = await _pump(tester, ['Repos court', 'Repos long']);
      await tester.tap(find.text('REPOS COURT'));
      expect(calls, isEmpty);
    });

    testWidgets('l’encre d’appui reste dans le segment, au rayon 5', (
      tester,
    ) async {
      await _pump(tester, ['Repos court', 'Repos long']);
      expect(tester.getSize(_segments.at(1)).height, 30);
      expect(
        tester.widget<InkWell>(_segments.at(1)).borderRadius,
        BorderRadius.circular(5),
      );
    });

    testWidgets('sans hôte autour : bords et écarts de la piste répondent', (
      tester,
    ) async {
      await useScaledView(tester, scale: 1, width: 390);
      final calls = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Center(
            child: SheetSegmentedControl<int>(
              options: const [
                SegmentedToggleOption(value: 0, label: 'Bonus'),
                SegmentedToggleOption(value: 1, label: 'Malus'),
              ],
              value: null,
              onChanged: calls.add,
            ),
          ),
        ),
      );
      final track = tester.getRect(_track);
      await tester.tapAt(track.topLeft + const Offset(20, 1));
      await tester.tapAt(track.bottomRight - const Offset(1, 20));
      await tester.tapAt(track.center + const Offset(0.5, 0));
      expect(calls, [0, 1, 1]);
    });
  });

  group('critère 9 : grande police', () {
    for (final labels in [
      ['Garder ma liste', 'Changer mes sorts'],
      ['Légère', 'Intermédiaire', 'Lourde'],
      ['Dégâts', 'Soins', 'PV temp.'],
    ]) {
      for (final width in [390.0, 320.0]) {
        testWidgets('${labels.join(' / ')}, écran $width : piste de 40, rien '
            'de coupé, ×2 et ×3 identiques à ×1,3', (tester) async {
          Map<String, Rect>? reference;
          for (final scale in [1.3, 2.0, 3.0]) {
            await _pump(tester, labels, width: width, scale: scale);
            expect(tester.takeException(), isNull);
            expect(tester.getSize(_track).height, 40);
            final rects = _segmentRects(tester);
            final texts = <String, Rect>{};
            for (final (index, label) in labels.indexed) {
              final finder = find.text(label.toUpperCase());
              final rect = tester.getRect(finder);
              texts[label] = rect;
              // Marge latérale minimale de 2.
              expect(
                rect.left,
                greaterThanOrEqualTo(rects[index].left + 2 - 0.01),
              );
              expect(
                rect.right,
                lessThanOrEqualTo(rects[index].right - 2 + 0.01),
              );
              final paragraph = tester.renderObject<RenderParagraph>(
                find.descendant(of: finder, matching: find.byType(RichText)),
              );
              expect(paragraph.didExceedMaxLines, isFalse);
              expect(paragraph.textScaler.scale(10), 13);
            }
            reference ??= texts;
            expect(texts, reference, reason: '×$scale');
          }
        });
      }
    }
  });

  testWidgets('critère 10 : segment actif annoncé sélectionné, dans un groupe '
      'exclusif', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, ['Compétences', 'Aptitudes']);

    for (final (label, selected) in [
      ('COMPÉTENCES', true),
      ('APTITUDES', false),
    ]) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(
          label: label,
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isSelected: selected,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
    }
    handle.dispose();
  });

  testWidgets('désactivé : opacité 0,6, aucun appui, annoncé', (tester) async {
    final handle = tester.ensureSemantics();
    final calls = await _pump(tester, [
      'Compétences',
      'Aptitudes',
    ], enabled: false);

    expect(
      tester
          .widget<Opacity>(
            find.descendant(of: _track, matching: find.byType(Opacity)).first,
          )
          .opacity,
      0.6,
    );
    final track = tester.getRect(_track);
    await tester.tap(find.text('APTITUDES'), warnIfMissed: false);
    await tester.tapAt(Offset(track.right - 40, track.top - 1));
    expect(calls, isEmpty);
    expect(
      tester.getSemantics(find.text('APTITUDES')),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('variante sombre (V3DeAvant) : piste de 43, bordure 1,5, '
      'segments de 34, inactif clair', (tester) async {
    await _pump(tester, [
      'Normal',
      'Avantage',
      'Désavantage',
    ], surface: SheetControlSurface.dark);

    expect(tester.getSize(_track).height, 43);
    expect(
      _trackDecoration(tester),
      BoxDecoration(
        color: AppColors.darkSegmentedTrack,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.woodLight, width: 1.5),
      ),
    );
    final track = tester.getRect(_track);
    for (final rect in _segmentRects(tester)) {
      expect(rect.height, 34);
      expect(rect.top - track.top, 4.5);
    }
    expect(_segmentDecoration(tester, 0).gradient, isNotNull);
    expect(_styleOf(tester, 'NORMAL').color, AppColors.woodDark);
    expect(_styleOf(tester, 'AVANTAGE').color, AppColors.textOnWoodMuted);
  });
}
