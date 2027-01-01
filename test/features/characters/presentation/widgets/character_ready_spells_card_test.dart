// Tests de widget de la carte "SORTS PRÊTS" de l'onglet "Personnage"
// (ticket Project #7 #369) — couvre le masquage total pour un personnage
// non lanceur, le rendu mono-classe et multiclassé du DD/bonus d'attaque,
// le lien "Gérer ›", et la mise en page de `V3Perso.dc.html:190-267` (ticket
// #420). Lancer depuis la carte : `character_ready_spells_card_cast_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spell_slots_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_section.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_action_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/elyra_detail.dart';
import '../../../../support/spell_row_finders.dart';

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

Finder badge(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(SheetBadge));

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required CharacterDetail detail,
    VoidCallback? onTapManage,
    Locale locale = const Locale('fr'),
    double textScale = 1,
    CastSpellCallback? onCastSpell,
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
                onCastSpell: onCastSpell,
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
      // Niveau croissant, sans intertitre (`V3Perso.dc.html:200`).
      expect(spellNamesInOrder(tester), ['Lumière', 'Projectile magique']);
      expect(find.text('Sorts mineurs'), findsNothing);
      expect(find.text('Niveau 1'), findsNothing);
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

  group('mise en page de la planche (ticket Project #7 #420)', () {
    setUpAll(loadAppFonts);

    void useWidth(WidgetTester tester, double width) {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Rect level(WidgetTester tester, String label) => tester.getRect(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(SpellSlotLevel),
      ),
    );

    testWidgets('ligne de tête : pastilles à gauche (écart 10), emplacements '
        'calés à droite (écart 10), sur une ligne', (tester) async {
      useWidth(tester, 358);
      await pumpCard(tester, detail: elyraDetail);

      final card = tester.getRect(find.byType(SheetCard));
      final attack = tester.getRect(badge('Attaque +7'));
      final saveDc = tester.getRect(badge('DD 15'));
      final first = level(tester, 'NIV. 1');
      final second = level(tester, 'NIV. 2');
      expect(attack.left, card.left + 2 + 12);
      expect(saveDc.left - attack.right, closeTo(10, 0.01));
      expect(second.right, closeTo(card.right - 2 - 12, 0.01));
      expect(second.left - first.right, closeTo(10, 0.01));
      for (final rect in [saveDc, first, second]) {
        expect(rect.center.dy, closeTo(attack.center.dy, 0.01));
      }
      expect(
        tester.widget<Text>(find.text('NIV. 1')).style,
        AppTypography.spellSlotLevelCompact,
      );
      // 5 entre « NIV. 1 » et ses points.
      expect(
        tester
                .getRect(
                  find.descendant(
                    of: find.byType(SpellSlotLevel).first,
                    matching: find.byType(SpellSlotDots),
                  ),
                )
                .left -
            tester.getRect(find.text('NIV. 1')).right,
        closeTo(5, 0.01),
      );
      // 4 sous la ligne de tête, puis la première ligne.
      expect(
        tester.getRect(spellRow('Acide fusant')).top - attack.bottom,
        closeTo(4, 0.01),
      );
    });

    testWidgets('un seul niveau d’emplacements, points utilisés vides', (
      tester,
    ) async {
      useWidth(tester, 358);
      await pumpCard(
        tester,
        detail: elyraDetail.copyWith(
          spellSlots: const [CharacterSpellSlot(level: 1, total: 4, used: 1)],
        ),
      );
      expect(find.byType(SpellSlotLevel), findsOneWidget);
      final dots = tester.widget<SpellSlotDots>(find.byType(SpellSlotDots));
      expect((dots.slot.remaining, dots.slot.total), (3, 4));
      expect(dots.filledColor, AppColors.goldEnd);
    });

    testWidgets('niveau sans emplacement (total 0) : rien', (tester) async {
      await pumpCard(
        tester,
        detail: elyraDetail.copyWith(
          spellSlots: const [CharacterSpellSlot(level: 1, total: 0, used: 0)],
        ),
      );
      expect(find.byType(SpellSlotLevel), findsNothing);
      expect(find.text('Attaque +7'), findsOneWidget);
    });

    testWidgets('trois niveaux et plus : sous les pastilles, calés à droite, à '
        'la ligne si besoin', (tester) async {
      useWidth(tester, 358);
      const slots = [
        CharacterSpellSlot(level: 1, total: 4, used: 0),
        CharacterSpellSlot(level: 2, total: 3, used: 0),
        CharacterSpellSlot(level: 3, total: 2, used: 0),
        CharacterSpellSlot(level: 4, total: 3, used: 0),
        CharacterSpellSlot(level: 5, total: 1, used: 0),
      ];
      for (final count in [3, 5]) {
        await pumpCard(
          tester,
          detail: elyraDetail.copyWith(spellSlots: slots.take(count).toList()),
        );
        final right = tester.getRect(find.byType(SheetCard)).right - 14;
        final attack = tester.getRect(badge('Attaque +7'));
        final first = level(tester, 'NIV. 1');
        final last = level(tester, 'NIV. $count');
        expect(first.top, greaterThan(attack.bottom), reason: '$count');
        expect(last.right, closeTo(right, 0.01), reason: '$count');
        expect(
          last.top > first.bottom,
          count == 5,
          reason: 'cinq niveaux tiennent sur deux rangées, trois sur une',
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('magie de pacte : « PACTE NIV. 2 » après les classiques, '
        'points sarcelle', (tester) async {
      useWidth(tester, 358);
      await pumpCard(
        tester,
        detail: elyraDetail.copyWith(
          spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
          pactSpellSlot: const CharacterSpellSlot(
            level: 2,
            total: 2,
            used: 1,
            isPact: true,
          ),
        ),
      );
      expect(
        [
          for (final row in tester.widgetList<SpellSlotLevel>(
            find.byType(SpellSlotLevel),
          ))
            row.slot.isPact,
        ],
        [false, true],
      );
      expect(find.text('PACTE NIV. 2'), findsOneWidget);
      expect(
        tester
            .widget<SpellSlotDots>(find.byType(SpellSlotDots).last)
            .filledColor,
        AppColors.accentTeal,
      );
    });

    testWidgets('plusieurs classes lanceuses et legs : emplacements une seule '
        'fois en haut, attaque et DD à droite de chaque sous-titre', (
      tester,
    ) async {
      useWidth(tester, 358);
      await pumpCard(
        tester,
        detail: _tiefling('Magicien', spells: [_ray(), _shield]).copyWith(
          spellSlots: const [CharacterSpellSlot(level: 1, total: 4, used: 0)],
        ),
      );
      expect(find.byType(SpellSlotLevel), findsOneWidget);
      final right = tester.getRect(find.byType(SheetCard)).right - 14;
      final slots = level(tester, 'NIV. 1');
      expect(slots.right, closeTo(right, 0.01));
      for (final (title, attack, saveDc) in [
        ('MAGICIEN', 'Attaque +7', 'DD 15'),
        ('LEGS FIÉLON · CHARISME', 'Attaque +5', 'DD 13'),
      ]) {
        final titleRect = tester.getRect(find.text(title));
        expect(titleRect.top, greaterThan(slots.bottom));
        expect(tester.getRect(badge(saveDc)).right, closeTo(right, 0.01));
        expect(
          tester.getRect(badge(attack)).center.dy,
          closeTo(titleRect.center.dy, 1),
        );
      }
      // Un seul filet manque : celui de la toute dernière ligne.
      expect(
        [
          for (final row in tester.widgetList<SheetListRow>(
            find.byType(SheetListRow),
          ))
            row.showDivider,
        ],
        [true, false],
      );
    });

    testWidgets('sans sort prêt : pastilles et emplacements, puis le message', (
      tester,
    ) async {
      useWidth(tester, 358);
      await pumpCard(tester, detail: elyraDetail.copyWith(spells: const []));
      expect(find.text('Attaque +7'), findsOneWidget);
      expect(find.byType(SpellSlotLevel), findsNWidgets(2));
      final message = find.text(_emptyMessage);
      expect(tester.widget<Text>(message).style, AppTypography.rowSubtitle);
      expect(
        tester.getRect(message).top -
            tester.getRect(badge('Attaque +7')).bottom,
        closeTo(4 + 5, 0.01),
      );
      expect(find.byType(SheetListRow), findsNothing);
    });

    testWidgets('lignes : rond du niveau, sous-titre court, « C », dés', (
      tester,
    ) async {
      useWidth(tester, 358);
      await pumpCard(tester, detail: elyraDetail);

      expect(
        [
          for (final row in tester.widgetList<SheetListRow>(
            find.byType(SheetListRow),
          ))
            (
              (row.marker! as SheetRowMarker).label,
              row.title,
              row.subtitle,
              row.titleBadge != null,
              row.trailing.length,
            ),
        ],
        [
          ('M', 'Acide fusant', 'Action · 18 m', false, 1),
          ('M', 'Aspersion empoisonnée', 'Action · 3 m', false, 1),
          ('1', 'Absorption des éléments', 'Réaction', false, 1),
          ('1', 'Héroïsme', 'Action · contact', true, 0),
          // Dés de soin : ticket nexus-mobile #438.
          ('1', 'Soins', 'Action · contact', false, 0),
          ('2', 'Arme magique', 'Action bonus · contact', true, 0),
        ],
      );
      expect(
        tester.widget<SheetBadge>(badge('2d6')).variant,
        SheetBadgeVariant.filled,
      );
      // 28 de texte, 4 de marge de chaque côté, 1 de filet.
      expect(tester.getSize(spellRow('Acide fusant')).height, 37);
      expect(tester.getSize(spellRow('Arme magique')).height, 36);
    });

    testWidgets('sort inné à usage limité : un point, puis « Épuisé »', (
      tester,
    ) async {
      for (final spent in [0, 1]) {
        await pumpCard(
          tester,
          detail: _tiefling(
            'Guerrier',
            spells: [_ray().copyWithInnateUsesSpent(spent)],
          ),
        );
        expect(find.byType(InnateSpellUsageMark), findsOneWidget);
        expect(find.text('Épuisé'), spent == 0 ? findsNothing : findsOneWidget);
      }
    });

    testWidgets('lecteur d’écran : nom, niveau, concentration, sous-titre et '
        'dés en un seul bouton', (tester) async {
      final handle = tester.ensureSemantics();
      useWidth(tester, 358);
      await pumpCard(tester, detail: elyraDetail);
      for (final label in [
        'Acide fusant, sort mineur, Action, 18 m, 2d6',
        'Absorption des éléments, niveau 1, Réaction, 1d6',
        'Arme magique, niveau 2, Concentration, Action bonus, '
            'contact',
      ]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(label: label, isButton: true, hasTapAction: true),
          reason: label,
        );
      }
      // Ni le rond, ni « C », ni les dés ne sont relus à part.
      for (final label in ['M', 'C', '2d6']) {
        expect(find.bySemanticsLabel(label), findsNothing, reason: label);
      }
      expect(
        find.bySemanticsLabel('Niveau 1 : 3 sur 4 emplacements disponibles'),
        findsOneWidget,
      );
      handle.dispose();
    });

    for (final scale in [1.0, 1.5, 2.0, 3.0]) {
      testWidgets('320 dp, police ×$scale : emplacements sous les pastilles, '
          'aucun débordement', (tester) async {
        useWidth(tester, 288);
        await pumpCard(
          tester,
          detail: elyraDetail,
          textScale: scale,
          onCastSpell: (_, _) {},
        );
        expect(tester.takeException(), isNull);
        final slots = level(tester, 'NIV. 1');
        expect(
          slots.top,
          greaterThanOrEqualTo(tester.getRect(badge('DD 15')).bottom),
        );
        final card = tester.getRect(find.byType(SheetCard));
        for (final name in ['NIV. 1', 'NIV. 2']) {
          expect(level(tester, name).right, lessThanOrEqualTo(card.right - 13));
        }
      });
    }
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

    testWidgets('sous-titres à 9 px, pastilles à 10 px (planche)', (
      tester,
    ) async {
      await pumpCard(
        tester,
        detail: _tiefling('Magicien', spells: [_ray(), _shield]),
      );
      const sizes = {
        // `SheetCardGroupLabel` (`V3Perso.dc.html:161`).
        'MAGICIEN': 9,
        'LEGS FIÉLON · CHARISME': 9,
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
