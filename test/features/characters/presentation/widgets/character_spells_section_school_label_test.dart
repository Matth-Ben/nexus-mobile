// École de magie affichée sur la ligne de sort de l'onglet "Sorts" (ticket
// Project #7 #376, périmètre 1) — même patron léger que
// `character_spells_section_dice_badge_test.dart` : pompe directement
// `CharacterSpellsSection`, sans reconstruire la suite complète de l'écran.
//
// Le libellé affiché passe TOUJOURS par [SpellSchool.fromStored]/
// [SpellFilterLabels.spellFilterSchoolLabel] (localisé, normalisé FR/EN et
// variantes d'accent/casse) — jamais le texte brut `spell.school` stocké en
// base, qui peut différer du libellé canonique affiché (voir le cas
// "Conjuration" ci-dessous, dont le libellé FR canonique est "Invocation").

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/spells_by_level_grouper.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_section.dart';
import 'package:personnages/l10n/app_localizations.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    List<CharacterSpellEntry> spells, {
    Locale locale = const Locale('fr'),
  }) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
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
    'plusieurs écoles différentes : chaque ligne affiche le libellé localisé '
    'de SA propre école',
    (tester) async {
      await pump(tester, const [
        CharacterSpellEntry(
          id: 1,
          name: 'Boule de feu',
          level: 3,
          school: 'évocation',
          status: SpellStatus.known,
        ),
        CharacterSpellEntry(
          id: 2,
          name: 'Bouclier',
          level: 1,
          school: 'Abjuration',
          status: SpellStatus.known,
        ),
        CharacterSpellEntry(
          id: 3,
          name: 'Chair à canon',
          level: 1,
          school: 'Nécromancie',
          status: SpellStatus.known,
        ),
      ]);

      expect(find.text('Boule de feu'), findsOneWidget);
      expect(find.text('Évocation'), findsOneWidget);
      expect(find.text('Bouclier'), findsOneWidget);
      expect(find.text('Abjuration'), findsOneWidget);
      expect(find.text('Chair à canon'), findsOneWidget);
      expect(find.text('Nécromancie'), findsOneWidget);
    },
  );

  testWidgets(
    'variante FR non canonique ("Conjuration") : affiche le libellé FR '
    'canonique de l\'école ("Invocation"), jamais le texte brut stocké',
    (tester) async {
      await pump(tester, const [
        CharacterSpellEntry(
          id: 4,
          name: 'Serviteur invisible',
          level: 1,
          school: 'Conjuration',
          status: SpellStatus.known,
        ),
      ]);

      expect(find.text('Invocation'), findsOneWidget);
      expect(find.text('Conjuration'), findsNothing);
    },
  );

  testWidgets(
    'école absente ou non reconnue : aucun libellé affiché (jamais "Non '
    'renseigné")',
    (tester) async {
      await pump(tester, const [
        CharacterSpellEntry(
          id: 5,
          name: 'Sort sans école',
          level: 1,
          school: '',
          status: SpellStatus.known,
        ),
        CharacterSpellEntry(
          id: 6,
          name: 'Sort école inconnue',
          level: 1,
          school: 'École imaginaire',
          status: SpellStatus.known,
        ),
      ]);

      expect(find.text('Sort sans école'), findsOneWidget);
      expect(find.text('Sort école inconnue'), findsOneWidget);
      expect(find.textContaining('Non renseigné'), findsNothing);
    },
  );

  testWidgets('locale anglaise : libellé d\'école en anglais', (tester) async {
    await pump(tester, const [
      CharacterSpellEntry(
        id: 7,
        name: 'Fireball',
        level: 3,
        school: 'évocation',
        status: SpellStatus.known,
      ),
    ], locale: const Locale('en'));

    expect(find.text('Evocation'), findsOneWidget);
  });
}
