// Non-divergence du DD de sauvegarde entre la carte "SORTS PRÊTS" de
// l'onglet "Personnage" (ticket #369) et le champ "Sauvegarde : [Carac] · DD
// [X]" du panneau "Infos" d'un sort de l'onglet "Sorts" (ticket #376) —
// critère d'acceptation explicite du ticket #376 : "même source de calcul,
// teste explicitement la non-divergence (même personnage, même sort, DD
// identique sur les deux écrans)".
//
// Les deux écrans sont ici rendus pour EXACTEMENT le même `CharacterDetail`
// (même sort, même classe, même caractéristique), mono-classe ET
// multiclassé, et le DD affiché par chacun est comparé.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

CharacterDetailClassRow _row(String name, int level, {Object? classId}) =>
    CharacterDetailClassRow(
      classId: classId ?? name.hashCode,
      className: name,
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

CharacterDetail _detail({
  required List<CharacterDetailClassRow> classes,
  Map<String, int> abilityScores = const {},
  List<CharacterSpellEntry> spells = const [],
}) => CharacterDetail(
  id: '1',
  name: 'Test',
  classes: classes,
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: abilityScores,
  spells: spells,
);

Future<void> _pumpReadyCard(WidgetTester tester, CharacterDetail detail) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: CharacterReadySpellsCard(detail: detail, onTapManage: () {}),
      ),
    ),
  );
}

Future<void> _pumpInfoPanel(
  WidgetTester tester, {
  required CharacterDetail detail,
  required CharacterSpellEntry spell,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showSpellInfoPanel(
              context,
              spell: spell,
              spellSlots: const [],
              spellcastingStatsByClass: detail.spellcastingStatsByClass,
              onCastSpell: (_, _) {},
              onTogglePrepared: (_) {},
            ),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mono-classe (Magicien 5, INT 16) : DD 14 sur les deux écrans', (
    tester,
  ) async {
    const spell = CharacterSpellEntry(
      id: 1,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.prepared,
    );
    final detail = _detail(
      classes: [_row('Magicien', 5)],
      abilityScores: const {'int': 16},
      spells: const [spell],
    );

    await _pumpReadyCard(tester, detail);
    expect(find.text('DD 14'), findsOneWidget);

    await _pumpInfoPanel(tester, detail: detail, spell: spell);
    expect(find.text('Intelligence · DD 14'), findsOneWidget);
  });

  testWidgets(
    'multiclassé (Magicien 3/Occultiste 2) : le DD affiché au panneau '
    '"Infos" pour le sort d\'Occultiste est le MÊME que celui affiché par '
    'la carte "Sorts prêts" pour SA classe (pas celui du Magicien)',
    (tester) async {
      const warlockSpell = CharacterSpellEntry(
        id: 2,
        name: 'Lames du bannissement',
        level: 2,
        school: 'Invocation',
        status: SpellStatus.known,
        // Occultiste : classe à sorts connus, lançable sans préparation —
        // sans ce champ, `SpellStatusFormatter.canCast` (status 'connu')
        // exclurait ce sort des sorts "prêts" et masquerait le DD/Attaque
        // de SA classe sur la carte "Sorts prêts" (voir
        // `_ReadySpellsGroupSection.build`, `group.isEmpty`).
        requiresPreparation: false,
        sourceClassIds: {2},
      );
      final detail = _detail(
        classes: [
          _row('Magicien', 3, classId: 1),
          _row('Occultiste', 2, classId: 2),
        ],
        abilityScores: const {'int': 16, 'cha': 18},
        spells: const [warlockSpell],
      );

      // Niveau total 5 -> bonus de maîtrise +3 ; mod. CHA 18 = +4 -> DD 15
      // pour l'Occultiste (mod. INT 16 = +3 -> DD 14 pour le Magicien,
      // volontairement différent, mais sans sort qui lui soit rattaché ici
      // le groupe Magicien de la carte reste vide — voir
      // `_ReadySpellsGroupSection.build` — seul le DD 15 de l'Occultiste,
      // SEULE classe avec un sort "prêt", s'affiche).
      await _pumpReadyCard(tester, detail);
      expect(find.text('DD 15'), findsOneWidget);
      expect(find.text('DD 14'), findsNothing);

      await _pumpInfoPanel(tester, detail: detail, spell: warlockSpell);
      expect(find.text('Charisme · DD 15'), findsOneWidget);
      expect(find.text('Intelligence · DD 14'), findsNothing);
    },
  );

  // RAW confirmé par `regles-dnd` (Sage Advice Compendium, Jeremy Crawford) :
  // un sort dont la liste de classe est partagée par les 2 classes lanceuses
  // du personnage n'a pas de DD canonique unique — les DEUX DD doivent
  // apparaître, sur les deux écrans, sans qu'aucun ne soit perdu.
  testWidgets(
    'sort PARTAGÉ entre les 2 classes lanceuses (sourceClassIds contient les '
    '2 classId) : les DEUX DD apparaissent sur la carte "Sorts prêts" ET sur '
    'le panneau "Infos", identiques des deux côtés',
    (tester) async {
      const sharedSpell = CharacterSpellEntry(
        id: 3,
        name: 'Sort partagé',
        level: 1,
        school: 'Invocation',
        status: SpellStatus.known,
        requiresPreparation: false,
        sourceClassIds: {1, 2},
      );
      final detail = _detail(
        classes: [
          _row('Magicien', 3, classId: 1),
          _row('Occultiste', 2, classId: 2),
        ],
        abilityScores: const {'int': 16, 'cha': 18},
        spells: const [sharedSpell],
      );

      // Niveau total 5 -> bonus de maîtrise +3 ; mod. INT 16 = +3 -> DD 14
      // (Magicien) ; mod. CHA 18 = +4 -> DD 15 (Occultiste) — le sort étant
      // partagé, `ReadySpellsGrouper.group` le ventile dans les 2 groupes
      // (voir `ready_spells_grouper_test.dart`), donc les 2 DD apparaissent
      // sur la carte.
      await _pumpReadyCard(tester, detail);
      expect(find.text('DD 14'), findsOneWidget);
      expect(find.text('DD 15'), findsOneWidget);

      await _pumpInfoPanel(tester, detail: detail, spell: sharedSpell);
      expect(find.text('Intelligence · DD 14 (Magicien)'), findsOneWidget);
      expect(find.text('Charisme · DD 15 (Occultiste)'), findsOneWidget);
    },
  );
}
