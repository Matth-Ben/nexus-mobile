import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/notifications/notification_providers.dart';
import '../../../core/notifications/push_notification_gateway.dart';
import '../../../core/notifications/push_token_registrar.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/settings_list_card.dart';
import '../../../core/widgets/system_bars.dart';
import '../../../core/widgets/wood_back_header.dart';
import '../../../core/widgets/wood_header_surface.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/notification_preferences.dart';
import 'providers/notification_preferences_providers.dart';

/// Sous-écran "Préférences de notifications", route `/profile/notifications`
/// — poussé depuis la tuile "Notifications" de `profile_screen.dart` (qui
/// affichait auparavant `_showComingSoon`, voir la doc de classe de
/// `ProfileScreen`).
///
/// Même gabarit exact que `ProfilePrivacyScreen`/`ProfileHelpScreen`
/// (`WoodBackHeader` + corps parchemin scrollable), mais avec un vrai état
/// asynchrone (contrairement à ces deux écrans, purement synchrones) :
/// `notificationPreferencesProvider` lit `notification_preferences`
/// (`data/notification_preferences_repository.dart`), table du chantier
/// backend "Notifications" —
/// `docs/cahier-des-charges/15-profil-parametres.md` section 3.
///
/// Interrupteur principal "Notifications push" isolé (sa propre carte
/// simple, sans en-tête de section ni icône), puis groupe "DÉCLENCHEURS"
/// (`_SectionHeader`, 4 rangées `_ToggleRow` avec `standalone: false`
/// regroupées dans un `SettingsListCard`), puis groupe "E-MAIL" (1 rangée) —
/// recettage direction-artistique du 13/09/2026. Les 4 rangées
/// "DÉCLENCHEURS" ("Combat et révélations du MJ"/`pushGmCombatAndReveals`,
/// en tête avec un sous-titre — `docs/combat-grimoire-ui.md` §9 —, "Repos
/// long non pris depuis longtemps"/`pushRestReminder`, "Accès retiré ou
/// modifié par le MJ"/`pushAccessRevoked` et "Nouvelle mise à jour
/// disponible"/`pushNewVersionAvailable`) sont grisées (`onChanged: null`)
/// quand l'interrupteur "Notifications push" est désactivé. Le switch e-mail
/// est toujours indépendant du push.
///
/// **Pas de rangée "Invitation à rejoindre une histoire"** : décision chef
/// de projet (13/09/2026) de retirer plutôt que d'afficher un réglage sans
/// effet réel — `NotificationPreferences` (voir sa doc de classe) ne
/// modélise volontairement que ces 2 déclencheurs tant que les invitations
/// ne sont pas nominatives (voir `features/join_story/`).
///
/// **Bascule optimiste + revert** (voir [_toggle]) : chaque bascule met à
/// jour [_optimistic] immédiatement puis appelle
/// `NotificationPreferencesRepository.update` ; un échec réseau réaffiche la
/// valeur précédente et un `SnackBar` générique
/// ([_genericErrorMessage]) — jamais le détail technique de l'exception,
/// même discipline que `profile_help_screen.dart`/`report_bug_sheet.dart`.
/// [_optimistic] n'est jamais un second état de vérité : juste un vernis
/// affiché par-dessus la dernière valeur connue de
/// `notificationPreferencesProvider` (voir [_effective]) — même principe que
/// `character_detail_screen.dart::_effectiveDetail`.
///
/// **Activer le switch global déclenche la demande de permission OS**
/// (`FirebaseMessaging.instance.requestPermission()`, via
/// [PushNotificationGateway] — voir sa doc de classe) *avant* d'écrire
/// `push_enabled: true` en base (décision chef de projet, la DA ayant
/// remonté ce point comme hors de son périmètre) : le switch applicatif doit
/// refléter une capacité réelle, jamais une simple intention. Une permission
/// refusée n'écrit rien et affiche un [AlertBanner] (bandeau d'erreur/action
/// corrective — pas [InfoBanner], réservé à l'information neutre, voir la
/// doc de classe de `core/widgets/info_banner.dart`) au-dessus de la rangée
/// "Notifications push" (voir [_osPermissionDenied]) — pas de lien direct
/// vers les réglages système dans cette itération (même limite déjà assumée
/// pour les autorisations caméra/galerie de `ProfilePrivacyScreen`, voir
/// `widgets/device_permissions_sheet.dart`).
///
/// Une fois la permission confirmée, `_togglePushEnabled` déclenche aussi
/// immédiatement `PushTokenRegistrar.registerTokenNow()` (avant l'écriture de
/// `push_enabled`) : sans cet appel explicite, le jeton FCM ne s'enregistre
/// que lors de la prochaine connexion/reprise de session (`PushTokenRegistrar
/// .start()` ne réagit qu'à `signedIn`/`initialSession`, jamais à cette
/// bascule en cours de session) — bug réel constaté en production (un joueur
/// activait le switch sans jamais apparaître dans `user_push_tokens` tant
/// qu'il ne redémarrait pas complètement l'app).
class ProfileNotificationsScreen extends ConsumerStatefulWidget {
  const ProfileNotificationsScreen({super.key});

  @override
  ConsumerState<ProfileNotificationsScreen> createState() =>
      _ProfileNotificationsScreenState();
}

class _ProfileNotificationsScreenState
    extends ConsumerState<ProfileNotificationsScreen> {
  NotificationPreferences? _optimistic;
  bool _osPermissionDenied = false;

  NotificationPreferences _effective(NotificationPreferences fetched) =>
      _optimistic ?? fetched;

  Future<void> _togglePushEnabled(
    NotificationPreferences current,
    bool value,
  ) async {
    if (value) {
      final settings = await ref
          .read(pushNotificationGatewayProvider)
          .requestPermission();
      if (!mounted) return;
      if (!isPushPermissionGranted(settings)) {
        setState(() => _osPermissionDenied = true);
        return;
      }
    }
    if (_osPermissionDenied) setState(() => _osPermissionDenied = false);
    if (value) {
      // Enregistre le jeton FCM tout de suite, sans attendre un prochain
      // redémarrage de l'app — `PushTokenRegistrar.start()` (câblé tôt dans
      // `main.dart`, pour toute la durée de la session) ne réagit, lui, qu'à
      // une connexion effective (`AuthChangeEvent.signedIn`/
      // `initialSession`), jamais à cette bascule faite en cours de session :
      // sans cet appel explicite, la préférence `push_enabled` serait déjà
      // enregistrée en base (voir l'appel à `_toggle` plus bas) alors
      // qu'aucune ligne `user_push_tokens` n'existerait tant que
      // l'utilisateur n'aurait pas complètement fermé puis rouvert l'app —
      // bug réel constaté en production (voir la doc de classe de
      // `PushTokenRegistrar.registerTokenNow`). `unawaited` : best-effort,
      // ne doit jamais retarder ni faire échouer l'écriture de la
      // préférence ci-dessous.
      unawaited(ref.read(pushTokenRegistrarProvider).registerTokenNow());
    }
    await _toggle(current, pushEnabled: value);
  }

  Future<void> _toggle(
    NotificationPreferences current, {
    bool? pushEnabled,
    bool? pushRestReminder,
    bool? pushAccessRevoked,
    bool? pushNewVersionAvailable,
    bool? pushGmCombatAndReveals,
    bool? emailDigestEnabled,
  }) async {
    // Capturé avant tout `await` (même précaution que
    // `avatar_crop_screen.dart`) : la garde `mounted` ci-dessous couvre déjà
    // l'usage de `context`/`l10n` après le point d'attente.
    final l10n = AppLocalizations.of(context)!;
    setState(
      () => _optimistic = current.copyWith(
        pushEnabled: pushEnabled,
        pushRestReminder: pushRestReminder,
        pushAccessRevoked: pushAccessRevoked,
        pushNewVersionAvailable: pushNewVersionAvailable,
        pushGmCombatAndReveals: pushGmCombatAndReveals,
        emailDigestEnabled: emailDigestEnabled,
      ),
    );
    try {
      await ref
          .read(notificationPreferencesRepositoryProvider)
          .update(
            pushEnabled: pushEnabled,
            pushRestReminder: pushRestReminder,
            pushAccessRevoked: pushAccessRevoked,
            pushNewVersionAvailable: pushNewVersionAvailable,
            pushGmCombatAndReveals: pushGmCombatAndReveals,
            emailDigestEnabled: emailDigestEnabled,
          );
    } catch (_) {
      if (!mounted) return;
      setState(() => _optimistic = current);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileNotificationsGenericError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preferencesAsync = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      backgroundColor: AppColors.parchmentBg,
      body: WoodHeaderColumn(
        children: [
          WoodBackHeader(
            title: l10n.profileNotificationsScreenTitle,
            onBack: () => _goBack(context),
          ),
          Expanded(
            child: preferencesAsync.when(
              data: (fetched) => _buildBody(l10n, _effective(fetched)),
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.woodMedium),
              ),
              error: (error, stackTrace) => _ErrorState(
                l10n: l10n,
                onRetry: () => ref.invalidate(notificationPreferencesProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n, NotificationPreferences prefs) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg).aboveNavigationBar(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_osPermissionDenied) ...[
            AlertBanner(message: l10n.profileNotificationsOsPermissionDenied),
            const SizedBox(height: AppSpacing.sm),
          ],
          _ToggleRow(
            title: l10n.profileNotificationsPushToggle,
            value: prefs.pushEnabled,
            onChanged: (value) => _togglePushEnabled(prefs, value),
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(l10n.profileNotificationsSectionTriggers),
          const SizedBox(height: AppSpacing.sm),
          SettingsListCard(
            children: [
              // Première ligne, seule avec un sous-titre : son titre couvre
              // trois évènements et le combat natif (décision 60) —
              // `docs/combat-grimoire-ui.md` §9.
              _ToggleRow(
                standalone: false,
                icon: Icons.campaign_outlined,
                title: l10n.profileNotificationsGmCombat,
                subtitle: l10n.profileNotificationsGmCombatSubtitle,
                value: prefs.pushGmCombatAndReveals,
                onChanged: prefs.pushEnabled
                    ? (value) => _toggle(prefs, pushGmCombatAndReveals: value)
                    : null,
              ),
              _ToggleRow(
                standalone: false,
                icon: Icons.star_outline,
                title: l10n.profileNotificationsRestReminder,
                value: prefs.pushRestReminder,
                onChanged: prefs.pushEnabled
                    ? (value) => _toggle(prefs, pushRestReminder: value)
                    : null,
              ),
              _ToggleRow(
                standalone: false,
                icon: Icons.warning_amber_outlined,
                title: l10n.profileNotificationsAccessRevoked,
                value: prefs.pushAccessRevoked,
                onChanged: prefs.pushEnabled
                    ? (value) => _toggle(prefs, pushAccessRevoked: value)
                    : null,
              ),
              _ToggleRow(
                standalone: false,
                icon: Icons.file_download_outlined,
                title: l10n.profileNotificationsNewVersion,
                value: prefs.pushNewVersionAvailable,
                onChanged: prefs.pushEnabled
                    ? (value) => _toggle(prefs, pushNewVersionAvailable: value)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionHeader(l10n.profileNotificationsSectionEmail),
          const SizedBox(height: AppSpacing.sm),
          _ToggleRow(
            title: l10n.profileNotificationsEmailDigest,
            subtitle: l10n.profileNotificationsEmailDigestSubtitle,
            value: prefs.emailDigestEnabled,
            onChanged: (value) => _toggle(prefs, emailDigestEnabled: value),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.profileNotificationsSystemNote,
            textAlign: TextAlign.center,
            style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  /// Même garde que `ProfileScreen._goBack`/`ProfilePrivacyScreen._goBack` :
  /// cet écran est normalement toujours atteint via
  /// `context.push('/profile/notifications')` (donc `canPop()` vrai), mais
  /// reste défensif si jamais poussé un jour comme route initiale (deep
  /// link).
  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }
}

/// Titre de section ("NOTIFICATIONS PUSH"/"EMAIL"), recréé localement plutôt
/// qu'un composant partagé — même précédent que
/// `character_creation/presentation/equipment_step_screen.dart::_SectionHeader`
/// (voir sa doc de classe pour le rationale de la duplication).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.body(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
      ),
    );
  }
}

/// Rangée "carte + interrupteur" des groupes "Notifications push" isolé/
/// "DÉCLENCHEURS"/"E-MAIL" — nouveau composant local (un seul écran
/// l'utilise pour l'instant, voir la doc de classe de
/// [ProfileNotificationsScreen]) : bordure `wood.light` 2px constante
/// (jamais de mise en avant dorée façon `SelectableOptionTile` — un
/// interrupteur n'est pas un choix exclusif).
///
/// [standalone] (`true` par défaut) porte sa propre carte `parchment.card` —
/// seule la rangée "Notifications push", isolée en tête d'écran, l'utilise.
/// À `false` (les 4 rangées "DÉCLENCHEURS"), aucune carte/bordure propre :
/// pensé pour être empilé dans un
/// `core/widgets/settings_list_card.dart::SettingsListCard`, qui porte déjà
/// la carte englobante — même convention que `MenuTile.standalone`.
///
/// [onChanged] à `null` grise la rangée (titre/sous-titre en
/// `color.text.muted`, `Switch` désactivé) — jamais un `Opacity` manuel, voir
/// [_AppSwitch].
class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.standalone = true,
  });

  final String title;

  /// Ligne de sous-titre optionnelle sous [title] — "Recevoir un résumé par
  /// e-mail" et, dans "DÉCLENCHEURS", la seule "Combat et révélations du MJ"
  /// (son titre couvre trois évènements, `docs/combat-grimoire-ui.md` §9 ;
  /// les autres rangées ont perdu la leur, spec direction-artistique du
  /// 13/09/2026).
  final String? subtitle;

  /// Icône affichée à gauche de la rangée.
  final IconData? icon;
  final bool value;
  final bool standalone;

  /// `null` -> rangée désactivée (grisée) — voir la doc de classe.
  final ValueChanged<bool>? onChanged;

  bool get _enabled => onChanged != null;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 22, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _enabled
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppTypography.body(
                        fontSize: 12,
                        color: _enabled
                            ? AppColors.textSecondary
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _AppSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );

    if (!standalone) return content;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: content,
    );
  }
}

/// `Switch` Material thématisé aux tokens "Interrupteur (switch)" de
/// `docs/cahier-des-charges/10-design-system.md` section 4 (ajoutés pour cet
/// écran) : piste ON `wood.medium`, piste OFF `wood.light`, pastille
/// `parchment.card`. Jamais `gold-end` comme piste (contraste insuffisant,
/// voir cette même entrée du design system).
///
/// **Approximation assumée** : l'API `Switch` de Flutter n'expose qu'un
/// contour de *piste* (`trackOutlineColor`), jamais de contour dédié à la
/// *pastille* — le liseré 1px `wood.dark` de la spec (pensé pour la
/// pastille) est donc appliqué à la piste, résultat visuel équivalent (un
/// contour `wood.dark` bien visible) sans widget entièrement réécrit à la
/// main pour ce seul écran.
///
/// État désactivé : couleurs de piste/pastille/contour toutes ramenées à un
/// alpha réduit (jamais un `Opacity` enveloppant tout le widget, qui
/// dimmerait aussi la zone de tap) — combiné au texte déjà en
/// `color.text.muted` côté [_ToggleRow], suffisant pour un rendu "grisé"
/// clair sans dépendre d'un token de désactivation Material par défaut (qui
/// n'aurait aucune raison de ressembler à cette palette parchemin/bois).
class _AppSwitch extends StatelessWidget {
  const _AppSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const double _disabledAlpha = 0.5;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? AppColors.parchmentCard.withValues(alpha: _disabledAlpha)
            : AppColors.parchmentCard,
      ),
      trackColor: WidgetStateProperty.resolveWith((states) {
        final base = value ? AppColors.woodMedium : AppColors.woodLight;
        return states.contains(WidgetState.disabled)
            ? base.withValues(alpha: _disabledAlpha)
            : base;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? AppColors.woodDark.withValues(alpha: _disabledAlpha)
            : AppColors.woodDark,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(1),
    );
  }
}

/// État d'erreur de chargement — même patron que
/// `character_detail_screen.dart::_ErrorState` (dupliqué ici, cette dernière
/// étant privée à son fichier) : icône `Icons.error_outline` 48px
/// `accent.brick`, `SecondaryButton` "Réessayer".
class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.l10n, required this.onRetry});

  final AppLocalizations l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.accentBrick,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.profileNotificationsLoadError,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: l10n.profileNotificationsRetry,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
