import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/tile_surface.dart';

/// Ligne de liste sélectionnable à choix exclusif, combinant les composants
/// "Case à cocher / élément de liste sélectionnable" et "Bouton radio" de
/// `docs/cahier-des-charges/10-design-system.md` section 4 : fond
/// [TileSurface], bordure `wood.light` normale à l'état non sélectionné,
/// bordure `gold-end` mise en avant à l'état sélectionné, bouton radio à
/// droite.
///
/// Composant partagé (`core/widgets/`) : réutilisé par les choix mutuellement
/// exclusifs de l'assistant de création (race, sous-race, et plus tard
/// classe, historique, méthode de génération des caractéristiques...).
class SelectableOptionTile extends StatelessWidget {
  const SelectableOptionTile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.selectedDetail,
    this.subtitleMaxLines = 1,
    this.onInfo,
    this.infoTooltip = 'Informations',
    this.enabled = true,
    this.titleBadge,
    super.key,
  });

  final String title;

  /// Ligne de résumé optionnelle affichée sous [title], quel que soit l'état
  /// de sélection.
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  /// Icône/illustration à gauche de la ligne, ex. un badge coloré.
  final Widget? leading;

  /// Contenu additionnel affiché sous [subtitle], uniquement quand [selected]
  /// vaut `true` (ex. l'aptitude d'un historique à l'étape 3/9 de l'assistant
  /// de création, maquette `04_étape_3_historique.png` : seule la ligne
  /// sélectionnée affiche "Aptitude : ..."). `null` par défaut : les usages
  /// existants (race, sous-race, classe) ne le fournissent pas et n'affichent
  /// donc rien de plus qu'avant.
  final String? selectedDetail;

  /// Nombre maximal de lignes de [subtitle] (1 par défaut, tronqué par une
  /// ellipse). `null` : pas de troncature, la tuile s'agrandit.
  final int? subtitleMaxLines;

  /// Affiche un bouton ⓘ (icône seule) à gauche du bouton radio, qui ouvre
  /// le détail de l'option sans la sélectionner — permet de garder une tuile
  /// de hauteur fixe au lieu de l'agrandir à la sélection (demande
  /// utilisateur, 2026-09-24). `null` : pas de bouton.
  final VoidCallback? onInfo;

  /// Libellé d'accessibilité du bouton ⓘ.
  final String infoTooltip;

  /// `false` estompe la tuile (`Opacity` à 0.45, même valeur que
  /// `CheckableOptionTile.enabled`) et désactive l'interaction ([onTap]/
  /// [onInfo] ignorés même fournis) — ajouté pour l'étape 1/9 "Race" (chantier
  /// "différenciation 2014/2024 pour les races", 24/10/2026) : masquage du
  /// Demi-elfe (et toute race sans équivalent 2024) en édition 2024, voir
  /// `presentation/race_step_screen.dart`. [subtitle] reste affiché tel
  /// quel : c'est l'appelant qui y place le message d'indisponibilité
  /// plutôt que d'ajouter un second champ dédié à ce composant partagé.
  /// `true` par défaut : comportement inchangé pour tous les usages
  /// existants (race, sous-race, lignée).
  final bool enabled;

  /// Pastille informative (non interactive) affichée sous [title], ex. une
  /// étiquette de don (P13). `null` : rien de plus qu'avant.
  final Widget? titleBadge;

  @override
  Widget build(BuildContext context) {
    // Grande police (D192) : à x2,0 ou x3,0 sur 320 dp, une ligne coupée par
    // une ellipse rend l'information illisible ; la tuile s'agrandit à la place.
    final largeFont = AppTypography.isLargeText(context);
    final maxLines = largeFont ? null : subtitleMaxLines;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: TileSurface.of(context),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: selected ? AppColors.goldEnd : AppColors.woodLight,
                width: selected ? AppBorders.cardEmphasis : AppBorders.card,
              ),
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.body(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (titleBadge != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(children: [titleBadge!]),
                      ],
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: maxLines,
                          overflow: maxLines == null
                              ? TextOverflow.clip
                              : TextOverflow.ellipsis,
                          style: AppTypography.body(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      if (selected && selectedDetail != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          selectedDetail!,
                          style: AppTypography.body(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onInfo != null)
                  IconButton(
                    tooltip: infoTooltip,
                    onPressed: enabled ? onInfo : null,
                    icon: const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  const SizedBox(width: AppSpacing.sm),
                _RadioIndicator(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton radio 20×20px du design système : bordure `wood.light` neutre à
/// l'état non sélectionné ; fond `gold-end` + bordure `wood.dark` + coche
/// blanche centrée à l'état sélectionné.
class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.goldEnd : Colors.transparent,
        border: Border.all(
          color: selected ? AppColors.woodDark : AppColors.woodLight,
          width: 2,
        ),
      ),
      child: selected
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }
}
