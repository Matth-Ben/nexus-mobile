// « Choisir ton rôle » à la création et à l'arrivée dans un groupe (ticket
// Project #7 #418) : une seule carte (`GroupRoleTile`), comparée côte à côte.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/portrait_frame.dart';
import 'package:personnages/core/widgets/selection_radio.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/groups/presentation/group_create_screen.dart';
import 'package:personnages/features/groups/presentation/group_join_screen.dart';
import 'package:personnages/features/groups/presentation/widgets/group_role_tile.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../core/widgets/display_scale_helpers.dart';
import '../../../support/fake_connectivity_checker.dart';
import '../../../support/fake_current_user.dart';

const _characters = [
  CharacterSummary(
    id: '1',
    name: 'Kaelin',
    raceName: 'Elfe',
    className: 'Magicienne',
    level: 5,
    currentHp: 22,
    maxHp: 30,
    armorClass: 13,
  ),
  CharacterSummary(
    id: '2',
    name: 'Brunhild',
    raceName: 'Naine',
    className: 'Guerrière',
    level: 3,
  ),
];

/// Un mort et un archivé, aux noms longs pour la grande police.
const _outOfPlay = [
  CharacterSummary(
    id: '3',
    name: 'Thorgrimaldus le Terrible',
    raceName: 'Demi-elfe',
    className: 'Guerrière',
    level: 3,
    currentHp: 0,
    maxHp: 12,
    isDead: true,
  ),
  CharacterSummary(
    id: '4',
    name: 'Aliénor de Hautefort',
    raceName: 'Demi-orque',
    className: 'Barbare',
    level: 12,
    isArchived: true,
  ),
];

const _gameMaster = 'MJ — sans personnage';
const _roles = [_gameMaster, 'Kaelin', 'Brunhild'];

/// Dessin d'une carte, relevé à l'écran.
typedef _Drawing = ({
  Rect card,
  BoxDecoration decoration,
  Rect portrait,
  Offset title,
  Rect radio,
  bool selected,
});

void main() {
  setUpAll(loadAppFonts);

  Future<void> openPicker(WidgetTester tester) async {
    final chevron = find.byIcon(Icons.chevron_right);
    await tester.ensureVisible(chevron);
    await tester.pumpAndSettle();
    await tester.tap(chevron);
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    List<CharacterSummary> characters = _characters,
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    await useScaledView(
      tester,
      scale: scale,
      width: size.width,
      height: size.height,
    );
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          connectivityCheckerProvider.overrideWithValue(
            FakeConnectivityChecker(connected: true),
          ),
          currentUserFromTestOverride,
          charactersProvider.overrideWith((ref) async => characters),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openPicker(tester);
  }

  Finder tile(String role) =>
      find.ancestor(of: find.text(role), matching: find.byType(GroupRoleTile));

  Finder inTile(String role, Type type) =>
      find.descendant(of: tile(role), matching: find.byType(type));

  _Drawing drawing(WidgetTester tester, String role) {
    final frame = tester.widget<Container>(inTile(role, Container).first);
    return (
      card: tester.getRect(tile(role)),
      decoration: frame.decoration! as BoxDecoration,
      portrait: tester.getRect(inTile(role, PortraitFrame)),
      title: tester.getTopLeft(
        find.descendant(of: tile(role), matching: find.text(role)),
      ),
      radio: tester.getRect(inTile(role, SelectionRadio)),
      selected: tester
          .widget<SelectionRadio>(inTile(role, SelectionRadio))
          .selected,
    );
  }

  Map<String, _Drawing> drawings(WidgetTester tester) => {
    for (final role in _roles) role: drawing(tester, role),
  };

  /// Choisit [role], ce qui ferme la fenêtre, puis la rouvre.
  Future<void> choose(WidgetTester tester, String role) async {
    // La page derrière affiche aussi le rôle choisi.
    await tester.tap(tile(role));
    await tester.pumpAndSettle();
    expect(find.byType(GroupRoleTile), findsNothing);
    await openPicker(tester);
  }

  const pages = {
    'création (n° 54)': GroupCreateScreen(),
    'arrivée (n° 55)': GroupJoinScreen(),
  };

  testWidgets('les deux fenêtres dessinent la même carte', (tester) async {
    final seen = <Map<String, _Drawing>>[];
    for (final page in pages.values) {
      await pumpPage(tester, page);
      await choose(tester, 'Kaelin');
      seen.add(drawings(tester));
    }

    final [create, join] = seen;
    for (final role in _roles) {
      final (a, b) = (create[role]!, join[role]!);
      expect(a.decoration, b.decoration, reason: role);
      expect(a.selected, b.selected, reason: role);
      expect(a.card.left, b.card.left, reason: role);
      expect(a.card.width, b.card.width, reason: role);
      expect(a.portrait.size, b.portrait.size, reason: role);
      expect(a.portrait.left, b.portrait.left, reason: role);
      expect(a.title.dx, b.title.dx, reason: role);
      expect(a.radio.left, b.radio.left, reason: role);
    }
  });

  for (final MapEntry(key: name, value: page) in pages.entries) {
    group(name, () {
      testWidgets('carte choisie en doré, rond dans la carte, écart de 10', (
        tester,
      ) async {
        await pumpPage(tester, page);
        await choose(tester, 'Kaelin');

        final all = drawings(tester);
        for (final MapEntry(key: role, value: d) in all.entries) {
          final chosen = role == 'Kaelin';
          final border = d.decoration.border! as Border;
          expect(d.selected, chosen, reason: role);
          // `RejoindreChoixPersonnage.dc.html:43`.
          expect(border.top.width, chosen ? 3 : 2, reason: role);
          expect(
            border.top.color,
            chosen ? AppColors.goldEnd : AppColors.woodLight,
            reason: role,
          );
          expect(d.decoration.color, AppColors.parchmentBg, reason: role);
          expect(d.portrait.size, const Size.square(44), reason: role);
          expect(d.radio.size, const Size.square(20), reason: role);
          // Bord + marge, à droite comme à gauche.
          expect(d.card.right - d.radio.right, 2 + AppSpacing.md);
          expect(d.portrait.left - d.card.left, 2 + AppSpacing.md);
          expect(d.radio.center.dy, closeTo(d.card.center.dy, 0.5));
        }
        final cards = [for (final role in _roles) all[role]!.card];
        for (var i = 1; i < cards.length; i++) {
          expect(
            cards[i].top - cards[i - 1].bottom,
            closeTo(AppSpacing.sm, 0.01),
          );
        }
      });

      testWidgets('choisir ne déplace ni la carte ni son contenu', (
        tester,
      ) async {
        await pumpPage(tester, page);
        final before = drawings(tester);
        for (final role in _roles) {
          await choose(tester, role);
          final after = drawings(tester);
          expect(after[role]!.selected, isTrue);
          for (final other in _roles) {
            final (a, b) = (before[other]!, after[other]!);
            expect(b.card, a.card, reason: '$role choisi, $other');
            expect(b.portrait, a.portrait, reason: '$role choisi, $other');
            expect(b.title, a.title, reason: '$role choisi, $other');
            expect(b.radio, a.radio, reason: '$role choisi, $other');
          }
        }
      });

      // L'arrivée n'affiche que le nom (dette D450).
      final showsStatus = page is GroupCreateScreen;
      for (final scale in [1.0, 3.0]) {
        testWidgets('mort et archivé, 320×568, ×$scale : '
            '${showsStatus ? 'statut affiché' : 'nom seul'}, choix possible, '
            'sans débordement', (tester) async {
          await pumpPage(
            tester,
            page,
            characters: _outOfPlay,
            size: const Size(320, 568),
            scale: scale,
          );
          expect(tester.takeException(), isNull);

          for (final character in _outOfPlay) {
            final card = tile(character.name);
            await tester.ensureVisible(card);
            await tester.pumpAndSettle();
            expect(
              find.descendant(
                of: card,
                matching: find.text(character.isDead ? 'MORT' : 'ARCHIVÉ'),
              ),
              showsStatus ? findsOneWidget : findsNothing,
            );
            final bounds = tester.getRect(card);
            expect(bounds.left, greaterThanOrEqualTo(AppSpacing.sheetSide));
            expect(bounds.right, lessThanOrEqualTo(320 - AppSpacing.sheetSide));
            for (final text in inTile(character.name, Text).evaluate()) {
              final rect = tester.getRect(find.byWidget(text.widget));
              expect(bounds.expandToInclude(rect), bounds, reason: '$text');
            }

            await choose(tester, character.name);
            expect(drawing(tester, character.name).selected, isTrue);
            expect(tester.takeException(), isNull);
          }
        });
      }
    });
  }

  testWidgets('contenus propres à chaque fenêtre', (tester) async {
    const summary = 'Elfe · Magicienne · Niv. 5';
    const subtitle = 'Suit le groupe sans fiche de personnage.';

    await pumpPage(tester, pages.values.first);
    expect(
      find.descendant(of: tile('Kaelin'), matching: find.text(summary)),
      findsOneWidget,
    );
    expect(find.text(subtitle), findsNothing);

    await pumpPage(tester, pages.values.last);
    expect(inTile('Kaelin', Text), findsOneWidget);
    expect(
      find.descendant(of: tile(_gameMaster), matching: find.text(subtitle)),
      findsOneWidget,
    );
  });
}
