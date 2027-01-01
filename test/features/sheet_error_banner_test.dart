// Après un échec d'enregistrement, le bandeau d'erreur se voit sans aucun geste,
// au-dessus du clavier (ticket Project #7 #418). Il est dans le pied d'« États »
// et d'« Ajouter un monstre », où il peut faire passer tout le pied sous le
// contenu, et en tête du contenu des autres fenêtres. Vraies polices.
//
// Ne jamais faire défiler entre l'échec et la vérification : `ensureVisible`
// cacherait le défaut.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/alert_banner.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/auth/data/auth_repository.dart';
import 'package:personnages/features/auth/presentation/providers/auth_providers.dart';
import 'package:personnages/features/bug_report/data/bug_report_repository.dart';
import 'package:personnages/features/bug_report/domain/bug_report_failure.dart';
import 'package:personnages/features/bug_report/presentation/providers/bug_report_providers.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_entry_edit_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_story_edit_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/conditions_sheet.dart';
import 'package:personnages/features/combat/presentation/widgets/add_monster_sheet.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/group_failure.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/features/groups/presentation/widgets/group_dissolve_sheet.dart';
import 'package:personnages/features/profile/data/data_export_repository.dart';
import 'package:personnages/features/profile/presentation/providers/data_export_providers.dart';
import 'package:personnages/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/edit_display_name_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/export_data_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/report_bug_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/l10n/app_localizations_fr.dart';

import '../core/widgets/display_scale_helpers.dart';
import '../support/fake_connectivity_checker.dart';
import '../support/fake_current_user.dart';
import '../support/fake_slot_repository.dart';
import '../support/phone_window_checks.dart';

final _l10n = AppLocalizationsFr();

/// Échoue à chaque enregistrement. [slow] : après une image d'attente, donc le
/// bandeau précédent a le temps de disparaître ; sinon avant elle, et le même
/// bandeau reste en place d'un échec à l'autre.
class _Server {
  bool slow = false;
  int attempts = 0;

  Future<T> fail<T>(T result) async {
    attempts++;
    if (slow) await Future<void>.delayed(const Duration(milliseconds: 50));
    return result;
  }
}

class _CharacterRepository extends FakeSlotRepository {
  _CharacterRepository(this.server) : super(wizardDetail());

  final _Server server;

  @override
  Future<WriteOutcome> addJournalEntry({
    required String characterId,
    required String body,
  }) => server.fail(WriteOutcome.rejectedOffline);

  @override
  Future<WriteOutcome> updateStoryFields({
    required String characterId,
    String? appearanceText,
    String? traitsText,
    String? idealsText,
    String? bondsText,
    String? flawsText,
    String? backstoryText,
    String? alliesText,
    String? featuresText,
    String? treasureText,
  }) => server.fail(WriteOutcome.rejectedOffline);
}

class _BugReportRepository implements BugReportRepository {
  _BugReportRepository(this.server);

  final _Server server;

  @override
  dynamic noSuchMethod(Invocation invocation) async {
    await server.fail(null);
    throw const BugReportFailure('x');
  }
}

class _AuthRepository implements AuthRepository {
  _AuthRepository(this.server);

  final _Server server;

  @override
  Future<void> updateEmail({required String newEmail}) => _fail();

  @override
  Future<void> updatePassword({required String newPassword}) => _fail();

  @override
  Future<void> updateDisplayName({required String? displayName}) => _fail();

  Future<void> _fail() async {
    await server.fail(null);
    throw Exception('réseau');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _ExportRepository implements DataExportRepository {
  _ExportRepository(this.server);

  final _Server server;

  @override
  Future<String> exportMyData() async {
    await server.fail(null);
    throw Exception('réseau');
  }
}

class _GroupRepository implements GroupRepository {
  _GroupRepository(this.server);

  final _Server server;

  @override
  Future<void> dissolveGroup(String groupId) async {
    await server.fail(null);
    // Deux chemins d'échec dans la fenêtre.
    throw server.slow ? Exception('réseau') : const GroupFailure('x');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Window {
  const _Window(
    this.title, {
    required this.submit,
    required this.open,
    required this.fill,
    this.banner = _alertBanner,
    this.keyboardOn,
    this.longContent = false,
  });

  final String title;

  /// Libellé affiché du bouton qui enregistre.
  final String submit;
  final void Function(BuildContext context, _Server server) open;
  final Future<void> Function(WidgetTester tester) fill;

  final Finder Function() banner;

  /// Champ focalisé, clavier ouvert, quand on enregistre.
  final Finder? keyboardOn;

  /// Le bandeau en tête est toujours hors de l'écran quand on est tout en bas.
  final bool longContent;
}

Finder _alertBanner() => find.byType(AlertBanner);

/// Icône et texte de l'erreur d'« Ajouter un monstre ».
Finder _monsterError() => find.ancestor(
  of: find.text(_l10n.combatFailureNetwork),
  matching: find.byType(Row),
);

final _windows = <_Window>[
  _Window(
    'États',
    submit: 'ENREGISTRER',
    open: (context, server) => showConditionsSheet(
      context,
      initial: const [],
      onSave: (_) => server.fail(_l10n.characterOfflineNotPersistedMessage),
    ),
    fill: (tester) => _tap(tester, find.text('À terre')),
  ),
  _Window(
    'Ajouter un monstre',
    submit: 'AJOUTER',
    banner: _monsterError,
    open: (context, server) => showAddMonsterSheet(
      context,
      onSubmit: ({required name, required initiative, required count}) =>
          server.fail(_l10n.combatFailureNetwork),
      existingNames: () => const [],
    ),
    fill: (tester) => tester.enterText(_monsterName, 'Gobelin'),
    keyboardOn: _monsterName,
  ),
  _Window(
    "Modifier l'histoire",
    submit: 'ENREGISTRER',
    open: (context, server) => showCharacterStoryEditSheet(
      context,
      characterId: '1',
      detail: wizardDetail(),
    ),
    fill: (tester) => tester.enterText(find.byType(TextField).last, 'Or'),
    keyboardOn: find.byType(TextField).last,
    longContent: true,
  ),
  _Window(
    'Signaler un bug',
    submit: 'ENVOYER',
    open: (context, server) => showReportBugSheet(context),
    fill: (tester) async {
      await tester.enterText(find.byType(TextField).first, 'Titre');
      await tester.enterText(find.byType(TextField).last, 'Description');
    },
    longContent: true,
  ),
  _Window(
    'Ajouter une note',
    submit: 'ENREGISTRER',
    open: _openJournal,
    fill: (tester) => tester.enterText(find.byType(TextField), 'Une note'),
    keyboardOn: find.byType(TextField),
  ),
  _Window(
    'Ajouter une note de 40 lignes',
    submit: 'ENREGISTRER',
    open: _openJournal,
    fill: (tester) => tester.enterText(
      find.byType(TextField),
      List.filled(40, 'Une ligne').join('\n'),
    ),
    keyboardOn: find.byType(TextField),
    longContent: true,
  ),
  _Window(
    'Adresse email',
    submit: 'ENREGISTRER',
    open: (context, server) =>
        showChangeEmailSheet(context, currentEmail: 'camille@exemple.fr'),
    fill: (tester) =>
        tester.enterText(find.byType(TextField), 'nouveau@exemple.fr'),
    keyboardOn: find.byType(TextField),
  ),
  _Window(
    'Mot de passe',
    submit: 'ENREGISTRER',
    open: (context, server) => showChangePasswordSheet(context),
    fill: (tester) async {
      await tester.enterText(find.byType(TextField).first, 'motdepasse123');
      await tester.enterText(find.byType(TextField).last, 'motdepasse123');
    },
    keyboardOn: find.byType(TextField).last,
  ),
  _Window(
    'Pseudo',
    submit: 'ENREGISTRER',
    open: (context, server) => showEditDisplayNameSheet(context),
    fill: (tester) => tester.enterText(find.byType(TextField), 'Camille'),
    keyboardOn: find.byType(TextField),
  ),
  // Aucun champ, donc jamais de clavier.
  _Window(
    'Export de mes données',
    submit: _l10n.profileExportDataGenerate.toUpperCase(),
    open: (context, server) => showExportDataSheet(context),
    fill: (tester) async {},
  ),
  _Window(
    'Dissoudre le groupe',
    submit: _l10n.groupDissolveConfirm.toUpperCase(),
    open: (context, server) =>
        showGroupDissolveSheet(context, groupId: 'g', groupName: 'Les Lames'),
    fill: (tester) async {
      await _tap(tester, _button(_l10n.groupDissolveContinue.toUpperCase()));
      await tester.enterText(find.byType(TextField), 'Les Lames');
    },
    keyboardOn: find.byType(TextField),
  ),
];

void _openJournal(BuildContext context, _Server server) =>
    showJournalEntryEditSheet(context, characterId: '1');

/// [label] : libellé affiché, donc en majuscules.
Finder _button(String label) => find.widgetWithText(SheetButton, label);

final _monsterName = find.byKey(const Key('combatMonsterName'));

Future<_Server> _open(
  WidgetTester tester,
  _Window window, {
  required Size size,
  required double scale,
}) async {
  final server = _Server();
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
        characterRepositoryProvider.overrideWithValue(
          _CharacterRepository(server),
        ),
        bugReportRepositoryProvider.overrideWithValue(
          _BugReportRepository(server),
        ),
        currentUserFromTestOverride,
        authRepositoryProvider.overrideWithValue(_AuthRepository(server)),
        dataExportRepositoryProvider.overrideWithValue(
          _ExportRepository(server),
        ),
        groupRepositoryProvider.overrideWithValue(_GroupRepository(server)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => window.open(context, server),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, find.text('go'));
  return server;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Tout en bas de la fenêtre, pied compris s'il défile.
Future<void> _scrollToEnd(WidgetTester tester) async {
  final scrollables = find.descendant(
    of: find.byType(SheetWindow),
    // Pas le défilement interne d'un champ.
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable &&
          widget.axisDirection == AxisDirection.down &&
          widget.restorationId != 'editable',
    ),
  );
  for (final state in tester.stateList<ScrollableState>(scrollables)) {
    state.position.jumpTo(state.position.maxScrollExtent);
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final window in _windows) {
    group(window.title, () {
      for (final size in phoneSizes) {
        for (final scale in [1.0, 1.5, 2.0, 3.0]) {
          testWidgets('${size.width.toInt()}×${size.height.toInt()}, ×$scale : '
              'bandeau visible après chaque échec', (tester) async {
            final server = await _open(
              tester,
              window,
              size: size,
              scale: scale,
            );
            await window.fill(tester);
            await tester.pumpAndSettle();
            if (window.keyboardOn case final field?) {
              await tester.ensureVisible(field);
              await openKeyboardOn(tester, field);
            }

            for (final (index, slow) in [false, false, true].indexed) {
              final reason = 'échec ${index + 1}, attente : $slow';
              await _scrollToEnd(tester);
              if (window.longContent) {
                expect(
                  window.banner().hitTestable(),
                  findsNothing,
                  reason: reason,
                );
              }
              server.slow = slow;
              await tester.tap(_button(window.submit));
              await tester.pump();
              await tester.pumpAndSettle();

              expect(server.attempts, index + 1, reason: reason);
              expectBannerVisible(tester, window.banner(), reason: reason);
              expect(tester.takeException(), isNull, reason: reason);
            }
          });
        }
      }
    });
  }
}
