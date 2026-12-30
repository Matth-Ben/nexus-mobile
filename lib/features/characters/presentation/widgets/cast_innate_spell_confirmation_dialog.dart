import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_dialog.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_spell_entry.dart';

/// Dialogue de confirmation avant de lancer un sort inné à charge limitée
/// (`InnateSpellUsage.isLimited`, niveau >= 1) — décision utilisateur du
/// 09/10/2026 : jamais affichée pour un sort mineur inné à volonté (niveau 0)
/// ni pour un sort ordinaire (emplacement classique), ces deux cas restent
/// inchangés. Les deux points d'entrée sont `spell_action_sheet.dart
/// ::castSpellFlow` (route innée seule) et `spell_info_panel.dart
/// ::showSpellInfoPanel` (bouton "Lancer (sort inné)" d'un sort à double
/// route, D43).
///
/// Rôle principal (pas destructif) : lancer un sort n'est pas une perte de
/// donnée irréversible, contrairement à quitter un groupe/abandonner une
/// création. Retourne `true` si le joueur confirme, `false`/`null` sinon.
Future<bool?> showCastInnateSpellConfirmationDialog(
  BuildContext context, {
  required CharacterSpellEntry spell,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return SheetDialog(
        content: [
          Text(
            l10n.castInnateSpellConfirmationDialogTitle(spell.name),
            style: AppTypography.body(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.castInnateSpellConfirmationDialogMessage,
            style: AppTypography.body(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        footer: SheetFooter(
          left: SheetButton(
            label: l10n.castInnateSpellConfirmationDialogCancelButton,
            role: SheetButtonRole.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          right: SheetButton(
            label: l10n.castInnateSpellConfirmationDialogCastButton,
            role: SheetButtonRole.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      );
    },
  );
}
