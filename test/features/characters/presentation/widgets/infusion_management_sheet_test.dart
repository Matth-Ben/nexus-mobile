// Tests de widget de la sheet "Gérer mes infusions" (Artificier, bouton
// "Gérer" de la ligne "Infusion d'objets", ticket Project #7 #375 — lève
// D93) : rendu du plafond/rappel RAW, d'une ligne par infusion connue
// (assignée ou non), ouverture du sélecteur d'objet au tap, mise à jour de
// la ligne après une écriture réussie SANS fermer la sheet, et message
// d'erreur serveur sur échec.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/infusion_management_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

/// Fake minimal de `CharacterRepository` — seuls [fetchCharacterDetail]/
/// [setCharacterInfusedItem] sont réellement implémentés (même précédent que
/// `test/support/fake_slot_repository.dart`), tout le reste lève
/// `UnimplementedError` via `noSuchMethod` s'il est appelé par erreur.
class _FakeInfusionRepository implements CharacterRepository {
  _FakeInfusionRepository(this.current);

  CharacterDetail current;
  final calls = <({String characterClassOptionId, String? inventoryId})>[];

  /// `replicaRequiresAttunement` reçu par chaque appel (ticket #379).
  final replicaArgs = <bool?>[];

  /// Écritures `setInventoryItemAttuned` (ticket #379), dans l'ordre.
  final attunedWrites = <({String inventoryId, bool attuned})>[];
  Object? errorToThrow;

  @override
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  }) async {
    attunedWrites.add((inventoryId: inventoryId, attuned: attuned));
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          if (item.id == inventoryId)
            item.copyWithPendingState(isAttuned: attuned)
          else
            item,
      ],
    );
    return WriteOutcome.synced;
  }

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async =>
      current;

  @override
  Future<void> setCharacterInfusedItem({
    required String characterId,
    required String characterClassOptionId,
    String? inventoryId,
    bool? replicaRequiresAttunement,
  }) async {
    calls.add((
      characterClassOptionId: characterClassOptionId,
      inventoryId: inventoryId,
    ));
    replicaArgs.add(replicaRequiresAttunement);
    final failure = errorToThrow;
    if (failure != null) throw failure;
    // Rejoue côté fake le résultat attendu de la RPC : met à jour l'état
    // "serveur" (relu par `ref.invalidate` + refetch) comme le ferait
    // réellement `set_character_infused_item`.
    current = current.copyWith(
      knownInfusions: [
        for (final infusion in current.knownInfusions)
          if (infusion.characterClassOptionId == characterClassOptionId)
            KnownInfusion(
              characterClassOptionId: infusion.characterClassOptionId,
              name: infusion.name,
              classOptionId: infusion.classOptionId,
              assignedInventoryItemId: inventoryId,
              requiresAttunement: infusion.requiresAttunement,
              replicaRequiresAttunement:
                  replicaRequiresAttunement ??
                  infusion.replicaRequiresAttunement,
            )
          else
            infusion,
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

CharacterInventoryItem _item({
  required String id,
  required String name,
  String? category,
  bool attuned = false,
  bool requiresAttunement = false,
}) => CharacterInventoryItem(
  id: id,
  name: name,
  category: category,
  quantity: 1,
  equipped: false,
  isAttuned: attuned,
  requiresAttunement: requiresAttunement,
);

CharacterDetail _artificer({
  required List<KnownInfusion> knownInfusions,
  List<CharacterInventoryItem> inventory = const [],
  int level = 2,
}) => CharacterDetail(
  id: 'char-1',
  name: 'Testeur',
  classes: [
    CharacterDetailClassRow(
      classId: 13,
      hitDie: 8,
      className: 'Artificier',
      level: level,
      isPrimary: true,
      savingThrowProficiencies: const [],
    ),
  ],
  currentHp: 18,
  maxHp: 18,
  temporaryHp: 0,
  abilityScores: const {},
  knownInfusions: knownInfusions,
  inventory: inventory,
);

Future<_FakeInfusionRepository> _open(
  WidgetTester tester, {
  required CharacterDetail character,
  Locale locale = const Locale('fr'),
}) async {
  final repository = _FakeInfusionRepository(character);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [characterRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  showInfusionManagementSheet(context, character: character),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('titre, plafond "X/Y objets infusés" et rappel RAW affichés', (
    tester,
  ) async {
    await _open(
      tester,
      character: _artificer(
        knownInfusions: const [
          KnownInfusion(
            characterClassOptionId: 'cco-1',
            name: 'Armure renforcée',
            assignedInventoryItemId: 'inv-1',
          ),
          KnownInfusion(
            characterClassOptionId: 'cco-2',
            name: "Œil de l'aigle",
          ),
        ],
        inventory: [
          _item(id: 'inv-1', name: 'Gilet de cuir', category: 'armure'),
        ],
      ),
    );

    expect(find.text('GÉRER MES INFUSIONS'), findsOneWidget);
    expect(find.text('1/2 objets infusés'), findsOneWidget);
    expect(
      find.text(
        "Rappel RAW : une infusion ne peut être posée ou déplacée qu'à la "
        'fin d\'un repos long.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('1 objets infusés sur 2'), findsOneWidget);
  });

  testWidgets('une ligne par infusion connue : objet assigné affiché, sinon '
      '"Non assignée"', (tester) async {
    await _open(
      tester,
      character: _artificer(
        knownInfusions: const [
          KnownInfusion(
            characterClassOptionId: 'cco-1',
            name: 'Armure renforcée',
            assignedInventoryItemId: 'inv-1',
          ),
          KnownInfusion(
            characterClassOptionId: 'cco-2',
            name: "Œil de l'aigle",
          ),
        ],
        inventory: [
          _item(id: 'inv-1', name: 'Gilet de cuir', category: 'armure'),
        ],
      ),
    );

    expect(find.text('Armure renforcée'), findsOneWidget);
    expect(find.text('Gilet de cuir'), findsOneWidget);
    expect(find.text("Œil de l'aigle"), findsOneWidget);
    expect(find.text('Non assignée'), findsOneWidget);
  });

  testWidgets('tap sur une ligne non assignée -> sélecteur -> choix -> '
      'écriture -> la ligne se met à jour SANS fermer la sheet', (
    tester,
  ) async {
    final repository = await _open(
      tester,
      character: _artificer(
        knownInfusions: const [
          KnownInfusion(
            characterClassOptionId: 'cco-2',
            name: "Œil de l'aigle",
          ),
        ],
        inventory: [
          _item(id: 'inv-9', name: 'Lunette de visée', category: 'outils'),
        ],
      ),
    );

    expect(find.text('Non assignée'), findsOneWidget);

    await tester.tap(find.text("Œil de l'aigle"));
    await tester.pumpAndSettle();

    // Sélecteur d'objet empilé par-dessus : la sheet "Gérer mes infusions"
    // reste dans l'arbre, jamais fermée par cette ouverture.
    expect(find.text('CHOISIR UN OBJET'), findsOneWidget);
    expect(find.text('GÉRER MES INFUSIONS'), findsOneWidget);

    await tester.tap(find.text('Lunette de visée'));
    await tester.pumpAndSettle();

    expect(repository.calls, [
      (characterClassOptionId: 'cco-2', inventoryId: 'inv-9'),
    ]);
    // La sheet "Gérer mes infusions" est toujours ouverte (critère
    // d'acceptation du ticket) et reflète la nouvelle assignation.
    expect(find.text('GÉRER MES INFUSIONS'), findsOneWidget);
    expect(find.text('Lunette de visée'), findsOneWidget);
    expect(find.text('Non assignée'), findsNothing);
  });

  testWidgets('échec serveur (infused_items_limit_reached) : SnackBar, '
      'sheet reste ouverte', (tester) async {
    final character = _artificer(
      knownInfusions: const [
        KnownInfusion(characterClassOptionId: 'cco-2', name: "Œil de l'aigle"),
      ],
      inventory: [
        _item(id: 'inv-9', name: 'Lunette de visée', category: 'outils'),
      ],
    );
    final repository = _FakeInfusionRepository(character)
      ..errorToThrow = const CharacterFailure(
        "Plafond d'objets infusés atteint : retirez une infusion avant d'en "
        'poser une nouvelle.',
        code: CharacterErrorCode.infusedItemsLimitReached,
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [characterRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    showInfusionManagementSheet(context, character: character),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Œil de l'aigle"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lunette de visée'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Plafond d'objets infusés atteint : retirez une infusion avant "
        "d'en poser une nouvelle.",
      ),
      findsOneWidget,
    );
    // La ligne n'a pas changé (écriture refusée) et la sheet est toujours là.
    expect(find.text('GÉRER MES INFUSIONS'), findsOneWidget);
    expect(find.text('Non assignée'), findsOneWidget);
  });

  testWidgets('aucune infusion connue (ancien cache hors-ligne, cas '
      'défensif) : pas de crash', (tester) async {
    await _open(tester, character: _artificer(knownInfusions: const []));

    expect(find.text('GÉRER MES INFUSIONS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('harmonisation (ticket Nexus #379, C4)', () {
    testWidgets('infusion à harmonisation déplacée : ancien porteur rompu, '
        'nouveau harmonisé (bascule cochée par défaut)', (tester) async {
      final repository = await _open(
        tester,
        character: _artificer(
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-1',
              name: 'Arme radieuse',
              assignedInventoryItemId: 'inv-1',
              requiresAttunement: true,
            ),
          ],
          inventory: [
            _item(id: 'inv-1', name: 'Épée', category: 'arme', attuned: true),
            _item(id: 'inv-2', name: 'Hache', category: 'arme'),
          ],
        ),
      );

      await tester.tap(find.text('Arme radieuse'));
      await tester.pumpAndSettle();
      expect(find.text("S'harmoniser maintenant"), findsOneWidget);
      await tester.tap(find.text('Hache'));
      await tester.pumpAndSettle();

      expect(repository.calls.single.inventoryId, 'inv-2');
      expect(repository.replicaArgs, [null]);
      expect(repository.attunedWrites, [
        (inventoryId: 'inv-1', attuned: false),
        (inventoryId: 'inv-2', attuned: true),
      ]);
    });

    testWidgets('infusion classique : replicaRequiresAttunement jamais envoyé, '
        'aucune écriture d\'harmonisation', (tester) async {
      final repository = await _open(
        tester,
        character: _artificer(
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-2',
              name: 'Arme améliorée',
            ),
          ],
          inventory: [_item(id: 'inv-2', name: 'Hache', category: 'arme')],
        ),
      );

      await tester.tap(find.text('Arme améliorée'));
      await tester.pumpAndSettle();
      expect(find.text("S'harmoniser maintenant"), findsNothing);
      await tester.tap(find.text('Hache'));
      await tester.pumpAndSettle();

      expect(repository.replicaArgs, [null]);
      expect(repository.attunedWrites, isEmpty);
    });

    testWidgets('réplique « requiert » -> « ne requiert pas » sur le même '
        'objet : valeur envoyée, rupture sans harmonisation', (tester) async {
      final repository = await _open(
        tester,
        character: _artificer(
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-3',
              name: "Réplique d'objet magique",
              assignedInventoryItemId: 'inv-3',
              replicaRequiresAttunement: true,
            ),
          ],
          inventory: [_item(id: 'inv-3', name: 'Cape', attuned: true)],
        ),
      );

      await tester.tap(find.text("Réplique d'objet magique"));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('infusionReplicaRequiresAttunementSwitch')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cape').last);
      await tester.pumpAndSettle();

      expect(repository.calls.single.inventoryId, 'inv-3');
      expect(repository.replicaArgs, [false]);
      expect(repository.attunedWrites, [
        (inventoryId: 'inv-3', attuned: false),
      ]);
    });

    testWidgets('réplique sans changement de la case : valeur non renvoyée '
        '(B1)', (tester) async {
      final repository = await _open(
        tester,
        character: _artificer(
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-3',
              name: "Réplique d'objet magique",
            ),
          ],
          inventory: [_item(id: 'inv-3', name: 'Cape')],
        ),
      );

      await tester.tap(find.text("Réplique d'objet magique"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cape'));
      await tester.pumpAndSettle();

      expect(repository.replicaArgs, [null]);
    });

    testWidgets('plafond atteint : bascule désactivée, aucune écriture '
        'attuned:true', (tester) async {
      final repository = await _open(
        tester,
        character: _artificer(
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-1',
              name: 'Arme radieuse',
              requiresAttunement: true,
            ),
          ],
          inventory: [
            _item(id: 'a', name: 'A', requiresAttunement: true, attuned: true),
            _item(id: 'b', name: 'B', requiresAttunement: true, attuned: true),
            _item(id: 'c', name: 'C', requiresAttunement: true, attuned: true),
            _item(id: 'inv-2', name: 'Hache', category: 'arme'),
          ],
        ),
      );

      await tester.tap(find.text('Arme radieuse'));
      await tester.pumpAndSettle();
      final toggle = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(toggle.onChanged, isNull);
      await tester.tap(find.text('Hache'));
      await tester.pumpAndSettle();

      expect(repository.calls.single.inventoryId, 'inv-2');
      expect(repository.attunedWrites.where((write) => write.attuned), isEmpty);
    });
  });
}
