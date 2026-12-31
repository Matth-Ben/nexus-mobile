import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_detail_class_row.dart';

/// Couleur d'accent par classe, dupliquée depuis
/// `widgets/character_card.dart::_classThemeColor` (même rationale de
/// duplication que les autres petits mappings de ce dépôt) : seules 3
/// classes ont une teinte dédiée validée par la direction artistique, les
/// autres retombent sur [AppColors.woodLight] (neutre, jamais une couleur
/// inventée).
Color _classAccentColor(String className) => switch (className) {
  'Magicien' => AppColors.accentTeal,
  'Guerrier' => AppColors.accentBrick,
  'Clerc' => AppColors.accentBlue,
  _ => AppColors.woodLight,
};

/// Feuille "Classes & niveaux" de l'onglet "Personnage" (ticket Project #7
/// #340) — ouverte par un tap sur la bulle de niveau ou sur
/// `CharacterClassPillsRow` (même geste, voir leur documentation). Nouveau
/// composant dédié : [CharacterClassChoicesCard] (onglet "Compétences",
/// carte compacte "CHOIX DE CLASSE") n'est volontairement PAS réutilisée ici
/// (incompatible, voir le rapport de la tâche qui a produit ce fichier) —
/// cette feuille liste CHAQUE classe du personnage (multiclassage inclus),
/// avec sa sous-classe/son dé de vie et son niveau, là où la carte
/// "CHOIX DE CLASSE" ne montre que les sous-classes déjà choisies parmi
/// d'autres choix de classe, en `Wrap` compact.
///
/// Seul point d'entrée vers la montée de niveau depuis l'onglet
/// "Personnage" (décision de Matthias du 12/12/2026) : PAS de bouton
/// "+ Ajouter une classe" séparé — le choix d'une nouvelle classe
/// (multiclassage) reste accessible uniquement via le flux existant
/// (`level_up_screen.dart`, qui contient déjà la branche "nouvelle classe vs
/// classe existante", `_buildClassDecision`). [onTapLevelUp] ferme la
/// feuille puis déclenche ce même flux, ciblant `totalLevel + 1` (voir
/// `character_detail_screen.dart::_openLevelUp`).
///
/// [onTapLevelUp] `null` (ticket Project #7 #361, vue partagée/MJ en lecture
/// seule d'un AUTRE joueur) : le bouton "MONTER DE NIVEAU" n'est alors pas
/// rendu du tout (voir `_CharacterClassesSheetContent.build`), jamais affiché
/// désactivé — la feuille reste autrement pleinement fonctionnelle (liste
/// des classes toujours consultable, geste qui l'ouvre toujours actif : lire
/// cette liste n'écrit jamais rien).
Future<void> showCharacterClassesSheet(
  BuildContext context, {
  required CharacterDetail detail,
  required VoidCallback? onTapLevelUp,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _CharacterClassesSheetContent(
      detail: detail,
      onTapLevelUp: onTapLevelUp,
    ),
  );
}

class _CharacterClassesSheetContent extends StatelessWidget {
  const _CharacterClassesSheetContent({
    required this.detail,
    required this.onTapLevelUp,
  });

  final CharacterDetail detail;
  final VoidCallback? onTapLevelUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(color: AppColors.parchmentBg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeaderBar(title: l10n.characterClassesSheetTitle),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  // Avec un bouton, l'écart est celui du [SheetFooter].
                  onTapLevelUp == null ? AppSpacing.sm * 2 : 0,
                ),
                children: [
                  for (final (index, row) in detail.classes.indexed) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.sm),
                    _ClassRow(row: row, l10n: l10n),
                  ],
                ],
              ),
            ),
            if (onTapLevelUp case final onTapLevelUp?)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg + MediaQuery.of(context).padding.bottom,
                ),
                child: SheetFooter(
                  right: SheetButton(
                    label: l10n.characterVitalsCardLevelUpLink,
                    role: SheetButtonRole.primary,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onTapLevelUp();
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.row, required this.l10n});

  final CharacterDetailClassRow row;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final accent = _classAccentColor(row.className);
    final hitDie = row.hitDie;
    final subclassName = row.subclassName;
    final subtitle = [
      ?subclassName,
      if (hitDie != null) l10n.characterClassesSheetHitDieLabel(hitDie),
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: accent, width: 1.5),
            ),
            child: Icon(Icons.shield, size: 18, color: accent),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      row.className,
                      style: AppTypography.body(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (row.isPrimary) _PrimaryBadge(l10n: l10n),
                  ],
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            l10n.characterClassesSheetLevelLabel(row.level),
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryBadge extends StatelessWidget {
  const _PrimaryBadge({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: AppColors.goldStart,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.goldEnd),
      ),
      child: Text(
        l10n.characterClassesSheetPrimaryBadge,
        style: AppTypography.body(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: AppColors.woodDark,
        ),
      ),
    );
  }
}
