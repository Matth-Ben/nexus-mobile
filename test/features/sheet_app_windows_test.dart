// Les fenêtres du profil, des groupes, du combat et de la synchro au modèle
// `SheetWindow` (ticket Project #7 #418, lot 4 de la spec) : titre lu en casse
// normale, tout atteignable sur de petits téléphones en grande police, clavier
// fermé ou ouvert, fermeture bloquée pendant un enregistrement. Vraies polices.
//
// N° 60 et 61 : `xml_import_review_screen_test.dart`. Pieds :
// `sheet_footer_windows_test.dart`. Résultat des actions : tests propres des
// fenêtres dans `profile/`, `groups/` et `combat/`, n° 62 dans
// `core/widgets/sync_alerts_sheet_test.dart`.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/sync_alert_store.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/sync/sync_alerts_panel_providers.dart';
import 'package:personnages/core/sync/sync_clock_provider.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/tile_surface.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/core/widgets/sync_alerts_sheet.dart';
import 'package:personnages/features/auth/data/auth_repository.dart';
import 'package:personnages/features/auth/presentation/providers/auth_providers.dart';
import 'package:personnages/features/bug_report/data/bug_report_repository.dart';
import 'package:personnages/features/bug_report/presentation/providers/bug_report_providers.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_header_bar.dart';
import 'package:personnages/features/combat/presentation/widgets/add_monster_sheet.dart';
import 'package:personnages/features/combat/presentation/widgets/initiative_sheet.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/group_treasure.dart';
import 'package:personnages/features/groups/presentation/group_create_screen.dart';
import 'package:personnages/features/groups/presentation/group_join_screen.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/features/groups/presentation/widgets/claim_group_treasure_currency_sheet.dart';
import 'package:personnages/features/groups/presentation/widgets/group_dissolve_sheet.dart';
import 'package:personnages/features/profile/data/data_export_repository.dart';
import 'package:personnages/features/profile/presentation/providers/data_export_providers.dart';
import 'package:personnages/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/device_permissions_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/edit_display_name_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/export_data_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/report_bug_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../core/widgets/display_scale_helpers.dart';
import '../support/fake_connectivity_checker.dart';
import '../support/fake_current_user.dart';
import '../support/phone_window_checks.dart';

class _Window {
  const _Window(
    this.number,
    this.title, {
    required this.english,
    required this.open,
    this.fields = 0,
    this.last,
    this.reach,
    this.name,
  });

  /// Numéro de la fenêtre dans le tableau de la spec.
  final int number;

  /// En casse normale ; affiché en majuscules.
  final String title;
  final String english;
  final Future<Object?> Function(BuildContext context) open;

  /// Champs de saisie affichés, après [reach].
  final int fields;

  /// Dernier élément d'un long contenu.
  final Finder? last;

  /// Gestes à faire avant de vérifier la fenêtre.
  final Future<void> Function(WidgetTester tester)? reach;

  /// Précision pour deux états d'une même fenêtre.
  final String? name;

  @override
  String toString() => ['n° $number', title, ?name].join(', ');
}

/// Les écritures attendent [gate].
class _AuthRepository implements AuthRepository {
  _AuthRepository(this.gate);

  final Completer<String> gate;

  @override
  Future<void> updateEmail({required String newEmail}) => gate.future;

  @override
  Future<void> updatePassword({required String newPassword}) => gate.future;

  @override
  Future<void> updateDisplayName({required String? displayName}) => gate.future;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _ExportRepository implements DataExportRepository {
  _ExportRepository(this.gate);

  final Completer<String> gate;

  @override
  Future<String> exportMyData() => gate.future;
}

class _BugReportRepository implements BugReportRepository {
  _BugReportRepository(this.gate);

  final Completer<String> gate;

  @override
  dynamic noSuchMethod(Invocation invocation) => gate.future;
}

class _GroupRepository implements GroupRepository {
  _GroupRepository(this.gate);

  final Completer<String> gate;

  @override
  Future<void> dissolveGroup(String groupId) => gate.future;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

const _groupName = 'Les Lames';

final _characters = [
  for (var i = 1; i <= 8; i++)
    CharacterSummary(
      id: '$i',
      name: 'Perso $i',
      raceName: 'Elfe',
      className: 'Magicienne',
      level: i,
    ),
];

final _alerts = [
  for (var i = 1; i <= 8; i++)
    SyncAlert(
      id: i,
      ownerId: 'user-1',
      kind: i.isEven ? SyncAlertKind.abandon : SyncAlertKind.conflict,
      characterId: '$i',
      characterName: 'Perso $i',
      dataKind: 'spell_slot',
      serverValue: const {'level': 3, 'remaining': 1, 'max': 3},
      createdAt: DateTime(2026, 12, 30, 12),
    ),
];

Future<Object?> _push(BuildContext context, Widget page) =>
    Navigator.of(context)
        .push<Object?>(MaterialPageRoute(builder: (_) => page));

/// Ouvre la fenêtre « Choisir ton rôle » depuis sa page.
Future<void> _openRole(WidgetTester tester) =>
    _tap(tester, find.byIcon(Icons.chevron_right));

final _windows = <_Window>[
  _Window(
    48,
    'Adresse email',
    english: 'Email address',
    open: (context) =>
        showChangeEmailSheet(context, currentEmail: 'camille@exemple.fr'),
    fields: 1,
  ),
  _Window(
    49,
    'Mot de passe',
    english: 'Password',
    open: showChangePasswordSheet,
    fields: 2,
  ),
  _Window(
    50,
    'Gestion des autorisations appareil',
    english: 'Device permissions management',
    open: showDevicePermissionsSheet,
  ),
  _Window(
    51,
    'Pseudo',
    english: 'Nickname',
    open: showEditDisplayNameSheet,
    fields: 1,
  ),
  _Window(
    52,
    'Export de mes données',
    english: 'Export my data',
    open: showExportDataSheet,
  ),
  _Window(
    53,
    'Signaler un bug',
    english: 'Report a bug',
    open: showReportBugSheet,
    fields: 2,
    last: find.text('Ajouter une capture'),
  ),
  _Window(
    54,
    'Choisir ton rôle',
    english: 'Choose your role',
    name: 'création',
    open: (context) => _push(context, const GroupCreateScreen()),
    reach: _openRole,
    // La carte ne reçoit pas l'appui, sa ligne oui.
    last: find.widgetWithText(InkWell, 'Perso 8').last,
  ),
  _Window(
    55,
    'Choisir ton rôle',
    english: 'Choose your role',
    name: 'arrivée',
    open: (context) => _push(context, const GroupJoinScreen()),
    reach: _openRole,
    last: find.text('Perso 8'),
  ),
  _Window(
    56,
    "S'attribuer de la monnaie",
    english: 'Claim currency',
    open: (context) => showClaimGroupTreasureCurrencySheet(
      context,
      treasure: const GroupTreasure(
        groupId: 'g',
        currencyGp: 120,
        currencySp: 45,
        currencyCp: 80,
        currencyPp: 3,
        currencyEp: 6,
      ),
      onApply: (_) {},
    ),
    fields: 5,
  ),
  _Window(
    57,
    'Dissoudre le groupe',
    english: 'Dissolve group',
    name: 'avertissement',
    open: (context) =>
        showGroupDissolveSheet(context, groupId: 'g', groupName: _groupName),
  ),
  _Window(
    57,
    'Dissoudre le groupe',
    english: 'Dissolve group',
    name: 'confirmation',
    open: (context) =>
        showGroupDissolveSheet(context, groupId: 'g', groupName: _groupName),
    reach: (tester) => _tap(tester, _footerButtons(tester).last),
    fields: 1,
  ),
  _Window(
    58,
    'Ajouter un monstre',
    english: 'Add a monster',
    open: (context) => showAddMonsterSheet(
      context,
      onSubmit: ({required name, required initiative, required count}) async =>
          null,
      existingNames: () => const ['Gobelin 1'],
    ),
    fields: 2,
  ),
  _Window(
    59,
    'Initiative de Brun',
    english: "Brun's initiative",
    open: (context) => showInitiativeSheet(
      context,
      participantName: 'Brun',
      rollModifier: 2,
      showDexHelp: true,
      primaryLabel: 'Envoyer au MJ',
      helpText: _initiativeHelp,
    ),
    fields: 1,
    last: find.text(_initiativeHelp),
  ),
  _Window(
    62,
    'Alertes de synchro',
    english: 'Sync alerts',
    open: showSyncAlertsSheet,
    last: find.textContaining('Perso 1'),
  ),
];

const _initiativeHelp = 'Le MJ peut encore corriger cette valeur.';

Future<void> _open(
  WidgetTester tester,
  _Window window, {
  Size size = const Size(390, 844),
  double scale = 1,
  Locale locale = const Locale('fr'),
  Completer<String>? gate,
}) async {
  final pending = gate ?? Completer<String>();
  // Une fenêtre restée ouverte garderait les anciens réglages.
  await tester.pumpWidget(const SizedBox.shrink());
  await useScaledView(
    tester,
    scale: scale,
    width: size.width,
    height: size.height,
  );
  usePhoneMargins(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectivityCheckerProvider.overrideWithValue(
          FakeConnectivityChecker(connected: true),
        ),
        currentUserFromTestOverride,
        authRepositoryProvider.overrideWithValue(_AuthRepository(pending)),
        dataExportRepositoryProvider.overrideWithValue(
          _ExportRepository(pending),
        ),
        bugReportRepositoryProvider.overrideWithValue(
          _BugReportRepository(pending),
        ),
        groupRepositoryProvider.overrideWithValue(_GroupRepository(pending)),
        charactersProvider.overrideWith((ref) async => _characters),
        sortedSyncAlertsProvider.overrideWith((_) => Stream.value(_alerts)),
        syncClockProvider.overrideWithValue(() => DateTime(2026, 12, 30, 13)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => window.open(context),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, find.text('go'));
  await window.reach?.call(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _frame = find.byType(SheetWindow);
final _close = find.descendant(
  of: _frame,
  matching: find.byType(SheetRoundButton),
);

/// Boutons du pied de la fenêtre.
List<Finder> _footerButtons(WidgetTester tester) {
  final buttons = find.descendant(
    of: find.byType(SheetFooter),
    matching: find.byType(SheetButton),
  );
  return [
    for (var i = 0; i < tester.widgetList(buttons).length; i++) buttons.at(i),
  ];
}

Future<void> _expectLastReachable(
  WidgetTester tester,
  Finder last,
  String reason,
) async {
  final inWindow = find.descendant(of: _frame, matching: last);
  await tester.ensureVisible(inWindow);
  await tester.pumpAndSettle();
  expect(inWindow.hitTestable(), findsOneWidget, reason: reason);
}

/// Bloc coloré qui entoure [text].
Color? _tileColor(WidgetTester tester, Finder text) => tester
    .widgetList<DecoratedBox>(
      find.ancestor(of: text, matching: find.byType(DecoratedBox)),
    )
    .map((box) => (box.decoration as BoxDecoration).color)
    .firstWhere((color) => color != null);

void main() {
  setUpAll(loadAppFonts);

  test('les fenêtres 48 à 62 y sont, sauf celles de l\'import', () {
    expect(
      {for (final window in _windows) window.number},
      {
        for (var number = 48; number <= 62; number++)
          if (number != 60 && number != 61) number,
      },
    );
  });

  for (final window in _windows) {
    testWidgets('$window : titre lu en casse normale, fermée par la croix', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester, window);

      expect(
        find.descendant(
          of: _frame,
          matching: find.text(window.title.toUpperCase()),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(window.title)),
        isSemantics(label: window.title, isHeader: true),
      );
      expect(
        find.descendant(of: _frame, matching: find.byType(TextField)),
        findsNWidgets(window.fields),
      );

      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(_frame, findsNothing);
      handle.dispose();
    });

    testWidgets('$window : tout atteignable sur de petits téléphones, de ×1 à '
        '×3, clavier fermé puis ouvert', (tester) async {
      for (final size in phoneSizes) {
        for (final scale in [1.0, 1.5, 3.0]) {
          final reason = '${size.width}x${size.height}, ×$scale';
          void expectUnderStatusBar(String reason) => expect(
            tester.getRect(_frame).top,
            greaterThanOrEqualTo(24 + SheetWindow.defaultTopGap - 0.01),
            reason: reason,
          );

          await _open(tester, window, size: size, scale: scale);
          expect(tester.takeException(), isNull, reason: reason);
          expectUnderStatusBar(reason);
          await expectFooterReachable(
            tester,
            _footerButtons(tester),
            reason: reason,
          );
          if (window.last case final last?) {
            await _expectLastReachable(tester, last, reason);
          }

          for (var index = 0; index < window.fields; index++) {
            final field = find
                .descendant(of: _frame, matching: find.byType(TextField))
                .at(index);
            final fieldReason = '$reason, clavier sur le champ $index';
            await tester.ensureVisible(field);
            await openKeyboardOn(tester, field);
            expect(tester.takeException(), isNull, reason: fieldReason);
            expectCaretVisible(tester, field, reason: fieldReason);
            expectUnderStatusBar(fieldReason);
          }
          if (window.fields == 0) continue;
          await expectFooterReachable(
            tester,
            _footerButtons(tester),
            reason: '$reason, clavier ouvert',
          );
          if (window.last case final last?) {
            await _expectLastReachable(tester, last, '$reason, clavier');
          }
          expect(_close.hitTestable(), findsOneWidget, reason: reason);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('$window : anglais, 320×568 à ×3', (tester) async {
      await _open(
        tester,
        window,
        size: const Size(320, 568),
        scale: 3,
        locale: const Locale('en'),
      );
      expect(tester.takeException(), isNull);
      expect(tester.widget<SheetWindow>(_frame).title, window.english);
    });
  }

  group('fermeture bloquée pendant un enregistrement', () {
    Future<void> fill(WidgetTester tester, List<String> values) async {
      for (final (index, value) in values.indexed) {
        await tester.enterText(find.byType(TextField).at(index), value);
      }
    }

    for (final (number, values) in [
      (48, ['nouveau@exemple.fr']),
      (49, ['motdepasse123', 'motdepasse123']),
      (51, ['Camille']),
      (52, <String>[]),
      (53, ['Titre', 'Description']),
      (57, [_groupName]),
    ]) {
      final window = _windows.lastWhere((window) => window.number == number);
      testWidgets('$window : ni la croix, ni ANNULER, ni le voile, ni le '
          'retour, ni le glissement ; de nouveau possible après un échec', (
        tester,
      ) async {
        final gate = Completer<String>();
        await _open(tester, window, gate: gate);
        await fill(tester, values);
        await tester.pumpAndSettle();
        final [cancel, submit] = _footerButtons(tester);
        await tester.tap(submit);
        await tester.pump();
        expect(tester.widget<SheetButton>(submit).isLoading, isTrue);

        // Pas de `pumpAndSettle` : l'indicateur d'attente tourne.
        Future<void> expectStillOpen(String gesture) async {
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(_frame.hitTestable(), findsOneWidget, reason: gesture);
        }

        await tester.tap(_close);
        await expectStillOpen('croix');
        await tester.tap(cancel, warnIfMissed: false);
        await expectStillOpen('ANNULER');
        await tester.tapAt(const Offset(195, 10));
        await expectStillOpen('voile');
        await tester.binding.handlePopRoute();
        await expectStillOpen('retour');
        await tester.flingFrom(
          tester.getTopLeft(_frame) + const Offset(195, 10),
          const Offset(0, 700),
          2000,
        );
        await expectStillOpen('glissement');

        gate.completeError(Exception('réseau'));
        await tester.pumpAndSettle();
        expect(_frame, findsOneWidget);
        await tester.tap(_close);
        await tester.pumpAndSettle();
        expect(_frame, findsNothing);
      });
    }
  });

  for (final (number, page) in [
    (54, GroupCreateScreen),
    (55, GroupJoinScreen),
  ]) {
    testWidgets('n° $number : les blocs de la fenêtre changent de fond, pas '
        'ceux de la page', (tester) async {
      final window = _windows.singleWhere((window) => window.number == number);
      await _open(tester, window);

      expect(
        _tileColor(
          tester,
          find.descendant(
            of: _frame,
            matching: find.textContaining('MJ — sans personnage'),
          ),
        ),
        AppColors.parchmentBg,
      );
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(
        _tileColor(
          tester,
          find.descendant(
            of: find.byType(page),
            matching: find.byIcon(Icons.chevron_right),
          ),
        ),
        AppColors.parchmentCard,
      );
    });
  }

  for (final number in [58, 59]) {
    testWidgets(
      'n° $number : le lanceur de d20 garde les couleurs des fenêtres '
      'de dé',
      (tester) async {
        final window = _windows.singleWhere(
          (window) => window.number == number,
        );
        await _open(tester, window);
        await _tap(tester, find.text('LANCER UN D20'));

        final header = find.byType(DiceSheetHeaderBar);
        expect(TileSurface.of(tester.element(header)), AppColors.parchmentCard);
      },
    );
  }
}
