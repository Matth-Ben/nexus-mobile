import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/tile_surface.dart';

/// Ligne « libellé + interrupteur » d'au moins 56 dp, interrupteur au style de
/// l'app (piste bois, pastille parchemin, contour `woodDark`). [onChanged]
/// `null` : désactivée (libellé et interrupteur estompés).
///
/// Extraite telle quelle de `custom_item_form_sheet.dart` (`_SwitchRow`) pour
/// être partagée avec le choix d'objet d'une infusion (ticket Nexus #379,
/// spec direction-artistique, même rendu).
class LabeledSwitchRow extends StatelessWidget {
  const LabeledSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;
    const disabledAlpha = 0.5;
    final surface = TileSurface.of(context);
    // `Material` transparent : le fond parchemin de la feuille est un
    // `DecoratedBox`, qui masquerait l'encre du `ListTile`.
    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            label,
            style: AppTypography.body(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: disabled ? AppColors.textMuted : AppColors.textPrimary,
            ),
          ),
          value: value,
          onChanged: onChanged,
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? surface.withValues(alpha: disabledAlpha)
                : surface,
          ),
          trackColor: WidgetStateProperty.resolveWith((states) {
            final base = value ? AppColors.woodMedium : AppColors.woodLight;
            return states.contains(WidgetState.disabled)
                ? base.withValues(alpha: disabledAlpha)
                : base;
          }),
          trackOutlineColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? AppColors.woodDark.withValues(alpha: disabledAlpha)
                : AppColors.woodDark,
          ),
        ),
      ),
    );
  }
}
