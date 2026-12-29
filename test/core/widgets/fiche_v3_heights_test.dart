// Hauteurs réelles des composants de la Fiche V3 (ticket Project #7 #416,
// dette D407) : vraies polices et thème de l'app. Sous un `MaterialApp` nu ou
// avec la police de test, un interligne oublié dans `AppTypography` (donc
// hérité du 1,43 du thème Material) passerait inaperçu.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/display_text.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/stat_tile.dart';
import 'package:personnages/features/characters/domain/saving_throw_calculator.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_chip.dart';
import 'package:personnages/features/characters/presentation/widgets/character_saving_throws_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import 'display_scale_helpers.dart';

/// Monte [child] sur la largeur utile d'une carte de planche (390 − 2 × 16).
Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('fr'),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 390 - 32, child: child),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadAppFonts);

  double heightOf(WidgetTester tester, Finder finder) =>
      tester.getSize(finder).height;

  testWidgets('en-tête de carte : titre et lien de 12, plus la marge de 6', (
    tester,
  ) async {
    await _pump(
      tester,
      SheetCard(
        title: 'Sorts prêts',
        trailing: SheetCardLink(label: 'Gérer ›', onTap: () {}),
        child: const SizedBox(height: 40),
      ),
    );

    expect(heightOf(tester, find.text('SORTS PRÊTS')), 12);
    expect(heightOf(tester, find.text('Gérer ›')), 12);
    expect(heightOf(tester, find.byType(SheetCardHeader)), 12 + 6);
    // Bordures 2 + 2, paddings 9 + 4, en-tête, contenu.
    expect(heightOf(tester, find.byType(SheetCard)), 4 + 13 + 18 + 40);
  });

  testWidgets('jets de sauvegarde : la légende n’agrandit pas l’en-tête', (
    tester,
  ) async {
    await _pump(
      tester,
      CharacterSavingThrowsCard(
        results: SavingThrowCalculator.computeAll(
          abilityScores: const {'str': 16},
          proficientAbilities: const {'str'},
          proficiencyBonus: 2,
        ),
      ),
    );

    expect(heightOf(tester, find.text('maîtrisé')), 12);
    expect(heightOf(tester, find.byType(SheetCardHeader)), 12 + 6);
  });

  testWidgets('pastille : 18 (12 de texte, padding 2 et bordure 1 par côté), '
      'puce de nom : 20', (tester) async {
    await _pump(
      tester,
      const Wrap(
        children: [
          SheetBadge('Niv. 1'),
          SheetBadge('EN MAIN', variant: SheetBadgeVariant.teal),
          CharacterNameTagChip(name: 'légère'),
        ],
      ),
    );

    for (final badge in find.byType(SheetBadge).evaluate()) {
      expect(badge.size!.height, 18);
    }
    expect(heightOf(tester, find.byType(CharacterNameTagChip)), 20);
  });

  testWidgets('tuile de stat 44, textes à leur taille (aucune réduction)', (
    tester,
  ) async {
    await _pump(
      tester,
      const Row(
        children: [
          Expanded(
            child: StatTile(label: 'VITESSE', value: '9 m'),
          ),
          SizedBox(width: 8),
          Expanded(
            child: StatTile(
              label: 'DISCRÉTION',
              value: 'Normale',
              textValue: true,
            ),
          ),
        ],
      ),
    );

    for (final tile in find.byType(StatTile).evaluate()) {
      expect(tile.size!.height, 44);
    }
    for (final text in ['VITESSE', '9 m', 'DISCRÉTION', 'Normale']) {
      final scale = tester
          .renderObject(find.text(text))
          .getTransformTo(null)
          .getMaxScaleOnAxis();
      expect(scale, 1, reason: text);
    }
  });

  testWidgets('ligne compacte : 30 ; ligne avec tuile de 30 : 40 et son '
      'filet de 1', (tester) async {
    await _pump(
      tester,
      Column(
        children: [
          SheetListRow.compact(
            title: 'Incantation',
            badge: const SheetBadge('Niv. 1'),
            onTap: () {},
          ),
          for (final divider in [true, false])
            SheetListRow(
              title: 'Marteau de guerre',
              subtitle: 'Corps à corps · contondant',
              leading: const SheetRowIconTile(
                icon: Icons.gavel,
                color: AppColors.accentBrick,
              ),
              trailing: const [
                SheetBadge('+7', variant: SheetBadgeVariant.strong),
                SheetBadge('1d8+4', variant: SheetBadgeVariant.filled),
              ],
              showDivider: divider,
              onTap: () {},
            ),
        ],
      ),
    );

    final rows = find.byType(SheetListRow);
    expect(heightOf(tester, rows.at(0)), 30);
    expect(heightOf(tester, rows.at(1)), 40 + 1);
    expect(heightOf(tester, rows.at(2)), 40);
  });

  testWidgets('police pixel sans interligne imposé : hauteur = taille', (
    tester,
  ) async {
    await _pump(
      tester,
      Column(
        children: [
          DisplayText('APTITUDES', style: AppTypography.pixelHeaderTitle),
          DisplayText('INTELLIGENCE', style: AppTypography.pixelDiceTitle),
        ],
      ),
    );

    expect(heightOf(tester, find.text('APTITUDES')), 11);
    expect(heightOf(tester, find.text('INTELLIGENCE')), 13);
  });
}
