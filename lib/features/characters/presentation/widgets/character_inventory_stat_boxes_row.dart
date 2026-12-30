import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/currency_kind.dart';
import '../../domain/inventory_stat_box.dart';

/// Callback de tap sur une stat box de monnaie — ouvre la sheet d'ajustement
/// de cette monnaie, voir
/// `character_inventory_tab_body.dart`/`currency_adjustment_sheet.dart`.
typedef AdjustCurrencyTapCallback = void Function(CurrencyKind currency);

/// Rendu des boxes d'une [CharacterInventoryStatBoxesRow], propre à chacun des
/// deux écrans qui la partagent.
enum InventoryStatBoxStyle {
  /// Onglet « Sac » de la fiche (`V3Sac.dc.html:29-42`) : [StatTile] (nom de
  /// la monnaie au-dessus du montant), écart [AppSpacing.statTileGap], trois
  /// tuiles par rangée au plus, chaque rangée étirée sur toute la largeur
  /// (4 tuiles : 2 + 2, 5 : 3 + 2).
  sheetTile,

  /// Butin de groupe : rendu antérieur à la Fiche V3, conservé tel quel. Seuls
  /// l'ordre montant puis unité et le rayon de 5 ([AppRadius.md]) viennent de
  /// sa planche (`GroupeButin.dc.html:43-54`) ; ses écarts à la planche, dont
  /// l'écart entre boxes ([AppSpacing.sm]), sont notés D415.
  groupTreasure,
}

/// Rangée de "stat boxes" en tête de l'onglet "Inventaire" — voir
/// `domain/inventory_stat_boxes_resolver.dart` pour leur construction.
///
/// Composant partagé avec le Butin de groupe (`group_treasure_tab_body.dart`),
/// dont le rendu, l'écart et la répartition dépendent de [style] : planche V3
/// pour le Sac ([InventoryStatBoxStyle.sheetTile]), rendu antérieur à la Fiche
/// V3 conservé tel quel pour le butin (ticket Project #7 #416, dette D415).
///
/// Répartition du butin : [boxes] compte 5 entrées, une par monnaie. Trois
/// paliers, mesurés via [LayoutBuilder] à chaque rendu (jamais figés par le
/// nombre de boxes seul : la largeur d'écran disponible décide) :
/// 1. **Étirée (1 ligne)** : si toutes les boxes tiennent à largeur fixe
///    ([_boxWidth]) sur une seule ligne (écran large), chaque box est étirée à
///    parts égales pour occuper toute la largeur disponible plutôt que de
///    laisser un espace vide à droite (`Row`+`Expanded`).
/// 2. **Grille (2 lignes)** : sinon, si la ligne la plus large de la grille
///    (la première, `ceil(N/2)` boxes) tient à largeur fixe sur l'écran
///    courant : deux lignes équilibrées dans l'ordre canonique (PP, PO, PE,
///    PA, PC) — ligne 1 = les `ceil(N/2)` premières boxes, ligne 2 = les
///    `floor(N/2)` suivantes (N=5 -> 3+2).
///    Un simple découpage en deux lignes égales, jamais un `Wrap` à
///    remplissage glouton (qui ne garantirait pas cet équilibre). Chaque box
///    garde sa largeur fixe ([_boxWidth], jamais étirée indépendamment par
///    ligne : les tailles de box resteraient sinon différentes entre les
///    deux lignes).
/// 3. **Défilante (filet de sécurité)** : sinon (même la grille ne tient pas
///    sur un écran anormalement étroit), retombe sur le défilement horizontal
///    à largeur fixe d'origine (`SingleChildScrollView`), seul moyen de rester
///    utilisable sans rogner aucune box.
///
/// Chaque box est cliquable ([onTapCurrency]) — voir la spec visuelle du
/// Flux 2 "Ajustement de monnaie". [onTapCurrency] `null` désactive le tap sur
/// toutes les boxes (verrou `actionsDisabled` de tout l'onglet) sans changer
/// leur rendu au repos.
class CharacterInventoryStatBoxesRow extends StatelessWidget {
  const CharacterInventoryStatBoxesRow({
    required this.boxes,
    this.style = InventoryStatBoxStyle.sheetTile,
    this.onTapCurrency,
    super.key,
  });

  final List<InventoryStatBox> boxes;
  final InventoryStatBoxStyle style;
  final AdjustCurrencyTapCallback? onTapCurrency;

  static const double _boxWidth = 76;

  /// Tuiles par rangée au plus dans le Sac.
  static const int _maxTilesPerRow = 3;

  /// Écart entre deux boxes et entre les deux lignes de la grille.
  double get _gap => switch (style) {
    InventoryStatBoxStyle.sheetTile => AppSpacing.statTileGap,
    InventoryStatBoxStyle.groupTreasure => AppSpacing.sm,
  };

  /// Largeur fixe d'une ligne de [count] boxes ([_boxWidth] chacune,
  /// séparées de [_gap]).
  double _rowWidth(int count) => count * _boxWidth + (count - 1) * _gap;

  Widget _box(InventoryStatBox box, {double? width}) => switch (style) {
    InventoryStatBoxStyle.sheetTile => _SheetTileBox(
      box: box,
      onTapCurrency: onTapCurrency,
    ),
    InventoryStatBoxStyle.groupTreasure => _GroupTreasureBox(
      box: box,
      onTapCurrency: onTapCurrency,
      width: width,
    ),
  };

  Widget _fixedRow(List<InventoryStatBox> rowBoxes) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        for (var i = 0; i < rowBoxes.length; i++) ...[
          if (i > 0) SizedBox(width: _gap),
          _box(rowBoxes[i], width: _boxWidth),
        ],
      ],
    );
  }

  Widget _stretchedRow(List<InventoryStatBox> rowBoxes) => Row(
    spacing: _gap,
    children: [for (final box in rowBoxes) Expanded(child: _box(box))],
  );

  @override
  Widget build(BuildContext context) {
    if (style == InventoryStatBoxStyle.sheetTile) {
      if (boxes.length <= _maxTilesPerRow) return _stretchedRow(boxes);
      final firstRowCount = (boxes.length / 2).ceil();
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          _stretchedRow(boxes.sublist(0, firstRowCount)),
          _stretchedRow(boxes.sublist(firstRowCount)),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        // Palier 1 : étirée (1 ligne).
        if (boxes.isNotEmpty &&
            _rowWidth(boxes.length) <= constraints.maxWidth) {
          return Row(
            children: [
              for (var i = 0; i < boxes.length; i++) ...[
                if (i > 0) SizedBox(width: _gap),
                Expanded(child: _box(boxes[i])),
              ],
            ],
          );
        }

        // Palier 2 : grille (2 lignes équilibrées).
        final firstRowCount = (boxes.length / 2).ceil();
        if (_rowWidth(firstRowCount) <= constraints.maxWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _fixedRow(boxes.sublist(0, firstRowCount)),
              SizedBox(height: _gap),
              _fixedRow(boxes.sublist(firstRowCount)),
            ],
          );
        }

        // Palier 3 : défilante (filet de sécurité).
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _fixedRow(boxes),
        );
      },
    );
  }
}

/// Box de [InventoryStatBoxStyle.sheetTile].
class _SheetTileBox extends StatelessWidget {
  const _SheetTileBox({required this.box, required this.onTapCurrency});

  final InventoryStatBox box;
  final AdjustCurrencyTapCallback? onTapCurrency;

  @override
  Widget build(BuildContext context) {
    final currency = box.currency;
    final handler = onTapCurrency;

    // L'or, monnaie de référence en 5e, porte seul l'emphase dorée. Montant en
    // or (`V3Sac.dc.html:32`) : dérogation AA assumée (~2,4:1), décision A de
    // Matthias du 29/12/2026 (dette D405), voir [StatTileVariant.emphasized].
    // Toute la tuile (44 de haut) est la zone de tap.
    return StatTile(
      label: AppLocalizations.of(context)!
          .characterInventoryCurrencyTileLabel(currency.code),
      value: box.value,
      variant: currency == CurrencyKind.gold
          ? StatTileVariant.emphasized
          : StatTileVariant.standard,
      onTap: handler == null ? null : () => handler(currency),
    );
  }
}

/// Box de [InventoryStatBoxStyle.groupTreasure].
class _GroupTreasureBox extends StatelessWidget {
  const _GroupTreasureBox({
    required this.box,
    required this.onTapCurrency,
    this.width,
  });

  final InventoryStatBox box;
  final AdjustCurrencyTapCallback? onTapCurrency;

  /// Largeur fixe imposée uniquement pour la variante défilante (voir
  /// [CharacterInventoryStatBoxesRow.build]) — `null` dans la variante
  /// étirée : la contrainte de largeur tendue imposée par l'[Expanded]
  /// parent fait déjà foi.
  final double? width;

  @override
  Widget build(BuildContext context) {
    // Seule la box "PO" (pièces d'or) reprend la bordure dorée d'emphase de
    // la maquette : l'or est la monnaie de référence en 5e (les autres
    // monnaies s'y convertissent), donc la seule à toujours apparaître à la
    // même position — les autres boxes peuvent se décaler selon que
    // platine/électrum sont affichées (voir le resolver), une emphase basée
    // sur la position (ex. "toujours la 1re box") n'aurait donc pas de sens
    // stable.
    final emphasized = box.unit == 'PO';

    final content = Container(
      width: width,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: emphasized ? AppColors.goldEnd : AppColors.woodLight,
          width: emphasized ? AppBorders.cardEmphasis : AppBorders.card,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            box.value,
            // Toujours `textPrimary`, jamais `AppColors.goldEnd` : la
            // maquette affiche le montant de la box "PO" dans un ton doré,
            // mais reproduire cette couleur en texte sur `parchmentCard`
            // recréerait exactement le défaut de contraste (~2,4:1, sous le
            // seuil AA 4,5:1) déjà trouvé et corrigé sur l'onglet
            // Compétences (voir `character_skills_card.dart`/
            // `character_spells_section.dart::_SpellSlotDots`) — la bordure
            // dorée ci-dessus suffit à porter l'emphase visuelle sans
            // dégrader la lisibilité du montant.
            style: AppTypography.body(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            box.unit,
            style: AppTypography.body(
              // Plancher d'accessibilité strict du design système (section
              // 7), même règle que `character_radial_vitals_hub.dart`.
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );

    // `InkWell` enveloppe tout le `Container` (76px de large au minimum,
    // potentiellement plus dans la variante étirée) plutôt que seulement son
    // texte, pour une zone de tap ≥44×44 conforme (consigne d'accessibilité
    // explicite de la tâche) — seule la hauteur (déterminée par son contenu)
    // doit être vérifiée en pratique, mais l'enveloppe complète est de toute
    // façon la seule façon de couvrir toute la surface visuelle cliquable.
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTapCurrency != null
            ? () => onTapCurrency!(box.currency)
            : null,
        child: content,
      ),
    );
  }
}
