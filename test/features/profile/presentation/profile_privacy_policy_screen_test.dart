// Tests de widget de l'écran "Politique de confidentialité"
// (`presentation/profile_privacy_policy_screen.dart`) — bandeau bois
// "POLITIQUE DE CONFIDENTIALITÉ" + retour, gabarit "texte légal long" (pas
// de carte englobante, sections `LegalSectionBlock` séparées par un
// `Divider`), texte final validé par le chef de projet (contrôlé par
// sondage plutôt qu'exhaustivement, voir les tests ci-dessous), pied de
// page "Dernière mise à jour".

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/legal_section_block.dart';
import 'package:personnages/core/widgets/wood_back_button.dart';
import 'package:personnages/features/profile/presentation/profile_privacy_policy_screen.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _pumpScreen(
  WidgetTester tester, {
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    MaterialApp.router(
      // `ProfilePrivacyPolicyScreen` lit `AppLocalizations.of(context)!`
      // (chantier "traduction de l'app" Phase B) — sans ces delegates,
      // l'appel renverrait `null` et le `!` planterait. `fr` par défaut,
      // `en` passé explicitement par les tests du groupe "locale anglaise".
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      routerConfig: GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => context.push('/profile/privacy/policy'),
                  child: const Text('Ouvrir'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/profile/privacy/policy',
            builder: (context, state) => const ProfilePrivacyPolicyScreen(),
          ),
        ],
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('affiche le bandeau bois "POLITIQUE DE CONFIDENTIALITÉ"', (
    tester,
  ) async {
    await _pumpScreen(tester);

    expect(find.text('POLITIQUE DE CONFIDENTIALITÉ'), findsOneWidget);
  });

  testWidgets('affiche les 8 sections attendues, dans l\'ordre', (
    tester,
  ) async {
    await _pumpScreen(tester);

    for (final title in const [
      'Introduction',
      '1. Qui est responsable de tes données',
      '2. Données collectées',
      '3. Ce que nous ne collectons pas',
      '4. Pourquoi nous utilisons ces données',
      '5. Avec qui tes données sont partagées',
      '6. Durée de conservation',
      '7. Tes droits',
      '8. Sécurité',
      '9. Modifications de cette politique',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.byType(LegalSectionBlock), findsNWidgets(10));
  });

  testWidgets(
    'affiche le contenu exact (échantillon : responsable du traitement, '
    'sous-traitants, signalements de bug sans e-mail)',
    (tester) async {
      await _pumpScreen(tester);

      expect(
        find.text(
          'Responsable du traitement : Matthias Benoit, éditeur de Nexus '
          'JDR. Contact : support@nexus-jdr.app.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('• Google Firebase'), findsNWidgets(2));
      expect(find.textContaining('• PostHog'), findsOneWidget);
      expect(
        find.textContaining('sans ton adresse e-mail ni ton nom'),
        findsOneWidget,
      );
      expect(find.textContaining('COMPLÉTER'), findsNothing);
    },
  );

  testWidgets(
    'mentionne Firebase Crashlytics distinctement de la ligne Firebase '
    '(notifications/Analytics), toujours actif et non désactivable depuis '
    "l'app",
    (tester) async {
      await _pumpScreen(tester);

      expect(
        find.textContaining('• Google Firebase Crashlytics'),
        findsOneWidget,
      );
      expect(
        find.textContaining('ne peut pas être désactivé depuis l\'app'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'mentionne Resend pour les e-mails transactionnels (confirmation de '
    'compte, réinitialisation de mot de passe)',
    (tester) async {
      await _pumpScreen(tester);

      expect(
        find.text(
          '• Resend — envoi des e-mails transactionnels (confirmation de '
          'compte, réinitialisation de mot de passe).',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('sépare chaque section par un Divider (9 séparateurs pour '
      '10 sections, jamais après la dernière)', (tester) async {
    await _pumpScreen(tester);

    expect(find.byType(Divider), findsNWidgets(9));
  });

  testWidgets('affiche le pied de page "Dernière mise à jour"', (tester) async {
    await _pumpScreen(tester);

    await tester.ensureVisible(
      find.text('Dernière mise à jour : 1er novembre 2026'),
    );
    final footer = tester.widget<Text>(
      find.text('Dernière mise à jour : 1er novembre 2026'),
    );
    expect(footer.style?.fontSize, 11);
    expect(footer.style?.color, AppColors.textMuted);
  });

  testWidgets('le bandeau bois propose un retour fonctionnel', (tester) async {
    await _pumpScreen(tester);
    expect(find.text('Ouvrir'), findsNothing);

    await tester.tap(find.byKey(WoodBackButton.buttonKey));
    await tester.pumpAndSettle();

    expect(find.text('Ouvrir'), findsOneWidget);
  });

  group('locale anglaise', () {
    testWidgets('affiche le bandeau bois et les sections en anglais', (
      tester,
    ) async {
      await _pumpScreen(tester, locale: const Locale('en'));

      expect(find.text('PRIVACY POLICY'), findsOneWidget);
      expect(find.text('Introduction'), findsOneWidget);
      expect(find.text('1. Who is responsible for your data'), findsOneWidget);
      expect(find.text('7. Your rights'), findsOneWidget);
    });
  });
}
