import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/analytics/analytics_preferences_provider.dart';
import 'core/analytics/analytics_service.dart';
import 'core/i18n/locale_preference_provider.dart';
import 'core/network/env_config.dart';
import 'core/network/timeout_http_client.dart';
import 'core/notifications/notification_providers.dart';
import 'core/notifications/push_token_registrar.dart';
import 'core/router/app_router.dart';
import 'core/sync/pending_write_sync_hook_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/display_text.dart';
import 'core/widgets/snack_bar_aware_scaffold_messenger.dart';
import 'core/widgets/system_bars.dart';
import 'features/app_update/domain/app_version_status.dart';
import 'features/app_update/presentation/force_update_screen.dart';
import 'features/app_update/presentation/providers/app_version_providers.dart';
import 'features/character_creation/presentation/providers/character_creation_catalog_preloader.dart';
import 'features/characters/presentation/providers/character_providers.dart';
import 'features/characters/presentation/providers/character_write_sync_coordinator.dart';
import 'features/combat/presentation/combat_callout_host.dart';
import 'features/combat/presentation/providers/grimoire_groups_providers.dart';
import 'features/profile/presentation/widgets/account_locale_reporter.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // `runApp` est appelé avant toute initialisation asynchrone (Supabase,
  // Firebase) : c'est `AppBootstrap` (ci-dessous), pas `main`, qui les
  // attend désormais, pour pouvoir afficher [SplashScreen] pendant ce délai
  // au lieu de laisser Flutter démarré mais rien affiché (l'ancien splash
  // natif de `flutter_native_splash` bascule directement sur cet écran vide
  // le temps du `await Supabase.initialize(...)` bloquant qui précédait
  // `runApp` ici) — voir `docs/cahier-des-charges/05-ux-navigation.md` et
  // `09-maquettes-captures.md` section "Lancement — Splash".
  runApp(const ProviderScope(child: AppBootstrap()));
}

/// Résultat de [_initializeSupabaseAndFirebase] (ou de tout `initialize`
/// substitué en test, voir [AppBootstrap.initialize]) : [supabaseReady]
/// conditionne l'accès à [NexusJdrApp] (voir la doc de cette fonction),
/// [firebaseAnalyticsReady]/[postHogReady] portent la disponibilité réelle
/// des deux SDK d'analytics — [AppBootstrap] les injecte dans
/// `analyticsAvailabilityProvider` (`core/analytics/
/// analytics_preferences_provider.dart`) via un `ProviderScope` imbriqué
/// autour de `child`, voir la doc de classe d'`AnalyticsAvailability`
/// (`core/analytics/analytics_service.dart`) pour le rationale complet.
typedef BootstrapResult = ({
  bool supabaseReady,
  bool firebaseAnalyticsReady,
  bool postHogReady,
});

/// Délai maximal accordé à chaque SDK **secondaire**, en bloc (PostHog ;
/// Firebase Core+Analytics+Crashlytics), lancés en parallèle.
const Duration secondaryInitTimeout = Duration(seconds: 5);

/// Borne [step] (appel de plateforme d'un SDK secondaire) à
/// [secondaryInitTimeout] : une `TimeoutException` est levée au-delà, que le
/// `catch` de [_initializeSupabaseAndFirebase] traite comme un échec de ce SDK
/// (non disponible pour la session, jamais bloquant).
///
/// Ces appels (canaux natifs) n'ont aucun délai propre : s'ils ne répondent
/// jamais (Play Services absent ou en cours de mise à jour, émulateur neuf),
/// le `FutureBuilder` d'[AppBootstrap] garderait [SplashScreen] indéfiniment
/// pour un SDK qui n'est pas nécessaire à l'usage hors ligne.
@visibleForTesting
Future<T> boundSecondaryInit<T>(Future<T> step) =>
    step.timeout(secondaryInitTimeout);

/// Initialise Supabase, PostHog puis, sur Android, Firebase (Core +
/// Analytics + Crashlytics) — logique d'initialisation par défaut
/// d'[AppBootstrap], extraite en fonction top-level pour rester substituable
/// en test (voir [AppBootstrap.initialize]).
///
/// **Analytics produit** (`core/analytics/`, décision chef de projet RGPD) :
/// PostHog démarre indépendamment de Supabase/Firebase, sur toute
/// plateforme cible, dès que `EnvConfig.isPostHogConfigured` est vrai ;
/// Firebase Analytics démarre dans le même bloc/`try` que
/// `Firebase.initializeApp` ci-dessous (donc Android uniquement pour
/// l'instant, même garde que les notifications push).
///
/// La préférence locale déjà persistée ("Partager mes données d'usage",
/// `features/profile/presentation/profile_privacy_screen.dart`) est lue
/// **avant** de démarrer l'un ou l'autre SDK — directement via
/// `SharedPreferences.getInstance()` plutôt que via
/// `AnalyticsPreferencesController` (provider Riverpod non accessible à ce
/// stade du bootstrap, aucun arbre de widgets/`ProviderContainer` construit
/// ici ; ce contrôleur relira ensuite la même clé une fois l'app montée,
/// déjà cohérente avec ce qui est lu ici) — et appliquée dès la
/// configuration initiale de chaque SDK (`PostHogConfig.optOut`,
/// `FirebaseAnalytics.setAnalyticsCollectionEnabled`) plutôt qu'après coup :
/// les deux SDK capturent par défaut un événement de cycle de vie dès leur
/// initialisation (`captureApplicationLifecycleEvents`/collecte automatique
/// Firebase, tous deux activés par défaut) — lire la préférence après avoir
/// démarré les SDK laisserait donc filer au moins un événement vers un SDK
/// externe même pour un utilisateur ayant explicitement désactivé le
/// partage, ce qui contredirait "désactivable à tout moment" (zéro collecte
/// une fois désactivée). `AnalyticsService.setEnabled`/`Posthog().disable()`
/// restent nécessaires pour la bascule EN COURS DE SESSION
/// (`AnalyticsPreferencesController.setEnabled`), mais plus pour ce chemin
/// de démarrage.
///
/// Un échec de l'un ou l'autre SDK d'analytics (secondaire) ne doit jamais
/// empêcher l'app de démarrer, même rationale de résilience que
/// Supabase/Firebase ci-dessous.
///
/// [BootstrapResult.supabaseReady] vaut `true` si `Supabase.initialize` a
/// réussi (et donc si `Supabase.instance.client` est sûr d'accès), `false`
/// sinon — [AppBootstrap] s'en sert pour décider s'il peut construire
/// [NexusJdrApp] (dont le routeur lit `Supabase.instance.client` dès sa
/// construction, via `core/network/supabase_client_provider.dart`) ou doit
/// rester sur un écran de repli : `Supabase.instance.client` est un champ
/// `late`, son accès avant une initialisation réussie lève un
/// `LateInitializationError` **non lié aux `assert`** (donc pas retiré en
/// release) — contrairement à ce qu'un ancien commentaire ici laissait
/// entendre, laisser passer vers [NexusJdrApp] après un échec de
/// `Supabase.initialize` plante réellement, dans tous les modes de build.

Future<BootstrapResult> _initializeSupabaseAndFirebase() => initializeSdks();

Future<void> _defaultInitSupabase() async {
  assert(
    EnvConfig.isConfigured,
    'SUPABASE_URL / SUPABASE_ANON_KEY manquants : lancer avec '
    '--dart-define-from-file=config/<flavor>.json (voir config/README.md).',
  );
  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    // Le nom de variable d'environnement `SUPABASE_ANON_KEY` (voir
    // config/README.md) est conservé pour rester cohérent avec l'app web
    // (`NEXT_PUBLIC_SUPABASE_ANON_KEY`), mais supabase_flutter attend
    // désormais ce paramètre sous le nom `publishableKey` (anonKey est
    // dépréciée).
    publishableKey: EnvConfig.supabaseAnonKey,
    // Dette D12 : délai global de 15s sur toute requête HTTP sortante
    // (Postgrest, GoTrue, Storage...) — voir la doc de classe de
    // `TimeoutHttpClient`.
    httpClient: TimeoutHttpClient(),
  );
}

Future<bool> _defaultReadAnalyticsEnabled() async {
  final preferences = await SharedPreferences.getInstance();
  return preferences.getBool(analyticsEnabledPrefsKey) ?? true;
}

Future<void> _defaultStartPostHog(bool analyticsEnabled) => Posthog().setup(
  PostHogConfig(EnvConfig.postHogApiKey)
    ..host = EnvConfig.postHogHost
    ..optOut = !analyticsEnabled,
);

/// Firebase Core + Analytics + Crashlytics, d'un seul tenant (borné **en bloc**
/// par l'appelant). [isAbandoned] devient vrai si l'appelant a renoncé
/// (délai écoulé) : Crashlytics n'est alors jamais branché, pour qu'un SDK
/// déclaré indisponible ne s'active pas en cours de session.
Future<void> _defaultStartFirebase(
  bool analyticsEnabled,
  bool Function() isAbandoned,
) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(
    analyticsEnabled,
  );
  if (isAbandoned()) return;

  // Remontée de plantage (dette D13, `docs/dette-technique.md`) —
  // Crashlytics ne peut s'initialiser qu'une fois `Firebase.initializeApp`
  // réussi, donc dans ce même bloc/`try`, juste après Firebase Analytics
  // ci-dessus. Collecte coupée en debug (`!kDebugMode`) pour ne pas
  // polluer le dashboard avec des crashes de développement — même
  // principe que `PostHogConfig.optOut`/`setAnalyticsCollectionEnabled`
  // plus haut, mais piloté par le mode de build plutôt que par la
  // préférence utilisateur "Partager mes données d'usage" (un crash est
  // un défaut de l'app à corriger, pas une donnée d'usage).
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
    !kDebugMode,
  );
  if (isAbandoned()) return;

  // Gestionnaires globaux (pattern standard documenté par le package) :
  // `FlutterError.onError` couvre les erreurs levées pendant le cycle de
  // build/layout/paint Flutter, `PlatformDispatcher.instance.onError`
  // couvre tout le reste (code asynchrone hors framework, ex. un
  // `Future` qui échoue sans jamais être attendu). Aucun des deux n'est
  // personnalisé ailleurs dans ce dépôt (seuls des appels ponctuels à
  // `FlutterError.reportError` existent, qui invoquent justement
  // `FlutterError.onError` — donc on chaîne vers le handler déjà en
  // place, `FlutterError.presentError` par défaut, pour ne jamais perdre
  // le dump console existant en plus de l'envoi à Crashlytics).
  //
  // `recordError(..., fatal: true)` plutôt que `recordFlutterFatalError` :
  // ce dernier délègue en interne à `recordFlutterError`, qui appelle
  // lui-même `FlutterError.presentError(details)` avant d'enregistrer
  // dans Crashlytics (voir le code source du plugin
  // `firebase_crashlytics`) — avec `previousOnError` qui vaut par défaut
  // `FlutterError.presentError`, l'appeler ensuite aurait dupliqué le
  // dump console à chaque erreur fatale au lieu de le préserver une
  // seule fois.
  final previousOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    FirebaseCrashlytics.instance.recordError(
      details.exception,
      details.stack,
      fatal: true,
      information: [details.toString()],
      // `printDetails: false` (relecture code-reviewer, dette D13) :
      // sans ce flag, le plugin imprime lui-même un second dump
      // (format « FIREBASE CRASHLYTICS ») en mode debug, en plus de
      // celui de `previousOnError` (`FlutterError.presentError`) ci-
      // dessous — pas un doublon du même dump (voir le commentaire
      // au-dessus sur `recordFlutterFatalError`), juste une console
      // plus propre en debug.
      printDetails: false,
    );
    previousOnError?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
    return true;
  };
}

/// Corps de [_initializeSupabaseAndFirebase], avec les étapes substituables
/// (paramètres : valeurs par défaut = comportement de production) pour tester
/// que des SDK qui ne répondent jamais ne retardent pas le premier écran.
///
/// PostHog et Firebase démarrent **en parallèle** après Supabase, chacun borné
/// **en bloc** par [secondaryInitTimeout] (un seul délai pour tout Firebase) :
/// pire cas avant le premier écran = ce délai, pas la somme des étapes. Une
/// étape expirée ou en échec = SDK indisponible (`ready` faux), jamais de
/// plantage.
@visibleForTesting
Future<BootstrapResult> initializeSdks({
  Future<void> Function()? initSupabase,
  Future<bool> Function()? readAnalyticsEnabled,
  Future<void> Function(bool analyticsEnabled)? startPostHog,
  Future<void> Function(bool analyticsEnabled, bool Function() isAbandoned)?
  startFirebase,
  bool? postHogConfigured,
  bool? firebaseSupported,
}) async {
  var supabaseReady = false;
  try {
    await (initSupabase ?? _defaultInitSupabase)();
    supabaseReady = true;
  } catch (error, stackTrace) {
    _reportInitError(error, stackTrace, 'lors de Supabase.initialize');
  }

  // Préférence "Partager mes données d'usage" lue AVANT de démarrer le moindre
  // SDK d'analytics (voir la doc de classe de la fonction ci-dessus) ; défaut
  // `true` comme `AnalyticsPreferencesController.build`.
  var analyticsEnabled = true;
  try {
    analyticsEnabled =
        await (readAnalyticsEnabled ?? _defaultReadAnalyticsEnabled)();
  } catch (error, stackTrace) {
    _reportInitError(
      error,
      stackTrace,
      'lors de la lecture de la préférence analytics persistée',
    );
  }

  var postHogReady = false;
  var firebaseAnalyticsReady = false;
  var firebaseAbandoned = false;

  // Firebase : Android uniquement pour l'instant (`firebase_options.dart` ne
  // couvre pas encore iOS), et seulement si Supabase est prêt.
  final withFirebase =
      firebaseSupported ??
      (supabaseReady &&
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android);

  await Future.wait<void>([
    if (postHogConfigured ?? EnvConfig.isPostHogConfigured)
      () async {
        try {
          await boundSecondaryInit(
            (startPostHog ?? _defaultStartPostHog)(analyticsEnabled),
          );
          postHogReady = true;
        } catch (error, stackTrace) {
          _reportInitError(error, stackTrace, 'lors de Posthog().setup');
        }
      }(),
    if (withFirebase && supabaseReady)
      () async {
        try {
          await boundSecondaryInit(
            (startFirebase ?? _defaultStartFirebase)(
              analyticsEnabled,
              () => firebaseAbandoned,
            ),
          );
          firebaseAnalyticsReady = true;
        } catch (error, stackTrace) {
          firebaseAbandoned = true;
          _reportInitError(error, stackTrace, 'lors de Firebase.initializeApp');
        }
      }(),
  ]);

  return (
    supabaseReady: supabaseReady,
    firebaseAnalyticsReady: firebaseAnalyticsReady,
    postHogReady: postHogReady,
  );
}

void _reportInitError(Object error, StackTrace stackTrace, String context) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'nexus_jdr main',
      context: ErrorDescription(context),
    ),
  );
}

/// Racine réelle de l'app : affiche [SplashScreen] le temps que [initialize]
/// se résolve (Supabase puis, sur Android, Firebase par défaut — voir
/// [_initializeSupabaseAndFirebase]), puis bascule sur [child] ([NexusJdrApp]
/// par défaut) une fois prêt.
///
/// [NexusJdrApp] ne peut pas être construit avant la fin de
/// `Supabase.initialize` : son routeur (`core/router/app_router.dart`) lit
/// `Supabase.instance.client` dès sa construction (via
/// `core/network/supabase_client_provider.dart`) pour calculer la
/// redirection connecté/non connecté, et cet appel lève si `Supabase
/// .initialize` n'a pas encore été résolu — c'est pour ça que ce widget
/// bascule entre deux arbres de widgets distincts (un `MaterialApp` minimal
/// affichant [SplashScreen], puis [child]) plutôt que d'insérer [SplashScreen]
/// comme simple route du router de [NexusJdrApp].
///
/// [initialize] et [child] sont substituables (constructeur, pas de valeur
/// figée) uniquement pour permettre un test de widget de cet enchaînement
/// sans jamais appeler `Supabase.initialize`/`Firebase.initializeApp` pour de
/// vrai ni dépendre d'un `Supabase.instance.client` réel — voir
/// `test/main_test.dart`.
///
/// Une fois [initialize] résolu **avec succès** (`supabaseReady: true`), ce
/// widget vérifie aussi la version installée (`appVersionCheckProvider`,
/// `features/app_update/presentation/providers/app_version_providers.dart`)
/// avant de basculer sur [child] : `AppVersionStatus.updateRequired` affiche
/// `ForceUpdateScreen` à la place (écran bloquant, recettage
/// direction-artistique du 13/09/2026), tout autre statut — y compris un
/// échec de la vérification elle-même, voir la doc de
/// `appVersionCheckProvider` — laisse passer vers [child] normalement.
///
/// **Disponibilité des SDK d'analytics** (`core/analytics/`) : juste avant de
/// basculer effectivement vers [child], ce widget l'enveloppe dans un
/// `ProviderScope` **imbriqué** qui surcharge `analyticsAvailabilityProvider`
/// (`core/analytics/analytics_preferences_provider.dart`) avec
/// [BootstrapResult.firebaseAnalyticsReady]/[BootstrapResult.postHogReady] —
/// voir la doc de classe d'`AnalyticsAvailability`
/// (`core/analytics/analytics_service.dart`) pour le rationale complet de ce
/// mécanisme (impossible d'override le `ProviderScope` racine avant
/// `runApp`, celui-ci étant construit de façon synchrone avant toute
/// résolution asynchrone de [initialize]).
///
/// Si [initialize] résout `supabaseReady: false` (Supabase indisponible), ni
/// la vérification de version ni [child] ne sont construits — tous deux
/// dépendent de `Supabase.instance.client`, qui planterait (voir la doc de
/// [_initializeSupabaseAndFirebase]) — [SupabaseUnavailableScreen] prend le
/// relais à la place, avec un bouton "Réessayer" qui relance [initialize].
@visibleForTesting
class AppBootstrap extends ConsumerStatefulWidget {
  const AppBootstrap({
    this.initialize = _initializeSupabaseAndFirebase,
    this.child = const NexusJdrApp(),
    super.key,
  });

  final Future<BootstrapResult> Function() initialize;
  final Widget child;

  @override
  ConsumerState<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends ConsumerState<AppBootstrap> {
  late Future<BootstrapResult> _initialization = widget.initialize();

  @override
  void initState() {
    super.initState();
    // Imposé d'office à partir d'Android 15 et sur iOS, sans effet avant
    // Android 10.
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  }

  void _retryInitialization() {
    // Corps de bloc, pas d'expression : `setState(() => _initialization =
    // widget.initialize())` renvoie la valeur de l'affectation (le
    // `Future<BootstrapResult>` lui-même), ce que `setState` interprète comme
    // un callback async invalide.
    setState(() {
      _initialization = widget.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Au-dessus de tous les `MaterialApp` de l'app.
    return SystemBars.onLight(
      child: FutureBuilder<BootstrapResult>(
        future: _initialization,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _splashApp();
          }

          // `result == null` couvre `snapshot.hasError` (défense en
          // profondeur : ne devrait pas arriver puisque cette fonction ne
          // laisse plus rien remonter, mais un `initialize` substitué en test
          // pourrait toujours le faire) ; `!result.supabaseReady` couvre
          // l'échec intercepté par [_initializeSupabaseAndFirebase] — dans les
          // deux cas, ni la vérification de version ni [child] ne sont sûrs à
          // construire.
          final result = snapshot.data;
          if (result == null || !result.supabaseReady) {
            return MaterialApp(
              theme: AppTheme.light,
              debugShowCheckedModeBanner: false,
              home: SupabaseUnavailableScreen(onRetry: _retryInitialization),
            );
          }

          final versionCheck = ref.watch(appVersionCheckProvider);
          return versionCheck.when(
            // Toujours affiché plutôt qu'une exception non gérée : un
            // provider `keepAlive` déjà en `AsyncError` (ex. lu une première
            // fois avant que Supabase soit prêt dans un test) ne devrait
            // normalement jamais arriver ici (`appVersionCheckProvider`
            // intercepte lui-même toute exception, voir sa documentation),
            // mais retomber sur [child] reste le choix le plus sûr si jamais
            // c'était le cas — jamais bloquant pour un souci de version.
            error: (error, stackTrace) => _wrapChild(result),
            loading: _splashApp,
            data: (versionResult) {
              if (versionResult.status == AppVersionStatus.updateRequired) {
                // Textes localisés (D141) : même configuration de langue que
                // `NexusJdrApp` (préférence explicite, sinon langue du
                // téléphone, repli français) — cet écran bloquant vit dans son
                // propre `MaterialApp`, hors de celui de l'app.
                return MaterialApp(
                  theme: AppTheme.light,
                  debugShowCheckedModeBanner: false,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localeResolutionCallback: resolveAppLocale,
                  locale: ref.watch(localePreferenceControllerProvider),
                  home: ForceUpdateScreen(
                    installedVersion: versionResult.installedVersion,
                    minimumVersion: versionResult.minimumVersion,
                    storeUrl: versionResult.storeUrl,
                  ),
                );
              }
              return _wrapChild(result);
            },
          );
        },
      ),
    );
  }

  Widget _splashApp() {
    return MaterialApp(
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }

  /// Enveloppe [widget.child] dans un `ProviderScope` imbriqué surchargeant
  /// `analyticsAvailabilityProvider` avec la disponibilité réelle des SDK
  /// d'analytics — voir la doc de classe d'[AppBootstrap].
  ///
  /// Câble aussi ici `pendingWriteSyncHookProvider`
  /// (`core/sync/pending_write_sync_hook_provider.dart`, D31 du registre de
  /// dette technique) vers la vraie implémentation
  /// (`PendingCharacterWriteSyncer.sync`, `features/characters/`) : ce
  /// provider neutre de `core/` reste sans dépendance vers une `feature`
  /// (lu par `features/auth/presentation/providers/auth_providers.dart`),
  /// mais ce `main.dart` est le seul point de composition du dépôt qui
  /// connaît déjà toutes les `features` — c'est donc ici, et nulle part
  /// ailleurs, que les deux sont reliés pour de vrai. `widget.child`
  /// (`NexusJdrApp` par défaut) est le premier endroit du dépôt où
  /// `authRepositoryProvider` est effectivement lu (après confirmation que
  /// Supabase est prêt), donc l'`override` posé sur ce `ProviderScope`
  /// imbriqué s'applique bien avant toute lecture réelle.
  Widget _wrapChild(BootstrapResult result) {
    return ProviderScope(
      overrides: [
        analyticsAvailabilityProvider.overrideWithValue(
          AnalyticsAvailability(
            firebaseAnalyticsReady: result.firebaseAnalyticsReady,
            postHogReady: result.postHogReady,
          ),
        ),
        pendingWriteSyncHookProvider.overrideWith(
          (ref) =>
              () => ref.read(pendingCharacterWriteSyncerProvider).sync(),
        ),
      ],
      child: widget.child,
    );
  }
}

/// Repli minimal si [_initializeSupabaseAndFirebase] échoue — cas rare (ex.
/// configuration `SUPABASE_URL` malformée), mais [NexusJdrApp] ne peut pas
/// être construit dans cet état (voir la doc de classe d'[AppBootstrap]).
/// Volontairement sommaire (pas de maquette dédiée à cet état, contrairement
/// à [ForceUpdateScreen]/[SplashScreen]) : juste de quoi ne jamais laisser
/// l'utilisateur face à un écran figé sans recours.
@visibleForTesting
class SupabaseUnavailableScreen extends StatelessWidget {
  const SupabaseUnavailableScreen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.light.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Impossible de démarrer l\'application. Vérifie ta '
                  'connexion et réessaie.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onRetry,
                  // Palier control (x1,5) : le style display vient du thème.
                  child: const DisplayText(
                    'Réessayer',
                    tier: DisplayTier.control,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Point d'entrée de l'application "Nexus JDR — Personnages".
class NexusJdrApp extends ConsumerWidget {
  const NexusJdrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    // Instancie tôt (`keepAlive`) le coordinateur de synchro hors-ligne
    // PV, pour toute la durée de l'app — voir
    // `character_write_sync_coordinator.dart`.
    ref.watch(characterWriteSyncCoordinatorProvider);
    // Instancie tôt (`keepAlive`) le préchargeur des catalogues de
    // référence de l'assistant de création, pour toute la durée de l'app —
    // voir `character_creation_catalog_preloader.dart`.
    ref.watch(characterCreationCatalogPreloaderProvider);
    // Instancie tôt (`keepAlive`) le câblage des notifications push
    // (jeton FCM, réception au premier plan, tap sur notification), pour
    // toute la durée de l'app — voir `push_token_registrar.dart`.
    ref.watch(pushTokenRegistrarProvider);
    // Combat mené depuis Grimoire : suivi de tous les groupes du joueur tant
    // que l'app est au premier plan (un canal par groupe, aucun en
    // arrière-plan), pour le signal global de combat — voir
    // `grimoire_groups_providers.dart`.
    ref.watch(grimoireGroupsFollowerProvider);
    // Lue ici (jamais dans la fermeture `builder`, hors de `build`).
    final scaffoldMessengerKey = ref.watch(scaffoldMessengerKeyProvider);

    return MaterialApp.router(
      title: 'Nexus JDR — Personnages',
      theme: AppTheme.light,
      routerConfig: router,
      // Au-dessus du navigateur, sous les `Localizations` de l'app :
      // - le messager des `SnackBar` de l'app, avec la clé globale
      //   (`notification_providers.dart::scaffoldMessengerKeyProvider`, seul
      //   point d'accès à un `ScaffoldMessengerState` hors de tout
      //   `BuildContext` d'écran) : il expose la `SnackBar` affichée, que le
      //   signal global de combat ne couvre jamais ;
      // - la langue affichée recopiée dans le compte (notifications push dans
      //   la langue du joueur) ;
      // - le signal global de combat (`docs/combat-grimoire-ui.md` §6).
      builder: (context, child) => SnackBarAwareScaffoldMessenger(
        key: scaffoldMessengerKey,
        child: AccountLocaleReporter(
          child: CombatCalloutHost(child: child ?? const SizedBox.shrink()),
        ),
      ),
      // Chantier "traduction de l'app" Phase A — infrastructure `.arb`
      // uniquement (voir `core/i18n/locale_preference_provider.dart` et
      // `features/profile/presentation/profile_language_screen.dart`) : le
      // reste des textes de l'app est encore en dur en français (Phase B).
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // `AppLocalizations.supportedLocales` est généré par `flutter
      // gen-l10n` par ordre alphabétique (`[en, fr]`), pas par ordre de
      // déclaration de `l10n.yaml`/`app_fr.arb` : l'algorithme de résolution
      // par défaut de Flutter (`basicLocaleListResolution`) replierait donc
      // sur l'anglais — `supportedLocales.first` — pour un appareil dans une
      // langue ni FR ni EN, alors que le français est la langue de repli
      // voulue (décision déjà actée, voir le chantier). Callback explicite
      // plutôt que de supposer ce comportement par défaut.
      localeResolutionCallback: resolveAppLocale,
      // `null` laisse `localeResolutionCallback` ci-dessus résoudre la
      // langue selon l'appareil ; une valeur explicite (`setLocale` dans
      // `LocalePreferenceController`) force cette langue indépendamment du
      // téléphone.
      locale: ref.watch(localePreferenceControllerProvider),
    );
  }
}

/// Résolution de la langue de l'app : langue du téléphone si FR ou EN, sinon
/// français. `AppLocalizations.supportedLocales` est généré par ordre
/// alphabétique (`[en, fr]`) : l'algorithme par défaut de Flutter replierait
/// donc sur l'anglais pour une langue ni FR ni EN, alors que le français est
/// la langue de repli voulue. Partagé par `NexusJdrApp` et l'écran de mise à
/// jour obligatoire (`MaterialApp` distinct).
@visibleForTesting
Locale resolveAppLocale(
  Locale? deviceLocale,
  Iterable<Locale> supportedLocales,
) {
  if (deviceLocale != null) {
    for (final supported in supportedLocales) {
      if (supported.languageCode == deviceLocale.languageCode) {
        return supported;
      }
    }
  }
  return const Locale('fr');
}
