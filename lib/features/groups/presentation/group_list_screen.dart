import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/display_text.dart';
import '../../../core/router/route_observer_provider.dart';
import '../../../core/sync/sync_banner_engine.dart';
import '../../../core/sync/sync_status_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/dashed_border_painter.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/scene_scaffold.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/sync_status_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../../app_update/presentation/widgets/update_suggested_banner.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../../characters/presentation/widgets/sync_exit_dialog.dart';
import '../domain/group_color_assigner.dart';
import '../domain/group_failure.dart';
import '../domain/group_summary.dart';
import 'providers/group_providers.dart';
import 'widgets/group_status_badge.dart';
import 'widgets/member_color_chips_row.dart';
import 'group_failure_l10n.dart';

/// Largeur maximale de lecture (tablette) : le contenu est centré, la barre
/// de défilement reste au bord de l'écran — même token que
/// `character_list_screen.dart::_readingWidth`, porté ici pour la cohérence
/// iPad entre les deux écrans (inversion accueil Groupes/Personnages,
/// ticket Project #7 du 08/12/2026).
const double _readingWidth = 600;

/// Écran "Groupes", **écran racine de l'app** (route `/`) depuis l'inversion
/// accueil Groupes/Personnages (ticket Project #7 du 08/12/2026, feu vert
/// Matthias le 08/12/2026 — demande d'origine de Matthias : "Lorsque l'on
/// arrive sur l'app, le mieux est d'arriver directement sur la liste des
/// groupes. Le bouton qui nous sert pour afficher les groupes nous
/// permettra de voir les personnages qu'on a créé.") : liste les groupes
/// rejoints (nom + nombre de membres, tap -> `/groups/:id`) et propose
/// TOUJOURS "Créer un groupe"/"Rejoindre un groupe" en pied d'écran —
/// remplace l'ancien comportement (`showGroupEntrySheet`/
/// `showGroupListSheet`) qui, dès qu'un joueur avait exactement 1 groupe,
/// naviguait directement dedans sans jamais lui laisser la possibilité
/// d'en créer ou d'en rejoindre un second.
///
/// En tant qu'écran racine, cet écran hérite de ce qui vivait auparavant
/// sur `character_list_screen.dart` (l'ancienne racine) :
/// - l'en-tête « titre + actions » ([_Header], D174) avec son bouton "Voir
///   mes personnages" ([_ViewCharactersButton], nouveau point d'entrée vers
///   `/characters`) et le bouton profil migré tel quel
///   ([_ProfileButton]) ;
/// - le centrage de lecture tablette (`side`/[_readingWidth]) ;
/// - le `PopScope`/dialogue de confirmation de sortie hors-ligne
///   (`showSyncExitDialog`, T2 du chantier hors-ligne) ;
/// - les bandeaux de synchro (`SyncStatusBanner`) et de mise à jour
///   suggérée (`UpdateSuggestedBanner`), épinglés en tête de liste avant
///   les cartes de groupe.
///
/// `ConsumerStatefulWidget` + `RouteAware` (plutôt que `ConsumerWidget`) :
/// un groupe peut changer de statut vital (mort/PV bas, voir
/// `GroupStatusBadge`) pendant que le joueur consulte son détail
/// (`group_screen.dart`, poussé par-dessus cette liste au tap sur une
/// ligne) — [didPopNext] invalide `myGroupsProvider` à chaque retour sur cet
/// écran, même pattern que `character_list_screen.dart` pour
/// `charactersProvider`. Un refetch systématique au retour (même si rien n'a
/// changé) est acceptable ici, même rationale que cet autre écran.
class GroupListScreen extends ConsumerStatefulWidget {
  const GroupListScreen({super.key});

  @override
  ConsumerState<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends ConsumerState<GroupListScreen>
    with RouteAware {
  // Voir `character_list_screen.dart` pour le rationale complet de ce champ
  // (`ref` n'est plus utilisable en toute sécurité dans `dispose`).
  RouteObserver<PageRoute<dynamic>>? _routeObserver;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) {
      final observer = ref.read(routeObserverProvider);
      observer.subscribe(this, route);
      _routeObserver = observer;
    }
  }

  @override
  void dispose() {
    _routeObserver?.unsubscribe(this);
    super.dispose();
  }

  /// Appelé par le `RouteObserver` quand une route poussée par-dessus cet
  /// écran est dépilée et que celui-ci redevient visible (retour de
  /// `group_screen.dart`) — voir la documentation de classe de
  /// [GroupListScreen].
  ///
  /// Invalidation reportée après la frame en cours (le `RouteObserver` peut
  /// notifier pendant le build du `Navigator`, voir
  /// `character_list_screen.dart::didPopNext`), dédoublonnée et gardée par
  /// `mounted`.
  @override
  void didPopNext() {
    if (_refreshScheduled) return;
    _refreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshScheduled = false;
      if (!mounted) return;
      ref.invalidate(myGroupsProvider);
    });
  }

  bool _refreshScheduled = false;

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(myGroupsProvider);
    final currentUserId = ref.watch(currentUserProvider)?.id;
    // Retour Android depuis la liste racine : si des écritures hors-ligne
    // attendent encore d'être envoyées, confirmation avant de quitter (T2 du
    // chantier hors-ligne). Sans écriture en attente, le retour quitte l'app
    // normalement. Aucun équivalent iOS. Déplacé ici depuis
    // `character_list_screen.dart` (inversion accueil Groupes/Personnages,
    // ticket Project #7 du 08/12/2026) : cet écran est désormais la racine.
    final pendingCount = ref.watch(pendingWriteCountProvider()).value ?? 0;

    return PopScope(
      canPop: pendingCount == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await showSyncExitDialog(
          context,
          pendingCount: pendingCount,
        );
        if (leave == true) await SystemNavigator.pop();
      },
      child: SceneScaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final side = math.max(
                AppSpacing.lg,
                (constraints.maxWidth - _readingWidth) / 2,
              );
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      side,
                      AppSpacing.md,
                      side,
                      AppSpacing.sm,
                    ),
                    child: const _Header(),
                  ),
                  // Bandeau de synchro hors-ligne (T2 du chantier
                  // hors-ligne), en tête de liste avant les cartes de
                  // groupe — total du compte, hauteur nulle tant qu'il n'y a
                  // rien à dire. Contrairement à l'ancien emplacement
                  // (`character_list_screen.dart`), pas d'architecture à
                  // défilement unique (slivers) ici : pas de plafond de
                  // hauteur/défilement interne à police agrandie, une
                  // alerte prend simplement la place qu'il lui faut
                  // au-dessus de la liste défilante des groupes.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: const SyncStatusBanner(
                      visiblePadding: EdgeInsets.only(bottom: AppSpacing.sm),
                    ),
                  ),
                  // Bandeau "Mise à jour suggérée" : se réduit lui-même à
                  // `SizedBox.shrink()` tant qu'aucune mise à jour n'est
                  // suggérée (voir sa documentation). Compact tant qu'une
                  // alerte de synchro est affichée (D211), même logique que
                  // l'ancien emplacement.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: UpdateSuggestedBanner(
                      compact: ref.watch(
                        syncBannerProvider(characterId: null)
                            .select((s) => s.kind == SyncBannerKind.alert),
                      ),
                    ),
                  ),
                  Expanded(
                    child: groupsAsync.when(
                      data: (groups) => _GroupList(
                        groups: groups,
                        currentUserId: currentUserId,
                        side: side,
                      ),
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.goldEnd,
                        ),
                      ),
                      error: (error, stackTrace) => _ErrorState(
                        message: error is GroupFailure
                            ? error.localized(context)
                            : 'Impossible de charger vos groupes. Réessayez.',
                        onRetry: () => ref.invalidate(myGroupsProvider),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 0, side, AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Créer un groupe',
                            onPressed: () => context.push('/groups/new'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: SecondaryButton(
                            label: 'Rejoindre un groupe',
                            onPressed: () => context.push('/groups/join'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// En-tête « GROUPES » + boutons personnages/profil (44×44) — patron
/// « titre + actions », calqué sur l'ancien en-tête de
/// `character_list_screen.dart::_Header` (D174) : `GroupListScreen` est
/// désormais l'écran racine (inversion accueil Groupes/Personnages, ticket
/// Project #7 du 08/12/2026, feu vert Matthias le 08/12/2026) et en hérite
/// donc de ce patron, à la place du patron « retour » (flèche + titre)
/// qu'elle utilisait jusque-là — plus de sens pour un écran racine, qui n'a
/// jamais rien à dépiler.
///
/// Sur une ligne tant que le titre tient à côté des deux boutons ; sinon il
/// passe sur sa propre ligne (pleine largeur) et les boutons descendent
/// dessous, alignés à droite — même logique que l'ancien en-tête de
/// `CharacterListScreen`, rien n'est jamais poussé hors de l'écran ni
/// coupé. "GROUPES" étant un mot unique, la mesure porte directement sur le
/// titre entier (pas besoin du découpage mot par mot de l'ancien en-tête de
/// `CharacterListScreen`, nécessaire pour "TES AVENTURIERS"/
/// "YOUR ADVENTURERS"). Titre non traduit (dette i18n déjà consignée,
/// D294, `docs/dette-technique.md`) : seul le nouveau bouton
/// [_ViewCharactersButton] passe par `AppLocalizations`, comme demandé par
/// la spec de cette tâche.
class _Header extends StatelessWidget {
  const _Header();

  static const double _buttonsWidth = 44 * 2 + AppSpacing.sm;
  static const String _title = 'GROUPES';

  @override
  Widget build(BuildContext context) {
    final titleWidget = DisplayText(
      _title,
      style: AppTypography.display(fontSize: 15, color: AppColors.textOnWood),
    );
    final style = titleWidget.style;
    const buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ViewCharactersButton(),
        SizedBox(width: AppSpacing.sm),
        _ProfileButton(),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: DisplayTier.title.maxScaleFactor);
        final painter = TextPainter(
          text: TextSpan(text: _title, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout();
        final titleWidth = painter.width;
        painter.dispose();
        final fitsBesideButtons =
            titleWidth + AppSpacing.sm + _buttonsWidth <= constraints.maxWidth;
        if (fitsBesideButtons) {
          return Row(
            children: [
              // `Expanded` : le titre passe à la ligne au lieu de pousser
              // les boutons hors de l'écran.
              Expanded(child: titleWidget),
              const SizedBox(width: AppSpacing.sm),
              buttons,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            titleWidget,
            const SizedBox(height: AppSpacing.sm),
            const Align(alignment: Alignment.centerRight, child: buttons),
          ],
        );
      },
    );
  }
}

/// Icône "mes personnages" ronde en haut à droite (`Icons.badge_outlined`),
/// à côté du bouton profil — nouveau point d'entrée de la liste des
/// personnages depuis l'inversion accueil Groupes/Personnages (ticket
/// Project #7 du 08/12/2026, feu vert Matthias le 08/12/2026) : remplace,
/// de façon symétrique (même patron visuel), l'ancien bouton "groupes" de
/// `character_list_screen.dart`. Navigue vers `/characters`
/// (`CharacterListScreen`, désormais un écran poussé par-dessus celui-ci,
/// plus la racine).
///
/// `Semantics(button: true, label: ...)` explicite, contrairement au reste
/// des boutons sans texte de cet écran (ex. [_ProfileButton] — dette a11y
/// déjà consignée, D295, `docs/dette-technique.md`) : requis explicitement
/// par la spec de cette tâche pour ce nouveau bouton, pas une remise à
/// niveau du reste de l'écran.
class _ViewCharactersButton extends StatelessWidget {
  const _ViewCharactersButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.groupListViewCharactersButtonLabel,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.push('/characters'),
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.woodLight,
                width: AppBorders.card,
              ),
            ),
            child: const Icon(
              Icons.badge_outlined,
              color: AppColors.textOnWoodMuted,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// Icône profil ronde en haut à droite : navigue vers l'écran "Profil"
/// (`features/profile/presentation/profile_screen.dart`, route `/profile`)
/// — migrée telle quelle depuis `character_list_screen.dart::_ProfileButton`
/// (inversion accueil Groupes/Personnages, ticket Project #7 du
/// 08/12/2026) : cet écran est désormais la racine, c'est donc lui qui
/// porte le bouton profil.
class _ProfileButton extends StatelessWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('/profile'),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.woodLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_outline,
            color: AppColors.textOnWood,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _GroupList extends StatelessWidget {
  const _GroupList({
    required this.groups,
    required this.currentUserId,
    required this.side,
  });

  final List<GroupSummary> groups;

  /// `null` si aucun utilisateur connecté (ne devrait pas arriver sur cet
  /// écran, protégé par l'auth guard du routeur) — dans ce cas, aucun groupe
  /// n'affiche le badge "TOI".
  final String? currentUserId;

  /// Centrage de lecture tablette — voir [_readingWidth].
  final double side;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const _EmptyState();
    }

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: side, vertical: AppSpacing.lg),
      itemCount: groups.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final group = groups[index];
        return _GroupRow(
          group: group,
          isFoundedByCurrentUser:
              currentUserId != null && group.founderId == currentUserId,
          onTap: () => context.push('/groups/${group.id}'),
        );
      },
    );
  }
}

/// Identifiants factices pour [MemberColorChipsRow] : `GroupSummary` (le
/// résumé léger utilisé par cet écran, voir sa doc de classe) ne porte que
/// [GroupSummary.memberCount], jamais la liste réelle des membres — obtenir
/// leurs vrais identifiants demanderait d'étendre `fetchMyGroups` pour
/// joindre `group_members`, hors périmètre du recettage direction-
/// artistique du 13/09 (purement une prévisualisation décorative, voir
/// `GroupColorAssigner`). En attendant, `'${group.id}-member-$i'` fournit
/// des identifiants stables (donc des couleurs stables) et du bon nombre —
/// juste jamais liés aux vrais membres. À remplacer par de vrais
/// identifiants si `fetchMyGroups` est un jour étendu pour les exposer.
List<String> _placeholderMemberIds(GroupSummary group) => [
  for (var i = 0; i < group.memberCount; i++) '${group.id}-member-$i',
];

class _GroupRow extends StatelessWidget {
  const _GroupRow({
    required this.group,
    required this.isFoundedByCurrentUser,
    required this.onTap,
  });

  final GroupSummary group;
  final bool isFoundedByCurrentUser;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.parchmentCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.woodLight,
              width: AppBorders.card,
            ),
          ),
          child: Row(
            children: [
              _GroupAvatar(groupId: group.id),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            group.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isFoundedByCurrentUser) ...[
                          const SizedBox(width: AppSpacing.xs),
                          const _FounderBadge(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${group.memberCount} membres',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        // Avis direction-artistique (comité de revue F03,
                        // `docs/retours-utilisateurs.md`) : un seul badge
                        // priorisé, jamais cumulé avec le nombre de membres
                        // ni avec un second badge — voir
                        // [GroupStatusBadge].
                        if (group.deadCount > 0 || group.lowHpCount > 0) ...[
                          const SizedBox(width: AppSpacing.xs),
                          GroupStatusBadge(
                            deadCount: group.deadCount,
                            lowHpCount: group.lowHpCount,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    MemberColorChipsRow(ids: _placeholderMemberIds(group)),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar rond d'un groupe : couleur stable dérivée de son id
/// (`GroupColorAssigner`), simple variation visuelle sans signification
/// métier — voir la doc de classe de `GroupColorAssigner`.
class _GroupAvatar extends StatelessWidget {
  const _GroupAvatar({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: GroupColorAssigner.colorFor(groupId),
      ),
      child: const Icon(Icons.groups, size: 22, color: AppColors.textOnWood),
    );
  }
}

/// Badge "TOI" à côté du nom d'un groupe fondé par le joueur connecté (voir
/// `GroupSummary.founderId`).
class _FounderBadge extends StatelessWidget {
  const _FounderBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.woodLight, width: 1),
      ),
      child: DisplayText(
        'TOI',
        style: AppTypography.display(
          fontSize: 11,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Recettage direction-artistique du 13/09 : cet écran (`GroupListScreen`)
/// est un niveau "scène" (`SceneScaffold`, fond sombre) — [_EmptyState] et
/// [_ErrorState] utilisaient encore par erreur les tokens "parchemin" (fond
/// clair) hérités de leur écriture initiale plutôt que les tokens "on-wood"
/// (texte clair sur fond sombre) déjà utilisés partout ailleurs sur cet
/// écran (voir `_Header`, `_GroupRow`...). Corrigé ici pour correspondre à
/// `character_list_screen.dart::_EmptyState`/`_ErrorState`, mêmes états sur
/// un écran "scène" comparable.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    // Défilant : à grande taille de police, l'état vide ne tient plus dans la
    // hauteur de l'écran.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 88,
              height: 88,
              child: CustomPaint(
                painter: const DashedBorderPainter(
                  color: AppColors.textOnWoodMuted,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.groups_outlined,
                    size: 40,
                    color: AppColors.goldEnd,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DisplayText(
              "AUCUN GROUPE POUR L'INSTANT",
              textAlign: TextAlign.center,
              style: AppTypography.display(
                fontSize: 11,
                color: AppColors.textOnWood,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              "Crée un groupe pour ton équipe, ou rejoins celui de tes "
              "coéquipiers avec un code d'invitation.",
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textOnWoodMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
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
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textOnWood),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(label: 'Réessayer', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
