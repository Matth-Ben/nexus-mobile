import '../domain/currency_kind.dart';

/// Une "stat box" de la rangée en tête de l'onglet "Inventaire" (montant de
/// monnaie) — voir
/// `domain/inventory_stat_boxes_resolver.dart` pour leur construction et
/// `presentation/widgets/character_inventory_stat_boxes_row.dart` pour leur
/// rendu.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `CharacterSpellEntry`/`CharacterInventoryItem` : donnée en lecture seule
/// déjà entièrement formatée par l'appelant, affichée telle quelle.
class InventoryStatBox {
  const InventoryStatBox({
    required this.value,
    required this.unit,
    required this.currency,
  });

  /// Montant déjà formaté (un entier de pièces), affiché en gros dans la box.
  final String value;

  /// Unité courte ("PO"/"PP"/"PE"/"PA"/"PC"), affichée en petit sous [value]
  /// dans le butin de groupe. L'onglet Sac écrit le nom de [currency] en
  /// entier (« PIÈCES D'OR »).
  final String unit;

  /// Monnaie représentée par cette box, transmise au toucher (Flux « Ajuster
  /// la monnaie »).
  final CurrencyKind currency;
}
