import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../auth/domain/auth_failure.dart';
import '../../../auth/domain/auth_validators.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Ouvre la sheet "Mot de passe" (ligne "Mot de passe" de
/// `profile_edit_screen.dart`) — même famille autoportante que
/// `edit_display_name_sheet.dart`, mais avec un vrai `Form`
/// (`autovalidateMode: AutovalidateMode.onUserInteraction`, comme
/// `login_screen.dart`) plutôt que le pattern "bandeau-only" des autres
/// sheets : deux champs mot de passe/confirmation, validés localement avant
/// tout appel réseau.
///
/// Aucune redemande du mot de passe actuel — voir
/// `AuthRepository.updatePassword`, la session déjà valide suffit.
Future<void> showChangePasswordSheet(BuildContext context) async {
  final saved = await showSheetWindow<bool>(
    context,
    // Le voile ne ferme jamais, et le glissement ignorerait `closeEnabled`
    // pendant l'enregistrement.
    isDismissible: false,
    enableDrag: false,
    builder: (sheetContext) => const _ChangePasswordSheetContent(),
  );
  if (saved != true || !context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.profileChangePasswordUpdatedSnackbar)),
  );
}

class _ChangePasswordSheetContent extends ConsumerStatefulWidget {
  const _ChangePasswordSheetContent();

  @override
  ConsumerState<_ChangePasswordSheetContent> createState() =>
      _ChangePasswordSheetContentState();
}

class _ChangePasswordSheetContentState
    extends ConsumerState<_ChangePasswordSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final GlobalKey _errorBannerKey = GlobalKey();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    // Validation locale d'abord : en cas de champ vide/trop court/non
    // confirmé, on ne contacte jamais Supabase — même principe que
    // `login_screen.dart::_submit`.
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    // Vérifié *avant* toute tentative réseau — voir la documentation de
    // `profileChangePasswordOfflineMessage`.
    if (!await ref.read(connectivityCheckerProvider).hasConnection()) {
      if (!mounted) return;
      _fail(l10n.profileChangePasswordOfflineMessage);
      return;
    }

    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(newPassword: _passwordController.text);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      _fail(failure.message);
    } catch (error) {
      debugPrint('ChangePasswordSheet._submit: erreur inattendue: $error');
      if (!mounted) return;
      _fail(l10n.profileChangePasswordGenericError);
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
        title: l10n.profileChangePasswordTitle,
        closeEnabled: !_isSaving,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorMessage != null) ...[
              AlertBanner(key: _errorBannerKey, message: _errorMessage!),
              const SizedBox(height: AppSpacing.md),
            ],
            Text(
              l10n.profileChangePasswordNewLabel,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: l10n.profileChangePasswordHint,
              ),
              validator: (value) => AuthValidators.password(value, l10n),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.profileChangePasswordConfirmLabel,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: l10n.profileChangePasswordHint,
              ),
              validator: (value) => AuthValidators.passwordConfirmation(
                value,
                _passwordController.text,
                l10n,
              ),
            ),
          ],
        ),
        footer: SheetFooter(
          left: SheetButton(
            label: l10n.profileChangePasswordCancel,
            role: SheetButtonRole.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          right: SheetButton(
            label: l10n.profileChangePasswordSave,
            role: SheetButtonRole.primary,
            isLoading: _isSaving,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}
