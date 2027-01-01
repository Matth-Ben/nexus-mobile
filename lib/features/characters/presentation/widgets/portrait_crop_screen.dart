import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/system_bars.dart';
import '../../../../core/widgets/wood_back_header.dart';
import '../../../../core/widgets/wood_header_surface.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_failure.dart';
import '../providers/character_detail_provider.dart';
import '../providers/character_providers.dart';
import '../character_failure_l10n.dart';

/// Écran de recadrage de portrait, poussé après le choix d'une image
/// (caméra/galerie/URL) par `portrait_upload_sheet.dart`. Plein écran (pas un
/// bottom sheet) : le pan/zoom de l'image ne cohabite pas bien avec un sheet
/// — voir la spec visuelle de la tâche qui a produit ce fichier.
///
/// Recadrage carré uniquement : le cadre 280×280 est lui-même la zone
/// manipulable (`InteractiveViewer` clippé à sa taille), plutôt qu'un plus
/// grand aperçu avec une "fenêtre" carrée découpée dedans — capturer
/// exactement ce viewport clippé via `RenderRepaintBoundary.toImage()`
/// donne directement une image déjà carrée, sans calcul manuel de rectangle
/// de recadrage face à la matrice de transformation de l'`InteractiveViewer`.
class PortraitCropScreen extends ConsumerStatefulWidget {
  const PortraitCropScreen({
    this.characterId,
    required this.imageBytes,
    super.key,
  });

  /// Personnage dont le portrait est envoyé à la validation. `null` : mode
  /// local (assistant de création, le personnage n'existe pas encore) —
  /// l'écran se referme alors en renvoyant le PNG recadré (`Uint8List`)
  /// sans rien envoyer.
  final String? characterId;
  final Uint8List imageBytes;

  @override
  ConsumerState<PortraitCropScreen> createState() => _PortraitCropScreenState();
}

class _PortraitCropScreenState extends ConsumerState<PortraitCropScreen> {
  static const double _frameSize = 280;

  final GlobalKey _boundaryKey = GlobalKey();

  bool _isUploading = false;
  String? _errorMessage;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      final boundary =
          _boundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final pixelRatio = MediaQuery.of(context).devicePixelRatio;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        // Géré directement ici plutôt que par un `throw CharacterFailure` +
        // `catch` ci-dessous (chantier "traduction de l'app" Phase B) :
        // évite d'embarquer un message déjà localisé dans une exception du
        // domaine, qui n'a normalement accès à aucun `BuildContext`.
        if (!mounted) return;
        setState(() {
          _isUploading = false;
          _errorMessage = l10n.portraitCropScreenPrepareImageErrorMessage;
        });
        return;
      }

      final pngBytes = byteData.buffer.asUint8List();
      final characterId = widget.characterId;
      if (characterId == null) {
        if (!mounted) return;
        Navigator.of(context).pop(pngBytes);
        return;
      }

      await ref
          .read(characterRepositoryProvider)
          .uploadPortrait(characterId: characterId, bytes: pngBytes);
      ref.invalidate(characterDetailProvider(characterId));

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on CharacterFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _errorMessage = failure.localized(context);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _errorMessage = l10n.portraitCropScreenGenericErrorMessage;
      });
    }
  }

  void _cancel() {
    if (_isUploading) return;
    // `pop()` sans résultat plutôt que `pop(false)` : en mode local
    // (`characterId == null`), la route est typée `Uint8List` — y renvoyer
    // un `bool` levait une erreur de type et l'écran ne se fermait jamais.
    // `null` vaut "annulé" pour les deux appelants.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Même rationale que les sheets de profil
    // (`change_password_sheet.dart`/`change_email_sheet.dart`/
    // `edit_display_name_sheet.dart`) et leur copie
    // `AvatarCropScreen` : seul garde-fou qui couvre le geste retour
    // Android, chemin entièrement distinct du bouton retour visible
    // (`WoodBackHeader`/`_cancel`, déjà gardé par `_isUploading`).
    return PopScope(
      canPop: !_isUploading,
      child: Scaffold(
        body: WoodHeaderColumn(
          children: [
            WoodBackHeader(
              title: l10n.portraitCropScreenTitle,
              onBack: _cancel,
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.woodDark.withValues(alpha: 0.55),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: _frameSize,
                        height: _frameSize,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.woodLight,
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.woodDark,
                              blurRadius: 0,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRect(
                          child: RepaintBoundary(
                            key: _boundaryKey,
                            child: InteractiveViewer(
                              minScale: 1,
                              maxScale: 4,
                              child: Image.memory(
                                widget.imageBytes,
                                width: _frameSize,
                                height: _frameSize,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.portraitCropScreenInstructions,
                        style: AppTypography.body(
                          fontSize: 12,
                          color: AppColors.textOnWoodMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg)
                  .aboveNavigationBar(context),
              child: Column(
                children: [
                  if (_errorMessage != null) ...[
                    AlertBanner(message: _errorMessage!),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: l10n.portraitCropScreenCancelButton,
                          surface: SecondaryButtonSurface.parchment,
                          onPressed: _isUploading ? null : _cancel,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: PrimaryButton(
                          label: l10n.portraitCropScreenSaveButton,
                          isLoading: _isUploading,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
