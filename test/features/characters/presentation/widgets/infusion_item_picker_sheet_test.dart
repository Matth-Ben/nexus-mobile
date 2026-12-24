// Tests de widget de la sheet "Choisir un objet"
// (`presentation/widgets/infusion_item_picker_sheet.dart`, empilée par-dessus
// "Gérer mes infusions", ticket Project #7 #375 — lève D93) : rendu de la
// liste d'objets éligibles déjà filtrée par l'appelant, état vide, retour de
// sélection au tap, fermeture sans choix. Calqué sur
// `magical_tinkering_item_picker_sheet_test.dart` (même gabarit de sheet).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/presentation/widgets/infusion_item_picker_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

CharacterInventoryItem _item({
  required String id,
  required String name,
  String? category,
  bool equipped = false,
}) => CharacterInventoryItem(
  id: id,
  name: name,
  category: category,
  quantity: 1,
  equipped: equipped,
);

class _SheetResult {
  bool closed = false;
  InfusionItemPickResult? pick;
  CharacterInventoryItem? get value => pick?.item;
}

Future<_SheetResult> _open(
  WidgetTester tester, {
  List<CharacterInventoryItem> eligibleItems = const [],
  InfusionAttuneNowOption? attuneNow,
  bool? replicaInitialValue,
  Locale locale = const Locale('fr'),
}) async {
  final result = _SheetResult();
  await tester.pumpWidget(
    MaterialApp(
      // `infusion_item_picker_sheet.dart` lit
      // `AppLocalizations.of(context)!` : sans ces delegates, l'appel
      // renverrait `null` et le `!` planterait.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result.pick = await showInfusionItemPickerSheet(
                context,
                eligibleItems: eligibleItems,
                attuneNow: attuneNow,
                replicaInitialValue: replicaInitialValue,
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

  testWidgets('un objet NON équipé est bien listé (RAW, ticket #375 — '
      'aucun filtre équipé côté appelant)', (tester) async {
    await _open(
      tester,
      eligibleItems: [
        _item(id: 'inv-1', name: 'Dague non équipée', equipped: false),
      ],
    );

    expect(find.text('Dague non équipée'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

  group('« S\'harmoniser maintenant » (ticket Nexus #379, spec E)', () {
    final gourdin = _item(id: 'inv-1', name: 'Gourdin', category: 'arme');

    testWidgets('infusion sans harmonisation : pas de bascule', (tester) async {
      final result = await _open(tester, eligibleItems: [gourdin]);

      expect(find.text("S'harmoniser maintenant"), findsNothing);
      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();
      expect(result.pick?.attuneNow, isFalse);
    });

    testWidgets('infusion à harmonisation : bascule activée par défaut, aide, '
        'le choix renvoie attuneNow', (tester) async {
      final result = await _open(
        tester,
        eligibleItems: [gourdin],
        attuneNow: const InfusionAttuneNowOption(),
      );

      expect(find.text("S'harmoniser maintenant"), findsOneWidget);
      expect(
        find.text(
          'Cette infusion demande une harmonisation. Sinon, vous pourrez vous '
          'y harmoniser plus tard pendant un repos.',
        ),
        findsOneWidget,
      );
      final toggle = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(toggle.value, isTrue);

      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();
      expect(result.pick?.attuneNow, isTrue);
    });

    testWidgets('bascule désactivée par le joueur : attuneNow faux', (
      tester,
    ) async {
      final result = await _open(
        tester,
        eligibleItems: [gourdin],
        attuneNow: const InfusionAttuneNowOption(),
      );

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();
      expect(result.pick?.attuneNow, isFalse);
    });

    testWidgets('plafond atteint : bascule désactivée, raison affichée, '
        'attuneNow toujours faux', (tester) async {
      final result = await _open(
        tester,
        eligibleItems: [gourdin],
        attuneNow: const InfusionAttuneNowOption(
          blockedExplanation: 'Vous êtes harmonisé à 3 objets sur 3.',
        ),
      );

      final toggle = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(toggle.value, isFalse);
      expect(toggle.onChanged, isNull);
      expect(
        find.text('Vous êtes harmonisé à 3 objets sur 3.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();
      expect(result.pick?.attuneNow, isFalse);
    });
  });

  group('réplique d\'objet magique (ticket Nexus #379)', () {
    final gourdin = _item(id: 'inv-1', name: 'Gourdin', category: 'arme');

    testWidgets('bascule « Cette réplique requiert l\'harmonisation » ; '
        'cochée, « S\'harmoniser maintenant » apparaît', (tester) async {
      final result = await _open(
        tester,
        eligibleItems: [gourdin],
        attuneNow: const InfusionAttuneNowOption(),
        replicaInitialValue: false,
      );

      expect(
        find.text("Cette réplique requiert l'harmonisation"),
        findsOneWidget,
      );
      expect(find.text("S'harmoniser maintenant"), findsNothing);

      await tester.tap(
        find.byKey(const Key('infusionReplicaRequiresAttunementSwitch')),
      );
      await tester.pumpAndSettle();
      expect(find.text("S'harmoniser maintenant"), findsOneWidget);

      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();
      expect(result.pick?.replicaRequiresAttunement, isTrue);
      expect(result.pick?.attuneNow, isTrue);
    });

    testWidgets('autre infusion : pas de bascule de réplique', (tester) async {
      final result = await _open(tester, eligibleItems: [gourdin]);

      expect(
        find.text("Cette réplique requiert l'harmonisation"),
        findsNothing,
      );
      await tester.tap(find.text('Gourdin'));
      await tester.pumpAndSettle();
      expect(result.pick?.replicaRequiresAttunement, isNull);
    });
  });

  group('locale anglaise', () {
    testWidgets('titre et message d\'état vide en anglais', (tester) async {
      await _open(tester, locale: const Locale('en'));

      expect(find.text('CHOOSE AN ITEM'), findsOneWidget);
      expect(find.text('No nonmagical item in the inventory.'), findsOneWidget);
    });
  });
}
