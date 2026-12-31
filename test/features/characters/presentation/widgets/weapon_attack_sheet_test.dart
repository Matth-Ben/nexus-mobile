// Tests de widget de la feuille de jet d'attaque d'arme (ticket Project #7
// #378, Fiche V3, passe 2) : ouverture depuis la carte « Armes équipées »,
// bonus et détail, avantage/désavantage (dé injecté), critique, échec
// automatique, bascules, Filet, Sarbacane, rappels de désavantage, feuille de
// dégâts empilée, lecture seule, anglais et débordements. Cas chiffrés T1-T22
// de la spec regles-dnd du 23/12/2026.

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/checkable_option_tile.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/dice_roller.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';
import 'package:personnages/features/characters/domain/weapon_attack_profile.dart';
import 'package:personnages/features/characters/domain/weapon_attack_situation.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/widgets/character_equipped_weapons_card.dart';
import 'package:personnages/features/characters/presentation/widgets/damage_roll_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/d20_roll_widgets.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_header_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_flight_layer.dart';
import 'package:personnages/features/characters/presentation/widgets/weapon_attack_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

/// Random figé : `nextInt(n)` renvoie `valeur - 1`, donc chaque tirage vaut la
/// valeur donnée. Lève une `RangeError` si un tirage de trop est effectué
/// (ce qui détecte un relancement non voulu).
class _Seq implements Random {
  _Seq(this._values);

  final List<int> _values;
  int drawn = 0;

  @override
  int nextInt(int max) => _values[drawn++] - 1;

  @override
  bool nextBool() => true;

  @override
  double nextDouble() => 0;
}

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

CharacterInventoryItem _weapon(
  String name, {
  required String? dice,
  required List<String> properties,
  String type = 'perforant',
  String id = 'inv-1',
}) => CharacterInventoryItem(
  id: id,
  itemId: 1,
  name: name,
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: dice,
    damageType: type,
    properties: properties,
  ),
);

final _longsword = _weapon(
  'Épée longue',
  dice: '1d8',
  type: 'tranchant',
  properties: const ['polyvalente(1d10)'],
);
final _dagger = _weapon(
  'Dague',
  dice: '1d4',
  properties: const ['finesse', 'légère', 'lancer'],
);
final _greatsword = _weapon(
  'Épée à deux mains',
  dice: '2d6',
  type: 'tranchant',
  properties: const ['lourde', 'à deux mains'],
);
final _net = _weapon(
  'Filet',
  dice: null,
  properties: const ['spéciale', 'lancer'],
);
final _blowgun = _weapon(
  'Sarbacane',
  dice: '1',
  properties: const ['munitions', 'chargement'],
);

const _fighterTokens = ['courantes', 'martiales'];
const _rogueTokens = [
  'courantes',
  'arbalètes de poing',
  'épées longues',
  'rapières',
  'épées courtes',
];

/// T1 : Guerrier niv5 PB+3 FOR16 DEX14.
const _fighterScores = {'str': 16, 'dex': 14};

/// T2-T5 : Roublard niv1 PB+2 FOR8 DEX16.
const _rogueScores = {'str': 8, 'dex': 16};

WeaponAttackStats _stats(
  CharacterInventoryItem item, {
  Map<String, int> scores = _fighterScores,
  List<String> tokens = _fighterTokens,
  int pb = 3,
  WeaponAttackProfile profile = WeaponAttackProfile.none,
}) => WeaponAttackCalculator.statsFor(
  item: item,
  abilityScores: scores,
  proficiencyTokens: tokens,
  proficiencyBonus: pb,
  profile: profile,
)!;

void _setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app({
  required Widget home,
  Locale locale = const Locale('fr'),
  double textScale = 1,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: Scaffold(body: home),
);

/// Feuille de dégâts empilée, avec ses propres dés injectés.
class _DamageSpy {
  _DamageSpy(this.random);

  final Random random;
  final List<String> titles = [];
  final List<DamageRollSpec> specs = [];

  Future<void> open(BuildContext context, String title, DamageRollSpec spec) {
    titles.add(title);
    specs.add(spec);
    return showDamageRollSheet(
      context,
      label: title,
      rolls: [spec],
      floorTotalAtZero: true,
      random: random,
      announcer: (_, _) {},
    );
  }
}

/// Ouvre la feuille directement (dé injecté). Vue haute par défaut : tout
/// le contenu tient sans défilement (62 % de 1 600 dp).
Future<void> _openSheet(
  WidgetTester tester, {
  required Random random,
  required String name,
  required WeaponAttackStats stats,
  WeaponAttackSituation situation = WeaponAttackSituation.none,
  Locale locale = const Locale('fr'),
  List<String>? announcements,
  _DamageSpy? damage,
  Size size = const Size(420, 1600),
  double textScale = 1,
}) async {
  _setViewSize(tester, size);
  await tester.pumpWidget(
    _app(
      locale: locale,
      textScale: textScale,
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => showWeaponAttackSheet(
            context,
            weaponName: name,
            stats: stats,
            situation: situation,
            random: random,
            announcer: (_, text) => announcements?.add(text),
            openDamageSheet: damage?.open ?? (context, title, spec) async {},
          ),
          child: const Text('Ouvrir'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Ouvrir'));
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _reroll(WidgetTester tester) async {
  final button = find.byKey(const Key('weaponAttackRerollButton'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// Le total ([result]) est entièrement dans la zone défilante visible ; le
/// bas de la région du résultat aussi quand elle n'est pas plus haute que la
/// zone.
void _expectResultRevealed(WidgetTester tester, Finder result) {
  final scrollView = find
      .ancestor(of: result, matching: find.byType(SingleChildScrollView))
      .first;
  final viewport = tester.getRect(scrollView);
  final rect = tester.getRect(result);
  expect(rect.top, greaterThanOrEqualTo(viewport.top - 0.5));
  expect(rect.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));
  final region = tester.getRect(find.byType(DiceResultLiveRegion));
  if (region.height <= viewport.height) {
    expect(region.bottom, lessThanOrEqualTo(viewport.bottom + 0.5));
  }
}

double _scrollOffset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SingleChildScrollView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position
    .pixels;

String _formula(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('weaponAttackDamageFormula')))
    .data!;

bool _checked(WidgetTester tester, Key key) =>
    tester.widget<CheckableOptionTile>(find.byKey(key)).checked;

const _criticalToggle = Key('weaponAttackCriticalToggle');
const _damageButton = Key('weaponAttackDamageButton');

void main() {
  setUpAll(() async {
    await _loadFont('WorkSans', 'assets/fonts/WorkSans-VariableFont_wght.ttf');
    await _loadFont('PressStart2P', 'assets/fonts/PressStart2P-Regular.ttf');
  });

  group('point d\'entrée (carte « Armes équipées »)', () {
    Future<void> pumpCard(
      WidgetTester tester, {
      ValueChanged<WeaponSlot>? onSetActiveSlot,
    }) async {
      _setViewSize(tester, const Size(420, 1600));
      await tester.pumpWidget(
        _app(
          home: SingleChildScrollView(
            child: CharacterEquippedWeaponsCard(
              weapons: [_longsword],
              abilityScores: _fighterScores,
              proficiencyBonus: 3,
              weaponProficiencyNames: _fighterTokens,
              activeSlot: WeaponSlot.principal,
              onSetActiveSlot: onSetActiveSlot,
            ),
          ),
        ),
      );
    }

    testWidgets('tap sur la ligne : feuille d\'attaque (T1 « +6 », « Force '
        '+3 · maîtrise +3 »)', (tester) async {
      await pumpCard(tester, onSetActiveSlot: (_) {});
      await tester.tap(find.text('Épée longue'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(DiceSheetHeaderBar),
          matching: find.text('ÉPÉE LONGUE'),
        ),
        findsOneWidget,
      );
      expect(find.text("Bonus d'attaque"), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('weaponAttackBonusValue')))
            .data,
        '+6',
      );
      expect(find.text('Force +3 · maîtrise +3'), findsOneWidget);
    });

    testWidgets('la tuile (ex-bouton ⓘ) ouvre le panneau d\'infos, jamais la '
        'feuille d\'attaque', (tester) async {
      await pumpCard(tester, onSetActiveSlot: (_) {});
      await tester.tap(find.byTooltip('Détails : Épée longue'));
      await tester.pumpAndSettle();

      expect(find.text('Propriétés'), findsOneWidget);
      expect(find.text("Bonus d'attaque"), findsNothing);
      expect(find.byType(DiceFlightLayer), findsNothing);
    });

    testWidgets('lecture seule (vue partagée : aucun callback d\'écriture) : '
        'la feuille reste accessible', (tester) async {
      await pumpCard(tester);
      await tester.tap(find.text('Épée longue'));
      await tester.pumpAndSettle();

      expect(find.text("Bonus d'attaque"), findsOneWidget);
      expect(find.byKey(const Key('weaponAttackRerollButton')), findsOneWidget);
    });

    testWidgets('sémantique : ligne-bouton « Jet d\'attaque » et tuile en '
        'nœud distinct', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester, onSetActiveSlot: (_) {});

      final row = tester.getSemantics(
        find.bySemanticsLabel(RegExp(r"^Jet d'attaque : Épée longue, \+6, ")),
      );
      expect(row.flagsCollection.isButton, isTrue);
      final info = tester.getSemantics(find.byTooltip('Détails : Épée longue'));
      expect(info.tooltip, 'Détails : Épée longue');
      expect(info.flagsCollection.isButton, isTrue);
      expect(info.id, isNot(row.id));
      handle.dispose();
    });

    testWidgets('arme sans données : la ligne ouvre le panneau d\'infos, tuile '
        'sans action propre', (tester) async {
      _setViewSize(tester, const Size(420, 1600));
      await tester.pumpWidget(
        _app(
          home: const SingleChildScrollView(
            child: CharacterEquippedWeaponsCard(
              weapons: [
                CharacterInventoryItem(
                  id: 'x',
                  itemId: 2,
                  name: 'Objet bizarre',
                  category: 'arme',
                  quantity: 1,
                  equipped: true,
                ),
              ],
              abilityScores: {},
              proficiencyBonus: 2,
              weaponProficiencyNames: [],
              activeSlot: WeaponSlot.principal,
            ),
          ),
        ),
      );
      expect(find.byTooltip(RegExp('^Détails')), findsNothing);
      await tester.tap(find.text('Objet bizarre'));
      await tester.pumpAndSettle();
      expect(find.text('OBJET BIZARRE'), findsOneWidget);
      expect(find.text("Bonus d'attaque"), findsNothing);
    });
  });

  testWidgets('infobulle de la tuile nommée en anglais : « Details: {arme} »', (
    tester,
  ) async {
    _setViewSize(tester, const Size(420, 1600));
    await tester.pumpWidget(
      _app(
        locale: const Locale('en'),
        home: SingleChildScrollView(
          child: CharacterEquippedWeaponsCard(
            weapons: [
              _longsword,
              _weapon(
                'Dague',
                dice: '1d4',
                properties: const ['finesse', 'légère'],
                id: 'inv-2',
              ),
            ],
            abilityScores: _fighterScores,
            proficiencyBonus: 3,
            weaponProficiencyNames: _fighterTokens,
            activeSlot: WeaponSlot.principal,
          ),
        ),
      ),
    );
    // Un libellé distinct par arme (plus de « Détails de l'arme » répété).
    expect(find.byTooltip('Details: Épée longue'), findsOneWidget);
    expect(find.byTooltip('Details: Dague'), findsOneWidget);
  });

  group('jet du d20', () {
    testWidgets('ouverture en Normal : un seul d20, total, « à comparer à la '
        'CA », annonce', (tester) async {
      final random = _Seq([14]);
      final announcements = <String>[];
      await _openSheet(
        tester,
        random: random,
        name: 'Épée longue',
        stats: _stats(_longsword),
        announcements: announcements,
      );

      expect(random.drawn, 1);
      expect(find.text('d20 (14) +6 = 20'), findsOneWidget);
      expect(find.text('Jet en mode Normal'), findsOneWidget);
      expect(find.text('À comparer à la CA de la cible'), findsOneWidget);
      expect(find.text('COUP CRITIQUE'), findsNothing);
      expect(
        announcements.single,
        'Attaque : d20 14, plus 6, total 20, à comparer à la CA de la cible',
      );
    });

    testWidgets('changer de mode ne relance pas ; « Relancer » applique le '
        'mode', (tester) async {
      final random = _Seq([14, 9, 4]);
      await _openSheet(
        tester,
        random: random,
        name: 'Épée longue',
        stats: _stats(_longsword),
      );

      await _tapText(tester, 'AVANTAGE');
      expect(random.drawn, 1, reason: 'changer de mode ne relance jamais');
      expect(find.text('d20 (14) +6 = 20'), findsOneWidget);

      await _reroll(tester);
      expect(random.drawn, 3);
      expect(find.text('Jet en mode Avantage'), findsOneWidget);
    });

    testWidgets('T16 avantage 20 et 3 : coup critique sur le dé gardé, '
        'Critique cochée d\'office, dés doublés (T1 critique 2d8 + 3)', (
      tester,
    ) async {
      final announcements = <String>[];
      await _openSheet(
        tester,
        random: _Seq([7, 20, 3]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        announcements: announcements,
      );
      await _tapText(tester, 'AVANTAGE');
      await _reroll(tester);

      expect(find.text('COUP CRITIQUE'), findsOneWidget);
      expect(
        find.text('Touche automatiquement, quelle que soit la CA.'),
        findsOneWidget,
      );
      expect(find.text('À comparer à la CA de la cible'), findsNothing);
      expect(_checked(tester, _criticalToggle), isTrue);
      expect(find.text('Activé par le 20 naturel'), findsOneWidget);
      expect(_formula(tester), '2d8 + 3 tranchant (dés doublés)');
      expect(find.text('DÉGÂTS CRITIQUES'), findsOneWidget);
      expect(
        find.textContaining('Au critique, leurs dés sont aussi doublés.'),
        findsOneWidget,
      );
      expect(
        announcements.last,
        contains(
          'coup critique, touche '
          'automatiquement',
        ),
      );
      expect(announcements.last, contains('Avantage, dés 20 et 3, 3 écarté'));
    });

    testWidgets('T17 désavantage 20 et 3 : pas de critique (dé gardé 3)', (
      tester,
    ) async {
      await _openSheet(
        tester,
        random: _Seq([7, 20, 3]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      await _tapText(tester, 'DÉSAVANTAGE');
      await _reroll(tester);

      expect(find.text('COUP CRITIQUE'), findsNothing);
      expect(find.text('À comparer à la CA de la cible'), findsOneWidget);
      expect(_checked(tester, _criticalToggle), isFalse);
      expect(_formula(tester), '1d8 + 3 tranchant');
    });

    testWidgets('T18 désavantage 1 et 15 : échec automatique, ni bloc ni '
        'bouton de dégâts', (tester) async {
      final announcements = <String>[];
      await _openSheet(
        tester,
        random: _Seq([7, 1, 15]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        announcements: announcements,
      );
      await _tapText(tester, 'DÉSAVANTAGE');
      await _reroll(tester);

      expect(find.text('ÉCHEC AUTOMATIQUE'), findsOneWidget);
      expect(
        find.text("L'attaque rate, quelle que soit la CA."),
        findsOneWidget,
      );
      expect(find.text('Dégâts'), findsNothing);
      expect(find.byKey(_damageButton), findsNothing);
      expect(find.byKey(const Key('weaponAttackRerollButton')), findsOneWidget);
      expect(announcements.last, endsWith('échec automatique'));
    });

    testWidgets('T19 avantage 1 et 15 : résultat normal (dé gardé 15)', (
      tester,
    ) async {
      await _openSheet(
        tester,
        random: _Seq([7, 1, 15]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      await _tapText(tester, 'AVANTAGE');
      await _reroll(tester);

      expect(find.text('ÉCHEC AUTOMATIQUE'), findsNothing);
      expect(find.text('À comparer à la CA de la cible'), findsOneWidget);
      expect(find.byKey(_damageButton), findsOneWidget);
    });

    testWidgets('1 naturel en Normal : aucun bouton de dégâts', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([1]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      expect(find.text('ÉCHEC AUTOMATIQUE'), findsOneWidget);
      expect(find.byKey(_damageButton), findsNothing);
      expect(find.text('Dégâts'), findsNothing);
    });
  });

  group('bascule Critique', () {
    testWidgets('manuelle hors 20 naturel, remise à l\'état automatique à la '
        'relance', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14, 9]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      expect(_checked(tester, _criticalToggle), isFalse);
      expect(
        find.text(
          'Pour un critique sur 19-20, une cible paralysée ou inconsciente '
          'à 1,5 m…',
        ),
        findsOneWidget,
      );

      await _tapText(tester, 'Critique : dés de dégâts doublés');
      expect(_checked(tester, _criticalToggle), isTrue);
      expect(_formula(tester), '2d8 + 3 tranchant (dés doublés)');
      expect(find.text('DÉGÂTS CRITIQUES'), findsOneWidget);

      await _reroll(tester);
      expect(_checked(tester, _criticalToggle), isFalse);
      expect(_formula(tester), '1d8 + 3 tranchant');
    });

    testWidgets('décochable sur un 20 naturel', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([20]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      expect(_checked(tester, _criticalToggle), isTrue);
      await _tapText(tester, 'Critique : dés de dégâts doublés');
      expect(_checked(tester, _criticalToggle), isFalse);
      expect(_formula(tester), '1d8 + 3 tranchant');
      // Le bandeau reste : le 20 naturel touche quand même.
      expect(find.text('COUP CRITIQUE'), findsOneWidget);
    });
  });

  group('bascules de dégâts', () {
    testWidgets('bascules inactives pendant le vol du dé ; appui pendant le '
        'vol puis 20 naturel : Critique cochée', (tester) async {
      _setViewSize(tester, const Size(420, 1600));
      await tester.pumpWidget(
        _app(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showWeaponAttackSheet(
                context,
                weaponName: 'Épée longue',
                stats: _stats(_longsword),
                random: _Seq([20]),
                announcer: (_, _) {},
              ),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      for (final key in const [
        _criticalToggle,
        Key('weaponAttackTwoHandedToggle'),
      ]) {
        final tile = tester.widget<CheckableOptionTile>(find.byKey(key));
        expect(tile.enabled, isFalse, reason: '$key pendant le vol');
        expect(tile.onTap, isNull, reason: '$key pendant le vol');
      }
      // Appui pendant le vol (sur la bascule Critique) : sans effet sur elle.
      await tester.tap(find.byKey(_criticalToggle), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('COUP CRITIQUE'), findsOneWidget);
      expect(_checked(tester, _criticalToggle), isTrue);
      expect(
        tester.widget<CheckableOptionTile>(find.byKey(_criticalToggle)).enabled,
        isTrue,
      );
      expect(_formula(tester), '2d8 + 3 tranchant (dés doublés)');
    });

    testWidgets('main secondaire + bouclier : bascule désactivée, raison hors '
        'tuile, modificateur conservé', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([12]),
        name: 'Dague',
        stats: _stats(
          _dagger,
          scores: _rogueScores,
          tokens: _rogueTokens,
          pb: 2,
        ),
        situation: const WeaponAttackSituation(shieldEquipped: true),
      );
      final tile = tester.widget<CheckableOptionTile>(
        find.byKey(const Key('weaponAttackOffHandToggle')),
      );
      expect(tile.enabled, isFalse);
      expect(tile.checked, isFalse);
      expect(find.text('Impossible : un bouclier est équipé.'), findsOneWidget);
      await _tapText(tester, 'Attaque bonus (main secondaire)');
      expect(_formula(tester), '1d4 + 3 perforant');
    });

    testWidgets('polyvalente : À deux mains 1d10 + 3', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      expect(find.text('Dégâts 1d10 au lieu de 1d8'), findsOneWidget);
      expect(
        _checked(tester, const Key('weaponAttackTwoHandedToggle')),
        isFalse,
      );
      await _tapText(tester, 'À deux mains (corps à corps)');
      expect(_formula(tester), '1d10 + 3 tranchant');
      expect(find.byKey(const Key('weaponAttackOffHandToggle')), findsNothing);
    });

    testWidgets('polyvalente + bouclier : À deux mains désactivée, raison '
        'hors tuile', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        situation: const WeaponAttackSituation(shieldEquipped: true),
      );
      final tile = tester.widget<CheckableOptionTile>(
        find.byKey(const Key('weaponAttackTwoHandedToggle')),
      );
      expect(tile.enabled, isFalse);
      expect(find.text('Impossible : un bouclier est équipé.'), findsOneWidget);
      await _tapText(tester, 'À deux mains (corps à corps)');
      expect(_formula(tester), '1d8 + 3 tranchant');
    });

    testWidgets('T5 Dague en main secondaire (Roublard DEX16 PB+2) : +5, '
        'dégâts 1d4', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([12]),
        name: 'Dague',
        stats: _stats(
          _dagger,
          scores: _rogueScores,
          tokens: _rogueTokens,
          pb: 2,
        ),
      );
      expect(find.text('Dextérité +3 (finesse) · maîtrise +2'), findsOneWidget);
      expect(find.text('d20 (12) +5 = 17'), findsOneWidget);
      expect(_formula(tester), '1d4 + 3 perforant');
      expect(
        find.text('Sans modificateur de caractéristique positif'),
        findsOneWidget,
      );
      await _tapText(tester, 'Attaque bonus (main secondaire)');
      expect(_formula(tester), '1d4 perforant');
    });

    testWidgets('main secondaire avec Combat à deux armes : modificateur '
        'conservé', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([12]),
        name: 'Dague',
        stats: _stats(
          _dagger,
          scores: _rogueScores,
          tokens: _rogueTokens,
          pb: 2,
          profile: const WeaponAttackProfile(
            fightingStyles: {WeaponAttackProfile.twoWeaponFightingStyle},
          ),
        ),
      );
      expect(
        find.text('Combat à deux armes : modificateur conservé'),
        findsOneWidget,
      );
      await _tapText(tester, 'Attaque bonus (main secondaire)');
      expect(_formula(tester), '1d4 + 3 perforant');
    });
  });

  group('armes particulières', () {
    testWidgets('T22 Filet : attaque seule, texte à la place des dégâts', (
      tester,
    ) async {
      await _openSheet(
        tester,
        random: _Seq([10]),
        name: 'Filet',
        stats: _stats(_net, scores: const {'str': 18, 'dex': 14}, pb: 2),
      );
      expect(find.text('d20 (10) +4 = 14'), findsOneWidget);
      expect(
        find.text(
          'Pas de jet de dégâts. Si l\'attaque touche, une créature de taille '
          'G ou inférieure est entravée.',
        ),
        findsOneWidget,
      );
      expect(find.text('Dégâts'), findsNothing);
      expect(find.byKey(_damageButton), findsNothing);
      expect(find.byKey(_criticalToggle), findsNothing);
      expect(find.byKey(const Key('weaponAttackRerollButton')), findsOneWidget);
    });

    testWidgets('T10 Sarbacane : dégâts fixes affichés, aucun bouton, jamais '
        'doublés', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([20]),
        name: 'Sarbacane',
        stats: _stats(_blowgun, scores: const {'str': 10, 'dex': 14}, pb: 2),
      );
      expect(find.text('d20 (20) +4 = 24'), findsOneWidget);
      expect(_formula(tester), '3 perforant (fixes, aucun dé à lancer)');
      expect(find.byKey(_damageButton), findsNothing);
      expect(find.byKey(_criticalToggle), findsNothing);
      expect(
        find.text('Dégâts fixes : non doublés au critique.'),
        findsOneWidget,
      );
    });
  });

  group('rappels de désavantage', () {
    testWidgets('2024 : arme lourde et FOR < 13, armure non maîtrisée, '
        'empoisonné : texte seul, le mode reste Normal', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée à deux mains',
        stats: _stats(_greatsword),
        situation: const WeaponAttackSituation(
          edition: '2024',
          strengthScore: 12,
          wearsNonProficientArmor: true,
          wearsNonProficientShield: true,
          conditions: {ConditionType.poisoned},
        ),
      );
      expect(find.text('À prendre en compte'), findsOneWidget);
      expect(
        find.text(
          'Arme lourde et Force inférieure à 13 : désavantage aux jets '
          "d'attaque.",
        ),
        findsOneWidget,
      );
      expect(
        find.text('Arme lourde : désavantage pour une créature de taille P.'),
        findsNothing,
      );
      // Bouclier non maîtrisé : jamais en 2024.
      expect(find.textContaining('Bouclier non maîtrisé'), findsNothing);
      expect(
        find.text('Armure non maîtrisée : désavantage aux jets d\'attaque.'),
        findsOneWidget,
      );
      expect(
        find.text('Empoisonné : désavantage aux jets d\'attaque.'),
        findsOneWidget,
      );
      expect(find.text('Jet en mode Normal'), findsOneWidget);
      // T23 : 2d6 + mod, critique 4d6 + mod une fois.
      expect(_formula(tester), '2d6 + 3 tranchant');
    });

    testWidgets('2014 : arme lourde sans taille connue, aucun rappel ; '
        'bouclier non maîtrisé affiché', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée à deux mains',
        stats: _stats(_greatsword),
        situation: const WeaponAttackSituation(
          strengthScore: 8,
          wearsNonProficientShield: true,
        ),
      );
      expect(find.textContaining('Arme lourde'), findsNothing);
      expect(
        find.text("Bouclier non maîtrisé : désavantage aux jets d'attaque."),
        findsOneWidget,
      );
    });

    testWidgets('arme lancée (V2) : portée et ennemi au contact', (
      tester,
    ) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Dague',
        stats: _stats(
          _dagger,
          scores: _rogueScores,
          tokens: _rogueTokens,
          pb: 2,
        ),
      );
      expect(
        find.text('Au-delà de la portée normale : désavantage.'),
        findsOneWidget,
      );
      expect(
        find.text(
          "Un ennemi à 1,5 m ou moins, qui vous voit et n'est pas "
          'neutralisé : désavantage aux attaques à distance (y compris '
          'lancées).',
        ),
        findsOneWidget,
      );
    });

    testWidgets('anglais : rappels traduits', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Dague',
        stats: _stats(
          _dagger,
          scores: _rogueScores,
          tokens: _rogueTokens,
          pb: 2,
        ),
        situation: const WeaponAttackSituation(wearsNonProficientShield: true),
        locale: const Locale('en'),
      );
      expect(
        find.text('Shield without proficiency: disadvantage on attack rolls.'),
        findsOneWidget,
      );
      expect(
        find.text(
          "An enemy within 5 feet who can see you and isn't incapacitated: "
          'disadvantage on ranged attacks (thrown included).',
        ),
        findsOneWidget,
      );
    });

    testWidgets('2024 en anglais : arme lourde à distance et DEX < 13', (
      tester,
    ) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Arc long',
        stats: _stats(
          _weapon(
            'Arc long',
            dice: '1d8',
            properties: const ['munitions', 'lourde', 'à deux mains'],
          ),
        ),
        situation: const WeaponAttackSituation(
          edition: '2024',
          dexterityScore: 10,
        ),
        locale: const Locale('en'),
      );
      expect(
        find.text(
          'Heavy weapon and Dexterity below 13: disadvantage on attack rolls.',
        ),
        findsOneWidget,
      );
    });

    for (final scale in [1.0, 2.0, 3.0]) {
      testWidgets('ordre (×$scale) : rappels sous le résultat du d20 et avant '
          'les dégâts, 4+ rappels', (tester) async {
        await _openSheet(
          tester,
          random: _Seq([14]),
          name: 'Dague',
          stats: _stats(
            _dagger,
            scores: _rogueScores,
            tokens: _rogueTokens,
            pb: 2,
          ),
          situation: const WeaponAttackSituation(
            wearsNonProficientArmor: true,
            conditions: {
              ConditionType.poisoned,
              ConditionType.prone,
              ConditionType.blinded,
            },
          ),
          size: const Size(360, 640),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);

        final result = find.text('d20 (14) +5 = 19');
        final remindersTitle = find.text('À prendre en compte');
        final damageTitle = find.text('Dégâts');
        expect(
          tester.getTopLeft(remindersTitle).dy,
          greaterThan(tester.getBottomLeft(result).dy),
        );
        expect(
          tester.getTopLeft(damageTitle).dy,
          greaterThan(tester.getTopLeft(remindersTitle).dy),
        );

        // Une fois le dé posé, la feuille amène le résultat dans sa zone
        // défilante visible (62 %, `D20RollSheetMixin.resultKey`) : le total
        // est toujours entièrement visible, et le bas de la région du
        // résultat aussi quand elle tient dans la zone (×1, ×2).
        _expectResultRevealed(tester, result);
      });
    }

    testWidgets(
      'épée longue sans état : pas de titre « À prendre en compte »',
      (tester) async {
        await _openSheet(
          tester,
          random: _Seq([14]),
          name: 'Épée longue',
          stats: _stats(_longsword),
        );
        expect(find.text('À prendre en compte'), findsNothing);
      },
    );
  });

  group('jet de dégâts empilé', () {
    testWidgets('« Lancer les dégâts » : feuille de dégâts par-dessus, d20 '
        'masqué, retour à la feuille d\'attaque intacte', (tester) async {
      final spy = _DamageSpy(_Seq([5]));
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        damage: spy,
      );
      expect(find.byType(DiceFlightLayer), findsOneWidget);
      expect(find.text('LANCER LES DÉGÂTS'), findsOneWidget);

      await tester.tap(find.byKey(_damageButton));
      await tester.pumpAndSettle();

      expect(spy.titles.single, 'Dégâts — Épée longue');
      expect(spy.specs.single.count, 1);
      expect(spy.specs.single.sides, 8);
      expect(spy.specs.single.modifier, 3);
      expect(find.text('DÉGÂTS — ÉPÉE LONGUE'), findsOneWidget);
      expect(find.text('1d8 (5) +3 = 8 tranchant'), findsOneWidget);
      // Jamais deux jeux de dés : seul le dé de dégâts est rendu.
      expect(find.byType(DiceFlightLayer), findsOneWidget);

      Navigator.of(tester.element(find.text('DÉGÂTS — ÉPÉE LONGUE'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('d20 (14) +6 = 20'), findsOneWidget);
      expect(find.byType(DiceFlightLayer), findsOneWidget);
    });

    testWidgets('au critique : titre « Dégâts critiques », dés doublés', (
      tester,
    ) async {
      final spy = _DamageSpy(_Seq([5, 6]));
      await _openSheet(
        tester,
        random: _Seq([20]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        damage: spy,
      );
      await tester.tap(find.byKey(_damageButton));
      await tester.pumpAndSettle();

      expect(spy.titles.single, 'Dégâts critiques — Épée longue');
      expect(spy.specs.single.count, 2);
      expect(spy.specs.single.modifier, 3);
    });
  });

  group('anglais', () {
    testWidgets('textes traduits', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        locale: const Locale('en'),
      );
      expect(find.text('Attack bonus'), findsOneWidget);
      expect(find.text('Strength +3 · proficiency +3'), findsOneWidget);
      expect(find.text("Compare with the target's AC"), findsOneWidget);
      expect(find.text('Damage'), findsOneWidget);
      expect(find.text('Two-handed (melee)'), findsOneWidget);
      expect(find.text('Critical: damage dice doubled'), findsOneWidget);
      expect(find.text('ROLL DAMAGE'), findsOneWidget);
    });

    testWidgets('critique et échec en anglais', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([20, 1]),
        name: 'Épée longue',
        stats: _stats(_longsword),
        locale: const Locale('en'),
      );
      expect(find.text('CRITICAL HIT'), findsOneWidget);
      expect(find.text('1d8 + 3 tranchant'), findsNothing);
      expect(_formula(tester), '2d8 + 3 tranchant (dice doubled)');
      await _reroll(tester);
      expect(find.text('AUTOMATIC MISS'), findsOneWidget);
    });
  });

  group("résultat amené à l'écran après la pose", () {
    for (final scale in [2.0, 3.0]) {
      testWidgets("×$scale sur 360 × 640 : défilement jusqu'au résultat", (
        tester,
      ) async {
        await _openSheet(
          tester,
          random: _Seq([14]),
          name: 'Épée longue',
          stats: _stats(_longsword),
          size: const Size(360, 640),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(_scrollOffset(tester), greaterThan(0));
        _expectResultRevealed(tester, find.text('d20 (14) +6 = 20'));
      });
    }

    testWidgets('×1 sur une vue haute : résultat déjà visible, aucun '
        'défilement', (tester) async {
      await _openSheet(
        tester,
        random: _Seq([14]),
        name: 'Épée longue',
        stats: _stats(_longsword),
      );
      expect(_scrollOffset(tester), 0);
      _expectResultRevealed(tester, find.text('d20 (14) +6 = 20'));
    });
  });

  group('grande police', () {
    for (final width in [320.0, 360.0]) {
      testWidgets('×2,0 sur ${width.toInt()} dp : aucun débordement (rappels, '
          'bascules, bouclier)', (tester) async {
        await _openSheet(
          tester,
          random: _Seq([20]),
          name: 'Épée longue',
          stats: _stats(_longsword),
          situation: const WeaponAttackSituation(
            shieldEquipped: true,
            wearsNonProficientArmor: true,
            conditions: {ConditionType.frightened, ConditionType.prone},
          ),
          size: Size(width, 640),
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        // Pied fixe toujours visible.
        expect(find.byKey(_damageButton), findsOneWidget);
        await tester.drag(
          find.byType(SingleChildScrollView).last,
          const Offset(0, -2000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('×2,0 sur 320 dp : Dague (main secondaire) sans débordement', (
      tester,
    ) async {
      await _openSheet(
        tester,
        random: _Seq([12]),
        name: 'Dague',
        stats: _stats(
          _dagger,
          scores: _rogueScores,
          tokens: _rogueTokens,
          pb: 2,
        ),
        size: const Size(320, 640),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      // QA #378 : un 1 naturel masquait tout le bloc dégâts, la bascule « main
      // secondaire » n'était donc jamais rendue par ce test.
      final offHand = find.byKey(const Key('weaponAttackOffHandToggle'));
      expect(offHand, findsOneWidget);
      await tester.ensureVisible(offHand);
      await tester.pumpAndSettle();
      await tester.tap(offHand);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_formula(tester), '1d4 perforant');
    });
  });
}
