import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/portrait_url_fetcher.dart';
import '../providers/character_detail_provider.dart';
import '../providers/character_providers.dart';
import 'portrait_crop_screen.dart';

enum _PortraitUploadAction { camera, gallery, url, remove }

/// Ouvre le bottom sheet "changer le portrait" (tap sur le cadre de portrait
/// de la fiche personnage, `character_identity_card.dart`) et orchestre
/// ensuite le flux choisi — voir la spec visuelle de la tâche qui a produit
/// ce fichier pour le détail des 4 lignes possibles.
///
/// Prend [ref] en paramètre explicite (plutôt que de faire de son contenu un
/// `ConsumerWidget`) pour que toute la suite du flux (choix de source,
/// dialogue URL, confirmation de suppression, écran de recadrage) opère sur
/// le [BuildContext] de l'écran appelant, jamais sur celui — éphémère — du
/// bottom sheet lui-même une fois refermé.
Future<void> showPortraitUploadSheet(
  BuildContext context, {
  required WidgetRef ref,
  required String characterId,
  required String? portraitUrl,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final action = await showModalBottomSheet<_PortraitUploadAction>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    builder: (sheetContext) => _PortraitUploadSheetContent(
      l10n: l10n,
      hasPortrait: portraitUrl != null,
    ),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case _PortraitUploadAction.camera:
      await _pickAndCrop(context, characterId, ImageSource.camera);
    case _PortraitUploadAction.gallery:
      await _pickAndCrop(context, characterId, ImageSource.gallery);
    case _PortraitUploadAction.url:
      final bytes = await showPortraitUrlDialog(context);
      if (bytes == null || !context.mounted) return;
      await _pushCropScreen(context, characterId, bytes);
    case _PortraitUploadAction.remove:
      await _confirmAndRemove(context, ref, characterId, portraitUrl!);
  }
}

/// Variante locale de [showPortraitUploadSheet] pour l'assistant de
/// création (le personnage n'existe pas encore) : mêmes sources (caméra,
/// galerie, URL) et même recadrage, mais rien n'est envoyé — renvoie le PNG
/// recadré. `null` : annulé ; `(bytes: null)` : "Retirer le portrait"
/// choisi (proposé seulement si [hasPortrait]).
Future<({Uint8List? bytes})?> pickLocalPortrait(
  BuildContext context, {
  required bool hasPortrait,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final action = await showModalBottomSheet<_PortraitUploadAction>(
    context: context,
    backgroundColor: AppColors.parchmentCard,
    builder: (sheetContext) =>
        _PortraitUploadSheetContent(l10n: l10n, hasPortrait: hasPortrait),
  );
  if (action == null || !context.mounted) return null;

  Uint8List? source;
  switch (action) {
    case _PortraitUploadAction.remove:
      return (bytes: null);
    case _PortraitUploadAction.url:
      source = await showPortraitUrlDialog(context);
    case _PortraitUploadAction.camera:
      source = await _pickImageBytes(ImageSource.camera);
    case _PortraitUploadAction.gallery:
      source = await _pickImageBytes(ImageSource.gallery);
  }
  if (source == null || !context.mounted) return null;

  final imageBytes = source;
  final cropped = await Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      builder: (_) => PortraitCropScreen(imageBytes: imageBytes),
    ),
  );
  return cropped == null ? null : (bytes: cropped);
}

Future<Uint8List?> _pickImageBytes(ImageSource source) async {
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 95,
    );
    return await file?.readAsBytes();
  } catch (_) {
    return null;
  }
}

Future<void> _pickAndCrop(
  BuildContext context,
  String characterId,
  ImageSource source,
) async {
  XFile? file;
  try {
    file = await ImagePicker().pickImage(source: source, imageQuality: 95);
  } catch (_) {
    file = null;
  }
  if (file == null || !context.mounted) return;

  final bytes = await file.readAsBytes();
  if (!context.mounted) return;
  await _pushCropScreen(context, characterId, bytes);
}

Future<void> _pushCropScreen(
  BuildContext context,
  String characterId,
  Uint8List bytes,
) {
  return Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) =>
          PortraitCropScreen(characterId: characterId, imageBytes: bytes),
    ),
  );
}

Future<void> _confirmAndRemove(
  BuildContext context,
  WidgetRef ref,
  String characterId,
  String portraitUrl,
) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showRemovePortraitConfirmationDialog(context);
  if (confirmed != true || !context.mounted) return;

  try {
    await ref
        .read(characterRepositoryProvider)
        .removePortrait(characterId: characterId, portraitUrl: portraitUrl);
    ref.invalidate(characterDetailProvider(characterId));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.portraitUploadSheetRemovedMessage)),
    );
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.portraitUploadSheetRemoveGenericErrorMessage),
      ),
    );
  }
}

class _PortraitUploadSheetContent extends StatelessWidget {
  const _PortraitUploadSheetContent({
    required this.l10n,
    required this.hasPortrait,
  });

  final AppLocalizations l10n;
  final bool hasPortrait;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetActionRow(
            icon: Icons.photo_camera_outlined,
            label: l10n.portraitUploadSheetCameraAction,
            onTap: () =>
                Navigator.of(context).pop(_PortraitUploadAction.camera),
          ),
          const SheetActionDivider(),
          SheetActionRow(
            icon: Icons.image_outlined,
            label: l10n.portraitUploadSheetGalleryAction,
            onTap: () =>
                Navigator.of(context).pop(_PortraitUploadAction.gallery),
          ),
          const SheetActionDivider(),
          SheetActionRow(
            icon: Icons.link,
            label: l10n.portraitUploadSheetUrlAction,
            onTap: () => Navigator.of(context).pop(_PortraitUploadAction.url),
          ),
          if (hasPortrait) ...[
            const SheetActionDivider(),
            SheetActionRow(
              icon: Icons.delete_outline,
              label: l10n.portraitUploadSheetRemoveAction,
              color: AppColors.accentBrick,
              onTap: () =>
                  Navigator.of(context).pop(_PortraitUploadAction.remove),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dialogue "Utiliser une URL" : retourne les octets déjà téléchargés et
/// validés (voir `data/portrait_url_fetcher.dart`) sur succès, `null` si le
/// joueur annule.
Future<Uint8List?> showPortraitUrlDialog(BuildContext context) {
  return showDialog<Uint8List>(
    context: context,
    builder: (context) => const _PortraitUrlDialog(),
  );
}

class _PortraitUrlDialog extends StatefulWidget {
  const _PortraitUrlDialog();

  @override
  State<_PortraitUrlDialog> createState() => _PortraitUrlDialogState();
}

class _PortraitUrlDialogState extends State<_PortraitUrlDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final url = _controller.text.trim();
    if (url.isEmpty || _isLoading) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final bytes = await fetchPortraitBytesFromUrl(url);
      if (!mounted) return;
      Navigator.of(context).pop(bytes);
    } on PortraitUrlFetchFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = failure.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = l10n.portraitUploadSheetUrlDialogGenericError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: AppColors.parchmentCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(
          color: AppColors.woodLight,
          width: AppBorders.card,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.portraitUploadSheetUrlDialogTitle,
              style: AppTypography.body(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              enabled: !_isLoading,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: l10n.portraitUploadSheetUrlDialogHint,
                errorText: _errorText,
              ),
            ),
            SheetFooter(
              left: SheetButton(
                label: l10n.portraitUploadSheetUrlDialogCancelButton,
                role: SheetButtonRole.secondary,
                onPressed: () => Navigator.of(context).pop(),
              ),
              right: SheetButton(
                label: l10n.portraitUploadSheetUrlDialogNextButton,
                role: SheetButtonRole.primary,
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialogue de confirmation "Retirer le portrait ?" — retourne `true` si le
/// joueur confirme, `false`/`null` sinon.
Future<bool?> showRemovePortraitConfirmationDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: AppColors.parchmentCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(
          color: AppColors.woodLight,
          width: AppBorders.card,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.portraitUploadSheetRemoveConfirmationTitle,
              style: AppTypography.body(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            SheetFooter(
              left: SheetButton(
                label: l10n.portraitUploadSheetRemoveConfirmationCancelButton,
                role: SheetButtonRole.secondary,
                onPressed: () => Navigator.of(context).pop(false),
              ),
              right: SheetButton(
                label: l10n.portraitUploadSheetRemoveConfirmationConfirmButton,
                role: SheetButtonRole.destructive,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
