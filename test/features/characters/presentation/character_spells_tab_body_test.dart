// Tests de widget de l'onglet "Sorts" de la fiche personnage — scindé de
// l'onglet "Compétences" (voir `character_skills_tab_body_test.dart`), spec
// validée par l'agent `direction-artistique`.
//
// `CharacterSpellsTabBody` n'a plus de dépendance Riverpod triviale : le
// filtre de préparation est mémorisé comme préférence globale à l'appareil
// via `spell_preparation_filter_preference_provider.dart` (demande
// utilisateur du 29/10/2026) — même convention que
// `update_suggested_banner_test.dart` pour le monter (`ProviderScope` +
// `SharedPreferences.setMockInitialValues`), le champ de recherche restant
// par ailleurs un simple état local comme avant.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/features/characters/domain/spell_cast_block_reason.dart';
import 'package:personnages/features/characters/data/character_spell_row_mapper.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/domain/spell_preparation_filter.dart';
import 'package:personnages/features/characters/presentation/providers/spell_preparation_filter_preference_provider.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_preparation_card.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/sheet_button_finders.dart';
import '../../../support/spell_row_finders.dart';
import '../../../support/sheet_glyph_finders.dart';

/// Classe de départ par défaut : lanceuse de sorts (Magicien), pour que les
/// tests portant sur le contenu/l'état vide "générique" (« Aucun sort »)
/// n'atterrissent jamais sur l'état "cette classe ne lance pas de sorts" par
/// défaut — voir le test dédié à ce second état ci-dessous.
const _defaultClasses = [
  CharacterDetailClassRow(
    classId: 1,
    className: 'Magicien',
    level: 1,
    isPrimary: true,
    savingThrowProficiencies: [],
    hitDie: 6,
  ),
];

CharacterDetail _detail({
  List<CharacterSpellEntry> spells = const [],
  List<CharacterSpellSlot> spellSlots = const [],
  CharacterSpellSlot? pactSpellSlot,
  List<CharacterDetailClassRow> classes = _defaultClasses,
  List<CharacterClassFeature> classFeatures = const [],
  Map<String, int> abilityScores = const {},
}) {
  return CharacterDetail(
    id: '1',
    name: 'Test',
    classes: classes,
    currentHp: 10,
    maxHp: 10,
    temporaryHp: 0,
    abilityScores: abilityScores,
    spells: spells,
    spellSlots: spellSlots,
    pactSpellSlot: pactSpellSlot,
    classFeatures: classFeatures,
  );
}

Future<void> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  CastSpellCallback? onCastSpell,
  ToggleSpellFlagCallback? onTogglePrepared,
  Locale locale = const Locale('fr'),
  bool openSearch = false,
}) async {
  final controller = CharacterSpellsTabController();
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: CharacterSpellsTabBody(
            detail: detail,
            onCastSpell: onCastSpell ?? (_, _) {},
            onTogglePrepared: onTogglePrepared ?? (_) {},
            controller: controller,
          ),
        ),
      ),
    ),
  );
  if (openSearch) {
    controller.openSearch();
    await tester.pumpAndSettle();
  }
}

/// Carte « SORTS PRÉPARÉS ».
final Finder _preparedCard = find.byType(SpellPreparationCard);

/// Décompte « 4 / 6 · … » lu dans la carte (un seul texte enrichi).
Finder _count(String text) => find.textContaining(text, findRichText: true);

void main() {
  // `CharacterSpellsTabBody` lit `sharedPreferencesProvider`
  // (`spell_preparation_filter_preference_provider.dart`) dès son
  // `initState` — store en mémoire remis à zéro à chaque test, même
  // convention que `update_banner_dismissal_provider_test.dart`.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('une carte par niveau, les emplacements dans la leur', (
    tester,
  ) async {
    // find.bySemanticsLabel a besoin d'un arbre de sémantique actif — pas
    // construit par défaut dans un test de widget. `dispose()` doit être
    // appelé explicitement en fin de test (pas via `addTearDown`, qui
    // s'exécute trop tard par rapport à la vérification "handle actif" du
    // framework en fin de `testWidgets`).
    final semanticsHandle = tester.ensureSemantics();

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
          CharacterSpellEntry(
            id: 2,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.known,
          ),
        ],
        spellSlots: const [CharacterSpellSlot(level: 1, total: 3, used: 1)],
      ),
    );

    // Magicien avec un sort à préparer : carte de préparation en tête.
    expect(_preparedCard, findsOneWidget);
    expect(find.text('SORTS'), findsNothing);
    expect(find.text('SORTS MINEURS'), findsOneWidget);
    expect(find.text('toujours prêts'), findsOneWidget);
    expect(find.text('Lumière'), findsOneWidget);
    expect(find.text('NIVEAU 1'), findsOneWidget);
    expect(find.text('3 emplacements'), findsOneWidget);
    expect(find.text('Bouclier'), findsOneWidget);
    expect(spellSubtitle(tester, 'Lumière'), 'Évocation');
    expect(spellSubtitle(tester, 'Bouclier'), 'Abjuration');
    // Les points sont des cercles : c'est leur libellé d'accessibilité qui dit
    // le nombre.
    expect(
      find.bySemanticsLabel('Niveau 1 : 2 sur 3 emplacements disponibles'),
      findsOneWidget,
    );

    semanticsHandle.dispose();
  });

  testWidgets('affiche un état vide clair quand la fiche n\'a aucun sort', (
    tester,
  ) async {
    await _pump(tester, _detail());

    expect(find.text('Aucun sort'), findsOneWidget);
    expect(find.text('SORTS'), findsNothing);
    expect(find.byIcon(Icons.auto_fix_high_outlined), findsOneWidget);
  });

  testWidgets(
    'affiche un état vide distinct pour une classe non lanceuse de sorts '
    '(ex. Guerrier) — voir maquette "État vide — Sorts"',
    (tester) async {
      await _pump(
        tester,
        _detail(
          classes: const [
            CharacterDetailClassRow(
              classId: 2,
              className: 'Guerrier',
              level: 1,
              isPrimary: true,
              savingThrowProficiencies: [],
              hitDie: 10,
            ),
          ],
        ),
      );

      expect(find.text('Ce personnage ne lance pas de sorts.'), findsOneWidget);
      expect(find.byIcon(Icons.auto_fix_high_outlined), findsOneWidget);
      expect(find.textContaining('archétype'), findsNothing);
      expect(find.text('Aucun sort'), findsNothing);
    },
  );

  testWidgets(
    'une ligne de sort ne porte plus de boutons inline "Infos"/"Lancer" '
    '(redondants avec le panneau) ; taper la ligne ouvre directement le '
    'panneau "Infos", qui porte son propre bouton "Lancer" en pied (voir '
    '`spell_info_panel_test.dart`)',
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
        ),
      );

      expect(findSheetGlyph(SheetGlyph.chevron), findsOneWidget);
      expect(find.text('INFOS'), findsNothing);
      expect(find.text('LANCER'), findsNothing);

      await tester.tap(find.text('Lumière'));
      await tester.pumpAndSettle();

      expect(find.text('LUMIÈRE'), findsOneWidget);
    },
  );

  group('ligne de sort : rond de statut, dé, origine, sans favori', () {
    testWidgets('ni section "FAVORIS" ni étoile', (tester) async {
      await _pump(
        tester,
        _detail(
          spells: const [
            CharacterSpellEntry(
              id: 1,
              name: 'Bouclier',
              level: 1,
              school: 'Abjuration',
              status: SpellStatus.prepared,
            ),
          ],
        ),
      );

      expect(find.text('FAVORIS'), findsNothing);
      expect(find.text('Bouclier'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('rond doré, pointillé ou cadenas ; aucun sort grisé ; sorts '
        'préparés en premier', (tester) async {
      await _pump(
        tester,
        _detail(
          spells: const [
            CharacterSpellEntry(
              id: 1,
              name: 'Armure de mage',
              level: 1,
              school: 'Abjuration',
              status: SpellStatus.known,
            ),
            CharacterSpellEntry(
              id: 2,
              name: 'Bouclier',
              level: 1,
              school: 'Abjuration',
              status: SpellStatus.prepared,
            ),
            CharacterSpellEntry(
              id: 3,
              name: 'Lumière',
              level: 0,
              school: 'Évocation',
              status: SpellStatus.known,
            ),
          ],
        ),
      );

      expect(spellMarkerGlyph(tester, 'Bouclier'), SheetGlyph.bookmark);
      expect(
        spellMarkerGlyph(tester, 'Armure de mage'),
        SheetGlyph.bookmarkOutline,
      );
      expect(spellMarkerGlyph(tester, 'Lumière'), SheetGlyph.lock);
      for (final name in ['Bouclier', 'Armure de mage', 'Lumière']) {
        expect(inSpellRow(name, find.byType(Opacity)), findsNothing);
      }

      // "Bouclier" (préparé) avant "Armure de mage" (non préparé), malgré
      // l'ordre alphabétique.
      expect(
        tester.getTopLeft(find.text('Bouclier')).dy,
        lessThan(tester.getTopLeft(find.text('Armure de mage')).dy),
      );
    });

    testWidgets('dé de dégâts en pastille à droite, origine de domaine dans '
        'le sous-titre', (tester) async {
      await _pump(
        tester,
        _detail(
          spells: const [
            CharacterSpellEntry(
              id: 1,
              name: 'Éclair traçant',
              level: 1,
              school: 'Évocation',
              status: SpellStatus.prepared,
              description: 'La cible subit 4d6 dégâts radiants.',
              grantSource: SpellGrantSource.domain,
              isPersisted: false,
            ),
          ],
        ),
      );

      final row = tester.getRect(spellRow('Éclair traçant'));
      final dice = tester.getRect(
        inSpellRow('Éclair traçant', find.text('4d6')),
      );
      expect(dice.left, greaterThan(row.center.dx));
      expect(spellSubtitle(tester, 'Éclair traçant'), 'Évocation · domaine');
      expect(spellMarkerGlyph(tester, 'Éclair traçant'), SheetGlyph.lock);
    });
  });

  testWidgets(
    'magie de pacte dans la carte EMPLACEMENTS quand pactSpellSlot non nul '
    '(total > 0)',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await _pump(
        tester,
        _detail(
          spells: const [
            CharacterSpellEntry(
              id: 1,
              name: 'Malédiction',
              level: 1,
              school: 'Enchantement',
              status: SpellStatus.known,
            ),
          ],
          pactSpellSlot: const CharacterSpellSlot(
            level: 2,
            total: 2,
            used: 1,
            isPact: true,
          ),
        ),
      );

      expect(find.text('Pacte niv. 2'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Emplacements de pacte : 1 restants sur 2 (niveau 2)',
        ),
        findsOneWidget,
      );

      semanticsHandle.dispose();
    },
  );

  testWidgets('ni pacte ni carte EMPLACEMENTS quand pactSpellSlot est null', (
    tester,
  ) async {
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
      ),
    );

    expect(find.textContaining('Pacte'), findsNothing);
    expect(find.text('EMPLACEMENTS'), findsNothing);
  });

  testWidgets(
    'ni pacte ni carte EMPLACEMENTS quand pactSpellSlot.total vaut 0 (garde '
    'défensive)',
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
          pactSpellSlot: const CharacterSpellSlot(
            level: 1,
            total: 0,
            used: 0,
            isPact: true,
          ),
        ),
      );

      expect(find.textContaining('Pacte'), findsNothing);
      expect(find.text('EMPLACEMENTS'), findsNothing);
    },
  );

  testWidgets('aucune aptitude à usage limité dans l\'onglet : elles sont dans '
      'Apt. › Aptitudes (décision du 31/12/2026)', (tester) async {
    await _pump(
      tester,
      _detail(
        classFeatures: const [
          CharacterClassFeature(
            id: 1,
            name: 'Invocation occulte',
            level: 1,
            usesMax: 1,
            usesRemaining: 1,
            restType: 'repos_long',
          ),
        ],
      ),
    );

    expect(find.text('Invocation occulte'), findsNothing);
    expect(find.text('RESSOURCES'), findsNothing);
    expect(find.text('INVOCATIONS & APTITUDES À USAGE LIMITÉ'), findsNothing);
  });

  testWidgets(
    'actionsDisabled : le tap sur un sort ouvre tout de même le panneau '
    '"Infos", mais en lecture seule (aucun bouton "Lancer", aucun lien de '
    'préparation pourtant applicable hors lecture seule)',
    (tester) async {
      final casts = <CharacterSpellEntry>[];
      final toggles = <CharacterSpellEntry>[];
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            home: Scaffold(
              body: CharacterSpellsTabBody(
                detail: _detail(
                  spells: const [
                    CharacterSpellEntry(
                      id: 1,
                      name: 'Maléfice',
                      level: 1,
                      school: 'Enchantement',
                      status: SpellStatus.known,
                    ),
                  ],
                ),
                onCastSpell: (spell, _) => casts.add(spell),
                onTogglePrepared: toggles.add,
                actionsDisabled: true,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Maléfice'));
      await tester.pumpAndSettle();

      expect(find.text('MALÉFICE'), findsOneWidget);
      expect(primarySheetButton('LANCER'), findsNothing);
      // Hors lecture seule, un sort 'connu' non préparé afficherait ce lien
      // (voir `spell_info_panel_test.dart`) — ici retiré par [readOnly].
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text('Ne plus préparer'), findsNothing);
      expect(casts, isEmpty);
      expect(toggles, isEmpty);
    },
  );

  group('recherche (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section 3)', () {
    const spells = [
      CharacterSpellEntry(
        id: 1,
        name: 'Boule de feu',
        level: 3,
        school: 'Évocation',
        status: SpellStatus.known,
      ),
      CharacterSpellEntry(
        id: 2,
        name: 'Bouclier',
        level: 1,
        school: 'Abjuration',
        status: SpellStatus.known,
      ),
    ];

    testWidgets(
      'ni champ ni bouton « Filtres » au repos ; la loupe les ouvre',
      (tester) async {
        await _pump(tester, _detail(spells: spells));
        expect(find.byType(TextField), findsNothing);
        expect(find.byKey(const Key('spellFilterButton')), findsNothing);

        await _pump(tester, _detail(spells: spells), openSearch: true);
        expect(find.byKey(const Key('spellFilterButton')), findsOneWidget);
        expect(
          find.widgetWithText(TextField, 'Rechercher un sort'),
          findsOneWidget,
        );
      },
    );

    testWidgets('le champ de recherche est absent des états vides (aucun '
        'sort du tout), même si la loupe est appelée', (tester) async {
      await _pump(tester, _detail(), openSearch: true);

      expect(find.byType(TextField), findsNothing);
    });

    testWidgets(
      'taper dans le champ ne garde que les sorts dont le nom correspond',
      (tester) async {
        await _pump(tester, _detail(spells: spells), openSearch: true);

        await tester.enterText(
          find.widgetWithText(TextField, 'Rechercher un sort'),
          'boule',
        );
        await tester.pumpAndSettle();

        expect(find.text('Boule de feu'), findsOneWidget);
        expect(find.text('Bouclier'), findsNothing);
      },
    );

    testWidgets(
      'aucun sort ne correspond à la recherche : message dédié, dont le lien '
      '« Effacer » rend la liste sans fermer le champ',
      (tester) async {
        await _pump(tester, _detail(spells: spells), openSearch: true);

        await tester.enterText(
          find.widgetWithText(TextField, 'Rechercher un sort'),
          'zzzzz',
        );
        await tester.pumpAndSettle();

        expect(find.text('Aucun sort pour « zzzzz ».'), findsOneWidget);
        expect(find.text('NIVEAU 1'), findsNothing);

        await tester.tap(find.byKey(const Key('spellsSearchClear')));
        await tester.pumpAndSettle();
        expect(find.text('Bouclier'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      },
    );

    testWidgets('icône "×" efface la recherche et restaure la liste complète', (
      tester,
    ) async {
      await _pump(tester, _detail(spells: spells), openSearch: true);

      await tester.enterText(
        find.widgetWithText(TextField, 'Rechercher un sort'),
        'boule',
      );
      await tester.pumpAndSettle();
      expect(find.text('Bouclier'), findsNothing);

      await tester.tap(findSheetGlyph(SheetGlyph.close));
      await tester.pumpAndSettle();

      expect(find.text('Boule de feu'), findsOneWidget);
      expect(find.text('Bouclier'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      // Champ vide : la croix le ferme.
      await tester.tap(find.byTooltip('Fermer la recherche'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('sorts accordés par une sous-classe', () {
    const ordinary = CharacterSpellEntry(
      id: 1,
      name: 'Bouclier',
      level: 1,
      school: 'Abjuration',
      status: SpellStatus.known,
    );
    const granted = CharacterSpellEntry(
      id: 2,
      name: 'Bénédiction',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
      grantSource: SpellGrantSource.domain,
      isPersisted: false,
    );
    const oath = CharacterSpellEntry(
      id: 3,
      name: 'Faveur divine',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.prepared,
      grantSource: SpellGrantSource.oath,
      isPersisted: false,
    );
    const slots = [CharacterSpellSlot(level: 1, total: 2, used: 0)];

    testWidgets('« domaine » / « serment » dans le sous-titre des sorts '
        'accordés uniquement, avec le cadenas', (tester) async {
      await _pump(
        tester,
        _detail(spells: const [ordinary, granted, oath], spellSlots: slots),
      );

      expect(spellSubtitle(tester, 'Bénédiction'), 'Enchantement · domaine');
      expect(spellSubtitle(tester, 'Faveur divine'), 'Évocation · serment');
      expect(spellSubtitle(tester, 'Bouclier'), 'Abjuration');
      expect(spellMarkerGlyph(tester, 'Bénédiction'), SheetGlyph.lock);
      expect(spellMarkerGlyph(tester, 'Faveur divine'), SheetGlyph.lock);
      expect(find.textContaining('toujours préparé'), findsNothing);
    });

    testWidgets('non retirable : le panneau Infos d’un sort accordé ne '
        'propose ni "Préparer" ni "Ne plus préparer"', (tester) async {
      var toggled = 0;
      await _pump(
        tester,
        _detail(spells: const [granted], spellSlots: slots),
        onTogglePrepared: (_) => toggled++,
      );

      await tester.tap(find.text('Bénédiction'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Toujours préparé — sort de domaine'),
        findsOneWidget,
      );
      expect(find.text('Ne plus préparer'), findsNothing);
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(toggled, 0);
    });

    testWidgets('un sort ordinaire "connu" garde la bascule "Préparer ce '
        'sort" (contrôle négatif)', (tester) async {
      await _pump(tester, _detail(spells: const [ordinary], spellSlots: slots));

      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();

      expect(find.text('Préparer ce sort'), findsOneWidget);
    });

    testWidgets('lancer un sort accordé fonctionne comme un sort préparé', (
      tester,
    ) async {
      final cast = <CharacterSpellEntry>[];
      await _pump(
        tester,
        _detail(spells: const [granted], spellSlots: slots),
        onCastSpell: (spell, slot) => cast.add(spell),
      );

      await tester.tap(find.text('Bénédiction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LANCER'));
      await tester.pumpAndSettle();

      expect(cast, [granted]);
    });

    testWidgets('la fiche n’affiche jamais de décompte préparés qui '
        'inclurait un sort accordé (le décompte vit dans '
        'CharacterDetail.preparedSpellCount)', (tester) async {
      final detail = _detail(spells: const [ordinary, granted, oath]);
      expect(detail.preparedSpellCount, 0);
      expect(detail.grantedSpells, hasLength(2));
    });
  });

  group('compteur "SORTS PRÉPARÉS X / Y"', () {
    const prepared = CharacterSpellEntry(
      id: 10,
      name: 'Bouclier',
      level: 1,
      school: 'Abjuration',
      status: SpellStatus.prepared,
    );
    const cantrip = CharacterSpellEntry(
      id: 11,
      name: 'Lumière',
      level: 0,
      school: 'Évocation',
      status: SpellStatus.prepared,
    );
    const known = CharacterSpellEntry(
      id: 12,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.known,
    );

    CharacterDetailClassRow classRow(
      int id,
      String name,
      int level, {
      bool primary = true,
    }) => CharacterDetailClassRow(
      classId: id,
      className: name,
      level: level,
      isPrimary: primary,
      savingThrowProficiencies: const [],
      hitDie: 8,
    );

    testWidgets('Magicien niveau 3, Int 16 : limite 6, sorts mineurs et '
        'sorts connus non comptés', (tester) async {
      await _pump(
        tester,
        _detail(
          classes: [classRow(1, 'Magicien', 3)],
          abilityScores: const {'int': 16},
          spells: const [prepared, cantrip, known],
        ),
      );

      expect(_preparedCard, findsOneWidget);
      expect(_count('1 / 6'), findsOneWidget);
    });

    testWidgets('limite atteinte : le compteur reste affiché et l action '
        '"Préparer" n est pas bloquée', (tester) async {
      final toggled = <CharacterSpellEntry>[];
      await _pump(
        tester,
        _detail(
          abilityScores: const {'int': 10},
          spells: const [prepared, known],
        ),
        onTogglePrepared: toggled.add,
      );
      // Magicien niveau 1, Int 10 : limite 1, déjà atteinte.
      expect(_count('1 / 1'), findsOneWidget);

      await tester.tap(find.text('Projectile magique'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Préparer ce sort'));
      await tester.pumpAndSettle();

      expect(toggled, [known]);
    });

    testWidgets('classe à sorts connus : aucun compteur', (tester) async {
      // Le sort est construit par le mapper, comme à la lecture de la fiche :
      // pour un Barde, `requiresPreparation` est faux (le défaut `true` du
      // constructeur décrirait un cas que la lecture ne produit plus).
      final classes = [classRow(2, 'Barde', 3)];
      final spells = CharacterSpellRowMapper.toCharacterSpellEntries(
        const [
          {'id': 12, 'level': 1, 'school': 'Évocation'},
        ],
        names: const {'12': 'Projectile magique'},
        descriptions: const {},
        statuses: const {12: SpellStatus.known},
        classes: classes,
      );
      expect(spells.single.requiresPreparation, isFalse);

      await _pump(tester, _detail(classes: classes, spells: spells));

      expect(find.text('Projectile magique'), findsOneWidget);
      expect(_preparedCard, findsNothing);
      expect(find.text('EMPLACEMENTS'), findsNothing);
    });

    testWidgets('limite dépassée : phrase d\'état dédiée', (tester) async {
      const second = CharacterSpellEntry(
        id: 13,
        name: 'Sommeil',
        level: 1,
        school: 'Enchantement',
        status: SpellStatus.prepared,
      );
      await _pump(
        tester,
        _detail(
          abilityScores: const {'int': 10},
          spells: const [prepared, second],
        ),
      );

      expect(_count('2 / 1'), findsOneWidget);
      expect(_count('limite dépassée de 1'), findsOneWidget);
    });

    testWidgets('sous la limite : nombre de sorts restant à préparer', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(
          classes: [classRow(1, 'Magicien', 3)],
          abilityScores: const {'int': 16},
          spells: const [prepared],
        ),
      );

      expect(_count('encore 5 à choisir'), findsOneWidget);
    });

    testWidgets('plusieurs classes qui préparent : un décompte par classe', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(
          classes: [
            classRow(1, 'Magicien', 3),
            classRow(3, 'Clerc', 2, primary: false),
          ],
          abilityScores: const {'int': 16, 'wis': 14},
          spells: const [
            CharacterSpellEntry(
              id: 10,
              name: 'Bouclier',
              level: 1,
              school: 'Abjuration',
              status: SpellStatus.prepared,
              sourceClassIds: {1},
            ),
          ],
        ),
      );

      expect(find.text('Magicien'), findsOneWidget);
      expect(_count('1 / 6'), findsOneWidget);
      expect(find.text('Clerc'), findsOneWidget);
      expect(_count('0 / 4'), findsOneWidget);
    });
  });

  group('préparation : tous les sorts affichés, filtre et note', () {
    CharacterDetailClassRow clerc() => const CharacterDetailClassRow(
      classId: 5,
      className: 'Clerc',
      level: 1,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 8,
    );

    const cantrip = CharacterSpellEntry(
      id: 1,
      name: 'Lumière',
      level: 0,
      school: 'Évocation',
      status: SpellStatus.known,
    );
    const preparedSpell = CharacterSpellEntry(
      id: 2,
      name: 'Bénédiction',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
    );
    const unpreparedSpell = CharacterSpellEntry(
      id: 3,
      name: 'Soins',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.known,
    );
    const grantedSpell = CharacterSpellEntry(
      id: 4,
      name: 'Garde divine',
      level: 1,
      school: 'Abjuration',
      status: SpellStatus.prepared,
      grantSource: SpellGrantSource.domain,
      isPersisted: false,
    );
    const all = [cantrip, preparedSpell, unpreparedSpell, grantedSpell];

    testWidgets('par défaut ("Tous") : sorts non préparés affichés aussi, '
        'plus de bouton "Ajouter un sort"', (tester) async {
      await _pump(tester, _detail(classes: [clerc()], spells: all));

      expect(_preparedCard, findsOneWidget);
      expect(find.text('Lumière'), findsOneWidget);
      expect(find.text('Bénédiction'), findsOneWidget);
      expect(find.text('Garde divine'), findsOneWidget);
      expect(find.text('Soins'), findsOneWidget);
      expect(find.text('Ajouter un sort'), findsNothing);
    });

    testWidgets('filtre "Préparés" : masque les sorts restant à préparer, '
        'garde sorts mineurs et sorts accordés', (tester) async {
      await _pump(tester, _detail(classes: [clerc()], spells: all));

      await tester.tap(find.text('Préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Soins'), findsNothing);
      expect(find.text('Lumière'), findsOneWidget);
      expect(find.text('Bénédiction'), findsOneWidget);
      expect(find.text('Garde divine'), findsOneWidget);
    });

    testWidgets('filtre "Non préparés" : uniquement les sorts restant à '
        'préparer', (tester) async {
      await _pump(tester, _detail(classes: [clerc()], spells: all));

      await tester.tap(find.text('Non préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Soins'), findsOneWidget);
      expect(find.text('Lumière'), findsNothing);
      expect(find.text('Bénédiction'), findsNothing);
      expect(find.text('Garde divine'), findsNothing);
    });

    testWidgets('filtre sans résultat : message dédié, la carte de '
        'préparation reste affichée pour revenir en arrière', (tester) async {
      await _pump(
        tester,
        _detail(classes: [clerc()], spells: const [cantrip, preparedSpell]),
      );

      await tester.tap(find.text('Non préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Aucun sort non préparé.'), findsOneWidget);
      expect(_preparedCard, findsOneWidget);

      await tester.tap(find.text('Tous'));
      await tester.pumpAndSettle();

      expect(find.text('Bénédiction'), findsOneWidget);
    });

    testWidgets('l\'icône ⓘ ouvre la note "PRÉPARATION DES SORTS" avec la '
        'limite actuelle du personnage', (tester) async {
      await _pump(
        tester,
        _detail(
          classes: [clerc()],
          abilityScores: const {'wis': 14},
          spells: all,
        ),
      );

      await tester.tap(
        find.byTooltip('Comment fonctionne la préparation des sorts ?'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Préparer pour lancer'), findsOneWidget);
      expect(find.text('Changer sa liste'), findsOneWidget);
      // Clerc niveau 1, Sagesse 14 (+2) : limite 3.
      expect(find.textContaining('Votre limite actuelle : 3.'), findsOneWidget);
    });

    testWidgets('personnage sans aucun sort à préparer (sorts mineurs/innés '
        'uniquement) : ni carte de préparation ni filtre', (tester) async {
      await _pump(tester, _detail(spells: const [cantrip]));

      expect(_preparedCard, findsNothing);
      expect(find.text('Non préparés'), findsNothing);
      expect(find.text('Lumière'), findsOneWidget);
    });
  });

  group('sort du Legs fiélon 2024 connu mais non préparé par la classe '
      '(ticket Nexus #403)', () {
    const legacy = CharacterSpellEntry(
      id: 20,
      name: 'Rayon empoisonné',
      level: 1,
      school: 'Nécromancie',
      status: SpellStatus.known,
      hasInnateRoute: true,
      racialInnate: RacialInnateSpellTraits(castableWithSlot: true),
    );
    const unprepared = CharacterSpellEntry(
      id: 21,
      name: 'Armure de mage',
      level: 1,
      school: 'Abjuration',
      status: SpellStatus.known,
    );
    const prepared = CharacterSpellEntry(
      id: 22,
      name: 'Sommeil',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
    );
    // Magicien niveau 1, Int 16 : limite 4. Aucun emplacement : le sort du
    // legs reste lançable gratuitement, donc « toujours prêt ».
    final detail = _detail(
      abilityScores: const {'int': 16},
      spells: const [unprepared, prepared, legacy],
    );

    testWidgets('cadenas, triée avec les préparés, pastille « Inné », '
        'décompte de la classe inchangé', (tester) async {
      await _pump(tester, detail);

      expect(spellMarkerGlyph(tester, 'Rayon empoisonné'), SheetGlyph.lock);
      expect(spellMarkerGlyph(tester, 'Sommeil'), SheetGlyph.bookmark);
      expect(
        spellMarkerGlyph(tester, 'Armure de mage'),
        SheetGlyph.bookmarkOutline,
      );

      double topOf(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(topOf('Rayon empoisonné'), lessThan(topOf('Sommeil')));
      expect(topOf('Sommeil'), lessThan(topOf('Armure de mage')));

      // La race n'est pas connue de cette fiche.
      expect(inSpellRow('Rayon empoisonné', find.text('Inné')), findsOneWidget);
      expect(_count('1 / 4'), findsOneWidget);
    });

    testWidgets('filtre "Préparés" : gardé ; le sort ordinaire non préparé '
        'est masqué', (tester) async {
      await _pump(tester, detail);
      await tester.tap(find.text('Préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Rayon empoisonné'), findsOneWidget);
      expect(find.text('Sommeil'), findsOneWidget);
      expect(find.text('Armure de mage'), findsNothing);
    });

    testWidgets('filtre "Non préparés" : absent ; le sort ordinaire non '
        'préparé est listé', (tester) async {
      await _pump(tester, detail);
      await tester.tap(find.text('Non préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Rayon empoisonné'), findsNothing);
      expect(find.text('Sommeil'), findsNothing);
      expect(find.text('Armure de mage'), findsOneWidget);
    });
  });

  group('mémorisation du filtre de préparation (demande utilisateur du '
      '29/10/2026) — préférence globale à l\'appareil, persistée via '
      'SharedPreferences', () {
    CharacterDetailClassRow clerc() => const CharacterDetailClassRow(
      classId: 5,
      className: 'Clerc',
      level: 1,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 8,
    );

    const cantrip = CharacterSpellEntry(
      id: 1,
      name: 'Lumière',
      level: 0,
      school: 'Évocation',
      status: SpellStatus.known,
    );
    const preparedSpell = CharacterSpellEntry(
      id: 2,
      name: 'Bénédiction',
      level: 1,
      school: 'Enchantement',
      status: SpellStatus.prepared,
    );
    const unpreparedSpell = CharacterSpellEntry(
      id: 3,
      name: 'Soins',
      level: 1,
      school: 'Évocation',
      status: SpellStatus.known,
    );
    const all = [cantrip, preparedSpell, unpreparedSpell];

    testWidgets(
      'par défaut (SharedPreferences vide) : le filtre démarre sur "Tous", '
      'même valeur que l\'ancien état local',
      (tester) async {
        await _pump(tester, _detail(classes: [clerc()], spells: all));

        expect(find.text('Soins'), findsOneWidget);
        expect(
          ProviderScope.containerOf(
            tester.element(find.byType(CharacterSpellsTabBody)),
          ).read(spellPreparationFilterPreferenceControllerProvider),
          SpellPreparationFilter.all,
        );
      },
    );

    testWidgets(
      'choisir "Préparés" puis fermer/rouvrir l\'onglet (nouvelle instance '
      'du widget, nouveau ProviderScope, mêmes SharedPreferences) : le '
      'filtre "Préparés" reste sélectionné, sans repasser à "Tous"',
      (tester) async {
        await _pump(tester, _detail(classes: [clerc()], spells: all));

        await tester.tap(find.text('Préparés'));
        await tester.pumpAndSettle();

        expect(find.text('Soins'), findsNothing);

        // Nouveau `ProviderScope`/`pumpWidget` : simule la fermeture puis
        // la réouverture de l'onglet (ou de n'importe quelle autre fiche)
        // — `SharedPreferences` reste le même store en mémoire (pas de
        // nouveau `setMockInitialValues` entre les deux), donc le filtre
        // mémorisé doit être relu dès `initState`, avant toute interaction.
        await _pump(tester, _detail(classes: [clerc()], spells: all));

        expect(find.text('Soins'), findsNothing);
        expect(find.text('Bénédiction'), findsOneWidget);
      },
    );

    testWidgets(
      'choisir "Non préparés" puis rouvrir sur une AUTRE fiche (classes/'
      'sorts différents) : le filtre mémorisé s\'applique quand même — '
      'préférence globale à l\'appareil, pas par personnage',
      (tester) async {
        await _pump(tester, _detail(classes: [clerc()], spells: all));

        await tester.tap(find.text('Non préparés'));
        await tester.pumpAndSettle();
        expect(find.text('Soins'), findsOneWidget);
        expect(find.text('Bénédiction'), findsNothing);

        const otherSpells = [
          CharacterSpellEntry(
            id: 10,
            name: 'Projectile magique',
            level: 1,
            school: 'Évocation',
            status: SpellStatus.known,
          ),
          CharacterSpellEntry(
            id: 11,
            name: 'Bouclier',
            level: 1,
            school: 'Abjuration',
            status: SpellStatus.prepared,
          ),
        ];
        await _pump(
          tester,
          _detail(
            classes: const [
              CharacterDetailClassRow(
                classId: 1,
                className: 'Magicien',
                level: 1,
                isPrimary: true,
                savingThrowProficiencies: [],
                hitDie: 6,
              ),
            ],
            spells: otherSpells,
          ),
        );

        expect(find.text('Projectile magique'), findsOneWidget);
        expect(find.text('Bouclier'), findsNothing);
      },
    );

    testWidgets(
      'classe sans mécanisme de préparation (ex. Barde seul) : le filtre '
      'mémorisé est ignoré, forcé à "Tous" — non-régression du garde-fou '
      '`hasPreparation`',
      (tester) async {
        // Mémorise "Préparés" sur une fiche Clerc, où le filtre s'applique
        // normalement.
        await _pump(tester, _detail(classes: [clerc()], spells: all));
        await tester.tap(find.text('Préparés'));
        await tester.pumpAndSettle();

        // Une fiche Barde seul (sorts "connus", jamais à préparer) ne doit
        // jamais se voir imposer ce filtre mémorisé : la carte de
        // préparation est absente, tous les sorts restent visibles.
        final barde = CharacterSpellRowMapper.toCharacterSpellEntries(
          const [
            {'id': 20, 'level': 1, 'school': ''},
          ],
          names: const {'20': 'Charme-personne'},
          descriptions: const {},
          statuses: const {20: SpellStatus.known},
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              className: 'Barde',
              level: 3,
              isPrimary: true,
              savingThrowProficiencies: [],
              hitDie: 8,
            ),
          ],
          sourceClassIds: const {
            20: {1},
          },
        );
        await _pump(
          tester,
          _detail(
            classes: const [
              CharacterDetailClassRow(
                classId: 1,
                className: 'Barde',
                level: 3,
                isPrimary: true,
                savingThrowProficiencies: [],
                hitDie: 8,
              ),
            ],
            spells: barde,
          ),
        );

        expect(_preparedCard, findsNothing);
        expect(find.text('Charme-personne'), findsOneWidget);
      },
    );
  });

  // Barde, Ensorceleur, Occultiste, Rôdeur : sorts connus, lançables sans
  // préparation. Les sorts sont construits par le vrai mapper
  // (`CharacterSpellRowMapper.toCharacterSpellEntries`) à partir des classes
  // et de `source_class_id`, pour que ces tests couvrent la dérivation de
  // `requiresPreparation` et pas seulement son effet à l'écran.
  group('classes à sorts connus : lancer sans préparer', () {
    CharacterDetailClassRow cls(int id, String name, {bool primary = false}) =>
        CharacterDetailClassRow(
          classId: id,
          className: name,
          level: 3,
          isPrimary: primary,
          savingThrowProficiencies: const [],
          hitDie: 8,
        );
    final barde = cls(1, 'Barde', primary: true);
    final clerc = cls(2, 'Clerc');

    const spellRows = [
      {'id': 10, 'level': 0, 'school': ''},
      {'id': 11, 'level': 1, 'school': ''},
      {'id': 12, 'level': 1, 'school': ''},
      {'id': 13, 'level': 1, 'school': ''},
      {'id': 14, 'level': 1, 'school': ''},
    ];
    const names = {
      '10': 'Moquerie cruelle',
      '11': 'Charme-personne',
      '12': 'Héroïsme',
      '13': 'Soins',
      '14': 'Bénédiction',
    };
    // 11 : sort de Barde 'connu'. 12 : sort de Barde passé à 'préparé' par le
    // joueur (contournement de l'ancien défaut). 13/14 : sorts de Clerc.
    const statuses = {
      10: SpellStatus.known,
      11: SpellStatus.known,
      12: SpellStatus.prepared,
      13: SpellStatus.known,
      14: SpellStatus.prepared,
    };
    const slots = [CharacterSpellSlot(level: 1, total: 4, used: 0)];

    CharacterDetail detailFor(
      List<CharacterDetailClassRow> classes, {
      required Map<int, Set<int>> sources,
      Set<int> only = const {10, 11, 12, 13, 14},
    }) => _detail(
      classes: classes,
      abilityScores: const {'wis': 14},
      spellSlots: slots,
      spells: CharacterSpellRowMapper.toCharacterSpellEntries(
        [
          for (final row in spellRows)
            if (only.contains(row['id'])) row,
        ],
        names: names,
        descriptions: const {},
        statuses: {
          for (final entry in statuses.entries)
            if (only.contains(entry.key)) entry.key: entry.value,
        },
        classes: classes,
        sourceClassIds: sources,
      ),
    );

    testWidgets('Barde seul : ni carte de préparation, ni filtre, ni '
        'compteur, ni note, que des cadenas', (tester) async {
      await _pump(
        tester,
        detailFor(
          [barde],
          // 12 sans origine : un Barde seul n'a de toute façon rien à
          // préparer.
          sources: const {
            11: {1},
          },
          only: const {10, 11, 12},
        ),
      );

      expect(_preparedCard, findsNothing);
      expect(find.text('Tous'), findsNothing);
      expect(find.text('Préparés'), findsNothing);
      expect(find.text('Non préparés'), findsNothing);
      expect(
        find.byTooltip('Comment fonctionne la préparation des sorts ?'),
        findsNothing,
      );

      for (final name in ['Moquerie cruelle', 'Charme-personne', 'Héroïsme']) {
        expect(spellMarkerGlyph(tester, name), SheetGlyph.lock, reason: name);
        expect(spellToggleEnabled(tester, name), isNull, reason: name);
      }
      // Ordre alphabétique simple : plus de bloc "non préparés" en fin de
      // niveau.
      expect(
        tester.getTopLeft(find.text('Charme-personne')).dy,
        lessThan(tester.getTopLeft(find.text('Héroïsme')).dy),
      );
    });

    testWidgets('Barde seul, panneau "Infos" d\'un sort "connu" : "Lancer" '
        'actif, ni lien de préparation ni ligne de raison', (tester) async {
      final cast = <CharacterSpellEntry>[];
      final toggled = <CharacterSpellEntry>[];
      await _pump(
        tester,
        detailFor(
          [barde],
          sources: const {
            11: {1},
          },
          only: const {10, 11, 12},
        ),
        onCastSpell: (spell, _) => cast.add(spell),
        onTogglePrepared: toggled.add,
      );

      await tester.tap(find.text('Charme-personne'));
      await tester.pumpAndSettle();

      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text('Ne plus préparer'), findsNothing);
      expect(find.text(SpellCastBlockReason.unprepared.message), findsNothing);
      expect(
        find.text(SpellCastBlockReason.noSlotAvailable.message),
        findsNothing,
      );
      final button = tester.widget<SheetButton>(primarySheetButton('LANCER'));
      expect(button.onPressed, isNotNull);

      await tester.tap(primarySheetButton('LANCER'));
      await tester.pumpAndSettle();

      expect(cast.map((spell) => spell.name), ['Charme-personne']);
      expect(toggled, isEmpty);
    });

    testWidgets('Barde seul, sort déjà passé à "préparé" en base : lançable, '
        'sans bascule "Ne plus préparer"', (tester) async {
      await _pump(
        tester,
        detailFor([barde], sources: const {}, only: const {10, 11, 12}),
      );

      await tester.tap(find.text('Héroïsme'));
      await tester.pumpAndSettle();

      expect(find.text('Ne plus préparer'), findsNothing);
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(
        tester.widget<SheetButton>(primarySheetButton('LANCER')).onPressed,
        isNotNull,
      );
    });

    testWidgets('Barde seul sans emplacement : seule la raison "plus '
        'd\'emplacement" est affichée', (tester) async {
      final detail = detailFor([barde], sources: const {}, only: const {11})
          .copyWith(
            spellSlots: const [CharacterSpellSlot(level: 1, total: 4, used: 4)],
          );
      await _pump(tester, detail);

      await tester.tap(find.text('Charme-personne'));
      await tester.pumpAndSettle();

      expect(
        find.text(SpellCastBlockReason.noSlotAvailable.message),
        findsOneWidget,
      );
      expect(find.text(SpellCastBlockReason.unprepared.message), findsNothing);
    });

    const mixedSources = {
      11: {1},
      12: {1},
      13: {2},
      14: {2},
    };

    testWidgets('Barde + Clerc : la carte reste, le compteur ne compte que '
        'les sorts de Clerc, les sorts de Barde ont un cadenas', (
      tester,
    ) async {
      final detail = detailFor([barde, clerc], sources: mixedSources);
      await _pump(tester, detail);

      expect(_preparedCard, findsOneWidget);
      // Clerc niveau 3, Sag 14 : limite 5. Un seul sort compté
      // ("Bénédiction") : "Héroïsme" (Barde, 'préparé' en base) est exclu.
      expect(detail.preparedSpellCount, 1);
      expect(_count('1 / 5'), findsOneWidget);
      expect(spellMarkerGlyph(tester, 'Bénédiction'), SheetGlyph.bookmark);
      expect(spellMarkerGlyph(tester, 'Soins'), SheetGlyph.bookmarkOutline);
      expect(spellMarkerGlyph(tester, 'Charme-personne'), SheetGlyph.lock);
      expect(spellMarkerGlyph(tester, 'Héroïsme'), SheetGlyph.lock);
    });

    testWidgets('Barde + Clerc, filtre "Préparés" : les sorts de Barde sont '
        'rangés avec ce qui est lançable', (tester) async {
      await _pump(tester, detailFor([barde, clerc], sources: mixedSources));

      await tester.tap(find.text('Préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Charme-personne'), findsOneWidget);
      expect(find.text('Héroïsme'), findsOneWidget);
      expect(find.text('Bénédiction'), findsOneWidget);
      expect(find.text('Moquerie cruelle'), findsOneWidget);
      expect(find.text('Soins'), findsNothing);

      await tester.tap(find.text('Non préparés'));
      await tester.pumpAndSettle();

      expect(find.text('Soins'), findsOneWidget);
      expect(find.text('Charme-personne'), findsNothing);
      expect(find.text('Héroïsme'), findsNothing);
      expect(find.text('Bénédiction'), findsNothing);
    });

    testWidgets('Barde + Clerc, panneau "Infos" : sort de Barde lançable '
        'sans bascule', (tester) async {
      await _pump(tester, detailFor([barde, clerc], sources: mixedSources));

      await tester.tap(find.text('Charme-personne'));
      await tester.pumpAndSettle();
      expect(find.text('Préparer ce sort'), findsNothing);
      expect(find.text(SpellCastBlockReason.unprepared.message), findsNothing);
      expect(
        tester.widget<SheetButton>(primarySheetButton('LANCER')).onPressed,
        isNotNull,
      );
    });

    testWidgets('Barde + Clerc, panneau "Infos" : sort de Clerc "connu" '
        'toujours à préparer', (tester) async {
      await _pump(tester, detailFor([barde, clerc], sources: mixedSources));

      // Les cartes du haut poussent la ligne hors écran.
      await tester.ensureVisible(find.text('Soins'));
      await tester.pump();
      await tester.tap(find.text('Soins'));
      await tester.pumpAndSettle();
      expect(find.text('Préparer ce sort'), findsOneWidget);
      expect(
        find.text(SpellCastBlockReason.unprepared.message),
        findsOneWidget,
      );
      expect(
        tester.widget<SheetButton>(primarySheetButton('LANCER')).onPressed,
        isNull,
      );
    });

    testWidgets('Barde + Clerc, sort sans origine connue : à préparer '
        '(comportement antérieur conservé)', (tester) async {
      await _pump(tester, detailFor([barde, clerc], sources: const {}));

      // 11 et 13 'connu' : tous deux à préparer faute d'origine.
      for (final name in ['Charme-personne', 'Soins']) {
        expect(
          spellMarkerGlyph(tester, name),
          SheetGlyph.bookmarkOutline,
          reason: name,
        );
      }
    });
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement. Les
    // libellés de groupe de niveau ("Sorts mineurs"/"Niveau N",
    // `SpellsByLevelGrouper.labelFor`, domain sans `BuildContext`) restent en
    // français, hors périmètre de ce lot — voir le registre de dette
    // technique (D146).
    testWidgets('état vide en anglais', (tester) async {
      await _pump(tester, _detail(), locale: const Locale('en'));

      expect(find.text('No spells'), findsOneWidget);
      expect(
        find.textContaining("No spell on this sheet yet."),
        findsOneWidget,
      );
    });

    testWidgets('état "classe non lanceuse" en anglais', (tester) async {
      await _pump(
        tester,
        _detail(
          classes: const [
            CharacterDetailClassRow(
              classId: 2,
              className: 'Guerrier',
              level: 1,
              isPrimary: true,
              savingThrowProficiencies: [],
              hitDie: 10,
            ),
          ],
        ),
        locale: const Locale('en'),
      );

      expect(find.text("This character doesn't cast spells."), findsOneWidget);
    });

    testWidgets(
      'tuiles, emplacements, carte de préparation et recherche en anglais',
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
              CharacterSpellEntry(
                id: 2,
                name: 'Bouclier',
                level: 1,
                school: 'Abjuration',
                status: SpellStatus.known,
              ),
            ],
            spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
          ),
          openSearch: true,
          locale: const Locale('en'),
        );

        expect(find.text('Search for a spell'), findsOneWidget);
        for (final text in [
          'ATTACK',
          'SAVE DC',
          'ABILITY',
          'SLOTS',
          'always ready',
          '2 slots',
        ]) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        expect(_count('0 / 1'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'zzzzz');
        await tester.pumpAndSettle();

        expect(find.text('No spell for “zzzzz”.'), findsOneWidget);
      },
    );
  });
}
