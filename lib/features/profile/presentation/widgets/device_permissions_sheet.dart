import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';

/// Ouvre la sheet "Gestion des autorisations appareil" (tuile éponyme de
/// `presentation/profile_privacy_screen.dart`) — sheet compacte (wrap-content,
/// même gabarit que `export_data_sheet.dart`), texte **statique** : décision
/// chef de projet, cette sheet ne lit jamais l'état réel des permissions
/// caméra/galerie (aucune dépendance `permission_handler`, package plus
/// lourd et inutile ici — voir le commentaire de la dépendance `app_settings`
/// dans `pubspec.yaml`).
///
/// Action 100% locale (`AppSettings.openAppSettings`, ouvre les réglages
/// système de l'app) : aucun état d'erreur/hors-ligne, contrairement à
/// `export_data_sheet.dart`/`profile_delete_account_screen.dart` (l'ancienne
/// `delete_account_sheet.dart`, remplacée par cet écran dédié lors du
/// recettage direction-artistique du 13/09/2026) — la sheet reste librement
/// fermable (voile/geste retour/`X`), aucun appel réseau à protéger.
Future<void> showDevicePermissionsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => const _DevicePermissionsSheetContent(),
  );
}

class _DevicePermissionsSheetContent extends StatelessWidget {
  const _DevicePermissionsSheetContent();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.parchmentBg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeaderBar(title: l10n.profileDevicePermissionsTitle),
            // `Flexible` + défilement : la barre de tête grandit avec un texte
            // agrandi dans les réglages du téléphone, le corps ne doit alors
            // jamais déborder du panneau sur petit écran (même principe que
            // `step_help_sheet.dart`). Sans effet tant que tout tient.
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: Text(
                        l10n.profileDevicePermissionsBody,
                        style: AppTypography.body(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: SheetFooter(
                        right: SheetButton(
                          label: l10n.profileDevicePermissionsOpenSettings,
                          role: SheetButtonRole.primary,
                          onPressed: () => AppSettings.openAppSettings(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
