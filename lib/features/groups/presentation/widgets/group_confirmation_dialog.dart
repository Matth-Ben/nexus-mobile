import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_dialog.dart';
import '../../../../core/widgets/sheet_footer.dart';

/// Dialogue de confirmation léger (titre + message + "Annuler"/[confirmLabel])
/// du chantier "Système de groupe" (`docs/cahier-des-charges/
/// 12-partage-et-groupes.md` section 2.2) : "Quitter « {nom} » ?"/"Exclure
/// {personnage} du groupe ?" ([destructive] par défaut, même rôle de bouton
/// que "Retirer") et "Régénérer le code d'invitation ?" (`destructive: false`,
/// spec explicite de la tâche : bouton principal, pas destructif). Pure
/// (aucun appel réseau) : l'appelant réalise l'écriture après avoir reçu
/// `true`, même principe que `removeItemFlow`/`onRemoveItem`. Retourne `true`
/// si le joueur confirme, `false`/`null` sinon.
Future<bool?> showGroupConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
  String cancelLabel = 'Annuler',
  bool focusCancelInitially = false,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => SheetDialog(
      content: [
        Text(
          title,
          style: AppTypography.body(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          message,
          style: AppTypography.body(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ],
      footer: SheetFooter(
        left: SheetButton(
          label: cancelLabel,
          role: SheetButtonRole.secondary,
          // Actions destructrices du combat : un appui accidentel sur
          // Entrée n'est jamais une confirmation.
          autofocus: focusCancelInitially,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        right: SheetButton(
          label: confirmLabel,
          role: destructive
              ? SheetButtonRole.destructive
              : SheetButtonRole.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ),
    ),
  );
}
