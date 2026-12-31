import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/currency_picker_chips.dart';
import '../../../../core/widgets/numeric_amount_stepper.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../character_creation/domain/gold_amount_formatter.dart';
import '../../domain/currency_kind.dart';
import '../../domain/custom_item_enrichment.dart' show priceOverrideAmountMax;

/// Résultat de [showItemPriceOverrideSheet] : surcharge saisie ([amount]/
/// [currency], `null` ensemble = aucune surcharge), ou retrait via le lien
/// « Retirer la surcharge » ([removedViaLink], voir sa documentation).
class ItemPriceOverrideResult {
  const ItemPriceOverrideResult({
    required this.amount,
    required this.currency,
    this.removedViaLink = false,
  });

  final num? amount;
  final CurrencyKind? currency;

  /// `true` : résultat produit par le lien « Retirer la surcharge » (§2d) —
  /// l'appelant affiche alors `itemPriceOverrideRemovedSnack` (aucun
  /// snackbar sinon : la fermeture de la sheet après « Enregistrer » suffit
  /// comme confirmation visuelle, même principe que les autres réglages
  /// d'état de cet onglet).
  final bool removedViaLink;
}

/// Ouvre la sheet autonome de surcharge de prix d'un objet du **catalogue**
/// (spec du prix d'un objet modifiable, §2b/§2d) — ouverte par la nouvelle
/// action « Modifier » de `item_action_sheet.dart` (`onEditItemPrice`),
/// jamais pour un objet personnalisé (son prix se fixe dans
/// `custom_item_form_sheet.dart`, §2a). Ne permet jamais de modifier la
/// quantité (hors périmètre).
///
/// [officialPriceAmount] (en or, `CharacterInventoryItem.costAmount`) :
/// rappelé en légende s'il est connu ; `null` (objet magique sans coût
/// officiel) n'affiche aucune légende. [initialAmount]/[initialCurrency] :
/// surcharge déjà posée (`null` : champ vide/à 0 — jamais le prix officiel
/// pré-converti, aucune règle de conversion fiable d'un montant décimal en
/// or vers un entier dans une autre devise).
Future<ItemPriceOverrideResult?> showItemPriceOverrideSheet(
  BuildContext context, {
  required String itemName,
  double? officialPriceAmount,
  num? initialAmount,
  CurrencyKind? initialCurrency,
}) {
  return showSheetWindow<ItemPriceOverrideResult>(
    context,
    builder: (context) => _ItemPriceOverrideSheetContent(
      itemName: itemName,
      officialPriceAmount: officialPriceAmount,
      initialAmount: initialAmount,
      initialCurrency: initialCurrency,
    ),
  );
}

class _ItemPriceOverrideSheetContent extends StatefulWidget {
  const _ItemPriceOverrideSheetContent({
    required this.itemName,
    required this.officialPriceAmount,
    required this.initialAmount,
    required this.initialCurrency,
  });

  final String itemName;
  final double? officialPriceAmount;
  final num? initialAmount;
  final CurrencyKind? initialCurrency;

  @override
  State<_ItemPriceOverrideSheetContent> createState() =>
      _ItemPriceOverrideSheetContentState();
}

class _ItemPriceOverrideSheetContentState
    extends State<_ItemPriceOverrideSheetContent> {
  late int _amount = (widget.initialAmount ?? 0).round().clamp(
    0,
    priceOverrideAmountMax,
  );
  late CurrencyKind _currency = widget.initialCurrency ?? CurrencyKind.gold;

  /// Une surcharge existe déjà : affiche le lien « Retirer la surcharge »
  /// (§2d).
  bool get _hasExistingOverride => widget.initialAmount != null;

  void _save() {
    Navigator.of(context).pop(
      ItemPriceOverrideResult(
        amount: _amount > 0 ? _amount : null,
        currency: _amount > 0 ? _currency : null,
      ),
    );
  }

  void _removeOverride() {
    Navigator.of(context).pop(
      const ItemPriceOverrideResult(
        amount: null,
        currency: null,
        removedViaLink: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final official = widget.officialPriceAmount;

    return SheetWindow(
      title: l10n.itemPriceOverrideSheetTitle(widget.itemName),
      subtitle: official == null
          ? null
          : l10n.itemPriceOverrideOfficialCaption(
              l10n.itemPriceValue(
                GoldAmountFormatter.format(official),
                CurrencyKind.gold.unitLabel,
              ),
            ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: NumericAmountStepper(
              value: _amount,
              max: priceOverrideAmountMax,
              autofocus: true,
              fieldLabel: l10n.customItemPriceSectionLabel,
              decrementLabel: l10n.numericAmountDecreaseLabel,
              incrementLabel: l10n.numericAmountIncreaseLabel,
              onChanged: (value) => setState(() => _amount = value),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          CurrencyPickerChips(
            value: _currency,
            onChanged: (value) => setState(() => _currency = value),
          ),
        ],
      ),
      footer: SheetFooter(
        left: SheetButton(
          label: l10n.currencyAdjustmentSheetCancelButton,
          role: SheetButtonRole.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        right: SheetButton(
          label: l10n.itemPriceOverrideSaveButton,
          role: SheetButtonRole.primary,
          onPressed: _save,
        ),
        caption: _hasExistingOverride
            ? SheetFooterLink(
                label: l10n.itemPriceOverrideRemoveLink,
                icon: Icons.remove_circle_outline,
                onPressed: _removeOverride,
              )
            : null,
      ),
    );
  }
}
