// Cartes et tuiles branchées sur les composants de contenu de la Fiche V3
// (ticket Project #7 #416) : variante de marges de chaque carte, titre en
// police corps, grandes polices sur 320 dp, action de chaque tuile, largeur
// des pastilles sous les cercles d'équipement, lecteur d'écran sur les puces.
//
// Les cotes des composants eux-mêmes sont dans `test/core/widgets/`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/dashed_add_tile.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/stat_tile.dart';
import 'package:personnages/features/characters/domain/character_adventure.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_feat_summary.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_journal_entry.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/pact_weapon_option.dart';
import 'package:personnages/features/characters/domain/prepared_spells_limit.dart';
import 'package:personnages/features/characters/domain/saving_throw_calculator.dart';
import 'package:personnages/features/characters/domain/skill_bonus_calculator.dart';
import 'package:personnages/features/characters/domain/spell_preparation_filter.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_adventures_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_appearance_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_choices_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_features_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_radial_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipment_summary_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_feats_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_gallery_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_invocations_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_languages_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_chip.dart';
import 'package:personnages/features/characters/presentation/widgets/character_pact_weapon_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_proficiencies_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_race_choices_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_racial_traits_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_saving_throws_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_skills_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_stat_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_worn_equipment_card.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_preparation_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';

const _hammer = CharacterInventoryItem(
  id: 'w1',
  itemId: 1,
  name: 'Marteau de guerre',
  category: 'arme',
  quantity: 1,
  equipped: true,
  totalWeight: 1,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'contondant',
    properties: ['Polyvalente'],
  ),
);

const _crossbow = CharacterInventoryItem(
  id: 'w2',
  itemId: 2,
  name: 'Arbalète légère',
  category: 'arme',
  quantity: 1,
  equipped: true,
  totalWeight: 2.5,
  weaponSlot: WeaponSlot.secondary,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'perforant',
    properties: ['Munitions', 'Chargement', 'À deux mains'],
    rangeNormal: 24,
    rangeMax: 96,
  ),
);

const _boots = CharacterInventoryItem(
  id: 'a1',
  itemId: 3,
  name: 'Bottes elfiques',
  category: 'objet_merveilleux',
  quantity: 1,
  equipped: true,
  isAttuned: true,
  requiresAttunement: true,
  isWearableAccessory: true,
  description: 'Avantage en Discrétion pour les pas',
);

/// Personnage multiclassé dont toutes les cartes ont du contenu.
final _detail = CharacterDetail(
  id: 'c1',
  name: 'Magnus',
  raceName: 'Aasimar',
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      className: 'Magicien',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: ['int', 'wis'],
      hitDie: 6,
      subclassName: 'École d’évocation',
    ),
    CharacterDetailClassRow(
      classId: 2,
      className: 'Occultiste',
      level: 2,
      isPrimary: false,
      savingThrowProficiencies: ['wis', 'cha'],
      hitDie: 8,
      subclassName: 'Lame maudite',
    ),
  ],
  currentHp: 30,
  maxHp: 38,
  temporaryHp: 0,
  abilityScores: const {
    'str': 10,
    'dex': 14,
    'con': 12,
    'int': 18,
    'wis': 13,
    'cha': 16,
  },
  inventory: const [_hammer, _crossbow, _boots],
  spells: const [
    CharacterSpellEntry(
      id: 2,
      name: 'Détection de la magie',
      level: 1,
      school: 'Divination',
      status: SpellStatus.prepared,
      castingTime: 'Action',
      range: 'Personnelle',
      concentration: true,
      sourceClassIds: {1},
    ),
  ],
  raceSkillChoiceNames: const ['Perception', 'Discrétion'],
  classChoices: const [
    CharacterClassChoice(
      featureName: 'Compétences',
      chosenValue: 'Arcanes, Investigation',
    ),
  ],
  eyes: 'Vert émeraude',
  hair: 'Châtain clair',
  height: '1,75 m',
  adventures: const [
    CharacterAdventure(
      characterCampaignId: 'cc',
      storyId: 's',
      storyTitle: 'La crypte des mille échos',
      gmDisplayName: 'Florian',
    ),
  ],
  journalEntries: [
    CharacterJournalEntry(
      id: 'j',
      body: 'Nous avons trouvé la crypte.',
      createdAt: DateTime(2026, 12),
    ),
  ],
);

Widget _weapons(List<CharacterInventoryItem> weapons) =>
    CharacterEquippedWeaponsCard(
      weapons: weapons,
      abilityScores: _detail.abilityScores,
      proficiencyBonus: 3,
      weaponProficiencyNames: const ['armes courantes'],
      activeSlot: WeaponSlot.principal,
      onSetActiveSlot: (_) {},
      onTapEquipment: () {},
    );

/// Toutes les cartes branchées sur [SheetCard] : titre attendu, variante de
/// marges, contenu réaliste.
final _cards = <(String, SheetCardPadding, Widget Function())>[
  (
    'JETS DE SAUVEGARDE', // V3Perso:126
    SheetCardPadding.grid,
    () => CharacterSavingThrowsCard(
      results: SavingThrowCalculator.computeAll(
        abilityScores: _detail.abilityScores,
        proficientAbilities: const {'int', 'wis'},
        proficiencyBonus: 3,
      ),
    ),
  ),
  (
    'ARMES ÉQUIPÉES', // V3Perso:158
    SheetCardPadding.list,
    () => _weapons(const [_hammer, _crossbow]),
  ),
  (
    'SORTS PRÊTS', // V3Perso:190, 9 en bas : lignes sans marge propre
    SheetCardPadding.grid,
    () => CharacterReadySpellsCard(detail: _detail, onTapManage: () {}),
  ),
  (
    'ARME DE PACTE',
    SheetCardPadding.grid,
    () => CharacterPactWeaponCard(
      weapon: const PactWeaponOption(
        id: 1,
        name: 'Épée longue',
        damageDice: '1d8',
        damageType: 'tranchant',
        properties: ['Polyvalente'],
      ),
      hasCursedBlade: true,
      onChangeForm: () {},
    ),
  ),
  (
    'AVENTURES',
    SheetCardPadding.list,
    () => CharacterAdventuresCard(detail: _detail),
  ),
  (
    'ÉQUIPEMENT PORTÉ', // V3Equip:124, 9 en bas : lignes sans marge propre
    SheetCardPadding.grid,
    () => CharacterWornEquipmentCard(detail: _detail, onTapViewBag: () {}),
  ),
  (
    'LES 18 COMPÉTENCES', // V3Apt:38
    SheetCardPadding.tight,
    () => const CharacterSkillsCard(
      results: [
        SkillBonusResult(
          skillId: 1,
          name: 'Représentation',
          abilityId: 'cha',
          proficiency: 'aucune',
          bonus: -1,
        ),
        SkillBonusResult(
          skillId: 2,
          name: 'Perspicacité',
          abilityId: 'wis',
          proficiency: 'competente',
          bonus: 4,
        ),
      ],
    ),
  ),
  (
    'MAÎTRISES', // V3Apt:170
    SheetCardPadding.tight,
    () => CharacterProficienciesCard(
      armorNames: const [
        'armures légères',
        'armures intermédiaires',
        'boucliers',
      ],
      weaponNames: const ['armes courantes', 'arbalètes de poing'],
      toolNames: const [
        'Outils de voleur',
        'Un type d’outils d’artisan au choix',
      ],
      onTapArmor: (_) {},
      onTapWeapon: (_) {},
    ),
  ),
  (
    'LANGUES CONNUES', // V3Apt:188
    SheetCardPadding.tight,
    () => const CharacterLanguagesCard(names: ['Commun', 'Céleste']),
  ),
  (
    'INVOCATIONS CONNUES',
    SheetCardPadding.grid,
    () => const CharacterInvocationsCard(
      names: ['Décharge déchirante', 'Armure d’ombres'],
    ),
  ),
  (
    'APTITUDES DE CLASSE', // V3AptAptitudes:35
    SheetCardPadding.tight,
    () => CharacterClassFeaturesCard(
      features: const [
        CharacterClassFeature(
          id: 1,
          name: 'Spécialisation d’artificier',
          level: 10,
        ),
        CharacterClassFeature(
          id: 2,
          name: 'Porteur de lumière',
          level: 1,
          innateSpellName: 'Protection contre le mal et le bien',
        ),
        CharacterClassFeature(
          id: 3,
          name: 'Second souffle',
          level: 1,
          usesMax: 1,
          usesRemaining: 0,
          restType: 'short',
          activation: 'bonus_action',
        ),
      ],
      onUseFeature: (_) {},
    ),
  ),
  (
    'TRAITS RACIAUX', // V3AptAptitudes:93
    SheetCardPadding.tight,
    () => const CharacterRacialTraitsCard(
      traits: [
        CharacterRacialTrait(
          id: 1,
          name: 'Résistance céleste',
          description: 'd',
        ),
        CharacterRacialTrait(
          id: 2,
          name: 'Mains guérisseuses',
          description: 'd',
          usesMax: 1,
          usesRemaining: 0,
          restType: 'long',
        ),
      ],
      raceId: 1,
      lineageId: null,
      characterLevel: 5,
    ),
  ),
  (
    'DONS', // V3AptAptitudes:131
    SheetCardPadding.grid,
    () => const CharacterFeatsCard(
      feats: [
        CharacterFeatSummary(name: 'Sentinelle', description: 'd'),
        CharacterFeatSummary(
          name: 'Chanceux',
          description: 'd',
          usesMax: 3,
          usesRemaining: 0,
          restType: 'long',
        ),
      ],
    ),
  ),
  (
    'CHOIX DE CLASSE',
    SheetCardPadding.grid,
    () => CharacterClassChoicesCard(detail: _detail),
  ),
  (
    'CHOIX DE RACE',
    SheetCardPadding.grid,
    () => CharacterRaceChoicesCard(detail: _detail),
  ),
  (
    'PRÉPARATION DES SORTS', // V3Sorts:52
    SheetCardPadding.loose,
    () => SpellPreparationCard(
      filter: SpellPreparationFilter.all,
      onFilterChanged: (_) {},
      classLimits: const [
        ClassPreparedSpells(
          classId: 1,
          className: 'Magicien',
          limit: 7,
          preparedCount: 2,
        ),
        ClassPreparedSpells(
          classId: 2,
          className: 'Artificier',
          limit: 5,
          preparedCount: 2,
        ),
      ],
    ),
  ),
  (
    'APPARENCE PHYSIQUE', // V3Histoire:36
    SheetCardPadding.grid,
    () => CharacterAppearanceCard(detail: _detail),
  ),
  (
    'GALERIE', // V3Histoire:60
    SheetCardPadding.grid,
    () => CharacterGalleryCard(detail: _detail, actionsDisabled: false),
  ),
  (
    'JOURNAL DE CAMPAGNE', // V3Histoire:67, 9 en bas : bouton d'ajout
    SheetCardPadding.grid,
    () => CharacterJournalCard(detail: _detail, actionsDisabled: false),
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            // Marges réelles des onglets de la fiche.
            padding: const EdgeInsets.all(22),
            children: [child],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  group('cartes branchées', () {
    for (final (title, padding, build) in _cards) {
      testWidgets('$title : SheetCard ${padding.name}, titre cardTitle', (
        tester,
      ) async {
        await _pump(tester, build());
        final card = tester.widget<SheetCard>(find.byType(SheetCard));
        expect(card.padding, padding);
        final header = find.byType(SheetCardHeader);
        expect(
          tester
              .widget<Text>(
                find.descendant(of: header, matching: find.text(title)),
              )
              .style,
          AppTypography.cardTitle,
        );
        // L'en-tête ne dépasse 18 (12 + marge de 6) que pour l'icône ⓘ de 16
        // de la préparation des sorts : pas de vide sous le titre.
        expect(
          tester.getSize(header).height,
          title == 'PRÉPARATION DES SORTS' ? 22 : 18,
        );
      });

      for (final scale in [2.0, 3.0]) {
        testWidgets('$title : x$scale sur 320 dp sans débordement', (
          tester,
        ) async {
          await _pump(tester, build(), width: 320, scale: scale);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('marge basse : 9 sous un contenu sans marge propre, 4 de la '
        'carte + 4 ou 5 de la ligne sinon', (tester) async {
      final bare = _detail.copyWith(inventory: const [], spells: const []);
      for (final (card, last, gap) in <(Widget, Finder, double)>[
        (
          CharacterWornEquipmentCard(detail: _detail, onTapViewBag: () {}),
          find.text('Avantage en Discrétion pour les pas'),
          9,
        ),
        (
          CharacterWornEquipmentCard(detail: bare, onTapViewBag: () {}),
          find.text('Aucun équipement porté pour le moment.'),
          9,
        ),
        (
          CharacterReadySpellsCard(detail: _detail, onTapManage: () {}),
          find.text('Action · Personnelle'),
          9,
        ),
        (
          CharacterReadySpellsCard(detail: bare, onTapManage: () {}),
          find.text('Aucun sort prêt à être lancé pour l\'instant.'),
          9,
        ),
        (
          CharacterJournalCard(detail: _detail, actionsDisabled: false),
          find.byType(DashedAddTile),
          9,
        ),
        (
          CharacterJournalCard(detail: _detail, actionsDisabled: true),
          find.text('Nous avons trouvé la crypte.'),
          8,
        ),
        // 5 de la ligne sous sa tuile, comme sous le message d'un set vide.
        (
          _weapons(const [_hammer, _crossbow]),
          find.byType(SheetRowIconTile).last,
          9,
        ),
        (_weapons(const [_hammer]), find.text('Aucune arme dans ce set.'), 9),
        (_weapons(const []), find.textContaining('Équipez une arme'), 9),
      ]) {
        await _pump(tester, card);
        // Bord intérieur de la bordure de 2.
        final bottom = tester.getRect(find.byType(SheetCard)).bottom - 2;
        expect(
          bottom - tester.getRect(last).bottom,
          closeTo(gap, 0.01),
          reason: '$last',
        );
      }
    });

    testWidgets('journal vide : bouton d’ajout à 6 de l’en-tête, 10 après une '
        'note', (tester) async {
      for (final (detail, gap) in [
        (_detail.copyWith(journalEntries: const []), 0.0),
        // 4 de marge propre à la note, puis 10.
        (_detail, 14.0),
      ]) {
        await _pump(
          tester,
          CharacterJournalCard(detail: detail, actionsDisabled: false),
        );
        final last = detail.journalEntries.isEmpty
            // L'en-tête comprend ses 6 dp de marge basse.
            ? find.byType(SheetCardHeader)
            : find.text('Nous avons trouvé la crypte.');
        expect(
          tester.getRect(find.byType(DashedAddTile)).top -
              tester.getRect(last).bottom,
          closeTo(gap, 0.01),
        );
      }
    });

    testWidgets('préparation des sorts : l’icône ⓘ est un bouton à part, avec '
        'son libellé', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SpellPreparationCard(
          filter: SpellPreparationFilter.all,
          onFilterChanged: (_) {},
          classLimits: const [
            ClassPreparedSpells(
              classId: 1,
              className: 'Magicien',
              limit: 7,
              preparedCount: 2,
            ),
          ],
        ),
      );
      final l10n = await AppLocalizations.delegate.load(const Locale('fr'));
      expect(
        tester.getSemantics(find.byIcon(Icons.info_outline_rounded)),
        isSemantics(
          label: '',
          tooltip: l10n.spellPreparationCardInfoTooltip,
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('arme de pacte : écart de 5 entre les puces', (tester) async {
      await _pump(
        tester,
        CharacterPactWeaponCard(
          weapon: const PactWeaponOption(
            id: 1,
            name: 'Épée longue',
            damageDice: '1d8',
            damageType: 'tranchant',
            properties: [],
          ),
          hasCursedBlade: false,
          onChangeForm: () {},
        ),
      );
      final chips = find.byType(CharacterNameTagChip);
      expect(chips, findsNWidgets(2));
      expect(
        tester.getRect(chips.at(1)).left - tester.getRect(chips.at(0)).right,
        5,
      );
    });

    testWidgets('états vides (armes, équipement, sorts) : message affiché, x3 '
        'sur 320 dp sans débordement', (tester) async {
      final bare = _detail.copyWith(inventory: const [], spells: const []);
      for (final (card, message) in [
        (_weapons(const []), 'Aucune arme équipée'),
        (
          CharacterWornEquipmentCard(detail: bare, onTapViewBag: () {}),
          'Aucun équipement porté pour le moment.',
        ),
        (
          CharacterReadySpellsCard(detail: bare, onTapManage: () {}),
          'Aucun sort prêt à être lancé pour l\'instant.',
        ),
      ]) {
        await _pump(tester, card, width: 320, scale: 3);
        expect(tester.takeException(), isNull, reason: message);
        expect(find.text(message), findsOneWidget);
      }
    });
  });

  group('tuiles de stat', () {
    testWidgets('chaque tuile mène à sa propre action, VITESSE à aucune', (
      tester,
    ) async {
      final taps = <String>[];
      await _pump(
        tester,
        CharacterStatPillsRow(
          speed: 30,
          armorClass: 15,
          armorClassBonus: 0,
          initiative: 2,
          inspiration: false,
          onTapArmorClass: () => taps.add('CA'),
          onTapInitiative: () => taps.add('INITIATIVE'),
          onTapInspiration: () => taps.add('INSPIRATION'),
        ),
      );
      // Au coin de chaque tuile : toute la tuile est cliquable.
      for (final element in find.byType(StatTile).evaluate().toList()) {
        final tile = tester.getRect(find.byWidget(element.widget));
        await tester.tapAt(tile.topLeft + const Offset(4, 4));
      }
      expect(taps, ['CA', 'INITIATIVE', 'INSPIRATION']);
    });

    for (final scale in [2.0, 3.0]) {
      testWidgets('résumé d’équipement x$scale sur 320 dp : 44 de haut, sans '
          'débordement', (tester) async {
        await _pump(
          tester,
          CharacterEquipmentSummaryRow(detail: _detail),
          width: 320,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        final tiles = find.byType(StatTile);
        expect(tiles, findsNWidgets(4));
        for (var i = 0; i < 4; i++) {
          expect(tester.getSize(tiles.at(i)).height, 44);
        }
      });
    }
  });

  testWidgets('pastille sous un cercle d’équipement : à la largeur de son '
      'texte, centrée sous le cercle (V3Equip.dc.html:76-111)', (tester) async {
    await _pump(
      tester,
      CharacterEquipmentRadialHub(
        detail: _detail.copyWith(inventory: const [_hammer]),
        onTapPortrait: () {},
        onTapAdjustHp: () {},
        onTapClasses: () {},
      ),
    );

    // Première pastille de chaque texte : la marge de 8 et la bordure de 1,5
    // de chaque côté, jamais les 84 du garde-fou.
    for (final label in ['1d8', 'Libre']) {
      final text = find.text(label).first;
      final pill = find
          .ancestor(of: text, matching: find.byType(Container))
          .first;
      final rect = tester.getRect(pill);
      expect(rect.height, 18, reason: label);
      expect(
        rect.width,
        closeTo(tester.getSize(text).width + 19, 0.01),
        reason: label,
      );
      expect(rect.width, lessThan(60), reason: label);
      final stack = tester.getRect(
        find.ancestor(of: pill, matching: find.byType(Stack)).first,
      );
      expect(rect.center.dx, closeTo(stack.center.dx, 0.01), reason: label);
    }
  });

  testWidgets('lecteur d’écran : une seule entrée par puce cliquable, son '
      'action ouvre la bonne maîtrise', (tester) async {
    final handle = tester.ensureSemantics();
    final opened = <String>[];
    await _pump(
      tester,
      CharacterProficienciesCard(
        armorNames: const ['armures légères', 'boucliers'],
        weaponNames: const [],
        toolNames: const [],
        onTapArmor: opened.add,
        onTapWeapon: (_) {},
      ),
    );
    for (final name in ['Armures légères', 'Boucliers']) {
      final node = find.semantics.byLabel(RegExp(name));
      expect(node, findsOne);
      expect(
        node.evaluate().single,
        isSemantics(isButton: true, hasTapAction: true),
      );
      tester.semantics.tap(node);
    }
    expect(opened, ['armures légères', 'boucliers']);
    handle.dispose();
  });
}
