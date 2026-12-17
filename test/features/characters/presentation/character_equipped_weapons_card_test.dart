// Tests de widget de la carte « ARMES ÉQUIPÉES » de l'onglet « Personnage »
// — voir `character_detail_screen_test.dart`/`shared_character_view_screen_test.dart`
// pour son intégration.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/dice_type_badge.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _longbow = CharacterInventoryItem(
  id: 'inv-1',
  itemId: 10,
  name: 'Arc long',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'perforant',
    properties: ['lourde', 'munitions'],
    rangeNormal: 150,
    rangeMax: 600,
  ),
);

const _dagger = CharacterInventoryItem(
  id: 'inv-2',
  itemId: 11,
  name: 'Dague',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d4',
    damageType: 'perforant',
    properties: ['légère', 'finesse'],
  ),
);

Future<void> _pumpCard(
  WidgetTester tester,
  List<CharacterInventoryItem> weapons, {
  Map<String, int> abilityScores = const {},
  int proficiencyBonus = 2,
  List<String> weaponProficiencyNames = const [],
  Locale locale = const Locale('fr'),
  VoidCallback? onTapViewBag,
}) => tester.pumpWidget(
  MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Scaffold(
      body: SingleChildScrollView(
        child: CharacterEquippedWeaponsCard(
          weapons: weapons,
          abilityScores: abilityScores,
          proficiencyBonus: proficiencyBonus,
          weaponProficiencyNames: weaponProficiencyNames,
          onTapViewBag: onTapViewBag,
        ),
      ),
    ),
  ),
);

void main() {
  group('CharacterEquippedWeaponsCard', () {
    testWidgets('liste vide : état vide, pas de titre d\'arme', (tester) async {
      await _pumpCard(tester, const []);

      expect(find.text('ARMES ÉQUIPÉES'), findsOneWidget);
      expect(find.text('Aucune arme équipée'), findsOneWidget);
      expect(
        find.text(
          "Équipez une arme depuis l'onglet Inventaire pour qu'elle "
          'apparaisse ici.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'une arme (set principal) : nom, attaque, dégâts avec modificateur '
      '(sans propriétés/portée visibles), set secondaire affiche "Aucune '
      'arme dans ce set."',
      (tester) async {
        await _pumpCard(
          tester,
          const [_longbow],
          abilityScores: const {'dex': 16},
          weaponProficiencyNames: const ['martiales'],
        );

        expect(find.text('Arc long'), findsOneWidget);
        // Arc long : munitions -> Dextérité (16 -> +3) + maîtrise (martiale,
        // token 'martiales') +2 = +5.
        expect(find.text('Attaque'), findsOneWidget);
        expect(find.text('+5'), findsOneWidget);
        expect(find.text('1d8+3 perforant'), findsOneWidget);
        expect(find.widgetWithText(DiceTypeBadge, '1d8'), findsOneWidget);
        expect(find.text('lourde, munitions'), findsNothing);
        expect(find.textContaining('Portée'), findsNothing);
        expect(find.text('Aucune arme équipée'), findsNothing);
        expect(find.text('SET PRINCIPAL'), findsOneWidget);
        expect(find.text('SET SECONDAIRE'), findsOneWidget);
        expect(find.text('Aucune arme dans ce set.'), findsOneWidget);
      },
    );

    testWidgets(
      'arme sans modificateur applicable (caractéristiques par défaut à '
      '10) : dégâts sans signe (modificateur nul)',
      (tester) async {
        await _pumpCard(tester, const [_dagger]);

        expect(find.text('Dague'), findsOneWidget);
        expect(find.text('1d4 perforant'), findsOneWidget);
        expect(find.text('légère, finesse'), findsNothing);
        expect(find.textContaining('Portée'), findsNothing);
      },
    );

    testWidgets(
      'deux armes du même set (principal) : séparateur entre les deux, pas '
      'après la dernière, set secondaire vide',
      (tester) async {
        await _pumpCard(tester, const [_longbow, _dagger]);

        expect(find.text('Arc long'), findsOneWidget);
        expect(find.text('Dague'), findsOneWidget);
        // Un seul séparateur intra-groupe (set principal) : le séparateur
        // entre les deux sous-sections utilise le même widget
        // `SheetActionDivider`/`Divider` — total 2 (intra-groupe +
        // inter-groupes).
        expect(find.byType(Divider), findsNWidgets(2));
        expect(find.text('Aucune arme dans ce set.'), findsOneWidget);
      },
    );

    testWidgets(
      'une arme par set : chaque sous-section affiche son arme, aucun '
      'message "Aucune arme dans ce set."',
      (tester) async {
        const secondaryDagger = CharacterInventoryItem(
          id: 'inv-2b',
          itemId: 11,
          name: 'Dague de réserve',
          category: 'arme',
          quantity: 1,
          equipped: true,
          weaponSlot: WeaponSlot.secondary,
        );
        await _pumpCard(tester, const [_longbow, secondaryDagger]);

        expect(find.text('SET PRINCIPAL'), findsOneWidget);
        expect(find.text('SET SECONDAIRE'), findsOneWidget);
        expect(find.text('Arc long'), findsOneWidget);
        expect(find.text('Dague de réserve'), findsOneWidget);
        expect(find.text('Aucune arme dans ce set.'), findsNothing);
      },
    );

    testWidgets(
      'une arme sans weaponSlot (null) est traitée comme principale, par '
      'sécurité d\'affichage (ne devrait pas arriver après le backfill de '
      'migration)',
      (tester) async {
        const noSlot = CharacterInventoryItem(
          id: 'inv-4',
          itemId: 13,
          name: 'Masse ancienne',
          category: 'arme',
          quantity: 1,
          equipped: true,
        );
        await _pumpCard(tester, const [noSlot]);

        expect(find.text('SET PRINCIPAL'), findsOneWidget);
        expect(find.text('Masse ancienne'), findsOneWidget);
      },
    );

    testWidgets('aucune puce "Maîtrisée"/"Arme magique"', (tester) async {
      await _pumpCard(tester, const [_longbow]);

      expect(find.text('Maîtrisée'), findsNothing);
      expect(find.text('Arme magique'), findsNothing);
    });

    testWidgets(
      'libellé sémantique inclut toujours attaque, dégâts, propriétés et '
      'portée (accessibilité conservée même si retirés visuellement)',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpCard(
          tester,
          const [_longbow],
          abilityScores: const {'dex': 16},
          weaponProficiencyNames: const ['martiales'],
        );

        expect(
          find.bySemanticsLabel(
            'Arme équipée : Arc long, Attaque : +5, 1d8+3 perforant, '
            'lourde, munitions, Portée : 150 m (max 600 m)',
          ),
          findsOneWidget,
        );
        handle.dispose();
      },
    );

    testWidgets('libellé sémantique sans dégâts/portée : nom seul', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const bareItem = CharacterInventoryItem(
        id: 'inv-3',
        itemId: 12,
        name: 'Objet contondant maison',
        category: 'arme',
        quantity: 1,
        equipped: true,
      );
      await _pumpCard(tester, const [bareItem]);

      expect(
        find.bySemanticsLabel('Arme équipée : Objet contondant maison'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets(
      'tap sur une arme ouvre le panneau "Infos" en lecture seule (propriétés '
      'et portée y redeviennent visibles, aucun bouton d\'action)',
      (tester) async {
        await _pumpCard(
          tester,
          const [_longbow],
          abilityScores: const {'dex': 16},
          weaponProficiencyNames: const ['martiales'],
        );

        await tester.tap(find.text('Arc long'));
        await tester.pumpAndSettle();

        expect(find.text('ARC LONG'), findsOneWidget);
        // "Attaque"/"+5" apparaissent deux fois : une fois sur la carte
        // (toujours dans l'arbre sous le panneau, même recette que
        // "1d8+3 perforant" ci-dessous), une fois dans le panneau "Infos".
        expect(find.text('Attaque'), findsNWidgets(2));
        expect(find.text('+5'), findsNWidgets(2));
        expect(find.text('Dégâts'), findsOneWidget);
        // Le texte "1d8+3 perforant" apparaît deux fois : une fois sur la
        // carte (toujours dans l'arbre sous le panneau), une fois dans le
        // panneau "Infos" lui-même.
        expect(find.text('1d8+3 perforant'), findsNWidgets(2));
        expect(find.text('Propriétés'), findsOneWidget);
        expect(find.text('lourde, munitions'), findsOneWidget);
        expect(find.text('Portée'), findsOneWidget);
        // Aucune action possible depuis cette vue en lecture seule (ni
        // bouton en pied, ni lien d'harmonisation).
        expect(find.text('Harmoniser cet objet'), findsNothing);
      },
    );
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('état vide en anglais', (tester) async {
      await _pumpCard(tester, const [], locale: const Locale('en'));

      expect(find.text('EQUIPPED WEAPONS'), findsOneWidget);
      expect(find.text('No weapon equipped'), findsOneWidget);
      expect(
        find.text(
          'Equip a weapon from the Inventory tab for it to appear here.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('titres de set, "Attaque" et message vide de set en anglais', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        const [_longbow],
        abilityScores: const {'dex': 16},
        weaponProficiencyNames: const ['martiales'],
        locale: const Locale('en'),
      );

      expect(find.text('PRIMARY SET'), findsOneWidget);
      expect(find.text('SECONDARY SET'), findsOneWidget);
      expect(find.text('No weapon in this set.'), findsOneWidget);
      expect(find.text('Attack'), findsOneWidget);
    });
  });

  group('lien "Voir le sac ›" (ticket Project #7 #340, additif)', () {
    testWidgets('onTapViewBag null (comportement historique) : aucun lien', (
      tester,
    ) async {
      await _pumpCard(tester, const [_longbow]);

      expect(find.text('Voir le sac ›'), findsNothing);
    });

    testWidgets('onTapViewBag renseigné : affiche le lien et l\'appelle au '
        'tap', (tester) async {
      var taps = 0;
      await _pumpCard(tester, const [_longbow], onTapViewBag: () => taps++);

      await tester.tap(find.text('Voir le sac ›'));

      expect(taps, 1);
    });

    testWidgets(
      'couleur textMuted (#8A5A34, ticket Project #7 #348 point 7 — contre '
      'accentTeal avant ce correctif)',
      (tester) async {
        await _pumpCard(tester, const [_longbow], onTapViewBag: () {});

        final style = tester.widget<Text>(find.text('Voir le sac ›')).style;
        expect(style?.color, AppColors.textMuted);
      },
    );
  });

  testWidgets(
    'aucune ombre portée sur la carte (ticket Project #7 #348, point 6 — '
    'contre `shadow.element-pop` avant ce correctif)',
    (tester) async {
      await _pumpCard(tester, const [_longbow]);

      final decoration =
          tester
                  .widget<Container>(
                    find
                        .ancestor(
                          of: find.text('ARMES ÉQUIPÉES'),
                          matching: find.byType(Container),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;
      expect(decoration.boxShadow, isNull);
    },
  );
}
