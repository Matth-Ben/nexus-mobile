import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/network/connectivity_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/reveal_error_banner.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/data_export_providers.dart';

/// Ouvre la sheet "Export de mes données" (tuile "Export de mes données" de
/// `presentation/profile_privacy_screen.dart`) — sheet compacte (wrap-content,
/// même famille que `change_password_sheet.dart`) qui génère elle-même le
/// fichier JSON (`DataExportRepository.exportMyData`) et n'appelle
/// `Navigator.pop` qu'une fois celui-ci résolu (même pattern "attend le
/// résultat réseau sur place" que `report_bug_sheet.dart`), en retournant le
/// **chemin du fichier généré** plutôt qu'un simple booléen.
///
/// Split de responsabilité volontaire (spec direction-artistique de la
/// tâche) : cette fonction ouvrante, pas la sheet elle-même, déclenche le
/// partage natif (`share_plus`) puis affiche le `SnackBar` de confirmation —
/// même split que `showReportBugSheet` (SnackBar affiché par l'appelant sur
/// son propre [BuildContext], pas celui — éphémère — de la sheet), étendu
/// ici avec une étape de partage intermédiaire.
Future<void> showExportDataSheet(BuildContext context) async {
  final filePath = await showSheetWindow<String>(
    context,
    // Le voile ne ferme jamais, et le glissement ignorerait `closeEnabled`
    // pendant la génération.
    isDismissible: false,
    enableDrag: false,
    builder: (sheetContext) => const _ExportDataSheetContent(),
  );
  if (filePath == null || !context.mounted) return;

  await SharePlus.instance.share(ShareParams(files: [XFile(filePath)]));
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.profileExportDataGeneratedSnackbar)),
  );
}

class _ExportDataSheetContent extends ConsumerStatefulWidget {
  const _ExportDataSheetContent();

  @override
  ConsumerState<_ExportDataSheetContent> createState() =>
      _ExportDataSheetContentState();
}

class _ExportDataSheetContentState
    extends ConsumerState<_ExportDataSheetContent> {
  final GlobalKey _errorBannerKey = GlobalKey();
  bool _isGenerating = false;
  String? _errorMessage;

  Future<void> _generate() async {
    if (_isGenerating) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    // Vérifié *avant* toute tentative réseau — voir la documentation de
    // `profileExportDataOfflineMessage`. La génération interroge le réseau
    // en direct (jamais le cache local, décision chef de projet), voir la
    // doc de classe de `DataExportRepository.exportMyData`.
    if (!await ref.read(connectivityCheckerProvider).hasConnection()) {
      if (!mounted) return;
      _fail(l10n.profileExportDataOfflineMessage);
      return;
    }

    try {
      final filePath = await ref
          .read(dataExportRepositoryProvider)
          .exportMyData();
      if (!mounted) return;
      Navigator.of(context).pop(filePath);
    } catch (error) {
      // Voir la documentation de `profileExportDataGenericError` : le
      // détail de l'échec n'est jamais affiché tel quel, seulement
      // journalisé pour le diagnostic.
      debugPrint('ExportDataSheet._generate: erreur inattendue: $error');
      if (!mounted) return;
      _fail(l10n.profileExportDataGenericError);
    }
  }

  void _fail(String message) {
    setState(() {
      _isGenerating = false;
      _errorMessage = message;
    });
    revealErrorBanner(_errorBannerKey);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetWindow(
      title: l10n.profileExportDataTitle,
      closeEnabled: !_isGenerating,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_errorMessage != null) ...[
            AlertBanner(key: _errorBannerKey, message: _errorMessage!),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(
            l10n.profileExportDataDescription,
            style: AppTypography.body(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      footer: SheetFooter(
        left: SheetButton(
          label: l10n.profileExportDataCancel,
          role: SheetButtonRole.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        right: SheetButton(
          label: l10n.profileExportDataGenerate,
          role: SheetButtonRole.primary,
          isLoading: _isGenerating,
          onPressed: _generate,
        ),
      ),
    );
  }
}
