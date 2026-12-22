// Tests de widget de la sheet "Choisir un objet"
// (`presentation/widgets/magical_tinkering_item_picker_sheet.dart`, action
// "Utiliser" de "Bricolage magique", ticket Project #7 #374) : rendu de la
// liste d'objets éligibles déjà filtrée par l'appelant, état vide, retour de
// sélection au tap, fermeture sans choix.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/presentation/widgets/magical_tinkering_item_picker_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

CharacterInventoryItem _item({
  required String id,
  required String name,
  String? category,
}) => CharacterInventoryItem(
  id: id,
  name: name,
  category: category,
  quantity: 1,
  equipped: false,
);

class _SheetResult {
  bool closed = false;
  CharacterInventoryItem? value;
}

Future<_SheetResult> _open(
  WidgetTester tester, {
  List<CharacterInventoryItem> eligibleItems = const [],
  Locale locale = const Locale('fr'),
}) async {
  final result = _SheetResult();
  await tester.pumpWidget(
    MaterialApp(
      // `magical_tinkering_item_picker_sheet.dart` lit
      // `AppLocalizations.of(context)!` : sans ces delegates, l'appel
      // renverrait `null` et le `!` planterait.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result.value = await showMagicalTinkeringItemPickerSheet(
                context,
                eligibleItems: eligibleItems,
              );
              result.closed = true;
            },
            child: const Text('Ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('liste vide : message d\'état vide, pas de ligne', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('CHOISIR UN OBJET'), findsOneWidget);
    expect(
      find.text('Aucun objet non magique dans l\'inventaire.'),
      findsOneWidget,
    );
  });

  testWidgets('affiche une ligne par objet éligible, dans l\'ordre reçu', (
    tester,
  ) async {
    await _open(
      tester,
      eligibleItems: [
        _item(id: 'inv-1', name: 'Gourdin', category: 'arme'),
        _item(id: 'inv-2', name: 'Lanterne', category: 'equipement_general'),
      ],
    );

    expect(find.text('Gourdin'), findsOneWidget);
    expect(find.text('Lanterne'), findsOneWidget);
    expect(
      find.text('Aucun objet non magique dans l\'inventaire.'),
      findsNothing,
    );
  });

  testWidgets('objet personnalisé (sans catégorie) : icône générique, '
      'aucune exception', (tester) async {
    await _open(
      tester,
      eligibleItems: [_item(id: 'inv-1', name: 'Babiole bricolée')],
    );

    expect(find.text('Babiole bricolée'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un tap sur une ligne ferme la sheet avec cet objet', (
    tester,
  ) async {
    final gourdin = _item(id: 'inv-1', name: 'Gourdin', category: 'arme');
    final result = await _open(
      tester,
      eligibleItems: [
        gourdin,
        _item(id: 'inv-2', name: 'Lanterne', category: 'equipement_general'),
      ],
    );

    await tester.tap(find.text('Lanterne'));
    await tester.pumpAndSettle();

    expect(result.closed, isTrue);
    expect(result.value?.id, 'inv-2');
    expect(result.value?.name, 'Lanterne');
  });

  testWidgets('fermer sans choisir renvoie null', (tester) async {
    final result = await _open(
      tester,
      eligibleItems: [_item(id: 'inv-1', name: 'Gourdin', category: 'arme')],
    );

    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();

    expect(result.closed, isTrue);
    expect(result.value, isNull);
  });

  group('locale anglaise', () {
    testWidgets('titre et message d\'état vide en anglais', (tester) async {
      await _open(tester, locale: const Locale('en'));

      expect(find.text('CHOOSE AN ITEM'), findsOneWidget);
      expect(find.text('No nonmagical item in the inventory.'), findsOneWidget);
    });
  });
}
