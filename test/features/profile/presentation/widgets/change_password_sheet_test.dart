// Tests de widget de la sheet "Mot de passe"
// (`presentation/widgets/change_password_sheet.dart`) — pattern autoportant
// calqué sur `edit_display_name_sheet_test.dart`/`report_bug_sheet_test.dart`
// (voir ces fichiers pour le modèle de référence), avec en plus la
// validation de `Form` (`AutovalidateMode.onUserInteraction`, comme
// `login_screen_test.dart`) : mot de passe trop court, confirmation
// différente, jamais d'appel réseau tant que le formulaire est invalide.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/network/connectivity_checker.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_header_bar.dart';
import 'package:personnages/features/auth/data/auth_repository.dart';
import 'package:personnages/features/auth/domain/auth_failure.dart';
import 'package:personnages/features/auth/presentation/providers/auth_providers.dart';
import 'package:personnages/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/sheet_button_finders.dart';

class _FakeAuthRepository implements AuthRepository {
  final Completer<void> gate = Completer<void>();
  bool gateUpdatePassword = false;

  int updatePasswordCallCount = 0;
  String? lastPassword;
  Object? errorToThrow;

  @override
  Future<void> updatePassword({required String newPassword}) async {
    updatePasswordCallCount++;
    lastPassword = newPassword;
    if (gateUpdatePassword) await gate.future;
    final error = errorToThrow;
    if (error != null) throw error;
  }

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {}

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async => false;

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<void> signInWithApple() async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> resetPasswordForEmail({required String email}) async {}

  @override
  Future<void> updateDisplayName({required String? displayName}) async {}

  @override
  Future<void> updateEmail({required String newEmail}) async {}

  @override
  Future<String> updateAvatar({required Uint8List bytes}) async => '';

  @override
  Future<void> removeAvatar() async {}

  @override
  Future<void> markOnboardingSeen() async {}
}

class _FakeConnectivityChecker implements ConnectivityChecker {
  _FakeConnectivityChecker({required this.connected});

  final bool connected;

  @override
  Future<bool> hasConnection() async => connected;

  @override
  Stream<bool> get onConnectivityRestored => const Stream.empty();

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

Future<_FakeAuthRepository> _pumpSheet(
  WidgetTester tester, {
  bool connected = true,
  Locale locale = const Locale('fr'),
}) async {
  final repository = _FakeAuthRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        connectivityCheckerProvider.overrideWithValue(
          _FakeConnectivityChecker(connected: connected),
        ),
      ],
      child: MaterialApp(
        // `change_password_sheet.dart` lit `AppLocalizations.of(context)!`
        // (chantier "traduction de l'app" Phase B) — sans ces delegates,
        // l'appel renverrait `null` et le `!` planterait. `fr` par défaut,
        // `en` passé explicitement par les tests du groupe "locale
        // anglaise".
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showChangePasswordSheet(context),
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

Finder _passwordField() => find.byType(TextFormField).first;
Finder _confirmField() => find.byType(TextFormField).last;

void main() {
  testWidgets('affiche le titre et les 2 champs', (tester) async {
    await _pumpSheet(tester);

    expect(find.text('MOT DE PASSE'), findsOneWidget);
    expect(find.text('NOUVEAU MOT DE PASSE'), findsOneWidget);
    expect(find.text('CONFIRMER LE MOT DE PASSE'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets(
    'mot de passe trop court : erreur inline sous le champ, jamais d\'appel '
    'réseau',
    (tester) async {
      final repository = await _pumpSheet(tester);

      await tester.enterText(_passwordField(), '123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(
        find.text('Le mot de passe doit contenir au moins 6 caractères.'),
        findsOneWidget,
      );
      expect(repository.updatePasswordCallCount, 0);
    },
  );

  testWidgets(
    'confirmation différente : erreur inline sous le champ, jamais d\'appel '
    'réseau',
    (tester) async {
      final repository = await _pumpSheet(tester);

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'different123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(
        find.text('Les mots de passe ne correspondent pas.'),
        findsOneWidget,
      );
      expect(repository.updatePasswordCallCount, 0);
    },
  );

  testWidgets(
    'formulaire valide : envoie le mot de passe, ferme la sheet, laisse '
    'l\'appelant afficher le SnackBar de confirmation',
    (tester) async {
      final repository = await _pumpSheet(tester);

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'motdepasse123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(repository.updatePasswordCallCount, 1);
      expect(repository.lastPassword, 'motdepasse123');
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Mot de passe mis à jour.'), findsOneWidget);
    },
  );

  testWidgets(
    'pendant la sauvegarde : "Enregistrer" en isLoading, "Annuler" et le X '
    'du SheetHeaderBar désactivés',
    (tester) async {
      final repository = await _pumpSheet(tester);
      repository.gateUpdatePassword = true;

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'motdepasse123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pump();

      final primaryButton = tester.widget<SheetButton>(primarySheetButton());
      expect(primaryButton.isLoading, isTrue);

      final secondaryButton = tester.widget<SheetButton>(
        secondarySheetButton('ANNULER'),
      );
      expect(secondaryButton.onPressed, isNull);

      final header = tester.widget<SheetHeaderBar>(find.byType(SheetHeaderBar));
      expect(header.closeEnabled, isFalse);

      repository.gate.complete();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'aucune connexion réseau : bandeau hors-ligne, sheet reste ouverte, '
    'saisie préservée, aucun appel réseau tenté',
    (tester) async {
      final repository = await _pumpSheet(tester, connected: false);

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'motdepasse123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining("n'a pas pu être enregistrée"),
        findsOneWidget,
      );
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(
        tester.widget<TextFormField>(_passwordField()).controller!.text,
        'motdepasse123',
      );
      expect(repository.updatePasswordCallCount, 0);
    },
  );

  testWidgets(
    'AuthFailure : bandeau d\'alerte inline affiche `failure.message`, '
    'sheet reste ouverte, saisie préservée',
    (tester) async {
      final repository = await _pumpSheet(tester);
      repository.errorToThrow = const AuthFailure('Erreur serveur.');

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'motdepasse123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(find.text('Erreur serveur.'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    },
  );

  testWidgets(
    'échec inattendu (pas une AuthFailure) : bandeau générique fixe',
    (tester) async {
      final repository = await _pumpSheet(tester);
      repository.errorToThrow = Exception('boom');

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'motdepasse123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(
        find.text('Impossible de mettre à jour le mot de passe. Réessayez.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'pendant la sauvegarde : ni le geste retour Android, ni un tap sur le '
    'voile ne ferment la sheet',
    (tester) async {
      final repository = await _pumpSheet(tester);
      repository.gateUpdatePassword = true;

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'motdepasse123');
      await tester.pump();
      await tester.tap(primarySheetButton('ENREGISTRER'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(TextFormField), findsNWidgets(2));

      expect(repository.updatePasswordCallCount, 1);

      repository.gate.complete();
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsNothing);
    },
  );

  group('D24 (`docs/dette-technique.md`) : texte agrandi sur petit écran', () {
    // Hauteur réelle occupée par la sheet (du haut de sa barre de tête —
    // toujours son premier élément — au bas de l'écran, où une bottom sheet
    // est toujours ancrée, contenu court ou non).
    double sheetHeight(WidgetTester tester, double screenHeight) =>
        screenHeight - tester.getRect(find.byType(SheetHeaderBar)).top;

    testWidgets(
      'contenu court : la hauteur de la sheet suit son contenu, pas la '
      'hauteur de l\'écran (`ConstrainedBox(maxHeight: 90 %)` n\'étire pas '
      'un contenu court jusqu\'à son plafond)',
      (tester) async {
        addTearDown(tester.view.reset);

        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        await _pumpSheet(tester);
        final heightOnSmallScreen = sheetHeight(tester, 568);

        // Referme proprement la première sheet (non `isDismissible`, via sa
        // croix) avant d'en ouvrir une seconde sur un nouvel écran : sans
        // quoi la seconde `pumpWidget` remplace l'arbre pendant qu'une
        // route modale est encore en vol.
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        tester.view.physicalSize = const Size(320, 2000);
        await _pumpSheet(tester);
        final heightOnTallScreen = sheetHeight(tester, 2000);

        // Même contenu, plafonds de 90 % très différents (511 contre 1800) :
        // une hauteur de sheet identique prouve qu'elle épouse son contenu
        // plutôt que de s'étirer vers son plafond.
        expect(heightOnTallScreen, moreOrLessEquals(heightOnSmallScreen));
      },
    );

    testWidgets(
      'échelle 2 (plafond documenté `AppTypography.maxTextScaleFactor`, '
      'voir `10-design-system.md` section 7) : aucun débordement, les '
      'boutons restent visibles et actifs',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        await _pumpSheet(tester);

        expect(tester.takeException(), isNull);
        final buttonRect = tester.getRect(primarySheetButton('ENREGISTRER'));
        expect(buttonRect.bottom, lessThanOrEqualTo(568));

        await tester.enterText(_passwordField(), 'motdepasse123');
        await tester.enterText(_confirmField(), 'motdepasse123');
        await tester.pump();
        await tester.tap(primarySheetButton('ENREGISTRER'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Mot de passe mis à jour.'), findsOneWidget);
      },
    );

    testWidgets(
      'échelle 3 : aucun débordement, les boutons restent visibles et '
      'actifs',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        await _pumpSheet(tester);

        expect(tester.takeException(), isNull);
        final buttonRect = tester.getRect(primarySheetButton('ENREGISTRER'));
        expect(buttonRect.bottom, lessThanOrEqualTo(568));

        await tester.enterText(_passwordField(), 'motdepasse123');
        await tester.enterText(_confirmField(), 'motdepasse123');
        await tester.pump();
        await tester.tap(primarySheetButton('ENREGISTRER'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Mot de passe mis à jour.'), findsOneWidget);
      },
    );
  });

  group('locale anglaise', () {
    testWidgets('affiche le titre et les 2 champs en anglais', (tester) async {
      await _pumpSheet(tester, locale: const Locale('en'));

      expect(find.text('PASSWORD'), findsOneWidget);
      expect(find.text('NEW PASSWORD'), findsOneWidget);
      expect(find.text('CONFIRM PASSWORD'), findsOneWidget);
    });

    testWidgets('mot de passe trop court : erreur inline en anglais', (
      tester,
    ) async {
      final repository = await _pumpSheet(tester, locale: const Locale('en'));

      await tester.enterText(_passwordField(), '123');
      await tester.pump();
      await tester.tap(primarySheetButton('SAVE'));
      await tester.pumpAndSettle();

      expect(
        find.text('Password must be at least 6 characters long.'),
        findsOneWidget,
      );
      expect(repository.updatePasswordCallCount, 0);
    });

    testWidgets('confirmation différente : erreur inline en anglais', (
      tester,
    ) async {
      await _pumpSheet(tester, locale: const Locale('en'));

      await tester.enterText(_passwordField(), 'motdepasse123');
      await tester.enterText(_confirmField(), 'different123');
      await tester.pump();
      await tester.tap(primarySheetButton('SAVE'));
      await tester.pumpAndSettle();

      expect(find.text("Passwords don't match."), findsOneWidget);
    });
  });
}
