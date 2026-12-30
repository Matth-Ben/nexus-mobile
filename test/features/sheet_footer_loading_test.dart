// Envoi en cours dans les fenêtres dont aucun autre test ne vérifie le blocage
// (ticket Project #7 #417, critère 21 de la spec) : un deuxième appui ne relance
// rien et le bouton de gauche ne répond pas. Il n'est bloqué que par
// `SheetFooter` : son `onPressed` ne teste plus l'état de chargement.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/features/characters/presentation/widgets/gallery_photo_upload_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/portrait_upload_sheet.dart';
import 'package:personnages/features/combat/presentation/widgets/add_monster_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../support/sheet_button_finders.dart';

/// Téléchargement qui attend [gate].
class _PendingHttpClient implements HttpClient {
  final gate = Completer<HttpClientRequest>();
  int calls = 0;

  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    calls++;
    return gate.future;
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

class _HttpOverrides extends HttpOverrides {
  _HttpOverrides(this.client);

  final HttpClient client;

  @override
  HttpClient createHttpClient(SecurityContext? context) => client;
}

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext context) open,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => open(context),
            child: const Text('go'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
}

/// Tape les deux boutons du pied : aucun ne doit répondre.
Future<void> _tapBoth(WidgetTester tester, Finder left, Finder right) async {
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  expect(tester.widget<SheetButton>(left).onPressed, isNull);
  await tester.tap(right, warnIfMissed: false);
  await tester.tap(left, warnIfMissed: false);
  await tester.pump(const Duration(seconds: 1));
  expect(find.byType(SheetFooter), findsOneWidget);
}

void main() {
  final cancel = secondarySheetButton('ANNULER');

  for (final (name, open) in <(String, void Function(BuildContext))>[
    ('Portrait par URL', showPortraitUrlDialog),
    ('Photo par URL', showGalleryPhotoUrlDialog),
  ]) {
    testWidgets('$name : ni SUIVANT ni ANNULER ne répondent pendant le '
        'téléchargement, les deux répondent après un échec', (tester) async {
      final client = _PendingHttpClient();
      final previous = HttpOverrides.current;
      HttpOverrides.global = _HttpOverrides(client);
      addTearDown(() => HttpOverrides.global = previous);
      final next = primarySheetButton('SUIVANT');

      await _open(tester, open);
      await tester.enterText(
        find.byType(TextField),
        'https://exemple.fr/a.png',
      );
      await tester.tap(next);
      await tester.pump();

      await _tapBoth(tester, cancel, next);
      expect(client.calls, 1);

      client.gate.completeError(const SocketException('réseau'));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.widget<SheetButton>(next).onPressed, isNotNull);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byType(SheetFooter), findsNothing);
    });
  }

  for (final (label, closes) in [
    ('AJOUTER', true),
    ('AJOUTER ET CONTINUER', false),
  ]) {
    testWidgets('Ajouter un monstre, $label : un seul envoi, fenêtre '
        '${closes ? 'fermée' : 'gardée'} ensuite', (tester) async {
      final gate = Completer<String?>();
      final sent = <String>[];
      await _open(
        tester,
        (context) => showAddMonsterSheet(
          context,
          onSubmit: ({required name, required initiative, required count}) {
            sent.add(name);
            return gate.future;
          },
          existingNames: () => const [],
        ),
      );
      final add = primarySheetButton('AJOUTER');
      final addAndContinue = secondarySheetButton('AJOUTER ET CONTINUER');

      // Sans nom, aucun des deux n'est proposé.
      expect(tester.widget<SheetButton>(add).onPressed, isNull);
      expect(tester.widget<SheetButton>(addAndContinue).onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, 'Gobelin');
      await tester.pump();
      await tester.tap(closes ? add : addAndContinue);
      await tester.pump();

      await _tapBoth(tester, addAndContinue, add);
      expect(sent, ['Gobelin']);

      gate.complete(null);
      await tester.pumpAndSettle();
      expect(find.byType(SheetFooter), closes ? findsNothing : findsOneWidget);
    });
  }
}
