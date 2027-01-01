// Tests de widget de l'écran "Groupes" — **écran racine de l'app** (route
// `/`) depuis l'inversion accueil Groupes/Personnages (ticket Project #7 du
// 08/12/2026) — voir
// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.

import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/cache_providers.dart';
import 'package:personnages/core/cache/pending_character_write_queue.dart';
import 'package:personnages/core/cache/sync_alert_store.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/router/route_observer_provider.dart';
import 'package:personnages/core/sync/sync_status_providers.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/alert_banner.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/info_banner.dart';
import 'package:personnages/core/widgets/portrait_frame.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/core/widgets/wood_back_button.dart';
import 'package:personnages/features/app_update/data/app_version_repository.dart';
import 'package:personnages/features/app_update/presentation/providers/app_version_providers.dart';
import 'package:personnages/features/auth/presentation/providers/auth_providers.dart';
import 'package:personnages/features/groups/data/group_error_mapper.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/created_group.dart';
import 'package:personnages/features/groups/domain/group_detail.dart';
import 'package:personnages/features/groups/domain/group_failure.dart';
import 'package:personnages/features/groups/domain/group_member_preview.dart';
import 'package:personnages/features/groups/domain/group_note_entry.dart';
import 'package:personnages/features/groups/domain/group_preview.dart';
import 'package:personnages/features/groups/domain/group_summary.dart';
import 'package:personnages/features/groups/domain/group_treasure.dart';
import 'package:personnages/features/groups/domain/group_treasure_item.dart';
import 'package:personnages/features/groups/domain/joined_group.dart';
import 'package:personnages/features/groups/presentation/group_list_screen.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/widgets/display_scale_helpers.dart';
import '../../../support/fake_connectivity_checker.dart';

class _FakeGroupRepository implements GroupRepository {
  @override
  Future<List<String>> fetchGroupIdsForCharacter(String characterId) async =>
      const [];

  List<GroupSummary>? groupsToReturn;
  Object? errorToThrow;
  int fetchCallCount = 0;

  @override
  Future<List<GroupSummary>> fetchMyGroups() async {
    fetchCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
    return groupsToReturn ?? const [];
  }

  @override
  Future<Map<String, int>> fetchGroupMemberCounts() =>
      throw UnimplementedError();

  @override
  Future<CreatedGroup> createGroup({
    required String name,
    String? characterId,
  }) => throw UnimplementedError();

  @override
  Future<GroupPreview> previewGroupInvite(String code) =>
      throw UnimplementedError();

  @override
  Future<JoinedGroup> joinGroup({required String code, String? characterId}) =>
      throw UnimplementedError();

  @override
  Future<GroupDetail> fetchGroupDetail(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> renameGroup({required String groupId, required String name}) =>
      throw UnimplementedError();

  @override
  Future<String> regenerateInviteCode(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> dissolveGroup(String groupId) => throw UnimplementedError();

  @override
  Future<void> becomeGroupGameMaster(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> leaveGroup(String groupId) => throw UnimplementedError();

  @override
  Future<void> removeMember({
    required String groupId,
    required String userId,
  }) => throw UnimplementedError();

  @override
  Future<void> setGroupCharacter({
    required String groupId,
    required String characterId,
  }) => throw UnimplementedError();

  @override
  Future<GroupTreasure> fetchGroupTreasure(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> addTreasureItems({
    required String groupId,
    required List<GroupTreasureItem> items,
  }) => throw UnimplementedError();

  @override
  Future<void> updateTreasureItem({
    required String groupId,
    required GroupTreasureItem expected,
    required GroupTreasureItem updated,
  }) => throw UnimplementedError();

  @override
  Future<void> removeTreasureItem({
    required String groupId,
    required GroupTreasureItem expected,
  }) => throw UnimplementedError();

  @override
  Future<void> setTreasureCurrency({
    required String groupId,
    required Map<CurrencyKind, int> expected,
    required Map<CurrencyKind, int> newTotals,
  }) => throw UnimplementedError();

  @override
  Future<CharacterInventoryItem> fetchTreasureItemDetails(
    GroupTreasureItem item,
  ) => throw UnimplementedError();

  @override
  Future<bool> claimTreasureCurrency({
    required String groupId,
    required String characterId,
    required CurrencyKind currency,
    required int amount,
  }) => throw UnimplementedError();

  @override
  Future<void> claimTreasureItem({
    required String groupId,
    required String characterId,
    required GroupTreasureItem item,
    required int quantity,
  }) => throw UnimplementedError();

  @override
  GroupRealtimeSubscription subscribeToMemberUpdates({
    required String groupId,
    required List<String> characterIds,
    required bool Function(String membershipId) isKnownMembershipId,
    required void Function() onChanged,
  }) => throw UnimplementedError();

  @override
  Future<List<GroupNoteEntry>> fetchGroupNoteEntries(String groupId) =>
      throw UnimplementedError();

  @override
  Future<void> addGroupNoteEntry({
    required String groupId,
    String? title,
    required String body,
  }) => throw UnimplementedError();

  @override
  Future<void> updateGroupNoteEntry({
    required String entryId,
    String? title,
    required String body,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteGroupNoteEntry(String entryId) =>
      throw UnimplementedError();

  @override
  Future<void> reorderGroupNoteEntry({
    required String entryId,
    required int newSortOrder,
  }) => throw UnimplementedError();
}

/// Double d'`AppVersionRepository` — même rationale que
/// `character_list_screen_test.dart` : ce fichier ne teste que la
/// présence/absence de la bannière "Mise à jour suggérée" selon le statut
/// résolu, jamais son contenu détaillé (voir
/// `test/features/app_update/presentation/widgets/update_suggested_banner_test.dart`).
class _FakeAppVersionRepository implements AppVersionRepository {
  _FakeAppVersionRepository(this._row);

  final AppVersionRow _row;

  @override
  Future<AppVersionRow> fetchCurrentPlatformVersion() async => _row;
}

GoRouter _buildTestRouter({List<NavigatorObserver> observers = const []}) {
  return GoRouter(
    initialLocation: '/',
    observers: observers,
    routes: [
      GoRoute(
        name: 'group-list',
        path: '/',
        builder: (context, state) => const GroupListScreen(),
      ),
      GoRoute(
        // Cible du nouveau bouton "Voir mes personnages"
        // (`group_list_screen.dart::_ViewCharactersButton`) — écran
        // `CharacterListScreen` réel non utilisé ici (voir les tests dédiés
        // `test/features/characters/presentation/character_list_screen_test.dart`) :
        // ce fichier ne teste que la navigation déclenchée par
        // `GroupListScreen`, pas le contenu de l'écran de destination.
        path: '/characters',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Écran Personnages'))),
      ),
      GoRoute(
        // Cible du bouton profil rond de l'en-tête (migré depuis
        // `character_list_screen.dart::_ProfileButton`) — `ProfileScreen`
        // réel non utilisé ici, même rationale que ci-dessus.
        path: '/profile',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Écran Profil'))),
      ),
      GoRoute(
        path: '/groups/new',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Créer un groupe'))),
      ),
      GoRoute(
        // Retour par `context.go('/')` : le `RouteObserver` notifie pendant
        // le build du `Navigator` (voir le test `didPopNext` plus bas) —
        // simule `group_character_reassignment_screen.dart::_goBack`, seul
        // appelant réel de ce patron depuis l'inversion accueil Groupes/
        // Personnages (ticket Project #7 du 08/12/2026, l'ancien chemin
        // `/groups` étant retiré).
        path: '/retour-par-go',
        builder: (context, state) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Terminer par go'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/groups/join',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Rejoindre un groupe'))),
      ),
      GoRoute(
        path: '/groups/:id',
        // Bouton "Retour" explicite (plutôt que de compter sur une flèche
        // `AppBar` par défaut, absente ici) : simule le pop vers
        // `GroupListScreen` déclenché en vrai depuis `group_screen.dart` —
        // voir le groupe de tests "RouteAware.didPopNext" plus bas, même
        // patron que `character_list_screen_test.dart`.
        builder: (context, state) => Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Écran Groupe ${state.pathParameters['id']}'),
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

User _fakeUser() {
  return User(
    id: 'current-user-id',
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    email: 'joueur@exemple.com',
    createdAt: '2026-01-01T00:00:00Z',
  );
}

void main() {
  // `packageInfoProvider` (lu par `appVersionCheckProvider`, dépendance de
  // `UpdateSuggestedBanner`) : mockée une fois pour tout le fichier, même
  // convention que `character_list_screen_test.dart`.
  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'Nexus JDR — Personnages',
      packageName: 'com.nexusjdr.personnages',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  late _FakeGroupRepository fakeGroupRepository;
  // Statut "à jour" par défaut : la bannière "Mise à jour suggérée" reste
  // invisible pour tous les tests de ce fichier qui ne la concernent pas
  // explicitement.
  late _FakeAppVersionRepository fakeAppVersionRepository;

  setUp(() {
    fakeGroupRepository = _FakeGroupRepository();
    fakeAppVersionRepository = _FakeAppVersionRepository(
      const AppVersionRow(
        minimumSupportedVersion: '0.1.0',
        latestVersion: '0.1.0',
      ),
    );
  });

  Widget buildTestWidget({
    RouteObserver<PageRoute<dynamic>>? routeObserver,
    AppVersionRepository? appVersionRepository,
    // Défaut explicite `fr` (plutôt que `null`, comportement historique de
    // ce fichier avant l'ajout des bandeaux de synchro/mise à jour) : ces
    // deux widgets lisent réellement `AppLocalizations.of(context)!`, et un
    // `locale` non précisé résoudrait sinon vers la locale par défaut de
    // l'environnement de test (anglais), cassant les assertions sur les
    // messages en français de ce fichier — même défaut que
    // `character_list_screen_test.dart`.
    Locale locale = const Locale('fr'),
    List<Override> extraOverrides = const [],
  }) {
    final observer = routeObserver ?? RouteObserver<PageRoute<dynamic>>();
    return ProviderScope(
      overrides: [
        groupRepositoryProvider.overrideWithValue(fakeGroupRepository),
        currentUserProvider.overrideWithValue(_fakeUser()),
        routeObserverProvider.overrideWithValue(observer),
        appVersionRepositoryProvider.overrideWithValue(
          appVersionRepository ?? fakeAppVersionRepository,
        ),
        ...extraOverrides,
      ],
      child: MaterialApp.router(
        routerConfig: _buildTestRouter(observers: [observer]),
        // Toujours fournis (contrairement à l'ancienne version de ce
        // fichier) : le nouveau bouton "Voir mes personnages" lit
        // `AppLocalizations.of(context)!` dès le premier rendu, y compris
        // dans les tests qui ne passent pas de `locale` explicite.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
      ),
    );
  }

  testWidgets(
    'aucun groupe : état vide + les 2 boutons Créer/Rejoindre restent '
    'affichés',
    (tester) async {
      fakeGroupRepository.groupsToReturn = const [];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text("AUCUN GROUPE POUR L'INSTANT"), findsOneWidget);
      expect(find.text('CRÉER UN GROUPE'), findsOneWidget);
      expect(find.text('REJOINDRE UN GROUPE'), findsOneWidget);
    },
  );

  testWidgets(
    'état vide : tokens "on-wood" (écran "scène") plutôt que "parchemin" — '
    'médaillon en bordure pointillée circulaire, icône groups_outlined en '
    'goldEnd (recettage direction artistique du 13/09)',
    (tester) async {
      fakeGroupRepository.groupsToReturn = const [];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.painter is DashedBorderPainter &&
              (widget.painter! as DashedBorderPainter).shape ==
                  BoxShape.circle &&
              (widget.painter! as DashedBorderPainter).color ==
                  AppColors.textOnWoodMuted,
        ),
        findsOneWidget,
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.groups_outlined));
      expect(icon.color, AppColors.goldEnd);

      final title = tester.widget<Text>(
        find.text("AUCUN GROUPE POUR L'INSTANT"),
      );
      expect(title.style?.color, AppColors.textOnWood);

      final body = tester.widget<Text>(
        find.text(
          "Crée un groupe pour ton équipe, ou rejoins celui de tes "
          "coéquipiers avec un code d'invitation.",
        ),
      );
      expect(body.style?.color, AppColors.textOnWoodMuted);
    },
  );

  testWidgets('liste les groupes du joueur (nom + nombre de JOUEURS, pas le '
      'nombre de membres — exclut le MJ/orphelin), boutons Créer/Rejoindre '
      'toujours affichés même avec des groupes existants', (tester) async {
    fakeGroupRepository.groupsToReturn = const [
      GroupSummary(
        id: 'group-1',
        name: 'Les Lames',
        memberCount: 3,
        playersCount: 2,
        founderId: 'founder-id',
      ),
      GroupSummary(
        id: 'group-2',
        name: 'Les Ombres',
        memberCount: 4,
        playersCount: 4,
        founderId: 'founder-id',
      ),
    ];

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Les Lames'), findsOneWidget);
    expect(find.text('2 joueurs'), findsOneWidget);
    expect(find.text('Les Ombres'), findsOneWidget);
    expect(find.text('4 joueurs'), findsOneWidget);
    expect(find.text('CRÉER UN GROUPE'), findsOneWidget);
    expect(find.text('REJOINDRE UN GROUPE'), findsOneWidget);
  });

  testWidgets('1 seul joueur : singulier "1 joueur"', (tester) async {
    fakeGroupRepository.groupsToReturn = const [
      GroupSummary(
        id: 'group-1',
        name: 'Les Lames',
        memberCount: 1,
        playersCount: 1,
        founderId: 'founder-id',
      ),
    ];

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('1 joueur'), findsOneWidget);
    expect(find.text('1 joueurs'), findsNothing);
  });

  testWidgets('taper un groupe de la liste navigue vers /groups/:id', (
    tester,
  ) async {
    fakeGroupRepository.groupsToReturn = const [
      GroupSummary(
        id: 'group-1',
        name: 'Les Lames',
        memberCount: 2,
        founderId: 'founder-id',
      ),
    ];

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Les Lames'));
    await tester.pumpAndSettle();

    expect(find.text('Écran Groupe group-1'), findsOneWidget);
  });

  testWidgets(
    '"Créer un groupe" navigue vers /groups/new — même avec un groupe '
    'déjà rejoint (permet d\'en créer un second)',
    (tester) async {
      fakeGroupRepository.groupsToReturn = const [
        GroupSummary(
          id: 'group-1',
          name: 'Les Lames',
          memberCount: 2,
          founderId: 'founder-id',
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('CRÉER UN GROUPE'));
      await tester.pumpAndSettle();

      expect(find.text('Créer un groupe'), findsOneWidget);
    },
  );

  testWidgets('"Rejoindre un groupe" navigue vers /groups/join — même avec un '
      'groupe déjà rejoint (permet d\'en rejoindre un second)', (tester) async {
    fakeGroupRepository.groupsToReturn = const [
      GroupSummary(
        id: 'group-1',
        name: 'Les Lames',
        memberCount: 2,
        founderId: 'founder-id',
      ),
    ];

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    await tester.tap(find.text('REJOINDRE UN GROUPE'));
    await tester.pumpAndSettle();

    expect(find.text('Rejoindre un groupe'), findsOneWidget);
  });

  testWidgets(
    'badge "TOI" affiché uniquement sur le groupe fondé par le joueur '
    'connecté',
    (tester) async {
      fakeGroupRepository.groupsToReturn = const [
        GroupSummary(
          id: 'group-1',
          name: 'Les Lames',
          memberCount: 2,
          founderId: 'current-user-id',
        ),
        GroupSummary(
          id: 'group-2',
          name: 'Les Ombres',
          memberCount: 4,
          founderId: 'someone-else-id',
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('TOI'), findsOneWidget);
    },
  );

  testWidgets(
    'rangée de portraits des membres (ticket Project #7) : un portrait par '
    'joueur (borné à 6, MJ exclu), badge pointillé "+N" au-delà',
    (tester) async {
      fakeGroupRepository.groupsToReturn = const [
        GroupSummary(
          id: 'group-1',
          name: 'Petit groupe',
          memberCount: 3,
          playersCount: 3,
          founderId: 'founder-id',
          members: [
            GroupMemberPreview(membershipId: 'm-1'),
            GroupMemberPreview(membershipId: 'm-2'),
            GroupMemberPreview(membershipId: 'm-3'),
          ],
        ),
        GroupSummary(
          id: 'group-2',
          name: 'Grand groupe',
          memberCount: 9,
          playersCount: 8,
          founderId: 'founder-id',
          members: [
            GroupMemberPreview(membershipId: 'mj', isGameMaster: true),
            GroupMemberPreview(membershipId: 'm-1'),
            GroupMemberPreview(membershipId: 'm-2'),
            GroupMemberPreview(membershipId: 'm-3'),
            GroupMemberPreview(membershipId: 'm-4'),
            GroupMemberPreview(membershipId: 'm-5'),
            GroupMemberPreview(membershipId: 'm-6'),
            GroupMemberPreview(membershipId: 'm-7'),
            GroupMemberPreview(membershipId: 'm-8'),
          ],
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // 3 portraits (groupe 1) + 6 portraits visibles (groupe 2, borné,
      // MJ exclu) = 9.
      expect(find.byType(PortraitFrame), findsNWidgets(9));
      expect(find.text('+2'), findsOneWidget);
    },
  );

  testWidgets('échec réseau : affiche un message d\'erreur avec un bouton '
      '"Réessayer" qui relance fetchMyGroups', (tester) async {
    fakeGroupRepository.errorToThrow = const GroupFailure('Erreur serveur.');

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Erreur serveur.'), findsOneWidget);
    expect(fakeGroupRepository.fetchCallCount, 1);

    fakeGroupRepository.errorToThrow = null;
    fakeGroupRepository.groupsToReturn = const [];
    await tester.tap(find.text('RÉESSAYER'));
    await tester.pumpAndSettle();

    expect(fakeGroupRepository.fetchCallCount, 2);
    expect(find.text("AUCUN GROUPE POUR L'INSTANT"), findsOneWidget);
  });

  testWidgets('échec réseau : le message suit la langue (EN, puis FR) — D141', (
    tester,
  ) async {
    fakeGroupRepository.errorToThrow = mapUnknownGroupError();

    await tester.pumpWidget(buildTestWidget(locale: const Locale('en')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        "Couldn't reach the server. Check your internet connection and try "
        'again.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Impossible de contacter'), findsNothing);

    await tester.pumpWidget(buildTestWidget(locale: const Locale('fr')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Impossible de contacter le serveur. Vérifiez votre connexion '
        'internet et réessayez.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('état d\'erreur : tokens "on-wood" (écran "scène") plutôt que '
      '"parchemin" — texte en textOnWood, bouton "Réessayer" en surface '
      '"scene" par défaut (recettage direction artistique du 13/09)', (
    tester,
  ) async {
    fakeGroupRepository.errorToThrow = const GroupFailure('Erreur serveur.');

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final message = tester.widget<Text>(find.text('Erreur serveur.'));
    expect(message.style?.color, AppColors.textOnWood);

    // `find.byType(SecondaryButton)` seul trouverait aussi "REJOINDRE UN
    // GROUPE" (pied d'écran, toujours affiché même en état d'erreur) : on
    // restreint donc à celui portant le libellé "Réessayer".
    final retryButton = tester.widget<SecondaryButton>(
      find.ancestor(
        of: find.text('RÉESSAYER'),
        matching: find.byType(SecondaryButton),
      ),
    );
    expect(retryButton.surface, SecondaryButtonSurface.scene);

    final icon = tester.widget<Icon>(find.byIcon(Icons.error_outline));
    expect(icon.color, AppColors.accentBrick);
  });

  group('en-tête "GROUPES" (écran racine, patron "titre + actions" migré '
      'depuis l\'ancien en-tête de `character_list_screen.dart`, D174, '
      'inversion accueil Groupes/Personnages, ticket Project #7 du '
      '08/12/2026)', () {
    testWidgets('affiche le titre "GROUPES" et les deux boutons 44×44', (
      tester,
    ) async {
      fakeGroupRepository.groupsToReturn = const [];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('GROUPES'), findsOneWidget);
      expect(find.byIcon(Icons.badge_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byKey(WoodBackButton.buttonKey), findsNothing);
    });

    testWidgets('le bouton "Voir mes personnages" précède le bouton profil '
        'horizontalement (même ordre que l\'ancien en-tête de '
        '`CharacterListScreen`)', (tester) async {
      fakeGroupRepository.groupsToReturn = const [];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final viewCharactersX = tester
          .getTopLeft(find.byIcon(Icons.badge_outlined))
          .dx;
      final profileX = tester.getTopLeft(find.byIcon(Icons.person_outline)).dx;

      expect(
        viewCharactersX,
        lessThan(profileX),
        reason:
            'le bouton "Voir mes personnages" doit précéder le bouton '
            '"profil" horizontalement dans l\'en-tête',
      );
    });

    testWidgets(
      'le bouton "Voir mes personnages" porte un `Semantics(button: true)` '
      'explicite avec le libellé localisé (FR)',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [];

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        final semantics = tester.getSemantics(
          find
              .ancestor(
                of: find.byIcon(Icons.badge_outlined),
                matching: find.byWidgetPredicate((w) => w is Semantics),
              )
              .first,
        );
        expect(semantics.flagsCollection.isButton, isTrue);
        expect(semantics.label, 'Voir mes personnages');
      },
    );

    testWidgets(
      'le libellé du bouton "Voir mes personnages" suit la langue (EN)',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [];

        await tester.pumpWidget(buildTestWidget(locale: const Locale('en')));
        await tester.pumpAndSettle();

        final semantics = tester.getSemantics(
          find
              .ancestor(
                of: find.byIcon(Icons.badge_outlined),
                matching: find.byWidgetPredicate((w) => w is Semantics),
              )
              .first,
        );
        expect(semantics.label, 'View my characters');
      },
    );

    testWidgets(
      'taper le bouton "Voir mes personnages" navigue vers /characters',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [];

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.badge_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Écran Personnages'), findsOneWidget);
      },
    );

    testWidgets(
      'le bouton profil rond navigue vers l\'écran "Profil" (route '
      '/profile) — migré depuis `character_list_screen.dart::_ProfileButton`',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [];

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.person_outline));
        await tester.pumpAndSettle();

        expect(find.text('Écran Profil'), findsOneWidget);
      },
    );

    testWidgets(
      'x2,0 sur 320 dp : aucun débordement horizontal, titre et boutons '
      'restent dans l\'écran (titre passe sur sa propre ligne si besoin)',
      (tester) async {
        await useScaledView(tester, scale: 2, width: 320, height: 568);
        fakeGroupRepository.groupsToReturn = const [];

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final titleRect = tester.getRect(find.text('GROUPES'));
        final viewCharactersRect = tester.getRect(
          find.ancestor(
            of: find.byIcon(Icons.badge_outlined),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.constraints ==
                      const BoxConstraints.tightFor(width: 44, height: 44),
            ),
          ),
        );
        for (final r in [titleRect, viewCharactersRect]) {
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(320.5));
        }
      },
    );
  });

  // Centrage de lecture tablette (`side`/`_readingWidth`), porté depuis
  // `character_list_screen.dart` pour la cohérence iPad.
  testWidgets('tablette 768x1024 : contenu centré, limité à 600 dp', (
    tester,
  ) async {
    fakeGroupRepository.groupsToReturn = const [
      GroupSummary(
        id: 'group-1',
        name: 'Les Lames',
        memberCount: 2,
        founderId: 'founder-id',
      ),
    ];
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Mesure sur les boutons eux-mêmes (`PrimaryButton`/`SecondaryButton`),
    // pas sur leur texte : le texte est décalé vers l'intérieur par le
    // padding propre au bouton, ce qui fausserait la mesure du `side`
    // attendu (`(768 - 600) / 2 = 84`).
    final create = tester.getRect(find.byType(PrimaryButton));
    final join = tester.getRect(find.byType(SecondaryButton));
    expect(create.left, closeTo(84, 1));
    expect(join.right, closeTo(684, 1));
  });

  group('bandeau de synchro, mise à jour suggérée et retour Android (T2 du '
      'chantier hors-ligne, déplacés depuis `character_list_screen.dart` — '
      'inversion accueil Groupes/Personnages, ticket Project #7 du '
      '08/12/2026)', () {
    late AppDatabase db;
    late FakeConnectivityChecker connectivity;
    late PendingCharacterWriteQueue queue;
    late List<MethodCall> platformCalls;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      connectivity = FakeConnectivityChecker();
      queue = PendingCharacterWriteQueue(db);
      platformCalls = [];
    });

    tearDown(() async {
      await connectivity.close();
      await db.close();
    });

    List<Override> syncOverrides() => [
      appDatabaseProvider.overrideWithValue(db),
      syncOwnerIdProvider.overrideWithValue('owner-1'),
      connectivityCheckerProvider.overrideWithValue(connectivity),
    ];

    Future<void> flushDb(WidgetTester tester) async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    Future<void> enqueue(WidgetTester tester, String characterId) async {
      await tester.runAsync(
        () => queue.enqueue(
          characterId: characterId,
          ownerId: 'owner-1',
          kind: PendingCharacterWriteKind.hp,
          targetId: '',
          payload: {'currentHp': 1, 'temporaryHp': 0},
        ),
      );
      await flushDb(tester);
    }

    Future<void> finish(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(seconds: 10));
    }

    void mockPlatform(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          platformCalls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    int popCalls() => platformCalls
        .where((call) => call.method == 'SystemNavigator.pop')
        .length;

    Future<void> addAlert(WidgetTester tester) => tester.runAsync(
      () => SyncAlertStore(db).add(
        ownerId: 'owner-1',
        kind: SyncAlertKind.abandon,
        characterId: 'c1',
        characterName: 'Aria',
        dataKind: 'hp',
        serverValue: {'currentHp': 7, 'maxHp': 12},
      ),
    );

    final updateSuggested = _FakeAppVersionRepository(
      const AppVersionRow(
        minimumSupportedVersion: '0.1.0',
        latestVersion: '0.5.0',
      ),
    );

    testWidgets('décision (a) : la liste n\'affiche pas « Hors ligne » sans '
        'modification en attente, mais l\'affiche avec le TOTAL du compte '
        'dès N > 0', (tester) async {
      fakeGroupRepository.groupsToReturn = const [];
      await tester.pumpWidget(buildTestWidget(extraOverrides: syncOverrides()));
      await tester.pumpAndSettle();
      await flushDb(tester);

      connectivity.goOffline();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(InfoBanner), findsNothing);

      await enqueue(tester, 'c1');
      await enqueue(tester, 'c2');
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('Hors ligne · 2 modifications en attente'),
        findsOneWidget,
      );
      await finish(tester);
    });

    testWidgets('bandeau de synchro au-dessus de la bannière de mise à jour, '
        'elle-même au-dessus de la liste des groupes', (tester) async {
      fakeGroupRepository.groupsToReturn = const [];
      await addAlert(tester);

      await tester.pumpWidget(
        buildTestWidget(
          extraOverrides: syncOverrides(),
          appVersionRepository: updateSuggested,
        ),
      );
      await tester.pumpAndSettle();
      await flushDb(tester);
      await tester.pump(const Duration(milliseconds: 300));

      final headerBottom = tester.getBottomLeft(find.text('GROUPES')).dy;
      final alertTop = tester.getTopLeft(find.byType(AlertBanner)).dy;
      final updateTop = tester.getTopLeft(find.text('Mettre à jour')).dy;
      expect(headerBottom, lessThan(alertTop));
      expect(alertTop, lessThan(updateTop));
      await finish(tester);
    });

    testWidgets('toucher le bandeau de synchro ouvre le panneau des alertes', (
      tester,
    ) async {
      fakeGroupRepository.groupsToReturn = const [];
      await addAlert(tester);
      await tester.pumpWidget(buildTestWidget(extraOverrides: syncOverrides()));
      await tester.pumpAndSettle();
      await flushDb(tester);
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byType(AlertBanner));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await flushDb(tester);
      expect(find.text('ALERTES DE SYNCHRO'), findsOneWidget);
      expect(find.textContaining('PV de Aria'), findsOneWidget);
      await finish(tester);
    });

    testWidgets('rien à dire : aucune bannière de synchro ni de mise à jour '
        'affichée', (tester) async {
      fakeGroupRepository.groupsToReturn = const [];
      await tester.pumpWidget(buildTestWidget(extraOverrides: syncOverrides()));
      await tester.pumpAndSettle();
      await flushDb(tester);

      expect(find.byType(AlertBanner), findsNothing);
      expect(find.byType(InfoBanner), findsNothing);
      expect(find.text('Nouvelle version disponible'), findsNothing);
      await finish(tester);
    });

    testWidgets(
      'règle 9 : retour Android sans modification en attente -> pas de '
      'dialogue, l\'app quitte',
      (tester) async {
        mockPlatform(tester);
        fakeGroupRepository.groupsToReturn = const [];
        await tester.pumpWidget(
          buildTestWidget(extraOverrides: syncOverrides()),
        );
        await tester.pumpAndSettle();
        await flushDb(tester);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.text("Quitter l'app ?"), findsNothing);
        expect(popCalls(), 1);
        await finish(tester);
      },
    );

    testWidgets(
      'règle 9 : retour Android avec N > 0 -> dialogue ; « Rester » ferme '
      'sans quitter, « Quitter quand même » quitte',
      (tester) async {
        mockPlatform(tester);
        fakeGroupRepository.groupsToReturn = const [];
        await tester.pumpWidget(
          buildTestWidget(extraOverrides: syncOverrides()),
        );
        await tester.pumpAndSettle();
        await enqueue(tester, 'c1');
        await tester.pump(const Duration(milliseconds: 300));

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text("Quitter l'app ?"), findsOneWidget);
        expect(
          find.textContaining("1 modification en attente d'envoi."),
          findsOneWidget,
        );
        expect(popCalls(), 0);

        await tester.tap(find.text('RESTER'));
        await tester.pumpAndSettle();
        expect(find.text("Quitter l'app ?"), findsNothing);
        expect(popCalls(), 0);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.text('QUITTER QUAND MÊME'));
        await tester.pumpAndSettle();
        expect(popCalls(), 1);
        await finish(tester);
      },
    );
  });

  group('badge de statut priorisé sur _GroupRow (F03, '
      'docs/retours-utilisateurs.md)', () {
    testWidgets(
      'deadCount > 0 : affiche "X MORT(S)", jamais cumulé avec "PV bas"',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [
          GroupSummary(
            id: 'group-1',
            name: 'Les Lames',
            memberCount: 4,
            founderId: 'founder-id',
            deadCount: 1,
            lowHpCount: 2,
          ),
        ];

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.text('1 MORT'), findsOneWidget);
        expect(find.textContaining('PV BAS'), findsNothing);
      },
    );

    testWidgets('deadCount == 0 et lowHpCount > 0 : affiche "X PV BAS"', (
      tester,
    ) async {
      fakeGroupRepository.groupsToReturn = const [
        GroupSummary(
          id: 'group-1',
          name: 'Les Lames',
          memberCount: 4,
          founderId: 'founder-id',
          lowHpCount: 3,
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('3 PV BAS'), findsOneWidget);
    });

    testWidgets('deadCount et lowHpCount à 0 (défaut) : aucun badge affiché', (
      tester,
    ) async {
      fakeGroupRepository.groupsToReturn = const [
        GroupSummary(
          id: 'group-1',
          name: 'Les Lames',
          memberCount: 2,
          founderId: 'founder-id',
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.textContaining('MORT'), findsNothing);
      expect(find.textContaining('PV BAS'), findsNothing);
    });
  });

  group('RouteAware.didPopNext (rafraîchissement au retour du détail d\'un '
      'groupe, F03 qa-testeur)', () {
    testWidgets(
      'revenir du détail d\'un groupe (pop) relance myGroupsProvider, met à '
      'jour le badge de statut sans aucune interaction explicite de '
      'rafraîchissement',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [
          GroupSummary(
            id: 'group-1',
            name: 'Les Lames',
            memberCount: 2,
            founderId: 'founder-id',
          ),
        ];
        final observer = RouteObserver<PageRoute<dynamic>>();

        await tester.pumpWidget(buildTestWidget(routeObserver: observer));
        await tester.pumpAndSettle();
        expect(fakeGroupRepository.fetchCallCount, 1);
        expect(find.textContaining('MORT'), findsNothing);

        await tester.tap(find.text('Les Lames'));
        await tester.pumpAndSettle();
        expect(find.text('Écran Groupe group-1'), findsOneWidget);

        // Simule un décès survenu côté serveur pendant que le joueur était
        // sur le détail du groupe : la prochaine requête renverrait un
        // dead_count à jour, exactement comme Supabase après une écriture.
        fakeGroupRepository.groupsToReturn = const [
          GroupSummary(
            id: 'group-1',
            name: 'Les Lames',
            memberCount: 2,
            founderId: 'founder-id',
            deadCount: 1,
          ),
        ];

        await tester.tap(find.text('Retour'));
        await tester.pumpAndSettle();

        expect(
          fakeGroupRepository.fetchCallCount,
          2,
          reason:
              'le retour du détail (pop) doit déclencher un nouveau fetch, '
              'sans quoi le badge resterait obsolète (aucun mort affiché)',
        );
        expect(find.text('1 MORT'), findsOneWidget);
      },
    );

    testWidgets(
      'un retour par context.go relance myGroupsProvider sans invalider '
      'pendant le build (aucune erreur "markNeedsBuild() called during '
      'build"), une seule fois',
      (tester) async {
        fakeGroupRepository.groupsToReturn = const [
          GroupSummary(
            id: 'group-1',
            name: 'Les Lames',
            memberCount: 2,
            founderId: 'founder-id',
          ),
        ];
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
        expect(fakeGroupRepository.fetchCallCount, 1);

        final router = GoRouter.of(tester.element(find.text('Les Lames')));
        unawaited(router.push('/retour-par-go'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Terminer par go'));
        await tester.pumpAndSettle();

        final exception = tester.takeException();
        expect(exception, isNull, reason: '$exception');
        expect(fakeGroupRepository.fetchCallCount, 2);
      },
    );
  });

  // Plafond de la police pixel (D192, PR 2) : x2,0 et x3,0 sur 320/360 dp,
  // sans débordement, mot coupé ni display sous 11 px (voir
  // `display_scale_helpers.dart`).
  group('grande police : liste des groupes', () {
    for (final scale in displayScaleFactors) {
      for (final width in displayScaleWidths) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          await useScaledView(tester, scale: scale, width: width, height: 800);
          fakeGroupRepository.groupsToReturn = const [
            GroupSummary(
              id: 'group-1',
              name: 'Les Lames',
              memberCount: 2,
              founderId: 'founder-id',
            ),
          ];
          await tester.pumpWidget(buildTestWidget());
          await tester.pumpAndSettle();
          expect(expectDisplayTextSane(tester), greaterThan(0));
        });
      }
    }
  });

  // Plafond de la police pixel (D192, PR 2) : x2,0 et x3,0 sur 320/360 dp,
  // sans débordement, mot coupé ni display sous 11 px (voir
  // `display_scale_helpers.dart`).
  group('grande police : liste des groupes (état vide)', () {
    for (final scale in displayScaleFactors) {
      for (final width in displayScaleWidths) {
        testWidgets('x$scale sur ${width.toInt()} dp', (tester) async {
          await useScaledView(tester, scale: scale, width: width, height: 800);
          fakeGroupRepository.groupsToReturn = const [];
          await tester.pumpWidget(buildTestWidget());
          await tester.pumpAndSettle();
          expect(expectDisplayTextSane(tester), greaterThan(0));
        });
      }
    }
  });
}
