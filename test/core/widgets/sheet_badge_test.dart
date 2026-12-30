// Tests de `SheetBadge` (T4 de `docs/audit-maquettes-fiche-v3.md`, ticket
// Project #7 #416) : valeurs des planches Fiche V3.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';

Future<void> _pump(WidgetTester tester, Widget badge) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: badge),
      ),
    ),
  );
}

Container _container(WidgetTester tester) => tester.widget<Container>(
  find.descendant(
    of: find.byType(SheetBadge),
    matching: find.byType(Container),
  ),
);

void main() {
  const cases = {
    SheetBadgeVariant.outline: (
      null,
      AppColors.dividerMuted,
      1.0,
      AppColors.textMuted,
    ),
    SheetBadgeVariant.strong: (
      AppColors.parchmentCard,
      AppColors.woodLight,
      1.5,
      AppColors.textPrimary,
    ),
    SheetBadgeVariant.filled: (
      AppColors.parchmentCardAlt,
      AppColors.dividerMuted,
      1.0,
      AppColors.textPrimary,
    ),
    SheetBadgeVariant.gold: (
      null,
      AppColors.woodLight,
      1.0,
      AppColors.woodDark,
    ),
    SheetBadgeVariant.teal: (
      AppColors.activeSlotBadgeBackground,
      AppColors.accentTeal,
      1.0,
      AppColors.activeSlotBadgeText,
    ),
    SheetBadgeVariant.violet: (
      AppColors.conditionAccentBackground,
      AppColors.accentViolet,
      1.0,
      AppColors.accentVioletDark,
    ),
    SheetBadgeVariant.brick: (
      AppColors.alertBannerBackground,
      AppColors.accentBrick,
      1.0,
      AppColors.accentBrick,
    ),
  };

  for (final entry in cases.entries) {
    testWidgets('variante ${entry.key.name} : fond, bordure, texte', (
      tester,
    ) async {
      await _pump(tester, SheetBadge('+7', variant: entry.key));
      final (background, borderColor, borderWidth, textColor) = entry.value;

      final container = _container(tester);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, background);
      if (entry.key == SheetBadgeVariant.gold) {
        expect(decoration.gradient, AppColors.primaryButtonGradient);
      }
      final border = decoration.border! as Border;
      expect(border.top.color, borderColor);
      expect(border.top.width, borderWidth);
      expect(decoration.borderRadius, BorderRadius.circular(4));
      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      );

      final text = tester.widget<Text>(find.text('+7'));
      expect(text.style!.fontFamily, 'WorkSans');
      expect(text.style!.fontSize, 10);
      expect(text.style!.fontWeight, FontWeight.w800);
      expect(text.style!.color, textColor);
      expect(text.maxLines, 1);
    });
  }

  testWidgets('largeur et hauteur au contenu', (tester) async {
    await _pump(tester, const SheetBadge('Niv. 3'));
    final badge = tester.getSize(find.byType(SheetBadge));
    final text = tester.getSize(find.text('Niv. 3'));
    // Padding 6×2 + bordure 1 de chaque côté.
    expect(badge.width, text.width + 14);
    expect(badge.height, text.height + 6);
  });

  testWidgets('mini concentration : 8/800, padding 3×0, rayon 3, violet', (
    tester,
  ) async {
    await _pump(tester, const SheetBadge.concentration('C'));
    final container = _container(tester);
    expect(container.padding, const EdgeInsets.symmetric(horizontal: 3));
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(3));
    expect(decoration.color, AppColors.conditionAccentBackground);
    expect(
      decoration.border,
      Border.all(color: AppColors.accentViolet, width: 1),
    );
    final text = tester.widget<Text>(find.text('C'));
    expect(text.style!.fontSize, AppTypography.badgeMini.fontSize);
    expect(text.style!.fontSize, 8);
    expect(text.style!.fontWeight, FontWeight.w800);
    expect(text.style!.color, AppColors.accentVioletDark);
  });

  testWidgets('mini origine : 8,5/700, padding 4×0, rayon 3, sarcelle', (
    tester,
  ) async {
    await _pump(tester, const SheetBadge.origin('Aasimar'));
    final container = _container(tester);
    expect(container.padding, const EdgeInsets.symmetric(horizontal: 4));
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(3));
    expect(decoration.color, AppColors.activeSlotBadgeBackground);
    expect(
      decoration.border,
      Border.all(color: AppColors.accentTeal, width: 1),
    );
    final text = tester.widget<Text>(find.text('Aasimar'));
    expect(text.style!.fontSize, 8.5);
    expect(text.style!.fontWeight, FontWeight.w700);
    expect(text.style!.color, AppColors.activeSlotBadgeText);
  });

  testWidgets('icône facultative : 10, à 3 du texte, dans sa couleur', (
    tester,
  ) async {
    await _pump(
      tester,
      const SheetBadge(
        'DOMAINE',
        variant: SheetBadgeVariant.filled,
        icon: Icons.lock_outline,
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.lock_outline));
    expect(icon.color, AppColors.textPrimary);
    expect(icon.size, 10);
    expect(
      tester.getRect(find.text('DOMAINE')).left -
          tester.getRect(find.byIcon(Icons.lock_outline)).right,
      3,
    );
  });

  testWidgets('borné par son parent : ellipse sur une ligne', (tester) async {
    await _pump(
      tester,
      const SizedBox(
        width: 60,
        child: Row(
          children: [
            Flexible(child: SheetBadge('Sort : Lumière, Thaumaturgie')),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(SheetBadge)).width,
      lessThanOrEqualTo(60),
    );
  });
}
