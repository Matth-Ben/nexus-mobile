import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/dice3d/die_geometries.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_static_face.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

Color _borderColor(WidgetTester tester) {
  final container = tester.widget<Container>(find.byType(Container));
  final decoration = container.decoration! as BoxDecoration;
  return decoration.border!.top.color;
}

void main() {
  group('DieStaticFace : repli statique, tous les types de dé', () {
    for (final kind in DieKind.values) {
      for (final value in {1, kind.sides}) {
        testWidgets('$kind, valeur $value : affichée, bordure wood.light '
            'par défaut', (tester) async {
          await _pump(tester, DieStaticFace(value: value));
          expect(find.text('$value'), findsOneWidget);
          expect(_borderColor(tester), AppColors.woodLight);
        });
      }
    }

    testWidgets('émphase 20 naturel : bordure dorée', (tester) async {
      await _pump(
        tester,
        const DieStaticFace(
          value: 20,
          emphasis: DieStaticFaceEmphasis.naturalTwenty,
        ),
      );
      expect(_borderColor(tester), AppColors.goldEnd);
    });

    testWidgets('émphase 1 naturel : bordure brique', (tester) async {
      await _pump(
        tester,
        const DieStaticFace(
          value: 1,
          emphasis: DieStaticFaceEmphasis.naturalOne,
        ),
      );
      expect(_borderColor(tester), AppColors.accentBrick);
    });

    testWidgets('d12 : valeur 12 (deux chiffres) affichée sans exception', (
      tester,
    ) async {
      await _pump(tester, const DieStaticFace(value: 12));
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('taille minimale 88 dp même pour une petite valeur', (
      tester,
    ) async {
      await _pump(tester, const DieStaticFace(value: 1));
      final size = tester.getSize(find.byType(Container).first);
      expect(size.width, greaterThanOrEqualTo(88));
      expect(size.height, greaterThanOrEqualTo(88));
    });
  });
}
