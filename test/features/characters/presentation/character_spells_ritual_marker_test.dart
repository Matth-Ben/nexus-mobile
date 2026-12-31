// Rituel : mot « rituel » en fin de sous-titre dans l'onglet « Sorts » (ticket
// #417) et ligne « Rituel » du panneau « Infos ». Informatifs : ils dépendent du
// seul booléen `ritual`, aucune action n'est proposée.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/presentation/widgets/character_spells_tab_body.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/spell_row_finders.dart';

const _cMarker = Key('spellConcentrationMarker');

const _ritual = CharacterSpellEntry(
  id: 1,
  name: 'Détection de la magie',
  level: 1,
  school: 'Divination',
  status: SpellStatus.prepared,
  castingTime: '1 action',
  ritual: true,
);
const _ritualConc = CharacterSpellEntry(
  id: 2,
  name: 'Vision',
  level: 1,
  school: 'Divination',
  status: SpellStatus.prepared,
  ritual: true,
  concentration: true,
  grantSource: SpellGrantSource.domain,
);
const _plain = CharacterSpellEntry(
  id: 3,
  name: 'Bouclier',
  level: 1,
  school: 'Abjuration',
  status: SpellStatus.prepared,
  castingTime: '1 réaction',
);

CharacterDetail _detail(List<CharacterSpellEntry> spells) => CharacterDetail(
  id: '1',
  name: 'Test',
  classes: const [
    CharacterDetailClassRow(
      classId: 3,
      className: 'Clerc',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: [],
      hitDie: 8,
    ),
  ],
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: const {},
  spells: spells,
);

Future<void> _pump(
  WidgetTester tester,
  List<CharacterSpellEntry> spells, {
  double scale = 1,
  Size size = const Size(390, 1600),
  Locale locale = const Locale('fr'),
  bool actionsDisabled = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: CharacterSpellsTabBody(
            detail: _detail(spells),
            onCastSpell: (_, _) {},
            onTogglePrepared: (_) {},
            actionsDisabled: actionsDisabled,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('WorkSans', 'assets/fonts/WorkSans-VariableFont_wght.ttf');
    await _loadFont('PressStart2P', 'assets/fonts/PressStart2P-Regular.ttf');
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('« rituel » dans la ligne', () {
    testWidgets('en fin de sous-titre, seulement pour un sort rituel', (
      tester,
    ) async {
      await _pump(tester, [_ritual, _plain]);

      expect(
        spellSubtitle(tester, 'Détection de la magie'),
        'Divination · action · rituel',
      );
      expect(spellSubtitle(tester, 'Bouclier'), 'Abjuration · réaction');
    });

    testWidgets('avant l\'octroi, « C » à côté du nom', (tester) async {
      await _pump(tester, [_ritualConc]);

      expect(spellSubtitle(tester, 'Vision'), 'Divination · rituel · domaine');
      expect(inSpellRow('Vision', find.byKey(_cMarker)), findsOneWidget);
    });

    testWidgets('anglais', (tester) async {
      await _pump(tester, [_ritual], locale: const Locale('en'));
      expect(
        spellSubtitle(tester, 'Détection de la magie'),
        endsWith(' · ritual'),
      );
    });

    for (final scale in [1.0, 1.25, 1.3, 2.0, 3.0]) {
      testWidgets('x$scale sur 320 dp : nom et sous-titre entiers, sans '
          'débordement', (tester) async {
        await _pump(
          tester,
          [_ritual, _ritualConc, _plain],
          scale: scale,
          size: const Size(320, 3000),
        );

        expect(tester.takeException(), isNull);
        for (final text in [
          'Détection de la magie',
          'Divination · action · rituel',
          'Vision',
          'Divination · rituel · domaine',
        ]) {
          expect(
            tester
                .renderObject<RenderParagraph>(find.text(text))
                .didExceedMaxLines,
            isFalse,
            reason: text,
          );
        }
      });
    }
  });

  group('ligne « Rituel » du panneau « Infos »', () {
    Future<void> open(
      WidgetTester tester,
      CharacterSpellEntry spell, {
      Locale locale = const Locale('fr'),
      bool actionsDisabled = false,
    }) async {
      await _pump(
        tester,
        [spell],
        locale: locale,
        actionsDisabled: actionsDisabled,
      );
      await tester.tap(find.text(spell.name));
      await tester.pumpAndSettle();
    }

    testWidgets('présente pour un rituel (FR), castingTime inchangé', (
      tester,
    ) async {
      await open(tester, _ritual);
      expect(find.text('Rituel'), findsOneWidget);
      expect(find.text("Oui · +10 min d'incantation"), findsOneWidget);
      // Le temps d'incantation reste celui de la base.
      expect(find.text('1 action'), findsOneWidget);
      expect(find.textContaining('11 min'), findsNothing);
    });

    testWidgets('valeur en gras, couleur textPrimary (pas accentTeal)', (
      tester,
    ) async {
      await open(tester, _ritual);
      final text = tester.widget<Text>(
        find.text("Oui · +10 min d'incantation"),
      );
      expect(text.style?.fontWeight, FontWeight.w700);
      expect(text.style?.color, isNot(const Color(0xFF2F7F86)));
      final concentration = tester.widget<Text>(find.text('Non').first);
      expect(text.style?.color, isNot(concentration.style?.color));
    });

    testWidgets('EN', (tester) async {
      await open(tester, _ritual, locale: const Locale('en'));
      expect(find.text('Ritual'), findsOneWidget);
      expect(find.text('Yes · +10 min casting time'), findsOneWidget);
    });

    testWidgets('absente pour un sort non rituel', (tester) async {
      await open(tester, _plain);
      expect(find.text('Rituel'), findsNothing);
      expect(find.textContaining('+10 min'), findsNothing);
    });

    testWidgets('visible en lecture seule, sans bouton ni action de rituel', (
      tester,
    ) async {
      await open(tester, _ritual, actionsDisabled: true);
      expect(find.text('Rituel'), findsOneWidget);
      expect(find.text("Oui · +10 min d'incantation"), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining('rituel'),
        ),
        findsNothing,
      );
    });

    testWidgets('aucun bouton « Lancer en rituel » même avec actions', (
      tester,
    ) async {
      await open(tester, _ritual);
      expect(find.textContaining('Lancer en rituel'), findsNothing);
    });

    testWidgets('showSpellInfoPanel readOnly : ligne présente', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showSpellInfoPanel(
                context,
                spell: _ritual,
                spellSlots: const [],
                readOnly: true,
                onCastSpell: (_, _) {},
                onTogglePrepared: (_) {},
              ),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text('Rituel'), findsOneWidget);
    });
  });
}
