// Tests de widget du segment "Compétences" de l'onglet Apt. de la fiche
// personnage, et du `SheetSegmentedControl` lui-même — voir `docs/cahier-des-
// charges/04-fonctionnalites-app-mobile.md`, section "Onglet Compétences".
//
// Restructuré au ticket Project #7 #371 ("Fiche V3", scission de l'onglet
// Apt. en segments "Compétences"/"Aptitudes") : ce fichier ne couvre plus
// que le segment "Compétences" (sélectionné par défaut, aucun tap requis) +
// le mécanisme du `SheetSegmentedControl` — voir
// `character_skills_tab_body_abilities_test.dart` pour le segment
// "Aptitudes" (classe/race/dons/invocations).
//
// `CharacterSkillsTabBody` est un `StatefulWidget` (depuis l'ajout du champ
// de recherche, recettage direction-artistique du 13/09) mais sans
// dépendance Riverpod/réseau : contrairement à `character_detail_screen_test.dart`,
// un simple `MaterialApp(home: ...)` suffit à le monter.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/d20_glyph.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_skill_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_proficiencies_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_skills_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/sheet_glyph_finders.dart';

CharacterDetail _detail({
  List<CharacterDetailClassRow> classes = const [],
  List<CharacterSkillRow> skills = const [],
  List<String> armorProficiencyNames = const [],
  List<String> weaponProficiencyNames = const [],
  List<String> toolProficiencyNames = const [],
  List<String> knownLanguageNames = const [],
  List<String> knownInvocationNames = const [],
  List<CharacterSpellEntry> spells = const [],
  List<CharacterSpellSlot> spellSlots = const [],
}) {
  return CharacterDetail(
    id: '1',
    name: 'Test',
    classes: classes,
    currentHp: 10,
    maxHp: 10,
    temporaryHp: 0,
    abilityScores: const {'dex': 16, 'int': 10},
    skills: skills,
    armorProficiencyNames: armorProficiencyNames,
    weaponProficiencyNames: weaponProficiencyNames,
    toolProficiencyNames: toolProficiencyNames,
    knownLanguageNames: knownLanguageNames,
    knownInvocationNames: knownInvocationNames,
    spells: spells,
    spellSlots: spellSlots,
  );
}

Future<void> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  Locale locale = const Locale('fr'),
  FocusNode? searchFocusNode,
  CharacterSkillsSearchController? searchController,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      // `CharacterSkillsTabBody` lit désormais `AppLocalizations.of(context)!`
      // elle-même (chantier "traduction de l'app" Phase B, lot "Characters —
      // fiche (identité/statistiques)"), en plus de `CharacterNameTagChip`
      // (via les cartes "Outils"/"Langues") qui le faisait déjà quand `onTap`
      // est fourni (lot "Characters — liste") : sans ces delegates, l'appel
      // renverrait `null` et le `!` planterait. `fr` par défaut, `en` passé
      // explicitement par le groupe "locale anglaise" plus bas.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: CharacterSkillsTabBody(
          detail: detail,
          onUseFeature: (_) {},
          onUseFeat: (_) {},
          searchFocusNode: searchFocusNode,
          searchController: searchController,
        ),
      ),
    ),
  );
}

void main() {
  group('Sélecteur "Compétences"/"Aptitudes" (ticket Project #7 #371, '
      '"Fiche V3")', () {
    testWidgets('segment "Compétences" sélectionné par défaut à '
        "l'ouverture de la fiche", (tester) async {
      await _pump(tester, _detail());

      expect(find.text('LES 18 COMPÉTENCES'), findsOneWidget);
    });

    testWidgets('taper "Aptitudes" bascule le contenu, "LES 18 COMPÉTENCES" '
        'disparaît', (tester) async {
      await _pump(tester, _detail());

      await tester.tap(find.text('APTITUDES'));
      await tester.pumpAndSettle();

      expect(find.text('LES 18 COMPÉTENCES'), findsNothing);
    });

    testWidgets('revenir sur "Compétences" depuis "Aptitudes" restaure la '
        'liste de compétences', (tester) async {
      await _pump(tester, _detail());

      await tester.tap(find.text('APTITUDES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('COMPÉTENCES'));
      await tester.pumpAndSettle();

      expect(find.text('LES 18 COMPÉTENCES'), findsOneWidget);
    });

    testWidgets('CharacterSkillsSearchController.requestFocus() pendant que '
        '"Aptitudes" est actif bascule sur "Compétences" puis focalise le '
        'champ de recherche (icône loupe du bandeau bois) — un simple '
        '`FocusNode.requestFocus()` direct ne suffit plus depuis la '
        'scission en segments (le champ, démonté, ne peut pas devenir le '
        'focus primaire), voir `CharacterSkillsSearchController`', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final controller = CharacterSkillsSearchController();
      await _pump(
        tester,
        _detail(),
        searchFocusNode: focusNode,
        searchController: controller,
      );

      await tester.tap(find.text('APTITUDES'));
      await tester.pumpAndSettle();
      expect(find.text('LES 18 COMPÉTENCES'), findsNothing);

      controller.requestFocus();
      await tester.pumpAndSettle();

      expect(find.text('LES 18 COMPÉTENCES'), findsOneWidget);
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('CharacterSkillsSearchController.requestFocus() pendant que '
        '"Compétences" est déjà actif focalise directement le champ, sans '
        'bascule visible', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final controller = CharacterSkillsSearchController();
      await _pump(
        tester,
        _detail(),
        searchFocusNode: focusNode,
        searchController: controller,
      );

      controller.requestFocus();
      await tester.pumpAndSettle();

      expect(focusNode.hasFocus, isTrue);
    });
  });

  testWidgets('affiche la liste de compétences avec le bon bonus', (
    tester,
  ) async {
    await _pump(
      tester,
      _detail(
        skills: const [
          CharacterSkillRow(
            id: 1,
            name: 'Acrobaties',
            abilityId: 'dex',
            proficiency: 'competente',
          ),
        ],
      ),
    );

    expect(find.text('LES 18 COMPÉTENCES'), findsOneWidget);
    expect(find.text('Acrobaties'), findsOneWidget);
    expect(find.text('DEX'), findsOneWidget);
    // Score dex 16 -> mod +3, niveau total 0 -> proficiencyBonus niveau 1
    // (clampé) = +2, maîtrisée -> +3 + 2 = +5.
    expect(find.text('+5'), findsOneWidget);
  });

  testWidgets('chaque ligne de compétence porte un bouton d20 en bout de ligne '
      '(V3Apt:48, remplace la puce de texte « D20 »)', (tester) async {
    await _pump(
      tester,
      _detail(
        skills: const [
          CharacterSkillRow(
            id: 1,
            name: 'Acrobaties',
            abilityId: 'dex',
            proficiency: 'competente',
          ),
        ],
      ),
    );

    expect(find.byType(D20Glyph), findsOneWidget);
    expect(find.text('D20'), findsNothing);
    expect(find.byIcon(Icons.casino_outlined), findsNothing);
  });

  testWidgets(
    'taper une ligne de compétence ouvre le mini lancer de dé virtuel avec '
    'le nom de la compétence et son bonus déjà calculé (docs/'
    'cahier-des-charges/11-fonctionnalites-a-ajouter.md, section "Onglet '
    'Compétences") — le bouton d20 ne change pas ce comportement, toute la '
    'ligne reste tappable',
    (tester) async {
      await _pump(
        tester,
        _detail(
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Acrobaties',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
          ],
        ),
      );

      await tester.tap(find.text('Acrobaties'));
      await tester.pumpAndSettle();

      expect(find.text('ACROBATIES'), findsOneWidget);
      // Même bonus +5 que la ligne (mod dex +3 + maîtrise +2), retrouvé dans
      // la ligne de détail du jet ("d20 (X) +5 = ...").
      expect(find.textContaining('+5 ='), findsOneWidget);
    },
  );

  group(
    'recherche de compétence (recettage direction-artistique du 13/09)',
    () {
      const skills = [
        CharacterSkillRow(
          id: 1,
          name: 'Acrobaties',
          abilityId: 'dex',
          proficiency: 'competente',
        ),
        CharacterSkillRow(
          id: 2,
          name: 'Arcanes',
          abilityId: 'int',
          proficiency: 'aucune',
        ),
      ];

      testWidgets('le champ de recherche est toujours affiché', (tester) async {
        await _pump(tester, _detail(skills: skills));

        expect(
          find.widgetWithText(TextField, 'Rechercher une compétence'),
          findsOneWidget,
        );
      });

      testWidgets(
        'taper dans le champ ne garde que les compétences dont le nom '
        'correspond, sans masquer les autres cartes de ce segment',
        (tester) async {
          await _pump(
            tester,
            _detail(skills: skills, knownLanguageNames: const ['Nain']),
          );

          await tester.enterText(
            find.widgetWithText(TextField, 'Rechercher une compétence'),
            'acro',
          );
          await tester.pumpAndSettle();

          expect(find.text('Acrobaties'), findsOneWidget);
          expect(find.text('Arcanes'), findsNothing);
          // Carte "LANGUES CONNUES" non affectée par la recherche (spec de la
          // tâche : le champ ne filtre que "LES 18 COMPÉTENCES").
          expect(find.text('LANGUES CONNUES'), findsOneWidget);
        },
      );

      testWidgets(
        'aucune compétence ne correspond à la recherche : affiche un message '
        'dédié à la place de "LES 18 COMPÉTENCES"',
        (tester) async {
          await _pump(tester, _detail(skills: skills));

          await tester.enterText(
            find.widgetWithText(TextField, 'Rechercher une compétence'),
            'zzzzz',
          );
          await tester.pumpAndSettle();

          expect(
            find.text('Aucune compétence pour « zzzzz ».'),
            findsOneWidget,
          );
          expect(find.text('LES 18 COMPÉTENCES'), findsNothing);
        },
      );

      testWidgets(
        'icône "×" efface la recherche et restaure la liste complète',
        (tester) async {
          await _pump(tester, _detail(skills: skills));

          await tester.enterText(
            find.widgetWithText(TextField, 'Rechercher une compétence'),
            'acro',
          );
          await tester.pumpAndSettle();
          expect(find.text('Arcanes'), findsNothing);

          await tester.tap(findSheetGlyph(SheetGlyph.close));
          await tester.pumpAndSettle();

          expect(find.text('Acrobaties'), findsOneWidget);
          expect(find.text('Arcanes'), findsOneWidget);
        },
      );
    },
  );

  testWidgets(
    'les cartes maîtrises et langues n\'apparaissent pas quand vides, sur le '
    'segment "Compétences"',
    (tester) async {
      await _pump(tester, _detail());

      expect(find.text('MAÎTRISES'), findsNothing);
      expect(find.byType(CharacterProficienciesCard), findsNothing);
      expect(find.text('LANGUES CONNUES'), findsNothing);
    },
  );

  testWidgets(
    'la scission des onglets "Compétences"/"Sorts" est étanche : des '
    'sorts non vides sur `detail` ne font fuiter aucun contenu "Sorts" dans '
    'CharacterSkillsTabBody — voir `character_spells_tab_body_test.dart` pour '
    'la contrepartie (les sorts vivent désormais uniquement dans '
    "`CharacterSpellsTabBody`), régression garde-fou pour la scission de "
    "l'onglet \"Compétences\" en 2 (\"Compétences\" + \"Sorts\").",
    (tester) async {
      await _pump(
        tester,
        _detail(
          spells: const [
            CharacterSpellEntry(
              id: 1,
              name: 'Lumière',
              level: 0,
              school: 'Évocation',
              status: SpellStatus.known,
            ),
          ],
          spellSlots: const [CharacterSpellSlot(level: 1, total: 3, used: 1)],
        ),
      );

      expect(find.text('Lumière'), findsNothing);
      expect(find.text('Sorts mineurs'), findsNothing);
    },
  );

  testWidgets('la carte des maîtrises affiche les armures quand non vides', (
    tester,
  ) async {
    await _pump(
      tester,
      _detail(armorProficiencyNames: const ['légère', 'boucliers']),
    );

    expect(find.text('MAÎTRISES'), findsOneWidget);
    expect(find.text('Armures'), findsOneWidget);
    expect(find.text('Légère'), findsOneWidget);
    expect(find.text('Boucliers'), findsOneWidget);
  });

  testWidgets('la carte des maîtrises affiche les armes quand non vides', (
    tester,
  ) async {
    await _pump(
      tester,
      _detail(weaponProficiencyNames: const ['courantes', 'martiales']),
    );

    expect(find.text('MAÎTRISES'), findsOneWidget);
    expect(find.text('Armes'), findsOneWidget);
    expect(find.text('Courantes'), findsOneWidget);
    expect(find.text('Martiales'), findsOneWidget);
  });

  testWidgets('la carte des maîtrises affiche les outils quand non vides', (
    tester,
  ) async {
    await _pump(
      tester,
      _detail(toolProficiencyNames: const ['Outils de forgeron']),
    );

    expect(find.text('MAÎTRISES'), findsOneWidget);
    expect(find.text('Outils'), findsOneWidget);
    expect(find.text('Outils de forgeron'), findsOneWidget);
  });

  testWidgets('la carte langues affiche les noms quand non vide', (
    tester,
  ) async {
    await _pump(tester, _detail(knownLanguageNames: const ['Nain']));

    expect(find.text('LANGUES CONNUES'), findsOneWidget);
    expect(find.text('Nain'), findsOneWidget);
  });

  testWidgets(
    'les cartes s\'affichent dans l\'ordre Compétences -> Maîtrises (Armures '
    '-> Armes -> Outils) -> Langues',
    (tester) async {
      // Viewport agrandi (même technique que
      // `character_inventory_tab_body_test.dart`) : avec les cartes de ce
      // test simultanément non vides, le contenu dépasse la hauteur de test
      // par défaut — `ListView` (SliverList) ne construit que les enfants
      // visibles/dans le cacheExtent, `getTopLeft` échouerait sinon sur les
      // dernières cartes jamais montées.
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
          armorProficiencyNames: const ['légère'],
          weaponProficiencyNames: const ['courantes'],
          toolProficiencyNames: const ['Outils de forgeron'],
          knownLanguageNames: const ['Nain'],
        ),
      );

      final skillsY = tester.getTopLeft(find.text('LES 18 COMPÉTENCES')).dy;
      final proficienciesY = tester.getTopLeft(find.text('MAÎTRISES')).dy;
      final armorY = tester.getTopLeft(find.text('Armures')).dy;
      final weaponY = tester.getTopLeft(find.text('Armes')).dy;
      final toolY = tester.getTopLeft(find.text('Outils')).dy;
      final languageY = tester.getTopLeft(find.text('LANGUES CONNUES')).dy;

      expect(skillsY, lessThan(proficienciesY));
      expect(proficienciesY, lessThan(armorY));
      expect(armorY, lessThan(weaponY));
      expect(weaponY, lessThan(toolY));
      expect(toolY, lessThan(languageY));
    },
  );

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('titre de la carte, abréviation de caractéristique et champ de '
        'recherche en anglais', (tester) async {
      await _pump(
        tester,
        _detail(
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Acrobaties',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
          ],
        ),
        locale: const Locale('en'),
      );

      expect(find.text('ALL 18 SKILLS'), findsOneWidget);
      expect(find.text('DEX'), findsOneWidget);
      expect(find.text('proficient'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, 'Search for a skill'),
        findsOneWidget,
      );
    });

    testWidgets('message "aucune compétence" en anglais', (tester) async {
      await _pump(
        tester,
        _detail(
          skills: const [
            CharacterSkillRow(
              id: 1,
              name: 'Acrobaties',
              abilityId: 'dex',
              proficiency: 'competente',
            ),
          ],
        ),
        locale: const Locale('en'),
      );

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      expect(find.text('No skill matches “zzz”.'), findsOneWidget);
    });

    testWidgets('segments "Skills"/"Abilities" traduits', (tester) async {
      await _pump(tester, _detail(), locale: const Locale('en'));

      expect(find.text('SKILLS'), findsOneWidget);
      expect(find.text('ABILITIES'), findsOneWidget);
    });
  });
}
