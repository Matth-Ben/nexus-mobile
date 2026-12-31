import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/connectivity_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/reveal_error_banner.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/auth_failure.dart';
import '../../../auth/domain/auth_validators.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Ouvre la sheet "Adresse email" (ligne "Email" de
/// `profile_edit_screen.dart`) — même famille que
/// `change_password_sheet.dart` (`Form`, `autovalidateMode:
/// AutovalidateMode.onUserInteraction`), avec un [InfoBanner] permanent
/// (pas un bandeau d'erreur) rappelant que le changement n'est pas
/// immédiat : `Supabase Auth` envoie un e-mail de confirmation à la
/// nouvelle adresse, voir `AuthRepository.updateEmail`.
///
/// [currentEmail] : rappel non éditable affiché sous le champ (`user
/// ?.email`, lu par l'appelant — cette sheet n'a pas besoin d'accéder à
/// `currentUserProvider` elle-même).
Future<void> showChangeEmailSheet(
  BuildContext context, {
  required String currentEmail,
}) async {
  final sent = await showSheetWindow<bool>(
    context,
    // Le voile ne ferme jamais, et le glissement ignorerait `closeEnabled`
    // pendant l'envoi.
    isDismissible: false,
    enableDrag: false,
    builder: (sheetContext) =>
        _ChangeEmailSheetContent(currentEmail: currentEmail),
  );
  if (sent != true || !context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.profileChangeEmailConfirmationSnackbar)),
  );
}

class _ChangeEmailSheetContent extends ConsumerStatefulWidget {
  const _ChangeEmailSheetContent({required this.currentEmail});

  final String currentEmail;

  @override
  ConsumerState<_ChangeEmailSheetContent> createState() =>
      _ChangeEmailSheetContentState();
}

class _ChangeEmailSheetContentState
    extends ConsumerState<_ChangeEmailSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final GlobalKey _errorBannerKey = GlobalKey();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    // Validation locale d'abord — même principe que
    // `change_password_sheet.dart::_submit`.
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    // Vérifié *avant* toute tentative réseau — voir la documentation de
    // `profileChangeEmailOfflineMessage`.
    if (!await ref.read(connectivityCheckerProvider).hasConnection()) {
      if (!mounted) return;
      _fail(l10n.profileChangeEmailOfflineMessage);
      return;
    }

    try {
      await ref
          .read(authRepositoryProvider)
          .updateEmail(newEmail: _emailController.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      _fail(failure.message);
    } catch (error) {
      debugPrint('ChangeEmailSheet._submit: erreur inattendue: $error');
      if (!mounted) return;
      _fail(l10n.profileChangeEmailGenericError);
    }
  }

  void _fail(String message) {
    setState(() {
      _isSaving = false;
      _errorMessage = message;
    });
    revealErrorBanner(_errorBannerKey);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: SheetWindow(
        title: l10n.profileChangeEmailTitle,
        closeEnabled: !_isSaving,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoBanner(
              icon: Icons.mark_email_unread_outlined,
              message: l10n.profileChangeEmailInfoBanner,
            ),
            const SizedBox(height: AppSpacing.md),
            if (_errorMessage != null) ...[
              AlertBanner(key: _errorBannerKey, message: _errorMessage!),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(
              l10n.profileChangeEmailFieldLabel,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.profileChangeEmailHint,
              ),
              validator: (value) => AuthValidators.email(value, l10n),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.profileChangeEmailCurrentAddress(widget.currentEmail),
              style: AppTypography.body(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        footer: SheetFooter(
          left: SheetButton(
            label: l10n.profileChangeEmailCancel,
            role: SheetButtonRole.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          right: SheetButton(
            label: l10n.profileChangeEmailSave,
            role: SheetButtonRole.primary,
            isLoading: _isSaving,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}
