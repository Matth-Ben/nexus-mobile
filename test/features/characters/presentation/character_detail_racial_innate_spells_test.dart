// Tests de widget des sorts innés raciaux du Tieffelin sur la fiche (ticket
// Nexus #384) : lancer avec emplacement des sorts du Legs fiélon 2024 (route
// « emplacement » + route gratuite 1/repos long), repli sur la seule route
// gratuite sans emplacement, mention « lancé comme un sort de niveau 2 »,
// DD racial (jamais celui de la classe) et choix de la caractéristique
// d'incantation raciale depuis l'onglet « Sorts ».

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/data/racial_spellcasting_ability_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _rayId = 20;
const _rebukeId = 21;

/// Rayon empoisonné (Legs fiélon 2024, Abyssal, niveau 3) : lançable aussi
/// avec un emplacement.
CharacterSpellEntry _ray({int spent = 0}) => CharacterSpellEntry(
  id: _rayId,
  name: 'Rayon empoisonné',
  level: 1,
  school: 'Nécromancie',
  status: SpellStatus.innate,
  innateUsesSpent: spent,
  racialInnate: const RacialInnateSpellTraits(
    castableWithSlot: true,
    fromLineage: true,
    abilityRule: 'int|wis|cha',
    spellcasting: InnateSpellcasting(
      abilityKey: 'wis',
      attackBonus: 5,
      saveDc: 13,
    ),
  ),
);

/// Le même sort, aussi présent dans la liste de la classe (double route D43).
CharacterSpellEntry _dualRouteRay(SpellStatus status) => CharacterSpellEntry(
  id: _rayId,
  name: 'Rayon empoisonné',
  level: 1,
  school: 'Nécromancie',
  status: status,
  hasInnateRoute: true,
  sourceClassIds: const {1},
  racialInnate: _ray().racialInnate,
);

/// Représailles infernales du legs 2014 : lancé comme un sort de niveau 2.
const _rebuke = CharacterSpellEntry(
  id: _rebukeId,
  name: 'Représailles infernales',
  level: 1,
  school: 'Évocation',
  status: SpellStatus.innate,
  racialInnate: RacialInnateSpellTraits(
    castAtSpellLevel: 2,
    fromLineage: true,
    abilityRule: 'cha',
    spellcasting: InnateSpellcasting(
      abilityKey: 'cha',
      attackBonus: 5,
      saveDc: 13,
    ),
  ),
);

CharacterDetail _detail({
  List<CharacterSpellEntry>? spells,
  List<CharacterSpellSlot> spellSlots = const [
    CharacterSpellSlot(level: 1, total: 2, used: 0),
    CharacterSpellSlot(level: 2, total: 1, used: 0),
  ],
  CharacterSpellSlot? pactSlot,
  String edition = '2024',
  String? racialAbility,
  List<String> racialOptions = const [],
}) => CharacterDetail(
  id: '1',
  name: 'Test',
  edition: edition,
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 6,
      className: 'Magicien',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 20,
  maxHp: 20,
  temporaryHp: 0,
  abilityScores: const {'int': 18, 'wis': 16, 'cha': 16},
  spells: spells ?? [_ray()],
  spellSlots: spellSlots,
  pactSpellSlot: pactSlot,
  racialSpellcastingAbility: racialAbility,
  racialSpellcastingAbilityOptions: racialOptions,
);

class _FakeRepository implements CharacterRepository {
  _FakeRepository(this.current);

  CharacterDetail current;
  int fetchCount = 0;
  final innateCalls = <({int spellId, int usesSpent})>[];
  final castCalls = <({int slotLevel, int slotsUsed})>[];
  final castPactFlags = <bool>[];
  WriteOutcome castOutcome = WriteOutcome.synced;

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    fetchCount++;
    return current;
  }

  @override
  Future<WriteOutcome> setInnateSpellUsesSpent({
    required String characterId,
    required int spellId,
    required int usesSpent,
  }) async {
    innateCalls.add((spellId: spellId, usesSpent: usesSpent));
    return WriteOutcome.synced;
  }

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) async {
    castCalls.add((slotLevel: slotLevel, slotsUsed: slotsUsed));
    castPactFlags.add(isPactSlot);
    return castOutcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _FakeAbilityRepository implements RacialSpellcastingAbilityRepository {
  RacialSpellcastingAbilityWriteResult result =
      RacialSpellcastingAbilityWriteResult.saved;
  final calls = <String>[];

  @override
  Future<RacialSpellcastingAbilityWriteResult> setAbility({
    required String characterId,
    required String abilityKey,
  }) async {
    calls.add(abilityKey);
    return result;
  }
}

Future<(_FakeRepository, _FakeAbilityRepository)> _pump(
  WidgetTester tester,
  CharacterDetail detail,
) async {
  final repository = _FakeRepository(detail);
  final abilityRepository = _FakeAbilityRepository();
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        characterRepositoryProvider.overrideWithValue(repository),
        racialSpellcastingAbilityRepositoryProvider.overrideWithValue(
          abilityRepository,
        ),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routerConfig: GoRouter(
          initialLocation: '/characters/1',
          routes: [
            GoRoute(
              path: '/characters/:id',
              builder: (context, state) => CharacterDetailScreen(
                characterId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('SORTS'));
  await tester.pumpAndSettle();
  return (repository, abilityRepository);
}

Finder get _castButton => find.widgetWithText(PrimaryButton, 'LANCER');
Finder get _castInnateButton =>
    find.widgetWithText(SecondaryButton, 'LANCER (SORT INNÉ)');

void main() {
  group('Legs fiélon 2024 : lancer avec emplacement', () {
    testWidgets('le panneau propose les deux routes ; « Lancer » choisit un '
        'emplacement (niveau 1 ou plus) sans dépenser l\'usage gratuit', (
      tester,
    ) async {
      final (repository, _) = await _pump(tester, _detail());

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(_castButton, findsOneWidget);
      expect(_castInnateButton, findsOneWidget);
      expect(
        find.text(
          'Peut aussi se lancer avec un emplacement de niveau 1 ou plus',
        ),
        findsOneWidget,
      );

      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      // Deux niveaux éligibles : sheet de choix, comme un sort préparé.
      expect(
        find.text("Choisissez le niveau d'emplacement à utiliser."),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.castCalls, [(slotLevel: 1, slotsUsed: 1)]);
      expect(repository.innateCalls, isEmpty);
    });

    testWidgets('« Lancer (sort inné) » dépense l\'usage 1/repos long sans '
        'emplacement', (tester) async {
      final (repository, _) = await _pump(tester, _detail());

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      await tester.tap(_castInnateButton);
      await tester.pumpAndSettle();
      // Confirmation (décision du 09/10/2026), par-dessus le panneau.
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.innateCalls, [(spellId: _rayId, usesSpent: 1)]);
      expect(repository.castCalls, isEmpty);
    });

    testWidgets('usage gratuit épuisé : la route « emplacement » reste '
        'disponible', (tester) async {
      final (repository, _) = await _pump(
        tester,
        _detail(spells: [_ray(spent: 1)]),
      );

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      final castInnate = tester.widget<SecondaryButton>(_castInnateButton);
      expect(castInnate.onPressed, isNull);
      expect(
        find.text('Déjà utilisé : disponible après un repos long.'),
        findsOneWidget,
      );

      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();
      expect(repository.castCalls, hasLength(1));
    });

    testWidgets('aucun emplacement : seule la route 1/repos long reste '
        '(un seul bouton « Lancer », confirmation, usage dépensé)', (
      tester,
    ) async {
      final (repository, _) = await _pump(
        tester,
        _detail(spellSlots: const []),
      );

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(_castInnateButton, findsNothing);
      expect(
        find.textContaining('Peut aussi se lancer avec un emplacement'),
        findsNothing,
      );

      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();
      expect(repository.innateCalls, [(spellId: _rayId, usesSpent: 1)]);
      expect(repository.castCalls, isEmpty);
    });

    testWidgets('emplacements seulement de niveau inférieur au sort : seule '
        'la route gratuite reste', (tester) async {
      await _pump(
        tester,
        _detail(
          spells: [
            const CharacterSpellEntry(
              id: 22,
              name: 'Immobilisation de personne',
              level: 2,
              school: 'Enchantement',
              status: SpellStatus.innate,
              racialInnate: RacialInnateSpellTraits(castableWithSlot: true),
            ),
          ],
          spellSlots: const [CharacterSpellSlot(level: 1, total: 4, used: 0)],
        ),
      );

      await tester.tap(find.text('Immobilisation de personne'));
      await tester.pumpAndSettle();
      expect(_castInnateButton, findsNothing);
    });
  });

  group('routes complémentaires (retour QA)', () {
    testWidgets('double route classe + inné (D43) avec castable_with_slot : '
        'un seul « LANCER » et un seul « LANCER (SORT INNÉ) », sans mention '
        'de route avec emplacement', (tester) async {
      await _pump(
        tester,
        _detail(
          spells: const [
            CharacterSpellEntry(
              id: _rayId,
              name: 'Rayon empoisonné',
              level: 1,
              school: 'Nécromancie',
              status: SpellStatus.prepared,
              hasInnateRoute: true,
              sourceClassIds: {1},
              racialInnate: RacialInnateSpellTraits(castableWithSlot: true),
            ),
          ],
        ),
      );

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(_castButton, findsOneWidget);
      expect(_castInnateButton, findsOneWidget);
      expect(
        find.textContaining('Peut aussi se lancer avec un emplacement'),
        findsNothing,
      );
    });

    testWidgets('sort du legs connu mais NON préparé par le Magicien : '
        'lançable avec un emplacement, au seul DD racial (ticket Nexus '
        '#403)', (tester) async {
      final (repository, _) = await _pump(
        tester,
        _detail(spells: [_dualRouteRay(SpellStatus.known)]),
      );

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(_castButton, findsOneWidget);
      expect(_castInnateButton, findsOneWidget);
      expect(tester.widget<PrimaryButton>(_castButton).onPressed, isNotNull);
      expect(find.textContaining('Sort non préparé'), findsNothing);
      expect(
        find.text(
          'Peut aussi se lancer avec un emplacement de niveau 1 ou plus',
        ),
        findsOneWidget,
      );
      expect(find.text('Sagesse · DD 13'), findsOneWidget);
      expect(find.textContaining('Intelligence · DD'), findsNothing);

      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.castCalls, [(slotLevel: 1, slotsUsed: 1)]);
      expect(repository.innateCalls, isEmpty);
    });

    testWidgets('même sort préparé par le Magicien : inchangé, DD de classe '
        'et DD racial', (tester) async {
      await _pump(
        tester,
        _detail(spells: [_dualRouteRay(SpellStatus.prepared)]),
      );

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(_castButton, findsOneWidget);
      expect(_castInnateButton, findsOneWidget);
      expect(
        find.textContaining('Peut aussi se lancer avec un emplacement'),
        findsNothing,
      );
      expect(find.textContaining('Intelligence · DD'), findsOneWidget);
      expect(find.text('Sagesse · DD 13 (sort inné)'), findsOneWidget);
    });

    testWidgets("lancer avec emplacement mis en file (hors ligne) : l'usage "
        "gratuit n'est pas dépensé", (tester) async {
      final (repository, _) = await _pump(tester, _detail());
      repository.castOutcome = WriteOutcome.queued;

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.castCalls, [(slotLevel: 1, slotsUsed: 1)]);
      expect(repository.innateCalls, isEmpty);
      expect(find.text('Épuisé'), findsNothing);
    });

    testWidgets('Représailles infernales (legs 2014) avec emplacements : un '
        'seul bouton, aucune route avec emplacement, usage dépensé', (
      tester,
    ) async {
      final (repository, _) = await _pump(
        tester,
        _detail(edition: '2014', spells: const [_rebuke]),
      );

      await tester.tap(find.text('Représailles infernales'));
      await tester.pumpAndSettle();
      expect(_castButton, findsOneWidget);
      expect(_castInnateButton, findsNothing);
      expect(
        find.textContaining('Peut aussi se lancer avec un emplacement'),
        findsNothing,
      );

      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      // Confirmation du lancer inné, jamais la sheet de choix d'emplacement.
      expect(
        find.text("Choisissez le niveau d'emplacement à utiliser."),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.innateCalls, [(spellId: _rebukeId, usesSpent: 1)]);
      expect(repository.castCalls, isEmpty);
    });
  });

  group('sort du legs connu, non préparé par la classe (ticket Nexus '
      '#403)', () {
    Future<void> openPanel(WidgetTester tester) async {
      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
    }

    testWidgets('« Lancer (sort inné) » : un usage dépensé, aucun '
        'emplacement', (tester) async {
      final (repository, _) = await _pump(
        tester,
        _detail(spells: [_dualRouteRay(SpellStatus.known)]),
      );

      await openPanel(tester);
      await tester.tap(_castInnateButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.innateCalls, [(spellId: _rayId, usesSpent: 1)]);
      expect(repository.castCalls, isEmpty);
    });

    testWidgets('hors ligne, avec un emplacement : un seul emplacement mis en '
        'file, usage gratuit toujours disponible', (tester) async {
      final (repository, _) = await _pump(
        tester,
        _detail(spells: [_dualRouteRay(SpellStatus.known)]),
      );
      repository.castOutcome = WriteOutcome.queued;

      await openPanel(tester);
      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.castCalls, [(slotLevel: 1, slotsUsed: 1)]);
      expect(repository.castPactFlags, [isFalse]);
      expect(repository.innateCalls, isEmpty);

      await openPanel(tester);
      expect(
        tester.widget<SecondaryButton>(_castInnateButton).onPressed,
        isNotNull,
      );
    });

    testWidgets('seul un emplacement de pacte : lancé avec lui, sans feuille '
        'de choix ni usage gratuit dépensé', (tester) async {
      final (repository, _) = await _pump(
        tester,
        _detail(
          spells: [_dualRouteRay(SpellStatus.known)],
          spellSlots: const [],
          pactSlot: const CharacterSpellSlot(
            level: 2,
            total: 2,
            used: 0,
            isPact: true,
          ),
        ),
      );

      await openPanel(tester);
      expect(_castInnateButton, findsOneWidget);
      await tester.tap(_castButton);
      await tester.pumpAndSettle();

      expect(repository.castCalls, [(slotLevel: 2, slotsUsed: 1)]);
      expect(repository.castPactFlags, [isTrue]);
      expect(repository.innateCalls, isEmpty);
      expect(find.text('Emplacement de pacte utilisé'), findsOneWidget);
    });

    testWidgets('emplacements classiques épuisés, pacte disponible : le pacte '
        'est présélectionné et seul dépensé', (tester) async {
      final (repository, _) = await _pump(
        tester,
        _detail(
          spells: [_dualRouteRay(SpellStatus.known)],
          spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 2)],
          pactSlot: const CharacterSpellSlot(
            level: 1,
            total: 1,
            used: 0,
            isPact: true,
          ),
        ),
      );

      await openPanel(tester);
      await tester.tap(_castButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'LANCER').last);
      await tester.pumpAndSettle();

      expect(repository.castCalls, [(slotLevel: 1, slotsUsed: 1)]);
      expect(repository.castPactFlags, [isTrue]);
      expect(repository.innateCalls, isEmpty);
    });
  });

  group('affichage', () {
    testWidgets('« Lancé comme un sort de niveau 2 » et DD racial au '
        'Charisme (jamais l\'Intelligence du Magicien)', (tester) async {
      await _pump(
        tester,
        _detail(edition: '2014', spells: const [_rebuke], spellSlots: const []),
      );

      await tester.tap(find.text('Représailles infernales'));
      await tester.pumpAndSettle();
      expect(find.text('Lancé comme un sort de niveau 2'), findsOneWidget);
      expect(find.text('Charisme · DD 13'), findsOneWidget);
      expect(find.textContaining('Intelligence'), findsNothing);
      // Pas de lancer avec emplacement pour le legs 2014.
      expect(_castInnateButton, findsNothing);
    });

    testWidgets('caractéristique non choisie (2024) : « Caractéristique à '
        'choisir » sur la ligne Sauvegarde', (tester) async {
      await _pump(
        tester,
        _detail(
          spells: [
            const CharacterSpellEntry(
              id: _rayId,
              name: 'Rayon empoisonné',
              level: 1,
              school: 'Nécromancie',
              status: SpellStatus.innate,
              racialInnate: RacialInnateSpellTraits(abilityRule: 'int|wis|cha'),
            ),
          ],
          racialOptions: const ['int', 'wis', 'cha'],
        ),
      );

      await tester.tap(find.text('Rayon empoisonné'));
      await tester.pumpAndSettle();
      expect(find.text('Caractéristique à choisir'), findsOneWidget);
    });
  });

  group('choix de la caractéristique d\'incantation raciale', () {
    testWidgets('2024 sans valeur : bandeau, sheet Int/Sag/Cha, écriture et '
        'relecture de la fiche', (tester) async {
      final (repository, abilityRepository) = await _pump(
        tester,
        _detail(racialOptions: const ['int', 'wis', 'cha']),
      );
      final fetchesBefore = repository.fetchCount;

      expect(
        find.text(
          "Choisissez la caractéristique d'incantation de vos sorts innés "
          'raciaux.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('racialAbilityChooseButton')));
      await tester.pumpAndSettle();
      expect(find.text('Intelligence'), findsOneWidget);
      expect(find.text('Sagesse'), findsOneWidget);
      expect(find.text('Charisme'), findsOneWidget);
      final confirm = find.widgetWithText(PrimaryButton, 'VALIDER');
      expect(tester.widget<PrimaryButton>(confirm).onPressed, isNull);

      await tester.tap(find.text('Sagesse'));
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(abilityRepository.calls, ['wis']);
      expect(find.text("Caractéristique d'incantation enregistrée."), findsOne);
      expect(repository.fetchCount, greaterThan(fetchesBefore));
    });

    testWidgets('hors ligne : message honnête, rien d\'enregistré', (
      tester,
    ) async {
      final (_, abilityRepository) = await _pump(
        tester,
        _detail(racialOptions: const ['int', 'wis', 'cha']),
      );
      abilityRepository.result = RacialSpellcastingAbilityWriteResult.offline;

      await tester.tap(find.byKey(const ValueKey('racialAbilityChooseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Charisme'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'VALIDER'));
      await tester.pumpAndSettle();

      expect(abilityRepository.calls, ['cha']);
      expect(
        find.text("Caractéristique d'incantation enregistrée."),
        findsNothing,
      );
    });

    testWidgets('colonne absente côté serveur : message dédié', (tester) async {
      final (_, abilityRepository) = await _pump(
        tester,
        _detail(racialOptions: const ['int', 'wis', 'cha']),
      );
      abilityRepository.result =
          RacialSpellcastingAbilityWriteResult.unavailable;

      await tester.tap(find.byKey(const ValueKey('racialAbilityChooseButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Intelligence'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'VALIDER'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          "Ce choix n'est pas encore disponible sur le serveur. Réessayez "
          'plus tard.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('valeur déjà choisie, ou 2014 : aucun bandeau', (tester) async {
      await _pump(
        tester,
        _detail(
          racialAbility: 'wis',
          racialOptions: const ['int', 'wis', 'cha'],
        ),
      );
      expect(
        find.byKey(const ValueKey('racialAbilityChooseButton')),
        findsNothing,
      );
    });

    testWidgets('2014 avec règle à choix (ancien legs 2024) : Charisme, aucun '
        'bandeau', (tester) async {
      await _pump(
        tester,
        _detail(edition: '2014', racialOptions: const ['int', 'wis', 'cha']),
      );
      expect(
        find.byKey(const ValueKey('racialAbilityChooseButton')),
        findsNothing,
      );
    });
  });
}
