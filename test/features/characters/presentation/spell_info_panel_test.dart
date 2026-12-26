// Tests de widget du panneau "Infos" d'un sort
// (`presentation/widgets/spell_info_panel.dart`) et de la sheet de choix de
// niveau d'emplacement que son bouton "Lancer" peut ouvrir
// (`presentation/widgets/spell_action_sheet.dart::castSpellFlow`) — même
// patron que `rest_sheet_test.dart` : le panneau est ouvert depuis un
// `Builder` minimal, `onCastSpell` est un simple callback synchrone
// enregistrant ses appels (toute la logique d'écriture réseau vit dans
// `character_detail_screen.dart`, hors périmètre de ce fichier).
//
// Remplace l'ancien `spell_action_sheet_test.dart` : le tap sur une ligne de
// sort de l'onglet "Sorts" ouvrait jusque-là une sheet intermédiaire
// "Infos"/"Lancer" (`showSpellActionSheet`) avant d'atteindre ce panneau —
// retirée (retour utilisateur : "Lancer" étant déjà accessible depuis
// "Infos", l'étape intermédiaire n'ajoutait qu'un aller-retour), le tap
// ouvre désormais directement ce panneau ([showSpellInfoPanel]).

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_annotator.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/spell_cast_block_reason.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/domain/spellcasting_stats.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _cantrip = CharacterSpellEntry(
  id: 1,
  name: 'Lumière',
  level: 0,
  school: 'Évocation',
  status: SpellStatus.known,
);

const _fireball = CharacterSpellEntry(
  id: 2,
  name: 'Boule de feu',
  level: 3,
  school: 'Évocation',
  // 'préparé' (et non 'connu') : ces tests portent sur le flux de lancer, qui
  // exige désormais `SpellStatusFormatter.canCast` — voir
  // `spell_status_formatter_test.dart` pour les tests dédiés au statut lui-même.
  status: SpellStatus.prepared,
  castingTime: '1 action',
  range: '45 mètres',
  components: {
    'verbal': true,
    'somatic': true,
    'material': true,
    'material_desc': 'du guano',
  },
  duration: 'Instantanée',
  concentration: false,
  description: 'Une sphère de feu explose.',
);

/// Bouton "Lancer" de `showCastInnateSpellConfirmationDialog` (décision
/// utilisateur du 09/10/2026, voir `cast_innate_spell_confirmation_dialog
/// .dart`) — scopé au `Dialog` plutôt qu'à son libellé seul : pour un sort à
/// double route (D43), cette confirmation s'affiche par-dessus le panneau
/// "Infos" encore ouvert, dont le bouton principal porte le même libellé
/// "LANCER" (`find.widgetWithText(PrimaryButton, 'LANCER')` serait donc
/// ambigu, deux candidats).
Finder _confirmDialogCastButton(WidgetTester tester, String spellName) {
  final dialog = find.ancestor(
    of: find.text('Lancer $spellName ?'),
    matching: find.byType(Dialog),
  );
  return find.descendant(
    of: dialog,
    matching: find.widgetWithText(PrimaryButton, 'LANCER'),
  );
}

void main() {
  List<CharacterSpellEntry> castCalls = [];
  List<int?> castLevels = [];
  List<CharacterSpellSlot?> castSlots = [];
  List<CharacterSpellEntry> preparedToggleCalls = [];

  Future<void> pumpPanel(
    WidgetTester tester, {
    required CharacterSpellEntry spell,
    required List<CharacterSpellSlot> spellSlots,
    CharacterSpellSlot? pactSlot,
    List<SpellcastingStats> spellcastingStatsByClass = const [],
    bool readOnly = false,
    Locale locale = const Locale('fr'),
  }) async {
    castCalls = [];
    castLevels = [];
    castSlots = [];
    preparedToggleCalls = [];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showSpellInfoPanel(
                  context,
                  spell: spell,
                  spellSlots: spellSlots,
                  pactSlot: pactSlot,
                  spellcastingStatsByClass: spellcastingStatsByClass,
                  readOnly: readOnly,
                  onCastSpell: (castSpell, slot) {
                    castCalls.add(castSpell);
                    castLevels.add(slot?.level);
                    castSlots.add(slot);
                  },
                  onTogglePrepared: preparedToggleCalls.add,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'tap direct : affiche immédiatement le détail technique complet et la '
    'description, sans sheet "Infos"/"Lancer" intermédiaire',
    (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
      );

      expect(find.text('BOULE DE FEU'), findsOneWidget);
      expect(find.text('Évocation · Niveau 3'), findsOneWidget);
      expect(find.text("Temps d'incantation"), findsOneWidget);
      expect(find.text('1 action'), findsOneWidget);
      expect(find.text('Portée'), findsOneWidget);
      expect(find.text('45 mètres'), findsOneWidget);
      expect(find.text('Composantes'), findsOneWidget);
      expect(find.text('V, S, M — du guano'), findsOneWidget);
      expect(find.text('Durée'), findsOneWidget);
      expect(find.text('Instantanée'), findsOneWidget);
      expect(find.text('Concentration'), findsOneWidget);
      expect(find.text('Non'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('Une sphère de feu explose.'), findsOneWidget);
      // Ni "Infos" ni sheet intermédiaire : un seul bouton d'action, "Lancer".
      expect(find.text('Infos'), findsNothing);
      expect(find.widgetWithText(PrimaryButton, 'LANCER'), findsOneWidget);
    },
  );

  testWidgets('un cantrip : "Lancer" exécute directement sans sheet de choix, '
      'slotLevel null', (tester) async {
    await pumpPanel(tester, spell: _cantrip, spellSlots: const []);

    expect(find.text('LUMIÈRE'), findsOneWidget);
    await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
    await tester.pumpAndSettle();

    expect(castCalls, [_cantrip]);
    expect(castLevels, [null]);
    // Le panneau est refermé.
    expect(find.text('LUMIÈRE'), findsNothing);
  });

  testWidgets(
    'un seul niveau éligible : "Lancer" exécute directement ce niveau, sans '
    'sheet de choix',
    (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
      );

      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();

      expect(castCalls, [_fireball]);
      expect(castLevels, [3]);
      expect(
        find.textContaining("Choisissez le niveau d'emplacement"),
        findsNothing,
      );
    },
  );

  testWidgets(
    'plusieurs niveaux éligibles : "Lancer" ouvre une sheet de choix, un '
    'niveau épuisé reste listé mais non sélectionnable',
    (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [
          CharacterSpellSlot(level: 3, total: 2, used: 2), // épuisé
          CharacterSpellSlot(level: 4, total: 1, used: 0),
        ],
      );

      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();

      expect(find.text('Lancer Boule de feu'), findsOneWidget);
      expect(find.text('Niveau 3'), findsOneWidget);
      expect(find.text('Niveau 4'), findsOneWidget);
      expect(find.text('Épuisé'), findsOneWidget);

      // Le niveau épuisé (3) ne doit rien déclencher au tap.
      await tester.tap(find.text('Niveau 3'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // Confirme avec la présélection par défaut (niveau 4, seul disponible).
      final confirmButton = tester.widget<PrimaryButton>(
        find.widgetWithText(PrimaryButton, 'LANCER'),
      );
      expect(confirmButton.onPressed, isNotNull);
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();

      expect(castCalls, [_fireball]);
      expect(castLevels, [4]);
    },
  );

  testWidgets(
    'un emplacement de pacte ET un emplacement classique au même niveau '
    'numérique : les 2 options sont listées et sélectionnables '
    'indépendamment (identité d\'objet, pas comparaison de niveau)',
    (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 1, used: 0)],
        pactSlot: const CharacterSpellSlot(
          level: 3,
          total: 1,
          used: 0,
          isPact: true,
        ),
      );

      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();

      // Deux options distinctes affichées malgré le même niveau numérique.
      expect(find.text('Niveau 3'), findsOneWidget);
      expect(find.text('Niveau 3 (pacte)'), findsOneWidget);

      // Sélectionne explicitement l'option de pacte.
      await tester.tap(find.text('Niveau 3 (pacte)'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();

      expect(castCalls, [_fireball]);
      expect(castSlots, hasLength(1));
      expect(castSlots.single!.isPact, isTrue);
      expect(castSlots.single!.level, 3);
    },
  );

  testWidgets('même cas, mais l\'option classique (non pacte) est choisie', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      spell: _fireball,
      spellSlots: const [CharacterSpellSlot(level: 3, total: 1, used: 0)],
      pactSlot: const CharacterSpellSlot(
        level: 3,
        total: 1,
        used: 0,
        isPact: true,
      ),
    );

    await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Niveau 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
    await tester.pumpAndSettle();

    expect(castCalls, [_fireball]);
    expect(castSlots, hasLength(1));
    expect(castSlots.single!.isPact, isFalse);
    expect(castSlots.single!.level, 3);
  });

  // "Sauvegarde : [Carac] · DD [X]" (ticket Project #7 #376) — même calcul
  // DD que la carte "Sorts prêts" de l'onglet "Personnage" (ticket #369,
  // `SpellcastingStatsCalculator`) : ces tests construisent `SpellcastingStats`
  // avec la MÊME méthode (`statsFor`) que `CharacterDetail
  // .spellcastingStatsByClass`, pour prouver la non-divergence demandée par
  // les critères d'acceptation, plutôt que de recalculer un DD indépendant.
  group('ligne "Sauvegarde : [Carac] · DD [X]" (ticket #376, calcul mutualisé '
      'avec #369)', () {
    testWidgets(
      'une seule classe lanceuse transmise : affiche sa caractéristique et '
      'son DD, identiques à SpellcastingStatsCalculator (même source que '
      'la carte "Sorts prêts")',
      (tester) async {
        final stats = SpellcastingStatsCalculator.statsFor(
          classId: 1,
          className: 'Magicien',
          abilityScores: const {'int': 16},
          proficiencyBonus: 3,
        )!;
        // Mod. INT 16 = +3 -> DD = 8 + 3 + 3 = 14.
        expect(stats.saveDc, 14);

        await pumpPanel(
          tester,
          spell: _fireball,
          spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
          spellcastingStatsByClass: [stats],
        );

        expect(find.text('Sauvegarde'), findsOneWidget);
        expect(find.text('Intelligence · DD 14'), findsOneWidget);
      },
    );

    testWidgets(
      'aucune classe lanceuse transmise (liste vide, défaut) : la ligne '
      'est absente',
      (tester) async {
        await pumpPanel(
          tester,
          spell: _fireball,
          spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
        );

        expect(find.text('Sauvegarde'), findsNothing);
      },
    );

    testWidgets('multiclassé : affiche le DD de la classe désignée par '
        'sourceClassIds, pas celui de l\'autre classe lanceuse', (
      tester,
    ) async {
      final wizard = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16, 'cha': 10},
        proficiencyBonus: 2,
      )!;
      final warlock = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Occultiste',
        abilityScores: const {'int': 16, 'cha': 18},
        proficiencyBonus: 2,
      )!;
      // Mod. INT 16 = +3 -> DD magicien = 13 ; mod. CHA 18 = +4 -> DD
      // occultiste = 14 : volontairement différents pour prouver que
      // c'est bien le bon qui s'affiche.
      expect(wizard.saveDc, 13);
      expect(warlock.saveDc, 14);

      final warlockSpell = CharacterSpellEntry(
        id: 50,
        name: 'Lames du bannissement',
        level: 2,
        school: 'Invocation',
        status: SpellStatus.known,
        sourceClassIds: const {2},
      );

      await pumpPanel(
        tester,
        spell: warlockSpell,
        spellSlots: const [],
        spellcastingStatsByClass: [wizard, warlock],
      );

      expect(find.text('Charisme · DD 14'), findsOneWidget);
      expect(find.text('Intelligence · DD 13'), findsNothing);
    });

    // RAW confirmé par `regles-dnd` (Sage Advice Compendium, Jeremy
    // Crawford) : un sort partagé entre PLUSIEURS classes lanceuses du
    // personnage n'a pas de DD canonique unique — le joueur choisit la
    // caractéristique à chaque lancer. Les DEUX lignes doivent donc
    // apparaître (jamais une seule, « au hasard »).
    testWidgets('multiclassé, sort PARTAGÉ entre les 2 classes lanceuses '
        '(sourceClassIds contient les 2 classId) : affiche les DEUX lignes, '
        'chacune avec le nom de sa classe entre parenthèses', (tester) async {
      final wizard = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16, 'cha': 10},
        proficiencyBonus: 2,
      )!;
      final warlock = SpellcastingStatsCalculator.statsFor(
        classId: 2,
        className: 'Occultiste',
        abilityScores: const {'int': 16, 'cha': 18},
        proficiencyBonus: 2,
      )!;
      expect(wizard.saveDc, 13);
      expect(warlock.saveDc, 14);

      final sharedSpell = CharacterSpellEntry(
        id: 51,
        name: 'Sort partagé',
        level: 2,
        school: 'Invocation',
        status: SpellStatus.known,
        sourceClassIds: const {1, 2},
      );

      await pumpPanel(
        tester,
        spell: sharedSpell,
        spellSlots: const [],
        spellcastingStatsByClass: [wizard, warlock],
      );

      // Les deux lignes, précisant chacune leur classe — jamais le format
      // mono-classe (sans précision) ici, puisque 2 classes sont valides.
      expect(find.text('Sauvegarde'), findsNWidgets(2));
      expect(find.text('Intelligence · DD 13 (Magicien)'), findsOneWidget);
      expect(find.text('Charisme · DD 14 (Occultiste)'), findsOneWidget);
      expect(find.text('Intelligence · DD 13'), findsNothing);
      expect(find.text('Charisme · DD 14'), findsNothing);
    });

    testWidgets(
      'multiclassé, sort d\'origine inconnue (sourceClassIds vide) : la '
      'ligne reste absente plutôt que de prêter le DD d\'une classe au '
      'hasard',
      (tester) async {
        final wizard = SpellcastingStatsCalculator.statsFor(
          classId: 1,
          className: 'Magicien',
          abilityScores: const {'int': 16},
          proficiencyBonus: 2,
        )!;
        final warlock = SpellcastingStatsCalculator.statsFor(
          classId: 2,
          className: 'Occultiste',
          abilityScores: const {'cha': 18},
          proficiencyBonus: 2,
        )!;

        await pumpPanel(
          tester,
          spell: _fireball,
          spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
          spellcastingStatsByClass: [wizard, warlock],
        );

        expect(find.text('Sauvegarde'), findsNothing);
      },
    );

    testWidgets('anglais : libellé "Save" et "DC" au lieu de "DD"', (
      tester,
    ) async {
      final stats = SpellcastingStatsCalculator.statsFor(
        classId: 1,
        className: 'Magicien',
        abilityScores: const {'int': 16},
        proficiencyBonus: 3,
      )!;

      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
        spellcastingStatsByClass: [stats],
        locale: const Locale('en'),
      );

      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Intelligence · DC 14'), findsOneWidget);
    });
  });

  group('distinction connu/préparé (SpellStatusFormatter)', () {
    const knownSpell = CharacterSpellEntry(
      id: 3,
      name: 'Toile d\'araignée',
      level: 2,
      school: 'Conjuration',
      status: SpellStatus.known,
    );

    const preparedSpell = CharacterSpellEntry(
      id: 4,
      name: 'Immobilisation de personne',
      level: 2,
      school: 'Enchantement',
      status: SpellStatus.prepared,
    );

    testWidgets(
      'taper "Préparer ce sort" appelle onTogglePrepared avec le sort et '
      'referme le panneau, sans lancer castSpell',
      (tester) async {
        await pumpPanel(
          tester,
          spell: knownSpell,
          spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        );

        await tester.tap(find.text('Préparer ce sort'));
        await tester.pumpAndSettle();

        expect(preparedToggleCalls, [knownSpell]);
        expect(castCalls, isEmpty);
        expect(find.text('TOILE D\'ARAIGNÉE'), findsNothing);
      },
    );

    testWidgets(
      'un sort niveau >= 1 \'préparé\' : "Lancer" est actif et le lien '
      'affiche "Ne plus préparer"',
      (tester) async {
        await pumpPanel(
          tester,
          spell: preparedSpell,
          spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        );

        final button = tester.widget<PrimaryButton>(
          find.widgetWithText(PrimaryButton, 'LANCER'),
        );
        expect(button.onPressed, isNotNull);
        expect(find.text('Ne plus préparer'), findsOneWidget);
        expect(find.text('Préparer ce sort'), findsNothing);
      },
    );

    testWidgets(
      'taper "Ne plus préparer" appelle onTogglePrepared avec le sort',
      (tester) async {
        await pumpPanel(
          tester,
          spell: preparedSpell,
          spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        );

        await tester.tap(find.text('Ne plus préparer'));
        await tester.pumpAndSettle();

        expect(preparedToggleCalls, [preparedSpell]);
      },
    );

    testWidgets('un cantrip (niveau 0) : aucun lien de bascule de préparation '
        '(canTogglePrepared toujours faux)', (tester) async {
      await pumpPanel(tester, spell: _cantrip, spellSlots: const []);

      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text('Ne plus préparer'), findsNothing);
    });
  });

  void useScreen(WidgetTester tester, Size size, double textScale) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  Finder castButton() => find.widgetWithText(PrimaryButton, 'LANCER');

  // Les combinaisons d'emplacements (niveau inférieur/supérieur, pacte
  // épuisé...) et l'équivalence avec l'ancienne règle d'activation sont
  // couvertes par `domain/spell_cast_block_reason_test.dart` : ce groupe ne
  // prouve que le câblage du panneau (raison -> bouton + ligne) et sa mise en
  // page.
  group('raison affichée sous "Lancer" désactivé (SpellCastBlockReason)', () {
    final unpreparedMessage = SpellCastBlockReason.unprepared.message;
    final noSlotMessage = SpellCastBlockReason.noSlotAvailable.message;
    final innateSpentMessage = SpellCastBlockReason.innateUseSpent.message;

    // Toute ligne de raison, pas seulement celle attendue.
    Finder reasonLine() => find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          SpellCastBlockReason.values.any(
            (reason) => reason.message == widget.data,
          ),
    );

    bool castEnabled(WidgetTester tester) =>
        tester.widget<PrimaryButton>(castButton()).onPressed != null;

    void expectCastable(WidgetTester tester) {
      expect(castEnabled(tester), isTrue, reason: '"Lancer" doit être actif');
      expect(reasonLine(), findsNothing);
    }

    void expectBlocked(WidgetTester tester, String message) {
      expect(
        castEnabled(tester),
        isFalse,
        reason: '"Lancer" doit être désactivé',
      );
      // Une seule ligne, et c'est la bonne.
      expect(reasonLine(), findsOneWidget);
      expect(find.text(message), findsOneWidget);
    }

    const knownSpell = CharacterSpellEntry(
      id: 10,
      name: 'Maléfice',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.known,
    );

    const innateSpell = CharacterSpellEntry(
      id: 11,
      name: 'Ténèbres',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.innate,
    );

    // Usage déjà dépensé depuis le dernier repos long.
    const innateSpentSpell = CharacterSpellEntry(
      id: 14,
      name: 'Ténèbres',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.innate,
      innateUsesSpent: 1,
    );

    const grantedSpell = CharacterSpellEntry(
      id: 12,
      name: 'Arme spirituelle',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.prepared,
      grantSource: SpellGrantSource.domain,
      isPersisted: false,
      storedStatus: SpellStatus.known,
    );

    testWidgets('sort lançable : bouton actif et aucune ligne', (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
      );

      expectCastable(tester);
    });

    testWidgets('sort non préparé : désactivé, raison "non préparé" centrée '
        'sous le bouton, lien "Préparer ce sort", et taper le bouton ne lance '
        'rien', (tester) async {
      await pumpPanel(
        tester,
        spell: knownSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
      );

      expectBlocked(tester, unpreparedMessage);
      expect(find.text('Préparer ce sort'), findsOneWidget);
      expect(find.text('Ne plus préparer'), findsNothing);
      expect(
        tester.widget<Text>(find.text(unpreparedMessage)).textAlign,
        TextAlign.center,
      );
      expect(
        tester.getRect(find.text(unpreparedMessage)).top,
        greaterThan(tester.getRect(castButton()).bottom),
      );

      await tester.tap(castButton(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(castCalls, isEmpty);
      expect(find.text('MALÉFICE'), findsOneWidget);
    });

    testWidgets('sort préparé, plus d\'emplacement : désactivé, raison "plus '
        'd\'emplacement", rien n\'est lancé et le panneau reste ouvert', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 2)],
      );

      expectBlocked(tester, noSlotMessage);

      await tester.tap(castButton(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(castCalls, isEmpty);
      // Le panneau reste ouvert.
      expect(find.text('BOULE DE FEU'), findsOneWidget);
    });

    testWidgets('non préparé ET plus d\'emplacement : une seule ligne, "non '
        'préparé"', (tester) async {
      await pumpPanel(
        tester,
        spell: knownSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 2)],
      );

      expectBlocked(tester, unpreparedMessage);
    });

    testWidgets('sort mineur \'connu\', tous les emplacements épuisés '
        '(classique et pacte) : actif, aucune ligne, lancé sans consommer '
        'd\'emplacement', (tester) async {
      await pumpPanel(
        tester,
        spell: _cantrip,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 2)],
        pactSlot: const CharacterSpellSlot(
          level: 1,
          total: 1,
          used: 1,
          isPact: true,
        ),
      );

      expectCastable(tester);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      expect(castCalls, [_cantrip]);
      expect(castSlots, [null]);
    });

    testWidgets('sort inné avec emplacement : actif, aucune ligne', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: innateSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 1, used: 0)],
      );

      expectCastable(tester);
    });

    // Inversé (D08) : ce cas affichait la raison "plus d'emplacement".
    testWidgets('sort inné sans emplacement : actif, aucune ligne de raison, '
        'lancé sans emplacement', (tester) async {
      await pumpPanel(tester, spell: innateSpell, spellSlots: const []);

      expectCastable(tester);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      // Sort inné à charge limitée : confirmation avant l'appel réel
      // (décision utilisateur du 09/10/2026, voir
      // `cast_innate_spell_confirmation_dialog.dart`).
      expect(find.text('Lancer Ténèbres ?'), findsOneWidget);
      expect(castCalls, isEmpty);
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();
      expect(castCalls, [innateSpell]);
      expect(castSlots, [null]);
    });

    testWidgets('sort inné sans emplacement, confirmation annulée : aucun '
        'appel à onCastSpell (le bouton principal du panneau "Infos" ferme '
        'déjà ce dernier avant la confirmation, à la différence du bouton '
        '"Lancer (sort inné)" du sort à double route, voir ce groupe de '
        'tests)', (tester) async {
      await pumpPanel(tester, spell: innateSpell, spellSlots: const []);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      expect(find.text('Lancer Ténèbres ?'), findsOneWidget);

      await tester.tap(find.widgetWithText(SecondaryButton, 'ANNULER'));
      await tester.pumpAndSettle();

      expect(castCalls, isEmpty);
      expect(castSlots, isEmpty);
      expect(find.text('Lancer Ténèbres ?'), findsNothing);
    });

    testWidgets('sort inné, tous les emplacements épuisés (classique et '
        'pacte) : actif, aucune ligne', (tester) async {
      await pumpPanel(
        tester,
        spell: innateSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 1, used: 1)],
        pactSlot: const CharacterSpellSlot(
          level: 2,
          total: 1,
          used: 1,
          isPact: true,
        ),
      );

      expectCastable(tester);
    });

    testWidgets('sort inné épuisé, avec des emplacements disponibles : '
        'désactivé, raison "déjà utilisé", rien n\'est lancé et le panneau '
        'reste ouvert', (tester) async {
      await pumpPanel(
        tester,
        spell: innateSpentSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
      );

      expectBlocked(tester, innateSpentMessage);
      expect(
        tester.getRect(find.text(innateSpentMessage)).top,
        greaterThan(tester.getRect(castButton()).bottom),
      );

      await tester.tap(castButton(), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(castCalls, isEmpty);
      expect(find.text('TÉNÈBRES'), findsOneWidget);
    });

    testWidgets('sort accordé par une sous-classe avec emplacement : actif, '
        'aucune ligne', (tester) async {
      await pumpPanel(
        tester,
        spell: grantedSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 3, used: 2)],
      );

      expectCastable(tester);
      expect(find.textContaining('Toujours préparé'), findsOneWidget);
    });

    testWidgets('sort accordé par une sous-classe, emplacements épuisés : '
        'raison "plus d\'emplacement" (jamais "non préparé", même si la ligne '
        'stockée vaut \'connu\')', (tester) async {
      await pumpPanel(
        tester,
        spell: grantedSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 3, used: 3)],
      );

      expectBlocked(tester, noSlotMessage);
    });

    // Câblage de `pactSlot` : il compte dans la raison (sinon "plus
    // d'emplacement") et c'est bien lui que "Lancer" consomme.
    testWidgets('magie de pacte : seul un emplacement de pacte disponible '
        '(aucun emplacement classique) : actif, aucune ligne, et "Lancer" '
        'consomme le pacte', (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [],
        pactSlot: const CharacterSpellSlot(
          level: 3,
          total: 2,
          used: 1,
          isPact: true,
        ),
      );

      expectCastable(tester);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      expect(castCalls, [_fireball]);
      expect(castSlots.single!.isPact, isTrue);
    });

    // Mise en page à forte échelle de texte (réglage d'accessibilité) : le
    // pied est fixe, la ligne de raison y est donc plafonnée à l'échelle 2.0
    // pour ne pas réduire la zone défilante à néant.
    const layoutMatrix = <(Size, double)>[
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(320, 568), 2.5),
      (Size(320, 568), 3.0),
      (Size(360, 640), 3.0),
      (Size(390, 844), 3.0),
    ];
    for (final (size, textScale) in layoutMatrix) {
      for (final reason in SpellCastBlockReason.values) {
        final unprepared = reason == SpellCastBlockReason.unprepared;
        testWidgets('écran ${size.width.toInt()}x${size.height.toInt()}, '
            'échelle $textScale, raison ${reason.name} : aucun débordement, '
            'ligne entièrement visible sous le bouton, zone défilante '
            '>= 44 px${unprepared ? ', "Préparer ce sort" atteignable' : ''}', (
          tester,
        ) async {
          useScreen(tester, size, textScale);
          await pumpPanel(
            tester,
            // Une fixture par raison : tout nouveau cas de l'enum doit
            // fournir la sienne (le `switch` est exhaustif).
            spell: switch (reason) {
              SpellCastBlockReason.unprepared => knownSpell,
              SpellCastBlockReason.noSlotAvailable => _fireball,
              SpellCastBlockReason.innateUseSpent => innateSpentSpell,
            },
            spellSlots: const [],
          );

          expect(
            tester.takeException(),
            isNull,
            reason:
                'débordement de mise en page à l\'ouverture du panneau : '
                'message de SpellCastBlockReason.${reason.name} trop long ?',
          );
          expectBlocked(tester, reason.message);
          final line = tester.getRect(find.text(reason.message));
          expect(
            line.left,
            greaterThanOrEqualTo(0),
            reason: 'la ligne de raison dépasse du bord gauche de l\'écran',
          );
          expect(
            line.right,
            lessThanOrEqualTo(size.width),
            reason: 'la ligne de raison dépasse du bord droit de l\'écran',
          );
          expect(
            line.top,
            greaterThanOrEqualTo(tester.getRect(castButton()).bottom),
            reason: 'la ligne de raison chevauche le bouton "Lancer"',
          );
          expect(
            line.bottom,
            lessThanOrEqualTo(size.height),
            reason:
                'le bas de la ligne de raison sort de l\'écran : message de '
                'SpellCastBlockReason.${reason.name} trop long pour le pied ?',
          );
          expect(
            tester.getSize(find.byType(SingleChildScrollView)).height,
            greaterThanOrEqualTo(44),
            reason:
                'zone défilante de moins de 44 px : le pied fixe (bouton + '
                'ligne de raison) prend presque toute la hauteur, message de '
                'SpellCastBlockReason.${reason.name} trop long ?',
          );

          if (unprepared) {
            await tester.ensureVisible(find.text('Préparer ce sort'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Préparer ce sort'));
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason:
                  'débordement de mise en page après le défilement : message '
                  'de SpellCastBlockReason.${reason.name} trop long ?',
            );
            expect(
              preparedToggleCalls,
              [knownSpell],
              reason:
                  '"Préparer ce sort" inatteignable, masqué par le pied fixe : '
                  'message de SpellCastBlockReason.${reason.name} trop long ?',
            );
          }
        });
      }
    }

    testWidgets('la ligne de raison suit l\'échelle de texte jusqu\'à 2.0 puis '
        'ne grandit plus, alors que le libellé du bouton (police display) est '
        'plafonné plus bas, à x1,5 (palier control, décision du 10/11/2026)', (
      tester,
    ) async {
      useScreen(tester, const Size(390, 844), 1);
      await pumpPanel(tester, spell: _fireball, spellSlots: const []);

      Future<(double, double)> heightsAt(double textScale) async {
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        await tester.pumpAndSettle();
        return (
          tester.getSize(find.text(noSlotMessage)).height,
          tester.getSize(find.text('LANCER')).height,
        );
      }

      final (lineAt1, labelAt1) = await heightsAt(1);
      final (lineAt2, labelAt2) = await heightsAt(2);
      final (lineAt3, labelAt3) = await heightsAt(3);

      expect(lineAt2, greaterThan(lineAt1));
      expect(lineAt3, lineAt2);
      // Plafond à 2.0 exactement, pas plus bas : 12 px -> 24 px effectifs à
      // l'échelle système 3.0.
      expect(
        MediaQuery.textScalerOf(tester.element(find.text(noSlotMessage)))
            .scale(12),
        24,
      );
      expect(labelAt2, greaterThanOrEqualTo(labelAt1));
      expect(labelAt3, labelAt2);
      // Valeur exacte : le bouton "LANCER" (PrimaryButton, palier control) est
      // à 11 x 1,5 = 16,5 px effectifs à l'échelle système 3.0.
      final launchParagraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('LANCER'),
          matching: find.byType(RichText),
        ),
      );
      expect(launchParagraph.textScaler.scale(11), closeTo(11 * 1.5, 0.001));
    });

    testWidgets('petit écran 320x568, échelle 2.0, description très longue : '
        'la raison reste dans le pied fixe (visible sans défilement) et la '
        'description défile jusqu\'au bout au-dessus du pied', (tester) async {
      useScreen(tester, const Size(320, 568), 2);
      final spell = CharacterSpellEntry(
        id: 13,
        name: 'Souhait',
        level: 9,
        school: 'Invocation',
        status: SpellStatus.known,
        description:
            '${List.filled(60, 'Texte de description.').join(' ')} FIN.',
      );
      await pumpPanel(tester, spell: spell, spellSlots: const []);
      expect(tester.takeException(), isNull);

      expectBlocked(tester, unpreparedMessage);
      final button = tester.getRect(castButton());
      final line = tester.getRect(find.text(unpreparedMessage));
      final scrollArea = tester.getRect(find.byType(SingleChildScrollView));
      expect(scrollArea.bottom, lessThanOrEqualTo(button.top));
      expect(line.top, greaterThanOrEqualTo(button.bottom));
      expect(line.bottom, lessThanOrEqualTo(568));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -100000),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final description = tester.getRect(find.text(spell.description));
      expect(description.bottom, lessThanOrEqualTo(scrollArea.bottom));
      expect(description.bottom, greaterThan(scrollArea.top));
    });
  });

  // Correction `Flexible` du lien "Préparer ce sort"/"Ne plus préparer" : le
  // libellé agrandi se replie au lieu de faire déborder la ligne, et le lien
  // reste actionnable. Vérifications comportementales seulement (pas de
  // position au pixel), plus la zone tactile minimale du design system (§7).
  group('lien de bascule de préparation sur petit écran', () {
    const knownSpell = CharacterSpellEntry(
      id: 20,
      name: 'Maléfice',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.known,
    );
    const preparedSpell = CharacterSpellEntry(
      id: 21,
      name: 'Bénédiction',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
    );
    const slots = [CharacterSpellSlot(level: 1, total: 2, used: 0)];

    String labelOf(CharacterSpellEntry spell) =>
        spell.status == SpellStatus.known
        ? 'Préparer ce sort'
        : 'Ne plus préparer';

    Finder linkOf(String label) =>
        find.ancestor(of: find.text(label), matching: find.byType(InkWell));

    for (final spell in const [knownSpell, preparedSpell]) {
      testWidgets('320x568, échelle 1.0, "${labelOf(spell)}" : zone tactile '
          '>= 44 px, actionnable sur toute sa largeur (pas seulement sur le '
          'libellé)', (tester) async {
        useScreen(tester, const Size(320, 568), 1);
        await pumpPanel(tester, spell: spell, spellSlots: slots);
        expect(tester.takeException(), isNull);

        final link = tester.getRect(linkOf(labelOf(spell)));
        expect(link.height, greaterThanOrEqualTo(44));

        await tester.tapAt(link.centerRight - const Offset(4, 0));
        await tester.pumpAndSettle();
        expect(preparedToggleCalls, [spell]);
        expect(castCalls, isEmpty);
      });
    }

    for (final textScale in [1.3, 2.0]) {
      for (final spell in const [knownSpell, preparedSpell]) {
        for (final spellSlots in const [slots, <CharacterSpellSlot>[]]) {
          testWidgets('320x568, échelle $textScale, "${labelOf(spell)}", '
              '${spellSlots.isEmpty ? 'sans' : 'avec'} emplacement : aucun '
              'débordement, zone tactile >= 44 px, lien atteignable et '
              'actionnable', (tester) async {
            useScreen(tester, const Size(320, 568), textScale);
            await pumpPanel(tester, spell: spell, spellSlots: spellSlots);
            expect(tester.takeException(), isNull);

            final label = labelOf(spell);
            expect(
              tester.getSize(linkOf(label)).height,
              greaterThanOrEqualTo(44),
            );

            await tester.ensureVisible(find.text(label));
            await tester.pumpAndSettle();
            await tester.tap(find.text(label));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(preparedToggleCalls, [spell]);
            expect(castCalls, isEmpty);
          });
        }
      }
    }
  });

  // Sort d'une classe à sorts connus (Barde, Ensorceleur, Occultiste,
  // Rôdeur) : `requiresPreparation` faux, dérivé à la lecture de la fiche.
  group('sort qui ne se prépare pas (classe à sorts connus)', () {
    const knownSpell = CharacterSpellEntry(
      id: 9,
      name: 'Charme-personne',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.known,
      requiresPreparation: false,
    );
    const storedPrepared = CharacterSpellEntry(
      id: 10,
      name: 'Héroïsme',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
      requiresPreparation: false,
    );

    testWidgets('"connu" avec un emplacement : "Lancer" actif, ni lien '
        '"Préparer ce sort" ni ligne de raison', (tester) async {
      await pumpPanel(
        tester,
        spell: knownSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
      );

      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text('Ne plus préparer'), findsNothing);
      expect(find.text(SpellCastBlockReason.unprepared.message), findsNothing);
      expect(
        find.text(SpellCastBlockReason.noSlotAvailable.message),
        findsNothing,
      );

      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();

      expect(castCalls, [knownSpell]);
      expect(castLevels, [1]);
      expect(preparedToggleCalls, isEmpty);
    });

    testWidgets('"connu" sans emplacement : "Lancer" inactif, raison "plus '
        'd\'emplacement" et jamais "non préparé"', (tester) async {
      await pumpPanel(
        tester,
        spell: knownSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 2)],
      );

      expect(
        tester
            .widget<PrimaryButton>(find.widgetWithText(PrimaryButton, 'LANCER'))
            .onPressed,
        isNull,
      );
      expect(
        find.text(SpellCastBlockReason.noSlotAvailable.message),
        findsOneWidget,
      );
      expect(find.text(SpellCastBlockReason.unprepared.message), findsNothing);
      expect(find.text('Préparer ce sort'), findsNothing);
    });

    testWidgets('déjà "préparé" en base : aucune bascule "Ne plus préparer", '
        '"Lancer" actif', (tester) async {
      await pumpPanel(
        tester,
        spell: storedPrepared,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
      );

      expect(find.text('Ne plus préparer'), findsNothing);
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(
        tester
            .widget<PrimaryButton>(find.widgetWithText(PrimaryButton, 'LANCER'))
            .onPressed,
        isNotNull,
      );
    });
  });

  // Sort inné de niveau >= 1 (D08) : lancé sans emplacement, une fois par
  // repos long. Les règles sont couvertes par
  // `domain/innate_spell_usage_test.dart`/`spell_cast_block_reason_test.dart`
  // ; ce groupe prouve le câblage et l'affichage du panneau.
  group('sort inné de niveau >= 1 (sans emplacement, une fois par repos '
      'long)', () {
    const sentence =
        'Sort inné \u2014 se lance sans emplacement, 1 fois par repos long';

    const innate = CharacterSpellEntry(
      id: 30,
      name: 'Ténèbres',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.innate,
      castingTime: '1 action',
    );
    const innateSpent = CharacterSpellEntry(
      id: 30,
      name: 'Ténèbres',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.innate,
      castingTime: '1 action',
      innateUsesSpent: 1,
    );
    const innateCantrip = CharacterSpellEntry(
      id: 31,
      name: 'Lumières dansantes',
      level: 0,
      school: 'Évocation',
      status: SpellStatus.innate,
    );

    testWidgets('disponible : phrase sous le sous-titre, ligne '
        '"Utilisations" 1 / 1 en tête du bloc technique, couleur par '
        'défaut', (tester) async {
      await pumpPanel(tester, spell: innate, spellSlots: const []);

      final phrase = tester.widget<Text>(find.text(sentence));
      expect(phrase.style!.fontSize, 13);
      expect(phrase.style!.fontWeight, FontWeight.w700);
      expect(phrase.style!.color, AppColors.textSecondary);
      expect(
        tester.getRect(find.text(sentence)).top,
        greaterThan(tester.getRect(find.text('Évocation · Niveau 2')).bottom),
      );

      expect(find.text('Utilisations'), findsOneWidget);
      final value = tester.widget<Text>(find.text('1 / 1 \u00B7 repos long'));
      expect(value.style!.color, AppColors.textPrimary);
      expect(value.style!.fontWeight, FontWeight.w400);
      expect(
        tester.getRect(find.text('Utilisations')).top,
        greaterThan(tester.getRect(find.text(sentence)).bottom),
      );
      expect(
        tester.getRect(find.text('Utilisations')).bottom,
        lessThanOrEqualTo(tester.getRect(find.text("Temps d'incantation")).top),
      );
      // Ni préparation, ni raison.
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text('Ne plus préparer'), findsNothing);
    });

    testWidgets('épuisé : "0 / 1 · repos long" en accentBrick gras, "Lancer" '
        'désactivé avec sa raison', (tester) async {
      await pumpPanel(
        tester,
        spell: innateSpent,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 1, used: 0)],
      );

      expect(find.text(sentence), findsOneWidget);
      final value = tester.widget<Text>(find.text('0 / 1 \u00B7 repos long'));
      expect(value.style!.color, AppColors.accentBrick);
      expect(value.style!.fontWeight, FontWeight.w700);
      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNull);
      expect(
        find.text('Déjà utilisé : disponible après un repos long.'),
        findsOneWidget,
      );
    });

    testWidgets('"Lancer" avec plusieurs emplacements éligibles : aucune '
        'sheet de choix, appel direct sans emplacement, panneau fermé', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: innate,
        spellSlots: const [
          CharacterSpellSlot(level: 2, total: 2, used: 0),
          CharacterSpellSlot(level: 3, total: 1, used: 0),
        ],
        pactSlot: const CharacterSpellSlot(
          level: 3,
          total: 1,
          used: 0,
          isPact: true,
        ),
      );

      await tester.tap(castButton());
      await tester.pumpAndSettle();

      expect(
        find.text("Choisissez le niveau d'emplacement à utiliser."),
        findsNothing,
      );
      expect(find.text('TÉNÈBRES'), findsNothing);
      // Sort inné à charge limitée : confirmation avant l'appel réel
      // (décision utilisateur du 09/10/2026, voir
      // `cast_innate_spell_confirmation_dialog.dart`).
      expect(find.text('Lancer Ténèbres ?'), findsOneWidget);
      expect(castCalls, isEmpty);
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER'));
      await tester.pumpAndSettle();
      expect(castCalls, [innate]);
      expect(castSlots, [null]);
    });

    testWidgets('sort mineur inné : ni phrase, ni ligne "Utilisations", '
        'lancé à volonté', (tester) async {
      await pumpPanel(tester, spell: innateCantrip, spellSlots: const []);

      expect(find.text(sentence), findsNothing);
      expect(find.text('Utilisations'), findsNothing);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      expect(castCalls, [innateCantrip]);
      expect(castSlots, [null]);
    });

    testWidgets('sort ordinaire : ni phrase, ni ligne "Utilisations"', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
      );

      expect(find.text(sentence), findsNothing);
      expect(find.text('Utilisations'), findsNothing);
    });

    testWidgets('320x568, échelle 3.0, disponible : aucun débordement, '
        '"Lancer" actionnable', (tester) async {
      useScreen(tester, const Size(320, 568), 3);
      await pumpPanel(tester, spell: innate, spellSlots: const []);
      expect(tester.takeException(), isNull);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Sort inné à charge limitée : confirmation avant l'appel réel
      // (décision utilisateur du 09/10/2026, voir
      // `cast_innate_spell_confirmation_dialog.dart`). `ensureVisible` :
      // à cette échelle, le bouton de la confirmation défile hors de
      // l'écran (`SingleChildScrollView`, voir sa doc de classe).
      final confirmButton = find.widgetWithText(PrimaryButton, 'LANCER');
      await tester.ensureVisible(confirmButton);
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(castCalls, [innate]);
    });
  });

  // Sort à la fois inné (trait racial) et connu/préparé (classe) : D43 du
  // registre de dette technique (`docs/dette-technique.md`, décision du
  // 09/10/2026) — les deux routes de lancement RAW sont accordées
  // indépendamment, aucune ne doit pouvoir masquer ni consommer l'autre.
  group('sort à double route (D43 : inné ET connu/préparé)', () {
    Finder innateCastButton() =>
        // `SecondaryButton` affiche son libellé en majuscules.
        find.widgetWithText(SecondaryButton, 'LANCER (SORT INNÉ)');

    const dualRoute = CharacterSpellEntry(
      id: 40,
      name: 'Thaumaturgie',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.prepared,
      hasInnateRoute: true,
      castingTime: '1 action',
    );
    const dualRouteUnprepared = CharacterSpellEntry(
      id: 41,
      name: 'Protection contre le mal',
      level: 2,
      school: 'Abjuration',
      status: SpellStatus.known,
      hasInnateRoute: true,
    );
    const dualRouteInnateSpent = CharacterSpellEntry(
      id: 40,
      name: 'Thaumaturgie',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.prepared,
      hasInnateRoute: true,
      innateUsesSpent: 1,
    );

    testWidgets('deux boutons "Lancer" distincts : le principal (route '
        'ordinaire) et "Lancer (sort inné)" (route innée), tous deux '
        'actifs quand les deux routes sont disponibles', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRoute,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
      );

      expect(castButton(), findsOneWidget);
      expect(innateCastButton(), findsOneWidget);
      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNotNull);
      expect(
        tester.widget<SecondaryButton>(innateCastButton()).onPressed,
        isNotNull,
      );
      // Toujours affiché pour un sort à route innée, dual ou pas.
      expect(find.text('Utilisations'), findsOneWidget);
    });

    testWidgets('taper le bouton principal : lance par la route ordinaire '
        '(emplacement consommé), pas via la route innée', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRoute,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
      );

      await tester.tap(castButton());
      await tester.pumpAndSettle();

      expect(castCalls, [dualRoute]);
      expect(castLevels, [2]);
      expect(castSlots.single, isNotNull);
    });

    testWidgets('taper "Lancer (sort inné)" : lance sans emplacement (slot '
        'null), referme le panneau, sans passer par la sheet de choix '
        'd\'emplacement', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRoute,
        spellSlots: const [
          CharacterSpellSlot(level: 2, total: 1, used: 0),
          CharacterSpellSlot(level: 3, total: 1, used: 0),
        ],
      );

      await tester.tap(innateCastButton());
      await tester.pumpAndSettle();

      // Confirmation affichée par-dessus le panneau "Infos" encore ouvert
      // (décision utilisateur du 09/10/2026, voir
      // `cast_innate_spell_confirmation_dialog.dart`) : le panneau reste
      // visible derrière, d'où la recherche du bouton "Lancer" scopée au
      // `Dialog` plutôt qu'à son libellé seul (ambigu avec le bouton
      // principal du panneau, encore affiché derrière).
      expect(find.text('Lancer Thaumaturgie ?'), findsOneWidget);
      expect(castCalls, isEmpty);
      await tester.tap(_confirmDialogCastButton(tester, 'Thaumaturgie'));
      await tester.pumpAndSettle();

      expect(castCalls, [dualRoute]);
      expect(castLevels, [null]);
      expect(castSlots, [null]);
      expect(
        find.text("Choisissez le niveau d'emplacement à utiliser."),
        findsNothing,
      );
      // Le panneau est refermé.
      expect(find.text('THAUMATURGIE'), findsNothing);
    });

    testWidgets('taper "Lancer (sort inné)", confirmation annulée : aucun '
        'appel à onCastSpell, le panneau "Infos" et son bouton principal '
        'restent intacts', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRoute,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
      );

      await tester.tap(innateCastButton());
      await tester.pumpAndSettle();
      expect(find.text('Lancer Thaumaturgie ?'), findsOneWidget);

      final dialog = find.ancestor(
        of: find.text('Lancer Thaumaturgie ?'),
        matching: find.byType(Dialog),
      );
      await tester.tap(
        find.descendant(
          of: dialog,
          matching: find.widgetWithText(SecondaryButton, 'ANNULER'),
        ),
      );
      await tester.pumpAndSettle();

      expect(castCalls, isEmpty);
      // Le panneau "Infos" reste ouvert, les deux boutons toujours actifs.
      expect(find.text('THAUMATURGIE'), findsOneWidget);
      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNotNull);
      expect(
        tester.widget<SecondaryButton>(innateCastButton()).onPressed,
        isNotNull,
      );
    });

    testWidgets('route ordinaire bloquée (plus d\'emplacement) : bouton '
        'principal désactivé avec sa raison, bouton inné resté actif, '
        'indépendamment', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRoute,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 2)],
      );

      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNull);
      expect(
        find.text(SpellCastBlockReason.noSlotAvailable.message),
        findsOneWidget,
      );
      expect(
        tester.widget<SecondaryButton>(innateCastButton()).onPressed,
        isNotNull,
      );

      await tester.tap(innateCastButton());
      await tester.pumpAndSettle();
      // Confirmation affichée par-dessus le panneau "Infos" encore ouvert
      // (voir le test "taper 'Lancer (sort inné)'" ci-dessus).
      expect(castCalls, isEmpty);
      await tester.tap(_confirmDialogCastButton(tester, 'Thaumaturgie'));
      await tester.pumpAndSettle();
      expect(castCalls, [dualRoute]);
      expect(castLevels, [null]);
    });

    testWidgets('route ordinaire "connu" non préparé : bouton principal '
        'désactivé, raison "non préparé", lien "Préparer ce sort" '
        'présent, bouton inné resté actif', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRouteUnprepared,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
      );

      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNull);
      expect(
        find.text(SpellCastBlockReason.unprepared.message),
        findsOneWidget,
      );
      expect(find.text('Préparer ce sort'), findsOneWidget);
      expect(
        tester.widget<SecondaryButton>(innateCastButton()).onPressed,
        isNotNull,
      );
    });

    for (final slots in [
      const <CharacterSpellSlot>[],
      const [CharacterSpellSlot(level: 1, total: 2, used: 2)],
    ]) {
      testWidgets('sort du Legs fiélon 2024 connu, non préparé, emplacements '
          '${slots.isEmpty ? 'absents' : 'épuisés'} : raison "plus '
          'd\'emplacement", seul DD racial, lancer gratuit actif (ticket '
          'Nexus #403)', (tester) async {
        const legacy = CharacterSpellEntry(
          id: 43,
          name: 'Rayon empoisonné',
          level: 1,
          school: 'Nécromancie',
          status: SpellStatus.known,
          hasInnateRoute: true,
          sourceClassIds: {11},
          racialInnate: RacialInnateSpellTraits(
            castableWithSlot: true,
            fromLineage: true,
            abilityRule: 'int|wis|cha',
            spellcasting: InnateSpellcasting(
              abilityKey: 'cha',
              attackBonus: 5,
              saveDc: 13,
            ),
          ),
        );
        await pumpPanel(
          tester,
          spell: legacy,
          spellSlots: slots,
          spellcastingStatsByClass: const [
            SpellcastingStats(
              classId: 11,
              className: 'Magicien',
              abilityKey: 'int',
              attackBonus: 7,
              saveDc: 15,
            ),
          ],
        );

        expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNull);
        expect(
          find.text(SpellCastBlockReason.noSlotAvailable.message),
          findsOneWidget,
        );
        expect(
          find.text(SpellCastBlockReason.unprepared.message),
          findsNothing,
        );
        expect(find.text('Charisme · DD 13'), findsOneWidget);
        expect(find.textContaining('Intelligence · DD'), findsNothing);

        await tester.tap(innateCastButton());
        await tester.pumpAndSettle();
        await tester.tap(_confirmDialogCastButton(tester, legacy.name));
        await tester.pumpAndSettle();
        expect(castCalls, [legacy]);
        expect(castLevels, [null]);
      });
    }

    // Annoté comme sur la fiche : l'édition 2014 retire `castableWithSlot`,
    // le legs ne tient donc plus le sort préparé.
    testWidgets('Tieffelin 2014 portant le legs 2024, sort connu non préparé, '
        'emplacements disponibles : "Lancer" bloqué "non préparé", lancer '
        'gratuit actif, DD de classe et DD racial (ticket Nexus #403)', (
      tester,
    ) async {
      final legacy = RacialInnateSpellAnnotator.annotate(
        const [
          CharacterSpellEntry(
            id: 44,
            name: 'Rayon empoisonné',
            level: 1,
            school: 'Nécromancie',
            status: SpellStatus.known,
            hasInnateRoute: true,
            sourceClassIds: {11},
          ),
        ],
        traitsBySpellId: const {
          44: RacialInnateSpellTraits(
            castableWithSlot: true,
            fromLineage: true,
            abilityRule: 'int|wis|cha',
          ),
        },
        storedAbility: null,
        edition: '2014',
        abilityScores: const {'int': 20, 'cha': 16},
        proficiencyBonus: 2,
      ).single;
      expect(legacy.racialInnate!.castableWithSlot, isFalse);

      await pumpPanel(
        tester,
        spell: legacy,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        spellcastingStatsByClass: const [
          SpellcastingStats(
            classId: 11,
            className: 'Magicien',
            abilityKey: 'int',
            attackBonus: 7,
            saveDc: 15,
          ),
        ],
      );

      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNull);
      expect(
        find.text(SpellCastBlockReason.unprepared.message),
        findsOneWidget,
      );
      expect(
        tester.widget<SecondaryButton>(innateCastButton()).onPressed,
        isNotNull,
      );
      expect(find.text('Intelligence · DD 15 (Magicien)'), findsOneWidget);
      expect(find.text('Charisme · DD 13 (sort inné)'), findsOneWidget);
    });

    testWidgets('route innée épuisée : bouton inné désactivé avec sa '
        'raison, bouton principal resté actif, indépendamment', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRouteInnateSpent,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
      );

      expect(
        tester.widget<SecondaryButton>(innateCastButton()).onPressed,
        isNull,
      );
      expect(
        find.text(SpellCastBlockReason.innateUseSpent.message),
        findsOneWidget,
      );
      expect(tester.widget<PrimaryButton>(castButton()).onPressed, isNotNull);

      await tester.tap(castButton());
      await tester.pumpAndSettle();
      expect(castCalls, [dualRouteInnateSpent]);
      expect(castLevels, [2]);
    });

    testWidgets('sort SEULEMENT inné (pas de double route) : aucun second '
        'bouton, un seul "Lancer" fait déjà le lancer sans emplacement', (
      tester,
    ) async {
      const soleInnate = CharacterSpellEntry(
        id: 42,
        name: 'Ténèbres',
        level: 2,
        school: 'Évocation',
        status: SpellStatus.innate,
      );
      await pumpPanel(
        tester,
        spell: soleInnate,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 1, used: 0)],
      );

      expect(innateCastButton(), findsNothing);
      expect(castButton(), findsOneWidget);
    });

    testWidgets('sort ordinaire seul (pas de route innée) : aucun second '
        'bouton', (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
      );

      expect(innateCastButton(), findsNothing);
    });
  });

  // [readOnly] : vue en lecture seule d'un personnage (fiche d'un autre
  // membre du groupe/lien de partage public, voir
  // `shared_character_view_screen.dart`) — même principe que
  // `item_info_panel_test.dart`'s `readOnly` : tout élément d'action est
  // entièrement retiré du panneau, pas seulement désactivé/grisé.
  group('readOnly', () {
    const preparedSpell = CharacterSpellEntry(
      id: 50,
      name: 'Bénédiction',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
      castingTime: '1 action',
    );
    const unpreparedSpell = CharacterSpellEntry(
      id: 51,
      name: 'Maléfice',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.known,
    );
    const dualRouteSpell = CharacterSpellEntry(
      id: 52,
      name: 'Thaumaturgie',
      level: 2,
      school: 'Évocation',
      status: SpellStatus.prepared,
      hasInnateRoute: true,
      castingTime: '1 action',
    );

    testWidgets('détail technique et description toujours affichés', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
        readOnly: true,
      );

      expect(find.text('BOULE DE FEU'), findsOneWidget);
      expect(find.text("Temps d'incantation"), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('Une sphère de feu explose.'), findsOneWidget);
    });

    testWidgets('aucun bouton "Lancer" ni ligne de raison de blocage, même '
        'pour un sort par ailleurs lançable', (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
        readOnly: true,
      );

      expect(find.widgetWithText(PrimaryButton, 'LANCER'), findsNothing);
    });

    testWidgets('aucun bouton "Lancer" ni ligne de raison pour un sort '
        'normalement bloqué (non préparé)', (tester) async {
      await pumpPanel(
        tester,
        spell: unpreparedSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        readOnly: true,
      );

      expect(find.widgetWithText(PrimaryButton, 'LANCER'), findsNothing);
      expect(find.text(SpellCastBlockReason.unprepared.message), findsNothing);
    });

    testWidgets('aucun lien "Ne plus préparer" pour un sort par ailleurs '
        'bascule-able', (tester) async {
      await pumpPanel(
        tester,
        spell: preparedSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        readOnly: true,
      );

      expect(find.text('Ne plus préparer'), findsNothing);
      expect(find.text('Préparer ce sort'), findsNothing);
    });

    testWidgets('aucun lien "Préparer ce sort" pour un sort non préparé', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: unpreparedSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        readOnly: true,
      );

      expect(find.text('Préparer ce sort'), findsNothing);
    });

    testWidgets('sort à double route (D43) : ni bouton "Lancer" principal '
        'ni bouton "Lancer (sort inné)"', (tester) async {
      await pumpPanel(
        tester,
        spell: dualRouteSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        readOnly: true,
      );

      expect(find.widgetWithText(PrimaryButton, 'LANCER'), findsNothing);
      expect(
        find.widgetWithText(SecondaryButton, 'LANCER (SORT INNÉ)'),
        findsNothing,
      );
      // La ligne "Utilisations" reste affichée : purement informative.
      expect(find.text('Utilisations'), findsOneWidget);
    });
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement. Le nom et
    // la description du sort (contenu D&D, `spell.name`/`spell.description`)
    // restent en français, hors périmètre de ce lot.
    testWidgets('détail technique, boutons et liens en anglais', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
        locale: const Locale('en'),
      );

      expect(find.text('Casting time'), findsOneWidget);
      expect(find.text('Range'), findsOneWidget);
      expect(find.text('Components'), findsOneWidget);
      expect(find.text('Duration'), findsOneWidget);
      expect(find.text('Concentration'), findsOneWidget);
      expect(find.text('No'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.widgetWithText(PrimaryButton, 'CAST'), findsOneWidget);
    });

    testWidgets('lien de préparation en anglais', (tester) async {
      await pumpPanel(
        tester,
        spell: const CharacterSpellEntry(
          id: 10,
          name: 'Bouclier',
          level: 1,
          school: 'Abjuration',
          status: SpellStatus.known,
          requiresPreparation: true,
        ),
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        locale: const Locale('en'),
      );

      expect(find.text('Prepare this spell'), findsOneWidget);

      await tester.tap(find.text('Prepare this spell'));
      await tester.pumpAndSettle();

      expect(preparedToggleCalls, hasLength(1));
    });

    testWidgets('sort inné à double route : note et second bouton en '
        'anglais', (tester) async {
      const dualRouteSpell = CharacterSpellEntry(
        id: 52,
        name: 'Thaumaturgie',
        level: 2,
        school: 'Évocation',
        status: SpellStatus.prepared,
        hasInnateRoute: true,
        castingTime: '1 action',
      );
      await pumpPanel(
        tester,
        spell: dualRouteSpell,
        spellSlots: const [CharacterSpellSlot(level: 2, total: 2, used: 0)],
        locale: const Locale('en'),
      );

      expect(
        find.textContaining(
          'Innate spell — cast without a slot, 1 time(s) '
          'per long rest',
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(SecondaryButton, 'CAST (INNATE SPELL)'),
        findsOneWidget,
      );
    });

    // Gap comblé par `qa-testeur` : la sheet de choix de niveau
    // d'emplacement (`spell_action_sheet.dart`, ouverte par `castSpellFlow`
    // quand plusieurs niveaux sont éligibles) n'avait jusqu'ici aucun test
    // en anglais — même fixture que le test équivalent en français
    // ("plusieurs niveaux éligibles : 'Lancer' ouvre une sheet de choix...")
    // plus haut dans ce fichier.
    testWidgets('sheet de choix de niveau d\'emplacement : titre, sous-titre, '
        'libellés de niveau et bouton "CAST" en anglais', (tester) async {
      await pumpPanel(
        tester,
        spell: _fireball,
        spellSlots: const [
          CharacterSpellSlot(level: 3, total: 2, used: 2), // épuisé
          CharacterSpellSlot(level: 4, total: 1, used: 0),
        ],
        locale: const Locale('en'),
      );

      await tester.tap(find.widgetWithText(PrimaryButton, 'CAST'));
      await tester.pumpAndSettle();

      expect(find.text('Cast Boule de feu'), findsOneWidget);
      expect(find.text('Choose the slot level to use.'), findsOneWidget);
      expect(find.text('Level 3'), findsOneWidget);
      expect(find.text('Level 4'), findsOneWidget);
      expect(find.text('Spent'), findsOneWidget);
      expect(find.widgetWithText(SecondaryButton, 'CANCEL'), findsOneWidget);

      // Confirme avec la présélection par défaut (niveau 4, seul
      // disponible) : le bouton "Cast" de la sheet elle-même, en anglais.
      await tester.tap(find.widgetWithText(PrimaryButton, 'CAST'));
      await tester.pumpAndSettle();

      expect(castCalls, [_fireball]);
      expect(castLevels, [4]);
    });

    // Gap comblé par `qa-testeur` : le dialogue de confirmation avant un
    // lancer de sort inné à charge limitée
    // (`cast_innate_spell_confirmation_dialog.dart`) n'avait jusqu'ici aucun
    // test en anglais — même fixture que le test français "sort inné sans
    // emplacement : actif, aucune ligne de raison, lancé sans emplacement".
    testWidgets(
      'confirmation de lancer d\'un sort inné à charge limitée : titre, '
      'message et boutons en anglais',
      (tester) async {
        const innateSpell = CharacterSpellEntry(
          id: 11,
          name: 'Ténèbres',
          level: 2,
          school: 'Évocation',
          status: SpellStatus.innate,
        );
        await pumpPanel(
          tester,
          spell: innateSpell,
          spellSlots: const [],
          locale: const Locale('en'),
        );

        await tester.tap(find.widgetWithText(PrimaryButton, 'CAST'));
        await tester.pumpAndSettle();

        expect(find.text('Cast Ténèbres?'), findsOneWidget);
        expect(
          find.text(
            'This uses up one use of this innate spell, recovered only on '
            'your next long rest.',
          ),
          findsOneWidget,
        );
        expect(find.widgetWithText(SecondaryButton, 'CANCEL'), findsOneWidget);
        expect(castCalls, isEmpty);

        // Sort SEULEMENT inné (pas de double route) : le panneau "Infos"
        // s'est déjà refermé avant l'ouverture de cette confirmation (voir
        // le test français équivalent), donc son bouton "CAST" scopé au
        // `Dialog` n'est pas nécessaire : un seul candidat.
        await tester.tap(find.widgetWithText(PrimaryButton, 'CAST'));
        await tester.pumpAndSettle();

        expect(castCalls, [innateSpell]);
        expect(castSlots, [null]);
      },
    );
  });

  // Déclencheur des sorts de réaction (ticket Project #7, spec actée dans
  // docs/spec-declencheur-reaction.md) : ligne conditionnelle "Déclencheur",
  // juste après "Temps d'incantation" et avant "Portée" — même traitement
  // que la ligne "Rituel" (absente plutôt que "Non renseigné").
  group('déclencheur d\'un sort de réaction (reactionTrigger)', () {
    const shieldTrigger =
        'que vous prenez quand vous êtes touché par une attaque ou visé '
        'par le sort Trait de feu';

    const reactionSpell = CharacterSpellEntry(
      id: 50,
      name: 'Bouclier',
      level: 1,
      school: 'Abjuration',
      status: SpellStatus.prepared,
      castingTime: '1 réaction',
      range: 'Personnelle',
      reactionTrigger: shieldTrigger,
    );

    const noTriggerSpell = CharacterSpellEntry(
      id: 51,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.prepared,
      castingTime: '1 action',
      range: '36 mètres',
    );

    const emptyTriggerSpell = CharacterSpellEntry(
      id: 52,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.prepared,
      castingTime: '1 action',
      range: '36 mètres',
      reactionTrigger: '',
    );

    testWidgets(
      'reactionTrigger renseigné : ligne "Déclencheur" affichée avec sa '
      'valeur, entre "Temps d\'incantation" et "Portée"',
      (tester) async {
        await pumpPanel(
          tester,
          spell: reactionSpell,
          spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        );

        expect(find.text('Déclencheur'), findsOneWidget);
        expect(find.text(shieldTrigger), findsOneWidget);

        final castingTimeTop = tester
            .getRect(find.text("Temps d'incantation"))
            .top;
        final triggerTop = tester.getRect(find.text('Déclencheur')).top;
        final rangeTop = tester.getRect(find.text('Portée')).top;
        expect(
          triggerTop,
          greaterThan(castingTimeTop),
          reason: '"Déclencheur" doit suivre "Temps d\'incantation"',
        );
        expect(
          triggerTop,
          lessThan(rangeTop),
          reason: '"Déclencheur" doit précéder "Portée"',
        );
      },
    );

    testWidgets(
      'reactionTrigger null : aucune ligne "Déclencheur", jamais de texte '
      '"Non renseigné"',
      (tester) async {
        await pumpPanel(
          tester,
          spell: noTriggerSpell,
          spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        );

        expect(find.text('Déclencheur'), findsNothing);
        expect(find.textContaining('Non renseigné'), findsNothing);
        // Les lignes voisines restent bien présentes (non-régression).
        expect(find.text("Temps d'incantation"), findsOneWidget);
        expect(find.text('Portée'), findsOneWidget);
      },
    );

    testWidgets(
      'reactionTrigger vide (chaîne vide) : traité comme absent, aucune '
      'ligne "Déclencheur"',
      (tester) async {
        await pumpPanel(
          tester,
          spell: emptyTriggerSpell,
          spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        );

        expect(find.text('Déclencheur'), findsNothing);
      },
    );

    testWidgets('locale anglaise : libellé "Trigger"', (tester) async {
      await pumpPanel(
        tester,
        spell: reactionSpell,
        spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        locale: const Locale('en'),
      );

      expect(find.text('Trigger'), findsOneWidget);
      expect(find.text(shieldTrigger), findsOneWidget);
    });

    testWidgets('coexiste avec la ligne "Rituel" sans se mélanger (deux lignes '
        'distinctes, chacune sa propre valeur)', (tester) async {
      const ritualAndTrigger = CharacterSpellEntry(
        id: 53,
        name: 'Contresort',
        level: 3,
        school: 'Abjuration',
        status: SpellStatus.prepared,
        castingTime: '1 réaction',
        range: '18 mètres',
        reactionTrigger:
            'que vous prenez quand vous voyez une créature en train de '
            'lancer un sort',
        ritual: true,
      );
      await pumpPanel(
        tester,
        spell: ritualAndTrigger,
        spellSlots: const [CharacterSpellSlot(level: 3, total: 2, used: 0)],
      );

      expect(find.text('Déclencheur'), findsOneWidget);
      expect(find.text('Rituel'), findsOneWidget);
      expect(
        find.text(
          'que vous prenez quand vous voyez une créature en train de '
          'lancer un sort',
        ),
        findsOneWidget,
      );
    });
  });
}
