// Les 19 fenêtres d'action de la Fiche au modèle `SheetWindow` (ticket Project
// #7 #418, lot 2 de la spec) : titre et sous-titre lus en casse normale, tout
// atteignable sur de petits téléphones en grande police, clavier fermé ou
// ouvert, fermeture bloquée pendant un enregistrement. Vraies polices.
//
// Cotes de la zone fixe : `test/core/widgets/sheet_window_search_test.dart`.
// Pieds : `sheet_footer_windows_test.dart`. Résultat des actions : tests propres
// des fenêtres dans `characters/presentation/` (n° 23 dans
// `character_list_screen_test.dart`, n° 27 dans
// `character_detail_inventory_actions_test.dart`, n° 32 dans
// `character_detail_racial_innate_spells_test.dart`, n° 33 dans
// `spell_info_panel_test.dart`, n° 34 dans `character_spells_filters_test.dart`,
// n° 35 dans `character_detail_slot_correction_test.dart`).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/numeric_amount_stepper.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/condition_type.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/inventory_catalog_item.dart';
import 'package:personnages/features/characters/domain/pact_weapon_option.dart';
import 'package:personnages/features/characters/domain/spell_list_filter.dart';
import 'package:personnages/features/characters/domain/spell_school.dart';
import 'package:personnages/features/characters/domain/write_outcome.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/providers/pact_weapon_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/add_item_flow.dart';
import 'package:personnages/features/characters/presentation/widgets/add_reward_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/armor_class_bonus_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_entry_edit_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_list_filter_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_story_edit_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/conditions_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/currency_adjustment_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/currency_conversion_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/custom_item_form_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/item_price_override_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/pact_weapon_picker_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/prepare_spells_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/racial_spellcasting_ability_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_filter_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_slot_correction_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../core/widgets/display_scale_helpers.dart';
import '../support/fake_connectivity_checker.dart';
import '../support/fake_slot_repository.dart';
import '../support/phone_window_checks.dart';

class _Form {
  const _Form(
    this.number,
    this.title, {
    required this.english,
    required this.open,
    this.subtitle,
    this.fields = 0,
    this.last,
    this.reach,
  });

  /// Numéro de la fenêtre dans le tableau de la spec.
  final int number;

  /// En casse normale ; affiché en majuscules.
  final String title;
  final String english;
  final String? subtitle;
  final Future<Object?> Function(BuildContext context) open;

  /// Champs de saisie affichés, après [reach].
  final int fields;

  /// Dernière ligne d'une longue liste.
  final String? last;

  /// Gestes à faire dans la fenêtre avant de la vérifier.
  final Future<void> Function(WidgetTester tester)? reach;

  @override
  String toString() => 'n° $number, $title';
}

/// Les écritures attendent [gate].
class _Repository extends FakeSlotRepository {
  _Repository() : super(wizardDetail());

  final gate = Completer<WriteOutcome>();

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() async => [
    for (var i = 1; i <= 30; i++)
      InventoryCatalogItem(
        id: i,
        name: 'Arme ${'$i'.padLeft(2, '0')}',
        category: 'arme',
        costAmount: 2,
      ),
  ];

  @override
  Future<WriteOutcome> addJournalEntry({
    required String characterId,
    required String body,
  }) => gate.future;

  @override
  Future<WriteOutcome> updateStoryFields({
    required String characterId,
    String? appearanceText,
    String? traitsText,
    String? idealsText,
    String? bondsText,
    String? flawsText,
    String? backstoryText,
    String? alliesText,
    String? featuresText,
    String? treasureText,
  }) => gate.future;
}

const _slots = [
  CharacterSpellSlot(level: 2, total: 3, used: 0),
  CharacterSpellSlot(level: 3, total: 2, used: 0),
];

final _spells = [
  for (var i = 1; i <= 20; i++)
    CharacterSpellEntry(
      id: i,
      name: 'Sort ${'$i'.padLeft(2, '0')}',
      level: i <= 10 ? 1 : 2,
      school: 'Illusion',
      status: SpellStatus.known,
    ),
];

final _forms = <_Form>[
  _Form(
    17,
    'Ajouter des objets',
    english: 'Add items',
    open: showItemCatalogMultiPickerSheet,
    fields: 1,
    last: 'Arme 30',
  ),
  _Form(
    18,
    'Quantité de Corde',
    english: 'Quantité de Corde',
    open: (context) => showItemQuantitySheet(
      context,
      title: 'Quantité de Corde',
      buttonLabel: 'Enregistrer',
      showPrice: true,
      initialPriceAmount: 15,
      officialPriceAmount: 10,
    ),
    fields: 1,
  ),
  _Form(
    19,
    'Objet personnalisé',
    english: 'Custom item',
    open: showCustomItemPickerSheet,
    fields: 2,
  ),
  _Form(
    20,
    'Ajouter une récompense',
    english: 'Add a reward',
    open: (context) => showAddRewardSheet(context, onApply: (_, _) {}),
    fields: 5,
  ),
  _Form(
    21,
    'Ajustement de CA',
    english: 'AC Adjustment',
    open: (context) =>
        showArmorClassBonusSheet(context, currentBonus: 1, onApply: (_) {}),
  ),
  _Form(
    22,
    'Ajouter une note',
    english: 'Add a note',
    open: (context) => showJournalEntryEditSheet(context, characterId: '1'),
    fields: 1,
  ),
  _Form(
    23,
    'Filtrer et trier',
    english: 'Filter and sort',
    open: (context) => showCharacterListFilterSheet(
      context,
      availableClassNames: const ['Clerc', 'Magicien'],
      selectedClassNames: const {},
      selectedStatuses: const {},
    ),
    last: 'Magicien',
  ),
  _Form(
    24,
    "Modifier l'histoire",
    english: 'Edit story',
    open: (context) => showCharacterStoryEditSheet(
      context,
      characterId: '1',
      detail: wizardDetail(),
    ),
    fields: 9,
  ),
  _Form(
    25,
    'États',
    english: 'Conditions',
    subtitle: "Informatif : n'a aucun effet sur les calculs.",
    open: (context) => showConditionsSheet(
      context,
      initial: const [ConditionType.poisoned],
      onSave: (_) async => null,
    ),
    last: 'Pétrifié',
  ),
  _Form(
    26,
    "Ajuster les pièces d'or",
    english: "Adjust pièces d'or",
    open: (context) => showCurrencyAdjustmentSheet(
      context,
      currency: CurrencyKind.gold,
      currentAmount: 12,
      onApply: (_) {},
      balances: const {CurrencyKind.gold: 12, CurrencyKind.silver: 30},
      onConvert: (_) {},
    ),
    fields: 1,
  ),
  _Form(
    27,
    'Changer des pièces',
    english: 'Exchange coins',
    open: (context) => showCurrencyConversionSheet(
      context,
      balances: const {CurrencyKind.gold: 12, CurrencyKind.silver: 30},
      onApply: (_) {},
    ),
    fields: 1,
  ),
  _Form(
    28,
    'Objet personnalisé',
    english: 'Custom item',
    open: showCustomItemFormSheet,
    reach: (tester) =>
        _tap(tester, find.byKey(const Key('customItemKindWeapon'))),
    fields: 1,
  ),
  _Form(
    29,
    'Prix de Dague',
    english: 'Price of Dague',
    subtitle: 'Prix officiel : 2 PO',
    open: (context) => showItemPriceOverrideSheet(
      context,
      itemName: 'Dague',
      officialPriceAmount: 2,
      initialAmount: 5,
    ),
    fields: 1,
  ),
  _Form(
    30,
    "Forme de l'arme",
    english: 'Weapon form',
    open: showPactWeaponPickerSheet,
    fields: 1,
    last: 'Hallebarde 12',
  ),
  _Form(
    31,
    'Préparer mes sorts',
    english: 'Prepare my spells',
    open: (context) => showPrepareSpellsSheet(
      context,
      spells: _spells,
      spellSlots: _slots,
      onTogglePrepared: (_) {},
      onCastSpell: (_, _) {},
    ),
    fields: 1,
    last: 'Sort 20',
  ),
  _Form(
    32,
    "Caractéristique d'incantation",
    english: 'Spellcasting ability',
    subtitle: "Utilisée pour le DD et l'attaque de vos sorts innés raciaux.",
    open: (context) => showRacialSpellcastingAbilitySheet(
      context,
      options: const ['int', 'wis', 'cha'],
    ),
    last: 'Charisme',
  ),
  _Form(
    33,
    'Lancer Image miroir',
    english: 'Cast Image miroir',
    subtitle: "Choisissez le niveau d'emplacement à utiliser.",
    open: (context) => castSpellFlow(
      context,
      spell: const CharacterSpellEntry(
        id: 41,
        name: 'Image miroir',
        level: 2,
        school: 'Illusion',
        status: SpellStatus.prepared,
      ),
      spellSlots: _slots,
      onCastSpell: (_, _) {},
    ),
    last: 'Niveau 3',
  ),
  _Form(
    34,
    'Filtrer les sorts',
    english: 'Filter spells',
    open: (context) => showSpellFilterSheet(
      context,
      current: SpellListFilter.none,
      levels: const [0, 1, 2],
      schools: SpellSchool.values,
    ),
    last: 'Sans concentration',
  ),
  _Form(
    35,
    'Corriger les emplacements',
    english: 'Correct spell slots',
    open: (context) => showSpellSlotCorrectionSheet(
      context,
      characterId: '1',
      effectiveOf: (detail) => detail,
      isBusy: () => false,
      onSetUsed: (_, _) {},
    ),
    last: 'Niveau 3',
  ),
];

Future<void> _open(
  WidgetTester tester,
  _Form form, {
  Size size = const Size(390, 844),
  double scale = 1,
  Locale locale = const Locale('fr'),
  _Repository? repository,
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
        characterRepositoryProvider.overrideWithValue(
          repository ?? _Repository(),
        ),
        connectivityCheckerProvider.overrideWithValue(
          FakeConnectivityChecker(connected: true),
        ),
        pactWeaponOptionsProvider(edition: '2014').overrideWith(
          (ref) async => [
            for (var i = 1; i <= 12; i++)
              PactWeaponOption(
                id: i,
                name: 'Hallebarde ${'$i'.padLeft(2, '0')}',
              ),
          ],
        ),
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
                final result = await form.open(context);
                onClosed?.call(result);
              },
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, find.text('go'));
  await form.reach?.call(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _window = find.byType(SheetWindow);
final _close = find.descendant(
  of: _window,
  matching: find.byType(SheetRoundButton),
);

/// Boutons du pied de la fenêtre.
List<Finder> _footerButtons(WidgetTester tester) {
  final buttons = find.descendant(
    of: find.byType(SheetFooter),
    matching: find.byType(SheetButton),
  );
  return [
    for (var i = 0; i < tester.widgetList(buttons).length; i++) buttons.at(i),
  ];
}

Future<void> _expectLastRowReachable(
  WidgetTester tester,
  String last,
  String reason,
) async {
  final row = find.descendant(of: _window, matching: find.text(last));
  await tester.scrollUntilVisible(
    row,
    100,
    maxScrolls: 200,
    scrollable: find
        .descendant(
          of: _window,
          // Pas le défilement interne d'un champ.
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          ),
        )
        .last,
  );
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  expect(row.hitTestable(), findsOneWidget, reason: '$last, $reason');
}

void main() {
  setUpAll(loadAppFonts);

  test('les 19 fenêtres du lot 2 y sont', () {
    expect(
      [for (final form in _forms) form.number],
      [for (var number = 17; number <= 35; number++) number],
    );
  });

  for (final form in _forms) {
    testWidgets(
      '$form : titre et sous-titre lus en casse normale, fermée par la '
      'croix sans résultat',
      (tester) async {
        final handle = tester.ensureSemantics();
        final results = <Object?>[];
        await _open(tester, form, onClosed: results.add);

        expect(
          find.descendant(
            of: _window,
            matching: find.text(form.title.toUpperCase()),
          ),
          findsOneWidget,
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(form.title)),
          isSemantics(label: form.title, isHeader: true),
        );
        if (form.subtitle case final subtitle?) {
          expect(find.bySemanticsLabel(subtitle), findsOneWidget);
        }
        expect(find.byType(TextField), findsNWidgets(form.fields));

        await tester.tap(_close);
        await tester.pumpAndSettle();
        expect(_window, findsNothing);
        // Le catalogue à choix multiple renvoie une liste.
        expect(results, [form.number == 17 ? isEmpty : isNull]);
        handle.dispose();
      },
    );

    testWidgets(
      '$form : tout atteignable sur de petits téléphones, de ×1 à ×3, '
      'clavier fermé puis ouvert',
      (tester) async {
        for (final size in phoneSizes) {
          for (final scale in [1.0, 1.5, 3.0]) {
            final reason = '${size.width}x${size.height}, ×$scale';
            await _open(tester, form, size: size, scale: scale);
            expect(tester.takeException(), isNull, reason: reason);
            expect(
              tester.getRect(_window).top,
              greaterThanOrEqualTo(24 + SheetWindow.defaultTopGap - 0.01),
              reason: reason,
            );
            final buttons = _footerButtons(tester);
            await expectFooterReachable(tester, buttons, reason: reason);
            if (form.last case final last?) {
              await _expectLastRowReachable(tester, last, reason);
            }

            for (var index = 0; index < form.fields; index++) {
              final field = find.byType(TextField).at(index);
              final fieldReason = '$reason, clavier sur le champ $index';
              await tester.ensureVisible(field);
              await openKeyboardOn(tester, field);
              expect(tester.takeException(), isNull, reason: fieldReason);
              expectCaretVisible(tester, field, reason: fieldReason);
            }
            if (form.fields == 0) continue;
            await expectFooterReachable(
              tester,
              _footerButtons(tester),
              reason: '$reason, clavier ouvert',
            );
            if (form.last case final last?) {
              await _expectLastRowReachable(tester, last, '$reason, clavier');
            }
            expect(_close.hitTestable(), findsOneWidget, reason: reason);
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('$form : anglais, 320×568 à ×3', (tester) async {
      await _open(
        tester,
        form,
        size: const Size(320, 568),
        scale: 3,
        locale: const Locale('en'),
      );
      expect(tester.takeException(), isNull);
      expect(tester.widget<SheetWindow>(_window).title, form.english);
    });
  }

  // Dette D425 : le champ n'avait plus aucune hauteur visible et la fenêtre
  // débordait.
  testWidgets('n° 28, type Arme, 320×568 à ×3, clavier ouvert : le nom reste '
      'visible en entier', (tester) async {
    final form = _forms.singleWhere((form) => form.number == 28);
    await _open(tester, form, size: const Size(320, 568), scale: 3);
    await openKeyboardAndExpectField(tester);
  });

  // Seule fenêtre dont le maximum n'est pas plafonné : c'est le solde.
  for (final balance in [44444444, 4444444444]) {
    for (final scale in [1.0, 3.0]) {
      testWidgets('n° 27, 320×568 à ×$scale : $balance pièces, montant entier '
          'dans son champ, sans débordement', (tester) async {
        final form = _Form(
          27,
          'Changer des pièces',
          english: 'Exchange coins',
          open: (context) => showCurrencyConversionSheet(
            context,
            balances: {CurrencyKind.copper: balance},
            onApply: (_) {},
          ),
        );
        await _open(tester, form, size: const Size(320, 568), scale: scale);
        await tester.enterText(find.byType(TextField), '$balance');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final editable = tester.state<EditableTextState>(
          find.byType(EditableText),
        );
        expect(editable.textEditingValue.text, '$balance');
        final value = editable.renderEditable;
        expect(value.maxScrollExtent, 0);
        expect(
          value.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(value.size.width),
        );
        expect(
          value.textScaler.scale(editable.widget.style.fontSize!),
          greaterThan(20),
          reason: 'lisible',
        );
        final stepper = tester.getRect(find.byType(NumericAmountStepper));
        final window = tester.getRect(_window);
        expect(stepper.left, greaterThanOrEqualTo(window.left + 18));
        expect(stepper.right, lessThanOrEqualTo(window.right - 18));
      });
    }
  }

  // Toute la liste correspond à la saisie : elle garde sa longueur.
  for (final (number, text) in [(17, 'Arme'), (30, 'Halle'), (31, 'Sort')]) {
    final form = _forms.singleWhere((form) => form.number == number);
    testWidgets('$form, liste défilée : ni le toucher de la recherche ni la '
        'frappe ne la déplacent', (tester) async {
      await _open(tester, form, size: const Size(360, 640));
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      final pixels = position.maxScrollExtent / 2;
      expect(pixels, greaterThan(50));
      position.jumpTo(pixels);
      await tester.pump();

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(position.pixels, pixels, reason: 'toucher');
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
      expect(position.pixels, pixels, reason: 'frappe');
    });
  }

  group('fermeture bloquée pendant un enregistrement', () {
    for (final (number, change) in [
      (
        22,
        (WidgetTester tester) =>
            tester.enterText(find.byType(TextField), 'Une note'),
      ),
      (24, (WidgetTester tester) async {}),
      (25, (WidgetTester tester) => _tap(tester, find.text('Agrippé'))),
    ]) {
      final form = _forms.singleWhere((form) => form.number == number);
      testWidgets('$form : ni la croix, ni ANNULER, ni le voile, ni le retour, '
          'ni le glissement', (tester) async {
        final repository = _Repository();
        final closed = <Object?>[];
        await _open(
          tester,
          number == 25
              ? _Form(
                  25,
                  form.title,
                  english: form.english,
                  open: (context) => showConditionsSheet(
                    context,
                    initial: const [],
                    onSave: (_) async {
                      await repository.gate.future;
                      return null;
                    },
                  ),
                )
              : form,
          repository: repository,
          onClosed: closed.add,
        );
        await change(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(SheetButton, 'ENREGISTRER'));
        await tester.pump();

        // Pas de `pumpAndSettle` : l'indicateur d'attente tourne.
        Future<void> expectStillOpen(String gesture) async {
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(_window.hitTestable(), findsOneWidget, reason: gesture);
          expect(closed, isEmpty, reason: gesture);
        }

        await tester.tap(_close);
        await expectStillOpen('croix');
        await tester.tap(find.widgetWithText(SheetButton, 'ANNULER'));
        await expectStillOpen('ANNULER');
        await tester.tapAt(const Offset(195, 10));
        await expectStillOpen('voile');
        await tester.binding.handlePopRoute();
        await expectStillOpen('retour');
        await tester.flingFrom(
          tester.getTopLeft(_window) + const Offset(195, 10),
          const Offset(0, 700),
          2000,
        );
        await expectStillOpen('glissement');

        repository.gate.complete(WriteOutcome.synced);
        await tester.pumpAndSettle();
        expect(_window, findsNothing);
        expect(closed, hasLength(1));
      });
    }
  });
}
