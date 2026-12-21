// Tests de widget de la carte "SORTS PRÊTS" de l'onglet "Personnage"
// (ticket Project #7 #369) — couvre le masquage total pour un personnage
// non lanceur, le rendu mono-classe et multiclassé du DD/bonus d'attaque,
// et le lien "Gérer ›".

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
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

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required CharacterDetail detail,
    VoidCallback? onTapManage,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: CharacterReadySpellsCard(
            detail: detail,
            onTapManage: onTapManage ?? () {},
          ),
        ),
      ),
    );
  }

  group('CharacterReadySpellsCard.hasContent', () {
    test('personnage non lanceur : false', () {
      final detail = _detail(classes: [_row('Guerrier', 5)]);
      expect(CharacterReadySpellsCard.hasContent(detail), isFalse);
    });

    test('personnage lanceur : true (même sans aucun sort prêt)', () {
      final detail = _detail(classes: [_row('Magicien', 5)]);
      expect(CharacterReadySpellsCard.hasContent(detail), isTrue);
    });
  });

  group('CharacterReadySpellsCard (rendu)', () {
    testWidgets('mono-classe : un seul DD/Attaque, sans sous-titre de '
        'classe, liste des sorts prêts groupés par niveau', (tester) async {
      final detail = _detail(
        classes: [_row('Magicien', 5)],
        abilityScores: const {'int': 16},
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Projectile magique',
            level: 1,
            school: '',
            status: SpellStatus.prepared,
          ),
          CharacterSpellEntry(
            id: 2,
            name: 'Lumière',
            level: 0,
            school: '',
            status: SpellStatus.known,
          ),
        ],
      );
      await pumpCard(tester, detail: detail);

      expect(find.text('SORTS PRÊTS'), findsOneWidget);
      // Niveau 5 total -> bonus de maîtrise +3 ; mod. INT 16 = +3.
      expect(find.text('Attaque +6'), findsOneWidget);
      expect(find.text('DD 14'), findsOneWidget);
      // Pas de sous-titre de classe en mono-classe.
      expect(find.text('MAGICIEN'), findsNothing);
      expect(find.text('Projectile magique'), findsOneWidget);
      expect(find.text('Lumière'), findsOneWidget);
      expect(find.text('Sorts mineurs'), findsOneWidget);
      expect(find.text('Niveau 1'), findsOneWidget);
    });

    testWidgets(
      'multiclassé : un sous-titre et un DD/Attaque par classe lanceuse',
      (tester) async {
        final detail = _detail(
          classes: [
            _row('Magicien', 3, classId: 1),
            _row('Occultiste', 2, classId: 2),
          ],
          abilityScores: const {'int': 16, 'cha': 14},
          spells: const [
            CharacterSpellEntry(
              id: 1,
              name: 'Sort de Magicien',
              level: 1,
              school: '',
              status: SpellStatus.prepared,
              sourceClassIds: {1},
            ),
            CharacterSpellEntry(
              id: 2,
              name: 'Sort d\'Occultiste',
              level: 1,
              school: '',
              status: SpellStatus.known,
              requiresPreparation: false,
              sourceClassIds: {2},
            ),
          ],
        );
        await pumpCard(tester, detail: detail);

        expect(find.text('MAGICIEN'), findsOneWidget);
        expect(find.text('OCCULTISTE'), findsOneWidget);
        expect(find.text('Sort de Magicien'), findsOneWidget);
        expect(find.text('Sort d\'Occultiste'), findsOneWidget);
      },
    );

    testWidgets('lanceur sans aucun sort prêt : message vide, carte '
        'affichée (jamais masquée pour un lanceur)', (tester) async {
      final detail = _detail(classes: [_row('Magicien', 3)]);
      await pumpCard(tester, detail: detail);

      expect(find.text('SORTS PRÊTS'), findsOneWidget);
      expect(
        find.text('Aucun sort prêt à être lancé pour l\'instant.'),
        findsOneWidget,
      );
    });

    testWidgets('lien "Gérer ›" appelle onTapManage', (tester) async {
      var tapped = false;
      final detail = _detail(classes: [_row('Magicien', 3)]);
      await pumpCard(tester, detail: detail, onTapManage: () => tapped = true);

      await tester.tap(find.text('Gérer ›'));

      expect(tapped, isTrue);
    });
  });
}
