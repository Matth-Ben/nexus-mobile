// Les 12 fiches de détail et aides au modèle `SheetWindow` (ticket Project #7
// #418, lot 3 de la spec) : titre et sous-titre lus en casse normale, pied selon
// le cas (activable, passif, lecture seule, bloqué avec sa raison, deux
// rangées), tout atteignable sur de petits téléphones en grande police. Vraies
// polices.
//
// Résultat des actions : tests propres des fenêtres (n° 36, 37, 38, 39, 43 dans
// `characters/presentation/widgets/`, n° 40 dans `item_action_sheet_test.dart`,
// n° 41 dans `spell_info_panel_test.dart`, n° 47 dans `group_screen_test.dart`).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/display_text.dart';
import 'package:personnages/core/widgets/info_banner.dart';
import 'package:personnages/core/widgets/not_proficient_badge.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/presentation/widgets/spell_option_info_sheet.dart';
import 'package:personnages/features/character_creation/presentation/widgets/step_help_sheet.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/domain/character_sheet_help.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/proficiency_catalog.dart';
import 'package:personnages/features/characters/domain/proficiency_token_resolver.dart';
import 'package:personnages/features/characters/domain/spell_cast_block_reason.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/presentation/providers/proficiency_catalog_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/character_classes_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/class_feature_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/feat_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/item_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/proficiency_detail_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/racial_trait_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_preparation_card.dart';
import 'package:personnages/features/groups/domain/group_treasure_item.dart';
import 'package:personnages/features/groups/presentation/widgets/group_treasure_item_sheet.dart';
import 'package:personnages/features/groups/presentation/widgets/member_conditions_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../core/widgets/display_scale_helpers.dart';
import '../support/attunement_fixtures.dart';
import '../support/fake_connectivity_checker.dart';
import '../support/phone_window_checks.dart';

/// Une rangée du pied : libellés affichés, de gauche à droite, et ce que le
/// bouton fait (`false` : désactivé), puis le texte juste en dessous.
typedef _Row = ({Map<String, bool> buttons, String? caption});

class _Detail {
  const _Detail(
    this.number,
    this.title, {
    required this.open,
    required this.last,
    this.english,
    this.variant,
    this.subtitle,
    this.englishSubtitle,
    this.footer = const [],
    this.connected = true,
  });

  /// Numéro de la fenêtre dans le tableau de la spec.
  final int number;

  /// En casse normale ; affiché en majuscules.
  final String title;

  /// `null` : le titre est une donnée, la même dans les deux langues.
  final String? english;
  final String? variant;
  final String? subtitle;
  final String? englishSubtitle;
  final Future<Object?> Function(BuildContext context) open;

  /// Dernier texte du contenu.
  final String last;

  /// De haut en bas ; vide : aucun pied.
  final List<_Row> footer;
  final bool connected;

  @override
  String toString() =>
      'n° $number, $title${variant == null ? '' : ', $variant'}';
}

const _classes = CharacterDetail(
  id: '1',
  name: 'Test',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 6,
      className: 'Magicien',
      level: 5,
      isPrimary: true,
      subclassName: "École d'évocation",
      savingThrowProficiencies: [],
    ),
    CharacterDetailClassRow(
      classId: 2,
      hitDie: 8,
      className: 'Clerc',
      level: 1,
      isPrimary: false,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: {},
);

const _long =
    'Plastron et épaulières de cuir bouilli dans l’huile. Le reste de l’armure '
    'est fait de matériaux plus souples, cousus à la main par un artisan.';

CharacterClassFeature _feature({int? remaining, bool passive = false}) =>
    CharacterClassFeature(
      id: 2,
      name: 'Rage',
      level: 1,
      usesMax: passive ? null : 2,
      usesRemaining: remaining,
      restType: passive ? null : 'repos_long',
      description: _long,
    );

const _armor = CharacterInventoryItem(
  id: 'inv-armor',
  itemId: 1,
  name: 'Cotte de mailles',
  category: 'armure',
  quantity: 1,
  equipped: false,
  description: _long,
  armorProperties: CharacterInventoryArmorProperties(
    acBase: 16,
    acDexBonus: 'aucun',
    strengthRequirement: 13,
    stealthDisadvantage: true,
  ),
);

const _wornArmor = CharacterInventoryItem(
  id: 'inv-worn',
  itemId: 1,
  name: 'Cotte de mailles',
  category: 'armure',
  quantity: 1,
  equipped: true,
  description: _long,
  requiresAttunement: true,
);

const _potion = CharacterInventoryItem(
  id: 'inv-potion',
  itemId: 2,
  name: 'Potion de soins',
  category: 'consommable',
  quantity: 2,
  equipped: false,
  description: _long,
  consumable: true,
);

const _sword = CharacterInventoryItem(
  id: 'inv-sword',
  itemId: 3,
  name: 'Épée longue',
  category: 'arme',
  quantity: 1,
  equipped: false,
  description: _long,
  weaponProperties: CharacterInventoryWeaponProperties(
    damageDice: '1d8',
    damageType: 'tranchant',
    properties: ['polyvalente (1d10)'],
  ),
);

/// Route de classe et route innée (dette D43).
CharacterSpellEntry _dualRouteSpell({
  required SpellStatus status,
  int innateUsesSpent = 0,
}) => CharacterSpellEntry(
  id: 40,
  name: 'Ténèbres',
  level: 2,
  school: 'Évocation',
  status: status,
  hasInnateRoute: true,
  innateUsesSpent: innateUsesSpent,
  castingTime: '1 action',
  range: '18 mètres',
  duration: "Jusqu'à 10 minutes",
  concentration: true,
  description: _long,
);

const _slots = [CharacterSpellSlot(level: 2, total: 3, used: 0)];

const _treasure = GroupTreasureItem(
  entryId: 'e',
  customName: 'Coffret gravé',
  displayName: 'Coffret gravé',
  quantity: 3,
  customDescription: _long,
);

Future<void> _openItem(
  BuildContext context,
  CharacterInventoryItem item, {
  bool readOnly = false,
  bool notProficient = false,
  AttunementItemStatus? attunement,
}) => showItemInfoPanel(
  context,
  item: item,
  onUseItem: (_) {},
  onToggleEquipped: (_) {},
  readOnly: readOnly,
  notProficient: notProficient,
  attunement: attunement,
  onEditPrice: () {},
);

Future<void> _openSpell(
  BuildContext context,
  CharacterSpellEntry spell, {
  List<CharacterSpellSlot> slots = _slots,
  bool readOnly = false,
}) => showSpellInfoPanel(
  context,
  spell: spell,
  spellSlots: slots,
  onCastSpell: (_, _) {},
  onTogglePrepared: (_) {},
  readOnly: readOnly,
);

Future<Object?> _openTreasure(
  BuildContext context, {
  bool canClaim = true,
  bool isBusy = false,
  Future<CharacterInventoryItem> Function()? loadDetails,
}) => showGroupTreasureItemSheet(
  context,
  item: _treasure,
  canClaim: canClaim,
  isBusy: isBusy,
  loadDetails: loadDetails,
);

List<_Row> _treasureFooter({
  required bool claim,
  required bool edit,
  String? claimCaption,
  String? editCaption,
}) => [
  (buttons: {"S'ATTRIBUER": claim}, caption: claimCaption),
  (buttons: {'MODIFIER': edit, 'RETIRER DU BUTIN': edit}, caption: editCaption),
];

final _details = <_Detail>[
  _Detail(
    36,
    'Classes & niveaux',
    english: 'Classes & levels',
    subtitle: 'Niveau total 6',
    englishSubtitle: 'Total level 6',
    open: (context) => showCharacterClassesSheet(
      context,
      detail: _classes,
      onTapLevelUp: () {},
    ),
    last: 'Dé de vie : d8',
    footer: const [
      (buttons: {'MONTER DE NIVEAU': true}, caption: null),
    ],
  ),
  _Detail(
    36,
    'Classes & niveaux',
    variant: 'lecture seule',
    english: 'Classes & levels',
    subtitle: 'Niveau total 6',
    englishSubtitle: 'Total level 6',
    open: (context) => showCharacterClassesSheet(
      context,
      detail: _classes,
      onTapLevelUp: null,
    ),
    last: 'Dé de vie : d8',
  ),
  _Detail(
    37,
    'Rage',
    open: (context) => showClassFeatureInfoPanel(
      context,
      feature: _feature(remaining: 1),
      onUseFeature: (_) {},
    ),
    last: _long,
    footer: const [
      (buttons: {'UTILISER': true}, caption: null),
    ],
  ),
  _Detail(
    37,
    'Rage',
    variant: 'épuisée',
    open: (context) => showClassFeatureInfoPanel(
      context,
      feature: _feature(remaining: 0),
      onUseFeature: (_) {},
    ),
    last: _long,
    footer: const [
      (buttons: {'UTILISER': false}, caption: null),
    ],
  ),
  _Detail(
    37,
    'Rage',
    variant: 'passive',
    open: (context) => showClassFeatureInfoPanel(
      context,
      feature: _feature(passive: true),
      onUseFeature: (_) {},
    ),
    last: _long,
  ),
  _Detail(
    38,
    'Chanceux',
    open: (context) => showFeatInfoPanel(
      context,
      name: 'Chanceux',
      description: _long,
      prerequisiteText: 'Dextérité 13',
      usesMax: 3,
      usesRemaining: 3,
      restType: 'repos_long',
      onUseFeat: () {},
    ),
    last: _long,
    footer: const [
      (buttons: {'UTILISER': true}, caption: null),
    ],
  ),
  _Detail(
    38,
    'Chanceux',
    variant: 'passif',
    open: (context) =>
        showFeatInfoPanel(context, name: 'Chanceux', description: _long),
    last: _long,
  ),
  for (final usable in [true, false])
    _Detail(
      39,
      'Mains guérisseuses',
      variant: usable ? null : 'niveau pas encore atteint',
      open: (context) => showRacialTraitInfoPanel(
        context,
        trait: const CharacterRacialTrait(
          name: 'Mains guérisseuses',
          description: _long,
          id: 1,
          usesMax: 1,
          usesRemaining: 1,
          restType: 'repos_long',
        ),
        isUsable: usable,
        onUseTrait: () {},
      ),
      last: _long,
      footer: [
        if (usable) (buttons: const {'UTILISER': true}, caption: null),
      ],
    ),
  _Detail(
    40,
    'Cotte de mailles',
    open: (context) => _openItem(context, _armor),
    last: _long,
    footer: const [
      (buttons: {'ÉQUIPER': true}, caption: null),
    ],
  ),
  _Detail(
    40,
    'Cotte de mailles',
    variant: 'équipée, non maîtrisée, harmonisable',
    open: (context) => _openItem(
      context,
      _wornArmor,
      notProficient: true,
      attunement: attunementStatusFor(_wornArmor),
    ),
    last: _long,
    footer: const [
      (buttons: {'DÉSÉQUIPER': true}, caption: null),
    ],
  ),
  _Detail(
    40,
    'Potion de soins',
    variant: 'consommable',
    open: (context) => _openItem(context, _potion),
    last: _long,
    footer: const [
      (buttons: {'UTILISER': true}, caption: null),
    ],
  ),
  _Detail(
    40,
    'Épée longue',
    variant: 'arme',
    open: (context) => _openItem(context, _sword),
    last: _long,
  ),
  _Detail(
    40,
    'Cotte de mailles',
    variant: 'lecture seule, non maîtrisée',
    open: (context) =>
        _openItem(context, _armor, readOnly: true, notProficient: true),
    last: _long,
  ),
  _Detail(
    41,
    'Ténèbres',
    subtitle: 'Évocation · Niveau 2',
    open: (context) => _openSpell(
      context,
      _dualRouteSpell(status: SpellStatus.known, innateUsesSpent: 1),
    ),
    last: _long,
    footer: [
      (
        buttons: const {'LANCER': false},
        caption: SpellCastBlockReason.unprepared.message,
      ),
      (
        buttons: const {'LANCER (SORT INNÉ)': false},
        caption: SpellCastBlockReason.innateUseSpent.message,
      ),
    ],
  ),
  _Detail(
    41,
    'Ténèbres',
    variant: 'emplacements épuisés, sort inné disponible',
    subtitle: 'Évocation · Niveau 2',
    open: (context) => _openSpell(
      context,
      _dualRouteSpell(status: SpellStatus.prepared),
      slots: const [],
    ),
    last: _long,
    footer: [
      (
        buttons: const {'LANCER': false},
        caption: SpellCastBlockReason.noSlotAvailable.message,
      ),
      (buttons: const {'LANCER (SORT INNÉ)': true}, caption: null),
    ],
  ),
  _Detail(
    41,
    'Aide',
    variant: 'accordé par une sous-classe',
    subtitle: 'Enchantement · Niveau 2',
    open: (context) => _openSpell(
      context,
      const CharacterSpellEntry(
        id: 41,
        name: 'Aide',
        level: 2,
        school: 'Enchantement',
        status: SpellStatus.prepared,
        grantSource: SpellGrantSource.domain,
        description: _long,
      ),
    ),
    last: _long,
    footer: const [
      (buttons: {'LANCER': true}, caption: null),
    ],
  ),
  _Detail(
    41,
    'Ténèbres',
    variant: 'lecture seule',
    subtitle: 'Évocation · Niveau 2',
    open: (context) => _openSpell(
      context,
      _dualRouteSpell(status: SpellStatus.known, innateUsesSpent: 1),
      readOnly: true,
    ),
    last: _long,
  ),
  _Detail(
    42,
    'Bouclier',
    subtitle: 'Sort de niveau 1 · Abjuration',
    open: (context) => showSpellOptionInfoSheet(
      context,
      spell: const SpellOption(
        id: 1,
        name: 'Bouclier',
        level: 1,
        school: 'Abjuration',
        castingTime: '1 réaction',
        reactionTrigger: 'Vous êtes touché par une attaque.',
        range: 'Personnelle',
        duration: '1 round',
        components: {'verbal': true, 'somatic': true},
        description: _long,
      ),
    ),
    last: _long,
  ),
  _Detail(
    43,
    'Armures lourdes',
    open: (context) => showProficiencyDetailPanel(
      context,
      token: 'lourde',
      kind: ProficiencyTokenKind.armor,
    ),
    last: 'Désavantage discrétion',
  ),
  _Detail(
    44,
    'Préparation des sorts',
    english: 'Spell preparation',
    open: showSpellPreparationInfoSheet,
    last:
        'La liste de sorts préparés se change après un repos long : le repos '
        'long vous propose de garder votre liste ou de la modifier.',
  ),
  _Detail(
    45,
    'La fiche personnage',
    open: (context) =>
        showStepHelpSheet(context, CharacterSheetHelp.personnage),
    last: CharacterSheetHelp.personnage.body,
  ),
  _Detail(
    46,
    'États de Eldrin',
    english: "Eldrin's conditions",
    open: (context) => showMemberConditionsSheet(context, 'Eldrin', const [
      ConditionType.poisoned,
      ConditionType.prone,
    ]),
    last: "Désavantage aux jets d'attaque et aux tests de caractéristique.",
  ),
  _Detail(
    46,
    'États de Eldrin',
    variant: 'aucun',
    english: "Eldrin's conditions",
    open: (context) => showMemberConditionsSheet(context, 'Eldrin', const []),
    last: 'Aucun état actif.',
  ),
  _Detail(
    47,
    'Coffret gravé',
    open: _openTreasure,
    last: _long,
    footer: _treasureFooter(claim: true, edit: true),
  ),
  _Detail(
    47,
    'Coffret gravé',
    variant: 'sans personnage',
    open: (context) => _openTreasure(context, canClaim: false),
    last: _long,
    footer: _treasureFooter(
      claim: false,
      edit: true,
      claimCaption:
          "Il te faut un personnage dans ce groupe pour t'attribuer un objet.",
    ),
  ),
  _Detail(
    47,
    'Coffret gravé',
    variant: 'hors ligne, sans personnage',
    connected: false,
    open: (context) => _openTreasure(context, canClaim: false),
    last: _long,
    footer: _treasureFooter(
      claim: false,
      edit: false,
      claimCaption:
          "Il te faut un personnage dans ce groupe pour t'attribuer un objet.",
      editCaption:
          "Pas de connexion : le butin est en lecture seule jusqu'au retour du "
          'réseau.',
    ),
  ),
  _Detail(
    47,
    'Coffret gravé',
    variant: 'écriture en cours, description illisible',
    open: (context) => _openTreasure(
      context,
      isBusy: true,
      loadDetails: () async => throw const CharacterFailure('boom'),
    ),
    last: 'Réessayer',
    footer: _treasureFooter(claim: false, edit: false),
  ),
];

Future<void> _open(
  WidgetTester tester,
  _Detail detail, {
  Size size = const Size(390, 844),
  double scale = 1,
  Locale locale = const Locale('fr'),
  Future<ProficiencyCatalog> Function()? catalog,
  bool settle = true,
  ValueChanged<Object?>? onClosed,
}) async {
  // Une fenêtre restée ouverte garderait les anciens réglages.
  await tester.pumpWidget(const SizedBox.shrink());
  await useScaledView(
    tester,
    scale: scale,
    width: size.width,
    height: size.height,
  );
  usePhoneMargins(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectivityCheckerProvider.overrideWithValue(
          FakeConnectivityChecker(connected: detail.connected),
        ),
        proficiencyCatalogProvider(edition: '2014')
            .overrideWith((ref) => catalog?.call() ?? Future.value(_catalog)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                final result = await detail.open(context);
                onClosed?.call(result);
              },
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

const _catalog = ProficiencyCatalog(
  armors: [
    ProficiencyCatalogArmor(
      id: 11,
      name: 'Harnois',
      category: 'armure',
      acBase: 18,
      acDexBonus: 'aucun',
      strengthRequirement: 15,
      stealthDisadvantage: true,
    ),
  ],
);

final _window = find.byType(SheetWindow);
final _close = find.descendant(
  of: _window,
  matching: find.byType(SheetRoundButton),
);

/// Marge sous le contenu ou les boutons : 8 au-dessus de la barre système de 24.
const _bottomMargin = 24.0 + 8;

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is SheetButton && widget.label.toUpperCase() == label,
);

/// Le contenu, défilé jusqu'au bout, finit juste au-dessus du pied (14), ou du
/// bas de l'écran sans pied.
Future<void> _expectEndReached(
  WidgetTester tester,
  _Detail detail,
  String reason,
) async {
  for (final state in tester.stateList<ScrollableState>(
    find.descendant(of: _window, matching: find.byType(Scrollable)),
  )) {
    state.position.jumpTo(state.position.maxScrollExtent);
  }
  await tester.pumpAndSettle();
  final last = tester.getRect(
    find.descendant(of: _window, matching: find.text(detail.last)),
  );
  final end = detail.footer.isEmpty
      ? tester.view.physicalSize.height - _bottomMargin
      : tester.getRect(find.byType(SheetFooter).first).top + 14;
  // Au plus la marge basse d'une ligne sous le dernier texte.
  expect(end - last.bottom, inInclusiveRange(0, 30), reason: reason);
}

void main() {
  setUpAll(loadAppFonts);

  test('les 12 fenêtres du lot 3 y sont', () {
    expect(
      {for (final detail in _details) detail.number},
      {for (var number = 36; number <= 47; number++) number},
    );
  });

  for (final detail in _details) {
    testWidgets('$detail : titre et sous-titre lus en casse normale, hauteur '
        'au contenu, fermée par la croix sans résultat', (tester) async {
      final handle = tester.ensureSemantics();
      final results = <Object?>[];
      await _open(tester, detail, onClosed: results.add);

      expect(
        find.descendant(
          of: _window,
          matching: find.text(detail.title.toUpperCase()),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(detail.title)),
        isSemantics(label: detail.title, isHeader: true),
      );
      if (detail.subtitle case final subtitle?) {
        expect(find.bySemanticsLabel(subtitle), findsOneWidget);
      }
      final window = tester.widget<SheetWindow>(_window);
      expect(window.subtitle, detail.subtitle);
      expect(window.expand, isFalse);

      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(_window, findsNothing);
      expect(results, [isNull]);
      handle.dispose();
    });

    testWidgets('$detail : pied', (tester) async {
      await _open(tester, detail);

      expect(find.byType(SheetFooter), findsNWidgets(detail.footer.length));
      expect(
        {
          for (final button in tester.widgetList<SheetButton>(
            find.descendant(of: _window, matching: find.byType(SheetButton)),
          ))
            button.label.toUpperCase(): button.onPressed != null,
        },
        {for (final row in detail.footer) ...row.buttons},
      );
      // Chaque raison à 10 sous son bouton, puis la rangée suivante à 10.
      double? bottom;
      for (final row in detail.footer) {
        for (final label in row.buttons.keys) {
          final rect = tester.getRect(_button(label));
          if (bottom != null) {
            expect(rect.top - bottom, moreOrLessEquals(10), reason: label);
          }
        }
        bottom = tester.getRect(_button(row.buttons.keys.last)).bottom;
        if (row.caption case final caption?) {
          final rect = tester.getRect(find.text(caption));
          expect(rect.top - bottom, moreOrLessEquals(10), reason: caption);
          bottom = rect.bottom;
        }
      }
      if (bottom != null) {
        expect(
          tester.view.physicalSize.height - bottom,
          moreOrLessEquals(_bottomMargin),
        );
      }
    });

    testWidgets('$detail : tout atteignable sur de petits téléphones, de ×1 à '
        '×3', (tester) async {
      for (final size in phoneSizes) {
        for (final scale in [1.0, 1.5, 3.0]) {
          final reason = '${size.width}x${size.height}, ×$scale';
          await _open(tester, detail, size: size, scale: scale);
          expect(tester.takeException(), isNull, reason: reason);
          expect(
            tester.getRect(_window).top,
            greaterThanOrEqualTo(24 + SheetWindow.defaultTopGap - 0.01),
            reason: reason,
          );
          expect(_close.hitTestable(), findsOneWidget, reason: reason);
          await _expectEndReached(tester, detail, reason);
          await expectFooterReachable(tester, [
            for (final row in detail.footer) ...[
              for (final label in row.buttons.keys) _button(label),
              if (row.caption case final caption?) find.text(caption),
            ],
          ], reason: reason);
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('$detail : anglais, 320×568 à ×3', (tester) async {
      await _open(
        tester,
        detail,
        size: const Size(320, 568),
        scale: 3,
        locale: const Locale('en'),
      );
      expect(tester.takeException(), isNull);
      final window = tester.widget<SheetWindow>(_window);
      expect(window.title, detail.english ?? detail.title);
      expect(window.subtitle, detail.englishSubtitle ?? detail.subtitle);
    });
  }

  testWidgets('n° 36 : lignes de classe détachées de la feuille', (
    tester,
  ) async {
    await _open(tester, _details.first);
    final row = tester.widget<Container>(
      find
          .ancestor(of: find.text('Clerc'), matching: find.byType(Container))
          .first,
    );
    expect((row.decoration! as BoxDecoration).color, AppColors.parchmentBg);
  });

  for (final number in [37, 38, 39, 40, 41, 42, 47]) {
    final detail = _details.firstWhere((detail) => detail.number == number);
    testWidgets('$detail : « DESCRIPTION » en titre de carte, la police pixel '
        'réservée au titre et aux boutons', (tester) async {
      await _open(tester, detail);
      expect(
        tester.widget<Text>(find.text('DESCRIPTION')).style,
        AppTypography.cardTitle,
      );
      expect(
        [
          for (final text in tester.widgetList<DisplayText>(
            find.descendant(of: _window, matching: find.byType(DisplayText)),
          ))
            text.data,
        ],
        [
          detail.title.toUpperCase(),
          for (final row in detail.footer) ...row.buttons.keys,
        ],
      );
    });
  }

  testWidgets("n° 40, non maîtrisée : pastille, bandeau, lien d'harmonisation "
      'puis détails, en tête du contenu, à 10 les uns des autres', (
    tester,
  ) async {
    await _open(
      tester,
      _details.firstWhere(
        (detail) => detail.variant == 'équipée, non maîtrisée, harmonisable',
      ),
    );
    final badge = tester.getRect(find.byType(NotProficientBadge));
    final banner = tester.getRect(find.byType(InfoBanner));
    final link = tester.getRect(
      find.ancestor(
        of: find.text("S'harmoniser pendant un repos"),
        matching: find.byType(InkWell),
      ),
    );
    expect(banner.top - badge.bottom, moreOrLessEquals(10));
    expect(link.top - banner.bottom, moreOrLessEquals(10));
    expect(tester.getRect(find.text('Prix')).top, greaterThan(link.bottom));
    expect(
      find.ancestor(
        of: find.byType(InfoBanner),
        matching: find.byType(SheetFooter),
      ),
      findsNothing,
    );
  });

  group('n° 43', () {
    final detail = _details.singleWhere((detail) => detail.number == 43);

    testWidgets('chargement : indicateur centré, 22 dessus et dessous, puis la '
        'fenêtre grandit avec la liste', (tester) async {
      final catalog = Completer<ProficiencyCatalog>();
      await _open(tester, detail, catalog: () => catalog.future, settle: false);
      final indicator = tester.getRect(find.byType(CircularProgressIndicator));
      expect(indicator.center.dx, 195);
      // 12 sous l'en-tête, comme tout contenu.
      expect(
        indicator.top - tester.getRect(_close).bottom,
        moreOrLessEquals(12 + AppSpacing.lg),
      );
      expect(844 - indicator.bottom, _bottomMargin + AppSpacing.lg);
      final loadingTop = tester.getRect(_window).top;

      catalog.complete(_catalog);
      await tester.pumpAndSettle();
      expect(find.text('Harnois'), findsOneWidget);
      expect(tester.getRect(_window).top, lessThan(loadingTop));
    });

    for (final (state, catalog, message) in [
      (
        'erreur',
        () async => throw const CharacterFailure('boom'),
        'Impossible de charger le catalogue. Réessayez.',
      ),
      (
        'vide',
        () async => const ProficiencyCatalog(),
        'Aucun objet correspondant disponible dans le catalogue actuel.',
      ),
    ]) {
      testWidgets('$state : message lisible sur 320×568, de ×1 à ×3', (
        tester,
      ) async {
        for (final scale in [1.0, 1.5, 3.0]) {
          await _open(
            tester,
            detail,
            size: const Size(320, 568),
            scale: scale,
            catalog: catalog,
          );
          expect(tester.takeException(), isNull, reason: '×$scale');
          await tester.ensureVisible(find.text(message));
          expect(find.text(message).hitTestable(), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  testWidgets('n° 47 : légende hors ligne annoncée', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, _details.firstWhere((detail) => !detail.connected));
    expect(
      tester.getSemantics(
        find.text(
          "Pas de connexion : le butin est en lecture seule jusqu'au retour du "
          'réseau.',
        ),
      ),
      isSemantics(isLiveRegion: true),
    );
    handle.dispose();
  });
}
