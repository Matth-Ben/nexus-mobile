// Tests de widget de la liste "Notes" de l'écran "Groupe"
// (`presentation/widgets/group_notes_tab_body.dart`) — fractionnement en
// entrées multiples du 07/11/2026, puis glisser-déposer + redesign plein
// écran du 11/12/2026 (ticket Project #7) : `ReorderableListView.builder`
// avec poignée de drag dédiée, aperçu tronqué à 2 lignes, écran plein page
// pour l'édition (`group_note_entry_edit_screen.dart`, voir
// `group_note_entry_edit_screen_test.dart` pour ses propres cas).
//
// `GroupNotesTabBody` porte elle-même les actions d'ajout/modification/
// suppression/réordonnancement (voir sa documentation de classe) : le
// dépôt de test (`_FakeGroupRepository`) est injecté via
// `overrideWithValue`, même principe que `character_journal_card_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/group_failure.dart';
import 'package:personnages/features/groups/domain/group_note_entry.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/features/groups/presentation/widgets/group_notes_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/sheet_glyph_finders.dart';

/// Double minimal — seules les méthodes d'écriture du carnet de notes sont
/// exercées par `GroupNotesTabBody`/son écran d'édition, le reste lève
/// `UnimplementedError` (jamais atteint par ces tests).
class _FakeGroupRepository implements GroupRepository {
  @override
  Future<List<String>> fetchGroupIdsForCharacter(String characterId) async =>
      const [];

  int addCallCount = 0;
  String? lastAddedTitle;
  String? lastAddedBody;
  Object? addError;

  int updateCallCount = 0;
  String? lastUpdatedEntryId;
  String? lastUpdatedTitle;
  String? lastUpdatedBody;
  Object? updateError;

  int deleteCallCount = 0;
  String? lastDeletedEntryId;
  Object? deleteError;

  int reorderCallCount = 0;
  String? lastReorderedEntryId;
  int? lastReorderedSortOrder;
  Object? reorderError;

  @override
  Future<void> addGroupNoteEntry({
    required String groupId,
    String? title,
    required String body,
  }) async {
    addCallCount++;
    lastAddedTitle = title;
    lastAddedBody = body;
    if (addError != null) throw addError!;
  }

  @override
  Future<void> updateGroupNoteEntry({
    required String entryId,
    String? title,
    required String body,
  }) async {
    updateCallCount++;
    lastUpdatedEntryId = entryId;
    lastUpdatedTitle = title;
    lastUpdatedBody = body;
    if (updateError != null) throw updateError!;
  }

  @override
  Future<void> deleteGroupNoteEntry(String entryId) async {
    deleteCallCount++;
    lastDeletedEntryId = entryId;
    if (deleteError != null) throw deleteError!;
  }

  @override
  Future<void> reorderGroupNoteEntry({
    required String entryId,
    required int newSortOrder,
  }) async {
    reorderCallCount++;
    lastReorderedEntryId = entryId;
    lastReorderedSortOrder = newSortOrder;
    if (reorderError != null) throw reorderError!;
  }

  @override
  Future<List<GroupNoteEntry>> fetchGroupNoteEntries(String groupId) async =>
      const [];

  @override
  Never noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<void> _pump(
  WidgetTester tester, {
  required List<GroupNoteEntry> entries,
  required _FakeGroupRepository repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [groupRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: GroupNotesTabBody(groupId: 'group-1', entries: entries),
        ),
      ),
    ),
  );
}

/// Centre de la poignée de drag (`Icons.drag_indicator`) de la [index]-ième
/// ligne — seule zone qui démarre un glisser-déposer (pas toute la ligne).
Finder _dragHandleAt(int index) => find.byIcon(Icons.drag_indicator).at(index);

void main() {
  late _FakeGroupRepository fakeRepository;

  setUp(() {
    fakeRepository = _FakeGroupRepository();
  });

  final entry1 = GroupNoteEntry(
    id: 'entry-1',
    body: 'Première séance, sans titre.',
    createdAt: DateTime(2026, 9, 1, 20, 0),
    sortOrder: 2,
  );
  final entry2 = GroupNoteEntry(
    id: 'entry-2',
    title: 'Chapitre 2',
    body: 'Combat contre les gobelins de la mine.',
    createdAt: DateTime(2026, 9, 8, 20, 30),
    sortOrder: 1,
  );

  testWidgets('liste vide : état vide + tuile "Ajouter une note" visible', (
    tester,
  ) async {
    await _pump(tester, entries: const [], repository: fakeRepository);

    expect(find.text('Aucune note pour l\'instant.'), findsOneWidget);
    expect(find.text('Ajouter une note'), findsOneWidget);
  });

  testWidgets('plusieurs entrées (avec et sans titre) : une ligne par entrée, '
      'séparées par un Divider', (tester) async {
    await _pump(tester, entries: [entry2, entry1], repository: fakeRepository);

    expect(find.text('Chapitre 2'), findsOneWidget);
    expect(find.text('Combat contre les gobelins de la mine.'), findsOneWidget);
    expect(find.text('8 septembre 2026 · 20:30'), findsOneWidget);
    expect(find.text('Première séance, sans titre.'), findsOneWidget);
    expect(find.text('1 septembre 2026 · 20:00'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
    expect(find.text('Ajouter une note'), findsOneWidget);
  });

  // Ticket Project #7 (11/12/2026) : avant ce chantier, le corps était
  // affiché intégralement dans la liste — changement de comportement voulu,
  // régression testée explicitement.
  testWidgets(
    'aperçu tronqué à 2 lignes (maxLines: 2, ellipsis) — avant : affichage '
    'intégral',
    (tester) async {
      const longBody =
          'Ligne 1 de la note.\nLigne 2 de la note.\nLigne 3 de la note, '
          'qui ne devrait plus apparaître dans l\'aperçu de la liste.';
      final entry = GroupNoteEntry(
        id: 'entry-1',
        body: longBody,
        createdAt: DateTime(2026, 9, 1),
        sortOrder: 1,
      );
      await _pump(tester, entries: [entry], repository: fakeRepository);

      final bodyText = tester.widget<Text>(find.text(longBody));
      expect(bodyText.maxLines, 2);
      expect(bodyText.overflow, TextOverflow.ellipsis);
    },
  );

  testWidgets(
    '"Ajouter une note" ouvre l\'écran plein page ; titre + corps + icône '
    '"check" appelle addGroupNoteEntry',
    (tester) async {
      await _pump(tester, entries: const [], repository: fakeRepository);

      await tester.tap(find.text('Ajouter une note'));
      await tester.pumpAndSettle();

      expect(find.text('AJOUTER UNE NOTE'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Chapitre 1');
      await tester.enterText(
        find.byType(TextField).last,
        'Butin trouvé : 50 po.',
      );
      await tester.tap(findSheetGlyph(SheetGlyph.check));
      await tester.pumpAndSettle();

      expect(fakeRepository.addCallCount, 1);
      expect(fakeRepository.lastAddedTitle, 'Chapitre 1');
      expect(fakeRepository.lastAddedBody, 'Butin trouvé : 50 po.');
      expect(find.text('Note ajoutée.'), findsOneWidget);
    },
  );

  testWidgets(
    'tap sur une ligne ouvre "Modifier"/"Supprimer" ; "Modifier" préremplit '
    'titre+corps et appelle updateGroupNoteEntry',
    (tester) async {
      await _pump(tester, entries: [entry2], repository: fakeRepository);

      await tester.tap(find.text('Chapitre 2'));
      await tester.pumpAndSettle();

      expect(find.text('Modifier'), findsOneWidget);
      expect(find.text('Supprimer'), findsOneWidget);

      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();

      expect(find.text('MODIFIER LA NOTE'), findsOneWidget);
      final titleField = tester.widget<TextField>(find.byType(TextField).first);
      expect(titleField.controller!.text, 'Chapitre 2');
      final bodyField = tester.widget<TextField>(find.byType(TextField).last);
      expect(
        bodyField.controller!.text,
        'Combat contre les gobelins de la mine.',
      );

      await tester.enterText(find.byType(TextField).last, 'Combat, corrigé.');
      await tester.tap(findSheetGlyph(SheetGlyph.check));
      await tester.pumpAndSettle();

      expect(fakeRepository.updateCallCount, 1);
      expect(fakeRepository.lastUpdatedEntryId, 'entry-2');
      expect(fakeRepository.lastUpdatedTitle, 'Chapitre 2');
      expect(fakeRepository.lastUpdatedBody, 'Combat, corrigé.');
      expect(find.text('Note modifiée.'), findsOneWidget);
    },
  );

  testWidgets('"Supprimer" ouvre une confirmation ; confirmer appelle '
      'deleteGroupNoteEntry', (tester) async {
    await _pump(tester, entries: [entry1], repository: fakeRepository);

    await tester.tap(find.text('Première séance, sans titre.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer cette note ?'), findsOneWidget);
    expect(find.text('Cette action est définitive.'), findsOneWidget);

    await tester.tap(find.text('SUPPRIMER'));
    await tester.pumpAndSettle();

    expect(fakeRepository.deleteCallCount, 1);
    expect(fakeRepository.lastDeletedEntryId, 'entry-1');
    expect(find.text('Note supprimée.'), findsOneWidget);
  });

  testWidgets(
    'échec de la suppression (GroupFailure) : SnackBar avec le message '
    'dédié, jamais "Note supprimée."',
    (tester) async {
      fakeRepository.deleteError = const GroupFailure(
        'Impossible de supprimer : session expirée.',
      );
      await _pump(tester, entries: [entry1], repository: fakeRepository);

      await tester.tap(find.text('Première séance, sans titre.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SUPPRIMER'));
      await tester.pumpAndSettle();

      expect(
        find.text('Impossible de supprimer : session expirée.'),
        findsOneWidget,
      );
      expect(find.text('Note supprimée.'), findsNothing);
    },
  );

  testWidgets('"Annuler" dans la confirmation ne supprime rien', (
    tester,
  ) async {
    await _pump(tester, entries: [entry1], repository: fakeRepository);

    await tester.tap(find.text('Première séance, sans titre.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();

    expect(fakeRepository.deleteCallCount, 0);
  });

  group('glisser-déposer (ticket Project #7, 11/12/2026)', () {
    testWidgets(
      'glisser la 1ère ligne sous la 2e appelle reorderGroupNoteEntry avec '
      'le nouveau rang cible et met à jour l\'ordre affiché',
      (tester) async {
        await _pump(
          tester,
          entries: [entry2, entry1],
          repository: fakeRepository,
        );

        // `entry2` ("Chapitre 2") est en 1re position (index 0) ; on la fait
        // glisser sous `entry1` (index 1).
        final gesture = await tester.startGesture(
          tester.getCenter(_dragHandleAt(0)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveBy(const Offset(0, 300));
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(fakeRepository.reorderCallCount, 1);
        expect(fakeRepository.lastReorderedEntryId, 'entry-2');
        // `entry2` prend la position 1 (0-based) -> rang affiché 2.
        expect(fakeRepository.lastReorderedSortOrder, 2);

        // `entry1` ("Première séance, sans titre.") est désormais au-dessus
        // de `entry2` à l'écran.
        final firstBody = find.text('Première séance, sans titre.');
        final secondBody = find.text('Combat contre les gobelins de la mine.');
        expect(
          tester.getCenter(firstBody).dy,
          lessThan(tester.getCenter(secondBody).dy),
        );
      },
    );

    testWidgets(
      'échec réseau (GroupFailure) : l\'ordre affiché revient à l\'ordre '
      'd\'origine, SnackBar avec le message dédié',
      (tester) async {
        fakeRepository.reorderError = const GroupFailure(
          'Un autre membre a déjà réordonné tes notes. Réessaie.',
        );
        await _pump(
          tester,
          entries: [entry2, entry1],
          repository: fakeRepository,
        );

        final gesture = await tester.startGesture(
          tester.getCenter(_dragHandleAt(0)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveBy(const Offset(0, 300));
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(fakeRepository.reorderCallCount, 1);
        expect(
          find.text('Un autre membre a déjà réordonné tes notes. Réessaie.'),
          findsOneWidget,
        );

        // Ordre revenu à l'original : "Chapitre 2" au-dessus de "Première
        // séance, sans titre.".
        final firstTitle = find.text('Chapitre 2');
        final secondBody = find.text('Première séance, sans titre.');
        expect(
          tester.getCenter(firstTitle).dy,
          lessThan(tester.getCenter(secondBody).dy),
        );
      },
    );

    testWidgets(
      'échec inattendu (pas une GroupFailure) : message générique, ordre '
      'revenu à l\'original',
      (tester) async {
        fakeRepository.reorderError = Exception('boom');
        await _pump(
          tester,
          entries: [entry2, entry1],
          repository: fakeRepository,
        );

        final gesture = await tester.startGesture(
          tester.getCenter(_dragHandleAt(0)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveBy(const Offset(0, 300));
        await tester.pumpAndSettle();
        await gesture.up();
        await tester.pumpAndSettle();

        expect(
          find.text('Impossible de réordonner les notes. Réessayez.'),
          findsOneWidget,
        );
      },
    );
  });
}
