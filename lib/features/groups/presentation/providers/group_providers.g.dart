// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(groupRepository)
final groupRepositoryProvider = GroupRepositoryProvider._();

final class GroupRepositoryProvider
    extends
        $FunctionalProvider<GroupRepository, GroupRepository, GroupRepository>
    with $Provider<GroupRepository> {
  GroupRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupRepositoryHash();

  @$internal
  @override
  $ProviderElement<GroupRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GroupRepository create(Ref ref) {
    return groupRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GroupRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GroupRepository>(value),
    );
  }
}

String _$groupRepositoryHash() => r'668d088f6911127682d1bc99c33598240e24f925';

/// Groupes du joueur connecté — bouton "groupes" de
/// `character_list_screen.dart` (0/1/2+ groupes). `autoDispose` (défaut du
/// générateur), `retry: null` : même rationale que `charactersProvider`.

@ProviderFor(myGroups)
final myGroupsProvider = MyGroupsProvider._();

/// Groupes du joueur connecté — bouton "groupes" de
/// `character_list_screen.dart` (0/1/2+ groupes). `autoDispose` (défaut du
/// générateur), `retry: null` : même rationale que `charactersProvider`.

final class MyGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupSummary>>,
          List<GroupSummary>,
          FutureOr<List<GroupSummary>>
        >
    with
        $FutureModifier<List<GroupSummary>>,
        $FutureProvider<List<GroupSummary>> {
  /// Groupes du joueur connecté — bouton "groupes" de
  /// `character_list_screen.dart` (0/1/2+ groupes). `autoDispose` (défaut du
  /// générateur), `retry: null` : même rationale que `charactersProvider`.
  MyGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'myGroupsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myGroupsHash();

  @$internal
  @override
  $FutureProviderElement<List<GroupSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GroupSummary>> create(Ref ref) {
    return myGroups(ref);
  }
}

String _$myGroupsHash() => r'3a9f8d2ec109c8b6ef0f3b8c218964015e6a641a';

/// Détail d'un groupe — écran "Groupe", famille par [groupId]. `autoDispose`,
/// `retry: null` : mêmes rationales que [myGroups].

@ProviderFor(groupDetail)
final groupDetailProvider = GroupDetailFamily._();

/// Détail d'un groupe — écran "Groupe", famille par [groupId]. `autoDispose`,
/// `retry: null` : mêmes rationales que [myGroups].

final class GroupDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupDetail>,
          GroupDetail,
          FutureOr<GroupDetail>
        >
    with $FutureModifier<GroupDetail>, $FutureProvider<GroupDetail> {
  /// Détail d'un groupe — écran "Groupe", famille par [groupId]. `autoDispose`,
  /// `retry: null` : mêmes rationales que [myGroups].
  GroupDetailProvider._({
    required GroupDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupDetailHash();

  @override
  String toString() {
    return r'groupDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GroupDetail> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GroupDetail> create(Ref ref) {
    final argument = this.argument as String;
    return groupDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupDetailHash() => r'f83afb3352bec4d72c36d130790a1004f9d7134d';

/// Détail d'un groupe — écran "Groupe", famille par [groupId]. `autoDispose`,
/// `retry: null` : mêmes rationales que [myGroups].

final class GroupDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GroupDetail>, String> {
  GroupDetailFamily._()
    : super(
        retry: _noRetry,
        name: r'groupDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Détail d'un groupe — écran "Groupe", famille par [groupId]. `autoDispose`,
  /// `retry: null` : mêmes rationales que [myGroups].

  GroupDetailProvider call(String groupId) =>
      GroupDetailProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupDetailProvider';
}

/// Butin commun d'un groupe — onglet "Butin", famille par [groupId].

@ProviderFor(groupTreasure)
final groupTreasureProvider = GroupTreasureFamily._();

/// Butin commun d'un groupe — onglet "Butin", famille par [groupId].

final class GroupTreasureProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupTreasure>,
          GroupTreasure,
          FutureOr<GroupTreasure>
        >
    with $FutureModifier<GroupTreasure>, $FutureProvider<GroupTreasure> {
  /// Butin commun d'un groupe — onglet "Butin", famille par [groupId].
  GroupTreasureProvider._({
    required GroupTreasureFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupTreasureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupTreasureHash();

  @override
  String toString() {
    return r'groupTreasureProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GroupTreasure> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GroupTreasure> create(Ref ref) {
    final argument = this.argument as String;
    return groupTreasure(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupTreasureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupTreasureHash() => r'60bea8de740afc170ae5717b36cdd63161822923';

/// Butin commun d'un groupe — onglet "Butin", famille par [groupId].

final class GroupTreasureFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GroupTreasure>, String> {
  GroupTreasureFamily._()
    : super(
        retry: _noRetry,
        name: r'groupTreasureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Butin commun d'un groupe — onglet "Butin", famille par [groupId].

  GroupTreasureProvider call(String groupId) =>
      GroupTreasureProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupTreasureProvider';
}

/// Entrées du carnet de notes personnel d'un membre pour un groupe — onglet
/// "Notes", triées par `sort_order` (voir
/// `GroupRepository.fetchGroupNoteEntries`), famille par [groupId].
/// `autoDispose`, `retry: null` : mêmes rationales que [myGroups].
///
/// Remplace l'ancien `groupNoteProvider` (une unique note par membre) —
/// voir `GroupRepository.fetchGroupNoteEntries` : la RLS filtre déjà par
/// `auth.uid() = user_id`, donc un MJ sans personnage (voir
/// `GroupMember.isGameMaster`) a ici aussi son propre carnet, comme
/// n'importe quel membre (décision du comité de revue F02(a),
/// `docs/retours-utilisateurs.md`).

@ProviderFor(groupNoteEntries)
final groupNoteEntriesProvider = GroupNoteEntriesFamily._();

/// Entrées du carnet de notes personnel d'un membre pour un groupe — onglet
/// "Notes", triées par `sort_order` (voir
/// `GroupRepository.fetchGroupNoteEntries`), famille par [groupId].
/// `autoDispose`, `retry: null` : mêmes rationales que [myGroups].
///
/// Remplace l'ancien `groupNoteProvider` (une unique note par membre) —
/// voir `GroupRepository.fetchGroupNoteEntries` : la RLS filtre déjà par
/// `auth.uid() = user_id`, donc un MJ sans personnage (voir
/// `GroupMember.isGameMaster`) a ici aussi son propre carnet, comme
/// n'importe quel membre (décision du comité de revue F02(a),
/// `docs/retours-utilisateurs.md`).

final class GroupNoteEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupNoteEntry>>,
          List<GroupNoteEntry>,
          FutureOr<List<GroupNoteEntry>>
        >
    with
        $FutureModifier<List<GroupNoteEntry>>,
        $FutureProvider<List<GroupNoteEntry>> {
  /// Entrées du carnet de notes personnel d'un membre pour un groupe — onglet
  /// "Notes", triées par `sort_order` (voir
  /// `GroupRepository.fetchGroupNoteEntries`), famille par [groupId].
  /// `autoDispose`, `retry: null` : mêmes rationales que [myGroups].
  ///
  /// Remplace l'ancien `groupNoteProvider` (une unique note par membre) —
  /// voir `GroupRepository.fetchGroupNoteEntries` : la RLS filtre déjà par
  /// `auth.uid() = user_id`, donc un MJ sans personnage (voir
  /// `GroupMember.isGameMaster`) a ici aussi son propre carnet, comme
  /// n'importe quel membre (décision du comité de revue F02(a),
  /// `docs/retours-utilisateurs.md`).
  GroupNoteEntriesProvider._({
    required GroupNoteEntriesFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupNoteEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupNoteEntriesHash();

  @override
  String toString() {
    return r'groupNoteEntriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<GroupNoteEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GroupNoteEntry>> create(Ref ref) {
    final argument = this.argument as String;
    return groupNoteEntries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupNoteEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupNoteEntriesHash() => r'caae6f6824738bea4e956baf0ad30241bc24954e';

/// Entrées du carnet de notes personnel d'un membre pour un groupe — onglet
/// "Notes", triées par `sort_order` (voir
/// `GroupRepository.fetchGroupNoteEntries`), famille par [groupId].
/// `autoDispose`, `retry: null` : mêmes rationales que [myGroups].
///
/// Remplace l'ancien `groupNoteProvider` (une unique note par membre) —
/// voir `GroupRepository.fetchGroupNoteEntries` : la RLS filtre déjà par
/// `auth.uid() = user_id`, donc un MJ sans personnage (voir
/// `GroupMember.isGameMaster`) a ici aussi son propre carnet, comme
/// n'importe quel membre (décision du comité de revue F02(a),
/// `docs/retours-utilisateurs.md`).

final class GroupNoteEntriesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<GroupNoteEntry>>, String> {
  GroupNoteEntriesFamily._()
    : super(
        retry: _noRetry,
        name: r'groupNoteEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Entrées du carnet de notes personnel d'un membre pour un groupe — onglet
  /// "Notes", triées par `sort_order` (voir
  /// `GroupRepository.fetchGroupNoteEntries`), famille par [groupId].
  /// `autoDispose`, `retry: null` : mêmes rationales que [myGroups].
  ///
  /// Remplace l'ancien `groupNoteProvider` (une unique note par membre) —
  /// voir `GroupRepository.fetchGroupNoteEntries` : la RLS filtre déjà par
  /// `auth.uid() = user_id`, donc un MJ sans personnage (voir
  /// `GroupMember.isGameMaster`) a ici aussi son propre carnet, comme
  /// n'importe quel membre (décision du comité de revue F02(a),
  /// `docs/retours-utilisateurs.md`).

  GroupNoteEntriesProvider call(String groupId) =>
      GroupNoteEntriesProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupNoteEntriesProvider';
}

/// Aperçu d'un groupe (étape 2/3 "Confirmation" du flux "Rejoindre un
/// groupe"), en famille par [code] — même rationale que
/// `storyInvitePreviewProvider` (`features/join_story/presentation/
/// providers/join_story_providers.dart`) : `autoDispose`, `retry: null`
/// (l'écran expose son propre bouton "Réessayer"/"Modifier le code").

@ProviderFor(groupInvitePreview)
final groupInvitePreviewProvider = GroupInvitePreviewFamily._();

/// Aperçu d'un groupe (étape 2/3 "Confirmation" du flux "Rejoindre un
/// groupe"), en famille par [code] — même rationale que
/// `storyInvitePreviewProvider` (`features/join_story/presentation/
/// providers/join_story_providers.dart`) : `autoDispose`, `retry: null`
/// (l'écran expose son propre bouton "Réessayer"/"Modifier le code").

final class GroupInvitePreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupPreview>,
          GroupPreview,
          FutureOr<GroupPreview>
        >
    with $FutureModifier<GroupPreview>, $FutureProvider<GroupPreview> {
  /// Aperçu d'un groupe (étape 2/3 "Confirmation" du flux "Rejoindre un
  /// groupe"), en famille par [code] — même rationale que
  /// `storyInvitePreviewProvider` (`features/join_story/presentation/
  /// providers/join_story_providers.dart`) : `autoDispose`, `retry: null`
  /// (l'écran expose son propre bouton "Réessayer"/"Modifier le code").
  GroupInvitePreviewProvider._({
    required GroupInvitePreviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'groupInvitePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupInvitePreviewHash();

  @override
  String toString() {
    return r'groupInvitePreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GroupPreview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GroupPreview> create(Ref ref) {
    final argument = this.argument as String;
    return groupInvitePreview(ref, code: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupInvitePreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupInvitePreviewHash() =>
    r'e8ccc79411f15a180d60cea1b488aa116e513505';

/// Aperçu d'un groupe (étape 2/3 "Confirmation" du flux "Rejoindre un
/// groupe"), en famille par [code] — même rationale que
/// `storyInvitePreviewProvider` (`features/join_story/presentation/
/// providers/join_story_providers.dart`) : `autoDispose`, `retry: null`
/// (l'écran expose son propre bouton "Réessayer"/"Modifier le code").

final class GroupInvitePreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GroupPreview>, String> {
  GroupInvitePreviewFamily._()
    : super(
        retry: _noRetry,
        name: r'groupInvitePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Aperçu d'un groupe (étape 2/3 "Confirmation" du flux "Rejoindre un
  /// groupe"), en famille par [code] — même rationale que
  /// `storyInvitePreviewProvider` (`features/join_story/presentation/
  /// providers/join_story_providers.dart`) : `autoDispose`, `retry: null`
  /// (l'écran expose son propre bouton "Réessayer"/"Modifier le code").

  GroupInvitePreviewProvider call({required String code}) =>
      GroupInvitePreviewProvider._(argument: code, from: this);

  @override
  String toString() => r'groupInvitePreviewProvider';
}

/// Abonnement Realtime aux membres du groupe [groupId] (voir
/// `GroupRepository.subscribeToMemberUpdates`) — provider "à effet de bord
/// pur" (aucune valeur exploitée par l'appelant), à `ref.watch` depuis l'écran
/// "Groupe" pour que l'abonnement suive exactement son cycle de vie :
/// souscrit dès que [groupDetailProvider] résout une liste de membres non
/// vide, se désabonne (`ref.onDispose`) à la fermeture de l'écran — **jamais
/// `keepAlive`** (première utilisation de Supabase Realtime dans ce dépôt,
/// contrairement aux coordinateurs `keepAlive` existants comme
/// `CharacterWriteSyncCoordinator`, qui vivent toute la durée de l'app).
///
/// Volontairement **pas de `ref.watch(groupDetailProvider(groupId))`** :
/// `groupDetailProvider` transite loading→data à chaque simple mise à jour
/// de PV d'un coéquipier (via l'invalidation déclenchée par [onChanged]
/// lui-même), et un `ref.watch` reconstruirait ce provider — donc
/// désabonnerait/réabonnerait tout le channel Supabase — à chaque
/// transition, créant une fenêtre où un évènement pourrait être manqué
/// pendant le re-handshake WebSocket. Le cycle de vie du channel ne doit
/// dépendre QUE de la liste de `characterIds`, jamais du reste de l'état de
/// [groupDetailProvider] : on utilise donc `ref.listen` (effet de bord) et on
/// ne recrée l'abonnement que lorsque la liste de personnages à surveiller a
/// réellement changé (un membre rejoint/quitte le groupe).
///
/// Depuis les corrections des bugs F07/F08 (`docs/retours-utilisateurs.md`),
/// le même canal Realtime écoute aussi `group_members` (voir
/// `GroupRepository.subscribeToMemberUpdates`) : `INSERT` et `UPDATE` filtrés
/// sur [groupId] (arrivée d'un membre, changement de rôle comme « Devenir
/// MJ », qui ne modifient jamais la table `characters` déjà surveillée), et
/// `DELETE` **sans filtre `group_id`**
/// (départ/exclusion). Pourquoi : `group_members` est en REPLICA IDENTITY
/// DEFAULT, l'ancienne ligne d'un `DELETE` ne contient que la clé primaire
/// `id`, donc un filtre `group_id` ne correspondrait jamais ; REPLICA
/// IDENTITY FULL est refusé car Realtime n'applique pas la RLS aux `DELETE`
/// (tout utilisateur authentifié lirait `user_id`/`character_id` des départs
/// d'autres groupes). Le tri se fait donc ici : un `DELETE` n'invalide
/// [groupDetailProvider] que si son `id` est celui d'un membre actuellement
/// affiché ([GroupDetail.memberRowIds]). **Effectif uniquement une fois la
/// migration web `fix/enable-realtime-group-members` déployée** (publication de
/// `group_members` sur `supabase_realtime`) — tant que ce n'est pas le cas,
/// ce flux ne reçoit simplement jamais d'évènement, sans régression.

@ProviderFor(groupMembersRealtimeWatcher)
final groupMembersRealtimeWatcherProvider =
    GroupMembersRealtimeWatcherFamily._();

/// Abonnement Realtime aux membres du groupe [groupId] (voir
/// `GroupRepository.subscribeToMemberUpdates`) — provider "à effet de bord
/// pur" (aucune valeur exploitée par l'appelant), à `ref.watch` depuis l'écran
/// "Groupe" pour que l'abonnement suive exactement son cycle de vie :
/// souscrit dès que [groupDetailProvider] résout une liste de membres non
/// vide, se désabonne (`ref.onDispose`) à la fermeture de l'écran — **jamais
/// `keepAlive`** (première utilisation de Supabase Realtime dans ce dépôt,
/// contrairement aux coordinateurs `keepAlive` existants comme
/// `CharacterWriteSyncCoordinator`, qui vivent toute la durée de l'app).
///
/// Volontairement **pas de `ref.watch(groupDetailProvider(groupId))`** :
/// `groupDetailProvider` transite loading→data à chaque simple mise à jour
/// de PV d'un coéquipier (via l'invalidation déclenchée par [onChanged]
/// lui-même), et un `ref.watch` reconstruirait ce provider — donc
/// désabonnerait/réabonnerait tout le channel Supabase — à chaque
/// transition, créant une fenêtre où un évènement pourrait être manqué
/// pendant le re-handshake WebSocket. Le cycle de vie du channel ne doit
/// dépendre QUE de la liste de `characterIds`, jamais du reste de l'état de
/// [groupDetailProvider] : on utilise donc `ref.listen` (effet de bord) et on
/// ne recrée l'abonnement que lorsque la liste de personnages à surveiller a
/// réellement changé (un membre rejoint/quitte le groupe).
///
/// Depuis les corrections des bugs F07/F08 (`docs/retours-utilisateurs.md`),
/// le même canal Realtime écoute aussi `group_members` (voir
/// `GroupRepository.subscribeToMemberUpdates`) : `INSERT` et `UPDATE` filtrés
/// sur [groupId] (arrivée d'un membre, changement de rôle comme « Devenir
/// MJ », qui ne modifient jamais la table `characters` déjà surveillée), et
/// `DELETE` **sans filtre `group_id`**
/// (départ/exclusion). Pourquoi : `group_members` est en REPLICA IDENTITY
/// DEFAULT, l'ancienne ligne d'un `DELETE` ne contient que la clé primaire
/// `id`, donc un filtre `group_id` ne correspondrait jamais ; REPLICA
/// IDENTITY FULL est refusé car Realtime n'applique pas la RLS aux `DELETE`
/// (tout utilisateur authentifié lirait `user_id`/`character_id` des départs
/// d'autres groupes). Le tri se fait donc ici : un `DELETE` n'invalide
/// [groupDetailProvider] que si son `id` est celui d'un membre actuellement
/// affiché ([GroupDetail.memberRowIds]). **Effectif uniquement une fois la
/// migration web `fix/enable-realtime-group-members` déployée** (publication de
/// `group_members` sur `supabase_realtime`) — tant que ce n'est pas le cas,
/// ce flux ne reçoit simplement jamais d'évènement, sans régression.

final class GroupMembersRealtimeWatcherProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Abonnement Realtime aux membres du groupe [groupId] (voir
  /// `GroupRepository.subscribeToMemberUpdates`) — provider "à effet de bord
  /// pur" (aucune valeur exploitée par l'appelant), à `ref.watch` depuis l'écran
  /// "Groupe" pour que l'abonnement suive exactement son cycle de vie :
  /// souscrit dès que [groupDetailProvider] résout une liste de membres non
  /// vide, se désabonne (`ref.onDispose`) à la fermeture de l'écran — **jamais
  /// `keepAlive`** (première utilisation de Supabase Realtime dans ce dépôt,
  /// contrairement aux coordinateurs `keepAlive` existants comme
  /// `CharacterWriteSyncCoordinator`, qui vivent toute la durée de l'app).
  ///
  /// Volontairement **pas de `ref.watch(groupDetailProvider(groupId))`** :
  /// `groupDetailProvider` transite loading→data à chaque simple mise à jour
  /// de PV d'un coéquipier (via l'invalidation déclenchée par [onChanged]
  /// lui-même), et un `ref.watch` reconstruirait ce provider — donc
  /// désabonnerait/réabonnerait tout le channel Supabase — à chaque
  /// transition, créant une fenêtre où un évènement pourrait être manqué
  /// pendant le re-handshake WebSocket. Le cycle de vie du channel ne doit
  /// dépendre QUE de la liste de `characterIds`, jamais du reste de l'état de
  /// [groupDetailProvider] : on utilise donc `ref.listen` (effet de bord) et on
  /// ne recrée l'abonnement que lorsque la liste de personnages à surveiller a
  /// réellement changé (un membre rejoint/quitte le groupe).
  ///
  /// Depuis les corrections des bugs F07/F08 (`docs/retours-utilisateurs.md`),
  /// le même canal Realtime écoute aussi `group_members` (voir
  /// `GroupRepository.subscribeToMemberUpdates`) : `INSERT` et `UPDATE` filtrés
  /// sur [groupId] (arrivée d'un membre, changement de rôle comme « Devenir
  /// MJ », qui ne modifient jamais la table `characters` déjà surveillée), et
  /// `DELETE` **sans filtre `group_id`**
  /// (départ/exclusion). Pourquoi : `group_members` est en REPLICA IDENTITY
  /// DEFAULT, l'ancienne ligne d'un `DELETE` ne contient que la clé primaire
  /// `id`, donc un filtre `group_id` ne correspondrait jamais ; REPLICA
  /// IDENTITY FULL est refusé car Realtime n'applique pas la RLS aux `DELETE`
  /// (tout utilisateur authentifié lirait `user_id`/`character_id` des départs
  /// d'autres groupes). Le tri se fait donc ici : un `DELETE` n'invalide
  /// [groupDetailProvider] que si son `id` est celui d'un membre actuellement
  /// affiché ([GroupDetail.memberRowIds]). **Effectif uniquement une fois la
  /// migration web `fix/enable-realtime-group-members` déployée** (publication de
  /// `group_members` sur `supabase_realtime`) — tant que ce n'est pas le cas,
  /// ce flux ne reçoit simplement jamais d'évènement, sans régression.
  GroupMembersRealtimeWatcherProvider._({
    required GroupMembersRealtimeWatcherFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupMembersRealtimeWatcherProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupMembersRealtimeWatcherHash();

  @override
  String toString() {
    return r'groupMembersRealtimeWatcherProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    final argument = this.argument as String;
    return groupMembersRealtimeWatcher(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroupMembersRealtimeWatcherProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupMembersRealtimeWatcherHash() =>
    r'da64c0ccc1ae955ff831cf7330e2b0a0b6f7fb86';

/// Abonnement Realtime aux membres du groupe [groupId] (voir
/// `GroupRepository.subscribeToMemberUpdates`) — provider "à effet de bord
/// pur" (aucune valeur exploitée par l'appelant), à `ref.watch` depuis l'écran
/// "Groupe" pour que l'abonnement suive exactement son cycle de vie :
/// souscrit dès que [groupDetailProvider] résout une liste de membres non
/// vide, se désabonne (`ref.onDispose`) à la fermeture de l'écran — **jamais
/// `keepAlive`** (première utilisation de Supabase Realtime dans ce dépôt,
/// contrairement aux coordinateurs `keepAlive` existants comme
/// `CharacterWriteSyncCoordinator`, qui vivent toute la durée de l'app).
///
/// Volontairement **pas de `ref.watch(groupDetailProvider(groupId))`** :
/// `groupDetailProvider` transite loading→data à chaque simple mise à jour
/// de PV d'un coéquipier (via l'invalidation déclenchée par [onChanged]
/// lui-même), et un `ref.watch` reconstruirait ce provider — donc
/// désabonnerait/réabonnerait tout le channel Supabase — à chaque
/// transition, créant une fenêtre où un évènement pourrait être manqué
/// pendant le re-handshake WebSocket. Le cycle de vie du channel ne doit
/// dépendre QUE de la liste de `characterIds`, jamais du reste de l'état de
/// [groupDetailProvider] : on utilise donc `ref.listen` (effet de bord) et on
/// ne recrée l'abonnement que lorsque la liste de personnages à surveiller a
/// réellement changé (un membre rejoint/quitte le groupe).
///
/// Depuis les corrections des bugs F07/F08 (`docs/retours-utilisateurs.md`),
/// le même canal Realtime écoute aussi `group_members` (voir
/// `GroupRepository.subscribeToMemberUpdates`) : `INSERT` et `UPDATE` filtrés
/// sur [groupId] (arrivée d'un membre, changement de rôle comme « Devenir
/// MJ », qui ne modifient jamais la table `characters` déjà surveillée), et
/// `DELETE` **sans filtre `group_id`**
/// (départ/exclusion). Pourquoi : `group_members` est en REPLICA IDENTITY
/// DEFAULT, l'ancienne ligne d'un `DELETE` ne contient que la clé primaire
/// `id`, donc un filtre `group_id` ne correspondrait jamais ; REPLICA
/// IDENTITY FULL est refusé car Realtime n'applique pas la RLS aux `DELETE`
/// (tout utilisateur authentifié lirait `user_id`/`character_id` des départs
/// d'autres groupes). Le tri se fait donc ici : un `DELETE` n'invalide
/// [groupDetailProvider] que si son `id` est celui d'un membre actuellement
/// affiché ([GroupDetail.memberRowIds]). **Effectif uniquement une fois la
/// migration web `fix/enable-realtime-group-members` déployée** (publication de
/// `group_members` sur `supabase_realtime`) — tant que ce n'est pas le cas,
/// ce flux ne reçoit simplement jamais d'évènement, sans régression.

final class GroupMembersRealtimeWatcherFamily extends $Family
    with $FunctionalFamilyOverride<void, String> {
  GroupMembersRealtimeWatcherFamily._()
    : super(
        retry: null,
        name: r'groupMembersRealtimeWatcherProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Abonnement Realtime aux membres du groupe [groupId] (voir
  /// `GroupRepository.subscribeToMemberUpdates`) — provider "à effet de bord
  /// pur" (aucune valeur exploitée par l'appelant), à `ref.watch` depuis l'écran
  /// "Groupe" pour que l'abonnement suive exactement son cycle de vie :
  /// souscrit dès que [groupDetailProvider] résout une liste de membres non
  /// vide, se désabonne (`ref.onDispose`) à la fermeture de l'écran — **jamais
  /// `keepAlive`** (première utilisation de Supabase Realtime dans ce dépôt,
  /// contrairement aux coordinateurs `keepAlive` existants comme
  /// `CharacterWriteSyncCoordinator`, qui vivent toute la durée de l'app).
  ///
  /// Volontairement **pas de `ref.watch(groupDetailProvider(groupId))`** :
  /// `groupDetailProvider` transite loading→data à chaque simple mise à jour
  /// de PV d'un coéquipier (via l'invalidation déclenchée par [onChanged]
  /// lui-même), et un `ref.watch` reconstruirait ce provider — donc
  /// désabonnerait/réabonnerait tout le channel Supabase — à chaque
  /// transition, créant une fenêtre où un évènement pourrait être manqué
  /// pendant le re-handshake WebSocket. Le cycle de vie du channel ne doit
  /// dépendre QUE de la liste de `characterIds`, jamais du reste de l'état de
  /// [groupDetailProvider] : on utilise donc `ref.listen` (effet de bord) et on
  /// ne recrée l'abonnement que lorsque la liste de personnages à surveiller a
  /// réellement changé (un membre rejoint/quitte le groupe).
  ///
  /// Depuis les corrections des bugs F07/F08 (`docs/retours-utilisateurs.md`),
  /// le même canal Realtime écoute aussi `group_members` (voir
  /// `GroupRepository.subscribeToMemberUpdates`) : `INSERT` et `UPDATE` filtrés
  /// sur [groupId] (arrivée d'un membre, changement de rôle comme « Devenir
  /// MJ », qui ne modifient jamais la table `characters` déjà surveillée), et
  /// `DELETE` **sans filtre `group_id`**
  /// (départ/exclusion). Pourquoi : `group_members` est en REPLICA IDENTITY
  /// DEFAULT, l'ancienne ligne d'un `DELETE` ne contient que la clé primaire
  /// `id`, donc un filtre `group_id` ne correspondrait jamais ; REPLICA
  /// IDENTITY FULL est refusé car Realtime n'applique pas la RLS aux `DELETE`
  /// (tout utilisateur authentifié lirait `user_id`/`character_id` des départs
  /// d'autres groupes). Le tri se fait donc ici : un `DELETE` n'invalide
  /// [groupDetailProvider] que si son `id` est celui d'un membre actuellement
  /// affiché ([GroupDetail.memberRowIds]). **Effectif uniquement une fois la
  /// migration web `fix/enable-realtime-group-members` déployée** (publication de
  /// `group_members` sur `supabase_realtime`) — tant que ce n'est pas le cas,
  /// ce flux ne reçoit simplement jamais d'évènement, sans régression.

  GroupMembersRealtimeWatcherProvider call(String groupId) =>
      GroupMembersRealtimeWatcherProvider._(argument: groupId, from: this);

  @override
  String toString() => r'groupMembersRealtimeWatcherProvider';
}
