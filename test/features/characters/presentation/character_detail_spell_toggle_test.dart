// Bascule de préparation depuis le rond d'une ligne de l'onglet « Sorts »
// (ticket Project #7 #417, règles 1, 4 et 6) sur l'écran réel : un seul envoi à
// la fois, aucun état optimiste, tri figé, messages existants. Le dépôt en
// mémoire retient l'écriture et la relecture pour observer l'entre-deux.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/features/characters/data/character_repository.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_detail_provider.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/spell_row_finders.dart';

CharacterSpellEntry _spell(int id, String name, {bool prepared = false}) =>
    CharacterSpellEntry(
      id: id,
      name: name,
      level: 1,
      school: 'Abjuration',
      status: prepared ? SpellStatus.prepared : SpellStatus.known,
    );

class _Repository implements CharacterRepository {
  List<CharacterSpellEntry> spells = [
    _spell(1, 'Alarme'),
    _spell(2, 'Bouclier', prepared: true),
    _spell(3, 'Sommeil', prepared: true),
  ];
  final List<(int, bool)> writes = [];
  WriteOutcome outcome = WriteOutcome.synced;

  /// Erreurs de l'écriture et de la relecture de la fiche.
  Object? error;
  Object? readError;

  /// Retient l'écriture, puis la relecture de la fiche, jusqu'à leur
  /// libération.
  Completer<void>? writeGate;
  Completer<void>? readGate;

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) async {
    await readGate?.future;
    final failure = readError;
    if (failure != null) throw failure;
    return CharacterDetail(
      id: '1',
      name: 'Test',
      classes: const [
        CharacterDetailClassRow(
          classId: 1,
          className: 'Magicien',
          level: 3,
          isPrimary: true,
          savingThrowProficiencies: [],
          hitDie: 6,
        ),
      ],
      currentHp: 10,
      maxHp: 10,
      temporaryHp: 0,
      // Limite de 6 sorts préparés.
      abilityScores: const {'int': 16},
      spells: spells,
    );
  }

  @override
  Future<WriteOutcome> setSpellPrepared({
    required String characterId,
    required int spellId,
    required bool prepared,
  }) async {
    writes.add((spellId, prepared));
    await writeGate?.future;
    final failure = error;
    if (failure != null) throw failure;
    spells = [
      for (final spell in spells)
        if (spell.id == spellId)
          _spell(spell.id, spell.name, prepared: prepared)
        else
          spell,
    ];
    return outcome;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

Future<_Repository> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _Repository();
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
  await tester.tap(find.text('SORTS'));
  await tester.pumpAndSettle();
  return repository;
}

Finder _count(String text) => find.textContaining(text, findRichText: true);

/// Le rond du sort [name] est-il à 0,6 ?
bool _dimmed(String name) => inSpellRow(
  name,
  find.ancestor(
    of: find.byType(SheetRowMarker),
    matching: find.byWidgetPredicate(
      (widget) => widget is Opacity && widget.opacity == 0.6,
    ),
  ),
).evaluate().isNotEmpty;

/// Toucher le rond sans passer par `tap`, qui refuse une cible masquée.
Future<void> _touchRound(WidgetTester tester, String name) async {
  await tester.tapAt(
    tester.getCenter(inSpellRow(name, find.byType(SheetRowMarker))),
  );
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('deux appuis rapides : un seul envoi ; rond à 0,6 et inactif '
      'jusqu’à la fiche relue, sans état optimiste', (tester) async {
    final repository = await _pump(tester);
    expect(_count('2 / 6'), findsOneWidget);
    repository
      ..writeGate = Completer<void>()
      ..readGate = Completer<void>();

    await _touchRound(tester, 'Alarme');
    await _touchRound(tester, 'Alarme');
    expect(repository.writes, [(1, true)]);
    expect(_dimmed('Alarme'), isTrue);
    expect(spellToggleEnabled(tester, 'Alarme'), isFalse);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmarkOutline);
    expect(_count('2 / 6'), findsOneWidget);
    // Les autres ronds répondent toujours, et l'appui n'ouvre pas la ligne.
    expect(spellToggleEnabled(tester, 'Bouclier'), isTrue);
    expect(find.byType(BottomSheet), findsNothing);

    // Écriture faite, fiche pas encore relue.
    repository.writeGate!.complete();
    await tester.pump();
    await tester.pump();
    await _touchRound(tester, 'Alarme');
    expect(repository.writes, hasLength(1));
    expect(_dimmed('Alarme'), isTrue);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmarkOutline);

    repository.readGate!.complete();
    await tester.pumpAndSettle();
    expect(_dimmed('Alarme'), isFalse);
    expect(spellToggleEnabled(tester, 'Alarme'), isTrue);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmark);
    expect(_count('3 / 6'), findsOneWidget);
  });

  testWidgets('la ligne ne bouge pas : un second appui au même endroit annule '
      'le premier ; ordre refait au retour sur l’onglet', (tester) async {
    final repository = await _pump(tester);
    expect(spellNamesInOrder(tester), ['Bouclier', 'Sommeil', 'Alarme']);
    final spot = tester.getCenter(
      inSpellRow('Alarme', find.byType(SheetRowMarker)),
    );

    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmark);
    expect(spellNamesInOrder(tester), ['Bouclier', 'Sommeil', 'Alarme']);

    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmarkOutline);
    expect(repository.writes, [(1, true), (1, false)]);

    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    await tester.tap(find.text('APT.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SORTS'));
    await tester.pumpAndSettle();
    expect(spellNamesInOrder(tester), ['Alarme', 'Bouclier', 'Sommeil']);
  });

  testWidgets('échec : message du dépôt, rien ne change, le rond redevient '
      'actif et l’appui suivant repart', (tester) async {
    final repository = await _pump(tester);
    repository.error = const CharacterFailure('Impossible. Réessayez.');

    await _touchRound(tester, 'Alarme');
    await tester.pumpAndSettle();
    expect(find.text('Impossible. Réessayez.'), findsOneWidget);
    expect(_dimmed('Alarme'), isFalse);
    expect(spellToggleEnabled(tester, 'Alarme'), isTrue);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmarkOutline);
    expect(_count('2 / 6'), findsOneWidget);

    repository.error = null;
    await _touchRound(tester, 'Alarme');
    await tester.pumpAndSettle();
    expect(repository.writes, hasLength(2));
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmark);
  });

  testWidgets('limite dépassée : message du dépôt affiché tel quel', (
    tester,
  ) async {
    final repository = await _pump(tester);
    const message =
        'Limite de sorts préparés atteinte pour Magicien (6). '
        'Dé-préparez un sort avant d’en préparer un autre.';
    repository.error = const CharacterFailure(message);

    await _touchRound(tester, 'Alarme');
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmarkOutline);
    expect(spellToggleEnabled(tester, 'Alarme'), isTrue);
  });

  testWidgets('hors ligne : message de mise en file, rond et décompte suivent '
      'la fiche relue', (tester) async {
    final repository = await _pump(tester);
    repository.outcome = WriteOutcome.queued;

    await _touchRound(tester, 'Bouclier');
    await tester.pumpAndSettle();
    expect(repository.writes, [(2, false)]);
    expect(
      find.text(
        'Hors ligne : sera synchronisé dès que la connexion '
        'revient.',
      ),
      findsOneWidget,
    );
    expect(spellMarkerGlyph(tester, 'Bouclier'), SheetGlyph.bookmarkOutline);
    expect(spellToggleEnabled(tester, 'Bouclier'), isTrue);
    expect(_count('1 / 6'), findsOneWidget);
  });

  testWidgets('avec « Non préparés », le sort préparé quitte la liste à la '
      'relecture', (tester) async {
    final repository = await _pump(tester);
    await tester.tap(find.text('Non préparés'));
    await tester.pumpAndSettle();
    expect(spellNamesInOrder(tester), ['Alarme']);

    await _touchRound(tester, 'Alarme');
    await tester.pumpAndSettle();
    expect(repository.writes, [(1, true)]);
    expect(find.text('Alarme'), findsNothing);
    expect(find.text('Aucun sort non préparé.'), findsOneWidget);
  });

  testWidgets('quitter l’onglet pendant l’envoi : aucune erreur, réglage '
      'écrit', (tester) async {
    final repository = await _pump(tester);
    repository.writeGate = Completer<void>();
    await _touchRound(tester, 'Alarme');
    await tester.tap(find.text('APT.'));
    await tester.pumpAndSettle();
    repository.writeGate!.complete();
    await tester.pumpAndSettle();
    await tester.tap(find.text('SORTS'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmark);
  });

  testWidgets('panneau « Infos » ouvert et relecture en échec derrière lui : '
      '« Préparer ce sort » envoie quand même le réglage', (tester) async {
    final repository = await _pump(tester);
    await tester.tap(find.text('Alarme'));
    await tester.pumpAndSettle();

    repository.readError = const CharacterFailure('Fiche illisible.');
    ProviderScope.containerOf(
      tester.element(find.byType(CharacterDetailScreen)),
    ).invalidate(characterDetailProvider('1'));
    await tester.pumpAndSettle();
    // L'onglet n'est plus là, le panneau si.
    expect(
      find.byType(CharacterSpellsTabBody, skipOffstage: false),
      findsNothing,
    );
    expect(find.text('Préparer ce sort'), findsOneWidget);

    await tester.tap(find.text('Préparer ce sort'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(repository.writes, [(1, true)]);
  });

  testWidgets('le lien du panneau « Infos » garde son comportement', (
    tester,
  ) async {
    final repository = await _pump(tester);
    await tester.tap(find.text('Alarme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Préparer ce sort'));
    await tester.pumpAndSettle();
    expect(repository.writes, [(1, true)]);
    expect(spellMarkerGlyph(tester, 'Alarme'), SheetGlyph.bookmark);
  });
}
