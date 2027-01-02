// Tests de widget de l'écran "Vue en lecture seule" d'un personnage partagé
// (`/p/:token`) — dépôt de test injecté via `overrideWithValue` sur
// `characterSharingRepositoryProvider`, même principe que
// `character_share_screen_test.dart`.
//
// `SharedPreferences.setMockInitialValues` (voir `setUp` global) : cet écran
// monte `CharacterSpellsTabBody`, qui lit depuis le 29/10/2026 le filtre de
// préparation mémorisé via `spell_preparation_filter_preference_provider.dart`
// (préférence globale à l'appareil, jamais liée à un compte — donc valable
// aussi pour ce lecteur anonyme, voir la doc de classe de ce provider) —
// remis à zéro avant chaque test pour que le reste de ce fichier ne dépende
// jamais d'une valeur mémorisée par un test antérieur.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/bottom_tab_bar.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_search_field.dart';
import 'package:personnages/core/widgets/stat_tile.dart';
import 'package:personnages/features/character_sharing/data/character_sharing_repository.dart';
import 'package:personnages/features/character_sharing/presentation/providers/character_sharing_providers.dart';
import 'package:personnages/features/character_sharing/presentation/shared_character_view_screen.dart';
import 'package:personnages/features/characters/data/proficiency_catalog_repository.dart';
import 'package:personnages/features/characters/domain/character_adventure.dart';
import 'package:personnages/features/characters/domain/character_class_choice.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_gallery_photo.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_journal_entry.dart';
import 'package:personnages/features/characters/domain/character_skill_row.dart';
import 'package:personnages/features/characters/domain/pact_weapon_option.dart';
import 'package:personnages/features/characters/domain/proficiency_catalog.dart';
import 'package:personnages/features/characters/presentation/providers/proficiency_catalog_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_radial_vitals_hub.dart';
import 'package:personnages/features/characters/presentation/widgets/character_detail_tab_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_header_actions.dart';
import 'package:personnages/features/characters/presentation/widgets/character_pact_weapon_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_ready_spells_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spell_slots_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_stat_pills_row.dart';
import 'package:personnages/features/characters/presentation/widgets/condition_chips.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/features/characters/presentation/widgets/history_button.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_button.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/widgets/display_scale_helpers.dart';
import '../../../support/spell_row_finders.dart';

import 'package:personnages/core/widgets/wood_back_header.dart';

import '../../../support/sheet_glyph_finders.dart';

class _FakeCharacterSharingRepository implements CharacterSharingRepository {
  @override
  Future<CharacterDetail?> fetchGroupMemberCharacter({
    required String groupId,
    required String characterId,
  }) async {
    lastGroupMember = (groupId: groupId, characterId: characterId);
    return detailToReturn;
  }

  ({String groupId, String characterId})? lastGroupMember;
  CharacterDetail? detailToReturn;
  Object? errorToThrow;
  Completer<CharacterDetail?>? completer;

  @override
  Future<CharacterDetail?> fetchSharedCharacter(String token) async {
    if (completer != null) return completer!.future;
    if (errorToThrow != null) throw errorToThrow!;
    return detailToReturn;
  }

  @override
  Future<String> regenerateShareToken(String characterId) =>
      throw UnimplementedError();

  @override
  Future<void> disableShareToken(String characterId) =>
      throw UnimplementedError();
}

class _EmptyProficiencyCatalogRepository
    implements ProficiencyCatalogRepository {
  const _EmptyProficiencyCatalogRepository();

  @override
  Future<ProficiencyCatalog> fetchCatalog() async => const ProficiencyCatalog();
}

/// Une classe connue des règles de préparation : sans elle, pas de carte
/// « SORTS PRÉPARÉS » ni de filtre.
const _preparingClass = [
  CharacterDetailClassRow(
    classId: 1,
    hitDie: 6,
    className: 'Magicien',
    level: 5,
    isPrimary: true,
    savingThrowProficiencies: ['int', 'wis'],
  ),
];

const _baseDetail = CharacterDetail(
  id: 'char-1',
  name: 'Halltesse Ambrelune',
  raceName: 'Elfe',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Magicienne',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['int', 'wis'],
    ),
  ],
  currentHp: 18,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {
    'str': 8,
    'dex': 14,
    'con': 12,
    'int': 18,
    'wis': 13,
    'cha': 10,
  },
);

void main() {
  late _FakeCharacterSharingRepository fakeRepository;

  setUp(() {
    fakeRepository = _FakeCharacterSharingRepository();
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTestWidget({List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: [
        characterSharingRepositoryProvider.overrideWithValue(fakeRepository),
        ...overrides,
      ],
      child: MaterialApp.router(
        // `SharedCharacterViewScreen` lit désormais `AppLocalizations
        // .of(context)!` (ricochet du chantier "traduction de l'app" Phase
        // B, lot "Characters — fiche (identité/statistiques)" :
        // `CharacterDetailTab.headerTitle` a besoin d'un `AppLocalizations`
        // depuis ce lot) : sans ces delegates, l'appel renverrait `null` et
        // le `!` planterait. Ce fichier reste en français (langue par
        // défaut de l'environnement `flutter test` non forcée auparavant,
        // désormais fixée explicitement) : aucune assertion de ce fichier
        // n'est modifiée par ce lot, hors de son périmètre.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routerConfig: GoRouter(
          initialLocation: '/p/tok-abc',
          routes: [
            GoRoute(
              path: '/p/:token',
              builder: (context, state) => SharedCharacterViewScreen(
                token: state.pathParameters['token']!,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Surface agrandie : les cartes de l'onglet "Personnage" (grille de
  // caractéristiques, jets de sauvegarde) sont autrement hors du cacheExtent
  // par défaut d'un `ListView` sur 800×600 — même ajustement que
  // `character_detail_screen_test.dart`.
  Future<void> pumpSharedView(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestWidget(overrides: overrides));
  }

  testWidgets('affiche un indicateur de chargement pendant la récupération', (
    tester,
  ) async {
    fakeRepository.completer = Completer<CharacterDetail?>();

    await pumpSharedView(tester);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Ni le bouton dé libre fixe (même garde que la BottomTabBar).
    expect(find.byType(FreeDiceRollButton), findsNothing);
  });

  testWidgets(
    'token invalide/révoqué (résultat null) : affiche l\'état "lien non '
    'valide", pas la barre d\'onglets',
    (tester) async {
      fakeRepository.detailToReturn = null;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.textContaining('n\'est plus valide'), findsOneWidget);
      expect(find.text('PERSO'), findsNothing);
      // Ni le bouton dé libre fixe (lien invalide, même garde que la
      // BottomTabBar).
      expect(find.byType(FreeDiceRollButton), findsNothing);
    },
  );

  testWidgets('personnage partagé valide : affiche le bandeau "lecture seule", '
      'l\'identité et les caractéristiques, avec la barre de 5 onglets', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpSharedView(tester);
    await tester.pumpAndSettle();

    // Nouveau libellé (ticket Project #7 #361) : remplace "Vue en lecture
    // seule" seul, qui laissait croire que RIEN n'est actif — le jet de dé
    // (cercles de caractéristiques, jets de sauvegarde) reste fonctionnel
    // sur cette vue (voir le groupe de tests dédié plus bas).
    expect(
      find.text('Lecture seule — les jets de dé restent disponibles'),
      findsOneWidget,
    );
    expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    expect(find.text('Elfe · Magicienne · Niveau 5'), findsOneWidget);
    expect(find.text('PERSO'), findsOneWidget);
    expect(find.text('APT.'), findsOneWidget);
    expect(find.text('SORTS'), findsOneWidget);
    expect(find.text('ÉQUIP.'), findsOneWidget);
    expect(find.text('SAC'), findsOneWidget);
  });

  // Ticket "Bouton dé libre fixe (lancer un dé hors sort/arme)" (feu vert de
  // Matthias, 11/12/2026) : même principe que `RollDamageLink` (voir sa doc
  // de classe) — jamais gaté par la lecture seule de cette vue, bouton rond
  // flottant posé au-dessus de la `BottomTabBar`.
  testWidgets(
    'bouton dé libre fixe : visible sur la vue partagée en lecture seule, '
    'posé au-dessus de la BottomTabBar (FreeDiceRollButton.location)',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.byType(FreeDiceRollButton), findsOneWidget);
      final scaffold = tester.widget<Scaffold>(
        find
            .descendant(
              of: find.byType(SharedCharacterViewScreen),
              matching: find.byType(Scaffold),
            )
            .first,
      );
      expect(
        scaffold.floatingActionButtonLocation,
        FreeDiceRollButton.location,
      );
    },
  );

  testWidgets(
    'carte "Apparence physique" structuree (recettage direction-artistique '
    'du 13/09) : absente de l\'onglet "Personnage", affichee une seule '
    'fois sur l\'ecran "Histoire" (bouton dedie de l\'onglet "Personnage" '
    'depuis le ticket Project #7 #368, pas de doublon entre les deux '
    'qui reutilisent tous deux CharacterStoryTabBody/le contenu partage)',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(sexe: 'Femme');

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      // Onglet "Personnage" (actif par defaut) : ni la carte structuree ni
      // son contenu ne doivent apparaitre.
      expect(find.text('APPARENCE PHYSIQUE'), findsNothing);
      expect(find.text('Sexe'), findsNothing);
      expect(find.text('Femme'), findsNothing);

      await tester.tap(find.byType(HistoryButton));
      await tester.pumpAndSettle();

      // Ecran "Histoire" : une seule occurrence (aucun champ de texte
      // libre "Apparence physique" renseigne sur _baseDetail, donc seule la
      // carte structuree peut porter ce titre).
      expect(find.text('APPARENCE PHYSIQUE'), findsOneWidget);
      expect(find.text('Sexe'), findsOneWidget);
      expect(find.text('Femme'), findsOneWidget);
    },
  );

  testWidgets('affiche la rangée Vitesse/Classe d\'Armure/Inspiration, tuile '
      '"Inspiration" non tappable (lecture seule, aucun repository de '
      'partage n\'expose de setInspiration)', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      speed: 30,
      inspiration: true,
    );

    await pumpSharedView(tester);
    await tester.pumpAndSettle();

    expect(find.text('VITESSE'), findsOneWidget);
    expect(find.text('9 m'), findsOneWidget);
    expect(find.text('CA'), findsOneWidget);
    expect(find.text('INITIATIVE'), findsOneWidget);
    expect(find.text('INSPIRATION'), findsOneWidget);
    expect(findSheetGlyph(SheetGlyph.check), findsOneWidget);

    // Tap sans effet : pas d'InkWell/Material tappable pour cette tuile
    // en lecture seule (`onTapInspiration` non fourni par cet écran).
    await tester.tap(find.text('INSPIRATION'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(findSheetGlyph(SheetGlyph.check), findsOneWidget);
  });

  testWidgets('armorClassBonus != 0 : affiche le suffixe signé, tuile "CA" non '
      'tappable (lecture seule, aucun repository de partage n\'expose de '
      'setArmorClassBonus)', (tester) async {
    // Bonus volontairement différent du modificateur d'initiative de
    // `_baseDetail` (dex 14 -> +2) : les deux suffixes partagent la même
    // tuile `CharacterStatPillsRow`, un "+2" collide avec l'autre sinon.
    fakeRepository.detailToReturn = _baseDetail.copyWith(armorClassBonus: 5);

    await pumpSharedView(tester);
    await tester.pumpAndSettle();

    // Recherche restreinte à la rangée de tuiles : "+5" peut aussi être le
    // modificateur d'une caractéristique/jet de sauvegarde affiché
    // ailleurs sur le même onglet.
    final suffixFinder = find.descendant(
      of: find.byType(CharacterStatPillsRow),
      matching: find.text('+5'),
    );
    expect(suffixFinder, findsOneWidget);

    // Tap sans effet : pas d'InkWell/Material tappable pour cette tuile
    // en lecture seule (`onTapArmorClass` non fourni par cet écran).
    await tester.tap(find.text('CA'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(suffixFinder, findsOneWidget);
  });

  testWidgets('tuiles de stat des trois onglets : seule INITIATIVE (jet de dé) '
      'est cliquable, ni CA, ni INSPIRATION, ni monnaies (ticket #416)', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      speed: 30,
      inspiration: true,
      currencyGp: 31,
      currencySp: 12,
    );
    await pumpSharedView(tester);
    await tester.pumpAndSettle();

    for (final (tab, labels, clickable) in [
      ('PERSO', ['VITESSE', 'CA', 'INITIATIVE', 'INSPIRATION'], ['INITIATIVE']),
      ('ÉQUIP.', ['CA', 'DISCRÉTION', 'CHARGE', 'HARMONISÉS'], <String>[]),
      ('SAC', ["PIÈCES D'OR", "PIÈCES D'ARGENT"], <String>[]),
    ]) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      final tiles = tester.widgetList<StatTile>(find.byType(StatTile));
      expect(tiles.map((tile) => tile.label), containsAll(labels), reason: tab);
      expect(
        [
          for (final tile in tiles)
            if (tile.onTap != null) tile.label,
        ],
        clickable,
        reason: tab,
      );
      expect(
        find.descendant(
          of: find.byType(StatTile),
          matching: find.byType(InkWell),
        ),
        findsNWidgets(clickable.length),
        reason: tab,
      );
    }
  });

  // Ticket Project #7 #361 : `ConditionsZone`/`ConditionChip` (ancien
  // pictogramme, maquette "Partage — Vue en lecture seule" du 13/09) ne sont
  // plus montés par cet écran — unification avec la composition radiale de
  // l'onglet "Personnage" (`CharacterRestAndConditionsRow`, même composant
  // que `character_detail_screen.dart`), qui affiche [ConditionDotChip] via
  // [ConditionsScrollStrip]. `onTapRest`/`onTapConditions` tous deux `null`
  // en lecture seule : `RestButton` visuellement désactivé (jamais de tap),
  // `ConditionsScrollStrip` sans chevron ni zone de tap,
  // `ConditionsAddSquareButton` absent du widget tree (pas un no-op, voir sa
  // documentation de classe).
  group('conditions (P6) : ligne Repos/États en lecture seule '
      '(CharacterRestAndConditionsRow, même composant que la fiche '
      'authentifiée)', () {
    testWidgets('toutes les pastilles (ConditionDotChip), RestButton '
        'désactivé, ConditionsAddSquareButton absent, aucun chevron ni zone '
        'de tap', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        conditions: ConditionType.values.take(6).toList(),
      );

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ConditionDotChip), findsNWidgets(6));
      expect(find.byType(ConditionsAddSquareButton), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ConditionsScrollStrip),
          matching: findSheetGlyph(SheetGlyph.chevron),
        ),
        findsNothing,
      );
      // `RestButton` reste affiché (pour la cohérence visuelle avec la
      // fiche authentifiée), mais désactivé : `onPressed` nul.
      final restButton = tester.widget<RestButton>(find.byType(RestButton));
      expect(restButton.onPressed, isNull);
      // Lecture seule : aucune zone de tap sur la bande de pastilles.
      expect(
        find.descendant(
          of: find.byType(ConditionsScrollStrip),
          matching: find.byType(InkWell),
        ),
        findsNothing,
      );
    });

    testWidgets('sans condition : la bande ne montre rien, '
        'ConditionsAddSquareButton reste absent (rien d\'éditable)', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ConditionDotChip), findsNothing);
      expect(find.byType(ConditionsAddSquareButton), findsNothing);
      // Rien après « Histoire », pas même le filet.
      expect(
        tester
            .widgetList<Container>(find.byType(Container))
            .where((c) => c.color == AppColors.dividerMuted),
        isEmpty,
      );
      final restButton = tester.widget<RestButton>(find.byType(RestButton));
      expect(restButton.onPressed, isNull);
    });
  });

  group('actions d\'écriture inaccessibles depuis la vue partagée/MJ (ticket '
      'Project #7 #361) — PV, montée de niveau, portrait, quitter une '
      'histoire', () {
    testWidgets('pastille PV sans effet (onTapAdjustHp no-op, '
        'hpActionsDisabled)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      // `warnIfMissed: false` : `hpActionsDisabled: true` laisse
      // `onTap: null` sur l'`InkWell` de la pastille (voir
      // `_HpPillArea`/`_HpPill`), qui n'enregistre alors aucun geste —
      // c'est précisément ce que ce test vérifie.
      await tester.tap(
        find.byKey(const Key('characterHpPill')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      // Aucune feuille d'ajustement PV ouverte : la fiche reste affichée
      // telle quelle, aucun nouveau `Scaffold`/sheet par-dessus.
      expect(find.text('Halltesse Ambrelune'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('bulle de niveau : ouvre la feuille "Classes & niveaux" (pure '
        'consultation) mais SANS le bouton "MONTER DE NIVEAU"', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('characterLevelBubbleTapTarget')));
      await tester.pumpAndSettle();

      expect(find.text('CLASSES & NIVEAUX'), findsOneWidget);
      expect(find.text('Magicienne'), findsOneWidget);
      expect(find.textContaining('MONTER DE NIVEAU'), findsNothing);
    });

    testWidgets('portrait sans effet (onTapPortrait no-op) : aucune feuille '
        'd\'upload', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('characterPortraitTap')));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('carte "Aventures" en lecture seule : aucun bouton "Quitter" '
        '(CharacterAdventuresCard.readOnly)', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        adventures: const [
          CharacterAdventure(
            characterCampaignId: 'cc-1',
            storyId: 'story-1',
            storyTitle: 'La Malédiction du Nord',
          ),
        ],
      );

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.text('AVENTURES'), findsOneWidget);
      expect(find.text('La Malédiction du Nord'), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsNothing);
    });
  });

  group('jet de dé toujours actif en vue partagée/MJ (ticket Project #7 #361, '
      'décision de Matthias du 17/12/2026)', () {
    testWidgets('tap sur un cercle de caractéristique ouvre '
        'showDiceRollSheet', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      // « FOR » est aussi une case des jets de sauvegarde.
      await tester.tap(
        find.descendant(
          of: find.byType(CharacterRadialVitalsHub),
          matching: find.text('FOR'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('FORCE'), findsOneWidget);
    });
  });

  testWidgets('changer d\'onglet affiche le contenu de l\'onglet Compétences '
      'en lecture seule', (tester) async {
    fakeRepository.detailToReturn = _baseDetail;

    await pumpSharedView(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('APT.'));
    await tester.pumpAndSettle();

    // "APTITUDES" apparaît 2 fois depuis le `SheetSegmentedControl`
    // "Compétences"/"Aptitudes" de cet onglet (ticket Project #7 #371) : le
    // titre `WoodBackHeader` de cet onglet (déjà "APTITUDES" avant ce
    // chantier) ET le libellé (toujours en majuscules) du second segment,
    // non sélectionné par défaut mais déjà dans l'arbre.
    expect(find.text('APTITUDES'), findsNWidgets(2));
  });

  testWidgets('onglet Apt., volet Compétences : champ de recherche sans loupe '
      'd\'en-tête, jet actif sur toute la ligne, détail d\'une maîtrise en '
      'lecture seule (ticket Project #7 #417)', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      skills: const [
        CharacterSkillRow(
          id: 1,
          name: 'Arcanes',
          abilityId: 'int',
          proficiency: 'competente',
        ),
        CharacterSkillRow(
          id: 2,
          name: 'Athlétisme',
          abilityId: 'str',
          proficiency: 'aucune',
        ),
      ],
      armorProficiencyNames: const ['légère'],
    );

    await pumpSharedView(
      tester,
      overrides: [
        proficiencyCatalogRepositoryProvider.overrideWithValue(
          const _EmptyProficiencyCatalogRepository(),
        ),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('APT.'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Rechercher'), findsNothing);
    expect(findWoodHeaderButton(SheetGlyph.search), findsNothing);
    expect(find.byType(SheetSearchField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'arc');
    await tester.pumpAndSettle();
    expect(find.text('Arcanes'), findsOneWidget);
    expect(find.text('Athlétisme'), findsNothing);

    // Bout de ligne, sur le bouton d20.
    final row = tester.getRect(find.byKey(const ValueKey('skillRow-1')));
    await tester.tapAt(row.centerRight - const Offset(10, 0));
    await tester.pumpAndSettle();
    expect(find.text('ARCANES'), findsOneWidget);
    Navigator.of(tester.element(find.text('ARCANES'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Légère'));
    await tester.pumpAndSettle();
    expect(find.text('ARMURES LÉGÈRES'), findsOneWidget);
    expect(find.byType(PrimaryButton), findsNothing);
    expect(find.byType(SecondaryButton), findsNothing);
  });

  // Sort inné de niveau >= 1 (D08) : pastille et marqueur affichés d'après
  // `innate_uses_spent`, sans aucune action.
  testWidgets('onglet Sorts : un sort inné épuisé affiche « Inné » et '
      '« Épuisé », un sort inné disponible sa pastille, aucun tap', (
    tester,
  ) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      spells: const [
        CharacterSpellEntry(
          id: 1,
          name: 'Ténèbres',
          level: 2,
          school: 'Évocation',
          status: SpellStatus.innate,
          innateUsesSpent: 1,
        ),
        CharacterSpellEntry(
          id: 2,
          name: 'Lueurs féeriques',
          level: 1,
          school: 'Évocation',
          status: SpellStatus.innate,
        ),
      ],
    );

    await pumpSharedView(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('SORTS'));
    await tester.pumpAndSettle();

    // Sans donnée de race sur le sort : « Inné », pas le nom de la race.
    expect(find.text('Inné'), findsNWidgets(2));
    expect(find.text('Épuisé'), findsOneWidget);

    await tester.tap(find.text('Ténèbres'));
    await tester.pumpAndSettle();
    // Referme ce premier panneau "Infos" avant le second tap : il reste
    // sinon ouvert par-dessus la ligne suivante (même motif de fermeture
    // que `character_detail_action_lock_test.dart`/`character_detail_
    // innate_spell_cast_test.dart`).
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lueurs féeriques'));
    await tester.pumpAndSettle();
    expect(find.text('LANCER'), findsNothing);
  });

  // Preuve bout-en-bout (qa-testeur) que le tap ouvre bien le panneau
  // "Infos" avec sa description — le test ci-dessus ne vérifie que
  // l'absence du bouton "LANCER", vraie aussi bien avant (tap bloqué net)
  // qu'après le passage en lecture seule (panneau ouvert sans ce bouton),
  // donc insuffisante à elle seule pour prouver que le panneau s'ouvre
  // réellement.
  testWidgets(
    'onglet Sorts : taper un sort ouvre bien le panneau "Infos" en lecture '
    'seule, avec son détail technique et sa description visibles',
    (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Ténèbres',
            level: 2,
            school: 'Évocation',
            status: SpellStatus.innate,
            castingTime: '1 action',
            description: 'Une obscurité magique se répand depuis ce point.',
          ),
        ],
      );

      await pumpSharedView(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ténèbres'));
      await tester.pumpAndSettle();

      // Le panneau "Infos" s'est bien ouvert (titre en majuscules, détail
      // technique, description) — pas seulement l'absence du bouton
      // "LANCER" (déjà vérifiée par le test précédent).
      expect(find.text('TÉNÈBRES'), findsOneWidget);
      expect(find.text("Temps d'incantation"), findsOneWidget);
      expect(find.text('1 action'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(
        find.text('Une obscurité magique se répand depuis ce point.'),
        findsOneWidget,
      );
      expect(find.text('LANCER'), findsNothing);
    },
  );

  group('onglet Sorts en lecture seule (ticket Project #7 #417)', () {
    final search = find.byTooltip('Rechercher');
    final spells = _baseDetail.copyWith(
      classes: _preparingClass,
      spells: const [
        CharacterSpellEntry(
          id: 1,
          name: 'Bouclier',
          level: 1,
          school: 'Abjuration',
          status: SpellStatus.prepared,
        ),
        CharacterSpellEntry(
          id: 2,
          name: 'Alarme',
          level: 1,
          school: 'Abjuration',
          status: SpellStatus.known,
        ),
      ],
      spellSlots: const [CharacterSpellSlot(level: 1, total: 4, used: 2)],
    );

    Future<void> openSpells(WidgetTester tester) async {
      await pumpSharedView(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();
    }

    testWidgets('ronds, emplacements et préparation affichés, sans crayon ni '
        'bascule : le rond ouvre le détail', (tester) async {
      fakeRepository.detailToReturn = spells;
      await openSpells(tester);

      expect(find.text('EMPLACEMENTS'), findsOneWidget);
      expect(find.byKey(CharacterSpellSlotsCard.correctionKey), findsNothing);
      expect(find.text('SORTS\u00A0PRÉPARÉS'), findsOneWidget);
      expect(spellMarkerGlyph(tester, 'Bouclier'), SheetGlyph.bookmark);
      expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmarkOutline);
      expect(spellToggleEnabled(tester, 'Bouclier'), isNull);
      expect(spellToggleEnabled(tester, 'Alarme'), isNull);
      expect(find.byTooltip('Préparer Alarme'), findsNothing);

      await tester.tapAt(
        tester.getCenter(inSpellRow('Alarme', find.byType(SheetRowMarker))),
      );
      await tester.pumpAndSettle();
      expect(find.text('ALARME'), findsOneWidget);
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text('LANCER'), findsNothing);
    });

    testWidgets('loupe d’en-tête : ouvre le champ et ses filtres, le fermer '
        'les efface', (tester) async {
      fakeRepository.detailToReturn = spells;
      await openSpells(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const Key('spellFilterButton')), findsNothing);

      await tester.tap(search);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('spellFilterButton')), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'ala');
      await tester.pumpAndSettle();
      expect(spellNamesInOrder(tester), ['Alarme']);

      await tester.tap(findSheetGlyph(SheetGlyph.close));
      await tester.pumpAndSettle();
      await tester.tap(findSheetGlyph(SheetGlyph.close));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(spellNamesInOrder(tester), ['Bouclier', 'Alarme']);
    });

    testWidgets('sans sort : pas de loupe, « Aucun sort »', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: _preparingClass,
      );
      await openSpells(tester);
      expect(find.text('Aucun sort'), findsOneWidget);
      expect(search, findsNothing);
    });

    testWidgets('rechargement en échec : la loupe disparaît avec le contenu', (
      tester,
    ) async {
      fakeRepository.detailToReturn = spells;
      await openSpells(tester);
      expect(search, findsOneWidget);

      fakeRepository.errorToThrow = const CharacterFailure('Hors ligne.');
      ProviderScope.containerOf(
        tester.element(find.byType(SharedCharacterViewScreen)),
      ).invalidate(sharedCharacterProvider);
      await tester.pumpAndSettle();
      expect(find.text('Bouclier'), findsNothing);
      expect(search, findsNothing);
    });
  });

  // BUG CORRIGE (qa-testeur a trouve le defaut le 29/10/2026, corrige par
  // dev-flutter le meme jour) -- trappe de regression permanente, conservee
  // telle quelle : contrairement a ce qu'affirmait la doc de classe de
  // `spell_preparation_filter_preference_provider.dart` ("valable aussi pour
  // un lecteur anonyme de shared_character_view_screen.dart") au moment ou
  // ce test a ete ecrit, le filtre memorise n'etait PAS applique a
  // l'ouverture de la fiche partagee -- il retombait silencieusement sur
  // "Tous", meme avec une valeur "prepared" deja en base au moment de
  // l'ouverture.
  //
  // Cause racine (corrigee) : `CharacterSpellsTabBody` lisait la preference
  // avec un `ref.read` UNIQUE en `initState` (snapshot figé, jamais
  // re-ecoute ensuite), jamais un `ref.watch` reactif. Or
  // `SpellPreparationFilterPreferenceController.build()` retombe lui-meme
  // "momentanement" sur `SpellPreparationFilter.all` tant que
  // `sharedPreferencesProvider` n'a pas resolu (`AsyncValue.loading` au tout
  // premier acces, `.value` nul -- voir sa propre doc de classe) : cette
  // resolution est TOUJOURS asynchrone (au moins un microtask Dart), meme
  // avec `SharedPreferences.getInstance()` deja "chaud" en coulisses. Le
  // `ref.read` de `initState` capturait donc systematiquement ce premier
  // retour a vide des que c'etait la PREMIERE lecture de ce provider dans la
  // session -- sans jamais se corriger ensuite, puisque rien ne re-ecoutait
  // le provider une fois la vraie valeur disponible.
  //
  // Sur la fiche du proprietaire, ce defaut ne se voyait quasiment jamais en
  // pratique : `character_list_screen.dart` (`UpdateSuggestedBanner`, voir
  // `features/app_update/presentation/widgets/update_suggested_banner.dart`
  // ligne 31) lit INCONDITIONNELLEMENT `updateBannerDismissalControllerProvider`
  // -> `sharedPreferencesProvider` des l'ecran d'accueil, largement avant que
  // le joueur ouvre une fiche puis l'onglet Sorts -- le provider avait donc
  // toujours resolu depuis longtemps. Mais `shared_character_view_screen.dart`
  // (lecteur anonyme d'un lien `/p/:token`) ne passe JAMAIS par
  // `character_list_screen.dart` : AUCUN autre widget de cet arbre ne lisait
  // jamais `sharedPreferencesProvider` avant que `CharacterSpellsTabBody` ne
  // le fasse lui-meme au premier tap sur "SORTS" -- le defaut etait donc
  // deterministe (pas une coincidence de timing du test), pas seulement une
  // possibilite theorique.
  //
  // Correctif applique : `CharacterSpellsTabBody.build()` lit desormais la
  // preference via `ref.watch` (plus de champ local `_preparationFilter` du
  // tout -- voir la doc de classe de `character_spells_tab_body.dart`),
  // pas via un `ref.read` figé en `initState` : la carte se met a jour
  // d'elle-meme dans le build suivant la resolution de
  // `sharedPreferencesProvider`, y compris sans rien qui "prechauffe" ce
  // provider en amont.
  group('onglet Sorts : filtre de préparation mémorisé sur l\'appareil '
      '(demande utilisateur du 29/10/2026) — s\'applique aussi en lecture '
      'seule, préférence locale jamais liée à un compte', () {
    const cantrip = CharacterSpellEntry(
      id: 1,
      name: 'Lumière',
      level: 0,
      school: 'Évocation',
      status: SpellStatus.known,
    );
    const preparedSpell = CharacterSpellEntry(
      id: 2,
      name: 'Bouclier',
      level: 1,
      school: 'Abjuration',
      status: SpellStatus.prepared,
    );
    const unpreparedSpell = CharacterSpellEntry(
      id: 3,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.known,
    );

    testWidgets(
      'un filtre "Préparés" déjà mémorisé sur l\'appareil (ex. choisi par '
      'le propriétaire de la fiche depuis son propre écran) s\'applique '
      'dès l\'ouverture de la fiche partagée, sans aucune action du '
      'lecteur anonyme',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'spell_preparation_filter_preference': 'prepared',
        });
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          classes: _preparingClass,
          spells: const [cantrip, preparedSpell, unpreparedSpell],
        );

        await pumpSharedView(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SORTS'));
        await tester.pumpAndSettle();

        expect(find.text('SORTS\u00A0PRÉPARÉS'), findsOneWidget);
        expect(find.text('Bouclier'), findsOneWidget);
        expect(find.text('Lumière'), findsOneWidget);
        if (find.text('Projectile magique').evaluate().isNotEmpty) {
          fail(
            'Régression du correctif du 29/10/2026 (voir le commentaire de '
            'ce groupe) : le filtre "Préparés" mémorisé sur l\'appareil '
            'n\'est plus appliqué à l\'ouverture de la fiche partagée -- '
            '"Projectile magique" (non préparé) est resté visible, la '
            'fiche partagée est retombée sur "Tous" malgré la valeur '
            '"prepared" déjà en base au moment de l\'ouverture.',
          );
        }

        // Confirme que le lecteur anonyme garde la main pour en changer
        // (préférence, pas verrou) -- comme sur la fiche du joueur.
        await tester.tap(find.text('Tous'));
        await tester.pumpAndSettle();
        expect(find.text('Projectile magique'), findsOneWidget);
      },
    );

    testWidgets('aucune valeur mémorisée (SharedPreferences vide) : la fiche '
        'partagée démarre sur "Tous", même comportement que l\'ancien état '
        'local', (tester) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: _preparingClass,
        spells: const [cantrip, preparedSpell, unpreparedSpell],
      );

      await pumpSharedView(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SORTS'));
      await tester.pumpAndSettle();

      expect(find.text('Projectile magique'), findsOneWidget);
    });
  });

  group('onglet Inventaire (SAC) : objet cliquable en lecture seule', () {
    testWidgets(
      'taper un objet ouvre bien le panneau "Infos" en lecture seule, avec '
      'son détail technique et sa description visibles, sans sheet '
      'd\'actions',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 10,
              name: 'Grimoire de magicienne',
              category: 'equipement_general',
              quantity: 1,
              equipped: false,
              totalWeight: 3,
              unitWeight: 3,
              description: 'Un lourd grimoire relié de cuir noirci.',
            ),
          ],
        );

        await pumpSharedView(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAC'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Grimoire de magicienne'));
        await tester.pumpAndSettle();

        // Le panneau "Infos" s'est bien ouvert (titre en majuscules, détail
        // technique, description) — pas la sheet d'actions (aucun bouton
        // "Utiliser"/"Équiper"/"Retirer", jamais exposés en lecture seule).
        expect(find.text('GRIMOIRE DE MAGICIENNE'), findsOneWidget);
        expect(find.text('Poids unitaire'), findsOneWidget);
        expect(find.text('DESCRIPTION'), findsOneWidget);
        expect(
          find.text('Un lourd grimoire relié de cuir noirci.'),
          findsOneWidget,
        );
        expect(find.text('Utiliser'), findsNothing);
        expect(find.text('Équiper'), findsNothing);
        expect(find.text('Retirer'), findsNothing);
      },
    );

    testWidgets(
      'rechargement en échec depuis « Sac » : la loupe disparaît avec '
      'le contenu',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 10,
              name: 'Épée longue',
              category: 'arme',
              quantity: 1,
              equipped: true,
            ),
          ],
        );
        await pumpSharedView(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAC'));
        await tester.pumpAndSettle();
        final search = find.byKey(CharacterInventoryHeaderActions.searchKey);
        expect(search, findsOneWidget);

        fakeRepository.errorToThrow = const CharacterFailure('Hors ligne.');
        ProviderScope.containerOf(
          tester.element(find.byType(SharedCharacterViewScreen)),
        ).invalidate(sharedCharacterProvider);
        await tester.pumpAndSettle();
        expect(find.text('Épée longue'), findsNothing);
        expect(search, findsNothing);
      },
    );

    testWidgets(
      'qa-testeur #377 : puces de filtre actives et sections ÉQUIPÉ / DANS '
      'LE SAC en lecture seule (MJ), sans ouvrir de sheet d\'actions',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 10,
              name: 'Épée longue',
              category: 'arme',
              quantity: 1,
              equipped: true,
            ),
            CharacterInventoryItem(
              id: 'inv-2',
              itemId: 11,
              name: 'Corde en chanvre',
              category: 'equipement_general',
              quantity: 1,
              equipped: false,
            ),
          ],
        );

        await pumpSharedView(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAC'));
        await tester.pumpAndSettle();

        // En-tête (ticket #416) : titre « SAC », loupe seule, aucun ajout.
        expect(
          find.descendant(
            of: find.byType(WoodBackHeader),
            matching: find.text('SAC'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(CharacterInventoryHeaderActions.searchKey),
          findsOneWidget,
        );
        expect(
          find.byKey(CharacterInventoryHeaderActions.addKey),
          findsNothing,
        );
        await tester.tap(find.byKey(CharacterInventoryHeaderActions.searchKey));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'corde');
        await tester.pumpAndSettle();
        expect(find.text('Corde en chanvre'), findsOneWidget);
        expect(find.text('Épée longue'), findsNothing);
        await tester.tap(findSheetGlyph(SheetGlyph.close));
        await tester.pumpAndSettle();
        await tester.tap(findSheetGlyph(SheetGlyph.close));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);

        expect(
          find.byKey(const ValueKey('inventorySectionHeader-equipped')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('inventorySectionHeader-bag')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey('inventoryFilterChip-weapons')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Épée longue'), findsOneWidget);
        expect(find.text('Corde en chanvre'), findsNothing);
        expect(
          find.byKey(const ValueKey('inventorySectionHeader-bag')),
          findsNothing,
        );

        await tester.tap(find.text('Épée longue'));
        await tester.pumpAndSettle();
        expect(find.text('Équiper'), findsNothing);
        expect(find.text('Déséquiper'), findsNothing);
        expect(find.text('Retirer'), findsNothing);
      },
    );
  });

  group('onglet Histoire (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section "Onglet Histoire")', () {
    testWidgets(
      'galerie/journal affichés en lecture seule (contenu présent), sans '
      'tuile "+"/"Ajouter une note"',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          galleryPhotos: [
            CharacterGalleryPhoto(
              id: 'photo-1',
              url: 'https://example.com/1.png',
              createdAt: DateTime(2026, 9, 1),
            ),
          ],
          journalEntries: [
            CharacterJournalEntry(
              id: 'entry-1',
              body: 'Première séance.',
              createdAt: DateTime(2026, 9, 1, 20, 0),
            ),
          ],
        );

        await pumpSharedView(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(HistoryButton));
        await tester.pumpAndSettle();

        expect(find.text('GALERIE'), findsOneWidget);
        expect(find.text('JOURNAL DE CAMPAGNE'), findsOneWidget);
        expect(find.text('Première séance.'), findsOneWidget);
        expect(find.byIcon(Icons.add), findsNothing);
        expect(find.text('Ajouter une note'), findsNothing);
      },
    );

    testWidgets(
      'aucun champ, aucune photo, aucune entrée : bandeau "AUCUNE HISTOIRE '
      'RENSEIGNÉE" sans sous-titre/bouton, GALERIE/JOURNAL absentes (rien '
      'à ajouter/montrer en lecture seule)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail;

        await pumpSharedView(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(HistoryButton));
        await tester.pumpAndSettle();

        expect(find.text('AUCUNE HISTOIRE RENSEIGNÉE'), findsOneWidget);
        expect(find.text('RENSEIGNER MON HISTOIRE'), findsNothing);
        expect(find.text('GALERIE'), findsNothing);
        expect(find.text('JOURNAL DE CAMPAGNE'), findsNothing);
      },
    );
  });

  group('carte "ARMES ÉQUIPÉES" (onglet "Personnage")', () {
    testWidgets(
      'arme équipée : nom, attaque, dégâts avec modificateur, portée et type '
      '(propriétés dans le détail seulement)',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 10,
              name: 'Arc long',
              category: 'arme',
              quantity: 1,
              equipped: true,
              weaponProperties: CharacterInventoryWeaponProperties(
                damageDice: '1d8',
                damageType: 'perforant',
                properties: ['lourde', 'munitions'],
                rangeNormal: 150,
                rangeMax: 600,
              ),
            ),
            CharacterInventoryItem(
              id: 'inv-2',
              itemId: 11,
              name: 'Dague non équipée',
              category: 'arme',
              quantity: 1,
              equipped: false,
            ),
          ],
        );

        await pumpSharedView(tester);
        await tester.pumpAndSettle();

        expect(find.text('ARMES ÉQUIPÉES'), findsOneWidget);
        expect(find.text('Arc long'), findsOneWidget);
        // Munitions -> Dextérité (14 -> +2), aucune maîtrise déclarée sur
        // `_baseDetail` -> bonus d'attaque +2 seul, même modificateur
        // intégré aux dégâts.
        final equippedWeaponsCard = find.byType(CharacterEquippedWeaponsCard);
        expect(
          find.descendant(of: equippedWeaponsCard, matching: find.text('+2')),
          findsOneWidget,
        );
        expect(find.text('1d8+2'), findsOneWidget);
        expect(find.text('Distance 150 / 600 m · perforant'), findsOneWidget);
        expect(find.text('lourde, munitions'), findsNothing);
        expect(find.textContaining('Portée'), findsNothing);
        expect(find.text('Dague non équipée'), findsNothing);
      },
    );

    testWidgets(
      'lecture seule (ticket #416) : « EN MAIN » sans « Prendre en main », '
      'bouclier, jet et détail actifs, « Équipement › » ouvre « Équip. » avec '
      'sa barre d\'arme sans « Échanger »',
      (tester) async {
        fakeRepository.detailToReturn = _baseDetail.copyWith(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 10,
              name: 'Marteau de guerre',
              category: 'arme',
              quantity: 1,
              equipped: true,
              weaponProperties: CharacterInventoryWeaponProperties(
                damageDice: '1d8',
                damageType: 'contondant',
                properties: ['polyvalente'],
              ),
            ),
            CharacterInventoryItem(
              id: 'inv-2',
              itemId: 12,
              name: 'Bouclier',
              category: 'bouclier',
              quantity: 1,
              equipped: true,
              armorProperties: CharacterInventoryArmorProperties(
                acBase: 2,
                acDexBonus: 'aucun',
                stealthDisadvantage: false,
              ),
            ),
          ],
        );

        await pumpSharedView(tester);
        await tester.pumpAndSettle();

        expect(find.text('EN MAIN'), findsOneWidget);
        expect(find.text('Prendre en main'), findsNothing);
        expect(find.text('Bouclier'), findsOneWidget);
        expect(find.text('+2 CA'), findsOneWidget);
        // Maîtrise évaluée sur la fiche du propriétaire seulement.
        expect(find.text('Non maîtrisé'), findsNothing);

        await tester.ensureVisible(find.text('Bouclier'));
        await tester.tap(find.text('Marteau de guerre'));
        await tester.pumpAndSettle();
        expect(find.text("Bonus d'attaque"), findsOneWidget);
        Navigator.of(tester.element(find.text("Bonus d'attaque"))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Détails : Marteau de guerre'));
        await tester.pumpAndSettle();
        expect(find.text('Propriétés'), findsOneWidget);
        Navigator.of(tester.element(find.text('Propriétés'))).pop();
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Équipement ›'));
        await tester.tap(find.text('Équipement ›'));
        await tester.pumpAndSettle();
        expect(find.text('ARME SECONDAIRE'), findsOneWidget);
        expect(find.text('Échanger'), findsNothing);
      },
    );

    testWidgets('aucune arme équipée : état vide', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.text('Aucune arme équipée'), findsOneWidget);
    });
  });

  testWidgets('carte "SORTS PRÊTS" en lecture seule : emplacements affichés, '
      'aucun bouton pour lancer, « Infos » par la ligne', (tester) async {
    fakeRepository.detailToReturn = _baseDetail.copyWith(
      classes: _preparingClass,
      spells: const [
        CharacterSpellEntry(
          id: 1,
          name: 'Bouclier',
          level: 1,
          school: 'Abjuration',
          status: SpellStatus.prepared,
        ),
      ],
      spellSlots: const [CharacterSpellSlot(level: 1, total: 4, used: 2)],
    );
    await pumpSharedView(tester);
    await tester.pumpAndSettle();

    expect(find.byType(CharacterReadySpellsCard), findsOneWidget);
    expect(find.text('NIV. 1'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CharacterReadySpellsCard),
        matching: find.byType(SheetRoundButton),
      ),
      findsNothing,
    );

    await tester.ensureVisible(spellRow('Bouclier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bouclier'));
    await tester.pumpAndSettle();
    expect(find.text('BOUCLIER'), findsOneWidget);
    expect(find.text('LANCER'), findsNothing);
    expect(find.text('Ne plus préparer'), findsNothing);
  });

  group('carte "ARME DE PACTE" en lecture seule (Pacte de la lame)', () {
    testWidgets('Occultiste Pacte de la lame : carte affichée sans bouton', (
      tester,
    ) async {
      fakeRepository.detailToReturn = _baseDetail.copyWith(
        classes: const [
          CharacterDetailClassRow(
            classId: 1,
            className: 'Occultiste',
            level: 3,
            isPrimary: true,
            savingThrowProficiencies: [],
            hitDie: 8,
          ),
        ],
        classChoices: const [
          CharacterClassChoice(
            featureName: 'Faveur de pacte',
            chosenValue: 'lame',
          ),
        ],
        pactWeapon: const PactWeaponOption(
          id: 1,
          name: 'Rapière',
          damageDice: '1d8',
          damageType: 'perforant',
          properties: ['finesse'],
        ),
      );

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.byType(CharacterPactWeaponCard), findsOneWidget);
      expect(find.text('ARME DE PACTE'), findsOneWidget);
      expect(find.text('Rapière'), findsOneWidget);
      expect(find.text('Perforant · finesse'), findsOneWidget);
      expect(find.text('Choisir une forme'), findsNothing);
      expect(find.text('Changer de forme'), findsNothing);
    });

    testWidgets('autre classe/pacte : aucune carte', (tester) async {
      fakeRepository.detailToReturn = _baseDetail;

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(find.byType(CharacterPactWeaponCard), findsNothing);
    });
  });

  testWidgets(
    'échec réseau : affiche le message d\'erreur avec un bouton "Réessayer"',
    (tester) async {
      fakeRepository.errorToThrow = const CharacterFailure(
        'Impossible de charger ce personnage. Réessayez.',
      );

      await pumpSharedView(tester);
      await tester.pumpAndSettle();

      expect(
        find.text('Impossible de charger ce personnage. Réessayez.'),
        findsOneWidget,
      );
      // Ni le bouton dé libre fixe pendant l'état d'erreur.
      expect(find.byType(FreeDiceRollButton), findsNothing);

      fakeRepository.errorToThrow = null;
      fakeRepository.detailToReturn = _baseDetail;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();

      expect(find.text('Halltesse Ambrelune'), findsOneWidget);
    },
  );

  group(
    'fiche d’un membre de groupe (SharedCharacterViewScreen.groupMember)',
    () {
      Future<void> pumpGroupMemberView(WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              characterSharingRepositoryProvider.overrideWithValue(
                fakeRepository,
              ),
            ],
            child: MaterialApp.router(
              // Voir le commentaire équivalent de `buildTestWidget` ci-dessus.
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('fr'),
              routerConfig: GoRouter(
                initialLocation: '/groups/g-1/members/c-9',
                routes: [
                  GoRoute(
                    path: '/groups/:id/members/:characterId',
                    builder: (context, state) =>
                        SharedCharacterViewScreen.groupMember(
                          groupId: state.pathParameters['id']!,
                          characterId: state.pathParameters['characterId']!,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      testWidgets(
        'charge la fiche via le groupe et l’affiche en lecture seule',
        (tester) async {
          fakeRepository.detailToReturn = _baseDetail;

          await pumpGroupMemberView(tester);

          expect(fakeRepository.lastGroupMember?.groupId, 'g-1');
          expect(fakeRepository.lastGroupMember?.characterId, 'c-9');
          expect(
            find.text('Lecture seule — les jets de dé restent disponibles'),
            findsOneWidget,
          );
          expect(find.text('Halltesse Ambrelune'), findsOneWidget);
          expect(find.text('PERSO'), findsOneWidget);
        },
      );

      testWidgets('fiche inaccessible (résultat null) : message propre au '
          'groupe, sans parler de lien', (tester) async {
        fakeRepository.detailToReturn = null;

        await pumpGroupMemberView(tester);

        expect(find.text('MEMBRE DU GROUPE'), findsOneWidget);
        expect(find.text("Cette fiche n'est plus accessible"), findsOneWidget);
        expect(find.textContaining('lien'), findsNothing);
      });
    },
  );

  // Plafond de la police pixel (D192, PR 2) : x2,0 et x3,0 sur 320/360 dp,
  // sans débordement, mot coupé ni display sous 11 px (voir
  // `display_scale_helpers.dart`).
  //
  // Fixture avec Pacte de la lame (même détail que le groupe "ARME DE PACTE"
  // ci-dessus) plutôt que `_baseDetail` nu (ticket Project #7 #361) : elle
  // ajoute une carte de plus en fin de page. Depuis le ticket #416 (T10),
  // aucune carte de cet écran n'a plus de titre en police pixel :
  // `expectDisplayTextSane` n'y trouve plus rien à mesurer et vérifie surtout
  // l'absence de débordement, sur la page entière (défilement jusqu'à la
  // dernière carte).
  group('grande police : fiche partagée', () {
    final detailWithDisplayText = _baseDetail.copyWith(
      classes: const [
        CharacterDetailClassRow(
          classId: 1,
          className: 'Occultiste',
          level: 3,
          isPrimary: true,
          savingThrowProficiencies: [],
          hitDie: 8,
        ),
      ],
      classChoices: const [
        CharacterClassChoice(
          featureName: 'Faveur de pacte',
          chosenValue: 'lame',
        ),
      ],
      pactWeapon: const PactWeaponOption(
        id: 1,
        name: 'Rapière',
        damageDice: '1d8',
        damageType: 'perforant',
        properties: ['finesse'],
      ),
    );
    // Libellés à 6,5 sur la planche ; 11 au moins partout ailleurs.
    final tabBar = find.byType(BottomTabBar<CharacterDetailTab>);
    for (final scale in displayScaleFactors) {
      for (final width in displayScaleWidths) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          await useScaledView(tester, scale: scale, width: width, height: 2000);
          fakeRepository.detailToReturn = detailWithDisplayText;
          await tester.pumpWidget(buildTestWidget());
          await tester.pumpAndSettle();
          // Débordements du haut de la page (jets de sauvegarde…), avant que
          // le défilement ne démonte ces cartes.
          expectDisplayTextSane(tester, small: tabBar);
          // Dernière carte de la page : aux échelles extrêmes elle est
          // au-delà du `cacheExtent` du `ListView`, donc pas construite tant
          // qu'on n'a pas défilé jusqu'à elle.
          await tester.scrollUntilVisible(
            find.byType(CharacterPactWeaponCard),
            500,
          );
          await tester.pumpAndSettle();
          expect(find.text('ARME DE PACTE'), findsOneWidget);
          expectDisplayTextSane(tester, small: tabBar);
        });
      }
    }
  });
}
