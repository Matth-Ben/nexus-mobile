// Dé de dégâts d'un sort sur sa ligne de l'onglet « Sorts »
// (`CharacterSpellsSection`) : pastille pleine quand la description contient un
// dé, rien sinon. Vérifie aussi que l'écran applique la table d'exceptions par
// nom (`SpellDamageDiceExceptions`, un cas par catégorie ; chaque entrée est
// couverte par `spell_damage_dice_extractor_test.dart`).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_section.dart';
import 'package:personnages/features/characters/domain/spells_by_level_grouper.dart';
import 'package:personnages/l10n/app_localizations.dart';

/// Pastille de dé, telle qu'écrite à droite de la ligne.
Finder _dice(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is SheetBadge &&
      widget.variant == SheetBadgeVariant.filled &&
      widget.label == text,
);

void main() {
  Future<void> pump(WidgetTester tester, List<CharacterSpellEntry> spells) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: CharacterSpellsSection(
            groups: SpellsByLevelGrouper.group(spells),
            spellSlots: const [],
            onCastSpell: (_, _) {},
            onTogglePrepared: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets(
    'un sort avec un dé de dégâts détectable l\'affiche en pastille pleine',
    (tester) async {
      await pump(tester, [
        const CharacterSpellEntry(
          id: 1,
          name: 'Boule de feu',
          level: 3,
          school: 'évocation',
          status: SpellStatus.known,
          description: 'La cible subit 8d6 dégâts de feu.',
        ),
      ]);

      expect(_dice('8d6'), findsOneWidget);
    },
  );

  testWidgets('un sort sans dé de dégâts détectable n\'affiche rien', (
    tester,
  ) async {
    await pump(tester, [
      const CharacterSpellEntry(
        id: 2,
        name: 'Lumière',
        level: 0,
        school: 'évocation',
        status: SpellStatus.known,
        description: 'Vous créez une lumière vive.',
      ),
    ]);

    expect(find.byType(SheetBadge), findsNothing);
  });

  group('table d\'exceptions (spec pastille-degats-sorts)', () {
    testWidgets('un sort sans pastille n\'en affiche aucune malgré le NdM de '
        'sa description', (tester) async {
      await pump(tester, [
        const CharacterSpellEntry(
          id: 3,
          name: 'Sommeil',
          level: 1,
          school: 'enchantement',
          status: SpellStatus.known,
          description:
              'Lancez 5d8 : le total est le nombre de points de vie '
              'de créatures que ce sort peut affecter.',
        ),
      ]);

      expect(find.text('Sommeil'), findsOneWidget);
      expect(find.byType(SheetBadge), findsNothing);
    });

    testWidgets('un sort remplacé affiche le dé imposé, pas le premier NdM', (
      tester,
    ) async {
      await pump(tester, [
        const CharacterSpellEntry(
          id: 4,
          name: 'Main de Bigby',
          level: 5,
          school: 'évocation',
          status: SpellStatus.known,
          description: 'Main interposée : 2d6 dégâts. Poing serré : 4d8.',
        ),
      ]);

      expect(_dice('4d8'), findsOneWidget);
      expect(find.text('2d6'), findsNothing);
    });

    testWidgets('un sort ajouté affiche un dé malgré un texte sans NdM', (
      tester,
    ) async {
      await pump(tester, [
        const CharacterSpellEntry(
          id: 5,
          name: 'Trique noueuse',
          level: 0,
          school: 'transmutation',
          status: SpellStatus.known,
          description: 'Le dé de dégâts de l\'arme devient un d8.',
        ),
      ]);

      expect(_dice('1d8'), findsOneWidget);
    });
  });
}
