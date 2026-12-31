// Tests de widget de l'onglet "Inventaire" de la fiche personnage — voir
// `docs/cahier-des-charges/09-maquettes-captures.md`, section "Onglet
// Inventaire".
//
// `CharacterInventoryTabBody` n'a pas de dépendance Riverpod/réseau (l'état
// interne du filtre par catégorie mis à part) : les sheets qu'il ouvre le
// sont aussi, à l'exception de la sheet "Depuis le catalogue"
// (`add_item_flow.dart`, qui a besoin de `inventoryCatalogProvider`) —
// volontairement pas exercée ici (elle a son test dédié), ce fichier se
// limite au chemin "Objet personnalisé" pour rester sans `ProviderScope`,
// même approche que `character_skills_tab_body_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/pill_filter_chips.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_message_card.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/inventory_catalog_item.dart';
import 'package:personnages/features/characters/domain/inventory_category_filter.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_header_actions.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_item_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_inventory_tab_body.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/sheet_button_finders.dart';
import '../../../support/sheet_glyph_finders.dart';

/// `find` sur un `CustomPaint` peint par [DashedBorderPainter] — plus fiable
/// qu'un `find.byType(CustomPaint)` seul (d'autres `CustomPaint` internes à
/// Flutter peuvent apparaître dans l'arbre) pour vérifier qu'un badge/une
/// tuile est bien rendu en pointillés, pas seulement son texte.
Finder _dashedBorderFinder() => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is DashedBorderPainter,
);

CharacterDetail _detail({
  int currencyGp = 0,
  int currencyPp = 0,
  int currencyEp = 0,
  int currencySp = 0,
  int currencyCp = 0,
  List<CharacterInventoryItem> inventory = const [],
  Map<String, int> abilityScores = const {},
  List<KnownInfusion> knownInfusions = const [],
}) {
  return CharacterDetail(
    id: '1',
    name: 'Test',
    classes: const [],
    currentHp: 10,
    maxHp: 10,
    temporaryHp: 0,
    abilityScores: abilityScores,
    currencyGp: currencyGp,
    currencyPp: currencyPp,
    currencyEp: currencyEp,
    currencySp: currencySp,
    currencyCp: currencyCp,
    inventory: inventory,
    knownInfusions: knownInfusions,
  );
}

class _Recorder {
  final List<CharacterInventoryItem> useCalls = [];
  final List<CharacterInventoryItem> toggleCalls = [];
  final List<CharacterInventoryItem> attuneDuringRestCalls = [];
  final List<CharacterInventoryItem> endAttunementCalls = [];
  final List<CharacterInventoryItem> removeCalls = [];
  final List<(CurrencyKind, int)> adjustCurrencyCalls = [];
  final List<(InventoryCatalogItem, int)> addItemCalls = [];
  final List<(String, int)> addCustomItemCalls = [];
  final List<(CharacterInventoryItem, WeaponSlot)> equipWeaponCalls = [];
}

Future<_Recorder> _pump(
  WidgetTester tester,
  CharacterDetail detail, {
  bool actionsDisabled = false,
  Locale locale = const Locale('fr'),
  VoidCallback? onAddReward,
  String? openItemActionsRequest,
  VoidCallback? onItemActionsRequestHandled,
}) async {
  final recorder = _Recorder();
  // Même contrôleur d'un pompage à l'autre : l'état de l'onglet est conservé.
  final controller = _controller;
  await tester.pumpWidget(
    MaterialApp(
      // `weapon_slot_picker_sheet.dart` (sheet "Choisir un set", ouverte par
      // "Équiper"/"Changer de set") lit `AppLocalizations.of(context)!`
      // (chantier "traduction de l'app" Phase B, lot "Characters —
      // classe/race/maîtrises") : sans ces delegates, l'appel renverrait
      // `null` et le `!` planterait — ricochet trouvé en lançant la suite
      // complète.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(
        // Loupe et « + » de l'en-tête bois (ticket #416), au-dessus de
        // l'onglet comme dans `character_detail_screen.dart`.
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Align(
            alignment: Alignment.centerRight,
            child: CharacterInventoryHeaderActions(
              controller: controller,
              showSearch: detail.inventory.isNotEmpty,
              addEnabled: !actionsDisabled,
            ),
          ),
        ),
        body: CharacterInventoryTabBody(
          detail: detail,
          actionsDisabled: actionsDisabled,
          controller: controller,
          onAddReward: onAddReward,
          openItemActionsRequest: openItemActionsRequest,
          onItemActionsRequestHandled: onItemActionsRequestHandled,
          onUseItem: recorder.useCalls.add,
          onToggleItemEquipped: recorder.toggleCalls.add,
          onAttuneItemDuringRest: recorder.attuneDuringRestCalls.add,
          onEndItemAttunement: recorder.endAttunementCalls.add,
          onRemoveItem: recorder.removeCalls.add,
          onAdjustCurrency: (currency, amount) =>
              recorder.adjustCurrencyCalls.add((currency, amount)),
          onAddInventoryItem: (item, quantity) =>
              recorder.addItemCalls.add((item, quantity)),
          onAddCustomInventoryItem: (
            name,
            quantity, {
            description,
            damageDice,
            damageType,
            properties = const [],
            enrichment,
          }) => recorder.addCustomItemCalls.add((name, quantity)),
          onEquipWeaponToSlot: (item, slot) =>
              recorder.equipWeaponCalls.add((item, slot)),
        ),
      ),
    ),
  );
  return recorder;
}

final _controller = CharacterInventoryTabController();

/// « + » de l'en-tête bois.
final _addButton = find.byKey(CharacterInventoryHeaderActions.addKey);

/// Loupe de l'en-tête bois.
final _searchButton = find.byKey(CharacterInventoryHeaderActions.searchKey);

const _dagger = CharacterInventoryItem(
  id: 'inv-1',
  itemId: 1,
  name: 'Dague',
  category: 'arme',
  quantity: 2,
  equipped: false,
  totalWeight: 1,
);

const _potion = CharacterInventoryItem(
  id: 'inv-2',
  itemId: 2,
  name: 'Potion de soins',
  category: 'equipement_general',
  quantity: 3,
  equipped: false,
  consumable: true,
);

const _customItem = CharacterInventoryItem(
  id: 'inv-3',
  name: 'Petit sac de sable',
  quantity: 1,
  equipped: false,
);

const _ring = CharacterInventoryItem(
  id: 'inv-4',
  itemId: 4,
  name: 'Anneau de protection',
  category: 'objet_magique',
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
);

const _plateArmor = CharacterInventoryItem(
  id: 'inv-5',
  itemId: 5,
  name: 'Armure de plates',
  category: 'armure',
  quantity: 1,
  equipped: false,
);

const _rope = CharacterInventoryItem(
  id: 'inv-6',
  itemId: 6,
  name: 'Corde',
  category: 'equipement_general',
  quantity: 1,
  equipped: false,
);

void main() {
  testWidgets('affiche la rangée de monnaie (or/argent/cuivre toujours '
      'visibles), sans box "KG" doublonnant la jauge "CHARGE"', (tester) async {
    await _pump(tester, _detail(currencyGp: 42, currencySp: 6, currencyCp: 14));

    expect(find.text('42'), findsOneWidget);
    expect(find.text("PIÈCES D'OR"), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text("PIÈCES D'ARGENT"), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('PIÈCES DE CUIVRE'), findsOneWidget);
    // Pas de box "KG" (poids total) : elle ferait doublon avec la jauge
    // "CHARGE" affichée juste en dessous de la rangée.
    expect(find.text('KG'), findsNothing);
  });

  testWidgets('la box PP n\'apparaît que si la platine est non nulle', (
    tester,
  ) async {
    await _pump(tester, _detail(currencyGp: 10));
    expect(find.text('PIÈCES DE PLATINE'), findsNothing);

    await _pump(tester, _detail(currencyGp: 10, currencyPp: 3));
    expect(find.text('PIÈCES DE PLATINE'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('affiche un objet du catalogue avec sa catégorie et sa '
      'quantité', (tester) async {
    await _pump(tester, _detail(inventory: const [_dagger]));

    expect(find.text('Dague'), findsOneWidget);
    expect(find.text('Arme · ×2'), findsOneWidget);
    expect(find.text('1 kg'), findsOneWidget);
  });

  testWidgets('un objet équipé porte la pastille ÉQUIPÉ, son poids passe en '
      'sous-titre (ticket #416)', (tester) async {
    await _pump(
      tester,
      _detail(
        inventory: const [
          CharacterInventoryItem(
            id: 'inv-1',
            itemId: 2,
            name: 'Grimoire',
            category: 'objet_magique',
            quantity: 1,
            equipped: true,
            totalWeight: 3,
          ),
        ],
      ),
    );

    expect(find.text('Objet magique · 3 kg'), findsOneWidget);
    expect(find.text('3 kg'), findsNothing);
    // Le titre de la carte et la pastille de la ligne.
    expect(find.text('ÉQUIPÉ'), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byType(CharacterInventoryItemRow),
        matching: find.text('ÉQUIPÉ'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'un objet personnalisé (sans item_id) affiche son nom libre et le '
    'libellé "Objet personnalisé", sans poids (inconnu côté schéma)',
    (tester) async {
      await _pump(tester, _detail(inventory: const [_customItem]));

      expect(find.text('Petit sac de sable'), findsOneWidget);
      expect(find.text('Objet personnalisé · ×1'), findsOneWidget);
    },
  );

  testWidgets('un objet personnalisé rend bien un badge en pointillés '
      '(CustomPaint/DashedBorderPainter), pas seulement le libellé "Objet '
      'personnalisé"', (tester) async {
    // Repère : un objet du catalogue n'a aucune tuile en pointillés.
    await _pump(tester, _detail(inventory: const [_dagger]));
    expect(_dashedBorderFinder(), findsNothing);

    await _pump(tester, _detail(inventory: const [_dagger, _customItem]));

    expect(_dashedBorderFinder(), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('inventoryItemRow-inv-3')),
        matching: _dashedBorderFinder(),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'un objet du catalogue dont items.weight est nul en base n\'affiche '
    'aucun texte de poids ("kg")',
    (tester) async {
      await _pump(
        tester,
        _detail(
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 3,
              name: 'Objet sans poids connu',
              category: 'equipement_general',
              quantity: 1,
              equipped: false,
              totalWeight: null,
            ),
          ],
        ),
      );

      expect(find.text('Objet sans poids connu'), findsOneWidget);
      // Recherche restreinte à la ligne de l'objet : la jauge "CHARGE"
      // affiche elle aussi un texte "... kg" (capacité de transport),
      // indépendant du poids (inconnu) de cet objet précis.
      expect(
        find.descendant(
          of: find.byType(CharacterInventoryItemRow),
          matching: find.textContaining('kg'),
        ),
        findsNothing,
      );
      expect(find.text('ÉQUIPÉ'), findsNothing);
    },
  );

  testWidgets('inventaire vide : état « Inventaire vide », « + » et tuiles de '
      'monnaie restent visibles, pas la loupe', (tester) async {
    await _pump(tester, _detail(currencyGp: 5));

    expect(find.text('Inventaire vide'), findsOneWidget);
    expect(_addButton, findsOneWidget);
    expect(_searchButton, findsNothing);
    expect(find.text("PIÈCES D'OR"), findsOneWidget);
  });

  group('carte objet cliquable -> sheet d\'actions', () {
    testWidgets('un objet personnalisé n\'a que "Infos" et "Retirer"', (
      tester,
    ) async {
      await _pump(tester, _detail(inventory: const [_customItem]));

      await tester.tap(find.text('Petit sac de sable'));
      await tester.pumpAndSettle();

      expect(find.text('Infos'), findsOneWidget);
      expect(find.text('Utiliser'), findsNothing);
      expect(find.text('Équiper'), findsNothing);
      expect(find.text('Retirer'), findsOneWidget);
    });

    testWidgets('"Utiliser" (objet consommable) appelle onUseItem', (
      tester,
    ) async {
      final recorder = await _pump(tester, _detail(inventory: const [_potion]));

      await tester.tap(find.text('Potion de soins'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Utiliser'));
      await tester.pumpAndSettle();

      expect(recorder.useCalls, [_potion]);
    });

    testWidgets(
      '"Équiper" (arme non équipée) ouvre la sheet de choix de set puis '
      'appelle onEquipWeaponToSlot',
      (tester) async {
        final recorder = await _pump(
          tester,
          _detail(inventory: const [_dagger]),
        );

        await tester.tap(find.text('Dague'));
        await tester.pumpAndSettle();
        expect(find.text('Équiper'), findsOneWidget);

        await tester.tap(find.text('Équiper'));
        await tester.pumpAndSettle();

        expect(find.text('CHOISIR UN SET'), findsOneWidget);
        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(recorder.equipWeaponCalls, [(_dagger, WeaponSlot.principal)]);
        expect(recorder.toggleCalls, isEmpty);
      },
    );

    testWidgets(
      '"Retirer" ouvre une confirmation, "Retirer" du dialogue appelle '
      'onRemoveItem',
      (tester) async {
        final recorder = await _pump(
          tester,
          _detail(inventory: const [_dagger]),
        );

        await tester.tap(find.text('Dague'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retirer'));
        await tester.pumpAndSettle();

        expect(find.text('Retirer Dague ?'), findsOneWidget);
        expect(recorder.removeCalls, isEmpty);

        await tester.tap(find.text('RETIRER'));
        await tester.pumpAndSettle();

        expect(recorder.removeCalls, [_dagger]);
      },
    );

    testWidgets(
      'actionsDisabled: le tap sur une carte ouvre directement le panneau '
      '"Infos" en lecture seule (pas la sheet d\'actions, aucun bouton '
      "Utiliser'/'Équiper'/'Retirer')",
      (tester) async {
        final recorder = await _pump(
          tester,
          _detail(inventory: const [_dagger]),
          actionsDisabled: true,
        );

        await tester.tap(find.text('Dague'));
        await tester.pumpAndSettle();

        expect(find.text('DAGUE'), findsOneWidget);
        expect(find.text('Infos'), findsNothing);
        expect(find.text('Utiliser'), findsNothing);
        expect(find.text('Équiper'), findsNothing);
        expect(find.text('Retirer'), findsNothing);

        expect(recorder.useCalls, isEmpty);
        expect(recorder.toggleCalls, isEmpty);
        expect(recorder.removeCalls, isEmpty);
      },
    );

    testWidgets(
      'actionsDisabled, objet harmonisable : le panneau "Infos" en lecture '
      'seule ne porte pas le lien "Harmoniser cet objet"',
      (tester) async {
        final recorder = await _pump(
          tester,
          _detail(inventory: const [_ring]),
          actionsDisabled: true,
        );

        await tester.tap(find.text('Anneau de protection'));
        await tester.pumpAndSettle();

        expect(find.text('ANNEAU DE PROTECTION'), findsOneWidget);
        expect(find.text("S'harmoniser pendant un repos"), findsNothing);
        expect(recorder.attuneDuringRestCalls, isEmpty);
      },
    );

    testWidgets(
      'actionsDisabled, arme avec dé de dégâts : le panneau "Infos" en '
      'lecture seule affiche quand même le bonus d\'attaque et les dégâts',
      (tester) async {
        const sword = CharacterInventoryItem(
          id: 'inv-sword',
          itemId: 20,
          name: 'Épée courte',
          category: 'arme',
          quantity: 1,
          equipped: false,
          weaponProperties: CharacterInventoryWeaponProperties(
            damageDice: '1d6',
            damageType: 'perforant',
            properties: ['finesse', 'légère'],
          ),
        );
        await _pump(
          tester,
          _detail(
            inventory: const [sword],
            abilityScores: const {'str': 10, 'dex': 16},
          ),
          actionsDisabled: true,
        );

        await tester.tap(find.text('Épée courte'));
        await tester.pumpAndSettle();

        expect(find.text('ÉPÉE COURTE'), findsOneWidget);
        expect(find.text('Attaque'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);
        expect(find.text('Dégâts'), findsOneWidget);
        expect(find.text('1d6+3 perforant'), findsOneWidget);
      },
    );

    testWidgets(
      'panneau "Infos" d\'une arme : affiche le bonus d\'attaque et les '
      'dégâts avec le modificateur de caractéristique intégré',
      (tester) async {
        const sword = CharacterInventoryItem(
          id: 'inv-sword',
          itemId: 20,
          name: 'Épée courte',
          category: 'arme',
          quantity: 1,
          equipped: false,
          weaponProperties: CharacterInventoryWeaponProperties(
            damageDice: '1d6',
            damageType: 'perforant',
            properties: ['finesse', 'légère'],
          ),
        );
        await _pump(
          tester,
          _detail(
            inventory: const [sword],
            abilityScores: const {'str': 10, 'dex': 16},
          ),
        );

        await tester.tap(find.text('Épée courte'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Infos'));
        await tester.pumpAndSettle();

        // Finesse -> meilleur de Force (10 -> +0) et Dextérité (16 -> +3) ;
        // aucune maîtrise déclarée -> bonus d'attaque +3 seul, même
        // modificateur intégré aux dégâts.
        expect(find.text('Attaque'), findsOneWidget);
        expect(find.text('+3'), findsOneWidget);
        expect(find.text('Dégâts'), findsOneWidget);
        expect(find.text('1d6+3 perforant'), findsOneWidget);
      },
    );

    testWidgets(
      'panneau "Infos" d\'un objet sans dé de dégâts : ni "Attaque" ni '
      'modificateur ajouté',
      (tester) async {
        await _pump(tester, _detail(inventory: const [_potion]));

        await tester.tap(find.text('Potion de soins'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Infos'));
        await tester.pumpAndSettle();

        expect(find.text('Attaque'), findsNothing);
      },
    );
  });

  group('tuile de monnaie cliquable -> sheet d\'ajustement', () {
    testWidgets('tap sur la box PO ouvre la sheet, "Appliquer" appelle '
        'onAdjustCurrency avec le nouveau montant absolu', (tester) async {
      final recorder = await _pump(tester, _detail(currencyGp: 10));

      await tester.tap(find.text("PIÈCES D'OR"));
      await tester.pumpAndSettle();

      expect(find.text("Ajuster les pièces d'or"), findsOneWidget);

      final incrementButton = find.bySemanticsLabel('Augmenter');
      await tester.tap(incrementButton);
      await tester.tap(incrementButton);
      await tester.pumpAndSettle();
      await tester.tap(primarySheetButton('APPLIQUER'));
      await tester.pumpAndSettle();

      expect(recorder.adjustCurrencyCalls, [(CurrencyKind.gold, 12)]);
    });

    testWidgets('actionsDisabled: le tap sur une stat box n\'ouvre rien', (
      tester,
    ) async {
      await _pump(tester, _detail(currencyGp: 10), actionsDisabled: true);

      await tester.tap(find.text("PIÈCES D'OR"), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text("Ajuster les pièces d'or"), findsNothing);
    });
  });

  group('« + » de l\'en-tête (ticket #416) : une seule feuille', () {
    testWidgets('« Objet personnalisé » -> saisie -> onAddCustomInventoryItem, '
        'en deux touchers comme avant', (tester) async {
      final recorder = await _pump(tester, _detail(), onAddReward: () {});

      await tester.tap(_addButton);
      await tester.pumpAndSettle();

      expect(find.text('Depuis le catalogue'), findsOneWidget);
      expect(find.text('Objet personnalisé'), findsOneWidget);
      expect(find.text('Récompense'), findsOneWidget);

      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      // Formulaire en deux temps : étape 1 (type d'objet).
      final other = find.byKey(const Key('customItemKindOther'));
      await tester.ensureVisible(other);
      await tester.tap(other);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Amulette de famille',
      );
      await tester.pump();
      await tester.tap(primarySheetButton('AJOUTER'));
      await tester.pumpAndSettle();

      expect(recorder.addCustomItemCalls, [('Amulette de famille', 1)]);
    });

    testWidgets('« Récompense » ferme la feuille et appelle onAddReward, sans '
        'ajouter d\'objet', (tester) async {
      var rewardCalls = 0;
      final recorder = await _pump(
        tester,
        _detail(),
        onAddReward: () => rewardCalls++,
      );

      await tester.tap(_addButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Récompense'));
      await tester.pumpAndSettle();

      expect(rewardCalls, 1);
      expect(find.text('Depuis le catalogue'), findsNothing);
      expect(recorder.addItemCalls, isEmpty);
      expect(recorder.addCustomItemCalls, isEmpty);
    });

    testWidgets('onAddReward null : deux entrées seulement', (tester) async {
      await _pump(tester, _detail());

      await tester.tap(_addButton);
      await tester.pumpAndSettle();

      expect(find.text('Depuis le catalogue'), findsOneWidget);
      expect(find.text('Objet personnalisé'), findsOneWidget);
      expect(find.text('Récompense'), findsNothing);
    });

    testWidgets('actionsDisabled: le « + » n\'ouvre rien', (tester) async {
      await _pump(tester, _detail(), actionsDisabled: true, onAddReward: () {});

      await tester.tap(_addButton, warnIfMissed: false);
      _controller.openAddSheet();
      await tester.pumpAndSettle();

      expect(find.text('Depuis le catalogue'), findsNothing);
    });

    testWidgets('les deux boutons du bas de liste ont disparu', (tester) async {
      await _pump(
        tester,
        _detail(inventory: const [_dagger]),
        onAddReward: () {},
      );

      expect(find.byType(InventoryAddRowButtons), findsNothing);
      expect(find.text('Objet'), findsNothing);
      expect(find.text('RÉCOMPENSE'), findsNothing);
    });
  });

  group('recherche par nom (ticket #416)', () {
    const elven = CharacterInventoryItem(
      id: 'inv-30',
      itemId: 30,
      name: 'Épée elfique',
      category: 'arme',
      quantity: 1,
      equipped: true,
    );
    const inventory = [_dagger, _potion, _rope, _customItem, elven];

    Future<void> search(WidgetTester tester, String query) async {
      await tester.tap(_searchButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), query);
      await tester.pumpAndSettle();
    }

    List<String> names(WidgetTester tester) => [
      for (final row in tester.widgetList<CharacterInventoryItemRow>(
        find.byType(CharacterInventoryItemRow),
      ))
        row.item.name,
    ];

    testWidgets('champ fermé par défaut, ouvert par la loupe', (tester) async {
      await _pump(tester, _detail(inventory: inventory));
      expect(find.byType(TextField), findsNothing);

      await tester.tap(_searchButton);
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Rechercher un objet'), findsOneWidget);
      expect(names(tester), hasLength(5));
    });

    testWidgets('sans casse ni accents, sur toutes les cartes', (tester) async {
      await _pump(tester, _detail(inventory: inventory));

      await search(tester, 'EPEE');
      expect(names(tester), ['Épée elfique']);
      expect(
        find.byKey(const ValueKey('inventorySectionHeader-bag')),
        findsNothing,
      );
      expect(find.text('1 objet'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'dé');
      await tester.pumpAndSettle();
      expect(names(tester), ['Potion de soins', 'Corde', 'Petit sac de sable']);
    });

    testWidgets('se cumule avec le filtre de catégorie', (tester) async {
      await _pump(tester, _detail(inventory: inventory));
      await tester.tap(
        find.byKey(const ValueKey('inventoryFilterChip-weapons')),
      );
      await tester.pumpAndSettle();
      expect(names(tester), ['Épée elfique', 'Dague']);

      await search(tester, 'da');
      expect(names(tester), ['Dague']);

      // Présent dans l'inventaire, mais hors catégorie.
      await tester.enterText(find.byType(TextField), 'corde');
      await tester.pumpAndSettle();
      expect(names(tester), isEmpty);
      expect(find.text('Aucun objet pour « corde ».'), findsOneWidget);

      // Recherche effacée : le filtre, lui, reste.
      await tester.tap(find.byKey(const Key('inventorySearchClear')));
      await tester.pumpAndSettle();
      expect(names(tester), ['Épée elfique', 'Dague']);
    });

    testWidgets('recherche effacée sous un filtre lui-même sans résultat : '
        'message de la catégorie', (tester) async {
      await _pump(tester, _detail(inventory: const [_potion, _rope]));
      await tester.tap(
        find.byKey(const ValueKey('inventoryFilterChip-weapons')),
      );
      await search(tester, 'corde');
      expect(find.text('Aucun objet pour « corde ».'), findsOneWidget);
      expect(find.text('Aucun objet dans cette catégorie.'), findsNothing);

      await tester.tap(find.byKey(const Key('inventorySearchClear')));
      await tester.pumpAndSettle();
      expect(find.text('Aucun objet pour « corde ».'), findsNothing);
      expect(find.text('Aucun objet dans cette catégorie.'), findsOneWidget);
    });

    testWidgets('le champ ne reprend pas le focus à la fermeture d\'une '
        'feuille : objet, monnaie, ajout', (tester) async {
      await _pump(tester, _detail(inventory: inventory));
      await search(tester, 'd');
      bool hasFocus() =>
          tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus;
      for (final (name, target) in [
        ('objet', find.text('Dague')),
        ('monnaie', find.text("PIÈCES D'OR")),
        ('ajout', _addButton),
      ]) {
        await tester.tap(find.byType(TextField));
        await tester.pumpAndSettle();
        expect(hasFocus(), isTrue, reason: name);

        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget, reason: name);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing, reason: name);
        expect(hasFocus(), isFalse, reason: name);
        expect(tester.testTextInput.isVisible, isFalse, reason: name);
      }
      // La recherche, elle, reste.
      expect(names(tester), contains('Dague'));
    });

    testWidgets('la croix efface, puis ferme et rend la liste', (tester) async {
      await _pump(tester, _detail(inventory: inventory));
      await search(tester, 'dague');
      expect(names(tester), ['Dague']);

      await tester.tap(findSheetGlyph(SheetGlyph.close));
      await tester.pumpAndSettle();
      expect(names(tester), hasLength(5));
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(findSheetGlyph(SheetGlyph.close));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('sans résultat : « Effacer la recherche » rend la liste', (
      tester,
    ) async {
      await _pump(tester, _detail(inventory: inventory));
      await search(tester, 'licorne');
      expect(find.text('Aucun objet pour « licorne ».'), findsOneWidget);
      expect(find.text('Aucun objet dans cette catégorie.'), findsNothing);
      expect(find.text('Inventaire vide'), findsNothing);

      await tester.tap(find.byKey(const Key('inventorySearchClear')));
      await tester.pumpAndSettle();
      expect(names(tester), hasLength(5));
    });

    testWidgets('en lecture seule aussi, sans rien écrire ; toucher un '
        'résultat ouvre son détail', (tester) async {
      final recorder = await _pump(
        tester,
        _detail(inventory: inventory),
        actionsDisabled: true,
      );
      await search(tester, 'corde');
      expect(names(tester), ['Corde']);
      await tester.tap(find.text('Corde'));
      await tester.pumpAndSettle();
      expect(find.text('CORDE'), findsOneWidget);
      expect(find.text('Retirer'), findsNothing);
      expect(recorder.toggleCalls, isEmpty);
      expect(recorder.removeCalls, isEmpty);
    });

    testWidgets('la recherche survit à un nouveau détail ; inventaire vidé : '
        'elle se ferme et ne revient pas', (tester) async {
      await _pump(tester, _detail(inventory: inventory));
      await search(tester, 'dague');
      await _pump(tester, _detail(inventory: const [_dagger, _rope]));
      await tester.pumpAndSettle();
      expect(names(tester), ['Dague']);

      await _pump(tester, _detail());
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(_searchButton, findsNothing);

      await _pump(tester, _detail(inventory: const [_rope]));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(names(tester), ['Corde']);
    });
  });

  group('filtre "Tout"/"Armes"/"Armures"/"Consommables"/"Trésor"/"Divers" '
      '(docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md section 3) — '
      'puces pilules en ligne sous la jauge de charge (ticket #377, remplace '
      'l\'ancienne feuille modale)', () {
    Finder chip(InventoryCategoryFilter filter) =>
        find.byKey(ValueKey('inventoryFilterChip-${filter.name}'));

    Future<void> selectFilter(
      WidgetTester tester,
      InventoryCategoryFilter filter,
    ) async {
      await tester.tap(chip(filter));
      await tester.pumpAndSettle();
    }

    void expectSelected(WidgetTester tester, InventoryCategoryFilter active) {
      for (final filter in InventoryCategoryFilter.values) {
        expect(
          tester.getSemantics(chip(filter)),
          isSemantics(
            isButton: true,
            isSelected: filter == active,
            isInMutuallyExclusiveGroup: true,
          ),
          reason: filter.name,
        );
      }
    }

    testWidgets('inventaire vide : ni puces ni en-têtes de section, état vide '
        'inchangé', (tester) async {
      await _pump(tester, _detail());

      expect(
        find.byType(PillFilterChips<InventoryCategoryFilter>),
        findsNothing,
      );
      expect(find.text('ÉQUIPÉ'), findsNothing);
      expect(find.text('DANS LE SAC'), findsNothing);
      expect(find.text('Inventaire vide'), findsOneWidget);
    });

    testWidgets(
      'six puces dans l\'ordre de InventoryCategoryFilter.values, sans '
      'compteur, « Consommables » en entier, « Tout » sélectionné par '
      'défaut',
      (tester) async {
        await _pump(
          tester,
          _detail(inventory: const [_dagger, _potion, _customItem]),
        );

        final labels = [
          for (final filter in InventoryCategoryFilter.values)
            tester
                .widget<Text>(
                  find.descendant(
                    of: chip(filter),
                    matching: find.byType(Text),
                  ),
                )
                .data,
        ];
        expect(labels, [
          'Tout',
          'Armes',
          'Armures',
          'Consommables',
          'Trésor',
          'Divers',
        ]);
        final xs = [
          for (final filter in InventoryCategoryFilter.values)
            tester.getTopLeft(chip(filter)).dx,
        ];
        expect(xs, orderedEquals([...xs]..sort()));
        expectSelected(tester, InventoryCategoryFilter.all);
        expect(find.text('Dague'), findsOneWidget);
        expect(find.text('Potion de soins'), findsOneWidget);
        expect(find.text('Petit sac de sable'), findsOneWidget);
      },
    );

    testWidgets('puce basse (T7) mais zone de tap étendue aux écarts '
        'voisins, 42 de haut au moins', (tester) async {
      await _pump(tester, _detail(inventory: const [_dagger]));

      final rect = tester.getRect(chip(InventoryCategoryFilter.weapons));
      expect(rect.height, lessThan(30));
      for (final (filter, dy) in [
        (InventoryCategoryFilter.weapons, -10.0),
        (InventoryCategoryFilter.armor, 9.5),
      ]) {
        final target = tester.getRect(chip(filter));
        await tester.tapAt(
          Offset(
            target.center.dx,
            dy < 0 ? target.top + dy : target.bottom + dy,
          ),
        );
        await tester.pumpAndSettle();
        expectSelected(tester, filter);
      }
    });

    testWidgets('"Armes" ne garde que les objets de catégorie "arme" et '
        'devient la puce sélectionnée', (tester) async {
      await _pump(
        tester,
        _detail(inventory: const [_dagger, _potion, _customItem]),
      );

      await selectFilter(tester, InventoryCategoryFilter.weapons);

      expectSelected(tester, InventoryCategoryFilter.weapons);
      expect(find.text('Dague'), findsOneWidget);
      expect(find.text('Potion de soins'), findsNothing);
      expect(find.text('Petit sac de sable'), findsNothing);
    });

    testWidgets('"Consommables" ne garde que les objets consommables, '
        'quelle que soit leur catégorie', (tester) async {
      await _pump(
        tester,
        _detail(inventory: const [_dagger, _potion, _customItem]),
      );

      await selectFilter(tester, InventoryCategoryFilter.consumables);

      expect(find.text('Potion de soins'), findsOneWidget);
      expect(find.text('Dague'), findsNothing);
      expect(find.text('Petit sac de sable'), findsNothing);
    });

    testWidgets('"Armures" ne garde que les objets de catégorie "armure"', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(inventory: const [_dagger, _plateArmor, _customItem]),
      );

      await selectFilter(tester, InventoryCategoryFilter.armor);

      expect(find.text('Armure de plates'), findsOneWidget);
      expect(find.text('Dague'), findsNothing);
      expect(find.text('Petit sac de sable'), findsNothing);
    });

    testWidgets('"Divers" ne garde que les objets hors arme/armure/consommable '
        '(y compris les objets personnalisés)', (tester) async {
      await _pump(
        tester,
        _detail(
          inventory: const [_dagger, _plateArmor, _potion, _rope, _customItem],
        ),
      );

      await selectFilter(tester, InventoryCategoryFilter.misc);

      expect(find.text('Corde'), findsOneWidget);
      expect(find.text('Petit sac de sable'), findsOneWidget);
      expect(find.text('Dague'), findsNothing);
      expect(find.text('Armure de plates'), findsNothing);
      expect(find.text('Potion de soins'), findsNothing);
    });

    testWidgets('taper la puce déjà active ne change rien', (tester) async {
      await _pump(
        tester,
        _detail(inventory: const [_dagger, _potion, _customItem]),
      );

      await selectFilter(tester, InventoryCategoryFilter.weapons);
      await selectFilter(tester, InventoryCategoryFilter.weapons);

      expectSelected(tester, InventoryCategoryFilter.weapons);
      expect(find.text('Dague'), findsOneWidget);
      expect(find.text('Potion de soins'), findsNothing);
    });

    testWidgets(
      'les puces restent actives en lecture seule (actionsDisabled) : '
      'filtrer n\'écrit rien',
      (tester) async {
        await _pump(
          tester,
          _detail(inventory: const [_dagger, _potion, _customItem]),
          actionsDisabled: true,
        );

        await selectFilter(tester, InventoryCategoryFilter.consumables);

        expectSelected(tester, InventoryCategoryFilter.consumables);
        expect(find.text('Potion de soins'), findsOneWidget);
        expect(find.text('Dague'), findsNothing);
      },
    );

    testWidgets('aucun objet de la catégorie filtrée : puces affichées, aucun '
        'en-tête, message dédié (pas l\'état « Inventaire vide ») et lien '
        '« Tout afficher » qui remet le filtre sur « Tout »', (tester) async {
      await _pump(
        tester,
        _detail(
          inventory: const [
            _customItem,
            CharacterInventoryItem(
              id: 'inv-9',
              itemId: 9,
              name: 'Grimoire',
              category: 'objet_magique',
              quantity: 1,
              equipped: true,
            ),
          ],
        ),
      );

      await selectFilter(tester, InventoryCategoryFilter.weapons);

      expect(
        find.byType(PillFilterChips<InventoryCategoryFilter>),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('inventorySectionHeader-equipped')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('inventorySectionHeader-bag')),
        findsNothing,
      );
      expect(find.text('Aucun objet dans cette catégorie.'), findsOneWidget);
      expect(find.text('Inventaire vide'), findsNothing);

      final showAll = find.byKey(const Key('inventoryFilterShowAll'));
      expect(find.text('Tout afficher'), findsOneWidget);
      // Texte seul, zone de 44 de haut jusqu'au bas de la carte.
      final showAllRect = tester.getRect(showAll);
      expect(showAllRect.width, greaterThanOrEqualTo(44));
      final card = tester.getRect(find.byType(SheetMessageCard));

      await tester.tapAt(Offset(showAllRect.center.dx, card.bottom - 44));
      await tester.pumpAndSettle();

      expectSelected(tester, InventoryCategoryFilter.all);
      expect(showAll, findsNothing);
      expect(find.text('Petit sac de sable'), findsOneWidget);
      expect(find.text('Grimoire'), findsOneWidget);
    });

    testWidgets('la rangée de puces ne lève aucune exception sur une largeur '
        'd\'écran étroite (360 — Android bas de gamme courant)', (
      tester,
    ) async {
      final originalSize = tester.view.physicalSize;
      final originalRatio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.physicalSize = originalSize;
        tester.view.devicePixelRatio = originalRatio;
      });

      await _pump(
        tester,
        _detail(inventory: const [_dagger, _potion, _customItem]),
      );

      expect(tester.takeException(), isNull);
      expect(chip(InventoryCategoryFilter.all), findsOneWidget);
      // Puce hors champ à droite : la rangée défile jusqu'à elle.
      await tester.ensureVisible(chip(InventoryCategoryFilter.misc));
      await selectFilter(tester, InventoryCategoryFilter.misc);
      expect(tester.takeException(), isNull);
      expectSelected(tester, InventoryCategoryFilter.misc);
    });

    testWidgets('revenir sur "Tout" restaure la liste complète', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(inventory: const [_dagger, _potion, _customItem]),
      );

      await selectFilter(tester, InventoryCategoryFilter.weapons);
      expect(find.text('Potion de soins'), findsNothing);

      await selectFilter(tester, InventoryCategoryFilter.all);

      expect(find.text('Dague'), findsOneWidget);
      expect(find.text('Potion de soins'), findsOneWidget);
      expect(find.text('Petit sac de sable'), findsOneWidget);
    });

    testWidgets('le « + » reste fonctionnel '
        'même quand le filtre actif ne montre aucun objet', (tester) async {
      final recorder = await _pump(
        tester,
        _detail(inventory: const [_customItem]),
      );

      await selectFilter(tester, InventoryCategoryFilter.weapons);
      await tester.tap(_addButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Objet personnalisé'));
      await tester.pumpAndSettle();
      final other = find.byKey(const Key('customItemKindOther'));
      await tester.ensureVisible(other);
      await tester.tap(other);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('customItemNameField')),
        'Corde',
      );
      await tester.pump();
      await tester.tap(primarySheetButton('AJOUTER'));
      await tester.pumpAndSettle();

      expect(recorder.addCustomItemCalls, [('Corde', 1)]);
    });
  });

  group('sections « ÉQUIPÉ » / « DANS LE SAC » (ticket #377)', () {
    Finder header(String id) =>
        find.byKey(ValueKey('inventorySectionHeader-$id'));

    String headerText(WidgetTester tester, String id) => tester
        .widgetList<Text>(
          find.descendant(of: header(id), matching: find.byType(Text)),
        )
        // Titre et compteur, avant les lignes de la carte.
        .take(2)
        .map((text) => text.data)
        .join(' ');

    const equippedSword = CharacterInventoryItem(
      id: 'inv-10',
      itemId: 10,
      name: 'Épée longue',
      category: 'arme',
      quantity: 1,
      equipped: true,
    );
    const equippedShield = CharacterInventoryItem(
      id: 'inv-11',
      itemId: 11,
      name: 'Bouclier',
      category: 'bouclier',
      quantity: 1,
      equipped: true,
    );

    testWidgets(
      'deux sections avec en-tête et compteur, ÉQUIPÉ au-dessus de DANS LE '
      'SAC, chaque objet dans sa section',
      (tester) async {
        await _pump(
          tester,
          _detail(
            inventory: const [_dagger, equippedSword, _potion, equippedShield],
          ),
        );

        expect(headerText(tester, 'equipped'), 'ÉQUIPÉ 2 objets');
        expect(headerText(tester, 'bag'), 'DANS LE SAC 2 objets');

        final equippedY = tester.getTopLeft(header('equipped')).dy;
        final bagY = tester.getTopLeft(header('bag')).dy;
        for (final (id, names) in [
          ('equipped', ['Épée longue', 'Bouclier']),
          ('bag', ['Dague', 'Potion de soins']),
        ]) {
          for (final name in names) {
            expect(
              find.descendant(of: header(id), matching: find.text(name)),
              findsOneWidget,
              reason: name,
            );
          }
        }
        expect(equippedY, lessThan(bagY));
        for (final name in ['Épée longue', 'Bouclier']) {
          final y = tester.getTopLeft(find.text(name)).dy;
          expect(y, greaterThan(equippedY), reason: name);
          expect(y, lessThan(bagY), reason: name);
        }
        for (final name in ['Dague', 'Potion de soins']) {
          expect(
            tester.getTopLeft(find.text(name)).dy,
            greaterThan(bagY),
            reason: name,
          );
        }
      },
    );

    testWidgets(
      'l\'en-tête est lu comme un en-tête, avec le nombre d\'objets',
      (tester) async {
        await _pump(
          tester,
          _detail(inventory: const [equippedSword, equippedShield, _dagger]),
        );

        for (final (id, title, count) in [
          ('equipped', 'ÉQUIPÉ', '2 objets'),
          ('bag', 'DANS LE SAC', '1 objet'),
        ]) {
          expect(
            tester.getSemantics(
              find.descendant(of: header(id), matching: find.text(title)).first,
            ),
            isSemantics(isHeader: true, label: title),
          );
          expect(
            find.descendant(
              of: header(id),
              matching: find.bySemanticsLabel(count),
            ),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets('le compteur suit le filtre actif', (tester) async {
      await _pump(
        tester,
        _detail(
          inventory: const [equippedSword, equippedShield, _dagger, _potion],
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey('inventoryFilterChip-weapons')),
      );
      await tester.pumpAndSettle();

      expect(headerText(tester, 'equipped'), 'ÉQUIPÉ 1 objet');
      expect(headerText(tester, 'bag'), 'DANS LE SAC 1 objet');
    });

    testWidgets(
      'une section sans objet après filtre est entièrement masquée (en-tête '
      'compris)',
      (tester) async {
        await _pump(tester, _detail(inventory: const [equippedSword, _potion]));

        await tester.tap(
          find.byKey(const ValueKey('inventoryFilterChip-consumables')),
        );
        await tester.pumpAndSettle();

        expect(header('equipped'), findsNothing);
        expect(headerText(tester, 'bag'), 'DANS LE SAC 1 objet');
      },
    );

    testWidgets('aucun objet équipé : seule la section DANS LE SAC', (
      tester,
    ) async {
      await _pump(tester, _detail(inventory: const [_dagger]));

      expect(header('equipped'), findsNothing);
      expect(header('bag'), findsOneWidget);
    });
  });

  group(
    'qa-testeur #377 : loupe depuis le bas de liste, état du filtre conservé',
    () {
      Finder chip(InventoryCategoryFilter filter) =>
          find.byKey(ValueKey('inventoryFilterChip-${filter.name}'));

      testWidgets('la loupe ramène en haut d\'une longue liste, même quand le '
          'haut n\'est plus construit (D342)', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await _pump(
          tester,
          _detail(
            inventory: [
              for (var i = 0; i < 60; i++)
                CharacterInventoryItem(
                  id: 'inv-qa-$i',
                  itemId: 500 + i,
                  name: 'Objet QA $i',
                  category: 'equipement_general',
                  quantity: 1,
                  equipped: false,
                ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(chip(InventoryCategoryFilter.all), findsNothing);

        await tester.tap(_searchButton);
        await tester.pumpAndSettle();

        expect(find.byType(TextField).hitTestable(), findsOneWidget);
        expect(chip(InventoryCategoryFilter.all).hitTestable(), findsOneWidget);
        await tester.tap(chip(InventoryCategoryFilter.weapons));
        await tester.pumpAndSettle();
        expect(find.text('Aucun objet dans cette catégorie.'), findsOneWidget);
      });

      testWidgets(
        'le filtre actif survit à un nouveau détail (synchro / équipement) et '
        'l\'objet change de section',
        (tester) async {
          await _pump(tester, _detail(inventory: const [_dagger, _potion]));
          await tester.tap(chip(InventoryCategoryFilter.weapons));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('inventorySectionHeader-bag')),
            findsOneWidget,
          );

          // Même arbre, nouveau `CharacterDetail` (ex. dague équipée puis
          // détail rafraîchi par la synchro) : l'état local du filtre reste.
          await _pump(
            tester,
            _detail(
              inventory: const [
                CharacterInventoryItem(
                  id: 'inv-1',
                  itemId: 1,
                  name: 'Dague',
                  category: 'arme',
                  quantity: 2,
                  equipped: true,
                  totalWeight: 1,
                ),
                _potion,
              ],
            ),
          );
          await tester.pumpAndSettle();

          expect(
            tester.getSemantics(chip(InventoryCategoryFilter.weapons)),
            isSemantics(isButton: true, isSelected: true),
          );
          expect(find.text('Potion de soins'), findsNothing);
          expect(
            find.byKey(const ValueKey('inventorySectionHeader-equipped')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('inventorySectionHeader-bag')),
            findsNothing,
          );
        },
      );

      testWidgets(
        'inventaire vidé alors qu\'un filtre est actif : état vide, ni puces '
        'ni message de filtre',
        (tester) async {
          await _pump(tester, _detail(inventory: const [_dagger]));
          await tester.tap(chip(InventoryCategoryFilter.weapons));
          await tester.pumpAndSettle();

          await _pump(tester, _detail());
          await tester.pumpAndSettle();

          expect(find.text('Inventaire vide'), findsOneWidget);
          expect(
            find.byType(PillFilterChips<InventoryCategoryFilter>),
            findsNothing,
          );
          expect(find.text('Aucun objet dans cette catégorie.'), findsNothing);
        },
      );
    },
  );

  group('harmonisation (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section 3)', () {
    testWidgets(
      '"S\'harmoniser pendant un repos" appelle onAttuneItemDuringRest '
      '(ticket #379 : jamais de bascule directe)',
      (tester) async {
        final recorder = await _pump(tester, _detail(inventory: const [_ring]));

        await tester.tap(find.text('Anneau de protection'));
        await tester.pumpAndSettle();
        await tester.tap(find.text("S'harmoniser pendant un repos"));
        await tester.pumpAndSettle();

        expect(recorder.attuneDuringRestCalls, [_ring]);
        expect(recorder.endAttunementCalls, isEmpty);
      },
    );

    testWidgets(
      'plafond de 3 objets déjà harmonisés : "S\'harmoniser pendant un repos" '
      'est désactivée avec le libellé "Limite (3) atteinte" et son '
      'explication, aucun appel au tap',
      (tester) async {
        CharacterInventoryItem attunedItem(String id, String name) =>
            CharacterInventoryItem(
              id: id,
              itemId: int.parse(id.split('-').last),
              name: name,
              category: 'objet_magique',
              quantity: 1,
              equipped: false,
              requiresAttunement: true,
              isAttuned: true,
            );

        final recorder = await _pump(
          tester,
          _detail(
            inventory: [
              attunedItem('inv-10', 'Amulette A'),
              attunedItem('inv-11', 'Amulette B'),
              attunedItem('inv-12', 'Amulette C'),
              _ring,
            ],
          ),
        );

        await tester.tap(find.text('Anneau de protection'));
        await tester.pumpAndSettle();

        expect(find.text('Limite (3) atteinte'), findsOneWidget);
        expect(
          find.text(
            'Vous êtes harmonisé à 3 objets sur 3. Rompez une harmonisation '
            'pour en libérer une.',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.text("S'harmoniser pendant un repos"),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();

        expect(recorder.attuneDuringRestCalls, isEmpty);
      },
    );

    testWidgets(
      'un objet déjà harmonisé reste rompable ("Rompre l\'harmonisation") '
      'même au plafond',
      (tester) async {
        CharacterInventoryItem attunedItem(String id, String name) =>
            CharacterInventoryItem(
              id: id,
              itemId: int.parse(id.split('-').last),
              name: name,
              category: 'objet_magique',
              quantity: 1,
              equipped: false,
              requiresAttunement: true,
              isAttuned: true,
            );

        final recorder = await _pump(
          tester,
          _detail(
            inventory: [
              attunedItem('inv-10', 'Amulette A'),
              attunedItem('inv-11', 'Amulette B'),
              attunedItem('inv-12', 'Amulette C'),
            ],
          ),
        );

        await tester.tap(find.text('Amulette A'));
        await tester.pumpAndSettle();
        expect(find.text('Limite (3) atteinte'), findsNothing);

        await tester.tap(find.text("Rompre l'harmonisation"));
        await tester.pumpAndSettle();

        expect(recorder.endAttunementCalls, hasLength(1));
        expect(recorder.endAttunementCalls.single.id, 'inv-10');
      },
    );

    testWidgets(
      'un objet ne nécessitant pas d\'harmonisation n\'a pas cette action '
      'dans la sheet',
      (tester) async {
        await _pump(tester, _detail(inventory: const [_dagger]));

        await tester.tap(find.text('Dague'));
        await tester.pumpAndSettle();

        expect(find.text("S'harmoniser pendant un repos"), findsNothing);
        expect(find.text('Harmonisation requise'), findsNothing);
      },
    );

    testWidgets('harmonisation invalide (ticket #379, C6) : bandeau en tête de '
        'l\'onglet, son action ouvre la feuille de l\'objet', (tester) async {
      const invalidRing = CharacterInventoryItem(
        id: 'inv-20',
        itemId: 20,
        name: 'Anneau du mage',
        category: 'objet_magique',
        quantity: 1,
        equipped: false,
        requiresAttunement: true,
        isAttuned: true,
        attunementInvalid: true,
      );
      await _pump(tester, _detail(inventory: const [invalidRing]));

      expect(
        find.text(
          "Une harmonisation n'est plus valide : ses bonus sont suspendus.",
        ),
        findsOneWidget,
      );
      expect(
        find.text('Harmonisation invalide · bonus suspendus'),
        findsOneWidget,
      );
      expect(find.text('INVALIDE'), findsOneWidget);

      await tester.tap(find.text("Voir l'objet"));
      await tester.pumpAndSettle();

      expect(find.text("Rompre l'harmonisation"), findsOneWidget);

      // Lecture seule : bandeau conservé, sans accès à la feuille d'actions.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _pump(
        tester,
        _detail(inventory: const [invalidRing]),
        actionsDisabled: true,
      );
      await tester.pumpAndSettle();
      expect(find.text("Voir l'objet"), findsNothing);
      await tester.tap(find.byKey(const Key('invalidAttunementBanner')));
      await tester.pumpAndSettle();
      expect(find.text("Rompre l'harmonisation"), findsNothing);
      expect(find.text('Retirer'), findsNothing);
    });

    testWidgets('demande d\'ouverture venue de l\'onglet Équip. : la feuille '
        'de l\'objet s\'ouvre une seule fois', (tester) async {
      var handled = 0;
      await _pump(
        tester,
        _detail(inventory: const [_rope, _ring]),
        openItemActionsRequest: _ring.id,
        onItemActionsRequestHandled: () => handled++,
      );
      await tester.pumpAndSettle();

      expect(handled, 1);
      // La ligne, puis le titre de la feuille.
      expect(find.text('Anneau de protection'), findsOneWidget);
      expect(find.text('ANNEAU DE PROTECTION'), findsOneWidget);
      expect(find.text('Retirer'), findsOneWidget);
    });

    testWidgets('demande d\'ouverture pendant une écriture ou en lecture seule '
        '(actionsDisabled) : panneau « Infos », aucune action', (tester) async {
      var handled = 0;
      final recorder = await _pump(
        tester,
        _detail(inventory: const [_rope, _ring]),
        actionsDisabled: true,
        openItemActionsRequest: _ring.id,
        onItemActionsRequestHandled: () => handled++,
      );
      await tester.pumpAndSettle();

      expect(handled, 1);
      expect(find.text('ANNEAU DE PROTECTION'), findsOneWidget);
      for (final action in [
        'Équiper',
        'Retirer',
        "S'harmoniser pendant un repos",
      ]) {
        expect(find.text(action), findsNothing, reason: action);
      }
      expect(recorder.toggleCalls, isEmpty);
    });

    testWidgets('demande d\'ouverture d\'un objet masqué par le filtre et la '
        'recherche : sa feuille s\'ouvre, filtre et recherche restent', (
      tester,
    ) async {
      final detail = _detail(inventory: const [_dagger, _rope, _ring]);
      await _pump(tester, detail);
      await tester.tap(
        find.byKey(const ValueKey('inventoryFilterChip-weapons')),
      );
      await tester.tap(_searchButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'dague');
      await tester.pumpAndSettle();
      expect(find.text('Anneau de protection'), findsNothing);

      var handled = 0;
      await _pump(
        tester,
        detail,
        openItemActionsRequest: _ring.id,
        onItemActionsRequestHandled: () => handled++,
      );
      await tester.pumpAndSettle();

      expect(handled, 1);
      // Le titre de la feuille seul : la ligne reste masquée.
      expect(find.text('Anneau de protection'), findsNothing);
      expect(find.text('ANNEAU DE PROTECTION'), findsOneWidget);
      expect(find.text('Retirer'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Anneau de protection'), findsNothing);
      expect(find.text('ANNEAU DE PROTECTION'), findsNothing);
      expect(find.byType(CharacterInventoryItemRow), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('demande d\'ouverture d\'un objet absent : prise en compte, '
        'rien ne s\'ouvre', (tester) async {
      var handled = 0;
      await _pump(
        tester,
        _detail(inventory: const [_rope]),
        openItemActionsRequest: 'disparu',
        onItemActionsRequestHandled: () => handled++,
      );
      await tester.pumpAndSettle();

      expect(handled, 1);
      expect(find.text('Retirer'), findsNothing);
    });
  });

  group(
    'tri "objets équipés en premier" (partition stable, pas de List.sort)',
    () {
      testWidgets(
        'les objets équipés apparaissent tous avant les non équipés, l\'ordre '
        'relatif à l\'intérieur de chaque groupe (équipé/non équipé) restant '
        'celui de la requête d\'origine',
        (tester) async {
          const potion = CharacterInventoryItem(
            id: 'inv-1',
            itemId: 1,
            name: 'Potion de soins',
            category: 'equipement_general',
            quantity: 1,
            equipped: false,
          );
          const dagger = CharacterInventoryItem(
            id: 'inv-2',
            itemId: 2,
            name: 'Dague',
            category: 'arme',
            quantity: 1,
            equipped: true,
          );
          const rope = CharacterInventoryItem(
            id: 'inv-3',
            itemId: 3,
            name: 'Corde',
            category: 'equipement_general',
            quantity: 1,
            equipped: false,
          );
          const armor = CharacterInventoryItem(
            id: 'inv-4',
            itemId: 4,
            name: 'Armure de plates',
            category: 'armure',
            quantity: 1,
            equipped: true,
          );

          // Ordre brut de la requête : non équipé, équipé, non équipé,
          // équipé — attendu à l'écran : les deux équipés dans leur ordre
          // d'origine (dague puis armure), puis les deux non équipés dans
          // leur ordre d'origine (potion puis corde).
          await _pump(
            tester,
            _detail(inventory: const [potion, dagger, rope, armor]),
          );

          final renderedNames = tester
              .widgetList<CharacterInventoryItemRow>(
                find.byType(CharacterInventoryItemRow),
              )
              .map((row) => row.item.name)
              .toList();

          expect(renderedNames, [
            'Dague',
            'Armure de plates',
            'Potion de soins',
            'Corde',
          ]);
        },
      );
    },
  );

  group('capacité de transport (docs/cahier-des-charges/'
      '11-fonctionnalites-a-ajouter.md section 3)', () {
    testWidgets(
      'jauge "CHARGE" toujours affichée, même inventaire vide (capacité = '
      'Force x 7,5 kg, Force par défaut 10 -> 75 kg)',
      (tester) async {
        await _pump(tester, _detail());

        expect(find.text('CHARGE'), findsOneWidget);
        expect(find.text('0 / 75 kg'), findsOneWidget);
      },
    );

    testWidgets('capacité dérivée du score de Force réel (16 -> 120 kg)', (
      tester,
    ) async {
      await _pump(tester, _detail(abilityScores: const {'str': 16}));

      expect(find.text('0 / 120 kg'), findsOneWidget);
    });

    testWidgets(
      'poids total supérieur à la capacité : alerte "Surchargé" affichée',
      (tester) async {
        await _pump(
          tester,
          _detail(
            abilityScores: const {'str': 8},
            inventory: const [
              CharacterInventoryItem(
                id: 'inv-1',
                itemId: 1,
                name: 'Enclume',
                category: 'equipement_general',
                quantity: 1,
                equipped: false,
                totalWeight: 100,
              ),
            ],
          ),
        );

        expect(find.text('0 / 60 kg'), findsNothing);
        expect(find.text('100 / 60 kg'), findsOneWidget);
        expect(
          find.text('Surchargé — poids supérieur à la capacité de transport.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('poids sous la capacité : aucune alerte "Surchargé"', (
      tester,
    ) async {
      await _pump(tester, _detail(inventory: const [_dagger]));

      expect(
        find.text('Surchargé — poids supérieur à la capacité de transport.'),
        findsNothing,
      );
    });
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement. Les
    // libellés `InventoryCategoryFilter.label`/`CurrencyKind.fullLabel`
    // (classes domain sans `BuildContext`) restent en français, hors
    // périmètre de ce lot — voir le registre de dette technique.
    testWidgets('état vide, « + », jauge "CHARGE" et sheet de monnaie en '
        'anglais', (tester) async {
      await _pump(tester, _detail(currencyGp: 5), locale: const Locale('en'));

      expect(find.text('Empty inventory'), findsOneWidget);
      expect(find.text('No item in this inventory yet.'), findsOneWidget);
      expect(find.byTooltip('Add an item or a reward'), findsOneWidget);
      expect(find.text('LOAD'), findsOneWidget);
      expect(find.text('0 / 75 kg'), findsOneWidget);

      await tester.tap(find.text('GOLD PIECES'));
      await tester.pumpAndSettle();

      // `currencyLabel` reste `CurrencyKind.fullLabel`, non traduit.
      expect(find.text("Adjust pièces d'or"), findsOneWidget);
      // `SheetSegmentedControl` met ses libellés en majuscules (voir
      // `core/widgets/segmented_toggle.dart`).
      expect(find.text('ADD'), findsOneWidget);
      expect(find.text('REMOVE'), findsOneWidget);
    });

    testWidgets(
      'filtre de catégorie, en-tête ÉQUIPÉ, recherche et entrée Récompense '
      'en anglais',
      (tester) async {
        await _pump(
          tester,
          _detail(
            inventory: const [
              CharacterInventoryItem(
                id: 'inv-1',
                itemId: 2,
                name: 'Grimoire',
                category: 'objet_magique',
                quantity: 1,
                equipped: true,
                totalWeight: 3,
              ),
            ],
          ),
          locale: const Locale('en'),
          onAddReward: () {},
        );

        expect(find.text('1 item'), findsOneWidget);
        // Les libellés des puces restent `InventoryCategoryFilter.label`
        // (domain, non traduit, D340).
        expect(
          find.byKey(const ValueKey('inventoryFilterChip-all')),
          findsOneWidget,
        );
        expect(find.text('Tout'), findsOneWidget);
        // Titre de la carte et pastille de la ligne.
        expect(find.text('EQUIPPED'), findsNWidgets(2));
        expect(find.text('Magic item · 3 kg'), findsOneWidget);

        await tester.tap(_searchButton);
        await tester.pumpAndSettle();
        expect(find.text('Search for an item'), findsOneWidget);

        await tester.tap(_addButton);
        await tester.pumpAndSettle();
        expect(find.text('Reward'), findsOneWidget);
      },
    );

    testWidgets('alerte de surcharge en anglais', (tester) async {
      await _pump(
        tester,
        _detail(
          abilityScores: const {'str': 8},
          inventory: const [
            CharacterInventoryItem(
              id: 'inv-1',
              itemId: 1,
              name: 'Enclume',
              category: 'equipement_general',
              quantity: 1,
              equipped: false,
              totalWeight: 100,
            ),
          ],
        ),
        locale: const Locale('en'),
      );

      expect(
        find.text('Overloaded — weight exceeds carrying capacity.'),
        findsOneWidget,
      );
    });

    testWidgets('catégorie filtrée sans objet correspondant en anglais', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(inventory: const [_customItem]),
        locale: const Locale('en'),
      );

      await tester.tap(
        find.byKey(const ValueKey('inventoryFilterChip-weapons')),
      );
      await tester.pumpAndSettle();

      expect(find.text('No item in this category.'), findsOneWidget);
      expect(find.text('Show all'), findsOneWidget);
    });
  });

  group('infusion active (Artificier, ticket Project #7 #375, lève D93)', () {
    testWidgets('objet assigné à une infusion connue : mini-badge « Infusion » '
        'à côté du nom, l\'infusion nommée dans « Infos »', (tester) async {
      await _pump(
        tester,
        _detail(
          inventory: [_dagger],
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-1',
              name: 'Armure renforcée',
              assignedInventoryItemId: 'inv-1',
            ),
          ],
        ),
      );

      expect(find.text('Infusion'), findsOneWidget);
      expect(find.text('Infusion : Armure renforcée'), findsNothing);

      await tester.tap(find.text('Dague'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();
      expect(find.text('Armure renforcée'), findsOneWidget);
    });

    testWidgets('objet sans infusion assignée : aucune ligne "Infusion"', (
      tester,
    ) async {
      await _pump(
        tester,
        _detail(
          inventory: [_dagger],
          knownInfusions: const [
            KnownInfusion(
              characterClassOptionId: 'cco-1',
              name: 'Armure renforcée',
              assignedInventoryItemId: 'inv-999',
            ),
          ],
        ),
      );

      expect(find.textContaining('Infusion'), findsNothing);
    });
  });
}
