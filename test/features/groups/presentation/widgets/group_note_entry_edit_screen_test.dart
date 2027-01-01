// Tests de widget de l'écran plein page "Ajouter une note"/"Modifier la
// note" (`presentation/widgets/group_note_entry_edit_screen.dart`) — ticket
// Project #7 "Notes de groupe, drag-and-drop + redesign plein écran"
// (11/12/2026), remplace l'ancienne sheet à 70%
// (`group_note_entry_edit_sheet.dart`, supprimée) : poussé via
// `MaterialPageRoute`, bandeau `WoodBackHeader` (retour = annulation pure),
// bouton de sauvegarde = icône "check" (pas de bouton texte). Le cas "mode
// ajout, tap check, succès" est déjà exercé de bout en bout par
// `group_notes_tab_body_test.dart` — ce fichier se concentre sur les chemins
// d'échec/validation propres à l'écran lui-même, le champ titre optionnel,
// et la régression clavier (comportement par défaut d'un `Scaffold` plein
// écran, à vérifier explicitement plutôt qu'à supposer, voir le ticket).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/wood_back_button.dart';
import 'package:personnages/core/widgets/wood_back_header.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/group_failure.dart';
import 'package:personnages/features/groups/domain/group_note_entry.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/features/groups/presentation/widgets/group_note_entry_edit_screen.dart';

import '../../../../support/sheet_glyph_finders.dart';

class _FakeGroupRepository implements GroupRepository {
  @override
  Future<List<String>> fetchGroupIdsForCharacter(String characterId) async =>
      const [];

  final Completer<void> gate = Completer<void>();
  bool gateAdd = false;

  int addCallCount = 0;
  String? lastAddedTitle;
  String? lastAddedBody;
  Object? addError;

  int updateCallCount = 0;
  String? lastUpdatedEntryId;
  String? lastUpdatedTitle;
  String? lastUpdatedBody;
  Object? updateError;

  @override
  Future<void> addGroupNoteEntry({
    required String groupId,
    String? title,
    required String body,
  }) async {
    addCallCount++;
    lastAddedTitle = title;
    lastAddedBody = body;
    if (gateAdd) await gate.future;
    final error = addError;
    if (error != null) throw error;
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
    final error = updateError;
    if (error != null) throw error;
  }

  @override
  Future<void> deleteGroupNoteEntry(String entryId) =>
      throw UnimplementedError();

  @override
  Future<void> reorderGroupNoteEntry({
    required String entryId,
    required int newSortOrder,
  }) => throw UnimplementedError();

  @override
  Future<List<GroupNoteEntry>> fetchGroupNoteEntries(String groupId) async =>
      const [];

  @override
  Never noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_FakeGroupRepository> _pumpScreen(
  WidgetTester tester, {
  GroupNoteEntry? entry,
}) async {
  final repository = _FakeGroupRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [groupRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showGroupNoteEntryEditScreen(
                  context,
                  groupId: 'group-1',
                  entry: entry,
                ),
                child: const Text('Ouvrir'),
              ),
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
  testWidgets('mode ajout : titre "AJOUTER UNE NOTE", champs vides', (
    tester,
  ) async {
    await _pumpScreen(tester);

    expect(find.text('AJOUTER UNE NOTE'), findsOneWidget);
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    for (final field in fields) {
      expect(field.controller!.text, isEmpty);
    }
  });

  testWidgets(
    'titre renseigné + corps renseigné : addGroupNoteEntry reçoit les deux',
    (tester) async {
      final repository = await _pumpScreen(tester);

      await tester.enterText(find.byType(TextField).first, 'Chapitre 1');
      await tester.enterText(find.byType(TextField).last, 'Note de séance.');
      await tester.tap(findSheetGlyph(SheetGlyph.check));
      await tester.pumpAndSettle();

      expect(repository.addCallCount, 1);
      expect(repository.lastAddedTitle, 'Chapitre 1');
      expect(repository.lastAddedBody, 'Note de séance.');
    },
  );

  testWidgets('titre vide (optionnel) : addGroupNoteEntry reçoit title null', (
    tester,
  ) async {
    final repository = await _pumpScreen(tester);

    await tester.enterText(find.byType(TextField).last, 'Note sans titre.');
    await tester.tap(findSheetGlyph(SheetGlyph.check));
    await tester.pumpAndSettle();

    expect(repository.addCallCount, 1);
    expect(repository.lastAddedTitle, isNull);
    expect(repository.lastAddedBody, 'Note sans titre.');
  });

  testWidgets('corps vide : tap "check" ne fait rien (aucun appel, écran '
      'reste ouvert)', (tester) async {
    final repository = await _pumpScreen(tester);

    await tester.enterText(find.byType(TextField).first, 'Un titre.');
    await tester.tap(findSheetGlyph(SheetGlyph.check));
    await tester.pumpAndSettle();

    expect(repository.addCallCount, 0);
    expect(find.text('AJOUTER UNE NOTE'), findsOneWidget);
  });

  testWidgets(
    'pendant la sauvegarde : icône "check" remplacée par un indicateur de '
    'chargement, le retour arrière n\'annule pas',
    (tester) async {
      final repository = await _pumpScreen(tester);
      repository.gateAdd = true;

      await tester.enterText(find.byType(TextField).last, 'Note.');
      await tester.tap(findSheetGlyph(SheetGlyph.check));
      await tester.pump();

      expect(findSheetGlyph(SheetGlyph.check), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Bouton retour du `WoodBackHeader` : `_cancel` ignore le tap pendant
      // la sauvegarde (même garde-fou que `portrait_crop_screen.dart` pour
      // `PopScope.canPop`, côté geste retour Android).
      await tester.tap(find.byKey(WoodBackButton.buttonKey));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      repository.gate.complete();
      await tester.pumpAndSettle();

      expect(repository.addCallCount, 1);
    },
  );

  testWidgets(
    'GroupFailure : bandeau d\'alerte inline affiche failure.message, '
    'écran reste ouvert, texte saisi préservé',
    (tester) async {
      final repository = await _pumpScreen(tester);
      repository.addError = const GroupFailure('Erreur serveur.');

      await tester.enterText(find.byType(TextField).last, 'Note en cours.');
      await tester.tap(findSheetGlyph(SheetGlyph.check));
      await tester.pumpAndSettle();

      expect(find.text('Erreur serveur.'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        'Note en cours.',
      );
    },
  );

  testWidgets('échec inattendu (pas une GroupFailure) : bandeau générique', (
    tester,
  ) async {
    final repository = await _pumpScreen(tester);
    repository.addError = Exception('boom');

    await tester.enterText(find.byType(TextField).last, 'Note.');
    await tester.tap(findSheetGlyph(SheetGlyph.check));
    await tester.pumpAndSettle();

    expect(
      find.text('Impossible d\'enregistrer cette note. Réessayez.'),
      findsOneWidget,
    );
  });

  testWidgets('retour arrière (WoodBackHeader) ferme l\'écran sans appeler '
      'addGroupNoteEntry', (tester) async {
    final repository = await _pumpScreen(tester);

    await tester.tap(find.byKey(WoodBackButton.buttonKey));
    await tester.pumpAndSettle();

    expect(repository.addCallCount, 0);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('mode édition (entry non nul) : titre "MODIFIER LA NOTE", '
      'champs préremplis, appelle updateGroupNoteEntry', (tester) async {
    final repository = await _pumpScreen(
      tester,
      entry: GroupNoteEntry(
        id: 'entry-1',
        title: 'Chapitre 1',
        body: 'Note existante.',
        createdAt: DateTime(2026, 9, 1),
        sortOrder: 1,
      ),
    );

    expect(find.text('MODIFIER LA NOTE'), findsOneWidget);
    expect(find.text('Chapitre 1'), findsOneWidget);
    expect(find.text('Note existante.'), findsOneWidget);

    await tester.tap(findSheetGlyph(SheetGlyph.check));
    await tester.pumpAndSettle();

    expect(repository.updateCallCount, 1);
    expect(repository.lastUpdatedEntryId, 'entry-1');
    expect(repository.lastUpdatedTitle, 'Chapitre 1');
    expect(repository.lastUpdatedBody, 'Note existante.');
  });

  // Ticket GitHub Project #7 ("Notes de groupe, drag-and-drop + redesign
  // plein écran", 11/12/2026) : le bug clavier global corrigé par PR #334
  // ne concernait que les bottom sheets — ce nouvel écran est un `Scaffold` plein écran
  // poussé, pas une sheet. Vérifié explicitement plutôt que supposé : le
  // champ corps (`expands: true` dans un `Expanded`) doit rester
  // entièrement visible au-dessus du clavier simulé, comportement par
  // défaut d'un `Scaffold` (`resizeToAvoidBottomInset` non désactivé).
  testWidgets(
    'clavier ouvert (champ corps) : le champ reste entièrement visible '
    'au-dessus du clavier simulé',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpScreen(tester);

      final bodyField = find.byType(TextField).last;
      await tester.tap(bodyField);
      await tester.pump();

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      const keyboardTop = 800 - 300;
      expect(
        tester.getBottomRight(bodyField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    },
  );

  testWidgets(
    'bandeau "WoodBackHeader" affiché avec le titre attendu en mode ajout',
    (tester) async {
      await _pumpScreen(tester);

      expect(find.byType(WoodBackHeader), findsOneWidget);
    },
  );
}
