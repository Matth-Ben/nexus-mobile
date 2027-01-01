// Tests de `AppBootstrap` (`lib/main.dart`) : affichage de [SplashScreen]
// pendant l'initialisation (Supabase/Firebase en production, substituée ici
// par un [Future] contrôlé) puis bascule automatique vers l'écran suivant
// une fois celle-ci résolue — voir la doc de classe d'`AppBootstrap`.
//
// `initialize`/`child` sont substitués ici pour ne jamais appeler
// `Supabase.initialize`/`Firebase.initializeApp` pour de vrai ni dépendre
// d'un `Supabase.instance.client` réel (voir `test/widget_test.dart`, qui
// pompe directement `NexusJdrApp` pour la même raison).

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:personnages/core/analytics/analytics_preferences_provider.dart';
import 'package:personnages/features/app_update/data/app_version_repository.dart';
import 'package:personnages/features/app_update/presentation/force_update_screen.dart';
import 'package:personnages/features/app_update/presentation/providers/app_version_providers.dart';
import 'package:personnages/features/splash/presentation/splash_screen.dart';
import 'package:personnages/main.dart';

/// Construit un [BootstrapResult] "tout va bien" par défaut pour les tests
/// qui n'ont pas besoin de faire varier la disponibilité des SDK d'analytics
/// — seul [supabaseReady] varie dans la plupart des tests de ce fichier.
BootstrapResult _bootstrapResult({
  bool supabaseReady = true,
  bool firebaseAnalyticsReady = false,
  bool postHogReady = false,
}) => (
  supabaseReady: supabaseReady,
  firebaseAnalyticsReady: firebaseAnalyticsReady,
  postHogReady: postHogReady,
);

class _FakeAppVersionRepository implements AppVersionRepository {
  _FakeAppVersionRepository(this._row);

  final AppVersionRow _row;

  @override
  Future<AppVersionRow> fetchCurrentPlatformVersion() async => _row;
}

void main() {
  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'Nexus JDR — Personnages',
      packageName: 'com.nexusjdr.personnages',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  // Ticket Project #7 #419.
  testWidgets('demande l\'affichage bord à bord au démarrage', (tester) async {
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        calls.add(call);
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: AppBootstrap(
          initialize: () => Completer<BootstrapResult>().future,
        ),
      ),
    );

    expect(
      calls
          .where((c) => c.method == 'SystemChrome.setEnabledSystemUIMode')
          .map((c) => c.arguments),
      ['SystemUiMode.edgeToEdge'],
    );
  });

  testWidgets(
    'affiche SplashScreen pendant l\'initialisation, puis bascule sur '
    '`child` une fois celle-ci résolue',
    (tester) async {
      final completer = Completer<BootstrapResult>();

      await tester.pumpWidget(
        ProviderScope(
          child: AppBootstrap(
            initialize: () => completer.future,
            // `MaterialApp` propre (pas un simple `Scaffold` nu) : en
            // production `child` est `NexusJdrApp`, qui pose lui-même son
            // `MaterialApp.router` — `AppBootstrap` ne fournit de
            // `MaterialApp` que pour la phase [SplashScreen] (voir sa doc de
            // classe), pas pour `child`.
            child: const MaterialApp(
              home: Scaffold(body: Center(child: Text('App prête'))),
            ),
          ),
        ),
      );
      // Un seul `pump` (pas `pumpAndSettle`, qui ne terminerait jamais tant
      // que l'animation continue des 3 points de SplashScreen tourne) :
      // suffisant pour laisser le `FutureBuilder` construire son premier
      // état ("en attente").
      await tester.pump();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('App prête'), findsNothing);

      completer.complete(_bootstrapResult());
      // Plusieurs `pump` supplémentaires (toujours pas `pumpAndSettle`, même
      // rationale) : depuis l'introduction de la vérification de version
      // (`appVersionCheckProvider`, voir la doc de classe d'`AppBootstrap`),
      // `child` n'apparaît plus dès la résolution d'`initialize` mais
      // seulement une fois cette vérification elle-même résolue (chaîne de
      // `Future`s supplémentaire : `packageInfoProvider.future` puis le
      // dépôt de version, ici non surchargé — retombe sur
      // `AppVersionStatus.upToDate` via le `catch` de
      // `appVersionCheckProvider`, voir sa doc).
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('App prête'), findsOneWidget);
    },
  );

  testWidgets(
    '`initialize` résolu à `false` (Supabase indisponible) -> écran de '
    'repli, jamais `child` (qui dépend de Supabase.instance.client) ; '
    '"Réessayer" relance `initialize`',
    (tester) async {
      var attempt = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: AppBootstrap(
            initialize: () async =>
                _bootstrapResult(supabaseReady: (++attempt) > 1),
            child: const MaterialApp(
              home: Scaffold(body: Center(child: Text('App prête'))),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('App prête'), findsNothing);
      expect(
        find.text(
          'Impossible de démarrer l\'application. Vérifie ta connexion et '
          'réessaie.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Réessayer'));
      // Plusieurs `pump` (même rationale que `pumpBootstrap` plus bas dans
      // ce fichier) : `initialize` réussit cette fois, mais la chaîne
      // `appVersionCheckProvider` (packageInfoProvider.future puis le
      // dépôt) doit encore se résoudre avant d'atteindre `child`.
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(find.text('App prête'), findsOneWidget);
    },
  );

  testWidgets(
    '`initialize` qui lève malgré tout (défense en profondeur, ne devrait '
    'plus arriver en pratique) -> écran de repli, jamais `child`',
    (tester) async {
      final completer = Completer<BootstrapResult>();

      await tester.pumpWidget(
        ProviderScope(
          child: AppBootstrap(
            initialize: () => completer.future,
            child: const MaterialApp(
              home: Scaffold(body: Center(child: Text('App prête'))),
            ),
          ),
        ),
      );
      await tester.pump();

      completer.completeError(Exception('échec inattendu simulé'));
      await tester.pump();
      await tester.pump();

      expect(find.text('App prête'), findsNothing);
      expect(
        find.text(
          'Impossible de démarrer l\'application. Vérifie ta connexion et '
          'réessaie.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'disponibilité analytics ([BootstrapResult.firebaseAnalyticsReady]/'
    '[postHogReady]) résolue par `initialize` -> `child` la lit bien via '
    '`analyticsAvailabilityProvider`, surchargé dans le `ProviderScope` '
    'imbriqué construit par `AppBootstrap` autour de `child`',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: AppBootstrap(
            initialize: () async => _bootstrapResult(
              firebaseAnalyticsReady: true,
              postHogReady: false,
            ),
            // `Consumer` plutôt qu'un texte statique : vérifie que `child`
            // (donc un descendant de `AppBootstrap`) lit bien la valeur
            // surchargée, pas une valeur par défaut (`AnalyticsAvailability
            // .none`) qui rendrait ce test faussement vert.
            child: Consumer(
              builder: (context, ref, _) {
                final availability = ref.watch(analyticsAvailabilityProvider);
                return MaterialApp(
                  home: Scaffold(
                    body: Center(
                      child: Text(
                        'firebase=${availability.firebaseAnalyticsReady} '
                        'posthog=${availability.postHogReady}',
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      // Même rationale que `pumpBootstrap` plus bas dans ce fichier :
      // `initialize`/la chaîne `appVersionCheckProvider` se résolvent chacun
      // via un `Future`, jamais synchrone même sans `await` explicite.
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(find.text('firebase=true posthog=false'), findsOneWidget);
    },
  );

  group('vérification de version une fois `initialize` résolu '
      '(`appVersionCheckProvider`, recettage direction-artistique du '
      '13/09/2026)', () {
    Future<void> pumpBootstrap(
      WidgetTester tester, {
      required AppVersionRepository repository,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appVersionRepositoryProvider.overrideWithValue(repository),
          ],
          child: AppBootstrap(
            initialize: () async => _bootstrapResult(),
            child: const MaterialApp(
              home: Scaffold(body: Center(child: Text('App prête'))),
            ),
          ),
        ),
      );
      // Ni `pumpAndSettle` (la `SplashScreen` transitoire de
      // `_splashApp()`, affichée pendant `initialize`/`appVersionCheckProvider`,
      // a un `AnimationController.repeat()` qui ne se stabilise jamais —
      // même piège documenté sur les 2 tests précédents de ce fichier) ni
      // un unique `pump` (`initialize`/`packageInfoProvider.future`/le
      // dépôt factice sont chacun résolus via un `Future` qui ne se
      // complète pas synchroniquement, même sans `await` explicite dans
      // leur corps — piège classique de `async {}`) : plusieurs `pump`
      // successifs laissent le temps à toute la chaîne de `Future`s de se
      // résoudre avant d'atteindre l'état stabilisé attendu.
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
    }

    testWidgets(
      'AppVersionStatus.updateRequired -> affiche ForceUpdateScreen à la '
      'place de `child`, jamais `child` lui-même',
      (tester) async {
        // Écran bloquant dans son propre `MaterialApp` : suit la langue du
        // téléphone (D141) — ici français explicite.
        tester.platformDispatcher.localesTestValue = [const Locale('fr')];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await pumpBootstrap(
          tester,
          repository: _FakeAppVersionRepository(
            const AppVersionRow(
              minimumSupportedVersion: '0.3.0',
              latestVersion: '0.5.0',
            ),
          ),
        );

        expect(find.byType(ForceUpdateScreen), findsOneWidget);
        expect(find.text('App prête'), findsNothing);
        expect(
          find.text('Version installée : 0.1.0 · minimum requis : 0.3.0'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'AppVersionStatus.updateSuggested (< latest mais >= minimum) -> '
      'laisse passer vers `child` normalement (c\'est la bannière de la '
      'liste de personnages qui prend le relais, pas cet écran)',
      (tester) async {
        await pumpBootstrap(
          tester,
          repository: _FakeAppVersionRepository(
            const AppVersionRow(
              minimumSupportedVersion: '0.1.0',
              latestVersion: '0.5.0',
            ),
          ),
        );

        expect(find.byType(ForceUpdateScreen), findsNothing);
        expect(find.text('App prête'), findsOneWidget);
      },
    );

    for (final (device, expected) in [
      (
        const Locale('en'),
        'Installed version: 0.1.0 · minimum required: 0.3.0',
      ),
      (
        // Langue ni FR ni EN : repli français voulu.
        const Locale('de'),
        'Version installée : 0.1.0 · minimum requis : 0.3.0',
      ),
    ]) {
      testWidgets('updateRequired : ForceUpdateScreen suit la langue du '
          'téléphone (${device.languageCode})', (tester) async {
        tester.platformDispatcher.localesTestValue = [device];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await pumpBootstrap(
          tester,
          repository: _FakeAppVersionRepository(
            const AppVersionRow(
              minimumSupportedVersion: '0.3.0',
              latestVersion: '0.5.0',
            ),
          ),
        );

        expect(find.byType(ForceUpdateScreen), findsOneWidget);
        expect(find.text(expected), findsOneWidget);
      });
    }

    testWidgets('AppVersionStatus.upToDate -> laisse passer vers `child` '
        'normalement', (tester) async {
      await pumpBootstrap(
        tester,
        repository: _FakeAppVersionRepository(
          const AppVersionRow(
            minimumSupportedVersion: '0.1.0',
            latestVersion: '0.1.0',
          ),
        ),
      );

      expect(find.byType(ForceUpdateScreen), findsNothing);
      expect(find.text('App prête'), findsOneWidget);
    });

    // Constat A (campagne émulateur V4) : un démarrage à froid ne doit jamais
    // garder le splash plus longtemps qu'un délai borné quand le réseau ne
    // répond pas.
    testWidgets('requête de version qui ne répond jamais (réseau muet) : '
        'splash tant que le délai n\'est pas écoulé, puis `child` '
        '(jamais bloqué)', (tester) async {
      await pumpBootstrap(tester, repository: _NeverRespondingRepository());

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('App prête'), findsNothing);

      await tester.pump(appVersionCheckTimeout - const Duration(seconds: 1));
      expect(find.byType(SplashScreen), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('App prête'), findsOneWidget);
    });

    testWidgets('hors ligne immédiat (SocketException) : `child` sans attendre '
        'le délai', (tester) async {
      await pumpBootstrap(
        tester,
        repository: _ThrowingRepository(
          const SocketException('Failed host lookup'),
        ),
      );

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('App prête'), findsOneWidget);
    });
  });

  group('boundSecondaryInit (SDK secondaires : PostHog, Firebase)', () {
    testWidgets('un appel natif qui ne répond jamais lève TimeoutException '
        'après le délai (le bootstrap ne reste pas sur le splash)', (
      tester,
    ) async {
      Object? error;
      unawaited(
        boundSecondaryInit(Completer<void>().future)
            .then<void>((_) {}, onError: (Object e) => error = e),
      );

      await tester.pump(secondaryInitTimeout - const Duration(seconds: 1));
      expect(error, isNull);

      await tester.pump(const Duration(seconds: 2));
      expect(error, isA<TimeoutException>());
    });

    testWidgets('un appel qui répond à temps garde son résultat', (
      tester,
    ) async {
      expect(await boundSecondaryInit(Future.value(42)), 42);
    });
  });

  // Usage réel de `boundSecondaryInit` dans le bootstrap (pas seulement la
  // fonction isolée) : des SDK qui ne répondent jamais ne retardent pas la
  // sortie du splash au-delà d'UN seul délai (parallèle, Firebase en bloc).
  group('initializeSdks : SDK secondaires qui ne répondent jamais', () {
    Future<void> neverVoid() => Completer<void>().future;

    testWidgets('PostHog et Firebase muets : résultat après un seul délai '
        '(pas la somme), SDK indisponibles, Supabase prêt', (tester) async {
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      BootstrapResult? result;
      unawaited(
        initializeSdks(
          initSupabase: () async {},
          readAnalyticsEnabled: () async => true,
          startPostHog: (_) => neverVoid(),
          startFirebase: (_, _) => neverVoid(),
          postHogConfigured: true,
          firebaseSupported: true,
        ).then((value) => result = value),
      );

      await tester.pump(secondaryInitTimeout - const Duration(seconds: 1));
      expect(result, isNull);

      await tester.pump(const Duration(seconds: 2));
      FlutterError.onError = previous;

      expect(result, isNotNull);
      expect(result!.supabaseReady, isTrue);
      expect(result!.postHogReady, isFalse);
      expect(result!.firebaseAnalyticsReady, isFalse);
    });

    testWidgets('Firebase expiré : isAbandoned vrai pour que Crashlytics ne '
        's\'active pas tardivement', (tester) async {
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      late bool Function() isAbandoned;
      unawaited(
        initializeSdks(
          initSupabase: () async {},
          readAnalyticsEnabled: () async => true,
          startPostHog: (_) async {},
          startFirebase: (_, abandoned) {
            isAbandoned = abandoned;
            return neverVoid();
          },
          postHogConfigured: true,
          firebaseSupported: true,
        ),
      );
      await tester.pump();
      expect(isAbandoned(), isFalse);

      await tester.pump(secondaryInitTimeout + const Duration(seconds: 1));
      FlutterError.onError = previous;

      expect(isAbandoned(), isTrue);
    });

    testWidgets('SDK qui répondent : prêts', (tester) async {
      final result = await initializeSdks(
        initSupabase: () async {},
        readAnalyticsEnabled: () async => true,
        startPostHog: (_) async {},
        startFirebase: (_, _) async {},
        postHogConfigured: true,
        firebaseSupported: true,
      );

      expect(result.postHogReady, isTrue);
      expect(result.firebaseAnalyticsReady, isTrue);
    });

    testWidgets('Supabase en échec : Firebase non démarré', (tester) async {
      final previous = FlutterError.onError;
      FlutterError.onError = (_) {};
      var firebaseStarted = false;
      final result = await initializeSdks(
        initSupabase: () async => throw StateError('boom'),
        readAnalyticsEnabled: () async => true,
        startPostHog: (_) async {},
        startFirebase: (_, _) async => firebaseStarted = true,
        postHogConfigured: false,
        firebaseSupported: true,
      );
      FlutterError.onError = previous;

      expect(result.supabaseReady, isFalse);
      expect(firebaseStarted, isFalse);
    });
  });
}

class _NeverRespondingRepository implements AppVersionRepository {
  @override
  Future<AppVersionRow> fetchCurrentPlatformVersion() =>
      Completer<AppVersionRow>().future;
}

class _ThrowingRepository implements AppVersionRepository {
  _ThrowingRepository(this._error);

  final Object _error;

  @override
  Future<AppVersionRow> fetchCurrentPlatformVersion() async => throw _error;
}
