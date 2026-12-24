// Tests de widget de la confirmation « Marquer comme mort »
// (`presentation/widgets/character_death_confirmation_dialog.dart`, ticket
// Nexus #379, décision 3, spec direction-artistique D).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/destructive_button.dart';
import 'package:personnages/features/characters/presentation/widgets/character_death_confirmation_dialog.dart';
import 'package:personnages/l10n/app_localizations.dart';

void main() {
  bool? result;

  Future<void> open(
    WidgetTester tester, {
    required int count,
    List<String> names = const [],
    Locale locale = const Locale('fr'),
  }) async {
    result = null;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showCharacterDeathConfirmationDialog(
                  context,
                  characterName: 'Brenna',
                  attunedCount: count,
                  attunedItemNames: names,
                );
              },
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('un objet : titre, corps au singulier, confirmation', (
    tester,
  ) async {
    await open(tester, count: 1, names: const ['Anneau de protection']);

    expect(find.text('Marquer Brenna comme mort ?'), findsOneWidget);
    expect(
      find.text('Son harmonisation à Anneau de protection sera rompue.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(DestructiveButton));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('plusieurs objets : corps au pluriel avec les noms ; Annuler', (
    tester,
  ) async {
    await open(tester, count: 2, names: const ['Anneau', 'Cape']);

    expect(
      find.text('Ses harmonisations à 2 objets (Anneau, Cape) seront rompues.'),
      findsOneWidget,
    );
    await tester.tap(find.text('ANNULER'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('sans les noms (carte de la liste) : corps avec le nombre', (
    tester,
  ) async {
    await open(tester, count: 3);

    expect(find.text('Ses 3 harmonisations seront rompues.'), findsOneWidget);
  });

  testWidgets('locale anglaise', (tester) async {
    await open(
      tester,
      count: 1,
      names: const ['Ring'],
      locale: const Locale('en'),
    );

    expect(find.text('Mark Brenna as dead?'), findsOneWidget);
    expect(find.text('Their attunement to Ring will end.'), findsOneWidget);
  });
}
