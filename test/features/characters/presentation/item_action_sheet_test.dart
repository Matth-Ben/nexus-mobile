// Tests de widget de la sheet "Actions d'objet"
// (`presentation/widgets/item_action_sheet.dart`) et du panneau "Infos"
// qu'elle peut ouvrir — même patron que `spell_action_sheet_test.dart` : la
// sheet est ouverte depuis un `Builder` minimal, les callbacks sont de
// simples closures enregistrant leurs appels (toute la logique d'écriture
// réseau vit dans `character_detail_screen.dart`, hors périmètre de ce
// fichier).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/alert_banner.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/features/characters/domain/attunement_prerequisites.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/item_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/item_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../support/attunement_fixtures.dart';

const _customItem = CharacterInventoryItem(
  id: 'inv-custom',
  name: 'Petit sac de sable',
  quantity: 1,
  equipped: false,
);

const _sword = CharacterInventoryItem(
  id: 'inv-sword',
  itemId: 1,
  name: 'Épée longue',
  category: 'arme',
  quantity: 1,
  equipped: false,
  unitWeight: 1.5,
  costAmount: 15,
  description: 'Une lame affûtée.',
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'tranchant',
    properties: ['polyvalente(1d10)'],
    rangeNormal: null,
    rangeMax: null,
  ),
);

const _swordEquipped = CharacterInventoryItem(
  id: 'inv-sword-2',
  itemId: 6,
  name: 'Épée courte',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
);

const _armor = CharacterInventoryItem(
  id: 'inv-armor',
  itemId: 2,
  name: 'Chemise de mailles',
  category: 'armure',
  quantity: 1,
  equipped: true,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: 13,
    acDexBonus: 'max_2',
    strengthRequirement: null,
    stealthDisadvantage: false,
  ),
);

const _potion = CharacterInventoryItem(
  id: 'inv-potion',
  itemId: 3,
  name: 'Potion de soins',
  category: 'equipement_general',
  quantity: 3,
  equipped: false,
  consumable: true,
);

const _magicItem = CharacterInventoryItem(
  id: 'inv-magic',
  itemId: 4,
  name: 'Amulette de vitalité',
  category: 'objet_magique',
  quantity: 1,
  equipped: false,
  rarity: 'rare',
  requiresAttunement: true,
);

void main() {
  List<CharacterInventoryItem> useCalls = [];
  List<CharacterInventoryItem> toggleCalls = [];
  List<CharacterInventoryItem> attuneDuringRestCalls = [];
  List<CharacterInventoryItem> endAttunementCalls = [];
  List<CharacterInventoryItem> removeCalls = [];
  List<(CharacterInventoryItem, WeaponSlot)> equipWeaponCalls = [];
  int editPriceCallCount = 0;

  Future<void> pumpSheet(
    WidgetTester tester, {
    required CharacterInventoryItem item,
    int attunedCount = 0,
    AttunementItemStatus? attunement,
    List<CharacterInventoryItem> equippedWeapons = const [],
    int? weaponAttackBonus,
    int? weaponDamageModifier,
    Locale locale = const Locale('fr'),
    bool enableEditItemPrice = false,
  }) async {
    useCalls = [];
    toggleCalls = [];
    attuneDuringRestCalls = [];
    endAttunementCalls = [];
    removeCalls = [];
    equipWeaponCalls = [];
    editPriceCallCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        // `weapon_slot_picker_sheet.dart` (sheet "Choisir un set", ouverte
        // par "Équiper"/"Changer de set" depuis `item_action_sheet.dart`) lit
        // `AppLocalizations.of(context)!` (chantier "traduction de l'app"
        // Phase B, lot "Characters — classe/race/maîtrises") : sans ces
        // delegates, l'appel renverrait `null` et le `!` planterait —
        // ricochet trouvé en lançant la suite complète.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showItemActionSheet(
                  context,
                  item: item,
                  onUseItem: useCalls.add,
                  onToggleEquipped: toggleCalls.add,
                  attunement:
                      attunement ??
                      attunementStatusFor(item, count: attunedCount),
                  onAttuneDuringRest: attuneDuringRestCalls.add,
                  onEndAttunement: endAttunementCalls.add,
                  onRemoveItem: removeCalls.add,
                  equippedWeapons: equippedWeapons,
                  onEquipWeaponToSlot: (item, slot) =>
                      equipWeaponCalls.add((item, slot)),
                  weaponAttackBonus: weaponAttackBonus,
                  weaponDamageModifier: weaponDamageModifier,
                  onEditItemPrice: enableEditItemPrice
                      ? () => editPriceCallCount++
                      : null,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  group('sheet d\'actions', () {
    testWidgets('un objet personnalisé n\'a que "Infos" et "Retirer"', (
      tester,
    ) async {
      await pumpSheet(tester, item: _customItem);

      expect(find.text('Petit sac de sable'), findsOneWidget);
      expect(find.text('Objet personnalisé · x1'), findsOneWidget);
      expect(find.text('Infos'), findsOneWidget);
      expect(find.text('Utiliser'), findsNothing);
      expect(find.text('Équiper'), findsNothing);
      expect(find.text('Déséquiper'), findsNothing);
      expect(find.text('Retirer'), findsOneWidget);
    });

    testWidgets(
      'une arme non équipée : "Équiper" (pas "Utiliser", pas consommable) '
      'ouvre la sheet de choix de set puis appelle onEquipWeaponToSlot',
      (tester) async {
        await pumpSheet(tester, item: _sword);

        expect(find.text('Équiper'), findsOneWidget);
        expect(find.text('Utiliser'), findsNothing);
        expect(find.text('Déséquiper'), findsNothing);

        await tester.tap(find.text('Équiper'));
        await tester.pumpAndSettle();

        expect(find.text('CHOISIR UN SET'), findsOneWidget);
        await tester.tap(find.text('Set principal'));
        await tester.pumpAndSettle();

        expect(equipWeaponCalls, [(_sword, WeaponSlot.principal)]);
        expect(toggleCalls, isEmpty);
      },
    );

    testWidgets(
      'une arme déjà équipée : libellé "Changer de set" (choix de set) + '
      '"Déséquiper" séparée (bascule directe)',
      (tester) async {
        await pumpSheet(
          tester,
          item: _swordEquipped,
          equippedWeapons: [_swordEquipped],
        );

        expect(find.text('Changer de set'), findsOneWidget);
        expect(find.text('Déséquiper'), findsOneWidget);
        expect(find.text('Équiper'), findsNothing);

        await tester.tap(find.text('Déséquiper'));
        await tester.pumpAndSettle();

        expect(toggleCalls, [_swordEquipped]);
        expect(equipWeaponCalls, isEmpty);
      },
    );

    testWidgets(
      'une arme déjà équipée : "Changer de set" ouvre la sheet, un set '
      'occupé affiche le nom de l\'arme qui l\'occupe',
      (tester) async {
        const other = CharacterInventoryItem(
          id: 'inv-sword-3',
          itemId: 7,
          name: 'Hachette',
          category: 'arme',
          quantity: 1,
          equipped: true,
          weaponSlot: WeaponSlot.secondary,
        );
        await pumpSheet(
          tester,
          item: _swordEquipped,
          equippedWeapons: [_swordEquipped, other],
        );

        await tester.tap(find.text('Changer de set'));
        await tester.pumpAndSettle();

        expect(find.text('Hachette'), findsOneWidget);

        await tester.tap(find.text('Set secondaire'));
        await tester.pumpAndSettle();

        expect(equipWeaponCalls, [(_swordEquipped, WeaponSlot.secondary)]);
      },
    );

    testWidgets('une armure déjà équipée : libellé "Déséquiper"', (
      tester,
    ) async {
      await pumpSheet(tester, item: _armor);

      expect(find.text('Déséquiper'), findsOneWidget);
      expect(find.text('Équiper'), findsNothing);

      await tester.tap(find.text('Déséquiper'));
      await tester.pumpAndSettle();

      expect(toggleCalls, [_armor]);
    });

    testWidgets(
      'un objet consommable : "Utiliser" (pas "Équiper"/"Déséquiper", '
      'catégorie non équipable)',
      (tester) async {
        await pumpSheet(tester, item: _potion);

        expect(find.text('Utiliser'), findsOneWidget);
        expect(find.text('Équiper'), findsNothing);

        await tester.tap(find.text('Utiliser'));
        await tester.pumpAndSettle();

        expect(useCalls, [_potion]);
      },
    );

    testWidgets(
      '"Retirer" ouvre le dialogue de confirmation ; "Annuler" ne déclenche '
      'rien',
      (tester) async {
        await pumpSheet(tester, item: _sword);

        await tester.tap(find.text('Retirer'));
        await tester.pumpAndSettle();

        expect(find.text('Retirer Épée longue ?'), findsOneWidget);
        expect(find.text('Cette action est définitive.'), findsOneWidget);

        await tester.tap(find.text('ANNULER'));
        await tester.pumpAndSettle();

        expect(removeCalls, isEmpty);
      },
    );

    testWidgets('"Retirer" confirmé appelle onRemoveItem', (tester) async {
      await pumpSheet(tester, item: _sword);

      await tester.tap(find.text('Retirer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retirer'));
      await tester.pumpAndSettle();

      expect(removeCalls, [_sword]);
    });

    testWidgets(
      'éligible (ticket #379, B1/B2) : ligne « Harmonisation requise », '
      '« S\'harmoniser pendant un repos » appelle onAttuneDuringRest',
      (tester) async {
        await pumpSheet(tester, item: _magicItem);

        expect(find.text('Harmonisation requise'), findsOneWidget);
        expect(find.text("S'harmoniser pendant un repos"), findsOneWidget);

        await tester.tap(find.text("S'harmoniser pendant un repos"));
        await tester.pumpAndSettle();

        expect(attuneDuringRestCalls, [_magicItem]);
        expect(endAttunementCalls, isEmpty);
      },
    );

    testWidgets(
      'prérequis connu : « Harmonisation : Barde ou Clerc » (B1) ; non '
      'vérifiable : suffixe « · à vérifier avec votre MJ »',
      (tester) async {
        const prerequisites = AttunementPrerequisites([
          AttunementPrerequisiteTerm(
            type: AttunementTermType.characterClass,
            referenceId: 2,
            referenceName: 'Barde',
          ),
          AttunementPrerequisiteTerm(
            type: AttunementTermType.characterClass,
            referenceId: 3,
            referenceName: 'Clerc',
          ),
        ]);
        await pumpSheet(
          tester,
          item: _magicItem,
          attunement: attunementStatusFor(
            _magicItem,
            prerequisites: prerequisites,
          ),
        );
        expect(find.text('Harmonisation : Barde ou Clerc'), findsOneWidget);
        // Ferme la feuille avant d'en rouvrir une autre.
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await pumpSheet(
          tester,
          item: _magicItem,
          attunement: attunementStatusFor(
            _magicItem,
            prerequisites: prerequisites,
            prerequisiteStatus: AttunementPrerequisiteStatus.unverifiable,
          ),
        );
        expect(
          find.text(
            'Harmonisation : Barde ou Clerc · à vérifier avec votre MJ',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('harmonisé : « Rompre l\'harmonisation » appelle '
        'onEndAttunement', (tester) async {
      const attuned = CharacterInventoryItem(
        id: 'inv-magic-attuned',
        itemId: 5,
        name: 'Bague harmonisée',
        category: 'objet_magique',
        quantity: 1,
        equipped: false,
        requiresAttunement: true,
        isAttuned: true,
      );
      await pumpSheet(tester, item: attuned, attunedCount: 3);

      expect(find.text("Rompre l'harmonisation"), findsOneWidget);
      expect(find.text("S'harmoniser pendant un repos"), findsNothing);
      expect(find.byType(AlertBanner), findsNothing);

      await tester.tap(find.text("Rompre l'harmonisation"));
      await tester.pumpAndSettle();

      expect(endAttunementCalls, [attuned]);
    });

    testWidgets(
      'harmonisation invalide (B5) : bandeau d\'alerte avec le prérequis, '
      '« Rompre l\'harmonisation » reste proposé',
      (tester) async {
        const invalid = CharacterInventoryItem(
          id: 'inv-staff',
          itemId: 7,
          name: 'Bâton de feu',
          category: 'objet_magique',
          quantity: 1,
          equipped: false,
          requiresAttunement: true,
          isAttuned: true,
          attunementInvalid: true,
          attunementPrerequisites: AttunementPrerequisites([
            AttunementPrerequisiteTerm(
              type: AttunementTermType.characterClass,
              referenceId: 4,
              referenceName: 'Druide',
            ),
          ]),
        );
        await pumpSheet(
          tester,
          item: invalid,
          attunement: attunementStatusFor(
            invalid,
            count: 1,
            prerequisiteStatus: AttunementPrerequisiteStatus.notMet,
          ),
        );

        expect(find.byType(AlertBanner), findsOneWidget);
        expect(
          find.text(
            'Harmonisation invalide : le prérequis « Druide » n\'est plus '
            'rempli. Les bonus de l\'objet sont suspendus ; rompez '
            'l\'harmonisation pour libérer l\'emplacement.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text("Rompre l'harmonisation"));
        await tester.pumpAndSettle();
        expect(endAttunementCalls, [invalid]);
      },
    );

    testWidgets(
      'plafond atteint (B3) : action désactivée, « Limite (3) atteinte » et '
      'explication hors opacité, tap sans effet',
      (tester) async {
        await pumpSheet(tester, item: _magicItem, attunedCount: 3);

        expect(find.text('Limite (3) atteinte'), findsOneWidget);
        final explanation = find.text(
          'Vous êtes harmonisé à 3 objets sur 3. Rompez une harmonisation '
          'pour en libérer une.',
        );
        expect(explanation, findsOneWidget);
        expect(
          find.ancestor(of: explanation, matching: find.byType(Opacity)),
          findsNothing,
        );

        await tester.tap(
          find.text("S'harmoniser pendant un repos"),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();

        expect(attuneDuringRestCalls, isEmpty);
      },
    );

    testWidgets('doublon (B3) : « Déjà harmonisé » et son explication', (
      tester,
    ) async {
      await pumpSheet(
        tester,
        item: _magicItem,
        attunement: attunementStatusFor(
          _magicItem,
          count: 1,
          blockReason: AttunementBlockReason.duplicate,
        ),
      );

      expect(find.text('Déjà harmonisé'), findsOneWidget);
      expect(
        find.text(
          'Vous êtes déjà harmonisé à un autre exemplaire de cet objet.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.text("S'harmoniser pendant un repos"),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(attuneDuringRestCalls, isEmpty);
    });

    testWidgets('prérequis non rempli (B3) : « Prérequis non rempli » et '
        'phrase avec le prérequis', (tester) async {
      await pumpSheet(
        tester,
        item: _magicItem,
        attunement: attunementStatusFor(
          _magicItem,
          prerequisites: const AttunementPrerequisites([
            AttunementPrerequisiteTerm(type: AttunementTermType.spellcaster),
          ]),
          prerequisiteStatus: AttunementPrerequisiteStatus.notMet,
          blockReason: AttunementBlockReason.prerequisite,
        ),
      );

      expect(find.text('Prérequis non rempli'), findsOneWidget);
      expect(
        find.text('Prérequis non rempli : lanceur de sorts.'),
        findsOneWidget,
      );
    });

    testWidgets('harmonisé sans être harmonisable (infusion retirée, R2) : '
        '« Rompre l\'harmonisation » reste proposé', (tester) async {
      const ghost = CharacterInventoryItem(
        id: 'inv-ghost',
        itemId: 30,
        name: 'Épée longue',
        category: 'arme',
        quantity: 1,
        equipped: false,
        isAttuned: true,
      );
      await pumpSheet(tester, item: ghost, attunedCount: 1);

      expect(find.text("Rompre l'harmonisation"), findsOneWidget);
      await tester.tap(find.text("Rompre l'harmonisation"));
      await tester.pumpAndSettle();
      expect(endAttunementCalls, [ghost]);
    });

    testWidgets(
      'un objet ne requérant pas d\'harmonisation : action absente de la '
      'sheet',
      (tester) async {
        await pumpSheet(tester, item: _sword);

        expect(find.text("S'harmoniser pendant un repos"), findsNothing);
        expect(find.text("Rompre l'harmonisation"), findsNothing);
      },
    );

    testWidgets(
      'retirer un objet harmonisé (B8) : la confirmation mentionne la '
      'rupture',
      (tester) async {
        const attuned = CharacterInventoryItem(
          id: 'inv-magic-attuned',
          itemId: 5,
          name: 'Bague harmonisée',
          category: 'objet_magique',
          quantity: 1,
          equipped: false,
          requiresAttunement: true,
          isAttuned: true,
        );
        await pumpSheet(tester, item: attuned, attunedCount: 1);

        await tester.tap(find.text('Retirer'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Cette action est définitive. Votre harmonisation à cet objet '
            'sera rompue.',
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('action « Modifier » (surcharge de prix, spec du prix d\'un objet '
      'modifiable, §2b)', () {
    testWidgets('objet du catalogue + onEditItemPrice fourni : « Modifier » '
        'apparaît, le tap la ferme et appelle le callback', (tester) async {
      await pumpSheet(tester, item: _sword, enableEditItemPrice: true);

      expect(find.text('Modifier'), findsOneWidget);
      await tester.tap(find.text('Modifier'));
      await tester.pumpAndSettle();

      expect(editPriceCallCount, 1);
      // La sheet d'actions s'est fermée (pas de double affichage).
      expect(find.text('Infos'), findsNothing);
    });

    testWidgets('objet du catalogue sans onEditItemPrice : pas de '
        '« Modifier »', (tester) async {
      await pumpSheet(tester, item: _sword);

      expect(find.text('Modifier'), findsNothing);
    });

    testWidgets('objet personnalisé : jamais « Modifier » (le prix se fixe '
        'dans le formulaire complet)', (tester) async {
      await pumpSheet(tester, item: _customItem, enableEditItemPrice: true);

      expect(find.text('Modifier'), findsNothing);
    });

    testWidgets('lien « Fixer un prix » du panneau « Infos » : ferme le '
        'panneau et appelle le même callback', (tester) async {
      await pumpSheet(tester, item: _magicItem, enableEditItemPrice: true);

      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();

      expect(find.text('Non estimé'), findsOneWidget);
      await tester.tap(find.text('Fixer un prix'));
      await tester.pumpAndSettle();

      expect(editPriceCallCount, 1);
      expect(find.text('AMULETTE DE VITALITÉ'), findsNothing);
    });
  });

  group('panneau "Infos"', () {
    testWidgets('une arme non équipée : poids unitaire, coût, dégâts, '
        'propriétés, description, AUCUN bouton en pied (choisir un set ne '
        'peut pas se représenter par un simple bouton bascule)', (
      tester,
    ) async {
      await pumpSheet(tester, item: _sword);

      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();

      expect(find.text('ÉPÉE LONGUE'), findsOneWidget);
      expect(find.text('Poids unitaire'), findsOneWidget);
      expect(find.text('1,5 kg'), findsOneWidget);
      expect(find.text('Prix'), findsOneWidget);
      expect(find.text('15 PO'), findsOneWidget);
      expect(find.text('Dégâts'), findsOneWidget);
      expect(find.text('1d8 tranchant'), findsOneWidget);
      expect(find.text('Propriétés'), findsOneWidget);
      expect(find.text('polyvalente(1d10)'), findsOneWidget);
      // Pas de portée (arme de corps à corps, rangeNormal nul).
      expect(find.text('Portée'), findsNothing);
      // Non équipée -> aucune ligne "Set".
      expect(find.text('Set'), findsNothing);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('Une lame affûtée.'), findsOneWidget);

      expect(find.byType(PrimaryButton), findsNothing);
    });

    testWidgets(
      'une arme équipée assignée à un set : ligne "Set" en lecture seule, '
      'toujours aucun bouton en pied',
      (tester) async {
        await pumpSheet(tester, item: _swordEquipped);

        await tester.tap(find.text('Infos'));
        await tester.pumpAndSettle();

        expect(find.text('Set'), findsOneWidget);
        expect(find.text('Set principal'), findsOneWidget);
        expect(find.byType(PrimaryButton), findsNothing);
      },
    );

    testWidgets('une armure : CA de base, bonus Dex, désavantage discrétion, '
        'force requise omise si nulle', (tester) async {
      await pumpSheet(tester, item: _armor);

      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();

      expect(find.text('CA de base'), findsOneWidget);
      expect(find.text('13'), findsOneWidget);
      expect(find.text('Bonus Dex'), findsOneWidget);
      expect(find.text('+2 max'), findsOneWidget);
      expect(find.text('Force requise'), findsNothing);
      expect(find.text('Désavantage discrétion'), findsOneWidget);
      expect(find.text('Non'), findsOneWidget);

      // Déjà équipée -> le footer propose "Déséquiper".
      expect(find.widgetWithText(PrimaryButton, 'DÉSÉQUIPER'), findsOneWidget);
    });

    testWidgets('un objet magique : rareté affichée, jamais en doré (texte '
        'textPrimary), lien « S\'harmoniser pendant un repos » (B6)', (
      tester,
    ) async {
      await pumpSheet(tester, item: _magicItem);

      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();

      expect(find.text('Rareté'), findsOneWidget);
      expect(find.text('Rare'), findsOneWidget);
      expect(find.text("S'harmoniser pendant un repos"), findsOneWidget);
      // Ni consommable ni équipable -> aucun bouton en pied.
      expect(find.byType(PrimaryButton), findsNothing);

      await tester.tap(find.text("S'harmoniser pendant un repos"));
      await tester.pumpAndSettle();

      expect(attuneDuringRestCalls, [_magicItem]);
      // Le panneau se referme (même principe que la bascule
      // "Préparer ce sort" de l'onglet Sorts).
      expect(find.text('AMULETTE DE VITALITÉ'), findsNothing);
    });

    testWidgets(
      'plafond de 3 objets harmonisés atteint : le lien du panneau est '
      'désactivé (grisé), explication affichée',
      (tester) async {
        await pumpSheet(tester, item: _magicItem, attunedCount: 3);

        await tester.tap(find.text('Infos'));
        await tester.pumpAndSettle();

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

        expect(attuneDuringRestCalls, isEmpty);
      },
    );

    testWidgets('description absente affiche un texte de repli', (
      tester,
    ) async {
      await pumpSheet(tester, item: _customItem);

      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();

      expect(find.text('Aucune description disponible.'), findsOneWidget);
      // Objet personnalisé : ni poids ni coût connus, aucune ligne affichée
      // avant la description.
      expect(find.text('Poids unitaire'), findsNothing);
      expect(find.text('Coût'), findsNothing);
    });

    testWidgets(
      "un objet consommable : le bouton 'Utiliser' du panneau délègue à "
      'onUseItem',
      (tester) async {
        await pumpSheet(tester, item: _potion);

        await tester.tap(find.text('Infos'));
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(PrimaryButton, 'UTILISER'));
        await tester.pumpAndSettle();

        expect(useCalls, [_potion]);
      },
    );

    testWidgets(
      'weaponAttackBonus/weaponDamageModifier : ligne "Attaque" et dégâts '
      'avec le modificateur intégré ("1d8+3 tranchant")',
      (tester) async {
        await pumpSheet(
          tester,
          item: _sword,
          weaponAttackBonus: 5,
          weaponDamageModifier: 3,
        );

        await tester.tap(find.text('Infos'));
        await tester.pumpAndSettle();

        expect(find.text('Attaque'), findsOneWidget);
        expect(find.text('+5'), findsOneWidget);
        expect(find.text('Dégâts'), findsOneWidget);
        expect(find.text('1d8+3 tranchant'), findsOneWidget);
      },
    );

    testWidgets('weaponAttackBonus/weaponDamageModifier absents : pas de ligne '
        '"Attaque", dégâts sans modificateur ("1d8 tranchant")', (
      tester,
    ) async {
      await pumpSheet(tester, item: _sword);

      await tester.tap(find.text('Infos'));
      await tester.pumpAndSettle();

      expect(find.text('Attaque'), findsNothing);
      expect(find.text('1d8 tranchant'), findsOneWidget);
    });

    testWidgets(
      'readOnly: true (ex. tap depuis la carte "ARMES ÉQUIPÉES") : ni le '
      'lien d\'harmonisation ni le bouton en pied ne sont rendus',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showItemInfoPanel(
                      context,
                      item: _magicItem,
                      onUseItem: (_) {},
                      onToggleEquipped: (_) {},
                      readOnly: true,
                    ),
                    child: const Text('Ouvrir'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Ouvrir'));
        await tester.pumpAndSettle();

        expect(find.text('AMULETTE DE VITALITÉ'), findsOneWidget);
        expect(find.text('Rareté'), findsOneWidget);
        expect(find.text("S'harmoniser pendant un repos"), findsNothing);
        expect(find.byType(PrimaryButton), findsNothing);
      },
    );
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets(
      'sheet d\'actions : Info/Use/Equip/Remove et sous-titre en anglais',
      (tester) async {
        await pumpSheet(tester, item: _sword, locale: const Locale('en'));

        expect(find.text('Info'), findsOneWidget);
        expect(find.text('Equip'), findsOneWidget);
        expect(find.text('Remove'), findsOneWidget);

        await tester.tap(find.text('Remove'));
        await tester.pumpAndSettle();

        expect(find.text('Remove Épée longue?'), findsOneWidget);
        expect(find.text('This action is permanent.'), findsOneWidget);
        expect(find.text('CANCEL'), findsOneWidget);
      },
    );

    testWidgets(
      'sheet d\'actions : arme équipée -> "Change set"/"Unequip" en anglais',
      (tester) async {
        await pumpSheet(
          tester,
          item: _swordEquipped,
          equippedWeapons: [_swordEquipped],
          locale: const Locale('en'),
        );

        expect(find.text('Change set'), findsOneWidget);
        expect(find.text('Unequip'), findsOneWidget);
      },
    );

    testWidgets('sheet d\'actions : objet consommable -> "Use" en anglais', (
      tester,
    ) async {
      await pumpSheet(tester, item: _potion, locale: const Locale('en'));

      expect(find.text('Use'), findsOneWidget);
    });

    testWidgets(
      'sheet d\'actions : harmonisation -> "Attune during a rest"/"Limit '
      '({cap}) reached" en anglais',
      (tester) async {
        await pumpSheet(
          tester,
          item: _magicItem,
          attunedCount: 3,
          locale: const Locale('en'),
        );

        expect(find.text('Limit (3) reached'), findsOneWidget);
        expect(find.text('Attune during a rest'), findsOneWidget);
        expect(find.text('Requires attunement'), findsOneWidget);
      },
    );

    testWidgets(
      'panneau "Infos" : libellés poids/coût/dégâts/propriétés en anglais',
      (tester) async {
        await pumpSheet(tester, item: _sword, locale: const Locale('en'));
        await tester.tap(find.text('Info'));
        await tester.pumpAndSettle();

        expect(find.text('Unit weight'), findsOneWidget);
        expect(find.text('Price'), findsOneWidget);
        expect(find.text('Damage'), findsOneWidget);
        expect(find.text('Properties'), findsOneWidget);
        expect(find.text('DESCRIPTION'), findsOneWidget);
      },
    );

    testWidgets(
      'panneau "Infos" d\'une armure : CA/bonus Dex/désavantage discrétion '
      'et bouton "Unequip" en anglais',
      (tester) async {
        await pumpSheet(tester, item: _armor, locale: const Locale('en'));
        await tester.tap(find.text('Info'));
        await tester.pumpAndSettle();

        expect(find.text('Base AC'), findsOneWidget);
        expect(find.text('Dex bonus'), findsOneWidget);
        expect(find.text('Stealth disadvantage'), findsOneWidget);
        expect(find.text('No'), findsOneWidget);
        expect(find.widgetWithText(PrimaryButton, 'UNEQUIP'), findsOneWidget);
      },
    );

    testWidgets(
      'panneau "Infos" d\'un objet magique : rareté, lien d\'harmonisation '
      'et légende de plafond en anglais',
      (tester) async {
        await pumpSheet(
          tester,
          item: _magicItem,
          attunedCount: 3,
          locale: const Locale('en'),
        );
        await tester.tap(find.text('Info'));
        await tester.pumpAndSettle();

        expect(find.text('Rarity'), findsOneWidget);
        expect(find.text('Rare'), findsOneWidget);
        expect(find.text('Attune during a rest'), findsOneWidget);
        expect(
          find.text(
            'You are attuned to 3 of 3 items. End an attunement to free a '
            'slot.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('panneau "Infos" : description de repli en anglais', (
      tester,
    ) async {
      await pumpSheet(tester, item: _customItem, locale: const Locale('en'));
      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();

      expect(find.text('No description available.'), findsOneWidget);
    });

    testWidgets('panneau "Infos" d\'un consommable : bouton "Use" en anglais', (
      tester,
    ) async {
      await pumpSheet(tester, item: _potion, locale: const Locale('en'));
      await tester.tap(find.text('Info'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(PrimaryButton, 'USE'), findsOneWidget);
    });
  });
}
