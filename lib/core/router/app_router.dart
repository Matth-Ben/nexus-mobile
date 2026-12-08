import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/character_creation/presentation/ability_score_step_screen.dart';
import '../../features/character_creation/presentation/add_class_step_screen.dart';
import '../../features/character_creation/presentation/appearance_and_backstory_step_screen.dart';
import '../../features/character_creation/presentation/asi_step_screen.dart';
import '../../features/character_creation/presentation/background_step_screen.dart';
import '../../features/character_creation/presentation/class_choice_step_screen.dart';
import '../../features/character_creation/presentation/class_feature_choice_loop_screen.dart';
import '../../features/character_creation/presentation/class_step_screen.dart';
import '../../features/character_creation/presentation/edition_step_screen.dart';
import '../../features/character_creation/presentation/equipment_step_screen.dart';
import '../../features/character_creation/presentation/expertise_step_screen.dart';
import '../../features/character_creation/presentation/invocations_step_screen.dart';
import '../../features/character_creation/presentation/level_step_screen.dart';
import '../../features/character_creation/presentation/lineage_step_screen.dart';
import '../../features/character_creation/presentation/multiclass_choice_loop_screen.dart';
import '../../features/character_creation/presentation/race_step_screen.dart';
import '../../features/character_creation/presentation/skills_and_tools_step_screen.dart';
import '../../features/character_creation/presentation/spells_step_screen.dart';
import '../../features/character_creation/presentation/subclass_step_screen.dart';
import '../../features/character_creation/presentation/subrace_step_screen.dart';
import '../../features/character_creation/presentation/summary_step_screen.dart';
import '../../features/character_sharing/presentation/character_share_screen.dart';
import '../../features/character_sharing/presentation/shared_character_view_screen.dart';
import '../../features/characters/presentation/character_detail_screen.dart';
import '../../features/characters/presentation/character_list_screen.dart';
import '../../features/characters/presentation/level_up_screen.dart';
import '../../features/combat/presentation/combat_screen.dart';
import '../../features/groups/presentation/group_character_reassignment_screen.dart';
import '../../features/groups/presentation/group_create_screen.dart';
import '../../features/groups/presentation/group_join_screen.dart';
import '../../features/groups/presentation/group_list_screen.dart';
import '../../features/groups/presentation/group_screen.dart';
import '../../features/groups/presentation/group_settings_screen.dart';
import '../../features/join_story/presentation/join_character_step_screen.dart';
import '../../features/join_story/presentation/join_code_step_screen.dart';
import '../../features/join_story/presentation/join_confirmation_step_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/profile_credits_screen.dart';
import '../../features/profile/presentation/profile_delete_account_screen.dart';
import '../../features/profile/presentation/profile_edit_screen.dart';
import '../../features/profile/presentation/profile_faq_screen.dart';
import '../../features/profile/presentation/profile_help_screen.dart';
import '../../features/profile/presentation/profile_language_screen.dart';
import '../../features/profile/presentation/profile_legal_screen.dart';
import '../../features/profile/presentation/profile_notifications_screen.dart';
import '../../features/profile/presentation/profile_privacy_policy_screen.dart';
import '../../features/profile/presentation/profile_privacy_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/xml_import/presentation/xml_import_review_screen.dart';
import '../analytics/analytics_preferences_provider.dart';
import '../network/supabase_client_provider.dart';
import 'route_observer_provider.dart';
import 'route_stack_observer.dart';

part 'app_router.g.dart';

/// Nom de la route de l'écran Combat d'un groupe (`/groups/:id/combat`) : le
/// signal global de combat ne s'affiche jamais sur l'écran du groupe concerné
/// (`docs/combat-grimoire-ui.md` §6).
const String kGroupCombatRouteName = 'group-combat';

/// Routes des écrans « scène » (fond bois sombre, `SceneScaffold`) : accueil,
/// connexion, montée de niveau, liste des groupes, présentation de l'app. Le
/// signal global de combat y prend le cadre et l'ombre des cartes sur fond
/// scène (revue visuelle du 24/11/2026).
const Set<String> kSceneRouteNames = {
  'character-list',
  'login',
  'character-level-up',
  'group-list',
  'onboarding',
};

/// Routeur applicatif : redirige automatiquement `/login` ↔ `/` selon
/// l'état d'authentification Supabase, conformément à l'arborescence
/// générale de `docs/cahier-des-charges/05-ux-navigation.md`
/// (non connecté → connexion, connecté → liste des groupes — inversion
/// accueil Groupes/Personnages, ticket Project #7 du 08/12/2026, feu vert
/// Matthias le 08/12/2026 : `GroupListScreen` est désormais l'écran racine,
/// `CharacterListScreen` un écran poussé par-dessus elle, voir les routes
/// `group-list`/`character-list` ci-dessous).
///
/// `go_router` est un choix technique assumé pour la suite de la Phase 2 :
/// l'assistant de création (étapes) et la fiche personnage (onglets) auront
/// besoin d'une navigation déclarative par route plutôt que d'une pile de
/// `Navigator.push` manuelle — à signaler au chef de projet si un autre
/// choix était préféré, ce point n'était pas tranché dans le cahier des
/// charges.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  final refreshListenable = _GoRouterRefreshStream(
    client.auth.onAuthStateChange,
  );
  ref.onDispose(refreshListenable.dispose);
  final analyticsAvailability = ref.watch(analyticsAvailabilityProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshListenable,
    // Voir `route_observer_provider.dart` : permet à `CharacterListScreen`
    // (et tout futur écran équivalent) de se rafraîchir via
    // `RouteAware.didPopNext` au retour d'une route poussée par-dessus lui,
    // sans avoir à chasser chaque point d'écriture qui pourrait la rendre
    // obsolète.
    //
    // `FirebaseAnalyticsObserver`/`PosthogObserver` (analytics produit,
    // `core/analytics/`) : ajoutés uniquement si le SDK correspondant est
    // effectivement démarré (`analyticsAvailabilityProvider`, voir la doc de
    // classe d'`AnalyticsAvailability`) — jamais un observateur pointant vers
    // un SDK non initialisé. Les deux lisent `RouteSettings.name` (`state
    // .name` posé par `go_router` sur chaque `GoRoute`, voir
    // `GoRouteInformationParser`) : chaque `GoRoute` de ce fichier porte
    // désormais un `name:` explicite (kebab-case, dérivé du chemin) pour que
    // ces observateurs remontent bien un événement d'écran automatique à
    // chaque navigation, en plus des événements explicites
    // (`AnalyticsService.trackEvent`).
    observers: [
      ref.watch(routeObserverProvider),
      // Pile des routes (page visible, feuille modale ouverte) : lue par le
      // signal global de combat posé au-dessus du navigateur — voir
      // `route_stack_observer.dart`.
      ref.watch(routeStackObserverProvider),
      if (analyticsAvailability.firebaseAnalyticsReady)
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      if (analyticsAvailability.postHogReady) PosthogObserver(),
    ],
    redirect: (context, state) => computeAuthRedirect(
      isLoggedIn: client.auth.currentSession != null,
      // `state.uri` (pas `state.matchedLocation`, qui omet la query) : la
      // reprise du parcours "Rejoindre une histoire" après connexion a
      // besoin du code d'invitation porté par la query (`?code=...`), voir
      // la documentation de [computeAuthRedirect].
      location: state.uri.toString(),
      // Dérivé de `user_metadata`, jamais d'un provider dédié : réévalué
      // automatiquement à chaque connexion/déconnexion comme le reste de ce
      // `redirect` (déjà branché sur `refreshListenable` via
      // `onAuthStateChange`), mais PAS après un simple
      // `AuthRepository.markOnboardingSeen()` seul (pas de changement de
      // session) — voir la doc de classe d'`OnboardingScreen`, qui navigue
      // donc elle-même en sortie plutôt que de compter sur une
      // réévaluation automatique de ce redirect.
      needsOnboarding:
          client.auth.currentUser?.userMetadata?['onboarding_completed'] !=
          true,
    ),
    routes: [
      GoRoute(
        // Écran "Personnages" (`features/characters/`) — chemin
        // `/characters` depuis l'inversion accueil Groupes/Personnages
        // (ticket Project #7 du 08/12/2026) : ce n'est plus l'écran racine,
        // `GroupListScreen` (route `/` ci-dessous) l'est désormais. Poussée
        // depuis `GroupListScreen` (`_ViewCharactersButton`, bouton "Voir
        // mes personnages") et reste le point d'entrée de tout le
        // sous-arbre `/characters/*` (détail, partage, création, montée de
        // niveau...). Nom de route inchangé (`character-list`) pour ne pas
        // casser un éventuel suivi analytics déjà branché dessus.
        name: 'character-list',
        path: '/characters',
        builder: (context, state) => const CharacterListScreen(),
      ),
      GoRoute(
        name: 'login',
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        // Carousel de bienvenue/onboarding (`features/onboarding/`) —
        // atteint soit forcé par [computeAuthRedirect] (`needsOnboarding`,
        // première connexion qui suit l'introduction de cette
        // fonctionnalité), soit poussé volontairement depuis "Profil > Aide
        // et support > Revoir la présentation de l'app"
        // (`profile_help_screen.dart`) — voir la doc de classe
        // d'`OnboardingScreen`.
        name: 'onboarding',
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        // Point d'entrée d'une création BRAND NEW, chantier "choix
        // d'édition 2014/2024 par personnage" (`EditionStepScreen`, étape
        // 1/10, AVANT `RaceStepScreen`) — poussée par `CharacterListScreen`
        // ("+ Créer"), `JoinCharacterStepScreen` ("+ Créer un nouveau
        // personnage") et `GroupCharacterReassignmentScreen` ("Créer un
        // personnage"). Jamais en mode modification : `startCharacterEdit`
        // (`widgets/character_edit_flow.dart`) pousse directement
        // `/characters/new` (Race) ci-dessous, l'édition d'un personnage
        // existant étant déjà figée.
        name: 'character-creation-edition',
        path: '/characters/new/edition',
        builder: (context, state) => const EditionStepScreen(),
      ),
      GoRoute(
        // Étape 2/10 "Race" — atteinte depuis `EditionStepScreen._submit`
        // pour une création BRAND NEW, ou directement en mode modification
        // (`startCharacterEdit`, voir la route `/characters/new/edition`
        // ci-dessus) : ce chemin direct ne revisite jamais le choix
        // d'édition, déjà figé pour un personnage existant.
        name: 'character-creation-race',
        path: '/characters/new',
        builder: (context, state) => const RaceStepScreen(),
      ),
      GoRoute(
        // Atteinte uniquement depuis '/characters/new' (étape 2/10 "Race")
        // quand la race choisie a des sous-races (`RaceStepScreen._submit`)
        // — sinon '/characters/new/step-2' est atteinte directement.
        name: 'character-creation-subrace',
        path: '/characters/new/subrace',
        builder: (context, state) => const SubraceStepScreen(),
      ),
      GoRoute(
        // Atteinte uniquement depuis '/characters/new' (étape 2/10 "Race")
        // quand la race choisie a des lignées 2024 à choisir SANS sous-race
        // (`RaceStepScreen._submit`, voir `LineageChoiceCatalog.isConcerned`)
        // — Drakéide, Tieffelin, Goliath à ce jour, jamais l'Elfe (qui a des
        // sous-races) ni le Gnome/le Génasi (lignée déduite automatiquement
        // de la sous-race choisie).
        name: 'character-creation-lineage',
        path: '/characters/new/lineage',
        builder: (context, state) => const LineageStepScreen(),
      ),
      GoRoute(
        name: 'character-creation-class',
        path: '/characters/new/step-2',
        builder: (context, state) => const ClassStepScreen(),
      ),
      GoRoute(
        // Atteinte uniquement depuis '/characters/new/step-2' (étape 2
        // "Classe") quand la classe choisie a une sous-classe au niveau 1
        // (`ClassStepScreen._submit`) — sinon '/characters/new/step-3' est
        // atteinte directement.
        name: 'character-creation-subclass',
        path: '/characters/new/subclass',
        builder: (context, state) => const SubclassStepScreen(),
      ),
      GoRoute(
        // Correctif D99 (`docs/dette-technique.md`) : choix nommé de classe
        // dès le niveau 1, poussée depuis deux points distincts, jamais
        // toutes les deux à la fois pour un même personnage (voir la doc de
        // classe de `ClassChoiceStepScreen`) :
        // - Guerrier/Rôdeur (Style de combat/Ennemi juré), depuis
        //   '/characters/new/step-2' (`ClassStepScreen._submit`), juste
        //   après le choix de classe ;
        // - Roublard (Expertise), depuis '/characters/new/step-5'
        //   (`SkillsAndToolsStepScreen._submit`), après les choix de
        //   compétences de cette étape.
        name: 'character-creation-class-choice',
        path: '/characters/new/class-choice',
        builder: (context, state) => const ClassChoiceStepScreen(),
      ),
      GoRoute(
        // Nouvelle étape 4/11 "Niveau" (ticket Project #7 "Créer des
        // personnages de niveau supérieur à 1") — atteinte depuis
        // '/characters/new/step-2' (`ClassStepScreen._submit`),
        // '/characters/new/subclass' (`SubclassStepScreen._submit`) ou
        // '/characters/new/class-choice' (`ClassChoiceStepScreen._submit`,
        // Guerrier/Rôdeur) en création, JAMAIS en modification (un
        // personnage existant garde son niveau courant, modifié uniquement
        // via `LevelUpScreen` — voir `CharacterEditSessionController`).
        name: 'character-creation-level',
        path: '/characters/new/level',
        builder: (context, state) => const LevelStepScreen(),
      ),
      GoRoute(
        // Second écran de l'étape "Niveau" (bouton "+ Ajouter une classe"),
        // ne fait pas avancer le compteur d'étape — voir la doc de classe de
        // `AddClassStepScreen`.
        name: 'character-creation-level-add-class',
        path: '/characters/new/level/add-class',
        builder: (context, state) => const AddClassStepScreen(),
      ),
      GoRoute(
        // Boucle généralisée "Sous-classe"/"Choix nommé" (ticket Project #7
        // PR 2/6, `docs/spec-creation-niveau-n.md` section 3) — atteinte
        // depuis '/characters/new/level' (`LevelStepScreen._submit`) ou
        // '/characters/new/level/add-class' en création UNIQUEMENT (jamais
        // en modification, même garde que '/characters/new/level' —
        // `CharacterEditSessionController`). Voir la doc de classe de
        // `MulticlassChoiceLoopScreen` pour le rationale de cette position
        // (APRÈS l'étape "Niveau", qui doit connaître le build complet
        // avant de pouvoir vérifier le seuil de sous-classe de chaque
        // classe additionnelle).
        name: 'character-creation-multiclass-choices',
        path: '/characters/new/level/class-choices',
        builder: (context, state) => const MulticlassChoiceLoopScreen(),
      ),
      GoRoute(
        // Boucle généralisée "Groupe A" (Manœuvres/Tirs arcaniques/Runes/
        // Disciplines élémentaires/Métamagie/Infusions) — ticket Project
        // #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 1. 3ᵉ
        // écran de l'étape 4 "Niveau", poussée par
        // '/characters/new/level/class-choices'
        // (`MulticlassChoiceLoopScreen._submit`) à la place de
        // '/characters/new/step-3' quand au moins une des 6 mécaniques est
        // déclenchée par au moins une classe du build.
        name: 'character-creation-class-features',
        path: '/characters/new/level/class-features',
        builder: (context, state) => const ClassFeatureChoiceLoopScreen(),
      ),
      GoRoute(
        name: 'character-creation-background',
        path: '/characters/new/step-3',
        builder: (context, state) => const BackgroundStepScreen(),
      ),
      GoRoute(
        name: 'character-creation-ability-scores',
        path: '/characters/new/step-4',
        builder: (context, state) => const AbilityScoreStepScreen(),
      ),
      GoRoute(
        // Second écran de l'étape "Caractéristiques" (ticket Project #7 PR
        // 3/6, `docs/spec-creation-niveau-n.md` section 4), ne fait pas
        // avancer le compteur d'étape — voir la doc de classe d'
        // `AsiStepScreen` pour le rationale de cette position (a besoin des
        // scores finaux résolus par `AbilityScoreStepScreen`). Atteinte
        // depuis '/characters/new/step-4' UNIQUEMENT quand le build a au
        // moins un seuil ASI atteint, jamais en modification.
        name: 'character-creation-asi',
        path: '/characters/new/asi',
        builder: (context, state) => const AsiStepScreen(),
      ),
      GoRoute(
        name: 'character-creation-skills-tools',
        path: '/characters/new/step-5',
        builder: (context, state) => const SkillsAndToolsStepScreen(),
      ),
      GoRoute(
        // Écran fusionné "Expertise" (Roublard niveau >= 6 et/ou Barde,
        // Groupe C) — ticket Project #7 PR 5/6,
        // `docs/spec-choix-classe-avances.md` section 3. 2ᵉ écran de
        // continuation de l'étape 5 "Compétences et outils", poussée par
        // '/characters/new/step-5' (`SkillsAndToolsStepScreen._submit`) ou
        // '/characters/new/class-choice' (`ClassChoiceStepScreen._submit`,
        // branche Expertise niveau 1 du Roublard) quand le quota combiné
        // est > 0.
        name: 'character-creation-expertise-level-n',
        path: '/characters/new/step-5/expertise',
        builder: (context, state) => const ExpertiseStepScreen(),
      ),
      GoRoute(
        name: 'character-creation-spells',
        path: '/characters/new/step-6',
        builder: (context, state) => const SpellsStepScreen(),
      ),
      GoRoute(
        // Écran dédié "Invocations" (Occultiste, Groupe B) — ticket Project
        // #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 2. 2ᵉ
        // écran de continuation de l'étape 6 "Sorts", poussée par
        // '/characters/new/step-6' (`MulticlassSpellsStepView._submit`)
        // juste APRÈS la résolution du Pacte, quand le quota d'invocations
        // est > 0.
        name: 'character-creation-invocations',
        path: '/characters/new/step-6/invocations',
        builder: (context, state) => const InvocationsStepScreen(),
      ),
      GoRoute(
        // Atteinte directement depuis l'étape 6/10 pour une classe non
        // lanceuse de sorts (`SkillsAndToolsStepScreen._submit` saute
        // l'étape 7/10) — voir `domain/spellcasting_rules.dart`.
        name: 'character-creation-equipment',
        path: '/characters/new/step-7',
        builder: (context, state) => const EquipmentStepScreen(),
      ),
      GoRoute(
        name: 'character-creation-appearance-backstory',
        path: '/characters/new/step-8',
        builder: (context, state) => const AppearanceAndBackstoryStepScreen(),
      ),
      GoRoute(
        // Étape 10/10 "Récapitulatif" : dernière étape, seule à écrire en
        // base (voir `presentation/summary_step_screen.dart`).
        name: 'character-creation-summary',
        path: '/characters/new/step-9',
        builder: (context, state) => const SummaryStepScreen(),
      ),
      GoRoute(
        // Écran de vérification de l'import XML aidedd.org
        // (`features/xml_import/`) : poussée avec `extra` (nom de fichier +
        // contenu XML déjà lu par le sélecteur de fichier natif,
        // `CharacterListScreen._startXmlImport`) — premier usage d'`extra`
        // dans ce dépôt (voir la doc de `LevelUpScreen`, qui avait
        // volontairement évité `extra` au profit d'un paramètre de requête
        // pour un flux plus simple) : un contenu de fichier XML entier
        // n'a pas vocation à transiter par l'URL ni à être deep-linké,
        // contrairement au niveau ciblé d'une montée de niveau — choix
        // technique signalé au chef de projet plutôt qu'un des deux
        // mécaniques déjà en place.
        name: 'character-xml-import',
        path: '/characters/import',
        builder: (context, state) {
          final args = state.extra! as ({String fileName, String xmlSource});
          return XmlImportReviewScreen(
            fileName: args.fileName,
            xmlSource: args.xmlSource,
          );
        },
      ),
      GoRoute(
        // Écran "Profil / paramètres du compte" (`features/profile/`),
        // poussée depuis l'icône profil ronde de l'en-tête de la liste des
        // personnages (`character_list_screen.dart::_ProfileButton`), qui
        // ouvrait auparavant un bottom sheet minimal réduit à "Se
        // déconnecter" — voir la doc de classe de `ProfileScreen`.
        name: 'profile',
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        // Sous-écran "Modifier le profil" (pseudo/avatar/mot de passe/
        // adresse email), poussé depuis la tuile "Modifier le profil" de
        // `ProfileScreen` — voir la doc de classe de `ProfileEditScreen`.
        name: 'profile-edit',
        path: '/profile/edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        // Sous-écran "Confidentialité et données" (`features/profile/`),
        // poussé depuis la tuile éponyme de `ProfileScreen` — voir la doc de
        // classe de `ProfilePrivacyScreen`.
        name: 'profile-privacy',
        path: '/profile/privacy',
        builder: (context, state) => const ProfilePrivacyScreen(),
      ),
      GoRoute(
        // Sous-écran "Aide et support" (`features/profile/`), poussé depuis
        // la tuile éponyme de `ProfileScreen` — voir la doc de classe de
        // `ProfileHelpScreen`.
        name: 'profile-help',
        path: '/profile/help',
        builder: (context, state) => const ProfileHelpScreen(),
      ),
      GoRoute(
        // Écran "Politique de confidentialité" (`features/profile/`),
        // poussé depuis la tuile éponyme de `ProfilePrivacyScreen` — voir la
        // doc de classe de `ProfilePrivacyPolicyScreen`.
        name: 'profile-privacy-policy',
        path: '/profile/privacy/policy',
        builder: (context, state) => const ProfilePrivacyPolicyScreen(),
      ),
      GoRoute(
        // Écran "Mentions légales / CGU" (`features/profile/`), poussé
        // depuis la tuile éponyme de `ProfileHelpScreen` — voir la doc de
        // classe de `ProfileLegalScreen`.
        name: 'profile-help-legal',
        path: '/profile/help/legal',
        builder: (context, state) => const ProfileLegalScreen(),
      ),
      GoRoute(
        // Écran "Crédits & licences" (`features/profile/`), poussé depuis
        // la tuile éponyme de `ProfileHelpScreen` — voir la doc de classe de
        // `ProfileCreditsScreen`.
        name: 'profile-help-credits',
        path: '/profile/help/credits',
        builder: (context, state) => const ProfileCreditsScreen(),
      ),
      GoRoute(
        // Écran "Questions fréquentes" (`features/profile/`) — poussé sans
        // query (`?question=...`) depuis "Voir toutes les questions", ou
        // avec (pré-ouverture de la question visée) depuis une des 3 tuiles
        // question de `ProfileHelpScreen` — voir la doc de classe de
        // `ProfileFaqScreen`. `?question=N` en query plutôt qu'`extra` :
        // même rationale que `/characters/:id/level-up` (`?level=...`), un
        // simple entier reste inspectable/deep-linkable sans avoir besoin
        // de transiter par `extra`.
        //
        // `int.tryParse` (jamais `int.parse`) : contrairement à
        // `?level=...`, cette route revendique explicitement d'être
        // deep-linkable, donc un `?question=` malformé (non numérique,
        // vide) doit être ignoré sans faire planter le builder de route —
        // `ProfileFaqScreen` traite déjà `null`/un id hors bornes de façon
        // gracieuse (aucune question pré-ouverte), même filet de sécurité
        // appliqué ici en amont.
        name: 'profile-help-faq',
        path: '/profile/help/faq',
        builder: (context, state) {
          final question = state.uri.queryParameters['question'];
          return ProfileFaqScreen(
            initialQuestionId: question == null ? null : int.tryParse(question),
          );
        },
      ),
      GoRoute(
        // Écran dédié "Supprimer le compte" (`features/profile/`), poussé
        // depuis la tuile "Supprimer mon compte" (section "ZONE DANGEREUSE")
        // de `ProfilePrivacyScreen` — remplace l'ancienne bottom sheet
        // `showDeleteAccountSheet` (recettage direction-artistique du
        // 13/09/2026, la maquette attend un écran plein dédié) — voir la
        // doc de classe de `ProfileDeleteAccountScreen`.
        name: 'profile-privacy-delete-account',
        path: '/profile/privacy/delete-account',
        builder: (context, state) => const ProfileDeleteAccountScreen(),
      ),
      GoRoute(
        // Sous-écran "Préférences de notifications" (`features/profile/`,
        // chantier "Notifications" —
        // `docs/cahier-des-charges/15-profil-parametres.md` section 3),
        // poussé depuis la tuile "Notifications" de `ProfileScreen` — voir
        // la doc de classe de `ProfileNotificationsScreen`.
        name: 'profile-notifications',
        path: '/profile/notifications',
        builder: (context, state) => const ProfileNotificationsScreen(),
      ),
      GoRoute(
        // Sous-écran "Langue" (`features/profile/`, chantier "traduction de
        // l'app" Phase A), poussé depuis la tuile "Langue" de
        // `ProfileScreen` — voir la doc de classe de `ProfileLanguageScreen`.
        name: 'profile-language',
        path: '/profile/language',
        builder: (context, state) => const ProfileLanguageScreen(),
      ),
      GoRoute(
        name: 'character-detail',
        path: '/characters/:id',
        builder: (context, state) =>
            CharacterDetailScreen(characterId: state.pathParameters['id']!),
      ),
      GoRoute(
        // Flux "Montée de niveau" (increment 1) : poussée avec `?level=N`
        // (le niveau ciblé, `currentLevel + 1`) plutôt qu'un `extra` — pas
        // de précédent `extra` dans ce dépôt (voir `app_router.dart`), et un
        // paramètre de requête reste simple/inspectable pour un flux qui
        // n'a de toute façon pas vocation à être deep-linké.
        name: 'character-level-up',
        path: '/characters/:id/level-up',
        builder: (context, state) => LevelUpScreen(
          characterId: state.pathParameters['id']!,
          initialTargetLevel: int.parse(state.uri.queryParameters['level']!),
        ),
      ),
      GoRoute(
        // Écran "Partager le personnage" (gérer le lien de partage en
        // lecture seule), voir `docs/cahier-des-charges/
        // 12-partage-et-groupes.md` section 1 —
        // `character_sharing/presentation/character_share_screen.dart`.
        name: 'character-share',
        path: '/characters/:id/share',
        builder: (context, state) =>
            CharacterShareScreen(characterId: state.pathParameters['id']!),
      ),
      GoRoute(
        // Point d'entrée du deep link universel `nexus-jdr.app/p/{token}`
        // (vue en lecture seule d'un personnage partagé) — même convention
        // que `/join/:code` ci-dessous, mais **jamais** derrière le mur
        // d'authentification (voir [computeAuthRedirect], qui exempte
        // explicitement ce préfixe) : c'est tout l'intérêt de ce lien,
        // consultable sans compte Nexus JDR.
        name: 'shared-character-view',
        path: '/p/:token',
        builder: (context, state) =>
            SharedCharacterViewScreen(token: state.pathParameters['token']!),
      ),
      GoRoute(
        // Flux "Rejoindre une histoire" (`features/join_story/`), 4 étapes
        // — voir `docs/cahier-des-charges/04-fonctionnalites-app-mobile.md`
        // section 7.1. Étape 1/4 : saisie du code, jamais atteinte via le
        // deep link `nexus-jdr.app/join/{code}` (voir `/join/:code`
        // ci-dessous, qui pousse directement l'étape 2/4).
        name: 'join-code',
        path: '/join',
        builder: (context, state) =>
            JoinCodeStepScreen(initialCode: state.uri.queryParameters['code']),
      ),
      GoRoute(
        // Étape 2/4 : confirmation (nom + couverture de l'histoire), avant
        // tout engagement — `?code=...` plutôt qu'`extra`, même rationale
        // que `/characters/:id/level-up` (`?level=...`) : un code
        // d'invitation reste simple/inspectable, contrairement au contenu
        // XML entier de `/characters/import`, seule route de ce dépôt à
        // utiliser `extra` (voir sa documentation).
        name: 'join-confirmation',
        path: '/join/step-2',
        builder: (context, state) => JoinConfirmationStepScreen(
          code: state.uri.queryParameters['code']!,
        ),
      ),
      GoRoute(
        // Étape 3/4 : choix du personnage à rattacher. `code` toujours
        // transmis en query, jamais reperdu entre les étapes (voir aussi
        // `JoinCharacterStepScreen._startCharacterCreation`, qui le
        // réinjecte dans la route de retour posée avant de lancer
        // l'assistant de création).
        name: 'join-character',
        path: '/join/step-3',
        builder: (context, state) =>
            JoinCharacterStepScreen(code: state.uri.queryParameters['code']!),
      ),
      GoRoute(
        // Point d'entrée du deep link universel
        // `nexus-jdr.app/join/{code}` (voir `docs/cahier-des-charges/
        // 04-fonctionnalites-app-mobile.md` section 7.1 : "l'étape 1/4 est
        // sautée entièrement, l'app pousse directement l'étape 2/4 avec le
        // code déjà résolu") : même écran que `/join/step-2`, [code] est
        // simplement résolu depuis le segment de chemin plutôt que depuis
        // une query. Câblage `go_router` interne uniquement — la
        // configuration native complète (association de domaine Android/
        // iOS, fichiers `.well-known`) reste à faire, voir le rapport de la
        // tâche qui a introduit cette route pour le détail de ce qui
        // manque côté configuration native/serveur.
        name: 'join-deep-link',
        path: '/join/:code',
        builder: (context, state) =>
            JoinConfirmationStepScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(
        // Écran "Groupes" (`features/groups/`) — nouvel écran racine
        // (chemin `/`) depuis l'inversion accueil Groupes/Personnages
        // (ticket Project #7 du 08/12/2026, feu vert Matthias le
        // 08/12/2026) : liste les groupes déjà rejoints et propose
        // toujours "Créer"/"Rejoindre". Nom de route inchangé
        // (`group-list`) pour ne pas casser un éventuel suivi analytics
        // déjà branché dessus, même si l'ancien chemin `/groups` est
        // retiré — tout appel résiduel à `context.go('/groups')` doit être
        // mis à jour vers `context.go('/')` (voir
        // `group_character_reassignment_screen.dart`).
        name: 'group-list',
        path: '/',
        builder: (context, state) => const GroupListScreen(),
      ),
      GoRoute(
        // Écran "Créer un groupe" (`features/groups/`) — voir
        // `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.
        name: 'group-create',
        path: '/groups/new',
        builder: (context, state) => const GroupCreateScreen(),
      ),
      GoRoute(
        // Écran unique "REJOINDRE UN GROUPE" (`features/groups/`) — même
        // chemin que l'ancienne étape 1/3 du flux à 3 écrans (retiré par le
        // recettage direction-artistique du 13/09/2026, voir la doc de
        // classe de `GroupJoinScreen`), pour ne pas casser les liens déjà
        // utilisés depuis `group_list_screen.dart`.
        name: 'group-join',
        path: '/groups/join',
        builder: (context, state) =>
            GroupJoinScreen(initialCode: state.uri.queryParameters['code']),
      ),
      GoRoute(
        // Écran "Groupe" (`features/groups/`), onglets Membres/Butin — voir
        // `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2.
        name: 'group-detail',
        path: '/groups/:id',
        builder: (context, state) =>
            GroupScreen(groupId: state.pathParameters['id']!),
      ),
      GoRoute(
        // Écran "CHOISIR UN NOUVEAU PERSONNAGE" (`features/groups/`) — un
        // membre ORPHELIN (`GroupMember.isAwaitingCharacter`) y rattache un
        // nouveau personnage à sa ligne `group_members` existante. Affiché
        // automatiquement par `GroupScreen` (interception avant les
        // onglets normaux) ; cette route sert de filet de robustesse pour
        // SA PROPRE carte orpheline dans `group_members_tab_body.dart`
        // (navigation profonde/retour arrière) — voir la doc de classe de
        // `GroupCharacterReassignmentScreen`.
        name: 'group-reassign-character',
        path: '/groups/:id/reassign-character',
        builder: (context, state) => GroupCharacterReassignmentScreen(
          groupId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        // Écran "Paramètres du groupe" (`features/groups/`) — remplace
        // `showGroupManagementSheet` (recettage direction-artistique du
        // 13/09/2026, voir la doc de classe de `GroupSettingsScreen`),
        // poussé depuis l'icône réglages du `WoodBackHeader` de l'écran
        // "Groupe" (`group_screen.dart`, owner uniquement).
        name: 'group-settings',
        path: '/groups/:id/settings',
        builder: (context, state) =>
            GroupSettingsScreen(groupId: state.pathParameters['id']!),
      ),
      GoRoute(
        // Écran « Combat » du groupe (`features/combat/`) — poussé depuis le
        // bandeau du groupe et le bouton « Lancer un combat » ; spec
        // `docs/combat-groupe-ui.md`.
        name: kGroupCombatRouteName,
        path: '/groups/:id/combat',
        builder: (context, state) =>
            CombatScreen(groupId: state.pathParameters['id']!),
      ),
      GoRoute(
        // Fiche complète, en lecture seule, d'un autre membre du groupe —
        // touchée depuis l'onglet « Membres » (demande utilisateur du
        // 2026-09-27, RPC `get_group_member_character`).
        name: 'group-member-character',
        path: '/groups/:id/members/:characterId',
        builder: (context, state) => SharedCharacterViewScreen.groupMember(
          groupId: state.pathParameters['id']!,
          characterId: state.pathParameters['characterId']!,
        ),
      ),
    ],
  );
}

/// Logique pure de redirection auth, extraite de [appRouter] pour rester
/// testable sans dépendre d'un [SupabaseClient] réel : non connecté → force
/// `/login` ; connecté sur `/login` → renvoie vers la destination
/// initialement visée (ou `/` à défaut).
///
/// **Reprise du parcours après connexion** (mécanisme générique, pas
/// spécifique au flux "Rejoindre une histoire", mais requis explicitement
/// par lui — `docs/cahier-des-charges/05-ux-navigation.md` : "si
/// l'utilisateur ouvre le lien alors qu'il n'est pas connecté, l'écran de
/// connexion s'affiche d'abord, puis reprend le parcours d'invitation là où
/// il s'était arrêté", pas une nuance optionnelle) : quand [location] n'est
/// pas déjà `/login` et que l'utilisateur n'est pas connecté, la
/// destination initialement visée (chemin **et** query, ex.
/// `/join/AB3F7K`) est encodée dans un paramètre `redirect` de l'URL de
/// connexion (`/login?redirect=%2Fjoin%2FAB3F7K`) plutôt que perdue. Une
/// fois connecté, `computeAuthRedirect` est réévalué (`GoRouter
/// .refreshListenable`, voir [appRouter]) pour la même location `/login?
/// redirect=...` — qui n'a pas changé entre-temps, [LoginScreen] ne navigue
/// jamais lui-même — et relit ce paramètre pour reprendre exactement là où
/// l'utilisateur s'était arrêté, au lieu de toujours atterrir sur `/`.
///
/// Cas particulier `location == '/'` : jamais encodé en `?redirect=...`
/// (repli silencieux sur `/login` nu, comme avant) — `/` est de toute façon
/// déjà la destination par défaut après connexion, un paramètre `redirect`
/// n'apporterait rien ici et polluerait inutilement l'URL du cas le plus
/// courant (premier lancement de l'app, non connecté).
///
/// Cas particulier `/p/*` (vue en lecture seule d'un personnage partagé,
/// voir `SharedCharacterViewScreen`) : **jamais** redirigé vers `/login`,
/// connecté ou non — c'est tout l'intérêt de ce lien (`public
/// .get_shared_character` côté dépôt web, conçu pour être consultable sans
/// authentification), contrairement à `/join/*` (deep link "Rejoindre une
/// histoire") qui exige bien un compte au bout du parcours.
///
/// **Gate d'onboarding** (`features/onboarding/presentation
/// /onboarding_screen.dart`) : une fois connecté (jamais évalué avant — cf.
/// le bloc `if (!isLoggedIn)` ci-dessous), [needsOnboarding] vrai et
/// [location] ni déjà `/onboarding` ni sous `/join*` force la redirection
/// vers `/onboarding`. **Exemption `/join/*`** (décision du chef de projet,
/// 16/10/2026) : un lien d'invitation MJ→joueur ne doit jamais être
/// retardé par 5 écrans de tutoriel — l'onboarding se rattrapera à la
/// prochaine ouverture normale de l'app (`/`), pas en coupant un parcours
/// d'invitation en cours. `/p/*` n'a pas besoin d'une exemption symétrique
/// explicite ici : il sort déjà de la fonction tout en haut (`if (uri.path
/// .startsWith('/p/')) return null;`), avant même d'atteindre ce bloc.
String? computeAuthRedirect({
  required bool isLoggedIn,
  required String location,
  bool needsOnboarding = false,
}) {
  final uri = Uri.parse(location);
  final isOnLoginRoute = uri.path == '/login';
  if (uri.path.startsWith('/p/')) return null;

  if (!isLoggedIn) {
    if (isOnLoginRoute) return null;
    if (location == '/') return '/login';
    return Uri(
      path: '/login',
      queryParameters: {'redirect': location},
    ).toString();
  }
  if (isOnLoginRoute) {
    final redirectTarget = uri.queryParameters['redirect'];
    if (redirectTarget != null && redirectTarget.isNotEmpty) {
      return redirectTarget;
    }
    return '/';
  }
  if (needsOnboarding &&
      uri.path != '/onboarding' &&
      !uri.path.startsWith('/join')) {
    return '/onboarding';
  }
  return null;
}

/// Pont entre un [Stream] (ici `onAuthStateChange`) et l'interface
/// `Listenable` attendue par `GoRouter.refreshListenable`, pour redéclencher
/// l'évaluation de `redirect` à chaque connexion/déconnexion.
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
