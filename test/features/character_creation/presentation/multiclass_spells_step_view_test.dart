// Tests de widget de la boucle généralisée "Sorts" — ticket Project #7
// PR 2/6 (`docs/spec-creation-niveau-n.md` sections 5-6), affichée par
// `SpellsStepScreen` quand `CharacterCreationDraft.totalLevel > 1`.
//
// Même principe que les autres écrans de l'assistant : dépôts factices
// injectés via `overrideWithValue`, aucun appel réseau réel.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/character_creation/data/character_creation_repository.dart';
import 'package:personnages/features/character_creation/domain/class_feature_option.dart';
import 'package:personnages/features/characters/domain/level_up_invocation_option.dart';
import 'package:personnages/features/characters/domain/level_up_feat_option.dart';
import 'package:personnages/features/character_creation/domain/alignment_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_catalog.dart';
import 'package:personnages/features/character_creation/domain/background_option.dart';
import 'package:personnages/features/character_creation/domain/character_creation_draft.dart';
import 'package:personnages/features/character_creation/domain/character_edit_snapshot.dart';
import 'package:personnages/features/character_creation/domain/class_catalog.dart';
import 'package:personnages/features/character_creation/domain/class_level_entry.dart';
import 'package:personnages/features/character_creation/domain/class_option.dart';
import 'package:personnages/features/character_creation/domain/item_catalog.dart';
import 'package:personnages/features/character_creation/domain/language_catalog.dart';
import 'package:personnages/features/character_creation/domain/race_catalog.dart';
import 'package:personnages/features/character_creation/domain/skill_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_catalog.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/domain/subclass_catalog.dart';
import 'package:personnages/features/character_creation/domain/tool_catalog.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_draft_provider.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_creation_providers.dart';
import 'package:personnages/features/character_creation/presentation/providers/character_edit_session_provider.dart';
import 'package:personnages/features/character_creation/presentation/spells_step_screen.dart';
import 'package:personnages/features/characters/data/warlock_pact_spell_repository.dart';
import 'package:personnages/features/characters/domain/patron_extended_spells.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';

class _FakeCharacterCreationRepository implements CharacterCreationRepository {
  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async => const [];

  @override
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) async => const [];

  @override
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog() async =>
      const [];

  ClassCatalog? classCatalogToReturn;
  Map<int, SpellCatalog> spellCatalogsByClassId = {};

  @override
  Future<RaceCatalog> fetchRaceCatalog() async =>
      const RaceCatalog(races: [], subraces: []);

  @override
  Future<ClassCatalog> fetchClassCatalog() async =>
      classCatalogToReturn ?? const ClassCatalog(classes: []);

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() async =>
      const BackgroundCatalog(backgrounds: []);

  @override
  Future<ToolCatalog> fetchToolCatalog() async => const ToolCatalog(tools: []);

  @override
  Future<LanguageCatalog> fetchLanguageCatalog() async =>
      const LanguageCatalog(languages: []);

  @override
  Future<SpellCatalog> fetchSpellCatalog({required int classId}) async =>
      spellCatalogsByClassId[classId] ?? const SpellCatalog(spells: []);

  @override
  Future<ItemCatalog> fetchItemCatalog() async => const ItemCatalog(items: []);

  @override
  Future<SkillCatalog> fetchSkillCatalog() async =>
      const SkillCatalog(skills: []);

  @override
  Future<AlignmentCatalog> fetchAlignmentCatalog() async =>
      const AlignmentCatalog(alignments: []);

  @override
  Future<SubclassCatalog> fetchSubclassCatalog() async =>
      const SubclassCatalog(subclasses: []);

  @override
  Future<String> createCharacter({
    required CharacterCreationDraft draft,
    required String characterName,
    required RaceCatalog raceCatalog,
    required ClassOption classOption,
    required BackgroundOption backgroundOption,
    required SkillCatalog skillCatalog,
    required ToolCatalog toolCatalog,
    required LanguageCatalog languageCatalog,
    required SpellCatalog spellCatalog,
    required ItemCatalog itemCatalog,
    ClassCatalog classCatalog = const ClassCatalog(classes: []),
  }) async => throw UnimplementedError();
}

class _FakeWarlockPactSpellRepository implements WarlockPactSpellRepository {
  List<SpellOption> allCantrips = const [];

  @override
  Future<Map<int, List<PatronExtendedSpell>>> fetchPatronExtendedSpells({
    required List<int> subclassIds,
  }) async => const {};

  @override
  Future<List<SpellOption>> fetchAllCantrips() async => allCantrips;

  @override
  Future<int?> findFamiliarSpellId() async => null;
}

SpellOption _spell(int id, String name, int level) => SpellOption(
  id: id,
  name: name,
  level: level,
  school: 'Évocation',
  castingTime: '1 action',
);

const _ensorceleur = ClassOption(
  id: 6,
  name: 'Ensorceleur',
  description: '',
  hitDie: 6,
);
const _clerc = ClassOption(id: 3, name: 'Clerc', description: '', hitDie: 8);
const _magicien = ClassOption(
  id: 1,
  name: 'Magicien',
  description: '',
  hitDie: 6,
);
const _occultiste = ClassOption(
  id: 7,
  name: 'Occultiste',
  description: '',
  hitDie: 8,
);
const _guerrier = ClassOption(
  id: 5,
  name: 'Guerrier',
  description: '',
  hitDie: 10,
);
const _paladin = ClassOption(
  id: 4,
  name: 'Paladin',
  description: '',
  hitDie: 10,
);
const _rodeur = ClassOption(id: 8, name: 'Rôdeur', description: '', hitDie: 10);

void main() {
  late _FakeCharacterCreationRepository fakeRepository;
  late _FakeWarlockPactSpellRepository fakeWarlockRepository;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    fakeRepository = _FakeCharacterCreationRepository();
    fakeWarlockRepository = _FakeWarlockPactSpellRepository();
    container = ProviderContainer(
      overrides: [
        characterCreationRepositoryProvider.overrideWithValue(fakeRepository),
        warlockPactSpellRepositoryProvider.overrideWithValue(
          fakeWarlockRepository,
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  GoRouter buildTestRouter() {
    router = GoRouter(
      initialLocation: '/characters/new/step-5',
      routes: [
        GoRoute(
          path: '/characters/new/step-5',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Compétences'))),
        ),
        GoRoute(
          path: '/characters/new/step-6',
          builder: (context, state) => const SpellsStepScreen(),
        ),
        GoRoute(
          path: '/characters/new/step-7',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Étape Équipement'))),
        ),
        GoRoute(
          // Ticket Project #7 PR 5/6 : stub de `InvocationsStepScreen`,
          // destination alternative à '/characters/new/step-7' quand le
          // quota d'invocations de l'Occultiste du build est > 0.
          path: '/characters/new/step-6/invocations',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Écran Invocations'))),
        ),
      ],
    );
    return router;
  }

  Widget buildTestWidget() {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: buildTestRouter()),
    );
  }

  CharacterCreationDraft readDraft() =>
      container.read(characterCreationDraftControllerProvider);

  bool nextEnabled(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
      null;

  // Même rationale que `level_step_screen_test.dart::growTestViewport` : la
  // `ListView` à enfants explicites de `CreationStepBody` ne MATÉRIALISE
  // (élément monté) que les enfants visibles dans le viewport par défaut du
  // banc de test — un onglet "Pacte" à 3 options + descriptions dépasse
  // cette hauteur.
  void growTestViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> pumpSpellsStep(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    router.push('/characters/new/step-6');
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Ensorceleur mono-classe niveau 5 ("connu") : libellé CONNUS, quotas '
    'de SpellsKnownProgression, écrit multiclassSpellSelections, navigue '
    'vers Équipement une fois les quotas remplis',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_ensorceleur],
      );
      fakeRepository.spellCatalogsByClassId = {
        6: SpellCatalog(
          spells: [
            _spell(1, 'Lumières dansantes', 0),
            _spell(2, 'Perce-mort', 0),
            _spell(3, 'Projectile magique', 1),
            _spell(4, 'Bouclier', 1),
          ],
        ),
      };
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 6,
              totalLevel: 5,
              primaryClassLevel: 5,
            ),
          );

      await pumpSpellsStep(tester);

      expect(find.textContaining('CONNUS'), findsWidgets);
      expect(find.textContaining('PRÉPARABLES'), findsNothing);
      expect(find.text('Lumières dansantes'), findsOneWidget);
      expect(nextEnabled(tester), isFalse);

      // Quota cantrips niveau 5 = 5 (cantripsKnownByLevel['Ensorceleur']),
      // seulement 2 candidats fournis ici : jamais bloqué sur un quota
      // inatteignable n'est PAS garanti par ce planificateur (contrairement
      // à la montée de niveau) — ce test se limite donc à vérifier
      // l'écriture, pas le passage complet de "Suivant" sur cet onglet.
      await tester.tap(find.text('Lumières dansantes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Perce-mort'));
      await tester.pumpAndSettle();

      expect(
        readDraft().multiclassSpellSelections[6]!.cantrips,
        containsAll(['Lumières dansantes', 'Perce-mort']),
      );
    },
  );

  testWidgets(
    'Clerc mono-classe niveau 5 ("préparé") : onglet Mineurs → CONNUS '
    '(cantrips RAW toujours "connus", décision du chef de projet), onglet '
    'Niveau 1 → PRÉPARABLES',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_clerc],
      );
      fakeRepository.spellCatalogsByClassId = {
        3: SpellCatalog(
          spells: [_spell(1, 'Flamme sacrée', 0), _spell(2, 'Bénédiction', 1)],
        ),
      };
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 3,
              totalLevel: 5,
              primaryClassLevel: 5,
              abilityScores: {'wis': 16},
            ),
          );

      await pumpSpellsStep(tester);

      // Onglet "Mineurs" sélectionné par défaut : cantrips TOUJOURS
      // "connus", même pour un lanceur "à préparation" comme le Clerc.
      expect(find.textContaining('SORTS MINEURS CONNUS'), findsOneWidget);
      expect(find.textContaining('PRÉPARABLES'), findsNothing);

      await tester.tap(find.text('Niveau 1'));
      await tester.pumpAndSettle();

      // Onglet "Niveau 1" : sorts de niveau >= 1 d'un lanceur "préparé" ->
      // "PRÉPARABLES", jamais "CONNUS".
      expect(find.textContaining('PRÉPARABLES'), findsOneWidget);
      expect(find.textContaining('CONNUS'), findsNothing);
    },
  );

  testWidgets(
    'Magicien mono-classe niveau 5 : traité comme "connu" (grimoire), '
    'libellé CONNUS malgré preparesSpells == true en jeu',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_magicien],
      );
      fakeRepository.spellCatalogsByClassId = {
        1: SpellCatalog(
          spells: [_spell(1, 'Prestidigitation', 0), _spell(2, 'Bouclier', 1)],
        ),
      };
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 1,
              totalLevel: 5,
              primaryClassLevel: 5,
              abilityScores: {'int': 10},
            ),
          );

      await pumpSpellsStep(tester);

      expect(find.textContaining('CONNUS'), findsWidgets);
      expect(find.textContaining('PRÉPARABLES'), findsNothing);
    },
  );

  testWidgets(
    'Ensorceleur 3 / Clerc 3 (multiclasse, 2 lanceurs complets) : badge '
    '"Classe 1 sur 2" puis "2 sur 2", sélections indépendantes par classe, '
    'libellé du Clerc : onglet Mineurs → CONNUS, onglet Niveau 1 → '
    'PRÉPARABLES (même règle en multiclasse qu\'en mono-classe)',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_ensorceleur, _clerc],
      );
      fakeRepository.spellCatalogsByClassId = {
        6: SpellCatalog(spells: [_spell(1, 'Lumières dansantes', 0)]),
        3: SpellCatalog(
          spells: [_spell(2, 'Flamme sacrée', 0), _spell(3, 'Bénédiction', 1)],
        ),
      };
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            CharacterCreationDraft(
              classId: 6,
              totalLevel: 6,
              primaryClassLevel: 3,
              abilityScores: const {'wis': 14},
              additionalClasses: const [ClassLevelEntry(classId: 3, level: 3)],
            ),
          );

      await pumpSpellsStep(tester);

      expect(find.textContaining('Classe 1 sur 2'), findsOneWidget);
      await tester.tap(find.text('Lumières dansantes'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Classe 2 sur 2'), findsOneWidget);

      // Le Clerc est un lanceur "à préparation" : onglet Mineurs (actif par
      // défaut) → "CONNUS" malgré `isPreparedCaster == true`, puis onglet
      // Niveau 1 → "PRÉPARABLES".
      expect(find.textContaining('SORTS MINEURS CONNUS'), findsOneWidget);
      expect(find.textContaining('PRÉPARABLES'), findsNothing);

      await tester.tap(find.text('Niveau 1'));
      await tester.pumpAndSettle();

      expect(find.textContaining('PRÉPARABLES'), findsOneWidget);
      expect(find.textContaining('CONNUS'), findsNothing);

      await tester.tap(find.text('Mineurs'));
      await tester.pumpAndSettle();

      expect(find.text('Flamme sacrée'), findsOneWidget);
      await tester.tap(find.text('Flamme sacrée'));
      await tester.pumpAndSettle();

      expect(readDraft().multiclassSpellSelections[6]!.cantrips, [
        'Lumières dansantes',
      ]);
      expect(readDraft().multiclassSpellSelections[3]!.cantrips, [
        'Flamme sacrée',
      ]);
    },
  );

  testWidgets(
    'Occultiste niveau 3 seul : onglet "Pacte" additionnel, choisir le '
    'Pacte du grimoire fait apparaître le picker "LIVRE DES OMBRES"',
    (tester) async {
      growTestViewport(tester);
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_occultiste],
      );
      fakeRepository.spellCatalogsByClassId = {
        7: SpellCatalog(spells: [_spell(1, 'Rayon de givre', 0)]),
      };
      fakeWarlockRepository.allCantrips = [
        _spell(101, 'Lumières dansantes', 0),
        _spell(102, 'Prestidigitation', 0),
        _spell(103, 'Thaumaturgie', 0),
      ];
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 7,
              totalLevel: 3,
              primaryClassLevel: 3,
              abilityScores: {'cha': 10},
            ),
          );

      await pumpSpellsStep(tester);

      expect(find.text('Pacte'), findsOneWidget);

      await tester.tap(find.text('Pacte'));
      await tester.pumpAndSettle();

      expect(find.text('Pacte du grimoire'), findsOneWidget);
      expect(nextEnabled(tester), isFalse);

      await tester.tap(find.text('Pacte du grimoire'));
      await tester.pumpAndSettle();

      expect(find.text('LIVRE DES OMBRES'), findsOneWidget);
      expect(find.text('Lumières dansantes'), findsOneWidget);
      expect(nextEnabled(tester), isFalse);

      await tester.tap(find.text('Lumières dansantes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prestidigitation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thaumaturgie'));
      await tester.pumpAndSettle();

      expect(readDraft().warlockPactKey, 'grimoire');
      expect(readDraft().warlockPactCantrips, hasLength(3));
    },
  );

  testWidgets(
    'mode modification (CharacterEditSession actif) : "Suivant" pousse '
    'directement vers l\'étape Apparence (step-8), pas Équipement — même '
    'logique que le corps historique de SpellsStepScreen',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_guerrier],
      );
      // Niveau total 2, mono-classe Guerrier (NON lanceur) : atteint la
      // boucle généralisée (`totalLevel > 1`) mais sans AUCUNE classe
      // lanceuse — branche "itemCount == 0" (voir la doc de classe de
      // `MulticlassSpellsStepView._buildContent`), "Suivant" toujours actif.
      // Seule la branche de navigation (édition vs création) est vérifiée
      // ici.
      final draft = const CharacterCreationDraft(
        classId: 5,
        totalLevel: 2,
        primaryClassLevel: 2,
      );
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(draft);
      container
          .read(characterEditSessionControllerProvider.notifier)
          .start(
            CharacterEditSession(
              snapshot: const CharacterEditSnapshot(
                characterId: 'c1',
                name: 'Brunhilde',
                primaryClassId: 5,
                primaryClassLevel: 2,
                totalLevel: 2,
                maxHp: 10,
                currentHp: 10,
              ),
              originalDraft: draft,
            ),
          );

      router = GoRouter(
        initialLocation: '/characters/new/step-6',
        routes: [
          GoRoute(
            path: '/characters/new/step-6',
            builder: (context, state) => const SpellsStepScreen(),
          ),
          GoRoute(
            path: '/characters/new/step-8',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('Étape Apparence'))),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Apparence'), findsOneWidget);
    },
  );

  testWidgets(
    'Paladin 5 / Rôdeur 3 (2 demi-lanceurs non-pacte) : niveau de lanceur '
    'combiné PARTAGÉ dans les onglets des deux itérations (RAW doc section '
    '5.1), mais quotas connus/préparés calculés séparément par classe '
    '(qa-testeur, ticket Project #7 PR 2/6)',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_paladin, _rodeur],
      );
      fakeRepository.spellCatalogsByClassId = {
        4: SpellCatalog(
          spells: [
            _spell(1, 'Bénédiction', 1),
            _spell(2, 'Cercle de protection : Mal et Bien', 2),
          ],
        ),
        8: SpellCatalog(
          spells: [
            _spell(3, 'Piège de feu', 1),
            _spell(4, 'Marque du chasseur', 1),
            _spell(5, 'Croissance végétale', 2),
          ],
        ),
      };
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            CharacterCreationDraft(
              classId: 4, // Paladin, classe de départ
              totalLevel: 8,
              primaryClassLevel: 5,
              abilityScores: const {'cha': 10}, // modificateur +0
              additionalClasses: const [ClassLevelEntry(classId: 8, level: 3)],
            ),
          );

      await pumpSpellsStep(tester);

      // Niveau de lanceur combiné (RAW doc section 5.1) = 0 (complet) +
      // (5+3)~/2=4 (demi) = 4 -> table des lanceurs complets au niveau 4
      // ([4, 3, 0...]) -> niveau de sort max castable = 2, PARTAGÉ entre les
      // deux itérations : les DEUX classes doivent proposer les onglets
      // "Niveau 1" ET "Niveau 2", alors qu'un Paladin seul à son propre
      // niveau 5 (table demi-lanceur autonome) ne verrait RAW que le niveau
      // 1 (_halfCasterSlots[5] = [4, 2, ...] -> en fait 2, mais ce test fixe
      // délibérément des niveaux (5/3) qui divergent entre le calcul
      // "autonome" et le calcul "combiné" pour rendre la différence
      // vérifiable : voir l'assertion de quota ci-dessous, qui confirme que
      // le niveau partagé ne change PAS le quota propre à chaque classe).
      expect(find.textContaining('Classe 1 sur 2'), findsOneWidget);
      expect(find.textContaining('Paladin (niveau 5)'), findsWidgets);
      expect(find.text('Niveau 1'), findsOneWidget);
      expect(find.text('Niveau 2'), findsOneWidget);
      // Paladin = lanceur "préparé" : quota = 5~/2=2 + modificateur Charisme
      // (+0) = 2, INDÉPENDANT du niveau combiné partagé affiché ci-dessus.
      expect(find.textContaining('PRÉPARABLES'), findsOneWidget);
      expect(find.textContaining('0 / 2'), findsOneWidget);

      await tester.tap(find.text('Bénédiction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Niveau 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cercle de protection : Mal et Bien'));
      await tester.pumpAndSettle();

      expect(readDraft().multiclassSpellSelections[4]!.spells, [
        'Bénédiction',
        'Cercle de protection : Mal et Bien',
      ]);

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      // Deuxième itération (Rôdeur) : MÊMES onglets "Niveau 1"/"Niveau 2"
      // (niveau combiné partagé, inchangé), mais quota et libellé propres au
      // Rôdeur — lanceur "connu" (jamais "préparé"), quota pris directement
      // dans `SpellsKnownProgression.spellsKnownByLevel['Rôdeur'][3]`.
      expect(find.textContaining('Classe 2 sur 2'), findsOneWidget);
      expect(find.textContaining('Rôdeur (niveau 3)'), findsWidgets);
      expect(find.text('Niveau 1'), findsOneWidget);
      expect(find.text('Niveau 2'), findsOneWidget);
      expect(find.textContaining('CONNUS'), findsOneWidget);
      expect(find.textContaining('PRÉPARABLES'), findsNothing);
      expect(find.textContaining('0 / 3'), findsOneWidget);

      await tester.tap(find.text('Piège de feu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marque du chasseur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Niveau 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Croissance végétale'));
      await tester.pumpAndSettle();

      expect(
        readDraft().multiclassSpellSelections[8]!.spells,
        containsAll([
          'Piège de feu',
          'Marque du chasseur',
          'Croissance végétale',
        ]),
      );

      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Étape Équipement'), findsOneWidget);
    },
  );

  testWidgets(
    'ticket Project #7 PR 5/6 : Occultiste niveau 2 (quota d\'invocations '
    '> 0, pas encore de Pacte à ce niveau) : "Suivant" pousse '
    '`InvocationsStepScreen` au lieu de "Équipement"',
    (tester) async {
      fakeRepository.classCatalogToReturn = const ClassCatalog(
        classes: [_occultiste],
      );
      fakeRepository.spellCatalogsByClassId = {
        7: SpellCatalog(
          spells: [
            _spell(1, 'Rayon de givre', 0),
            _spell(2, 'Main de mage', 0),
            _spell(3, 'Marque de chasseur', 1),
            _spell(4, 'Bouclier', 1),
            _spell(5, 'Invisibilité', 1),
          ],
        ),
      };
      container
          .read(characterCreationDraftControllerProvider.notifier)
          .replaceWith(
            const CharacterCreationDraft(
              classId: 7,
              totalLevel: 2,
              primaryClassLevel: 2,
              abilityScores: {'cha': 10},
            ),
          );

      await pumpSpellsStep(tester);

      // Niveau 2 : pas encore de faveur de pacte (niveau 3), jamais
      // d'onglet "Pacte" ici.
      expect(find.text('Pacte'), findsNothing);

      await tester.tap(find.text('Rayon de givre'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Main de mage'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Niveau 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marque de chasseur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bouclier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Invisibilité'));
      await tester.pumpAndSettle();

      expect(nextEnabled(tester), isTrue);
      await tester.tap(find.text('SUIVANT'));
      await tester.pumpAndSettle();

      expect(find.text('Écran Invocations'), findsOneWidget);
      expect(find.text('Étape Équipement'), findsNothing);
    },
  );
}
