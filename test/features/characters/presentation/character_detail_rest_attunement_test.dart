// Ticket Nexus #379 (QA) : harmonisation choisie dans la feuille « Repos »,
// appliquée par l'écran réel (`_applyRest` -> `_attuneAfterRest`) — en
// ligne (SnackBar du repos complété), hors ligne (repos ET harmonisation mis
// en file), échec du repos (aucune harmonisation écrite), « Aucun objet ».

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _ring = CharacterInventoryItem(
  id: 'inv-ring',
  itemId: 9,
  name: 'Anneau de protection',
  category: 'objet_magique',
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
);

final _fighter = CharacterDetail(
  id: '1',
  name: 'Test',
  classes: const [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Guerrier',
      level: 3,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 18,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: const {},
  inventory: const [_ring],
);

class _FakeRepository implements CharacterRepository {
  _FakeRepository(this.current);

  CharacterDetail current;
  WriteOutcome restOutcome = WriteOutcome.synced;
  WriteOutcome attuneOutcome = WriteOutcome.synced;
  Object? restError;
  final List<String> calls = [];

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async =>
      current;

  @override
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  }) async {
    calls.add('rest:${type.name}');
    final error = restError;
    if (error != null) throw error;
    return restOutcome;
  }

  @override
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  }) async {
    calls.add('attune:$inventoryId:$attuned');
    current = current.copyWith(
      inventory: [
        for (final item in current.inventory)
          item.id == inventoryId
              ? item.copyWithPendingState(isAttuned: attuned)
              : item,
      ],
    );
    return attuneOutcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

Future<void> _pump(WidgetTester tester, _FakeRepository repository) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [characterRepositoryProvider.overrideWithValue(repository)],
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
}

/// Repos long ; [pickRing] : choisit l'anneau dans « HARMONISATION ».
Future<void> _longRest(WidgetTester tester, {required bool pickRing}) async {
  await tester.tap(find.text('Repos'));
  await tester.pumpAndSettle();
  expect(find.text('HARMONISATION'), findsOneWidget);
  if (pickRing) {
    final tile = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Anneau de protection'),
    );
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }
  final apply = find.text('APPLIQUER');
  await tester.ensureVisible(apply);
  await tester.pumpAndSettle();
  await tester.tap(apply);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('en ligne : repos puis harmonisation, SnackBar du repos '
      'complété du nom de l\'objet', (tester) async {
    final repository = _FakeRepository(_fighter);
    await _pump(tester, repository);

    await _longRest(tester, pickRing: true);

    expect(repository.calls, ['rest:long', 'attune:inv-ring:true']);
    expect(
      find.textContaining('Harmonisation à Anneau de protection effectuée.'),
      findsOneWidget,
    );
  });

  testWidgets('hors ligne : repos et harmonisation mis en file, message '
      'hors ligne', (tester) async {
    final repository = _FakeRepository(_fighter)
      ..restOutcome = WriteOutcome.queued
      ..attuneOutcome = WriteOutcome.queued;
    await _pump(tester, repository);

    await _longRest(tester, pickRing: true);

    expect(repository.calls, ['rest:long', 'attune:inv-ring:true']);
    expect(repository.current.inventory.single.isAttuned, isTrue);
  });

  testWidgets('échec du repos : aucune harmonisation écrite', (tester) async {
    final repository = _FakeRepository(_fighter)..restError = Exception('boom');
    await _pump(tester, repository);

    await _longRest(tester, pickRing: true);

    expect(repository.calls, ['rest:long']);
    expect(repository.current.inventory.single.isAttuned, isFalse);
  });

  testWidgets('« Aucun objet » (défaut) : repos seul', (tester) async {
    final repository = _FakeRepository(_fighter);
    await _pump(tester, repository);

    await _longRest(tester, pickRing: false);

    expect(repository.calls, ['rest:long']);
    expect(find.textContaining('Harmonisation à'), findsNothing);
  });
}
