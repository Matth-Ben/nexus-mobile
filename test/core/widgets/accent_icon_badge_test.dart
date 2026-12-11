// Test de widget de [AccentIconBadge] — couvre spécifiquement la correction
// de contraste apportée en revue direction-artistique de l'onglet
// "Inventaire" (`character_inventory_item_card.dart`, catégorie
// "objet magique" en fond `AppColors.goldEnd`) : l'icône blanche par défaut
// est illisible sur ce fond (~2,7:1, sous le seuil WCAG 3:1 pour les
// composants graphiques).

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/accent_icon_badge.dart';

// Contraste WCAG — même calcul que
// `test/features/combat/presentation/combat_contrast_test.dart` (dupliqué
// plutôt que partagé, même rationale que le reste de ce dépôt : voir sa
// documentation de classe).
double _luminance(Color color) {
  double channel(double value) => value <= 0.03928
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  // Tokens ajoutés par le ticket Project #7 "Icônes par catégorie d'objet +
  // catégories manquantes" (11/12/2026) — badge de catégorie « Consommable »/
  // « Trésor » d'un objet personnalisé
  // (`domain/inventory_category_rules.dart`), contraste vérifié par
  // `direction-artistique` sur `AppColors.parchmentCard` (fond de la carte
  // qui porte le badge).
  group(
    'contraste des nouveaux tokens d\'accent (fond parchemin de carte)',
    () {
      test('accentGreen ≥ 4,5:1 sur parchment.card (spec DA : 4,53:1)', () {
        expect(
          _contrast(AppColors.accentGreen, AppColors.parchmentCard),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('accentRose ≥ 5:1 sur parchment.card (spec DA : 5,08:1)', () {
        expect(
          _contrast(AppColors.accentRose, AppColors.parchmentCard),
          greaterThanOrEqualTo(5),
        );
      });
    },
  );

  Future<Icon> pumpAndGetIcon(WidgetTester tester, Color color) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccentIconBadge(icon: Icons.auto_awesome, color: color),
        ),
      ),
    );
    return tester.widget<Icon>(find.byType(Icon));
  }

  testWidgets('icône assombrie (woodDark) sur fond goldEnd', (tester) async {
    final icon = await pumpAndGetIcon(tester, AppColors.goldEnd);
    expect(icon.color, AppColors.woodDark);
  });

  testWidgets('icône blanche (défaut) sur les autres couleurs de fond', (
    tester,
  ) async {
    final icon = await pumpAndGetIcon(tester, AppColors.accentBrick);
    expect(icon.color, Colors.white);
  });
}
