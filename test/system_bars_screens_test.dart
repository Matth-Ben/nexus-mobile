// Affichage bord à bord de chaque écran (ticket Project #7 #419) : icônes des
// barres du système lisibles, dernier élément au-dessus de la barre de
// navigation en gestes (24) comme avec trois boutons (48), messages au-dessus de
// ce qui est fixe. Combat, import XML et fenêtres de dé : voir leurs propres
// tests.

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:personnages/core/cache/app_database.dart';
import 'package:personnages/core/cache/cache_providers.dart';
import 'package:personnages/core/cache/sync_alert_store.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/sync/sync_status_providers.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/destructive_button.dart';
import 'package:personnages/core/widgets/primary_button.dart';
import 'package:personnages/core/widgets/snack_bar_aware_scaffold_messenger.dart';
import 'package:personnages/core/widgets/snack_bar_footer.dart';
import 'package:personnages/core/widgets/system_bars.dart';
import 'package:personnages/core/widgets/undo_snack_bar.dart';
import 'package:personnages/features/app_update/domain/app_version_check_result.dart';
import 'package:personnages/features/app_update/domain/app_version_status.dart';
import 'package:personnages/features/app_update/presentation/force_update_screen.dart';
import 'package:personnages/features/app_update/presentation/providers/app_version_providers.dart';
import 'package:personnages/features/auth/presentation/login_screen.dart';
import 'package:personnages/features/character_creation/presentation/edition_step_screen.dart';
import 'package:personnages/features/character_creation/presentation/widgets/creation_step_body.dart';
import 'package:personnages/features/character_sharing/presentation/character_share_screen.dart';
import 'package:personnages/features/character_sharing/presentation/providers/character_sharing_providers.dart';
import 'package:personnages/features/character_sharing/presentation/shared_character_view_screen.dart';
import 'package:personnages/features/characters/domain/character_gallery_photo.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/presentation/character_detail_screen.dart';
import 'package:personnages/features/characters/presentation/character_list_screen.dart';
import 'package:personnages/features/characters/presentation/level_up_screen.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/providers/level_up_provider.dart';
import 'package:personnages/features/characters/presentation/widgets/character_story_screen.dart';
import 'package:personnages/features/characters/presentation/widgets/connection_error_state.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_button.dart';
import 'package:personnages/features/characters/presentation/widgets/gallery_photo_viewer_screen.dart';
import 'package:personnages/features/characters/presentation/widgets/portrait_crop_screen.dart';
import 'package:personnages/features/combat/presentation/providers/combat_providers.dart';
import 'package:personnages/features/combat/presentation/providers/grimoire_combat_providers.dart';
import 'package:personnages/features/groups/data/group_repository.dart';
import 'package:personnages/features/groups/domain/group_detail.dart';
import 'package:personnages/features/groups/domain/group_member.dart';
import 'package:personnages/features/groups/domain/group_preview.dart';
import 'package:personnages/features/groups/domain/group_role.dart';
import 'package:personnages/features/groups/domain/group_summary.dart';
import 'package:personnages/features/groups/domain/group_treasure.dart';
import 'package:personnages/features/groups/domain/group_treasure_item.dart';
import 'package:personnages/features/groups/presentation/group_character_reassignment_screen.dart';
import 'package:personnages/features/groups/presentation/group_create_screen.dart';
import 'package:personnages/features/groups/presentation/group_join_screen.dart';
import 'package:personnages/features/groups/presentation/group_list_screen.dart';
import 'package:personnages/features/groups/presentation/group_screen.dart';
import 'package:personnages/features/groups/presentation/group_settings_screen.dart';
import 'package:personnages/features/groups/presentation/providers/group_providers.dart';
import 'package:personnages/features/groups/presentation/widgets/group_note_entry_edit_screen.dart';
import 'package:personnages/features/groups/presentation/widgets/group_tab_bar.dart';
import 'package:personnages/features/join_story/domain/story_preview.dart';
import 'package:personnages/features/join_story/presentation/join_character_step_screen.dart';
import 'package:personnages/features/join_story/presentation/join_code_step_screen.dart';
import 'package:personnages/features/join_story/presentation/join_confirmation_step_screen.dart';
import 'package:personnages/features/join_story/presentation/providers/join_story_providers.dart';
import 'package:personnages/features/onboarding/presentation/onboarding_screen.dart';
import 'package:personnages/features/profile/domain/notification_preferences.dart';
import 'package:personnages/features/profile/presentation/profile_credits_screen.dart';
import 'package:personnages/features/profile/presentation/profile_delete_account_screen.dart';
import 'package:personnages/features/profile/presentation/profile_edit_screen.dart';
import 'package:personnages/features/profile/presentation/profile_faq_screen.dart';
import 'package:personnages/features/profile/presentation/profile_help_screen.dart';
import 'package:personnages/features/profile/presentation/profile_language_screen.dart';
import 'package:personnages/features/profile/presentation/profile_legal_screen.dart';
import 'package:personnages/features/profile/presentation/profile_notifications_screen.dart';
import 'package:personnages/features/profile/presentation/profile_privacy_policy_screen.dart';
import 'package:personnages/features/profile/presentation/profile_privacy_screen.dart';
import 'package:personnages/features/profile/presentation/profile_screen.dart';
import 'package:personnages/features/profile/presentation/providers/notification_preferences_providers.dart';
import 'package:personnages/features/profile/presentation/providers/package_info_provider.dart';
import 'package:personnages/features/profile/presentation/widgets/avatar_crop_screen.dart';
import 'package:personnages/features/splash/presentation/splash_screen.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:personnages/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/widgets/display_scale_helpers.dart';
import 'support/elyra_detail.dart';
import 'support/fake_combat_repository.dart';
import 'support/fake_connectivity_checker.dart';
import 'support/fake_current_user.dart';
import 'support/fake_grimoire_combat_gateway.dart';
import 'support/fake_slot_repository.dart';
import 'support/system_bar_checks.dart';

/// Un écran de téléphone, plus bas que la moyenne pour que les listes défilent.
const _phone = Size(390, 640);

/// Pages courtes, qui ne défilent qu'ici.
const _shortPages = {
  'partage',
  'profil : langue',
  'profil : questions fréquentes',
};
const _low = Size(390, 300);

class _Subscription implements GroupRealtimeSubscription {
  @override
  Future<void> cancel() async {}
}

class _Groups extends Fake implements GroupRepository {
  @override
  GroupRealtimeSubscription subscribeToMemberUpdates({
    required String groupId,
    required List<String> characterIds,
    required bool Function(String membershipId) isKnownMembershipId,
    required void Function() onChanged,
  }) => _Subscription();
}

final _characters = [
  for (var i = 1; i <= 9; i++)
    CharacterSummary(
      id: '$i',
      name: 'Personnage $i',
      raceName: 'Elfe',
      className: 'Rôdeur',
      level: i,
    ),
];

final _group = GroupDetail(
  id: 'g',
  name: 'Les Braves',
  ownerId: 'user-1',
  inviteCode: 'ABC123',
  currentUserId: 'user-1',
  members: [
    for (var i = 1; i <= 9; i++)
      GroupMember(
        characterId: '$i',
        userId: 'user-$i',
        role: i == 1 ? GroupRole.owner : GroupRole.membre,
        name: 'Membre $i',
        isGameMaster: false,
        level: 3,
        currentHp: 12,
        maxHp: 20,
        isDead: false,
      ),
  ],
);

List<Override> _overrides() => [
  currentUserFromTestOverride,
  connectivityCheckerProvider.overrideWithValue(FakeConnectivityChecker()),
  pendingWriteCountProvider().overrideWith((ref) => Stream.value(0)),
  appVersionCheckProvider.overrideWithBuild(
    (ref, notifier) async => const AppVersionCheckResult(
      status: AppVersionStatus.upToDate,
      installedVersion: '1.0.0',
      minimumVersion: '1.0.0',
      latestVersion: '1.0.0',
    ),
  ),
  packageInfoProvider.overrideWith(
    (ref) async => PackageInfo(
      appName: 'Nexus JDR',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
    ),
  ),
  characterRepositoryProvider.overrideWithValue(
    FakeSlotRepository(elyraDetail),
  ),
  charactersProvider.overrideWith((ref) async => _characters),
  levelUpStepDataProvider(
    characterId: '1',
    targetLevel: 6,
  ).overrideWith((ref) async => throw Exception('indisponible')),
  sharedCharacterProvider(token: 't').overrideWith((ref) async => elyraDetail),
  storyInvitePreviewProvider(code: 'ABC123')
      .overrideWith((ref) async => const StoryPreview(title: 'La Crypte')),
  groupRepositoryProvider.overrideWithValue(_Groups()),
  myGroupsProvider.overrideWith(
    (ref) async => [
      for (var i = 1; i <= 9; i++)
        GroupSummary(
          id: '$i',
          name: 'Groupe $i',
          memberCount: 4,
          founderId: 'user-1',
        ),
    ],
  ),
  groupDetailProvider('g').overrideWith((ref) async => _group),
  groupTreasureProvider('g').overrideWith(
    (ref) async => GroupTreasure(
      groupId: 'g',
      currencyGp: 120,
      items: [
        for (var i = 1; i <= 7; i++)
          GroupTreasureItem.custom(
            entryId: '$i',
            name: 'Objet $i',
            quantity: i,
          ),
      ],
    ),
  ),
  groupInvitePreviewProvider(code: 'ABC123').overrideWith(
    (ref) async => const GroupPreview(name: 'Les Braves', memberCount: 4),
  ),
  combatRepositoryProvider.overrideWithValue(FakeCombatRepository()),
  grimoireCombatGatewayProvider.overrideWithValue(FakeGrimoireCombatGateway()),
  notificationPreferencesProvider.overrideWith(
    (ref) async => const NotificationPreferences.defaults(),
  ),
];

/// Ouvre [home] sous le style de la racine, comme `AppBootstrap`.
Future<void> _open(
  WidgetTester tester,
  Widget home, {
  List<Override> extra = const [],
}) async {
  useSystemBars(tester, bottom: 24, size: _phone);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [..._overrides(), ...extra],
      child: SystemBars.onLight(
        child: MaterialApp.router(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          builder: (_, child) => SnackBarAwareScaffoldMessenger(child: child!),
          routerConfig: GoRouter(
            routes: [GoRoute(path: '/', builder: (_, _) => home)],
          ),
        ),
      ),
    ),
  );
  await settle(tester);
}

/// Page d'où s'ouvre une route poussée par [open].
Widget _launcher(void Function(BuildContext context, WidgetRef ref) open) =>
    Scaffold(
      body: Center(
        child: Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => open(context, ref),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );

final _image = File('assets/splash/splash_logo.png');

void main() {
  setUpAll(loadAppFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final screens = <String, (Widget, SystemBarIcons)>{
    // Scène, du haut en bas.
    'connexion': (const LoginScreen(), lightIcons),
    'mise à jour obligatoire': (
      const ForceUpdateScreen(installedVersion: '1.0', minimumVersion: '2.0'),
      lightIcons,
    ),
    'présentation': (const OnboardingScreen(), lightIcons),
    'liste des personnages': (const CharacterListScreen(), lightIcons),
    'Groupes': (const GroupListScreen(), lightIcons),
    'montée de niveau': (
      const LevelUpScreen(characterId: '1', initialTargetLevel: 6),
      lightIcons,
    ),

    // Bandeau de bois et barre d'onglets.
    'fiche': (const CharacterDetailScreen(characterId: '1'), lightIcons),
    'vue partagée': (const SharedCharacterViewScreen(token: 't'), lightIcons),
    'groupe': (const GroupScreen(groupId: 'g'), lightIcons),

    // Bandeau de bois, puis parchemin jusqu'en bas.
    'partage': (const CharacterShareScreen(characterId: '1'), woodHeaderIcons),
    'erreur de connexion': (
      ConnectionErrorState(onRetry: () {}, onBack: () {}),
      woodHeaderIcons,
    ),
    'création de groupe': (const GroupCreateScreen(), woodHeaderIcons),
    'rejoindre un groupe': (
      const GroupJoinScreen(initialCode: 'ABC123'),
      woodHeaderIcons,
    ),
    'réglages de groupe': (
      const GroupSettingsScreen(groupId: 'g'),
      woodHeaderIcons,
    ),
    'changer de personnage dans le groupe': (
      const GroupCharacterReassignmentScreen(groupId: 'g'),
      woodHeaderIcons,
    ),
    'note de groupe': (
      const GroupNoteEntryEditScreen(groupId: 'g', entry: null),
      woodHeaderIcons,
    ),
    'rejoindre : code': (const JoinCodeStepScreen(), woodHeaderIcons),
    'rejoindre : confirmation': (
      const JoinConfirmationStepScreen(code: 'ABC123'),
      woodHeaderIcons,
    ),
    'rejoindre : personnage': (
      const JoinCharacterStepScreen(code: 'ABC123'),
      woodHeaderIcons,
    ),
    'étape de création': (const EditionStepScreen(), woodHeaderIcons),
    'profil': (const ProfileScreen(), woodHeaderIcons),
    'profil : modifier': (const ProfileEditScreen(), woodHeaderIcons),
    'profil : notifications': (
      const ProfileNotificationsScreen(),
      woodHeaderIcons,
    ),
    'profil : langue': (const ProfileLanguageScreen(), woodHeaderIcons),
    'profil : confidentialité': (const ProfilePrivacyScreen(), woodHeaderIcons),
    'profil : politique de confidentialité': (
      const ProfilePrivacyPolicyScreen(),
      woodHeaderIcons,
    ),
    'profil : mentions légales': (const ProfileLegalScreen(), woodHeaderIcons),
    'profil : crédits': (const ProfileCreditsScreen(), woodHeaderIcons),
    'profil : aide': (const ProfileHelpScreen(), woodHeaderIcons),
    'profil : questions fréquentes': (
      const ProfileFaqScreen(),
      woodHeaderIcons,
    ),
    'profil : supprimer le compte': (
      const ProfileDeleteAccountScreen(),
      woodHeaderIcons,
    ),
  };
  for (final MapEntry(key: name, value: (screen, icons)) in screens.entries) {
    testWidgets(name, (tester) async {
      await _open(tester, screen);
      await expectSystemBars(
        tester,
        icons: icons,
        size: _shortPages.contains(name) ? _low : _phone,
      );
    });
  }

  final pushed =
      <String, (void Function(BuildContext, WidgetRef), SystemBarIcons)>{
        'histoire': (
          (context, ref) =>
              showCharacterStoryScreen(context, detail: elyraDetail),
          woodHeaderIcons,
        ),
        'rognage du portrait': (
          (context, ref) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  PortraitCropScreen(imageBytes: _image.readAsBytesSync()),
            ),
          ),
          woodHeaderIcons,
        ),
        'rognage de l\'avatar': (
          (context, ref) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  AvatarCropScreen(imageBytes: _image.readAsBytesSync()),
            ),
          ),
          woodHeaderIcons,
        ),
        'photo de la galerie': (
          (context, ref) => showGalleryPhotoViewer(
            context,
            ref: ref,
            characterId: '1',
            photo: CharacterGalleryPhoto(
              id: 'p',
              url: '',
              createdAt: DateTime(2026),
            ),
          ),
          lightIcons,
        ),
      };
  for (final MapEntry(key: name, value: (open, icons)) in pushed.entries) {
    testWidgets('$name, puis retour', (tester) async {
      await _open(tester, _launcher(open));
      expect(sentIcons(), darkIcons);
      await tester.tap(find.text('ouvrir'));
      await settle(tester);
      await expectSystemBars(tester, icons: icons, size: _phone);

      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await settle(tester);
      expect(sentIcons(), darkIcons);
    });
  }

  testWidgets('démarrage : scène, puis erreur de connexion sur parchemin', (
    tester,
  ) async {
    useSystemBars(tester, bottom: 24, size: _phone);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SplashScreen(),
      ),
    );
    await settle(tester);
    expect(sentIcons(), lightIcons);

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: _overrides(),
        child: AppBootstrap(
          initialize: () async => (
            supabaseReady: false,
            firebaseAnalyticsReady: false,
            postHogReady: false,
          ),
          child: const SizedBox(),
        ),
      ),
    );
    await settle(tester);
    expect(find.byType(SupabaseUnavailableScreen), findsOneWidget);
    await expectSystemBars(tester, icons: darkIcons, size: _phone);
  });

  testWidgets('étape de création en chargement ou en erreur : le pied est '
      'au-dessus de la barre', (tester) async {
    await _open(
      tester,
      Scaffold(
        body: CreationStatusBody(
          body: const CircularProgressIndicator(),
          footer: PrimaryButton(label: 'SUIVANT', onPressed: () {}),
        ),
      ),
    );
    await expectSystemBars(tester, icons: darkIcons, size: _phone);
  });

  testWidgets('clavier ouvert : le pied est juste au-dessus, sans marge en '
      'plus', (tester) async {
    await _open(tester, const GroupCreateScreen());
    useSystemBars(tester, bottom: 48, size: _phone);
    await settle(tester);
    final button = find.byType(PrimaryButton);
    expect(tester.getRect(button).bottom, _phone.height - 48 - AppSpacing.lg);

    tester.view
      ..viewInsets = const FakeViewPadding(bottom: 270)
      ..padding = const FakeViewPadding(top: 47);
    await settle(tester);
    expect(tester.getRect(button).bottom, _phone.height - 270 - AppSpacing.lg);
  });

  // Membres et Butin ; les notes ont une tuile fixe sous leur liste.
  for (final tab in [GroupTab.members, GroupTab.treasure]) {
    testWidgets('groupe, ${tab.label} : la fin de la liste défile hors du '
        'bouton du dé', (tester) async {
      await _open(tester, const GroupScreen(groupId: 'g'));
      await tester.tap(find.text(tab.label.toUpperCase()));
      await settle(tester);
      for (final bar in navigationBarHeights) {
        useSystemBars(tester, bottom: bar, size: _phone);
        await settle(tester);
        final list = find.byType(ListView);
        final position = tester
            .state<ScrollableState>(
              find.descendant(of: list, matching: find.byType(Scrollable)),
            )
            .position;
        // Deux passes : la liste paresseuse s'allonge en défilant.
        for (var pass = 0; pass < 2; pass++) {
          position.jumpTo(position.maxScrollExtent);
          await settle(tester);
        }
        expect(position.maxScrollExtent, greaterThan(0));

        final dice = tester.getRect(find.byType(FreeDiceRollButton));
        final elements = find.descendant(
          of: list,
          matching: find.byWidgetPredicate(
            (widget) => widget is RichText || widget is InkResponse,
          ),
        );
        final lowest = elements
            .evaluate()
            .map((e) => tester.getRect(find.byElementPredicate((o) => o == e)))
            .reduce((a, b) => a.bottom > b.bottom ? a : b);
        expect(lowest.bottom, lessThanOrEqualTo(dice.top));
      }
    });
  }

  group('message', () {
    var undone = 0;
    setUp(() => undone = 0);

    Future<void> show(WidgetTester tester, String message) async {
      showUndoSnackBar(
        tester.element(find.byType(Scaffold).first),
        message: message,
        undoLabel: 'Annuler',
        announcement: message,
        onUndo: () => undone++,
      );
      await settle(tester);
    }

    // `null` : rien de fixe, le message est au-dessus de la barre de navigation.
    final pages = <String, (Widget, SystemBarIcons, Type?)>{
      'fiche': (
        const CharacterDetailScreen(characterId: '1'),
        lightIcons,
        FreeDiceRollButton,
      ),
      'groupe': (
        const GroupScreen(groupId: 'g'),
        lightIcons,
        FreeDiceRollButton,
      ),
      'liste des personnages': (
        const CharacterListScreen(),
        lightIcons,
        SnackBarFooter,
      ),
      'Groupes': (const GroupListScreen(), lightIcons, SnackBarFooter),
      'réglages du groupe': (
        const GroupSettingsScreen(groupId: 'g'),
        woodHeaderIcons,
        SnackBarFooter,
      ),
      'profil : modifier': (
        const ProfileEditScreen(),
        woodHeaderIcons,
        SnackBarFooter,
      ),
      'profil : aide': (const ProfileHelpScreen(), woodHeaderIcons, null),
    };

    testWidgets('photo de la galerie : retrait refusé, au-dessus de « Retirer '
        'cette photo »', (tester) async {
      await _open(tester, _launcher(pushed['photo de la galerie']!.$1));
      await tester.tap(find.text('ouvrir'));
      await settle(tester);
      for (final bar in navigationBarHeights) {
        useSystemBars(tester, bottom: bar, size: _phone);
        await settle(tester);
        final remove = find.byType(DestructiveButton);
        expect(
          tester.getRect(remove),
          Rect.fromLTRB(
            22,
            tester.getRect(remove).top,
            _phone.width - 22,
            _phone.height - bar - 22,
          ),
        );

        await tester.tap(remove);
        await settle(tester);
        await tester.tap(find.text('RETIRER'));
        await settle(tester);
        expect(
          find.text('Impossible de retirer cette photo. Réessayez.'),
          findsOneWidget,
        );
        expect(messageBox(tester).bottom, tester.getRect(remove).top - 10);

        ScaffoldMessenger.of(tester.element(remove)).removeCurrentSnackBar();
        await settle(tester);
      }
    });

    // Sa hauteur de pied vaut pour Groupes, pas pour la fenêtre ouverte dessus.
    testWidgets('alertes de synchro ouvertes depuis Groupes : en bas de la '
        'fenêtre', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final store = SyncAlertStore(db);
      Future<void> flush() async {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await settle(tester);
      }

      await tester.runAsync(
        () => store.add(
          ownerId: 'user-1',
          kind: SyncAlertKind.abandon,
          characterId: '1',
          characterName: 'Aria',
          dataKind: 'hp',
          serverValue: const {'currentHp': 7, 'maxHp': 12},
        ),
      );
      await _open(
        tester,
        const GroupListScreen(),
        extra: [
          appDatabaseProvider.overrideWithValue(db),
          syncOwnerIdProvider.overrideWithValue('user-1'),
        ],
      );
      await flush();
      expect(find.byType(SnackBarFooter), findsOneWidget);
      await tester.tap(find.textContaining('synchro').first);
      await flush();
      await tester.tap(find.text('Écarter'));
      await flush();
      expect(messageBox(tester).bottom, _phone.height - 24 - 10);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
      await tester.runAsync(db.close);
    });

    for (final MapEntry(key: name, value: (home, icons, fixed))
        in pages.entries) {
      testWidgets('$name : au-dessus de ce qui est fixe, icônes lisibles, '
          '« Annuler » touchable', (tester) async {
        await _open(tester, home);
        for (final bar in navigationBarHeights) {
          useSystemBars(tester, bottom: bar, size: _phone);
          await settle(tester);
          await show(tester, 'Emplacement de niveau 1 utilisé');
          expect(tester.takeException(), isNull);

          final limit = fixed == null
              ? _phone.height - bar
              : tester.getRect(find.byType(fixed)).top;
          expect(messageBox(tester).bottom, closeTo(limit - 10, 0.01));
          expect(messageBox(tester).left, 18);
          expect(messageBox(tester).right, _phone.width - 18);
          expect(sentIcons(), icons, reason: 'barre de $bar');

          undone = 0;
          await tester.tap(find.text('ANNULER'));
          await settle(tester);
          expect(undone, 1);
          expect(find.byType(SnackBar), findsNothing);
        }
      });

      testWidgets('$name : clavier ouvert', (tester) async {
        await _open(tester, home);
        useSystemBars(tester, bottom: 48, size: _phone);
        tester.view
          ..viewInsets = const FakeViewPadding(bottom: 270)
          ..padding = const FakeViewPadding(top: 47);
        await settle(tester);
        await show(tester, 'Emplacement de niveau 1 utilisé');
        expect(tester.takeException(), isNull);
        expect(
          messageBox(tester).bottom,
          lessThanOrEqualTo(_phone.height - 270 - 10),
        );
        if (fixed == SnackBarFooter) {
          expect(
            messageBox(tester).bottom,
            closeTo(tester.getRect(find.byType(SnackBarFooter)).top - 10, 0.01),
          );
        }
        await tester.tap(find.text('ANNULER'));
        await settle(tester);
        expect(undone, 1);
      });

      for (final keyboard in [0.0, 260.0]) {
        testWidgets('$name : 320x568 en police x3, texte long, clavier de '
            '$keyboard', (tester) async {
          const size = Size(320, 568);
          const message =
              'Emplacement de niveau 1 utilisé. Sera synchronisé dès le retour '
              'du réseau.';
          tester.platformDispatcher.textScaleFactorTestValue = 3;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await _open(tester, home);
          for (final bar in navigationBarHeights) {
            useSystemBars(tester, bottom: bar, size: size);
            if (keyboard > 0) {
              tester.view
                ..viewInsets = FakeViewPadding(bottom: keyboard)
                ..padding = const FakeViewPadding(top: 47);
            }
            await settle(tester);
            tester.takeException();
            await show(tester, message);
            expect(tester.takeException(), isNull);

            expect(messageBox(tester).top, greaterThanOrEqualTo(47));
            // Jamais sous la taille de la planche, même réduit.
            expect(messageFontSize(tester, message), greaterThanOrEqualTo(12));
            final text = tester.getRect(find.text(message));
            expect(text.top, greaterThanOrEqualTo(messageBox(tester).top + 12));
            expect(
              text.bottom,
              lessThanOrEqualTo(tester.getRect(find.text('ANNULER')).top),
            );
            undone = 0;
            await tester.tap(find.text('ANNULER'));
            await settle(tester);
            expect(undone, 1);
          }
        });
      }
    }
  });
}
