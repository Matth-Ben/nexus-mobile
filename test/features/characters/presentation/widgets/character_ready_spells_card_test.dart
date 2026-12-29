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
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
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
  int? raceId,
  String edition = '2014',
}) => CharacterDetail(
  id: '1',
  raceId: raceId,
  edition: edition,
  name: 'Test',
  classes: classes,
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: abilityScores,
  spells: spells,
);

/// Rayon empoisonné du Legs fiélon 2024 ; [chosen] faux si la
/// caractéristique d'incantation raciale reste à choisir.
CharacterSpellEntry _ray({
  SpellStatus status = SpellStatus.innate,
  bool chosen = true,
}) => CharacterSpellEntry(
  id: 11,
  name: 'Rayon empoisonné',
  level: 1,
  school: '',
  status: status,
  hasInnateRoute: true,
  racialInnate: RacialInnateSpellTraits(
    castableWithSlot: true,
    fromLineage: true,
    abilityRule: 'int|wis|cha',
    spellcasting: chosen
        ? const InnateSpellcasting(
            abilityKey: 'cha',
            attackBonus: 5,
            saveDc: 13,
          )
        : null,
  ),
);

CharacterDetail _tiefling(
  String className, {
  required List<CharacterSpellEntry> spells,
}) => _detail(
  classes: [_row(className, 5)],
  abilityScores: const {'int': 18, 'cha': 14},
  spells: spells,
  raceId: 9,
  edition: '2024',
);

const _shield = CharacterSpellEntry(
  id: 1,
  name: 'Bouclier',
  level: 1,
  school: '',
  status: SpellStatus.prepared,
);

const _emptyMessage = 'Aucun sort prêt à être lancé pour l\'instant.';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required CharacterDetail detail,
    VoidCallback? onTapManage,
    Locale locale = const Locale('fr'),
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            body: SingleChildScrollView(
              child: CharacterReadySpellsCard(
                detail: detail,
                onTapManage: onTapManage ?? () {},
              ),
            ),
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

  group('Legs fiélon 2024 (ticket Nexus #403)', () {
    testWidgets('Magicien avec un sort préparé : sous-titre de classe puis '
        'groupe du legs, chacun avec son DD', (tester) async {
      await pumpCard(
        tester,
        detail: _tiefling('Magicien', spells: [_ray(), _shield]),
      );

      expect(find.text('MAGICIEN'), findsOneWidget);
      expect(find.text('Attaque +7'), findsOneWidget);
      expect(find.text('DD 15'), findsOneWidget);
      expect(find.text('LEGS FIÉLON · CHARISME'), findsOneWidget);
      expect(find.text('Attaque +5'), findsOneWidget);
      expect(find.text('DD 13'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Bouclier')).dy,
        lessThan(tester.getTopLeft(find.text('LEGS FIÉLON · CHARISME')).dy),
      );
      expect(
        tester.getTopLeft(find.text('LEGS FIÉLON · CHARISME')).dy,
        lessThan(tester.getTopLeft(find.text('Rayon empoisonné')).dy),
      );
    });

    testWidgets('sort du legs aussi préparé par la classe : affiché une fois, '
        'au DD de la classe, sans aucun sous-titre', (tester) async {
      await pumpCard(
        tester,
        detail: _tiefling(
          'Magicien',
          spells: [_ray(status: SpellStatus.prepared)],
        ),
      );

      expect(find.text('Rayon empoisonné'), findsOneWidget);
      expect(find.text('DD 15'), findsOneWidget);
      expect(find.text('DD 13'), findsNothing);
      expect(find.text('MAGICIEN'), findsNothing);
      expect(find.textContaining('LEGS FIÉLON'), findsNothing);
    });

    testWidgets('Magicien sans sort prêt : legs seul, ni sous-titre de '
        'classe, ni message vide, ni espace résiduel', (tester) async {
      await pumpCard(tester, detail: _tiefling('Magicien', spells: [_ray()]));
      final wizardTitleTop = tester
          .getTopLeft(find.text('LEGS FIÉLON · CHARISME'))
          .dy;
      expect(find.text('MAGICIEN'), findsNothing);
      expect(find.text('DD 15'), findsNothing);
      expect(find.text(_emptyMessage), findsNothing);

      // Même position que pour un non-lanceur, qui n'a aucun groupe vide.
      await pumpCard(tester, detail: _tiefling('Guerrier', spells: [_ray()]));
      expect(
        tester.getTopLeft(find.text('LEGS FIÉLON · CHARISME')).dy,
        wizardTitleTop,
      );
    });

    testWidgets('Guerrier Tieffelin 2024 : carte affichable, groupe titré', (
      tester,
    ) async {
      final detail = _tiefling('Guerrier', spells: [_ray()]);
      expect(CharacterReadySpellsCard.hasContent(detail), isTrue);
      await pumpCard(tester, detail: detail);

      expect(find.text('LEGS FIÉLON · CHARISME'), findsOneWidget);
      expect(find.text('Attaque +5'), findsOneWidget);
      expect(find.text('DD 13'), findsOneWidget);
      expect(find.text('Rayon empoisonné'), findsOneWidget);
    });

    testWidgets('caractéristique à choisir : mention seule, sans pastille', (
      tester,
    ) async {
      await pumpCard(
        tester,
        detail: _tiefling('Guerrier', spells: [_ray(chosen: false)]),
      );

      expect(find.text('LEGS FIÉLON'), findsOneWidget);
      expect(find.text('Caractéristique à choisir'), findsOneWidget);
      expect(find.textContaining('DD '), findsNothing);
      expect(find.textContaining('Attaque'), findsNothing);
      expect(find.text('Rayon empoisonné'), findsOneWidget);
    });

    testWidgets('Magicien Tieffelin sans legs ni sort prêt : message vide', (
      tester,
    ) async {
      await pumpCard(tester, detail: _tiefling('Magicien', spells: const []));

      expect(find.text(_emptyMessage), findsOneWidget);
      expect(find.textContaining('LEGS FIÉLON'), findsNothing);
    });

    testWidgets('titres annoncés comme en-têtes, en casse normale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        detail: _tiefling('Magicien', spells: [_ray(), _shield]),
      );

      for (final label in ['Legs fiélon, Charisme', 'Magicien']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isHeader: true),
        );
      }
      expect(find.bySemanticsLabel('LEGS FIÉLON · CHARISME'), findsNothing);
      handle.dispose();
    });

    testWidgets('sous-titres à 11 px, pastilles à 10 px (planche)', (
      tester,
    ) async {
      await pumpCard(
        tester,
        detail: _tiefling('Magicien', spells: [_ray(), _shield]),
      );
      const sizes = {
        'MAGICIEN': 11,
        'LEGS FIÉLON · CHARISME': 11,
        // `SheetBadge` (`V3Perso.dc.html:196`, ticket #416).
        'Attaque +7': 10,
        'DD 15': 10,
        'Attaque +5': 10,
        'DD 13': 10,
      };
      for (final MapEntry(key: label, value: size) in sizes.entries) {
        final text = tester.widget<Text>(find.text(label));
        expect(text.style?.fontSize, size, reason: label);
      }
    });

    testWidgets('titre traduit en anglais', (tester) async {
      await pumpCard(
        tester,
        detail: _tiefling('Guerrier', spells: [_ray()]),
        locale: const Locale('en'),
      );

      expect(find.text('FIENDISH LEGACY · CHARISMA'), findsOneWidget);
    });

    for (final chosen in [true, false]) {
      testWidgets('320 px et texte ×2 sans débordement '
          '(caractéristique ${chosen ? 'choisie' : 'à choisir'})', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await pumpCard(
          tester,
          detail: _tiefling(
            'Magicien',
            spells: [
              _ray(chosen: chosen),
              _shield,
            ],
          ),
          textScale: 2,
        );

        expect(tester.takeException(), isNull);
        final title = chosen ? 'LEGS FIÉLON · CHARISME' : 'LEGS FIÉLON';
        expect(find.text(title), findsOneWidget);
        expect(tester.getRect(find.text(title)).right, lessThanOrEqualTo(320));
      });
    }
  });
}
