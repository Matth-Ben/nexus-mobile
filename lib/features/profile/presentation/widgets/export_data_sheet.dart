import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/network/connectivity_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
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
  final filePath = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // Même rationale que `report_bug_sheet.dart`/`change_password_sheet.dart` :
    // ne se ferme que via ses propres boutons, jamais par le voile/le swipe/
    // le geste retour Android, qui contourneraient `closeEnabled:
    // !_isGenerating` pendant la génération.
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
      setState(() {
        _isGenerating = false;
        _errorMessage = l10n.profileExportDataOfflineMessage;
      });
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
      setState(() {
        _isGenerating = false;
        _errorMessage = l10n.profileExportDataGenericError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Voir `change_password_sheet.dart` pour le rationale complet de ce
    // `PopScope` (seul garde-fou qui couvre le geste retour Android, chemin
    // entièrement distinct du voile/du drag bloqués par
    // `isDismissible`/`enableDrag` de `showExportDataSheet`).
    return PopScope(
      canPop: !_isGenerating,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ConstrainedBox(
            // Plafonne la hauteur de la sheet pour le contenu long (erreur +
            // texte agrandi, voir `10-design-system.md` section 7) : au-delà,
            // c'est la zone défilante ajoutée ci-dessous qui absorbe le
            // débordement plutôt que l'écran.
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            child: DecoratedBox(
              decoration: const BoxDecoration(color: AppColors.parchmentBg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheetHeaderBar(
                    title: l10n.profileExportDataTitle,
                    closeEnabled: !_isGenerating,
                  ),
                  Flexible(
                    // `SingleChildScrollView` n'a pas de paramètre
                    // `shrinkWrap` (contrairement à `ListView`) : il n'en a
                    // pas besoin — avec les contraintes lâches que lui donne
                    // ce `Flexible`, il épouse déjà la hauteur de son
                    // contenu, et ne défile que si le contenu dépasse
                    // l'espace laissé par le `ConstrainedBox` ci-dessus.
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.lg,
                          AppSpacing.lg,
                          0,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_errorMessage != null) ...[
                              AlertBanner(message: _errorMessage!),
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
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
