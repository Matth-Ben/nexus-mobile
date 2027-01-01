import 'package:flutter/widgets.dart';

import '../../features/characters/domain/currency_kind.dart';
import 'sheet_choice_chips.dart';

/// Sélecteur de devise à choix exclusif parmi les 5 [CurrencyKind], pour le
/// prix d'un objet (spec du prix d'un objet modifiable, §0/§2). Le libellé est
/// la seule abréviation ([CurrencyKind.unitLabel]) : pas de solde, à la
/// différence des puces de `currency_conversion_sheet.dart`.
class CurrencyPickerChips extends StatelessWidget {
  const CurrencyPickerChips({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Devise sélectionnée.
  final CurrencyKind value;

  final ValueChanged<CurrencyKind> onChanged;

  @override
  Widget build(BuildContext context) => SheetChoiceChips<CurrencyKind>(
    options: [
      for (final currency in CurrencyKind.values)
        SheetChoiceChipOption(value: currency, label: currency.unitLabel),
    ],
    selected: value,
    onSelected: onChanged,
  );
}
