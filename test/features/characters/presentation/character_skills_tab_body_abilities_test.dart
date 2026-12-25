// Tests de widget du segment "Aptitudes" de l'onglet Apt. de la fiche
// personnage (classe/race/dons/invocations) — ticket Project #7 #371,
// "Fiche V3", scission de l'onglet Apt. en segments "Compétences"/
// "Aptitudes". Voir `character_skills_tab_body_test.dart` pour le segment
// "Compétences" (sélectionné par défaut) et le mécanisme du
// `SegmentedToggle` lui-même.
//
// Chaque test ci-dessous tape d'abord "APTITUDES" (le `SegmentedToggle`
// bascule le contenu, voir `_pump`) avant d'asserter sur ce segment.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_feat_summary.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/presentation/widgets/character_skills_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';

CharacterDetail _detail({
  List<CharacterClassFeature> classFeatures = const [],
  List<CharacterRacialTrait> racialTraits = const [],
  List<CharacterFeatSummary> feats = const [],
  List<String> raceSkillChoiceNames = const [],
  List<String> raceToolChoiceNames = const [],
  List<String> knownInvocationNames = const [],
  int? raceId,
  int? lineageId,
  List<CharacterSpellEntry> spells = const [],
  // Niveau total 10 par défaut (plutôt que la liste vide d'origine, qui
  // donnait `totalLevel == 0`, un cas impossible en pratique — un
  // personnage réel a toujours au moins une classe de niveau >= 1) : assez
  // haut pour ne filtrer aucun des sorts raciaux innés câblés en dur
  // (`RacialSpellBadgeCatalog`, palier le plus tardif = niveau 5) sans
  // changer le comportement des tests existants qui ne portent pas sur ce
  // filtrage (voir `racial_spell_badge_resolver_test.dart`/
  // `character_racial_traits_card_test.dart` pour les tests dédiés au
  // filtrage par niveau, ticket #371).
  List<CharacterDetailClassRow> classes = const [
    CharacterDetailClassRow(
      classId: 1,
      className: 'Classe',
      level: 10,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 8,
    ),
  ],
}) {
  return CharacterDetail(
    id: '1',
    name: 'Test',
    classes: classes,
    currentHp: 10,
    maxHp: 10,
    temporaryHp: 0,
    abilityScores: const {'dex': 16, 'int': 10},
    classFeatures: classFeatures,
    racialTraits: racialTraits,
    feats: feats,
    raceSkillChoiceNames: raceSkillChoiceNames,
    raceToolChoiceNames: raceToolChoiceNames,
    knownInvocationNames: knownInvocationNames,
    raceId: raceId,
    lineageId: lineageId,
    spells: spells,
  );
}

Future<void> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  void Function(CharacterClassFeature)? onUseFeature,
  void Function(CharacterFeatSummary)? onUseFeat,
  bool actionsDisabled = false,
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: CharacterSkillsTabBody(
          detail: detail,
          onUseFeature: onUseFeature ?? (_) {},
          onUseFeat: onUseFeat ?? (_) {},
          actionsDisabled: actionsDisabled,
        ),
      ),
    ),
  );
  await tester.tap(
    locale == const Locale('en')
        ? find.text('ABILITIES')
        : find.text('APTITUDES'),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('affiche une aptitude à usage limité avec ses pastilles de '
      'charges (matrice d\'états, ticket Project #7 #371 — plus de '
      'compteur textuel sur la carte, voir `class_feature_info_panel_test.dart`'
      ' pour le panneau "Infos")', (tester) async {
    await _pump(
      tester,
      _detail(
        classFeatures: const [
          CharacterClassFeature(
            id: 1,
            name: 'Conduit divin',
            level: 2,
            usesMax: 1,
            usesRemaining: 0,
            restType: 'repos_court',
          ),
        ],
      ),
    );

    expect(find.text('APTITUDES DE CLASSE'), findsOneWidget);
    expect(find.text('Conduit divin'), findsOneWidget);
    expect(find.text('Épuisée'), findsOneWidget);
  });

  testWidgets('affiche plusieurs aptitudes de classe (classes mélangées) dans '
      'l\'ordre reçu, sans les retrier ni les regrouper par classe — l\'ordre '
      'déterministe repose sur `.order(\'level\')` côté requête '
      '(SupabaseCharacterRepository._buildCharacterDetailPayload/'
      '_mapCharacterDetailPayload), ce widget ne fait '
      'que refléter la liste telle que reçue', (tester) async {
    await _pump(
      tester,
      _detail(
        classFeatures: const [
          CharacterClassFeature(id: 1, name: 'Aptitude A (niv. 1)', level: 1),
          CharacterClassFeature(id: 2, name: 'Aptitude B (niv. 1)', level: 1),
          CharacterClassFeature(id: 3, name: 'Aptitude C (niv. 2)', level: 2),
        ],
      ),
    );

    final dyA = tester.getTopLeft(find.text('Aptitude A (niv. 1)')).dy;
    final dyB = tester.getTopLeft(find.text('Aptitude B (niv. 1)')).dy;
    final dyC = tester.getTopLeft(find.text('Aptitude C (niv. 2)')).dy;

    expect(dyA, lessThan(dyB));
    expect(dyB, lessThan(dyC));
  });

  testWidgets('affiche une aptitude passive sans sort inné : badge "Niv. '
      '{N}", plus de texte "Passive" littéral (matrice d\'états, ticket '
      'Project #7 #371)', (tester) async {
    await _pump(
      tester,
      _detail(
        classFeatures: const [
          CharacterClassFeature(id: 2, name: 'Défense sans armure', level: 1),
        ],
      ),
    );

    expect(find.text('Défense sans armure'), findsOneWidget);
    expect(find.text('Niv. 1'), findsOneWidget);
    expect(find.text('Passive'), findsNothing);
  });

  testWidgets('affiche une aptitude passive avec sort inné : badge violet '
      '"Sort : {nom}" (matrice d\'états, ticket Project #7 #371)', (
    tester,
  ) async {
    await _pump(
      tester,
      _detail(
        classFeatures: const [
          CharacterClassFeature(
            id: 2,
            name: 'Mille formes',
            level: 10,
            innateSpellName: 'Déguisement du basilic',
          ),
        ],
      ),
    );

    expect(find.text('Sort : Déguisement du basilic'), findsOneWidget);
  });

  testWidgets(
    'une aptitude passive est cliquable et ouvre son panneau de description, '
    'sans bouton "Utiliser"',
    (tester) async {
      await _pump(
        tester,
        _detail(
          classFeatures: const [
            CharacterClassFeature(
              id: 2,
              name: 'Défense sans armure',
              level: 1,
              description: 'Sans armure, CA = 10 + Dex + Con.',
            ),
          ],
        ),
      );

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);

      await tester.tap(find.text('Défense sans armure'));
      await tester.pumpAndSettle();

      expect(find.text('DÉFENSE SANS ARMURE'), findsOneWidget);
      expect(find.text('Sans armure, CA = 10 + Dex + Con.'), findsOneWidget);
      expect(find.text('UTILISER'), findsNothing);
    },
  );

  testWidgets(
    'une aptitude à usage limité est cliquable (chevron affiché) et ouvre '
    'directement son panneau de description',
    (tester) async {
      await _pump(
        tester,
        _detail(
          classFeatures: const [
            CharacterClassFeature(
              id: 1,
              name: 'Conduit divin',
              level: 2,
              usesMax: 1,
              usesRemaining: 0,
              restType: 'repos_court',
            ),
          ],
        ),
      );

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);

      await tester.tap(find.text('Conduit divin'));
      await tester.pumpAndSettle();

      expect(find.text('CONDUIT DIVIN'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('UTILISER'), findsOneWidget);
    },
  );

  testWidgets(
    'actionsDisabled laisse lire la description mais désactive "Utiliser" '
    '(repos en vol)',
    (tester) async {
      var used = false;
      await _pump(
        tester,
        _detail(
          classFeatures: const [
            CharacterClassFeature(
              id: 1,
              name: 'Conduit divin',
              level: 2,
              usesMax: 1,
              usesRemaining: 1,
              restType: 'repos_court',
            ),
          ],
        ),
        onUseFeature: (_) => used = true,
        actionsDisabled: true,
      );

      await tester.tap(find.text('Conduit divin'));
      await tester.pumpAndSettle();
      expect(find.text('CONDUIT DIVIN'), findsOneWidget);

      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();

      expect(used, isFalse);
    },
  );

  testWidgets(
    'les cartes aptitudes de classe/traits raciaux/choix de race/dons/'
    'invocations n\'apparaissent pas quand vides, sur le segment '
    '"Aptitudes"',
    (tester) async {
      await _pump(tester, _detail());

      expect(find.text('APTITUDES DE CLASSE'), findsNothing);
      expect(find.text('CHOIX DE CLASSE'), findsNothing);
      expect(find.text('TRAITS RACIAUX'), findsNothing);
      expect(find.text('CHOIX DE RACE'), findsNothing);
      expect(find.text('DONS'), findsNothing);
      expect(find.text('INVOCATIONS CONNUES'), findsNothing);
    },
  );

  testWidgets(
    'la carte "TRAITS RACIAUX" affiche les traits raciaux quand non vide '
    '(audit chef de projet : traits raciaux absents de cet onglet)',
    (tester) async {
      await _pump(
        tester,
        _detail(
          racialTraits: const [
            CharacterRacialTrait(
              name: 'Vision dans le noir',
              description: '12 mètres.',
            ),
          ],
        ),
      );

      expect(find.text('TRAITS RACIAUX'), findsOneWidget);
      expect(find.text('Vision dans le noir'), findsOneWidget);
    },
  );

  testWidgets(
    'la carte "DONS" affiche les dons possédés quand non vide (audit chef '
    'de projet : dons choisis absents de cet onglet)',
    (tester) async {
      await _pump(
        tester,
        _detail(
          feats: const [
            CharacterFeatSummary(name: 'Robuste', description: '+2 PV.'),
          ],
        ),
      );

      expect(find.text('DONS'), findsOneWidget);
      expect(find.text('Robuste'), findsOneWidget);
    },
  );

  testWidgets(
    'ticket Project #7 #372 : un don à usage limité par repos affiche ses '
    'pastilles de charges, "Utiliser" dans le panneau "Infos" appelle '
    'onUseFeat',
    (tester) async {
      CharacterFeatSummary? used;
      await _pump(
        tester,
        _detail(
          feats: const [
            CharacterFeatSummary(
              id: 9,
              name: 'Chanceux',
              description: 'Vous avez des points de chance.',
              usesMax: 3,
              usesRemaining: 1,
            ),
          ],
        ),
        onUseFeat: (feat) => used = feat,
      );

      expect(find.text('DONS'), findsOneWidget);
      expect(find.text('Épuisée'), findsNothing);

      await tester.tap(find.text('Chanceux'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();

      expect(used?.id, 9);
    },
  );

  testWidgets(
    'ticket Project #7 #372 : un don épuisé affiche le badge "Épuisée", le '
    'bouton "Utiliser" est désactivé (même principe que les aptitudes de '
    'classe : affiché mais inerte, jamais masqué)',
    (tester) async {
      CharacterFeatSummary? used;
      await _pump(
        tester,
        _detail(
          feats: const [
            CharacterFeatSummary(
              id: 9,
              name: 'Chanceux',
              description: 'Vous avez des points de chance.',
              usesMax: 3,
              usesRemaining: 0,
            ),
          ],
        ),
        onUseFeat: (feat) => used = feat,
      );

      expect(find.text('Épuisée'), findsOneWidget);

      await tester.tap(find.text('Chanceux'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UTILISER'));
      await tester.pumpAndSettle();

      expect(used, isNull, reason: 'bouton désactivé : aucun appel déclenché');
    },
  );

  testWidgets(
    'un don passif (sans usage limité) n\'affiche ni pastille ni badge '
    '"Épuisée" — comportement historique inchangé',
    (tester) async {
      await _pump(
        tester,
        _detail(
          feats: const [
            CharacterFeatSummary(name: 'Robuste', description: '+2 PV.'),
          ],
        ),
      );

      expect(find.text('Épuisée'), findsNothing);
      expect(find.text('Passive'), findsNothing);
    },
  );

  testWidgets(
    'les cartes s\'affichent dans l\'ordre APTITUDES DE CLASSE -> TRAITS '
    'RACIAUX -> CHOIX DE RACE -> DONS -> INVOCATIONS CONNUES',
    (tester) async {
      // Viewport agrandi (même technique que
      // `character_inventory_tab_body_test.dart`) : avec les 5 cartes de ce
      // test simultanément non vides, le contenu dépasse la hauteur de test
      // par défaut.
      final originalSize = tester.view.physicalSize;
      final originalRatio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.physicalSize = originalSize;
        tester.view.devicePixelRatio = originalRatio;
      });

      await _pump(
        tester,
        _detail(
          classFeatures: const [
            CharacterClassFeature(id: 1, name: 'Deuxième souffle', level: 1),
          ],
          racialTraits: const [
            CharacterRacialTrait(
              name: 'Vision dans le noir',
              description: '12 mètres.',
            ),
          ],
          raceSkillChoiceNames: const ['Persuasion'],
          feats: const [
            CharacterFeatSummary(name: 'Robuste', description: '+2 PV.'),
          ],
          knownInvocationNames: const ['Vue démoniaque'],
        ),
      );

      final classFeaturesY = tester
          .getTopLeft(find.text('APTITUDES DE CLASSE'))
          .dy;
      final racialTraitsY = tester.getTopLeft(find.text('TRAITS RACIAUX')).dy;
      final raceChoicesY = tester.getTopLeft(find.text('CHOIX DE RACE')).dy;
      final featsY = tester.getTopLeft(find.text('DONS')).dy;
      final invocationsY = tester
          .getTopLeft(find.text('INVOCATIONS CONNUES'))
          .dy;

      expect(classFeaturesY, lessThan(racialTraitsY));
      expect(racialTraitsY, lessThan(raceChoicesY));
      expect(raceChoicesY, lessThan(featsY));
      expect(featsY, lessThan(invocationsY));
    },
  );

  testWidgets(
    'la carte "CHOIX DE RACE" affiche compétence(s)/outil(s) de race quand '
    'non vides (ex. Changelin/Nain)',
    (tester) async {
      await _pump(
        tester,
        _detail(
          raceSkillChoiceNames: const ['Persuasion', 'Tromperie'],
          raceToolChoiceNames: const ['Outils de forgeron'],
        ),
      );

      expect(find.text('CHOIX DE RACE'), findsOneWidget);
      expect(find.text('Persuasion'), findsOneWidget);
      expect(find.text('Tromperie'), findsOneWidget);
      expect(find.text('Outils de forgeron'), findsOneWidget);
    },
  );

  testWidgets(
    'la carte "INVOCATIONS CONNUES" affiche les noms quand non vide — même '
    'gap de lecture (occultiste)',
    (tester) async {
      await _pump(
        tester,
        _detail(
          knownInvocationNames: const ['Vue démoniaque', 'Décharge agonisante'],
        ),
      );

      expect(find.text('INVOCATIONS CONNUES'), findsOneWidget);
      expect(find.text('Vue démoniaque'), findsOneWidget);
      expect(find.text('Décharge agonisante'), findsOneWidget);
    },
  );

  testWidgets('badge violet "Sort : {nom}" sur un trait racial (Tieffelin, '
      'raceId/lineageId transmis depuis CharacterDetail)', (tester) async {
    await _pump(
      tester,
      _detail(
        raceId: 9,
        racialTraits: const [
          CharacterRacialTrait(
            name: 'Legs infernal',
            description: 'Tu connais le sort Thaumaturgie.',
          ),
        ],
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Thaumaturgie',
            level: 0,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(),
          ),
          CharacterSpellEntry(
            id: 2,
            name: 'Représailles infernales',
            level: 1,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(fromLineage: true),
          ),
          CharacterSpellEntry(
            id: 3,
            name: 'Ténèbres',
            level: 2,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(fromLineage: true),
          ),
        ],
      ),
    );

    // Legs 2014 lu sur la fiche (ticket Nexus #384).
    expect(
      find.text('Sorts : Thaumaturgie, Représailles infernales, Ténèbres'),
      findsOneWidget,
    );
  });

  testWidgets('badge « Legs fiélon » 2024 (ticket Nexus #384) : sorts du legs '
      'présents sur la fiche, Thaumaturgie sur « Présence d\'outre-monde »', (
    tester,
  ) async {
    await _pump(
      tester,
      _detail(
        raceId: 9,
        racialTraits: const [
          CharacterRacialTrait(
            name: "Présence d'outre-monde",
            description: 'Thaumaturgie.',
          ),
          CharacterRacialTrait(name: 'Legs fiélon', description: 'Legs.'),
        ],
        spells: const [
          CharacterSpellEntry(
            id: 1,
            name: 'Thaumaturgie',
            level: 0,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(),
          ),
          CharacterSpellEntry(
            id: 2,
            name: 'Contact glacial',
            level: 0,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(fromLineage: true),
          ),
          CharacterSpellEntry(
            id: 3,
            name: 'Simulacre de vie',
            level: 1,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(fromLineage: true),
          ),
        ],
      ),
    );

    expect(find.text('Sort : Thaumaturgie'), findsOneWidget);
    expect(
      find.text('Sorts : Contact glacial, Simulacre de vie'),
      findsOneWidget,
    );
  });

  group('locale anglaise', () {
    testWidgets('titre par défaut, badge de niveau et "Épuisée" en anglais', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(
          classFeatures: const [
            CharacterClassFeature(id: 1, name: 'Danger sense', level: 2),
          ],
        ),
        locale: const Locale('en'),
      );

      expect(find.text('CLASS FEATURES'), findsOneWidget);
      expect(find.text('Lvl. 2'), findsOneWidget);
    });
  });
}
