// Tests de widget de la carte « ARMES ÉQUIPÉES » de l'onglet « Personnage »
// — voir `character_detail_screen_test.dart`/`shared_character_view_screen_test.dart`
// pour son intégration, et `widgets/equipped_weapons_layout_test.dart` pour ses
// cotes et le bouclier.

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/dice_type_badge.dart';
import 'package:personnages/core/widgets/sheet_badge.dart';
import 'package:personnages/core/widgets/sheet_card.dart';
import 'package:personnages/core/widgets/sheet_list_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/weapon_attack_profile.dart';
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
  VoidCallback? onTapEquipment,
  WeaponSlot activeSlot = WeaponSlot.principal,
  ValueChanged<WeaponSlot>? onSetActiveSlot,
  Map<String, String> infusedItemNames = const {},
  WeaponAttackProfile attackProfile = WeaponAttackProfile.none,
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
          activeSlot: activeSlot,
          onSetActiveSlot: onSetActiveSlot,
          onTapEquipment: onTapEquipment,
          infusedItemNames: infusedItemNames,
          attackProfile: attackProfile,
        ),
      ),
    ),
  ),
);

void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

/// Carte à une échelle de police/largeur réduite données (polices réelles
/// chargées, voir `setUpAll` — même gabarit que
/// `custom_weapon_equipment_test.dart`) : [onSetActiveSlot] est ICI toujours
/// fourni (non nul) pour que le lien "Prendre en main" — le plus large des 3
/// éléments titre/badge/lien — soit réellement rendu, ce que
/// `custom_weapon_equipment_test.dart` ne couvre jamais (son `_pumpCard` ne
/// passe jamais ce callback).
Future<void> _pumpCardAtScale(
  WidgetTester tester, {
  required double scale,
  required Size size,
}) async {
  _setViewSize(tester, size);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: CharacterEquippedWeaponsCard(
            weapons: const [_longbow],
            abilityScores: const {'dex': 16},
            proficiencyBonus: 2,
            weaponProficiencyNames: const ['martiales'],
            activeSlot: WeaponSlot.principal,
            onSetActiveSlot: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await _loadFont('WorkSans', 'assets/fonts/WorkSans-VariableFont_wght.ttf');
    await _loadFont('PressStart2P', 'assets/fonts/PressStart2P-Regular.ttf');
  });

  group('CharacterEquippedWeaponsCard', () {
    testWidgets('liste vide : état vide, pas de titre d\'arme', (tester) async {
      await _pumpCard(tester, const []);

      expect(find.text('ARMES ÉQUIPÉES'), findsOneWidget);
      expect(find.text('Aucune arme équipée'), findsOneWidget);
      expect(
        find.text(
          "Équipez une arme depuis l'onglet Sac pour qu'elle apparaisse ici.",
        ),
        findsOneWidget,
      );
      // Pas de libellé de set.
      expect(find.byType(SheetCardGroupLabel), findsNothing);
    });

    testWidgets(
      'une arme (set principal) : nom, portée et type en sous-titre, attaque '
      'et dégâts avec modificateur en pastilles (sans propriétés visibles), '
      'set secondaire affiche "Aucune arme dans ce set."',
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
        expect(find.widgetWithText(SheetBadge, '+5'), findsOneWidget);
        expect(find.widgetWithText(SheetBadge, '1d8+3'), findsOneWidget);
        expect(find.text('Distance 150 / 600 m · perforant'), findsOneWidget);
        // Absorbés par les pastilles (ticket #416).
        expect(find.text('Attaque'), findsNothing);
        expect(find.byType(DiceTypeBadge), findsNothing);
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
        expect(find.widgetWithText(SheetBadge, '1d4'), findsOneWidget);
        expect(find.text('Corps à corps · perforant'), findsOneWidget);
        expect(find.text('légère, finesse'), findsNothing);
        expect(find.textContaining('Portée'), findsNothing);
      },
    );

    testWidgets(
      'deux armes du même set (principal) : un filet sous chacune, aucun '
      'séparateur entre les sets, set secondaire vide',
      (tester) async {
        await _pumpCard(tester, const [_longbow, _dagger]);

        expect(find.text('Arc long'), findsOneWidget);
        expect(find.text('Dague'), findsOneWidget);
        expect(
          tester
              .widgetList<SheetListRow>(find.byType(SheetListRow))
              .map((row) => row.showDivider),
          [true, true],
        );
        expect(find.byType(Divider), findsNothing);
        expect(find.text('Aucune arme dans ce set.'), findsOneWidget);
      },
    );

    testWidgets(
      'deux armes du set secondaire : filet entre les deux, pas après la '
      'dernière',
      (tester) async {
        await _pumpCard(tester, [
          for (final weapon in const [_longbow, _dagger])
            CharacterInventoryItem(
              id: weapon.id,
              itemId: weapon.itemId,
              name: weapon.name,
              category: weapon.category,
              quantity: 1,
              equipped: true,
              weaponSlot: WeaponSlot.secondary,
              weaponProperties: weapon.weaponProperties,
            ),
        ]);

        expect(
          tester
              .widgetList<SheetListRow>(find.byType(SheetListRow))
              .map((row) => row.showDivider),
          [true, false],
        );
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
      "libellé sémantique (bouton « Jet d'attaque », ticket #378) inclut "
      'toujours attaque, dégâts, propriétés et portée (accessibilité '
      'conservée même si retirés visuellement)',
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
            "Jet d'attaque : Arc long, +5, 1d8+3 perforant, "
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
      'tuile (ex-bouton ⓘ, ticket #378) : ouvre le panneau "Infos" en lecture '
      'seule (propriétés et portée y redeviennent visibles, aucun bouton '
      'd\'action)',
      (tester) async {
        await _pumpCard(
          tester,
          const [_longbow],
          abilityScores: const {'dex': 16},
          weaponProficiencyNames: const ['martiales'],
        );

        await tester.tap(find.byTooltip('Détails : Arc long'));
        await tester.pumpAndSettle();

        expect(find.text('ARC LONG'), findsOneWidget);
        expect(find.text('Attaque'), findsOneWidget);
        // "+5" apparaît deux fois : la pastille de la carte (toujours dans
        // l'arbre sous le panneau) et le panneau "Infos".
        expect(find.text('+5'), findsNWidgets(2));
        expect(find.text('Dégâts'), findsOneWidget);
        expect(find.text('1d8+3 perforant'), findsOneWidget);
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
        find.text('Equip a weapon from the Bag tab for it to appear here.'),
        findsOneWidget,
      );
    });

    testWidgets('titres de set, sous-titre et message vide de set en anglais', (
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
      expect(find.text('Ranged 150 / 600 m · perforant'), findsOneWidget);
    });
  });

  group('lien "Équipement ›" (ticket Project #7 #416, ex-"Voir le sac ›")', () {
    testWidgets('onTapEquipment null : aucun lien', (tester) async {
      await _pumpCard(tester, const [_longbow]);

      expect(find.byType(SheetCardLink), findsNothing);
    });

    testWidgets('onTapEquipment renseigné : affiche le lien et l\'appelle au '
        'tap', (tester) async {
      var taps = 0;
      await _pumpCard(tester, const [_longbow], onTapEquipment: () => taps++);

      expect(find.text('Voir le sac ›'), findsNothing);
      await tester.tap(find.text('Équipement ›'));

      expect(taps, 1);
    });

    testWidgets(
      'couleur textMuted (#8A5A34, ticket Project #7 #348 point 7 — contre '
      'accentTeal avant ce correctif)',
      (tester) async {
        await _pumpCard(tester, const [_longbow], onTapEquipment: () {});

        final style = tester.widget<Text>(find.text('Équipement ›')).style;
        expect(style?.color, AppColors.textMuted);
      },
    );
  });

  group('set d\'armes actif (ticket Project #7 #369)', () {
    testWidgets('set principal actif par défaut : badge "EN MAIN" sur le set '
        'principal, lien "Prendre en main" sur le set secondaire', (
      tester,
    ) async {
      await _pumpCard(tester, const [_longbow], onSetActiveSlot: (_) {});

      expect(find.text('EN MAIN'), findsOneWidget);
      expect(find.text('Prendre en main'), findsOneWidget);
    });

    testWidgets('set secondaire actif : badge et lien basculent de set', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        const [_longbow],
        activeSlot: WeaponSlot.secondary,
        onSetActiveSlot: (_) {},
      );

      expect(find.text('EN MAIN'), findsOneWidget);
      expect(find.text('Prendre en main'), findsOneWidget);
      // Le badge "EN MAIN" doit se trouver au-dessus du titre "SET
      // SECONDAIRE", pas "SET PRINCIPAL" : vérifié via l'ordre des
      // `Row` parents plutôt qu'un simple `findsOneWidget` (déjà
      // vérifié ci-dessus), en comparant les positions verticales.
      // Milieux comparés : pastille et titre, centrés sur la même rangée,
      // n'ont pas la même hauteur.
      final secondaryTitleY = tester.getCenter(find.text('SET SECONDAIRE')).dy;
      final badgeY = tester.getCenter(find.text('EN MAIN')).dy;
      final linkY = tester.getCenter(find.text('Prendre en main')).dy;
      expect(badgeY, closeTo(secondaryTitleY, 1));
      expect(linkY, isNot(closeTo(secondaryTitleY, 1)));
    });

    testWidgets(
      'tap sur "Prendre en main" appelle onSetActiveSlot avec le slot '
      'INACTIF',
      (tester) async {
        WeaponSlot? tapped;
        await _pumpCard(tester, const [
          _longbow,
        ], onSetActiveSlot: (slot) => tapped = slot);

        await tester.tap(find.text('Prendre en main'));

        expect(tapped, WeaponSlot.secondary);
      },
    );

    testWidgets(
      'tap en haut de "Prendre en main", juste sous le lien "Équipement ›" '
      'de l\'en-tête (zone de tap de 44) : prend en main, n\'ouvre pas '
      'l\'équipement (ticket #416)',
      (tester) async {
        WeaponSlot? tapped;
        var linkTaps = 0;
        // Largeur d'une carte sur un écran de 320 dp (marges de 22 de
        // l'onglet) : le lien « Prendre en main » passe sous le lien
        // d'en-tête. Set secondaire actif : il est sur la 1re rangée de la
        // carte.
        _setViewSize(tester, const Size(320 - 44, 800));
        await _pumpCard(
          tester,
          const [_longbow],
          activeSlot: WeaponSlot.secondary,
          onSetActiveSlot: (slot) => tapped = slot,
          onTapEquipment: () => linkTaps++,
        );

        final headerLink = tester.getRect(find.byType(SheetCardLink));
        final takeInHand = tester.getRect(
          find
              .ancestor(
                of: find.text('Prendre en main'),
                matching: find.byType(InkWell),
              )
              .first,
        );
        // Partie commune aux deux zones, 1 dp sous le haut de « Prendre en
        // main » : vide, le test ne prouverait rien.
        final shared = Rect.fromCenter(
          center: headerLink.center,
          width: math.max(44, headerLink.width),
          height: math.max(44, headerLink.height),
        ).intersect(takeInHand);
        expect(shared.width, greaterThan(2));
        expect(shared.height, greaterThan(2));
        final point = Offset(shared.center.dx, shared.top + 1);
        await tester.tapAt(point);
        expect(tapped, WeaponSlot.principal);
        expect(linkTaps, 0);

        // Au-dessus du lien d'en-tête : rien d'autre n'est dessiné, le lien.
        await tester.tapAt(headerLink.topCenter - const Offset(0, 6));
        expect(linkTaps, 1);
      },
    );

    testWidgets(
      'onSetActiveSlot null (vue partagée/MJ) : le lien "Prendre en main" '
      'est masqué, le badge "EN MAIN" reste affiché (pure information)',
      (tester) async {
        await _pumpCard(tester, const [_longbow]);

        expect(find.text('EN MAIN'), findsOneWidget);
        expect(find.text('Prendre en main'), findsNothing);
      },
    );

    for (final scale in [2.0, 3.0]) {
      testWidgets(
        'x$scale sur 320 dp, lien "Prendre en main" RENDU (onSetActiveSlot '
        'non nul) : aucun débordement, titre/badge/lien ne se chevauchent '
        'jamais',
        (tester) async {
          await _pumpCardAtScale(
            tester,
            scale: scale,
            size: const Size(320, 2400),
          );

          // Pas de `RenderFlex overflowed` (ticket #369, relecture
          // `qa-testeur`).
          expect(tester.takeException(), isNull);

          // Les 4 éléments sont bien tous rendus : titre + badge "EN MAIN"
          // de la ligne "SET PRINCIPAL" (actif), titre + lien "Prendre en
          // main" de la ligne "SET SECONDAIRE" (inactif)...
          final principalTitleRect = tester.getRect(find.text('SET PRINCIPAL'));
          final badgeRect = tester.getRect(find.text('EN MAIN'));
          final secondaryTitleRect = tester.getRect(
            find.text('SET SECONDAIRE'),
          );
          final linkRect = tester.getRect(find.text('Prendre en main'));

          // ... et le badge/lien passe SOUS le titre du set, sans jamais le
          // chevaucher (mode empilé de `SheetCardGroupLabel`, ticket #416).
          expect(badgeRect.top, greaterThan(principalTitleRect.bottom));
          expect(linkRect.top, greaterThan(secondaryTitleRect.bottom));
          // Les deux lignes (set principal/secondaire) elles-mêmes ne se
          // chevauchent jamais non plus (ordre vertical attendu de la
          // carte).
          expect(principalTitleRect.overlaps(secondaryTitleRect), isFalse);
        },
      );
    }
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

  group('infusion active (Artificier, ticket Project #7 #375, lève D93)', () {
    testWidgets(
      'arme équipée dont l\'id est dans infusedItemNames : mini-badge '
      '"Infusion" au titre, nom dans le libellé lu et dans le détail',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpCard(
          tester,
          [_longbow],
          infusedItemNames: const {'inv-1': 'Arme perçante'},
        );

        final badge = tester.widget<SheetBadge>(
          find.widgetWithText(SheetBadge, 'Infusion'),
        );
        expect(badge.variant, SheetBadgeVariant.violet);
        expect(
          find.bySemanticsLabel(RegExp('Infusion : Arme perçante')),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Détails : Arc long'));
        await tester.pumpAndSettle();
        expect(find.text('Arme perçante'), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('infusedItemNames vide (défaut) : aucun badge "Infusion", ni '
        'ligne dans le détail', (tester) async {
      await _pumpCard(tester, [_longbow]);

      expect(find.textContaining('Infusion'), findsNothing);
      await tester.tap(find.byTooltip('Détails : Arc long'));
      await tester.pumpAndSettle();
      expect(find.text('ARC LONG'), findsOneWidget);
      expect(find.textContaining('Infusion'), findsNothing);
    });

    testWidgets('infusedItemNames ne cible pas cette arme : aucun badge '
        '"Infusion"', (tester) async {
      await _pumpCard(
        tester,
        [_longbow],
        infusedItemNames: const {'inv-999': 'Arme perçante'},
      );

      expect(find.textContaining('Infusion'), findsNothing);
    });
  });

  group('profil d\'attaque (ticket #378 : E3/E4/E5)', () {
    String attackValue(WidgetTester tester, String weaponName) {
      final badges = tester
          .widgetList<SheetBadge>(
            find.descendant(
              of: find.widgetWithText(SheetListRow, weaponName),
              matching: find.byType(SheetBadge),
            ),
          )
          .where((badge) => badge.variant == SheetBadgeVariant.strong);
      return badges.single.label;
    }

    testWidgets('Archerie : Arc long +7 (DEX16 PB+2), dégâts sans Archerie', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        const [_longbow],
        abilityScores: const {'dex': 16},
        weaponProficiencyNames: const ['martiales'],
        attackProfile: const WeaponAttackProfile(fightingStyles: {'Archerie'}),
      );
      expect(attackValue(tester, 'Arc long'), '+7');
      expect(find.text('1d8+3'), findsOneWidget);
    });

    testWidgets('infusion Arme améliorée : +1 à l\'attaque et aux dégâts', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        const [_dagger],
        abilityScores: const {'dex': 16},
        weaponProficiencyNames: const ['courantes'],
        infusedItemNames: const {'inv-2': 'Arme améliorée'},
        attackProfile: const WeaponAttackProfile(
          infusedItemNames: {'inv-2': 'Arme améliorée'},
        ),
      );
      expect(attackValue(tester, 'Dague'), '+6');
      expect(find.text('1d4+4'), findsOneWidget);
    });

    testWidgets('Filet : bonus d\'attaque en Dextérité affiché, aucun dégât', (
      tester,
    ) async {
      const net = CharacterInventoryItem(
        id: 'inv-net',
        itemId: 12,
        name: 'Filet',
        category: 'arme',
        quantity: 1,
        equipped: true,
        weaponSlot: WeaponSlot.principal,
        weaponProperties: CharacterInventoryWeaponProperties(
          damageDice: null,
          damageType: null,
          properties: ['spéciale', 'lancer'],
          rangeNormal: 4.5,
          rangeMax: 13.5,
        ),
      );
      await _pumpCard(
        tester,
        const [net],
        abilityScores: const {'str': 18, 'dex': 14},
        weaponProficiencyNames: const ['martiales'],
      );
      expect(attackValue(tester, 'Filet'), '+4');
      // Ni pastille de dégâts, ni type, ni « · » final.
      expect(
        find.descendant(
          of: find.byType(SheetListRow),
          matching: find.byType(SheetBadge),
        ),
        findsOneWidget,
      );
      expect(find.text('Distance 4,5 / 13,5 m'), findsOneWidget);
    });
  });
}
