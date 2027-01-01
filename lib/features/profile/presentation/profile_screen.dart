import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sync/sync_clock_provider.dart';
import '../../../core/sync/sync_status_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/destructive_button.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/menu_tile.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/settings_list_card.dart';
import '../../../core/widgets/sync_alerts_sheet.dart';
import '../../../core/widgets/system_bars.dart';
import '../../../core/widgets/wood_back_header.dart';
import '../../../core/widgets/wood_header_surface.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/auth_failure.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import 'providers/package_info_provider.dart';
import 'widgets/last_sync_label.dart';

/// Écran "Profil / paramètres du compte", route `/profile` — dernier écran
/// de la navigation principale (bouton profil rond de
/// `character_list_screen.dart::_ProfileButton`, qui poussait jusqu'ici un
/// bottom sheet minimal réduit à "Se déconnecter").
///
/// **Choix d'organisation** : `features/profile/` plutôt que rattaché à
/// `features/characters/` — le profil n'est pas une donnée de personnage
/// (`characters`/`character_campaigns`...), c'est une propriété du compte
/// utilisateur (`auth.users.user_metadata`), au même titre que
/// `features/auth/`. Ce module n'a pas besoin de couche `data/`/`domain/`
/// propre : il ne fait que consommer `AuthRepository`
/// (`features/auth/data/auth_repository.dart`), déjà l'abstraction
/// responsable de toute écriture sur le compte.
///
/// Niveau "Parchemin" (`docs/cahier-des-charges/10-design-system.md` section
/// 6) : un bandeau bois d'ambiance (`WoodBackHeader`, identité comprise)
/// au-dessus d'un corps parchemin scrollable — même niveau que la fiche
/// personnage. L'identité est dans `WoodBackHeader.bottom` : un seul trait, sous
/// elle (`Profil.dc.html:20-30`, ticket Project #7 #419).
///
/// Lecture nom/e-mail synchrone (`currentUserProvider`, déjà en mémoire) : ni
/// état de chargement ni appel réseau à l'ouverture de cet écran.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(currentUserProvider);
    final rawDisplayName = (user?.userMetadata?['full_name'] as String?)
        ?.trim();
    final displayName = (rawDisplayName == null || rawDisplayName.isEmpty)
        ? 'Aventurier'
        : rawDisplayName;
    final email = user?.email ?? '';
    final avatarUrl = user?.userMetadata?['avatar_url'] as String?;

    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      body: WoodHeaderColumn(
        children: [
          WoodBackHeader(
            title: l10n.profileMenuTitle,
            onBack: () => _goBack(context),
            bottom: Padding(
              // Le bas de l'en-tête suffit à écarter l'avatar du titre.
              padding: const EdgeInsets.only(bottom: 30),
              child: Column(
                children: [
                  ProfileAvatar(avatarUrl: avatarUrl),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    displayName,
                    style: AppTypography.body(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: AppColors.textOnWood,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    email,
                    style: AppTypography.body(
                      fontSize: 13,
                      color: AppColors.textOnWoodMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg)
                  .aboveNavigationBar(context),
              child: Column(
                children: [
                  const InfoBanner(
                    icon: Icons.smartphone_outlined,
                    message: "Compte lié à l'app Histoires",
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SettingsListCard(
                    children: [
                      MenuTile(
                        standalone: false,
                        icon: Icons.person_outline,
                        label: l10n.profileMenuEditProfile,
                        onTap: () => context.push('/profile/edit'),
                      ),
                      MenuTile(
                        standalone: false,
                        icon: Icons.notifications_none,
                        label: l10n.profileMenuNotifications,
                        onTap: () => context.push('/profile/notifications'),
                      ),
                      MenuTile(
                        standalone: false,
                        icon: Icons.language,
                        label: l10n.profileLanguageMenuEntry,
                        onTap: () => context.push('/profile/language'),
                      ),
                      MenuTile(
                        standalone: false,
                        icon: Icons.privacy_tip_outlined,
                        label: l10n.profileMenuPrivacy,
                        onTap: () => context.push('/profile/privacy'),
                      ),
                      const _SyncAlertsTile(),
                      MenuTile(
                        standalone: false,
                        icon: Icons.help_outline,
                        label: l10n.profileMenuHelp,
                        onTap: () => context.push('/profile/help'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  DestructiveButton(
                    label: l10n.profileMenuSignOut,
                    onPressed: () => _signOut(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const _FooterVersion(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Même garde que `character_detail_screen.dart::_goBack` : cet écran est
  /// normalement toujours atteint via `context.push('/profile')` (donc
  /// `canPop()` vrai), mais reste défensif si jamais poussé un jour comme
  /// route initiale (deep link).
  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  /// D31 du registre de dette technique : `AuthRepository.signOut` peut
  /// désormais lever une [AuthFailure] (écritures PV/XP encore en attente de
  /// synchro après une tentative) — contrairement au reste de cet écran, qui
  /// n'a pas d'état de chargement/erreur dédié (voir sa doc de classe), ce
  /// bouton reste fire-and-forget pour le cas nominal mais affiche désormais
  /// un `SnackBar` explicite plutôt que de laisser l'erreur silencieusement
  /// non gérée (le widget reste monté : une déconnexion bloquée ne redirige
  /// jamais vers `/login`).
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure catch (failure) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Une erreur inattendue est survenue. Réessayez.'),
        ),
      );
    }
  }
}

/// Ligne « Alertes de synchronisation » : ouvre le panneau des alertes
/// (`showSyncAlertsSheet`, données locales : actif hors ligne). Badge avec le
/// nombre d'alertes s'il y en a (chiffre dans le texte, jamais la couleur
/// seule), sous-libellé « Aucune » sinon. Distinct de la ligne « Dernière
/// synchronisation » du pied de page, qui reste un simple texte d'état.
class _SyncAlertsTile extends ConsumerWidget {
  const _SyncAlertsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count = ref.watch(syncAlertsProvider).value?.length ?? 0;
    final hasAlerts = count > 0;
    return MenuTile(
      standalone: false,
      icon: hasAlerts ? Icons.sync_problem : Icons.sync,
      iconColor: hasAlerts ? AppColors.accentBrick : null,
      label: l10n.syncAlertsProfileRowLabel,
      subtitle: hasAlerts ? null : l10n.syncAlertsProfileRowNone,
      badgeText: hasAlerts ? '$count' : null,
      // Sans alerte : le libellé et « Aucune » visibles sont lus tels quels.
      semanticsLabel: hasAlerts
          ? l10n.syncAlertsProfileRowSemantics(count)
          : null,
      onTap: () => unawaited(showSyncAlertsSheet(context)),
    );
  }
}

/// Pied de page "Nexus JDR — Personnages · vX.Y.Z" — version lue
/// dynamiquement (`packageInfoProvider`), jamais codée en dur. Pendant que
/// [packageInfoProvider] résout (ou en cas d'échec, jamais rencontré en
/// pratique une fois l'app démarrée), affiche le libellé sans le numéro de
/// version plutôt qu'un état de chargement dédié : un pied de page discret
/// n'a pas besoin d'un spinner, voir la doc de classe de [ProfileScreen]
/// ("pas d'état chargement/erreur pleine page").
class _FooterVersion extends ConsumerWidget {
  const _FooterVersion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(packageInfoProvider).value?.version;
    final label = version == null
        ? 'Nexus JDR — Personnages'
        : 'Nexus JDR — Personnages · v$version';

    final l10n = AppLocalizations.of(context)!;
    final syncLabel = lastSyncLabel(
      l10n,
      lastSync: ref.watch(lastSyncAtProvider).value,
      now: ref.watch(syncClockProvider)(),
      pendingCount: ref.watch(pendingWriteCountProvider()).value ?? 0,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dernière synchronisation (T2 du chantier hors-ligne) : pas de timer,
        // rafraîchie au rebuild ; un seul libellé d'accessibilité.
        Semantics(
          label: syncLabel,
          excludeSemantics: true,
          child: Text(
            syncLabel,
            textAlign: TextAlign.center,
            style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.body(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
