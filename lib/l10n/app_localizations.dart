import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Libellé de la tuile de menu "Langue" de l'écran Profil (`profile_screen.dart`), qui pousse vers `/profile/language`.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get profileLanguageMenuEntry;

  /// Titre du bandeau bois (`WoodBackHeader`) de l'écran `profile_language_screen.dart`, déjà en majuscules (`font.display` ne transforme pas la casse).
  ///
  /// In fr, this message translates to:
  /// **'LANGUE'**
  String get profileLanguageScreenTitle;

  /// Titre de la 1ère `SelectableOptionTile` de l'écran "Langue" — préférence par défaut (aucune langue forcée, `LocalePreferenceController` à `null`).
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get profileLanguagePhoneOption;

  /// Sous-titre fixe de la 1ère `SelectableOptionTile`, toujours dans l'AUTRE langue que `profileLanguagePhoneOption` (indice bilingue volontaire pour un utilisateur qui ne lirait pas la langue active).
  ///
  /// In fr, this message translates to:
  /// **'Phone language'**
  String get profileLanguagePhoneOptionSubtitle;

  /// `selectedDetail` affiché uniquement quand la 1ère tuile est sélectionnée — texte fixe bilingue (identique dans les deux fichiers .arb), spec direction-artistique explicite : pas de logique runtime pour choisir l'ordre FR/EN.
  ///
  /// In fr, this message translates to:
  /// **'Suit la langue de l\'appareil (FR/EN) ; repli sur le français si l\'appareil utilise une autre langue. / Follows the device\'s language (FR/EN); falls back to French otherwise.'**
  String get profileLanguagePhoneOptionDetail;

  /// Titre de la 2e `SelectableOptionTile` — nom de la langue dans sa propre langue, identique dans les deux fichiers .arb (convention habituelle d'un sélecteur de langue).
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get profileLanguageFrenchOption;

  /// Titre de la 3e `SelectableOptionTile` — nom de la langue dans sa propre langue, identique dans les deux fichiers .arb (convention habituelle d'un sélecteur de langue).
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get profileLanguageEnglishOption;

  /// SnackBar d'erreur générique si l'écriture SharedPreferences échoue au tap sur une option — même ton que les autres écrans Profil.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer ce réglage. Réessaie.'**
  String get profileLanguageSaveError;

  /// Nom de marque affiché sous le badge de `login_screen.dart` — identique dans les deux fichiers .arb (nom propre, jamais traduit).
  ///
  /// In fr, this message translates to:
  /// **'NEXUS JDR'**
  String get authLoginBrandTitle;

  /// Accroche sous le nom de marque, écran de connexion.
  ///
  /// In fr, this message translates to:
  /// **'Le registre des aventuriers'**
  String get authLoginTagline;

  /// Mention sous la carte de connexion, rappelant le compte partagé avec l'app web "Histoires".
  ///
  /// In fr, this message translates to:
  /// **'Même compte que l\'app Histoires'**
  String get authLoginSharedAccountNotice;

  /// Titre de la carte en mode inscription (`_AuthCard`).
  ///
  /// In fr, this message translates to:
  /// **'CRÉER UN COMPTE'**
  String get authLoginCardTitleSignUp;

  /// Titre de la carte en mode connexion (`_AuthCard`).
  ///
  /// In fr, this message translates to:
  /// **'ENTRER DANS LA TAVERNE'**
  String get authLoginCardTitleLogin;

  /// Libellé du champ e-mail du formulaire de connexion/inscription.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get authLoginEmailLabel;

  /// Placeholder du champ e-mail du formulaire de connexion/inscription.
  ///
  /// In fr, this message translates to:
  /// **'nom@exemple.com'**
  String get authLoginEmailHint;

  /// Libellé du champ mot de passe du formulaire de connexion/inscription.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authLoginPasswordLabel;

  /// Placeholder (points masqués) du champ mot de passe.
  ///
  /// In fr, this message translates to:
  /// **'••••••••'**
  String get authLoginPasswordHint;

  /// Lien sous le champ mot de passe en mode connexion, ouvre `forgot_password_dialog.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authLoginForgotPasswordLink;

  /// Libellé du champ de confirmation de mot de passe, mode inscription uniquement.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get authLoginConfirmPasswordLabel;

  /// Libellé du champ pseudo (optionnel), mode inscription uniquement.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get authLoginPseudoLabel;

  /// Placeholder du champ pseudo, mode inscription uniquement.
  ///
  /// In fr, this message translates to:
  /// **'Comment veux-tu qu\'on t\'appelle ?'**
  String get authLoginPseudoHint;

  /// Texte d'aide sous le champ pseudo, mode inscription uniquement.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif — tu pourras le changer plus tard dans ton profil.'**
  String get authLoginPseudoHelper;

  /// Libellé du `PrimaryButton` de soumission en mode inscription.
  ///
  /// In fr, this message translates to:
  /// **'Créer le compte'**
  String get authLoginSubmitSignUp;

  /// Libellé du `PrimaryButton` de soumission en mode connexion.
  ///
  /// In fr, this message translates to:
  /// **'Entrer'**
  String get authLoginSubmitLogin;

  /// Séparateur entre le formulaire e-mail/mot de passe et les boutons de connexion sociale.
  ///
  /// In fr, this message translates to:
  /// **'OU'**
  String get authLoginOrDivider;

  /// Libellé du bouton de connexion Apple (iOS/macOS uniquement, voir `appleSignInSupportedProvider`).
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Apple'**
  String get authLoginContinueWithApple;

  /// Libellé du bouton de connexion Google.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get authLoginContinueWithGoogle;

  /// Texte précédant le lien de bascule, affiché en mode inscription (espace final volontaire avant le lien).
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? '**
  String get authLoginSwitchModePromptLogin;

  /// Texte précédant le lien de bascule, affiché en mode connexion (espace final volontaire avant le lien).
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? '**
  String get authLoginSwitchModePromptSignUp;

  /// Lien de bascule vers le mode connexion, affiché en mode inscription.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authLoginSwitchModeActionLogin;

  /// Lien de bascule vers le mode inscription, affiché en mode connexion.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authLoginSwitchModeActionSignUp;

  /// Titre de l'état "vérifiez vos e-mails" après une inscription nécessitant une confirmation par e-mail.
  ///
  /// In fr, this message translates to:
  /// **'VÉRIFIEZ VOS E-MAILS'**
  String get authLoginSignUpConfirmationTitle;

  /// Corps de l'état "vérifiez vos e-mails", avec l'adresse saisie à l'inscription.
  ///
  /// In fr, this message translates to:
  /// **'Un e-mail de confirmation vient d\'être envoyé à {email}. Cliquez sur le lien qu\'il contient pour activer votre compte.'**
  String authLoginSignUpConfirmationBody(String email);

  /// Bouton de retour au formulaire depuis l'état "vérifiez vos e-mails".
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get authLoginBackToLogin;

  /// Titre de la boîte de dialogue `forgot_password_dialog.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authForgotPasswordTitle;

  /// Texte d'explication de la boîte de dialogue "Mot de passe oublié ?".
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre adresse e-mail : nous vous enverrons un lien pour définir un nouveau mot de passe.'**
  String get authForgotPasswordDescription;

  /// Placeholder du champ e-mail de la boîte de dialogue "Mot de passe oublié ?".
  ///
  /// In fr, this message translates to:
  /// **'nom@exemple.com'**
  String get authForgotPasswordEmailHint;

  /// Bouton d'annulation de la boîte de dialogue "Mot de passe oublié ?".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get authForgotPasswordCancel;

  /// Bouton de soumission de la boîte de dialogue "Mot de passe oublié ?".
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get authForgotPasswordSubmit;

  /// SnackBar affiché après toute tentative d'envoi (succès ou échec confondus) — message volontairement neutre, voir la doc de classe de `showForgotPasswordDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe avec cet email, un lien de réinitialisation vient d\'être envoyé.'**
  String get authForgotPasswordNeutralMessage;

  /// Message résolu depuis `AuthErrorCode.invalidCredentials` (`auth_error_mapper.dart`), affiché par `login_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail ou mot de passe incorrect.'**
  String get authErrorInvalidCredentials;

  /// Message résolu depuis `AuthErrorCode.emailAlreadyExists`.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cette adresse e-mail.'**
  String get authErrorEmailAlreadyExists;

  /// Message résolu depuis `AuthErrorCode.weakPassword` (erreur renvoyée par Supabase, distincte de la validation locale `authValidationPasswordTooShort`).
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins {minLength} caractères.'**
  String authErrorWeakPassword(int minLength);

  /// Message résolu depuis `AuthErrorCode.emailNotConfirmed`.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre adresse e-mail avant de vous connecter (vérifiez votre boîte de réception).'**
  String get authErrorEmailNotConfirmed;

  /// Message résolu depuis `AuthErrorCode.invalidEmail` (erreur renvoyée par Supabase, distincte de la validation locale `authValidationEmailInvalid`).
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get authErrorInvalidEmail;

  /// Message résolu depuis `AuthErrorCode.tooManyRequests`.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques instants.'**
  String get authErrorTooManyRequests;

  /// Message résolu depuis `AuthErrorCode.network` (absence de réseau, voir `mapUnknownError`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de contacter le serveur. Vérifiez votre connexion internet et réessayez.'**
  String get authErrorNetwork;

  /// Message résolu depuis `AuthErrorCode.browserLaunchFailed` (`url_launcher` n'a pas pu ouvrir le navigateur système pour le flux OAuth Google, voir `SupabaseAuthRepository.signInWithGoogle`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le navigateur pour continuer avec Google. Réessayez.'**
  String get authErrorBrowserLaunchFailed;

  /// Repli défensif affiché par `login_screen.dart` pour toute exception qui n'est pas une `AuthFailure`.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue. Réessayez.'**
  String get authErrorUnexpected;

  /// Erreur de validation locale, champ e-mail vide (`AuthValidators.email`).
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre adresse e-mail.'**
  String get authValidationEmailRequired;

  /// Erreur de validation locale, format d'e-mail invalide (`AuthValidators.email`).
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get authValidationEmailInvalid;

  /// Erreur de validation locale, champ mot de passe vide (`AuthValidators.password`).
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre mot de passe.'**
  String get authValidationPasswordRequired;

  /// Erreur de validation locale, mot de passe trop court (`AuthValidators.password`).
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins {minLength} caractères.'**
  String authValidationPasswordTooShort(int minLength);

  /// Erreur de validation locale, champ de confirmation vide (`AuthValidators.passwordConfirmation`).
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre mot de passe.'**
  String get authValidationPasswordConfirmationRequired;

  /// Erreur de validation locale, confirmation différente du mot de passe (`AuthValidators.passwordConfirmation`).
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get authValidationPasswordConfirmationMismatch;

  /// Titre du bandeau bois (`WoodBackHeader`) de `profile_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'PROFIL'**
  String get profileMenuTitle;

  /// Libellé de la tuile de menu "Modifier le profil" de `profile_screen.dart`, pousse vers `/profile/edit`.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileMenuEditProfile;

  /// Libellé de la tuile de menu "Notifications" de `profile_screen.dart`, pousse vers `/profile/notifications`.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get profileMenuNotifications;

  /// Libellé de la tuile de menu "Confidentialité et données" de `profile_screen.dart`, pousse vers `/profile/privacy`.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité et données'**
  String get profileMenuPrivacy;

  /// Libellé de la tuile de menu "Aide et support" de `profile_screen.dart`, pousse vers `/profile/help`.
  ///
  /// In fr, this message translates to:
  /// **'Aide et support'**
  String get profileMenuHelp;

  /// Libellé du `DestructiveButton` "Se déconnecter" de `profile_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get profileMenuSignOut;

  /// Titre du bandeau bois de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'CRÉDITS & LICENCES'**
  String get profileCreditsScreenTitle;

  /// Titre de la section "Contenu de jeu" de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Contenu de jeu'**
  String get profileCreditsGameContentTitle;

  /// 1er paragraphe de la section « Contenu de jeu » de `profile_credits_screen.dart` (licence étape 1, décision 79), avant les deux cadres d'attribution du SRD.
  ///
  /// In fr, this message translates to:
  /// **'Une partie du contenu de règles utilisé par Nexus JDR provient du System Reference Document (SRD), publié sous licence Creative Commons Attribution 4.0 International (CC BY 4.0). Voici les déclarations d\'attribution correspondantes et les modifications apportées.'**
  String get profileCreditsGameContentPara1;

  /// Préfixe en gras de la ligne « Modifié » d'un cadre d'attribution du SRD (`_SrdAttributionBox` de `profile_credits_screen.dart`), exigée par CC BY 4.0 (section 3(a)(1)(B)). Espace insécable avant les deux-points, espace finale conservée.
  ///
  /// In fr, this message translates to:
  /// **'Modifié : '**
  String get profileCreditsModifiedPrefix;

  /// Libellé du cadre d'attribution du SRD 5.1 (`profile_credits_screen.dart`).
  ///
  /// In fr, this message translates to:
  /// **'SRD 5.1 (règles 2014)'**
  String get profileCreditsSrd51Label;

  /// Déclaration d'attribution du SRD 5.1 en français : texte officiel de Wizards, recopié mot pour mot du contrat DeepCore `docs/api-v1/contrat-bestiaire-catalogue.md` l. 108-111 ; ne jamais traduire ni reformuler. L'anglais reprend la déclaration anglaise officielle (l. 115-117), pas une traduction de celle-ci.
  ///
  /// In fr, this message translates to:
  /// **'Ce travail comprend la documentation tirée du Document de Référence du Système 5.1 (« SRD 5.1 ») par Wizards of the Coast LLC et disponible à l\'adresse https://dnd.wizards.com/fr/resources/systems-reference-document. Le SRD 5.1 est distribué en vertu de la licence Creative Commons Attribution 4.0 International disponible à l\'adresse https://creativecommons.org/licenses/by/4.0/legalcode.fr.'**
  String get profileCreditsSrd51Attribution;

  /// Ligne « Modifié » du cadre SRD 5.1 (modifications apportées, CC BY 4.0). À relire à chaque PR des étapes 2 et 3 de la licence (dette D258).
  ///
  /// In fr, this message translates to:
  /// **'textes repris en tout ou en partie du SRD 5.1 français, ou traduits du SRD 5.1 anglais (traduction non officielle) et parfois résumés ; certains noms diffèrent de la traduction officielle ; poids et distances exprimés en kilogrammes et en mètres ; contenu réparti en champs et présentation adaptée à l\'application.'**
  String get profileCreditsSrd51Modified;

  /// Libellé du cadre d'attribution du SRD 5.2 : signale que la déclaration est en anglais.
  ///
  /// In fr, this message translates to:
  /// **'SRD 5.2 (règles 2024, déclaration en anglais)'**
  String get profileCreditsSrd52Label;

  /// Déclaration d'attribution du SRD 5.2 : texte officiel de Wizards, recopié mot pour mot du contrat DeepCore `docs/api-v1/contrat-bestiaire-catalogue.md` l. 141-143 ; ne jamais traduire ni reformuler. Affichée en anglais telle quelle dans les deux langues (`locale: en` pour le lecteur d'écran, arbitrage 3.1 de la spec).
  ///
  /// In fr, this message translates to:
  /// **'This work includes material from the System Reference Document 5.2 (“SRD 5.2”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.'**
  String get profileCreditsSrd52Attribution;

  /// Ligne « Modifié » du cadre SRD 5.2 (modifications apportées, CC BY 4.0). À relire à chaque PR des étapes 2 et 3 de la licence (dette D258).
  ///
  /// In fr, this message translates to:
  /// **'traduit de l\'anglais en français (traduction non officielle), parfois résumé ; distances et poids convertis en mètres et en kilogrammes ; contenu réparti en champs et présentation adaptée à l\'application.'**
  String get profileCreditsSrd52Modified;

  /// PROVISOIRE (à valider par Matthias et par le conseil) : paragraphe sur le contenu de jeu hors SRD, sous les cadres d'attribution de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Une partie du contenu de jeu de Nexus JDR ne fait pas partie du SRD (notamment de nombreux sorts, sous-classes, dons, historiques, races et options de classe). Ce contenu n\'est pas couvert par la licence Creative Commons Attribution 4.0 citée ci-dessus.'**
  String get profileCreditsNonSrdContent;

  /// PROVISOIRE (à valider par Matthias et par le conseil) : phrase de marque, dernier paragraphe de la section « Contenu de jeu » de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Donjons & Dragons et D&D sont des marques de Wizards of the Coast LLC. Nexus JDR n\'est ni affilié à Wizards of the Coast, ni approuvé par cette société.'**
  String get profileCreditsGameContentPara2;

  /// Titre de la section "Polices" de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Polices'**
  String get profileCreditsFontsTitle;

  /// Paragraphe de la section "Polices" de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Press Start 2P (The Press Start 2P Project Authors) et Work Sans (The Work Sans Project Authors) sont distribuées sous licence SIL Open Font License, version 1.1 (scripts.sil.org/OFL), et embarquées telles quelles dans l\'application depuis le dépôt officiel Google Fonts (github.com/google/fonts).'**
  String get profileCreditsFontsPara1;

  /// Titre de la section "Bibliothèques open source" de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Bibliothèques open source'**
  String get profileCreditsOpenSourceTitle;

  /// 1er paragraphe (liste énumérée) de la section "Bibliothèques open source" — noms de bibliothèques, jamais traduits.
  ///
  /// In fr, this message translates to:
  /// **'Flutter · Riverpod · Supabase Flutter · Drift · Freezed · go_router · image_picker · file_picker · connectivity_plus · package_info_plus · share_plus · app_settings · url_launcher · Firebase (Core, Messaging) · shared_preferences'**
  String get profileCreditsOpenSourcePara1;

  /// 2e paragraphe (clôture) de la section "Bibliothèques open source".
  ///
  /// In fr, this message translates to:
  /// **'Ainsi que les autres bibliothèques listées dans le fichier pubspec.yaml du projet, chacune sous sa licence open source d\'origine.'**
  String get profileCreditsOpenSourcePara2;

  /// Date de dernière mise à jour en pied de `profile_credits_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : 25 novembre 2026'**
  String get profileCreditsLastUpdated;

  /// Titre du bandeau bois de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'SUPPRIMER LE COMPTE'**
  String get profileDeleteAccountScreenTitle;

  /// Bandeau d'erreur hors-ligne de `profile_delete_account_screen.dart`, vérifié avant chaque appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileDeleteAccountOfflineMessage;

  /// Erreur générique de `profile_delete_account_screen.dart` (toute erreur autre qu'un mot de passe incorrect).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer le compte. Réessayez.'**
  String get profileDeleteAccountGenericError;

  /// Erreur affichée sous le champ mot de passe de `profile_delete_account_screen.dart` quand `signInWithPassword` échoue.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe incorrect.'**
  String get profileDeleteAccountWrongPassword;

  /// Titre du bandeau d'avertissement de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'ACTION IRRÉVERSIBLE'**
  String get profileDeleteAccountWarningTitle;

  /// Corps du bandeau d'avertissement "ACTION IRRÉVERSIBLE" de `profile_delete_account_screen.dart` — texte à ne pas modifier sans revalider auprès du chef de projet. Justification de son ampleur : le compte Supabase est unique et partagé avec l'app web "Histoires" ; supprimer le compte (`auth.admin.deleteUser`) cascade en base non seulement vers les personnages de cette app, mais aussi vers les histoires que ce compte a créées en tant que MJ côté web (`stories.user_id`) et ses entrées codex (`codex_entries.user_id`), toutes deux référençant `auth.users` en cascade — vérifié par le chantier backend qui a construit l'edge function `delete-account` (dépôt web `markdown-editor`). Ce texte doit refléter cette ampleur réelle, pas seulement les données propres à l'app mobile.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible. Elle supprimera définitivement :\n• Tous tes personnages et leurs portraits\n• Tes rattachements aux histoires que tu as rejointes\n• Toutes les histoires que tu as créées en tant que MJ sur l\'app Histoires (et l\'accès de tes joueurs à ces histoires)\n\nCette action ne peut pas être annulée.'**
  String get profileDeleteAccountWarningMessage;

  /// Libellé de la case à cocher de confirmation de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Je comprends que cette action est définitive et que mes données ne pourront pas être récupérées.'**
  String get profileDeleteAccountConfirmationCheckboxLabel;

  /// Titre de la carte "CE QUI SERA SUPPRIMÉ" de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'CE QUI SERA SUPPRIMÉ'**
  String get profileDeleteAccountWhatWillBeDeletedTitle;

  /// 1ère ligne de la carte "CE QUI SERA SUPPRIMÉ".
  ///
  /// In fr, this message translates to:
  /// **'Tous tes personnages et leurs fiches'**
  String get profileDeleteAccountChecklistCharacters;

  /// 2e ligne de la carte "CE QUI SERA SUPPRIMÉ".
  ///
  /// In fr, this message translates to:
  /// **'Ton accès aux histoires partagées'**
  String get profileDeleteAccountChecklistStories;

  /// 3e ligne de la carte "CE QUI SERA SUPPRIMÉ".
  ///
  /// In fr, this message translates to:
  /// **'Ton profil et tes préférences'**
  String get profileDeleteAccountChecklistProfile;

  /// Titre de section au-dessus du champ mot de passe de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'SAISIS TON MOT DE PASSE POUR CONFIRMER'**
  String get profileDeleteAccountPasswordSectionTitle;

  /// Placeholder (points masqués) du champ mot de passe de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'••••••••'**
  String get profileDeleteAccountPasswordHint;

  /// Libellé du bouton de suppression de `profile_delete_account_screen.dart` pendant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Suppression en cours…'**
  String get profileDeleteAccountSubmitInProgress;

  /// Libellé du bouton de suppression de `profile_delete_account_screen.dart` au repos.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement'**
  String get profileDeleteAccountSubmitLabel;

  /// Libellé du bouton d'annulation de `profile_delete_account_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileDeleteAccountCancel;

  /// Titre du bandeau bois de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'MODIFIER LE PROFIL'**
  String get profileEditScreenTitle;

  /// Libellé du champ pseudo de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get profileEditPseudoLabel;

  /// Placeholder du champ pseudo de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Comment veux-tu qu\'on t\'appelle ?'**
  String get profileEditPseudoHint;

  /// Libellé du champ e-mail (désactivé) de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get profileEditEmailLabel;

  /// Texte d'aide sous le champ e-mail de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'e-mail envoie un lien de confirmation à la nouvelle adresse.'**
  String get profileEditEmailChangeNotice;

  /// Libellé de la tuile "Changer le mot de passe" de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get profileEditChangePassword;

  /// Libellé du bouton de soumission de `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get profileEditSaveButton;

  /// SnackBar de confirmation après sauvegarde du pseudo sur `profile_edit_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo mis à jour.'**
  String get profileEditSavedSnackbar;

  /// Bandeau d'erreur hors-ligne de `profile_edit_screen.dart`, vérifié avant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileEditOfflineMessage;

  /// Erreur générique de `profile_edit_screen.dart` pour toute exception qui n'est pas une `AuthFailure`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer les modifications. Réessayez.'**
  String get profileEditGenericError;

  /// Lien sous l'avatar de `profile_edit_screen.dart`, ouvre `showAvatarEditSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get profileEditTakePhoto;

  /// Lien sous l'avatar de `profile_edit_screen.dart`, ouvre `showAvatarEditSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get profileEditChoosePhoto;

  /// Titre du bandeau bois de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'QUESTIONS FRÉQUENTES'**
  String get profileFaqScreenTitle;

  /// Question 1 de `profile_faq_screen.dart` (`_faqItems`, id 1).
  ///
  /// In fr, this message translates to:
  /// **'Comment importer un personnage depuis aidedd.org ?'**
  String get profileFaqQuestion1;

  /// Réponse 1 de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Sur aidedd.org, ouvre la fiche de ton personnage puis utilise son export XML (bouton d\'export du site). Dans Nexus JDR, va dans la liste des Personnages et appuie sur « Importer XML », en bas de l\'écran à côté de « + Créer », puis sélectionne ce fichier .xml. L\'app pré-remplit automatiquement la fiche (caractéristiques, classe, race, sorts, inventaire...) et te montre un écran de vérification avant de l\'enregistrer, avec un badge sur les champs qu\'elle n\'a pas reconnus pour que tu les complètes toi-même.'**
  String get profileFaqAnswer1;

  /// Question 2 de `profile_faq_screen.dart` (`_faqItems`, id 2).
  ///
  /// In fr, this message translates to:
  /// **'Comment rejoindre l\'histoire de mon MJ ?'**
  String get profileFaqQuestion2;

  /// Réponse 2 de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Ton MJ t\'envoie un lien d\'invitation depuis l\'app « Histoires ». Sur Android, ouvre ce lien sur ton téléphone : Nexus JDR s\'ouvre sur l\'invitation (connecte-toi d\'abord si besoin, tu y reviens ensuite). L\'app te montre le nom de l\'histoire et celui du MJ ; en rejoignant, ton personnage devient visible par le MJ en lecture seule, et tu pourras quitter l\'histoire à tout moment depuis sa fiche. Tu choisis ensuite le personnage à rattacher, ou tu en crées un nouveau. L\'app n\'envoie pas de notification d\'invitation et ne propose pas, pour l\'instant, de saisir le code à la main ; l\'ouverture du lien dans l\'app n\'est pas encore disponible sur iPhone/iPad.'**
  String get profileFaqAnswer2;

  /// Question 3 de `profile_faq_screen.dart` (`_faqItems`, id 3).
  ///
  /// In fr, this message translates to:
  /// **'Mes personnages sont-ils sauvegardés hors ligne ?'**
  String get profileFaqQuestion3;

  /// Réponse 3 de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'En grande partie. Sans connexion, tu peux consulter ta liste et les fiches déjà ouvertes, et modifier points de vie (et PV temporaires), emplacements de sorts, sorts innés, aptitudes, conditions, repos, sorts préparés, objets équipés ou harmonisés, inspiration, bonus de CA, monnaies, journal et inventaire (objet personnalisé, retrait, usage, butin). Ces changements sont mis en attente sur ton appareil, puis envoyés automatiquement au retour du réseau. Un seul repos est mis en attente à la fois par personnage : tant qu\'il n\'est pas envoyé, un second repos est refusé ; attends le retour du réseau. Pour ajouter un objet du catalogue hors ligne, ouvre le catalogue au moins une fois en ligne ; l\'objet personnalisé marche toujours. La bannière en haut de l\'écran indique l\'état : « Hors ligne », « N modifications en attente » ou « Synchronisé ». Si la même fiche a été modifiée sur un autre appareil, une alerte te l\'indique ; ta modification hors ligne est appliquée par-dessus. Demandent toujours une connexion : création de personnage, montée de niveau, marquer mort ou ressusciter, archiver ou supprimer un personnage, histoire du personnage, arme de pacte, portrait, partage, groupes, import et export XML, suppression de compte et signalement de bug.'**
  String get profileFaqAnswer3;

  /// Question 4 de `profile_faq_screen.dart` (`_faqItems`, id 4).
  ///
  /// In fr, this message translates to:
  /// **'Comment fonctionne la montée de niveau ?'**
  String get profileFaqQuestion4;

  /// Réponse 4 de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Depuis la fiche de personnage, l\'écran « Monter de niveau » te guide pas à pas : nouveaux points de vie, capacités de classe débloquées, nouveaux emplacements de sorts si ta classe en lance, et augmentation de caractéristique si le niveau l\'autorise. Rien n\'est appliqué avant que tu valides l\'écran récapitulatif.'**
  String get profileFaqAnswer4;

  /// Question 5 de `profile_faq_screen.dart` (`_faqItems`, id 5).
  ///
  /// In fr, this message translates to:
  /// **'Comment changer le portrait de mon personnage ?'**
  String get profileFaqQuestion5;

  /// Réponse 5 de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre la fiche du personnage, appuie sur son portrait puis choisis « Prendre une photo » ou « Choisir dans la galerie ». Tu peux ensuite recadrer l\'image avant de l\'enregistrer — elle est stockée de façon sécurisée et associée uniquement à ce personnage.'**
  String get profileFaqAnswer5;

  /// Question 6 de `profile_faq_screen.dart` (`_faqItems`, id 6).
  ///
  /// In fr, this message translates to:
  /// **'Comment supprimer mon compte ?'**
  String get profileFaqQuestion6;

  /// Réponse 6 de `profile_faq_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Depuis Profil > Confidentialité et données > Supprimer mon compte, en bas de l\'écran (zone dangereuse). Cette action est irréversible : elle supprime définitivement tes personnages, leurs portraits et tous les rattachements à des histoires. Tu peux exporter tes données avant de confirmer.'**
  String get profileFaqAnswer6;

  /// Titre du bandeau bois de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'AIDE ET SUPPORT'**
  String get profileHelpScreenTitle;

  /// Titre de la 1ère section de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'QUESTIONS FRÉQUENTES'**
  String get profileHelpSectionFaq;

  /// Libellé de la 1ère tuile FAQ de `profile_help_screen.dart` (pousse `?question=1`) — texte distinct de `profileFaqQuestion1`, propre à cette tuile raccourcie.
  ///
  /// In fr, this message translates to:
  /// **'Comment importer un personnage aidedd.org ?'**
  String get profileHelpFaqQuestion1;

  /// Libellé de la 2e tuile FAQ de `profile_help_screen.dart` (pousse `?question=2`).
  ///
  /// In fr, this message translates to:
  /// **'Comment rejoindre l\'histoire de mon MJ ?'**
  String get profileHelpFaqQuestion2;

  /// Libellé de la 3e tuile FAQ de `profile_help_screen.dart` (pousse `?question=3`).
  ///
  /// In fr, this message translates to:
  /// **'Mes personnages sont-ils sauvegardés hors ligne ?'**
  String get profileHelpFaqQuestion3;

  /// Libellé de la 4e tuile FAQ de `profile_help_screen.dart` (pousse `/profile/help/faq` sans pré-ouverture).
  ///
  /// In fr, this message translates to:
  /// **'Voir toutes les questions'**
  String get profileHelpFaqSeeAll;

  /// Titre de la 2e section de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'NOUS CONTACTER'**
  String get profileHelpSectionContact;

  /// Libellé de la tuile "Contacter le support" de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Contacter le support'**
  String get profileHelpContactSupport;

  /// Libellé de la tuile "Signaler un bug" de `profile_help_screen.dart`, ouvre `showReportBugSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un bug'**
  String get profileHelpReportBug;

  /// Note sous la section "NOUS CONTACTER" de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Réponse sous 48h en semaine. Un aperçu des infos techniques de l\'appareil est joint automatiquement.'**
  String get profileHelpContactFooterNote;

  /// Titre de la 3e section de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'À PROPOS'**
  String get profileHelpSectionAbout;

  /// Libellé de la tuile "Revoir la présentation de l'app" de `profile_help_screen.dart`, pousse `/onboarding`.
  ///
  /// In fr, this message translates to:
  /// **'Revoir la présentation de l\'app'**
  String get profileHelpReplayOnboarding;

  /// Libellé de la tuile "Mentions légales / CGU" de `profile_help_screen.dart`, pousse `/profile/help/legal`.
  ///
  /// In fr, this message translates to:
  /// **'Mentions légales / CGU'**
  String get profileHelpLegalMentions;

  /// Libellé de la tuile "Crédits & licences" de `profile_help_screen.dart`, pousse `/profile/help/credits`.
  ///
  /// In fr, this message translates to:
  /// **'Crédits & licences'**
  String get profileHelpCredits;

  /// Note sous la section "À PROPOS" de `profile_help_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Une partie du contenu de jeu provient du SRD (CC BY 4.0). Détail des sources et des attributions dans « Crédits & licences ».'**
  String get profileHelpAboutFooterNote;

  /// Pied de page de `profile_help_screen.dart` une fois `packageInfoProvider` résolu.
  ///
  /// In fr, this message translates to:
  /// **'Nexus JDR — Personnages · v{version}'**
  String profileHelpFooterVersionWithNumber(String version);

  /// Pied de page de `profile_help_screen.dart` pendant que `packageInfoProvider` résout (ou en cas d'échec).
  ///
  /// In fr, this message translates to:
  /// **'Nexus JDR — Personnages'**
  String get profileHelpFooterVersionWithoutNumber;

  /// SnackBar affiché par `profile_help_screen.dart` quand `canLaunchUrl` échoue pour "Contacter le support".
  ///
  /// In fr, this message translates to:
  /// **'Aucune application e-mail n\'est configurée sur cet appareil.'**
  String get profileHelpNoMailApp;

  /// SnackBar générique affiché par `profile_help_screen.dart` pour toute exception plateforme pendant l'ouverture du client e-mail.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir l\'application e-mail. Réessayez.'**
  String get profileHelpGenericMailError;

  /// Titre du bandeau bois de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'MENTIONS LÉGALES / CGU'**
  String get profileLegalScreenTitle;

  /// Titre de la section "Éditeur" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Éditeur'**
  String get profileLegalEditorTitle;

  /// 1er paragraphe de la section "Éditeur".
  ///
  /// In fr, this message translates to:
  /// **'Matthias Benoit'**
  String get profileLegalEditorPara1;

  /// 2e paragraphe de la section "Éditeur".
  ///
  /// In fr, this message translates to:
  /// **'Contact : support@nexus-jdr.app'**
  String get profileLegalEditorPara2;

  /// Titre de la section "Hébergement" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Hébergement'**
  String get profileLegalHostingTitle;

  /// Paragraphe de la section "Hébergement".
  ///
  /// In fr, this message translates to:
  /// **'L\'application et ses données sont hébergées par Supabase (base de données, authentification, stockage des fichiers).'**
  String get profileLegalHostingPara1;

  /// Titre de la section "Objet de l'application" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Objet de l\'application'**
  String get profileLegalPurposeTitle;

  /// Paragraphe de la section "Objet de l'application".
  ///
  /// In fr, this message translates to:
  /// **'Nexus JDR — Personnages permet de créer, importer et gérer des personnages de Donjons & Dragons 5e, seul ou synchronisé avec l\'app « Histoires » utilisée par ton Maître du Jeu.'**
  String get profileLegalPurposePara1;

  /// Titre de la section "Conditions d'utilisation" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get profileLegalTermsTitle;

  /// Paragraphe de la section "Conditions d'utilisation".
  ///
  /// In fr, this message translates to:
  /// **'L\'usage de l\'application nécessite un compte. Tu es responsable de l\'exactitude des informations que tu y renseignes et de la confidentialité de tes identifiants. L\'éditeur se réserve le droit de suspendre un compte en cas d\'usage abusif.'**
  String get profileLegalTermsPara1;

  /// Titre de la section "Propriété intellectuelle" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Propriété intellectuelle'**
  String get profileLegalIntellectualPropertyTitle;

  /// Paragraphe de la section "Propriété intellectuelle". Fin PROVISOIRE (à partir de « ; le reste du contenu de jeu… », à valider par Matthias et par le conseil). « SRD 5.1 et 5.2 » sera complété quand le SRD 5.2.1 entrera dans Nexus (licence étape 2).
  ///
  /// In fr, this message translates to:
  /// **'Une partie du contenu de règles de Donjons & Dragons 5e provient du System Reference Document (SRD 5.1 et 5.2), sous licence Creative Commons Attribution 4.0 International (CC BY 4.0) ; le reste du contenu de jeu n\'est pas issu du SRD et n\'est pas couvert par cette licence. Les déclarations d\'attribution et les modifications apportées figurent dans « Crédits & licences ». Le code, le design et la marque « Nexus JDR » appartiennent à l\'éditeur de l\'application.'**
  String get profileLegalIntellectualPropertyPara1;

  /// Titre de la section "Résiliation" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Résiliation'**
  String get profileLegalTerminationTitle;

  /// Paragraphe de la section "Résiliation".
  ///
  /// In fr, this message translates to:
  /// **'Tu peux supprimer ton compte à tout moment depuis Profil > Confidentialité et données > Supprimer mon compte.'**
  String get profileLegalTerminationPara1;

  /// Titre de la section "Droit applicable" de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Droit applicable'**
  String get profileLegalGoverningLawTitle;

  /// Paragraphe de la section "Droit applicable".
  ///
  /// In fr, this message translates to:
  /// **'Ces mentions sont soumises au droit français.'**
  String get profileLegalGoverningLawPara1;

  /// Date de dernière mise à jour en pied de `profile_legal_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : 25 novembre 2026'**
  String get profileLegalLastUpdated;

  /// Titre du bandeau bois de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'NOTIFICATIONS'**
  String get profileNotificationsScreenTitle;

  /// `AlertBanner` affiché quand la permission OS de notification est refusée.
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont désactivées au niveau du téléphone. Active-les dans les réglages de l\'appareil pour les recevoir.'**
  String get profileNotificationsOsPermissionDenied;

  /// Titre de la rangée bascule principale de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Notifications push'**
  String get profileNotificationsPushToggle;

  /// Titre de section "DÉCLENCHEURS" de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'DÉCLENCHEURS'**
  String get profileNotificationsSectionTriggers;

  /// Interrupteur de notification (PR 2).
  ///
  /// In fr, this message translates to:
  /// **'Combat et révélations du MJ'**
  String get profileNotificationsGmCombat;

  /// Sous-titre de l'interrupteur de notification (PR 2).
  ///
  /// In fr, this message translates to:
  /// **'Début du combat, ton tour et ce que le MJ te montre.'**
  String get profileNotificationsGmCombatSubtitle;

  /// Titre de la 1ère rangée "DÉCLENCHEURS".
  ///
  /// In fr, this message translates to:
  /// **'Repos long non pris depuis longtemps'**
  String get profileNotificationsRestReminder;

  /// Titre de la 2e rangée "DÉCLENCHEURS".
  ///
  /// In fr, this message translates to:
  /// **'Accès retiré ou modifié par le MJ'**
  String get profileNotificationsAccessRevoked;

  /// Titre de la 3e rangée "DÉCLENCHEURS".
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle mise à jour disponible'**
  String get profileNotificationsNewVersion;

  /// Titre de section "E-MAIL" de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'E-MAIL'**
  String get profileNotificationsSectionEmail;

  /// Titre de la rangée "E-MAIL" de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir un résumé par e-mail'**
  String get profileNotificationsEmailDigest;

  /// Sous-titre de la rangée "E-MAIL" de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Résumé hebdomadaire des personnages qui ont progressé.'**
  String get profileNotificationsEmailDigestSubtitle;

  /// Note en pied de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Les autorisations système (notifications) se gèrent aussi depuis les réglages du téléphone.'**
  String get profileNotificationsSystemNote;

  /// SnackBar générique d'échec d'écriture de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer ce réglage. Réessaie.'**
  String get profileNotificationsGenericError;

  /// Message de l'état d'erreur de chargement de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger tes préférences de notifications. Réessaie.'**
  String get profileNotificationsLoadError;

  /// Libellé du bouton "Réessayer" de l'état d'erreur de `profile_notifications_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get profileNotificationsRetry;

  /// Titre du bandeau bois de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'POLITIQUE DE CONFIDENTIALITÉ'**
  String get profilePrivacyPolicyScreenTitle;

  /// Titre de la section "Introduction" de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Introduction'**
  String get profilePrivacyPolicyIntroductionTitle;

  /// Paragraphe de la section "Introduction".
  ///
  /// In fr, this message translates to:
  /// **'Cette politique explique quelles données Nexus JDR collecte, pourquoi, avec qui elles sont partagées, et comment tu peux y accéder, les exporter ou les supprimer.'**
  String get profilePrivacyPolicyIntroductionPara1;

  /// Titre de la section 1 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'1. Qui est responsable de tes données'**
  String get profilePrivacyPolicySection1Title;

  /// 1er paragraphe de la section 1.
  ///
  /// In fr, this message translates to:
  /// **'Cette politique s\'applique à l\'application mobile Nexus JDR — Personnages (Android) et à l\'application web Nexus JDR « Histoires » (nexus-jdr.app), qui partagent le même compte.'**
  String get profilePrivacyPolicySection1Para1;

  /// 2e paragraphe de la section 1.
  ///
  /// In fr, this message translates to:
  /// **'Responsable du traitement : Matthias Benoit, éditeur de Nexus JDR. Contact : support@nexus-jdr.app.'**
  String get profilePrivacyPolicySection1Para2;

  /// Titre de la section 2 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'2. Données collectées'**
  String get profilePrivacyPolicySection2Title;

  /// 1er paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Compte : adresse e-mail et mot de passe (le mot de passe est stocké chiffré par notre service d\'authentification, nous ne le voyons jamais), pseudo affiché et avatar facultatif.'**
  String get profilePrivacyPolicySection2Para1;

  /// 2e paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Contenu de jeu : tout ce que tu crées — personnages (caractéristiques, compétences, sorts, inventaire, apparence, histoire), journal, notes de groupe, groupes et histoires rejoints, fichiers de personnage que tu importes.'**
  String get profilePrivacyPolicySection2Para2;

  /// 3e paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Photos : portrait de personnage, galerie et avatar, uniquement les images que tu choisis de prendre avec l\'appareil photo, d\'importer depuis ta galerie ou depuis une adresse web.'**
  String get profilePrivacyPolicySection2Para3;

  /// 4e paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Dictée vocale (notes de groupe, facultative) : le micro n\'est utilisé que pendant que tu dictes. La reconnaissance vocale est assurée par le service de ton téléphone (par exemple Google sur Android) ; nous ne recevons que le texte obtenu, jamais l\'enregistrement audio.'**
  String get profilePrivacyPolicySection2Para4;

  /// 5e paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Notifications : un identifiant technique de ton appareil (jeton de notification) et tes préférences de notification, pour t\'envoyer les rappels et nouvelles de tes groupes.'**
  String get profilePrivacyPolicySection2Para5;

  /// 6e paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Statistiques d\'utilisation : écrans consultés et actions réalisées dans l\'app, accompagnés d\'informations techniques (modèle d\'appareil, système, version de l\'app) et d\'un identifiant pseudonyme généré par l\'outil de mesure. Ces statistiques ne sont pas rattachées à ton compte ni à ton adresse e-mail.'**
  String get profilePrivacyPolicySection2Para6;

  /// 7e paragraphe (liste à puces) de la section 2.
  ///
  /// In fr, this message translates to:
  /// **'• Signalements de bug : titre, description et gravité que tu saisis, version de l\'app, plateforme et, si tu le choisis, le personnage concerné.'**
  String get profilePrivacyPolicySection2Para7;

  /// Titre de la section 3 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'3. Ce que nous ne collectons pas'**
  String get profilePrivacyPolicySection3Title;

  /// Paragraphe de la section 3.
  ///
  /// In fr, this message translates to:
  /// **'Aucune donnée de localisation, aucun contact, aucune donnée de paiement. Aucune publicité n\'est affichée et aucune donnée n\'est vendue.'**
  String get profilePrivacyPolicySection3Para1;

  /// Titre de la section 4 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'4. Pourquoi nous utilisons ces données'**
  String get profilePrivacyPolicySection4Title;

  /// 1er paragraphe (liste à puces) de la section 4.
  ///
  /// In fr, this message translates to:
  /// **'• Fournir le service (compte, fiches, groupes, synchronisation avec ton MJ, photos, notifications que tu actives) : c’est nécessaire à l\'exécution du service que tu utilises.'**
  String get profilePrivacyPolicySection4Para1;

  /// 2e paragraphe (liste à puces) de la section 4.
  ///
  /// In fr, this message translates to:
  /// **'• Améliorer l\'app (statistiques d\'utilisation) : intérêt légitime à comprendre quelles fonctionnalités sont utilisées. Tu peux t\'y opposer à tout moment dans Profil > Confidentialité et données > Partager mes données d\'usage.'**
  String get profilePrivacyPolicySection4Para2;

  /// 3e paragraphe (liste à puces) de la section 4.
  ///
  /// In fr, this message translates to:
  /// **'• Corriger les bugs que tu nous signales.'**
  String get profilePrivacyPolicySection4Para3;

  /// Titre de la section 5 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'5. Avec qui tes données sont partagées'**
  String get profilePrivacyPolicySection5Title;

  /// 1er paragraphe de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'Avec d\'autres utilisateurs, uniquement à ton initiative : le MJ et les membres des histoires ou groupes que tu rejoins voient les personnages que tu y rattaches ; si tu crées un lien de partage de fiche, toute personne disposant de ce lien peut consulter la fiche en lecture seule, jusqu\'à ce que tu le désactives.'**
  String get profilePrivacyPolicySection5Para1;

  /// 2e paragraphe de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'Avec nos prestataires techniques, qui traitent les données pour notre compte :'**
  String get profilePrivacyPolicySection5Para2;

  /// 3e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• Supabase — hébergement de la base de données, de l\'authentification et des photos.'**
  String get profilePrivacyPolicySection5Para3;

  /// 4e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• Google Firebase — envoi des notifications (Firebase Cloud Messaging) et statistiques d\'utilisation (Firebase Analytics).'**
  String get profilePrivacyPolicySection5Para4;

  /// 5e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• Google Firebase Crashlytics — rapports de plantage (traces techniques de l\'erreur et informations sur ton appareil), collectés systématiquement pour maintenir la stabilité de l\'app. Contrairement aux statistiques d\'utilisation (Firebase Analytics/PostHog, voir ci-dessus), ce recueil ne peut pas être désactivé depuis l\'app : notre intérêt légitime à diagnostiquer et corriger les plantages de l\'app prévaut ici.'**
  String get profilePrivacyPolicySection5Para5;

  /// 6e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• PostHog (hébergement dans l\'Union européenne) — statistiques d\'utilisation.'**
  String get profilePrivacyPolicySection5Para6;

  /// 7e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• GitHub — suivi des bugs signalés : le contenu d\'un signalement (titre, description, gravité, version, plateforme) est publié comme ticket dans un dépôt public, sans ton adresse e-mail ni ton nom. N\'y indique donc aucune information personnelle.'**
  String get profilePrivacyPolicySection5Para7;

  /// 8e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• Resend — envoi des e-mails transactionnels (confirmation de compte, réinitialisation de mot de passe).'**
  String get profilePrivacyPolicySection5Para8;

  /// 9e paragraphe (liste à puces) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'• Vercel — hébergement du site nexus-jdr.app.'**
  String get profilePrivacyPolicySection5Para9;

  /// 10e paragraphe (clôture) de la section 5.
  ///
  /// In fr, this message translates to:
  /// **'Certains de ces prestataires peuvent traiter des données hors de l\'Union européenne ; ces transferts sont encadrés par les garanties prévues par le RGPD (clauses contractuelles types de la Commission européenne ou cadre de protection des données UE–États-Unis).'**
  String get profilePrivacyPolicySection5Para10;

  /// Titre de la section 6 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'6. Durée de conservation'**
  String get profilePrivacyPolicySection6Title;

  /// 1er paragraphe (liste à puces) de la section 6.
  ///
  /// In fr, this message translates to:
  /// **'• Compte, contenu de jeu et photos : tant que ton compte existe. Ils sont supprimés définitivement dès que tu supprimes ton compte.'**
  String get profilePrivacyPolicySection6Para1;

  /// 2e paragraphe (liste à puces) de la section 6.
  ///
  /// In fr, this message translates to:
  /// **'• Statistiques d\'utilisation : conservées sous forme pseudonyme, sans lien avec ton compte, pendant la durée de conservation paramétrée dans les outils de mesure.'**
  String get profilePrivacyPolicySection6Para2;

  /// 3e paragraphe (liste à puces) de la section 6.
  ///
  /// In fr, this message translates to:
  /// **'• Signalements de bug : le temps nécessaire à leur traitement.'**
  String get profilePrivacyPolicySection6Para3;

  /// Titre de la section 7 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'7. Tes droits'**
  String get profilePrivacyPolicySection7Title;

  /// 1er paragraphe de la section 7.
  ///
  /// In fr, this message translates to:
  /// **'Conformément au RGPD, tu disposes d\'un droit d\'accès, de rectification, d\'effacement, de portabilité, d\'opposition et de limitation du traitement. Directement depuis l\'app :'**
  String get profilePrivacyPolicySection7Para1;

  /// 2e paragraphe (liste à puces) de la section 7.
  ///
  /// In fr, this message translates to:
  /// **'• Exporter tes données : Profil > Confidentialité et données > Exporter mes données.'**
  String get profilePrivacyPolicySection7Para2;

  /// 3e paragraphe (liste à puces) de la section 7.
  ///
  /// In fr, this message translates to:
  /// **'• Supprimer ton compte et toutes tes données : Profil > Confidentialité et données > Supprimer mon compte.'**
  String get profilePrivacyPolicySection7Para3;

  /// 4e paragraphe (liste à puces) de la section 7.
  ///
  /// In fr, this message translates to:
  /// **'• Désactiver les statistiques d\'utilisation : Profil > Confidentialité et données.'**
  String get profilePrivacyPolicySection7Para4;

  /// 5e paragraphe (liste à puces) de la section 7.
  ///
  /// In fr, this message translates to:
  /// **'• Désactiver les notifications : dans les réglages de notification de l\'app ou de ton téléphone.'**
  String get profilePrivacyPolicySection7Para5;

  /// 6e paragraphe (clôture) de la section 7.
  ///
  /// In fr, this message translates to:
  /// **'Pour toute autre demande, écris à support@nexus-jdr.app. Tu peux aussi introduire une réclamation auprès de la CNIL (www.cnil.fr).'**
  String get profilePrivacyPolicySection7Para6;

  /// Titre de la section 8 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'8. Sécurité'**
  String get profilePrivacyPolicySection8Title;

  /// Paragraphe de la section 8.
  ///
  /// In fr, this message translates to:
  /// **'Les échanges avec nos serveurs sont chiffrés (HTTPS). L’accès à tes données est protégé par l\'authentification de ton compte et par des règles d\'accès qui empêchent tout autre utilisateur de lire ou modifier ce que tu ne partages pas.'**
  String get profilePrivacyPolicySection8Para1;

  /// Titre de la section 9 de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'9. Modifications de cette politique'**
  String get profilePrivacyPolicySection9Title;

  /// Paragraphe de la section 9.
  ///
  /// In fr, this message translates to:
  /// **'Cette politique peut évoluer avec l\'application. La date de dernière mise à jour figure en bas de cet écran ; en cas de changement important, tu en seras informé dans l\'app.'**
  String get profilePrivacyPolicySection9Para1;

  /// Date de dernière mise à jour en pied de `profile_privacy_policy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dernière mise à jour : 1er novembre 2026'**
  String get profilePrivacyPolicyLastUpdated;

  /// Titre du bandeau bois de `profile_privacy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'CONFIDENTIALITÉ'**
  String get profilePrivacyScreenTitle;

  /// Titre de section "MES DONNÉES" de `profile_privacy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'MES DONNÉES'**
  String get profilePrivacyDataSectionTitle;

  /// Libellé de la tuile "Exporter mes données" de `profile_privacy_screen.dart`, ouvre `showExportDataSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes données'**
  String get profilePrivacyExportData;

  /// Libellé de la tuile "Politique de confidentialité" de `profile_privacy_screen.dart`, pousse `/profile/privacy/policy`.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get profilePrivacyPolicyLink;

  /// Libellé de la tuile "Autorisations de l'appareil" de `profile_privacy_screen.dart`, ouvre `showDevicePermissionsSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Autorisations de l\'appareil'**
  String get profilePrivacyDevicePermissions;

  /// Note sous la carte "MES DONNÉES" de `profile_privacy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'L\'export contient ton profil, tes personnages (leur inventaire, leurs sorts et leur historique), tes groupes et tes notes de groupe (JSON, proposé au partage depuis ton appareil).'**
  String get profilePrivacyExportNote;

  /// Titre de la rangée bascule "Partager mes données d'usage" de `profile_privacy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Partager mes données d\'usage'**
  String get profilePrivacyShareUsageData;

  /// Sous-titre de la rangée bascule "Partager mes données d'usage".
  ///
  /// In fr, this message translates to:
  /// **'Statistiques d\'utilisation anonymes (Firebase Analytics, PostHog), pour améliorer l\'app. Désactivable à tout moment — les rapports de plantage restent toujours actifs pour la stabilité de l\'app (voir Politique de confidentialité).'**
  String get profilePrivacyShareUsageDataSubtitle;

  /// Titre de section "ZONE DANGEREUSE" de `profile_privacy_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'ZONE DANGEREUSE'**
  String get profilePrivacyDangerZoneTitle;

  /// Libellé de la tuile destructrice "Supprimer mon compte" de `profile_privacy_screen.dart`, pousse `/profile/privacy/delete-account`.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get profilePrivacyDeleteAccount;

  /// Titre du bandeau bois de `widgets/avatar_crop_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'RECADRAGE'**
  String get profileAvatarCropScreenTitle;

  /// Texte d'aide sous le cadre de recadrage de `widgets/avatar_crop_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Pincez pour zoomer, glissez pour cadrer.'**
  String get profileAvatarCropInstructions;

  /// Libellé du bouton d'annulation de `widgets/avatar_crop_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileAvatarCropCancel;

  /// Libellé du bouton de validation de `widgets/avatar_crop_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get profileAvatarCropConfirm;

  /// Bandeau d'erreur hors-ligne de `widgets/avatar_crop_screen.dart`, vérifié avant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileAvatarCropOfflineMessage;

  /// Erreur générique de `widgets/avatar_crop_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour l\'avatar. Réessayez.'**
  String get profileAvatarCropGenericError;

  /// Message de l'`AuthFailure` levée quand `RenderRepaintBoundary.toImage().toByteData()` renvoie `null` dans `widgets/avatar_crop_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de préparer l\'image. Réessayez.'**
  String get profileAvatarCropPrepareImageError;

  /// Titre du menu `showAvatarEditSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Avatar'**
  String get profileAvatarEditSheetTitle;

  /// Libellé de la ligne "Prendre une photo" de la sheet `widgets/avatar_edit_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get profileAvatarEditTakePhoto;

  /// Libellé de la ligne "Choisir dans la galerie" de la sheet `widgets/avatar_edit_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get profileAvatarEditChooseGallery;

  /// Libellé de la ligne "Retirer la photo" de la sheet `widgets/avatar_edit_sheet.dart` (affichée seulement si un avatar existe déjà).
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get profileAvatarEditRemovePhoto;

  /// SnackBar de confirmation après suppression de l'avatar dans `widgets/avatar_edit_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Photo retirée.'**
  String get profileAvatarEditRemovedSnackbar;

  /// SnackBar d'erreur générique de `widgets/avatar_edit_sheet.dart` pour toute exception qui n'est pas une `AuthFailure`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour l\'avatar. Réessayez.'**
  String get profileAvatarEditGenericError;

  /// Titre du dialogue de confirmation `showRemoveAvatarConfirmationDialog` de `widgets/avatar_edit_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo ?'**
  String get profileAvatarEditRemoveConfirmTitle;

  /// Bouton d'annulation du dialogue de confirmation `showRemoveAvatarConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileAvatarEditRemoveConfirmCancel;

  /// Bouton de confirmation du dialogue `showRemoveAvatarConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get profileAvatarEditRemoveConfirmAction;

  /// Titre de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email'**
  String get profileChangeEmailTitle;

  /// `InfoBanner` permanent de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Un email de confirmation sera envoyé à cette adresse. Le changement ne sera effectif qu\'après confirmation.'**
  String get profileChangeEmailInfoBanner;

  /// Libellé du champ de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle adresse email'**
  String get profileChangeEmailFieldLabel;

  /// Placeholder du champ e-mail de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'nom@exemple.com'**
  String get profileChangeEmailHint;

  /// Rappel de l'adresse e-mail actuelle sous le champ de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Adresse actuelle : {email}'**
  String profileChangeEmailCurrentAddress(String email);

  /// Bouton d'annulation de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileChangeEmailCancel;

  /// Bouton de soumission de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get profileChangeEmailSave;

  /// SnackBar affiché une fois la sheet `widgets/change_email_sheet.dart` refermée avec succès.
  ///
  /// In fr, this message translates to:
  /// **'Email de confirmation envoyé. Vérifie ta boîte de réception pour finaliser le changement.'**
  String get profileChangeEmailConfirmationSnackbar;

  /// Bandeau d'erreur hors-ligne de la sheet `widgets/change_email_sheet.dart`, vérifié avant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileChangeEmailOfflineMessage;

  /// Erreur générique de la sheet `widgets/change_email_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer le nouvel email. Réessayez.'**
  String get profileChangeEmailGenericError;

  /// Titre de la sheet `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get profileChangePasswordTitle;

  /// Libellé du champ "nouveau mot de passe" de `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get profileChangePasswordNewLabel;

  /// Placeholder (points masqués) des champs mot de passe de `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'••••••••'**
  String get profileChangePasswordHint;

  /// Libellé du champ de confirmation de `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get profileChangePasswordConfirmLabel;

  /// Bouton d'annulation de la sheet `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileChangePasswordCancel;

  /// Bouton de soumission de la sheet `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get profileChangePasswordSave;

  /// SnackBar affiché une fois la sheet `widgets/change_password_sheet.dart` refermée avec succès.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe mis à jour.'**
  String get profileChangePasswordUpdatedSnackbar;

  /// Bandeau d'erreur hors-ligne de la sheet `widgets/change_password_sheet.dart`, vérifié avant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileChangePasswordOfflineMessage;

  /// Erreur générique de la sheet `widgets/change_password_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour le mot de passe. Réessayez.'**
  String get profileChangePasswordGenericError;

  /// Titre de la sheet `widgets/device_permissions_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Gestion des autorisations appareil'**
  String get profileDevicePermissionsTitle;

  /// Corps de texte statique de la sheet `widgets/device_permissions_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Nexus JDR utilise l\'appareil photo et la galerie uniquement pour définir le portrait de ton personnage ou ton avatar. Pour modifier ces autorisations, ouvre les réglages de ton téléphone.'**
  String get profileDevicePermissionsBody;

  /// Libellé du bouton de la sheet `widgets/device_permissions_sheet.dart` (`AppSettings.openAppSettings`).
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get profileDevicePermissionsOpenSettings;

  /// Titre de la sheet `widgets/edit_display_name_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get profileEditDisplayNameTitle;

  /// Libellé du champ de la sheet `widgets/edit_display_name_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Nom d\'affichage'**
  String get profileEditDisplayNameFieldLabel;

  /// Placeholder du champ de la sheet `widgets/edit_display_name_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Comment veux-tu qu\'on t\'appelle ?'**
  String get profileEditDisplayNameHint;

  /// Bouton d'annulation de la sheet `widgets/edit_display_name_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileEditDisplayNameCancel;

  /// Bouton de soumission de la sheet `widgets/edit_display_name_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get profileEditDisplayNameSave;

  /// SnackBar affiché une fois la sheet `widgets/edit_display_name_sheet.dart` refermée avec succès.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo mis à jour.'**
  String get profileEditDisplayNameUpdatedSnackbar;

  /// Bandeau d'erreur hors-ligne de la sheet `widgets/edit_display_name_sheet.dart`, vérifié avant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileEditDisplayNameOfflineMessage;

  /// Erreur générique de la sheet `widgets/edit_display_name_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer les modifications. Réessayez.'**
  String get profileEditDisplayNameGenericError;

  /// Titre de la sheet `widgets/export_data_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Export de mes données'**
  String get profileExportDataTitle;

  /// Texte d'explication de la sheet `widgets/export_data_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Génère un fichier JSON contenant ton profil, tous tes personnages et leurs données associées (inventaire, sorts, historique), ainsi que tes groupes et tes notes de groupe. Le fichier te sera proposé au partage/enregistrement depuis ton appareil.'**
  String get profileExportDataDescription;

  /// Bouton d'annulation de la sheet `widgets/export_data_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileExportDataCancel;

  /// Bouton de génération de la sheet `widgets/export_data_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Générer l\'export'**
  String get profileExportDataGenerate;

  /// SnackBar affiché une fois l'export partagé depuis `widgets/export_data_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Export généré.'**
  String get profileExportDataGeneratedSnackbar;

  /// Bandeau d'erreur hors-ligne de la sheet `widgets/export_data_sheet.dart`, vérifié avant la génération.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileExportDataOfflineMessage;

  /// Erreur générique de la sheet `widgets/export_data_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de générer l\'export. Réessayez.'**
  String get profileExportDataGenericError;

  /// SnackBar affiché une fois la sheet `widgets/report_bug_sheet.dart` refermée avec succès.
  ///
  /// In fr, this message translates to:
  /// **'Merci, ton signalement a bien été envoyé !'**
  String get profileReportBugSentSnackbar;

  /// Titre de la 1ère option de sévérité de `widgets/report_bug_sheet.dart` (valeur technique `mineur`).
  ///
  /// In fr, this message translates to:
  /// **'Gênant'**
  String get profileReportBugSeverityMinorTitle;

  /// Sous-titre de la 1ère option de sévérité de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Un désagrément, mais tu peux continuer à jouer'**
  String get profileReportBugSeverityMinorSubtitle;

  /// Titre de la 2e option de sévérité de `widgets/report_bug_sheet.dart` (valeur technique `majeur`).
  ///
  /// In fr, this message translates to:
  /// **'Problématique'**
  String get profileReportBugSeverityMajorTitle;

  /// Sous-titre de la 2e option de sévérité de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Ça complique les choses, mais il y a moyen de contourner'**
  String get profileReportBugSeverityMajorSubtitle;

  /// Titre de la 3e option de sévérité de `widgets/report_bug_sheet.dart` (valeur technique `bloquant`).
  ///
  /// In fr, this message translates to:
  /// **'Ça bloque tout'**
  String get profileReportBugSeverityBlockingTitle;

  /// Sous-titre de la 3e option de sévérité de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de continuer sans ça'**
  String get profileReportBugSeverityBlockingSubtitle;

  /// Titre de la 4e option de sévérité de `widgets/report_bug_sheet.dart` (valeur technique `contenu`).
  ///
  /// In fr, this message translates to:
  /// **'Contenu à corriger'**
  String get profileReportBugSeverityContentTitle;

  /// Sous-titre de la 4e option de sévérité de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Erreur ou oubli dans un sort, un objet, une règle ou une traduction'**
  String get profileReportBugSeverityContentSubtitle;

  /// Bandeau d'erreur hors-ligne de `widgets/report_bug_sheet.dart`, vérifié avant l'appel réseau.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get profileReportBugOfflineMessage;

  /// Erreur générique de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer le signalement. Réessayez.'**
  String get profileReportBugGenericError;

  /// Erreur affichée quand `BugReportFailureKind.screenshotUpload` est levée par `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer la capture. Réessayez, ou retirez-la pour envoyer le signalement sans.'**
  String get profileReportBugScreenshotUploadError;

  /// Erreur de choix d'image, `BugReportScreenshotFailureKind.tooLarge`.
  ///
  /// In fr, this message translates to:
  /// **'Cette image est trop lourde (plus de 5 Mo), même compressée. Choisissez-en une autre.'**
  String get profileReportBugCaptureTooLarge;

  /// Erreur de choix d'image, `BugReportScreenshotFailureKind.unsupportedFormat` (et repli sur exception inattendue).
  ///
  /// In fr, this message translates to:
  /// **'Ce format d\'image n\'est pas pris en charge. Choisissez une autre image.'**
  String get profileReportBugCaptureUnsupportedFormat;

  /// Erreur de choix d'image, `BugReportScreenshotFailureKind.accessDenied`.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès à vos photos ou à l\'appareil photo est refusé. Autorisez-le dans les réglages du téléphone.'**
  String get profileReportBugCaptureAccessDenied;

  /// Mention de confidentialité du bloc "CAPTURE D'ÉCRAN" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif, une seule image. Elle reste privée : seule l\'équipe de développement la voit, elle n\'est jamais publiée avec ton signalement et elle est supprimée avec ton compte. Évite quand même d\'y laisser des infos personnelles.'**
  String get profileReportBugCapturePrivacyNotice;

  /// Libellé d'accessibilité (`Semantics.label`) de la tuile vide d'ajout de capture.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une capture d\'écran (facultatif)'**
  String get profileReportBugAddCaptureSemanticLabel;

  /// Libellé visible du `DashedAddTile` d'ajout de capture de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une capture'**
  String get profileReportBugAddCapture;

  /// Titre du bloc "CAPTURE D'ÉCRAN" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Capture d\'écran'**
  String get profileReportBugCaptureSectionTitle;

  /// Titre de la sheet `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un bug'**
  String get profileReportBugTitle;

  /// Libellé du champ "titre" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get profileReportBugFieldTitleLabel;

  /// Placeholder du champ "titre" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Résumé en une phrase (ex. « Le bouton PV ne répond pas »)'**
  String get profileReportBugFieldTitleHint;

  /// Libellé du champ "description" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get profileReportBugFieldDescriptionLabel;

  /// Placeholder du champ "description" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Que s\'est-il passé ? Que faisais-tu au moment du bug ?'**
  String get profileReportBugFieldDescriptionHint;

  /// Titre du sélecteur de sévérité de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Quel genre de souci ?'**
  String get profileReportBugSeveritySectionTitle;

  /// Bouton d'annulation de la sheet `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get profileReportBugCancel;

  /// Bouton de soumission de la sheet `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get profileReportBugSend;

  /// Titre du menu de choix de la capture jointe à un signalement (`report_bug_sheet.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Capture d\'écran'**
  String get profileReportBugCaptureSheetTitle;

  /// Libellé de la ligne "Choisir dans la galerie" de la sheet de source de capture de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get profileReportBugChooseGallery;

  /// Libellé de la ligne "Prendre une photo" de la sheet de source de capture de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get profileReportBugTakePhoto;

  /// Texte visible du cadre "Préparation de l'image…" de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de l\'image…'**
  String get profileReportBugPreparingImage;

  /// Libellé d'accessibilité (`Semantics.label`) du cadre "Préparation de l'image…".
  ///
  /// In fr, this message translates to:
  /// **'Préparation de l\'image en cours'**
  String get profileReportBugPreparingImageSemanticLabel;

  /// Libellé de la carte de capture jointe de `widgets/report_bug_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Capture jointe'**
  String get profileReportBugAttachedLabel;

  /// Libellé visible du bouton "Remplacer" de la carte de capture jointe.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer'**
  String get profileReportBugReplace;

  /// Libellé visible du bouton "Retirer" de la carte de capture jointe.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get profileReportBugRemove;

  /// Libellé d'accessibilité (`Semantics.label`) du bouton "Remplacer".
  ///
  /// In fr, this message translates to:
  /// **'Remplacer la capture d\'écran'**
  String get profileReportBugReplaceSemanticLabel;

  /// Libellé d'accessibilité (`Semantics.label`) du bouton "Retirer".
  ///
  /// In fr, this message translates to:
  /// **'Retirer la capture d\'écran'**
  String get profileReportBugRemoveSemanticLabel;

  /// Libellé d'accessibilité (`Semantics.label`) de la vignette de capture jointe.
  ///
  /// In fr, this message translates to:
  /// **'Capture d\'écran jointe'**
  String get profileReportBugAttachedImageSemanticLabel;

  /// Segment "Niv. X" du résumé "Race · Classe · Niv. X" d'un personnage — partagé entre `character_card.dart::_summaryLine`, `character_card_action_sheet.dart::_CardActionSheetContent._summaryLine` et `group_join_screen.dart::_RoleSelectorTile._summaryLine` (copie intentionnellement dupliquée entre ces fichiers, voir leur doc respective, mais la clé `.arb` elle-même est réutilisée).
  ///
  /// In fr, this message translates to:
  /// **'Niv. {level}'**
  String characterLevelAbbreviation(int level);

  /// Anciennement `presentation/widgets/character_write_feedback.dart::offlineNotPersistedMessage` (dette technique D88) — ce fichier et sa constante ont été retirés au lot "Characters — fiche (identité/statistiques)" une fois `character_detail_screen.dart` (son dernier appelant restant, D141) migré vers cette clé, comme `character_list_screen.dart`/`character_card_action_sheet.dart` avant lui.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.'**
  String get characterOfflineNotPersistedMessage;

  /// `CharacterErrorCode.accessDenied` (`domain/character_failure.dart`) — texte à garder identique à `data/character_error_mapper.dart::mapCharacterError`, encore utilisé tel quel par les appelants pas encore migrés (D141).
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas accès à ces personnages.'**
  String get characterAccessDeniedErrorMessage;

  /// `CharacterErrorCode.network` (`domain/character_failure.dart`) — texte à garder identique à `data/character_error_mapper.dart::mapUnknownCharacterError` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de contacter le serveur. Vérifiez votre connexion internet et réessayez.'**
  String get characterNetworkErrorMessage;

  /// Titre de l'en-tête de `character_list_screen.dart` (écran d'accueil), déjà en majuscules (`font.display` ne transforme pas la casse).
  ///
  /// In fr, this message translates to:
  /// **'TES AVENTURIERS'**
  String get characterListHeaderTitle;

  /// `hintText` du champ de recherche de la barre `_SearchRow`.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un personnage'**
  String get characterListSearchHint;

  /// `tooltip` du bouton "×" qui vide le champ de recherche (liste des personnages, onglet Aptitudes), et lien sous « Aucune compétence pour… ».
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get characterListSearchClearTooltip;

  /// Libellé d'accessibilité (`Semantics.label`) du bouton entonnoir de `_SearchRow`.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer et trier les personnages'**
  String get characterListFilterButtonLabel;

  /// Valeur sémantique (`Semantics.value`) du bouton entonnoir quand au moins un filtre est actif.
  ///
  /// In fr, this message translates to:
  /// **'Filtre ou tri actif'**
  String get characterListFilterButtonActiveValue;

  /// Libellé d'accessibilité (`Semantics.label`) du bouton d'entrée en mode sélection multiple.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner plusieurs personnages'**
  String get characterListSelectionModeButtonLabel;

  /// Libellé du bouton primaire "+ Créer" en pied d'écran (hors mode sélection).
  ///
  /// In fr, this message translates to:
  /// **'+ Créer'**
  String get characterListCreateButton;

  /// Libellé du bouton secondaire "Importer XML" en pied d'écran (hors mode sélection).
  ///
  /// In fr, this message translates to:
  /// **'Importer XML'**
  String get characterListImportXmlButton;

  /// SnackBar affiché si la lecture du fichier sélectionné par `file_picker` échoue (`_startXmlImport`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire ce fichier. Vérifiez qu\'il s\'agit bien d\'un export XML aidedd.org.'**
  String get characterListImportErrorMessage;

  /// Titre de `_SearchEmptyState` quand un filtre de classe/statut (sans recherche textuelle) ne laisse aucun résultat, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'AUCUN RÉSULTAT'**
  String get characterListSearchEmptyTitleNoQuery;

  /// Titre de `_SearchEmptyState` quand la recherche textuelle ne donne aucun résultat — {query} est déjà mis en majuscules par l'appelant (`query.toUpperCase()`), déjà en majuscules pour le reste du texte.
  ///
  /// In fr, this message translates to:
  /// **'AUCUN RÉSULTAT POUR « {query} »'**
  String characterListSearchEmptyTitleWithQuery(String query);

  /// Corps de `_SearchEmptyState` quand seul un filtre de classe/statut est actif (pas de copie dédiée au cahier des charges pour ce sous-cas).
  ///
  /// In fr, this message translates to:
  /// **'Aucun personnage ne correspond à ce filtre. Réinitialise pour retrouver tous tes personnages.'**
  String get characterListSearchEmptyBodyNoQuery;

  /// Corps de `_SearchEmptyState` quand une recherche textuelle est active — copie exacte de `docs/cahier-des-charges/16-textes-a-rediger.md` section 5.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie l\'orthographe, ou réinitialise la recherche pour retrouver tous tes personnages.'**
  String get characterListSearchEmptyBodyWithQuery;

  /// Libellé du bouton secondaire "Réinitialiser" de `_SearchEmptyState`.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get characterListSearchEmptyResetButton;

  /// Titre de `_EmptyState` (aucun personnage côté serveur), déjà en majuscules — voir la maquette "État vide — Liste de personnages".
  ///
  /// In fr, this message translates to:
  /// **'AUCUN AVENTURIER POUR L\'INSTANT'**
  String get characterListEmptyTitle;

  /// Corps de `_EmptyState` — "ou rejoins l'histoire d'un ami" volontairement omis, voir la doc de classe de `_EmptyState`.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton premier personnage, ou importe-le depuis aidedd.org, pour commencer l\'aventure.'**
  String get characterListEmptyBody;

  /// SnackBar affiché quand une suppression groupée échoue entièrement pour une raison autre qu'une absence de réseau (`_deleteSelectedCharacters`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer les personnages sélectionnés. Réessayez.'**
  String get characterListDeleteSelectionGenericError;

  /// Premier segment du SnackBar récapitulatif d'une suppression groupée partiellement réussie (`_partialDeleteMessage`), concaténé avec `characterListDeleteSelectionFailedLabel`.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 personnage supprimé} other{{count} personnages supprimés}}'**
  String characterListDeleteSelectionSucceededLabel(int count);

  /// Second segment du SnackBar récapitulatif d'une suppression groupée partiellement réussie (`_partialDeleteMessage`), concaténé après `characterListDeleteSelectionSucceededLabel`.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 personnage n\'a pas pu être supprimé} other{{count} personnages n\'ont pas pu être supprimés}}'**
  String characterListDeleteSelectionFailedLabel(int count);

  /// Titre de la sheet "Filtrer et trier" (`character_list_filter_sheet.dart`), affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer et trier'**
  String get characterListFilterSheetTitle;

  /// Libellé de la section "Statut" de la sheet "Filtrer".
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get characterListFilterSheetStatusSection;

  /// Libellé de la section "Classe" de la sheet "Filtrer".
  ///
  /// In fr, this message translates to:
  /// **'Classe'**
  String get characterListFilterSheetClassSection;

  /// Libellé du bouton secondaire "Réinitialiser" de la sheet "Filtrer".
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get characterListFilterSheetResetButton;

  /// Libellé du bouton primaire "Appliquer" de la sheet "Filtrer".
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get characterListFilterSheetApplyButton;

  /// Libellé de l'option de statut `CharacterStatusFilter.alive` (`domain/character_status_filter.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Vivants'**
  String get characterListFilterSheetStatusAlive;

  /// Libellé de l'option de statut `CharacterStatusFilter.archived`.
  ///
  /// In fr, this message translates to:
  /// **'Archivé'**
  String get characterListFilterSheetStatusArchived;

  /// Libellé de l'option de statut `CharacterStatusFilter.dead`.
  ///
  /// In fr, this message translates to:
  /// **'Mort'**
  String get characterListFilterSheetStatusDead;

  /// Badge pill "ARCHIVÉ" de `character_card.dart::_StatusBadge.archived`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'ARCHIVÉ'**
  String get characterCardArchivedBadge;

  /// Badge pill "MORT" de `character_card.dart::_StatusBadge.dead`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'MORT'**
  String get characterCardDeadBadge;

  /// Libellé de l'action "Modifier" de la sheet "Actions de personnage" (`character_card_action_sheet.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get characterCardActionSheetEdit;

  /// Libellé de l'action "Partager".
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get characterCardActionSheetShare;

  /// Libellé de l'action "Archiver" pour un personnage actif (non archivé).
  ///
  /// In fr, this message translates to:
  /// **'Archiver ce personnage'**
  String get characterCardActionSheetArchive;

  /// Libellé de l'action "Archiver" pour un personnage déjà archivé.
  ///
  /// In fr, this message translates to:
  /// **'Désarchiver'**
  String get characterCardActionSheetUnarchive;

  /// Libellé de l'action "Marquer comme mort" pour un personnage vivant.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme mort'**
  String get characterCardActionSheetMarkDead;

  /// Libellé de l'action "Marquer comme mort" pour un personnage déjà mort.
  ///
  /// In fr, this message translates to:
  /// **'Ressusciter'**
  String get characterCardActionSheetRevive;

  /// Libellé de l'action "Supprimer" (en rouge, `accentBrick`).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le personnage'**
  String get characterCardActionSheetDelete;

  /// SnackBar affiché quand `setArchived`/`setDead` échouent avec une erreur générique (pas une `CharacterFailure`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour le statut. Réessayez.'**
  String get characterCardActionSheetUpdateStatusGenericError;

  /// SnackBar affiché quand `deleteCharacter` échoue avec une erreur générique (pas une `CharacterFailure`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer le personnage. Réessayez.'**
  String get characterCardActionSheetDeleteGenericError;

  /// Titre du dialogue `showDeleteCharacterConfirmationDialog` (suppression d'un unique personnage).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {characterName} ?'**
  String characterDeleteConfirmationSingleTitle(String characterName);

  /// Corps du dialogue `showDeleteCharacterConfirmationDialog` (suppression d'un unique personnage).
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive : le personnage et toutes ses données (sorts, inventaire, historique...) seront irrémédiablement supprimés.'**
  String get characterDeleteConfirmationBody;

  /// Titre du dialogue `showDeleteCharactersConfirmationDialog` (suppression groupée, n > 1 toujours — voir sa doc de classe).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ces {count} personnages ?'**
  String characterDeleteConfirmationMultipleTitle(int count);

  /// Corps du dialogue `showDeleteCharactersConfirmationDialog` (suppression groupée).
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive : les personnages et toutes leurs données (sorts, inventaire, historique...) seront irrémédiablement supprimés.'**
  String get characterDeleteConfirmationMultipleBody;

  /// Libellé du bouton secondaire "Annuler", partagé par les deux dialogues de `character_delete_confirmation.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterDeleteConfirmationCancelButton;

  /// Libellé du bouton destructif de confirmation du dialogue singulier.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get characterDeleteConfirmationConfirmButton;

  /// Libellé du bouton destructif de confirmation du dialogue pluriel, avec le compte entre parenthèses.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ({count})'**
  String characterDeleteConfirmationMultipleConfirmButton(int count);

  /// Libellé central de `CharacterSelectionActionBar` (nombre de personnages cochés en mode sélection multiple).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun personnage sélectionné} =1{1 personnage sélectionné} other{{count} personnages sélectionnés}}'**
  String characterSelectionActionBarSelectedCount(int count);

  /// Libellé du lien "Annuler" de `CharacterSelectionActionBar`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterSelectionActionBarCancelButton;

  /// Libellé du bouton destructif "Supprimer" de `CharacterSelectionActionBar`.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get characterSelectionActionBarDeleteButton;

  /// Libellé d'accessibilité (`Semantics.label`) de `CharacterNameTagChip` quand `onTap` est fourni.
  ///
  /// In fr, this message translates to:
  /// **'{name}, voir le détail'**
  String characterNameTagChipSemanticLabel(String name);

  /// Libellé (pied de fiche, `CharacterDetailTabBar`) de l'onglet "Personnage" — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'PERSO'**
  String get characterDetailTabCharacterLabel;

  /// Titre affiché dans `WoodBackHeader` (bandeau bois) quand l'onglet "Personnage" est actif — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'FICHE'**
  String get characterDetailTabCharacterTitle;

  /// Libellé (pied de fiche) de l'onglet "Aptitudes" — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'APT.'**
  String get characterDetailTabSkillsLabel;

  /// Titre affiché dans `WoodBackHeader` quand l'onglet "Aptitudes" est actif — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'APTITUDES'**
  String get characterDetailTabSkillsTitle;

  /// Libellé (pied de fiche) de l'onglet "Sorts" — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'SORTS'**
  String get characterDetailTabSpellsLabel;

  /// Titre affiché dans `WoodBackHeader` quand l'onglet "Sorts" est actif — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'SORTS'**
  String get characterDetailTabSpellsTitle;

  /// Libellé (pied de fiche) de l'onglet "Équip." (chantier "Fiche V3", ticket Project #7 #368) — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'ÉQUIP.'**
  String get characterDetailTabEquipmentLabel;

  /// Titre affiché dans `WoodBackHeader` quand l'onglet "Équip." est actif — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'ÉQUIPEMENT'**
  String get characterDetailTabEquipmentTitle;

  /// Libellé (pied de fiche) de l'onglet "Inventaire" — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'SAC'**
  String get characterDetailTabInventoryLabel;

  /// Titre affiché dans `WoodBackHeader` quand l'onglet "Inventaire" est actif — déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'SAC'**
  String get characterDetailTabInventoryTitle;

  /// Titre affiché dans `WoodBackHeader` de l'écran "Histoire" (`character_story_screen.dart`) — depuis le chantier "Fiche V3" (ticket Project #7 #368), ce n'est plus un onglet de `CharacterDetailTab` mais un écran dédié, accessible via le bouton "Histoire" de l'onglet "Personnage" (`HistoryButton`). Déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'HISTOIRE'**
  String get characterDetailTabStoryTitle;

  /// Libellé du bouton "Histoire" de l'onglet "Personnage" (`HistoryButton`, à côté du bouton "Repos" — ticket Project #7 #368, chantier "Fiche V3"), ouvre `character_story_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Histoire'**
  String get characterDetailHistoryButtonLabel;

  /// Libellé de la tuile "Discrétion" de `CharacterEquipmentSummaryRow` (onglet "Équip.", ticket Project #7 #370) — agrégation OR logique de `armorProperties.stealthDisadvantage` sur tous les objets équipés.
  ///
  /// In fr, this message translates to:
  /// **'DISCRÉTION'**
  String get characterEquipmentSummaryRowStealthLabel;

  /// Valeur de la tuile "Discrétion" quand aucun objet équipé ne porte de désavantage (`CharacterDetail.hasStealthDisadvantage` faux).
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get characterEquipmentSummaryRowStealthNormalValue;

  /// Valeur de la tuile "Discrétion" quand au moins un objet équipé porte un désavantage.
  ///
  /// In fr, this message translates to:
  /// **'Désavantage'**
  String get characterEquipmentSummaryRowStealthDisadvantageValue;

  /// Libellé de la tuile "Charge" de `CharacterEquipmentSummaryRow` — `CharacterDetail.inventoryWeight`, même donnée que la jauge "CHARGE" de l'onglet "Sac".
  ///
  /// In fr, this message translates to:
  /// **'CHARGE'**
  String get characterEquipmentSummaryRowLoadLabel;

  /// Valeur de la tuile "Charge" — unité métrique volontairement gardée telle quelle en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{weight} kg'**
  String characterEquipmentSummaryRowLoadValue(String weight);

  /// Libellé de la tuile "Harmonisés" de `CharacterEquipmentSummaryRow` — `CharacterDetail.attunedItemCount`/`attunementCap`.
  ///
  /// In fr, this message translates to:
  /// **'HARMONISÉS'**
  String get characterEquipmentSummaryRowAttunedLabel;

  /// Valeur "X / 3" de la tuile "Harmonisés".
  ///
  /// In fr, this message translates to:
  /// **'{count} / {cap}'**
  String characterEquipmentSummaryRowAttunedValue(int count, int cap);

  /// Libellé fixe du cercle "Arme principale" de `CharacterEquipmentCircle` (poupée d'équipement radiale, onglet "Équip.", ticket Project #7 #370) — toujours le set `WeaponSlot.principal`, quel que soit le set actif (voir `CharacterInactiveWeaponSetRow` pour l'action "Échanger").
  ///
  /// In fr, this message translates to:
  /// **'ARME PRINC.'**
  String get characterEquipmentRadialCirclePrincipalWeaponLabel;

  /// Libellé fixe du cercle "Armure" de `CharacterEquipmentCircle`.
  ///
  /// In fr, this message translates to:
  /// **'ARMURE'**
  String get characterEquipmentRadialCircleArmorLabel;

  /// Libellé fixe du cercle "Bouclier" de `CharacterEquipmentCircle`.
  ///
  /// In fr, this message translates to:
  /// **'BOUCLIER'**
  String get characterEquipmentRadialCircleShieldLabel;

  /// Libellé par défaut d'un cercle "accessoire" de `CharacterEquipmentCircle` — occupé par un objet NON harmonisé, ou vide (décision de Matthias du 21/12/2026, épic #365 point 8 : jamais "HARMONISÉ" par défaut, erreur de contenu corrigée de la maquette source).
  ///
  /// In fr, this message translates to:
  /// **'ACCESSOIRE'**
  String get characterEquipmentRadialCircleAccessoryLabel;

  /// Libellé d'un cercle "accessoire" occupé par un objet RÉELLEMENT harmonisé (`CharacterInventoryItem.isAttuned`) — réutilisé aussi par la pastille "HARMONISÉ" de `CharacterWornEquipmentCard`, même libellé.
  ///
  /// In fr, this message translates to:
  /// **'HARMONISÉ'**
  String get characterEquipmentRadialCircleAttunedLabel;

  /// Pastille d'un cercle VIDE de `CharacterEquipmentCircle`, quelle que soit sa nature (arme/armure/bouclier/accessoire).
  ///
  /// In fr, this message translates to:
  /// **'Libre'**
  String get characterEquipmentRadialCircleEmptyPillValue;

  /// Pastille du cercle "Armure" occupé — CA de base de l'armure seule (`CharacterInventoryArmorProperties.acBase`), sans le modificateur de Dextérité (déjà reflété dans la tuile "CA" de `CharacterEquipmentSummaryRow`).
  ///
  /// In fr, this message translates to:
  /// **'CA {acBase}'**
  String characterEquipmentRadialCircleArmorPillValue(int acBase);

  /// Pastille du cercle "Bouclier" occupé — bonus de CA du bouclier.
  ///
  /// In fr, this message translates to:
  /// **'+{acBase} CA'**
  String characterEquipmentRadialCircleShieldPillValue(int acBase);

  /// Libellé d'accessibilité du badge "+N" de dépassement sur le 3e cercle "accessoire" (ticket #366 point 1 : plus de 3 accessoires portés simultanément) — annonce le TOTAL réel (3 cercles affichés + N en trop), pas seulement N.
  ///
  /// In fr, this message translates to:
  /// **'{total} accessoires portés au total'**
  String characterEquipmentRadialCircleOverflowSemantics(int total);

  /// Libellé de `CharacterInactiveWeaponSetRow` (onglet "Équip.", ticket Project #7 #370) quand le set INACTIF (celui que l'action "Échanger" rendrait actif) est le set principal.
  ///
  /// In fr, this message translates to:
  /// **'ARME PRINCIPALE'**
  String get characterInactiveWeaponSetRowPrincipalLabel;

  /// Même libellé que ci-dessus pour le set secondaire.
  ///
  /// In fr, this message translates to:
  /// **'ARME SECONDAIRE'**
  String get characterInactiveWeaponSetRowSecondaryLabel;

  /// Valeur de `CharacterInactiveWeaponSetRow` quand le set inactif ne contient aucune arme équipée.
  ///
  /// In fr, this message translates to:
  /// **'Aucune arme équipée'**
  String get characterInactiveWeaponSetRowEmptyValue;

  /// Valeur de `CharacterInactiveWeaponSetRow` quand le set inactif contient plusieurs armes (la rangée ne peut afficher le détail que d'une seule arme à la fois).
  ///
  /// In fr, this message translates to:
  /// **'{count} armes équipées'**
  String characterInactiveWeaponSetRowMultipleValue(int count);

  /// Libellé de l'action "Échanger" de `CharacterInactiveWeaponSetRow` — même callback que `CharacterEquippedWeaponsCard.onSetActiveSlot` (ticket #369), rend le set inactif actif.
  ///
  /// In fr, this message translates to:
  /// **'Échanger'**
  String get characterInactiveWeaponSetRowSwapAction;

  /// Libellé d'accessibilité complet de l'action "Échanger".
  ///
  /// In fr, this message translates to:
  /// **'Échanger le set d\'armes actif pour {setLabel}'**
  String characterInactiveWeaponSetRowSwapSemantics(String setLabel);

  /// Titre de `CharacterWornEquipmentCard` (onglet "Équip.", ticket Project #7 #370) — liste tous les objets actuellement équipés, poids par objet.
  ///
  /// In fr, this message translates to:
  /// **'ÉQUIPEMENT PORTÉ'**
  String get characterWornEquipmentCardTitle;

  /// Message affiché par `CharacterWornEquipmentCard` quand aucun objet n'est équipé.
  ///
  /// In fr, this message translates to:
  /// **'Aucun équipement porté pour le moment.'**
  String get characterWornEquipmentCardEmptyMessage;

  /// Descripteur de set affiché en sous-titre d'une arme équipée dans `CharacterWornEquipmentCard` (set principal) — casse phrase, distinct du titre de section "SET PRINCIPAL" de `CharacterEquippedWeaponsCard` (majuscules, contexte différent).
  ///
  /// In fr, this message translates to:
  /// **'Arme principale'**
  String get characterWornEquipmentCardWeaponSetPrincipalLabel;

  /// Même descripteur pour le set secondaire.
  ///
  /// In fr, this message translates to:
  /// **'Arme secondaire'**
  String get characterWornEquipmentCardWeaponSetSecondaryLabel;

  /// Sous-titre d'une armure équipée dans `CharacterWornEquipmentCard` — [categoryLabel] est le libellé générique de catégorie (`InventoryCategoryRules.labelFor('armure')`, "Armure"), jamais légère/intermédiaire/lourde (aucune colonne équivalente pour un objet du catalogue).
  ///
  /// In fr, this message translates to:
  /// **'{categoryLabel} · CA {acBase} + Dex'**
  String characterWornEquipmentCardArmorSubtitle(
    String categoryLabel,
    int acBase,
  );

  /// Descripteur fixe d'un bouclier équipé (toujours vrai RAW, un bouclier occupe toujours la main secondaire) — utilisé seul si `armorProperties.acBase` est inconnu.
  ///
  /// In fr, this message translates to:
  /// **'Main secondaire'**
  String get characterWornEquipmentCardShieldDescriptor;

  /// Sous-titre d'un bouclier équipé dans `CharacterWornEquipmentCard`.
  ///
  /// In fr, this message translates to:
  /// **'Main secondaire · +{acBase} CA'**
  String characterWornEquipmentCardShieldSubtitle(int acBase);

  /// Fin de ligne "poids" d'une ligne de `CharacterWornEquipmentCard`, unité métrique volontairement gardée telle quelle en anglais aussi.
  ///
  /// In fr, this message translates to:
  /// **'{weight} kg'**
  String characterWornEquipmentCardWeightValue(String weight);

  /// `tooltip` de l'icône "?" du bandeau bois, onglet "Personnage" uniquement — ouvre `showStepHelpSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Aide'**
  String get characterDetailHelpTooltip;

  /// `tooltip` de l'icône "⋮" du bandeau bois (menu "Modifier"/"Exporter en XML"/"Archiver"/"Marquer comme mort"/"Supprimer"), onglet "Personnage" uniquement.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get characterDetailMoreOptionsTooltip;

  /// `tooltip` de l'icône loupe du bandeau bois, partagée par les onglets "Aptitudes" et "Sorts" (focus le champ de recherche de l'onglet actif) et par l'onglet Sac (ouvre le sien).
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get characterDetailSearchTooltip;

  /// Item "Exporter en XML" du menu "⋮" du bandeau bois.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en XML'**
  String get characterDetailMenuExportXml;

  /// Message de repli de `_ErrorState` quand `characterDetailProvider` échoue avec une erreur qui n'est pas une `CharacterFailure` (sinon `CharacterFailure.message` est affiché tel quel).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger ce personnage. Réessayez.'**
  String get characterDetailLoadErrorMessage;

  /// `label` passé à `showDiceRollSheet` au tap sur la tuile "INIT." de `CharacterStatPillsRow` (titre de la feuille de lancer de dé).
  ///
  /// In fr, this message translates to:
  /// **'Initiative'**
  String get characterDetailInitiativeLabel;

  /// SnackBar d'échec générique de `_applyHpState` (ajustement PV depuis la feuille détaillée).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour les PV. Réessayez.'**
  String get characterDetailHpUpdateErrorMessage;

  /// SnackBar d'échec de `_reassertCurrentHpState` (réaffirmation PV après un repos, voir sa documentation).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de synchroniser les PV. Réessayez.'**
  String get characterDetailHpSyncErrorMessage;

  /// SnackBar de succès de `_useClassFeature` (onglet "Aptitudes", utilisation d'une aptitude de classe à usage limité).
  ///
  /// In fr, this message translates to:
  /// **'{featureName} utilisée.'**
  String characterDetailFeatureUseSuccessMessage(String featureName);

  /// SnackBar d'échec de `_useClassFeature`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'utiliser cette aptitude. Réessayez.'**
  String get characterDetailFeatureUseErrorMessage;

  /// SnackBar d'échec de `_reassertFeatureUsesState` (réaffirmation après un repos).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de synchroniser les aptitudes de classe. Réessayez.'**
  String get characterDetailFeatureSyncErrorMessage;

  /// SnackBar de succès de `_useFeat` (ticket Project #7 #372, onglet "Aptitudes", utilisation d'un don à usage limité par repos) — même principe EXACT que `characterDetailFeatureUseSuccessMessage`.
  ///
  /// In fr, this message translates to:
  /// **'{featName} utilisé.'**
  String characterDetailFeatUseSuccessMessage(String featName);

  /// SnackBar d'échec de `_useFeat`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'utiliser ce don. Réessayez.'**
  String get characterDetailFeatUseErrorMessage;

  /// SnackBar d'échec de `_reassertFeatUsesState` (réaffirmation après un repos).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de synchroniser les dons. Réessayez.'**
  String get characterDetailFeatSyncErrorMessage;

  /// SnackBar de succès de `_useRacialTrait` (ticket Project #7 #373, onglet "Aptitudes", utilisation d'un trait racial à usage limité par repos) — même principe EXACT que `characterDetailFeatUseSuccessMessage`.
  ///
  /// In fr, this message translates to:
  /// **'{traitName} utilisé.'**
  String characterDetailRaceTraitUseSuccessMessage(String traitName);

  /// SnackBar d'échec de `_useRacialTrait`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'utiliser ce trait. Réessayez.'**
  String get characterDetailRaceTraitUseErrorMessage;

  /// SnackBar d'échec de `_reassertRaceTraitUsesState` (réaffirmation après un repos).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de synchroniser les traits raciaux. Réessayez.'**
  String get characterDetailRaceTraitSyncErrorMessage;

  /// Voir `_CharacterDetailScreenState._offlineQueuedMessage` — écriture réellement mise en file (`PendingCharacterWriteQueue`) : promet une synchronisation future réelle, contrairement à `characterOfflineNotPersistedMessage`.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : sera synchronisé dès que la connexion revient.'**
  String get characterDetailOfflineQueuedMessage;

  /// SnackBar de `_applyRest` (D187) : `WriteOutcome.restAlreadyPending` — la file hors-ligne ne garde qu'un repos par personnage, ce second repos n'est ni écrit ni mis en file.
  ///
  /// In fr, this message translates to:
  /// **'Un repos est déjà en attente de synchronisation pour ce personnage. Attendez le retour de la connexion avant d\'en faire un autre.'**
  String get characterDetailRestAlreadyPendingMessage;

  /// SnackBar d'échec de `_adjustArmorClassBonus` (sheet "Ajustement de CA").
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ajuster la Classe d\'Armure. Réessayez.'**
  String get characterDetailArmorClassAdjustErrorMessage;

  /// Libellé du bouton unique "Repos" de l'onglet "Personnage" (ouvre `RestSheet`).
  ///
  /// In fr, this message translates to:
  /// **'Repos'**
  String get characterVitalsCardRestButton;

  /// Libellé sémantique (lecteur d'écran) de la pastille PV du composite radial (`CharacterRadialVitalsHub`, ticket #340) — plus affiché visuellement depuis ce ticket, seulement en `Semantics.label`.
  ///
  /// In fr, this message translates to:
  /// **'POINTS DE VIE'**
  String get characterVitalsCardHpLabel;

  /// Valeur visible de la pastille PV du composite radial (`CharacterRadialVitalsHub`, ticket Project #7 #346, point 3) — ajoute le suffixe "PV" manquant par rapport à la maquette.
  ///
  /// In fr, this message translates to:
  /// **'{current} / {max} PV'**
  String characterRadialHubHpPillValue(int current, int max);

  /// Puce affichée sous la pastille PV du composite radial quand `temporaryHp > 0`.
  ///
  /// In fr, this message translates to:
  /// **'+{amount} PV temp.'**
  String characterVitalsCardTemporaryHpChip(int amount);

  /// Libellé d'état affiché sous la pastille PV du composite radial quand les PV actuels valent exactement 0.
  ///
  /// In fr, this message translates to:
  /// **'À 0 PV'**
  String get characterVitalsCardZeroHpLabel;

  /// Libellé du bouton "MONTER DE NIVEAU" de `showCharacterClassesSheet` — ticket #341 : plus de bandeau automatique par seuil XP, uniquement ce déclenchement manuel.
  ///
  /// In fr, this message translates to:
  /// **'Monter de niveau'**
  String get characterVitalsCardLevelUpLink;

  /// Titre de la feuille "Classes & niveaux" (ticket #340), ouverte par un tap sur la bulle de niveau ou sur `CharacterClassPillsRow`.
  ///
  /// In fr, this message translates to:
  /// **'Classes & niveaux'**
  String get characterClassesSheetTitle;

  /// Sous-titre de la fenêtre "Classes & niveaux" (`V3SheetClasses.dc.html:301`) : somme des niveaux de toutes les classes.
  ///
  /// In fr, this message translates to:
  /// **'Niveau total {level}'**
  String characterClassesSheetTotalLevel(int level);

  /// Badge affiché à côté du nom de la classe primaire dans la feuille "Classes & niveaux".
  ///
  /// In fr, this message translates to:
  /// **'PRINCIPALE'**
  String get characterClassesSheetPrimaryBadge;

  /// Sous-ligne d'une classe dans la feuille "Classes & niveaux" (`classes.hit_die`).
  ///
  /// In fr, this message translates to:
  /// **'Dé de vie : d{hitDie}'**
  String characterClassesSheetHitDieLabel(int hitDie);

  /// Niveau affiché à droite d'une ligne de classe dans la feuille "Classes & niveaux".
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level}'**
  String characterClassesSheetLevelLabel(int level);

  /// Abréviation affichée dans la bulle de niveau du composite radial (ticket #340), au-dessus du numéro de niveau.
  ///
  /// In fr, this message translates to:
  /// **'NIV.'**
  String get characterLevelBubbleAbbreviation;

  /// Libellé de la tuile "Vitesse" de `CharacterStatPillsRow`, déjà en majuscules — mot complet (ticket Project #7 #350, point 4 : valeur pixel-exacte du fichier source de la maquette, `FicheV2.dc.html.html:41`), contre l'abréviation "VIT." introduite par erreur au ticket #340 et jamais corrigée depuis.
  ///
  /// In fr, this message translates to:
  /// **'VITESSE'**
  String get characterStatPillsSpeedLabel;

  /// Libellé de la tuile "Classe d'Armure" de `CharacterStatPillsRow`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'CA'**
  String get characterStatPillsArmorClassLabel;

  /// Libellé de la tuile "Initiative" de `CharacterStatPillsRow`, déjà en majuscules — mot complet (ticket Project #7 #350, point 4, même source que `characterStatPillsSpeedLabel`), contre l'abréviation "INIT.".
  ///
  /// In fr, this message translates to:
  /// **'INITIATIVE'**
  String get characterStatPillsInitiativeLabel;

  /// Libellé de la tuile "Inspiration" de `CharacterStatPillsRow`, déjà en majuscules — mot complet (ticket Project #7 #350, point 4, même source que `characterStatPillsSpeedLabel`), contre l'abréviation "INSP.".
  ///
  /// In fr, this message translates to:
  /// **'INSPIRATION'**
  String get characterStatPillsInspirationLabel;

  /// Valeur de la tuile "Vitesse" quand `speed` est résolu — unité métrique (mètres) volontairement gardée telle quelle en anglais aussi (même unité conservée dans app_en.arb, qui ne porte pas sa propre description de clé : ce fichier app_fr.arb est le template) : `speed` est reçu DÉJÀ converti en mètres (`SpeedConverter.feetToMetres`, la base `races.speed` reste en pieds), formaté selon la locale (7,5 en français, 7.5 en anglais).
  ///
  /// In fr, this message translates to:
  /// **'{speed} m'**
  String characterStatPillsSpeedValue(double speed);

  /// Abréviation de la caractéristique Force, partagée par `character_saving_throws_card.dart` et `character_skills_card.dart` (chacun garde sa propre table de correspondance `Dart`, intentionnellement dupliquée — voir leur doc de classe respective — mais réutilise ces mêmes clés `.arb`, même principe que `characterLevelAbbreviation`).
  ///
  /// In fr, this message translates to:
  /// **'For'**
  String get characterAbilityAbbreviationStr;

  /// Abréviation de la caractéristique Dextérité — voir `characterAbilityAbbreviationStr`.
  ///
  /// In fr, this message translates to:
  /// **'Dex'**
  String get characterAbilityAbbreviationDex;

  /// Abréviation de la caractéristique Constitution — voir `characterAbilityAbbreviationStr`.
  ///
  /// In fr, this message translates to:
  /// **'Con'**
  String get characterAbilityAbbreviationCon;

  /// Abréviation de la caractéristique Intelligence — voir `characterAbilityAbbreviationStr`.
  ///
  /// In fr, this message translates to:
  /// **'Int'**
  String get characterAbilityAbbreviationInt;

  /// Abréviation de la caractéristique Sagesse — voir `characterAbilityAbbreviationStr`.
  ///
  /// In fr, this message translates to:
  /// **'Sag'**
  String get characterAbilityAbbreviationWis;

  /// Abréviation de la caractéristique Charisme — voir `characterAbilityAbbreviationStr`.
  ///
  /// In fr, this message translates to:
  /// **'Cha'**
  String get characterAbilityAbbreviationCha;

  /// Titre de `CharacterSavingThrowsCard`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'JETS DE SAUVEGARDE'**
  String get characterSavingThrowsCardTitle;

  /// Titre de `CharacterSkillsCard`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'LES 18 COMPÉTENCES'**
  String get characterSkillsCardTitle;

  /// Légende "● maîtrisée" en tête de `CharacterSkillsCard`, aussi lue après le nom d'une compétence maîtrisée par un lecteur d'écran.
  ///
  /// In fr, this message translates to:
  /// **'maîtrisée'**
  String get characterSkillsCardMasteredLegend;

  /// Titre de `CharacterAppearanceCard`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'APPARENCE PHYSIQUE'**
  String get characterAppearanceCardTitle;

  /// Libellé du champ "Sexe" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Sexe'**
  String get characterAppearanceCardSexeLabel;

  /// Libellé du champ "Âge" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Âge'**
  String get characterAppearanceCardAgeLabel;

  /// Libellé du champ "Taille" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get characterAppearanceCardHeightLabel;

  /// Libellé du champ "Poids" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get characterAppearanceCardWeightLabel;

  /// Libellé du champ "Yeux" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Yeux'**
  String get characterAppearanceCardEyesLabel;

  /// Libellé du champ "Peau" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Peau'**
  String get characterAppearanceCardSkinLabel;

  /// Libellé du champ "Cheveux" de `CharacterAppearanceCard`.
  ///
  /// In fr, this message translates to:
  /// **'Cheveux'**
  String get characterAppearanceCardHairLabel;

  /// Segment "Compétences" du `SegmentedToggle` en tête de l'onglet Apt. (ticket Project #7 #371, "Fiche V3"), `character_skills_tab_body.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Compétences'**
  String get characterSkillsTabBodySegmentSkills;

  /// Segment "Aptitudes" du `SegmentedToggle` en tête de l'onglet Apt. (ticket Project #7 #371, "Fiche V3"), `character_skills_tab_body.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Aptitudes'**
  String get characterSkillsTabBodySegmentAbilities;

  /// `hintText` du champ de recherche "LES 18 COMPÉTENCES" de l'onglet "Aptitudes".
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une compétence'**
  String get characterSkillsTabBodySearchHint;

  /// Message à la place de la carte "LES 18 COMPÉTENCES" quand la recherche ne donne aucun résultat.
  ///
  /// In fr, this message translates to:
  /// **'Aucune compétence pour « {query} ».'**
  String characterSkillsTabBodyNoMatchMessage(String query);

  /// Titre de l'en-tête bois de `ConnectionErrorState`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'CONNEXION'**
  String get connectionErrorStateBannerTitle;

  /// Titre de l'écran "Connexion impossible" — copie exacte de `docs/cahier-des-charges/16-textes-a-rediger.md` section 4.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible'**
  String get connectionErrorStateTitle;

  /// Corps de l'écran "Connexion impossible" — copie exacte de `docs/cahier-des-charges/16-textes-a-rediger.md` section 4.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie ta connexion internet et réessaie. Tes personnages restent disponibles hors ligne — les modifications se synchroniseront automatiquement dès le retour du réseau.'**
  String get connectionErrorStateBody;

  /// Libellé du bouton primaire "Réessayer".
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get connectionErrorStateRetryButton;

  /// Libellé du lien visuellement neutre "Continuer hors ligne" — voir la doc de classe de `_ContinueOfflineLink` pour le rationale de sa désactivation.
  ///
  /// In fr, this message translates to:
  /// **'Continuer hors ligne'**
  String get connectionErrorStateContinueOfflineLabel;

  /// `Tooltip.message` du lien "Continuer hors ligne".
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible : la lecture hors ligne de tes personnages arrive avec une prochaine mise à jour. Pour l\'instant, une connexion est nécessaire pour charger tes personnages.'**
  String get connectionErrorStateContinueOfflineTooltip;

  /// Titre de `hp_adjustment_sheet.dart`, affiché en majuscules par `SheetWindow`.
  ///
  /// In fr, this message translates to:
  /// **'Ajuster les PV'**
  String get hpAdjustmentSheetTitle;

  /// Segment "Dégâts" du `SegmentedToggle` de `hp_adjustment_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts'**
  String get hpAdjustmentSheetDamageOption;

  /// Segment "Soins" du `SegmentedToggle` de `hp_adjustment_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Soins'**
  String get hpAdjustmentSheetHealOption;

  /// Segment "PV temp." du `SegmentedToggle` de `hp_adjustment_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'PV temp.'**
  String get hpAdjustmentSheetTemporaryOption;

  /// Bouton secondaire "Annuler" de `hp_adjustment_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get hpAdjustmentSheetCancelButton;

  /// Bouton primaire de `hp_adjustment_sheet.dart` en mode Dégâts (le libellé suit le mode actif pour éviter d'appliquer des dégâts alors qu'on voulait soigner).
  ///
  /// In fr, this message translates to:
  /// **'Infliger'**
  String get hpAdjustmentSheetDamageApplyButton;

  /// Bouton primaire de `hp_adjustment_sheet.dart` en mode Soins.
  ///
  /// In fr, this message translates to:
  /// **'Soigner'**
  String get hpAdjustmentSheetHealApplyButton;

  /// Bouton primaire de `hp_adjustment_sheet.dart` en mode PV temporaires.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get hpAdjustmentSheetTemporaryApplyButton;

  /// Titre de `add_reward_sheet.dart`, affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une récompense'**
  String get addRewardSheetTitle;

  /// Titre de la section "Monnaie" de `add_reward_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Monnaie'**
  String get addRewardSheetCurrencyLabel;

  /// Titre de la section "Objets" de `add_reward_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Objets'**
  String get addRewardSheetItemsLabel;

  /// Libellé de la `DashedAddTile` "Ajouter un objet" de `add_reward_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un objet'**
  String get addRewardSheetAddItemLabel;

  /// Bouton secondaire "Annuler" de `add_reward_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get addRewardSheetCancelButton;

  /// Bouton primaire "Ajouter la récompense" de `add_reward_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la récompense'**
  String get addRewardSheetApplyButton;

  /// Ligne d'objet composé localement de `add_reward_sheet.dart::_RewardItemRow` — `name` est déjà le nom d'affichage résolu (catalogue ou objet personnalisé).
  ///
  /// In fr, this message translates to:
  /// **'{name} × {quantity}'**
  String addRewardSheetItemQuantityLabel(String name, int quantity);

  /// Titre de `rest_sheet.dart`, affiché en majuscules par `SheetWindow`.
  ///
  /// In fr, this message translates to:
  /// **'Repos'**
  String get restSheetTitle;

  /// Ligne "PV actuels" de `rest_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'PV actuels : {currentHp} / {maxHp}'**
  String restSheetCurrentHpLabel(int currentHp, int maxHp);

  /// Segment "Repos court" du `SegmentedToggle` de `rest_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Repos court'**
  String get restSheetShortOption;

  /// Segment "Repos long" du `SegmentedToggle` de `rest_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Repos long'**
  String get restSheetLongOption;

  /// Bouton secondaire "Annuler" de `rest_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get restSheetCancelButton;

  /// Bouton primaire "Appliquer" de `rest_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get restSheetApplyButton;

  /// Titre de la section "Sorts préparés" du repos long de `rest_sheet.dart::_PreparedSpellsChoice`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'SORTS PRÉPARÉS'**
  String get restSheetPreparedSpellsTitle;

  /// Segment "Garder ma liste" du `SegmentedToggle` de `rest_sheet.dart::_PreparedSpellsChoice`.
  ///
  /// In fr, this message translates to:
  /// **'Garder ma liste'**
  String get restSheetKeepListOption;

  /// Segment "Changer mes sorts" du `SegmentedToggle` de `rest_sheet.dart::_PreparedSpellsChoice`.
  ///
  /// In fr, this message translates to:
  /// **'Changer mes sorts'**
  String get restSheetChangeSpellsOption;

  /// Texte d'aide affiché quand "Changer mes sorts" est sélectionné dans `rest_sheet.dart::_PreparedSpellsChoice`.
  ///
  /// In fr, this message translates to:
  /// **'Après le repos, la liste de vos sorts s\'ouvre pour choisir ceux à préparer.'**
  String get restSheetChangeSpellsHelper;

  /// Texte d'aide affiché quand "Garder ma liste" est sélectionné dans `rest_sheet.dart::_PreparedSpellsChoice`.
  ///
  /// In fr, this message translates to:
  /// **'Vos sorts préparés restent les mêmes après le repos.'**
  String get restSheetKeepListHelper;

  /// Texte d'aide du repos long dans `rest_sheet.dart`, pour un personnage qui a des emplacements de sorts. « Toutes les aptitudes » couvre les sorts innés, dons et traits raciaux ; dés de vie et PV temporaires sont dans des tuiles.
  ///
  /// In fr, this message translates to:
  /// **'Restaure les PV au maximum, réinitialise les emplacements de sorts et recharge toutes les aptitudes.'**
  String get restSheetLongHelpText;

  /// Texte d'aide du repos long dans `rest_sheet.dart`, pour un personnage sans emplacement de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Restaure les PV au maximum et recharge toutes les aptitudes.'**
  String get restSheetLongHelpTextWithoutSpellSlots;

  /// Libellé de la tuile des PV une fois le repos appliqué (« 38 / 38 »), court et long, dans `rest_sheet.dart`. Affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'PV après repos'**
  String get restSheetAfterRestHpTileLabel;

  /// Libellé de la tuile des emplacements de sorts du repos long dans `rest_sheet.dart`. Affiché en majuscules, place courte.
  ///
  /// In fr, this message translates to:
  /// **'Emplacements'**
  String get restSheetSpellSlotsTileLabel;

  /// Valeur de la tuile `restSheetSpellSlotsTileLabel`.
  ///
  /// In fr, this message translates to:
  /// **'Tous récupérés'**
  String get restSheetSpellSlotsTileValue;

  /// Dans `rest_sheet.dart` : titre de la section des dés de vie et libellé de la tuile des dés récupérés au repos long. Affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Dés de vie'**
  String get restSheetHitDiceSectionTitle;

  /// Valeur de la tuile des dés de vie récupérés au repos long dans `rest_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 récupéré} =1{1 récupéré} other{{count} récupérés}}'**
  String restSheetHitDiceTileValue(int count);

  /// Libellé de la tuile des PV temporaires du repos long dans `rest_sheet.dart`, affichée seulement s'il y en a. Affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'PV temporaires'**
  String get restSheetTemporaryHpTileLabel;

  /// Valeur de la tuile `restSheetTemporaryHpTileLabel`.
  ///
  /// In fr, this message translates to:
  /// **'Retirés'**
  String get restSheetTemporaryHpTileValue;

  /// Sous-titre de la carte d'une classe au repos court, dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dés de vie disponibles : {remaining}/{total} (d{hitDie})'**
  String restSheetHitDiceAvailableLabel(int remaining, int total, int hitDie);

  /// Libellé des compteurs de dés du repos court dans `rest_sheet_hit_dice.dart` : titre de la carte avec une seule classe, à droite du titre de section avec plusieurs.
  ///
  /// In fr, this message translates to:
  /// **'Dés à dépenser'**
  String get restSheetDiceToSpendLabel;

  /// Message affiché quand aucun dé de vie n'est disponible, dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun dé de vie disponible. Le repos court reste gratuit — aucune action supplémentaire requise.'**
  String get restSheetNoHitDiceAvailable;

  /// Segment "Lancer les dés" du sélecteur de méthode de jet de `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer les dés'**
  String get restSheetRollMethodOption;

  /// Segment "Valeur moyenne" du sélecteur de méthode de jet de `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Valeur moyenne'**
  String get restSheetAverageMethodOption;

  /// Lien "Relancer les dés" de `rest_sheet_hit_dice.dart`, affiché en méthode "Lancer les dés".
  ///
  /// In fr, this message translates to:
  /// **'Relancer les dés'**
  String get restSheetRerollLink;

  /// Rappel de la formule de valeur moyenne, affiché en méthode "Valeur moyenne" dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'(moitié du dé arrondie au supérieur, +1, par dé)'**
  String get restSheetAverageFormulaHint;

  /// `SheetNote` affichée quand des dés sont dépensés alors que les PV sont déjà au maximum, dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'PV déjà au maximum : ce repos ne restaurera aucun PV supplémentaire.'**
  String get restSheetAlreadyMaxHpMessage;

  /// Libellé de la tuile des PV regagnés au repos court dans `rest_sheet.dart`. Affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'PV restaurés'**
  String get restSheetHpRestoredTileLabel;

  /// Valeur de la tuile `restSheetHpRestoredTileLabel` : PV réellement regagnés, plafonnés au maximum.
  ///
  /// In fr, this message translates to:
  /// **'{gain, plural, =0{Aucun} other{+{gain}}}'**
  String restSheetHpRestoredTileValue(int gain);

  /// Classe et son dé, dans `rest_sheet_hit_dice.dart` : au-dessus de ses résultats au repos court multiclassé, titre de sa carte dans la répartition du repos long.
  ///
  /// In fr, this message translates to:
  /// **'{className} (d{hitDie})'**
  String restSheetPoolRolledLabel(String className, int hitDie);

  /// Consigne de la répartition des dés de vie récupérés, repos long multiclassé, dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dés de vie récupérés : {count} — répartissez-les entre vos classes'**
  String restSheetRecoveredAllocationTitle(int count);

  /// Sous-titre de la carte d'une classe dans la répartition des dés de vie récupérés, dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'{spent} dépensé(s)'**
  String restSheetSpentDiceLabel(int spent);

  /// À droite du titre de la section, répartition des dés de vie récupérés, dans `rest_sheet_hit_dice.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Reste à répartir : {remaining}'**
  String restSheetRemainingToAllocateLabel(int remaining);

  /// Formule du résultat de `dice_roll_sheet.dart` — `modifier` est déjà formaté avec son signe (`SignedModifierFormatter`).
  ///
  /// In fr, this message translates to:
  /// **'d20 ({roll}) {modifier} = {total}'**
  String diceRollSheetFormula(int roll, String modifier, int total);

  /// Bouton "Relancer" de `dice_roll_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Relancer'**
  String get diceRollSheetRerollButton;

  /// Titre de `armor_class_bonus_sheet.dart` (tap sur la tuile "CA").
  ///
  /// In fr, this message translates to:
  /// **'Ajustement de CA'**
  String get armorClassBonusSheetTitle;

  /// Segment "Bonus" du `SegmentedToggle` de `armor_class_bonus_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Bonus'**
  String get armorClassBonusSheetBonusOption;

  /// Segment "Malus" du `SegmentedToggle` de `armor_class_bonus_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Malus'**
  String get armorClassBonusSheetMalusOption;

  /// Bouton secondaire "Effacer" de `armor_class_bonus_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get armorClassBonusSheetClearButton;

  /// Bouton primaire "Valider" de `armor_class_bonus_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get armorClassBonusSheetValidateButton;

  /// Eyebrow commun à tout le flux "Montée de niveau" (`LevelUpHeader.eyebrow`), déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'MONTÉE DE NIVEAU'**
  String get levelUpScreenEyebrow;

  /// Eyebrow de l'écran de blocage quand un ou plusieurs niveaux du chaînage ont déjà été validés cette session (`_buildBlocked`), déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'NIVEAU ATTEINT'**
  String get levelUpScreenLevelReachedEyebrow;

  /// `LevelUpHeader.levelLabel`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'NIVEAU {level}'**
  String levelUpScreenLevelLabel(int level);

  /// `SnackBar` du lien "Voir l'historique des niveaux" (aucun écran dédié n'existe encore).
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get levelUpScreenComingSoonSnackBar;

  /// `_applyError` générique du récapitulatif, erreur non `CharacterFailure` interceptée par `_continueFromSummary`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer la montée de niveau. Réessayez.'**
  String get levelUpScreenGenericApplyError;

  /// Message de repli de `_ErrorState` quand l'erreur de chargement n'est pas une `CharacterFailure`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les données de montée de niveau. Réessayez.'**
  String get levelUpScreenGenericLoadError;

  /// Instruction de l'étape `classDecision` (multiclassage/choix de la classe continuée).
  ///
  /// In fr, this message translates to:
  /// **'Choisissez comment ce niveau s\'applique.'**
  String get levelUpScreenClassDecisionInstruction;

  /// Titre d'une tuile "Continuer en {classe}" de l'étape `classDecision`.
  ///
  /// In fr, this message translates to:
  /// **'Continuer en {className}'**
  String levelUpScreenContinueClassOptionTitle(String className);

  /// Sous-titre de la tuile "Continuer" primaire quand ce niveau est bloqué — réutilisé aussi comme corps de l'écran de blocage (`_buildBlocked`), texte identique dans les deux cas.
  ///
  /// In fr, this message translates to:
  /// **'Ce niveau nécessite un choix pas encore disponible dans l\'app.'**
  String get levelUpScreenContinueClassBlockedSubtitle;

  /// Sous-titre par défaut (non bloqué) d'une tuile "Continuer en {classe}".
  ///
  /// In fr, this message translates to:
  /// **'Vous progressez dans votre voie actuelle (niveau {currentLevel} → {nextLevel}).'**
  String levelUpScreenContinueClassSubtitle(int currentLevel, int nextLevel);

  /// Titre d'une tuile "Se multiclasser en {classe}" de l'étape `classDecision`.
  ///
  /// In fr, this message translates to:
  /// **'Se multiclasser en {className}'**
  String levelUpScreenMulticlassOptionTitle(String className);

  /// Sous-titre d'une tuile "Se multiclasser en {classe}" — `abilities` est déjà la liste jointe des caractéristiques qui satisfont le prérequis.
  ///
  /// In fr, this message translates to:
  /// **'Vous débutez au niveau 1 dans cette classe. Prérequis rempli : {abilities}.'**
  String levelUpScreenMulticlassOptionSubtitle(String abilities);

  /// `InfoBanner` de contexte affichée en tête de toute étape concernant la nouvelle classe tant que le multiclassage est en cours.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle classe : {className} (niveau 1)'**
  String levelUpScreenMulticlassInfoBanner(String className);

  /// Titre du bloc teaser de l'annonce de niveau (`_buildAnnouncement`).
  ///
  /// In fr, this message translates to:
  /// **'À venir dans les prochaines étapes'**
  String get levelUpScreenUpcomingStepsTitle;

  /// Ligne teaser "Choix à faire" de l'annonce de niveau — `choiceLabel` est déjà résolu (voir `_choiceStepLabel`).
  ///
  /// In fr, this message translates to:
  /// **'Un choix de {choiceLabel} vous attendra'**
  String levelUpScreenUpcomingChoiceStep(String choiceLabel);

  /// Ligne teaser "Sorts" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'Vos emplacements de sorts vont évoluer'**
  String get levelUpScreenUpcomingSpellsStep;

  /// Ligne teaser "Invocations" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'De nouvelles invocations vous attendront'**
  String get levelUpScreenUpcomingInvocationsStep;

  /// Ligne teaser "Disciplines élémentaires" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'De nouvelles disciplines élémentaires vous attendront'**
  String get levelUpScreenUpcomingElementalDisciplinesStep;

  /// Ligne teaser "Manœuvres" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'De nouvelles manœuvres vous attendront'**
  String get levelUpScreenUpcomingManeuversStep;

  /// Ligne teaser "Tirs arcaniques" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'De nouveaux tirs arcaniques vous attendront'**
  String get levelUpScreenUpcomingArcaneShotsStep;

  /// Ligne teaser "Runes" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'De nouvelles runes vous attendront'**
  String get levelUpScreenUpcomingRunesStep;

  /// Ligne teaser "Infusions" de l'annonce de niveau.
  ///
  /// In fr, this message translates to:
  /// **'Vos infusions vont évoluer'**
  String get levelUpScreenUpcomingInfusionsStep;

  /// Bouton primaire "Continuer" partagé par l'annonce, le récapitulatif et `_StepFooter` (étapes 1 à 3 et dédiées).
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get levelUpScreenContinueButton;

  /// Bouton secondaire "Retour" de `_StepFooter`.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get levelUpScreenBackButton;

  /// Titre de `GainRow` "Nouvelle aptitude" — annonce, étape "Aptitudes" et récapitulatif.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle aptitude'**
  String get levelUpScreenNewFeatureTitle;

  /// Titre de `GainRow` "Nouvelle maîtrise" du bloc "Maîtrises de multiclassage" de l'étape "Aptitudes".
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle maîtrise'**
  String get levelUpScreenNewProficiencyTitle;

  /// `stepLabel` de l'étape "Points de vie" (toujours étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Étape 1 sur {totalSteps} · Points de vie'**
  String levelUpScreenHpStepLabel(int totalSteps);

  /// Titre "Points de vie maximum" — étape "Points de vie" et récapitulatif.
  ///
  /// In fr, this message translates to:
  /// **'Points de vie maximum'**
  String get levelUpScreenMaxHpTitle;

  /// Formule de delta des PV maximum (étape "Points de vie" et récapitulatif).
  ///
  /// In fr, this message translates to:
  /// **'{oldHp} → {newHp} (+{gain})'**
  String levelUpScreenMaxHpDelta(int oldHp, int newHp, int gain);

  /// Libellé du dé de vie, branche multiclassage, étape "Points de vie".
  ///
  /// In fr, this message translates to:
  /// **'Dé de vie de {className} (niveau 1) : d{hitDie}'**
  String levelUpScreenHitDieMulticlassLabel(String className, int hitDie);

  /// Libellé du dé de vie, branche classe continuée, étape "Points de vie".
  ///
  /// In fr, this message translates to:
  /// **'Dé de vie de la classe : d{hitDie}'**
  String levelUpScreenHitDieClassLabel(int hitDie);

  /// Segment "Lancer le dé" du `SegmentedToggle` de méthode PV de l'étape "Points de vie".
  ///
  /// In fr, this message translates to:
  /// **'Lancer le dé (d{hitDie})'**
  String levelUpScreenRollHitDieOption(int hitDie);

  /// Segment "Valeur moyenne" du `SegmentedToggle` de méthode PV de l'étape "Points de vie".
  ///
  /// In fr, this message translates to:
  /// **'Valeur moyenne ({average})'**
  String levelUpScreenAverageHitDieOption(int average);

  /// Ligne "{modificateur} modificateur de Constitution" de l'étape "Points de vie" — `modifier` est déjà formaté avec son signe (`SignedModifierFormatter`).
  ///
  /// In fr, this message translates to:
  /// **'{modifier} modificateur de Constitution'**
  String levelUpScreenConstitutionModifierLabel(String modifier);

  /// Lien "Relancer le dé" de l'étape "Points de vie" (méthode "Lancer le dé").
  ///
  /// In fr, this message translates to:
  /// **'Relancer le dé'**
  String get levelUpScreenRerollDieLink;

  /// Rappel de la formule de valeur moyenne de l'étape "Points de vie" (méthode "Valeur moyenne").
  ///
  /// In fr, this message translates to:
  /// **'(moitié du dé arrondie au supérieur, +1)'**
  String get levelUpScreenAverageDieFormulaHint;

  /// Lien sous le bouton "Continuer" de l'étape "Points de vie" (aucun écran dédié n'existe encore, voir `_showLevelHistoryComingSoon`).
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'historique des niveaux'**
  String get levelUpScreenLevelHistoryLink;

  /// `stepLabel` de l'étape "Aptitudes" sans maîtrises de multiclassage.
  ///
  /// In fr, this message translates to:
  /// **'Étape 2 sur {totalSteps} · Aptitudes de classe'**
  String levelUpScreenAbilitiesStepLabel(int totalSteps);

  /// `stepLabel` de l'étape "Aptitudes" avec maîtrises de multiclassage.
  ///
  /// In fr, this message translates to:
  /// **'Étape 2 sur {totalSteps} · Aptitudes & maîtrises'**
  String levelUpScreenAbilitiesStepLabelWithProficiencies(int totalSteps);

  /// Titre du bloc d'aptitudes automatiques de l'étape "Aptitudes".
  ///
  /// In fr, this message translates to:
  /// **'Vous obtenez automatiquement :'**
  String get levelUpScreenAutomaticFeaturesLabel;

  /// Titre du bloc "Maîtrises de multiclassage" de l'étape "Aptitudes".
  ///
  /// In fr, this message translates to:
  /// **'Maîtrises de multiclassage :'**
  String get levelUpScreenMulticlassProficienciesLabel;

  /// `stepLabel` de l'étape "Choix à faire" — `choiceLabel` est déjà résolu (voir `_choiceStepLabel`).
  ///
  /// In fr, this message translates to:
  /// **'Étape 3 sur {totalSteps} · {choiceLabel}'**
  String levelUpScreenChoiceStepLabel(int totalSteps, String choiceLabel);

  /// Libellé court de `LevelUpChoiceKind.abilityScoreImprovement` pour le `stepLabel`/récapitulatif.
  ///
  /// In fr, this message translates to:
  /// **'Amélioration ou don'**
  String get levelUpScreenChoiceKindAbilityScoreImprovement;

  /// Libellé court de `LevelUpChoiceKind.subclass`.
  ///
  /// In fr, this message translates to:
  /// **'Sous-classe'**
  String get levelUpScreenChoiceKindSubclass;

  /// Libellé court de `LevelUpChoiceKind.fightingStyle`.
  ///
  /// In fr, this message translates to:
  /// **'Style de combat'**
  String get levelUpScreenChoiceKindFightingStyle;

  /// Libellé court de `LevelUpChoiceKind.favoredEnemy`.
  ///
  /// In fr, this message translates to:
  /// **'Ennemi juré'**
  String get levelUpScreenChoiceKindFavoredEnemy;

  /// Libellé court de `LevelUpChoiceKind.pact`.
  ///
  /// In fr, this message translates to:
  /// **'Faveur de pacte'**
  String get levelUpScreenChoiceKindPact;

  /// Instruction de la variante liste "Sous-classe" de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une sous-classe.'**
  String get levelUpScreenChooseSubclassInstruction;

  /// Instruction de la variante liste "Style de combat" de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un style de combat.'**
  String get levelUpScreenChooseFightingStyleInstruction;

  /// Instruction de la variante liste "Ennemi juré" de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un ennemi juré.'**
  String get levelUpScreenChooseFavoredEnemyInstruction;

  /// Instruction de la variante liste "Faveur de pacte" de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre Faveur de pacte.'**
  String get levelUpScreenChoosePactInstruction;

  /// Instruction du sous-état ASI-ou-don de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisissez comment progresser.'**
  String get levelUpScreenChooseProgressionInstruction;

  /// Segment "Répartir +2" du `SegmentedToggle` ASI-ou-don de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Répartir +2'**
  String get levelUpScreenAllocateAbilityOption;

  /// Segment "Choisir un don" du `SegmentedToggle` ASI-ou-don de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisir un don'**
  String get levelUpScreenChooseFeatOption;

  /// Instruction de la variante liste "Don" de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un don.'**
  String get levelUpScreenChooseFeatInstruction;

  /// Titre du sélecteur de caractéristique d'un demi-don à plusieurs choix, étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Caractéristique augmentée par {featName} (+1) :'**
  String levelUpScreenFeatAbilityIncreaseLabel(String featName);

  /// Instruction de la variante allocation ASI de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Répartissez {budget} points entre vos caractéristiques.'**
  String levelUpScreenAllocateBudgetInstruction(int budget);

  /// Ligne "Points restants" de la variante allocation ASI de l'étape "Choix à faire".
  ///
  /// In fr, this message translates to:
  /// **'Points restants : {remaining}/{budget}'**
  String levelUpScreenPointsRemainingLabel(int remaining, int budget);

  /// Ligne affichée une fois le budget ASI entièrement réparti.
  ///
  /// In fr, this message translates to:
  /// **'Tous les points sont répartis.'**
  String get levelUpScreenAllPointsAllocatedLabel;

  /// Formule de delta de caractéristique de `_AllocationRow` (variante allocation ASI).
  ///
  /// In fr, this message translates to:
  /// **'{oldScore} → {newScore} (+{alloc})'**
  String levelUpScreenAbilityScoreDelta(int oldScore, int newScore, int alloc);

  /// `stepLabel` de l'étape "Sorts" quand seul un recalcul automatique d'emplacements est proposé (pas de sélection de sorts connus).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Emplacements de sorts'**
  String levelUpScreenSpellSlotsStepLabel(int stepNumber, int totalSteps);

  /// Titre du bloc de recalcul des emplacements de sorts de l'étape "Sorts" (les deux variantes).
  ///
  /// In fr, this message translates to:
  /// **'Vos emplacements de sorts sont recalculés :'**
  String get levelUpScreenSpellSlotsRecalculatedLabel;

  /// Message affiché quand aucun changement d'emplacement de sorts n'est calculé pour ce niveau, étape "Sorts" (variante sélection de sorts connus).
  ///
  /// In fr, this message translates to:
  /// **'Aucun emplacement de sorts à ce niveau.'**
  String get levelUpScreenNoSpellSlotsAtThisLevel;

  /// `stepLabel` de l'étape "Sorts" quand une sélection de nouveaux sorts/cantrips connus est proposée.
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Sorts'**
  String levelUpScreenSpellsStepLabel(int stepNumber, int totalSteps);

  /// Onglet "Mineurs" (sorts mineurs) du sélecteur de l'étape "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'Mineurs'**
  String get levelUpScreenCantripTab;

  /// Onglet "Sorts" (niveau 1+) du sélecteur de l'étape "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'Sorts'**
  String get levelUpScreenSpellsTab;

  /// Onglet "Grimoire" (Livre des ombres, Pacte du grimoire) du sélecteur de l'étape "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'Grimoire'**
  String get levelUpScreenPactTab;

  /// Titre de section de l'onglet "Mineurs" de l'étape "Sorts", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'SORTS MINEURS CONNUS'**
  String get levelUpScreenKnownCantripsTitle;

  /// Titre de section de l'onglet "Grimoire" de l'étape "Sorts", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'LIVRE DES OMBRES'**
  String get levelUpScreenShadowBookTitle;

  /// Titre de section de l'onglet "Sorts" de l'étape "Sorts", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'NOUVEAUX SORTS CONNUS'**
  String get levelUpScreenKnownSpellsTitle;

  /// Badge "X / Y" de `_QuotaBadge`, partagé par toutes les étapes à quota (Sorts, Invocations, Disciplines élémentaires, Manœuvres, Tirs arcaniques, Runes, Infusions, Métamagie, Expertise).
  ///
  /// In fr, this message translates to:
  /// **'{selected} / {quota}'**
  String levelUpScreenQuotaBadge(int selected, int quota);

  /// Sous-titre d'une tuile de sort candidat de la section "NOUVEAUX SORTS CONNUS" — `metaLine` est déjà résolu (`SpellOption.metaLine`).
  ///
  /// In fr, this message translates to:
  /// **'{metaLine} (niveau {level})'**
  String levelUpScreenSpellMetaLineWithLevel(String metaLine, int level);

  /// Sous-titre d'un sort de la liste étendue du patron (Occultiste) — `baseSubtitle` est déjà résolu.
  ///
  /// In fr, this message translates to:
  /// **'{baseSubtitle} · Patron'**
  String levelUpScreenPatronSpellSubtitle(String baseSubtitle);

  /// `stepLabel` de l'étape "Invocations" (Occultiste).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Invocations'**
  String levelUpScreenInvocationsStepLabel(int stepNumber, int totalSteps);

  /// Titre de section de l'étape "Invocations", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'INVOCATIONS CONNUES'**
  String get levelUpScreenKnownInvocationsTitle;

  /// Message d'état vide de l'étape "Invocations" (cas attendu, pas seulement défensif).
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà toutes les invocations occultistes disponibles.'**
  String get levelUpScreenNoMoreInvocationsMessage;

  /// `stepLabel` de l'étape "Disciplines élémentaires" (Moine, Voie des quatre éléments).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Disciplines élémentaires'**
  String levelUpScreenElementalDisciplinesStepLabel(
    int stepNumber,
    int totalSteps,
  );

  /// Titre de section de l'étape "Disciplines élémentaires", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'DISCIPLINES ÉLÉMENTAIRES CONNUES'**
  String get levelUpScreenKnownElementalDisciplinesTitle;

  /// Message d'état vide de l'étape "Disciplines élémentaires".
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà toutes les disciplines élémentaires disponibles à ce niveau.'**
  String get levelUpScreenNoMoreElementalDisciplinesMessage;

  /// `stepLabel` de l'étape "Manœuvres" (Guerrier, Maître de guerre).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Manœuvres'**
  String levelUpScreenManeuversStepLabel(int stepNumber, int totalSteps);

  /// Titre de section de l'étape "Manœuvres", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'MANŒUVRES CONNUES'**
  String get levelUpScreenKnownManeuversTitle;

  /// Message d'état vide de l'étape "Manœuvres".
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà toutes les manœuvres disponibles.'**
  String get levelUpScreenNoMoreManeuversMessage;

  /// `stepLabel` de l'étape "Tirs arcaniques" (Guerrier, Archer arcanique).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Tirs arcaniques'**
  String levelUpScreenArcaneShotsStepLabel(int stepNumber, int totalSteps);

  /// Titre de section de l'étape "Tirs arcaniques", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'TIRS ARCANIQUES CONNUS'**
  String get levelUpScreenKnownArcaneShotsTitle;

  /// Message d'état vide de l'étape "Tirs arcaniques".
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà tous les tirs arcaniques disponibles.'**
  String get levelUpScreenNoMoreArcaneShotsMessage;

  /// `stepLabel` de l'étape "Runes" (Guerrier, Chevalier runique).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Runes'**
  String levelUpScreenRunesStepLabel(int stepNumber, int totalSteps);

  /// Titre de section de l'étape "Runes", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'RUNES CONNUES'**
  String get levelUpScreenKnownRunesTitle;

  /// Message d'état vide de l'étape "Runes".
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà toutes les runes disponibles.'**
  String get levelUpScreenNoMoreRunesMessage;

  /// `stepLabel` de l'étape "Infusions" (Artificier).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Infusions'**
  String levelUpScreenInfusionsStepLabel(int stepNumber, int totalSteps);

  /// Titre de section "Nouvelles infusions" de l'étape "Infusions", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'NOUVELLES INFUSIONS'**
  String get levelUpScreenNewInfusionsTitle;

  /// Message d'état vide de la section "Nouvelles infusions" de l'étape "Infusions".
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà toutes les infusions disponibles.'**
  String get levelUpScreenNoMoreInfusionsMessage;

  /// Titre de section "Remplacer une infusion" de l'étape "Infusions", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'REMPLACER UNE INFUSION (OPTIONNEL)'**
  String get levelUpScreenReplaceInfusionOptionalTitle;

  /// Titre "REMPLACÉE PAR" de la sous-section échange, étapes "Infusions" et "Métamagie", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'REMPLACÉE PAR'**
  String get levelUpScreenReplacedByLabel;

  /// `stepLabel` de l'étape "Métamagie" (Ensorceleur).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Métamagie'**
  String levelUpScreenMetamagicStepLabel(int stepNumber, int totalSteps);

  /// Titre de section "Nouvelles options" de l'étape "Métamagie", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'NOUVELLES OPTIONS DE MÉTAMAGIE'**
  String get levelUpScreenNewMetamagicOptionsTitle;

  /// Message d'état vide de la section "Nouvelles options" de l'étape "Métamagie".
  ///
  /// In fr, this message translates to:
  /// **'Vous connaissez déjà toutes les options de Métamagie disponibles.'**
  String get levelUpScreenNoMoreMetamagicMessage;

  /// Titre de section "Remplacer une option" de l'étape "Métamagie", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'REMPLACER UNE OPTION (OPTIONNEL)'**
  String get levelUpScreenReplaceMetamagicOptionalTitle;

  /// `stepLabel` de l'étape "Expertise" (Barde/Roublard).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Expertise'**
  String levelUpScreenExpertiseStepLabel(int stepNumber, int totalSteps);

  /// Titre de section de l'étape "Expertise", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'COMPÉTENCES EN EXPERTISE'**
  String get levelUpScreenExpertiseSkillsTitle;

  /// Libellé "Outils de voleur" — tuile de substitution de l'étape "Expertise" et récapitulatif (Roublard, édition 2014).
  ///
  /// In fr, this message translates to:
  /// **'Outils de voleur'**
  String get levelUpScreenThievesToolsLabel;

  /// Sous-titre de la tuile de substitution "Outils de voleur" de l'étape "Expertise".
  ///
  /// In fr, this message translates to:
  /// **'Substitue une des places d\'Expertise à la maîtrise des outils de voleur.'**
  String get levelUpScreenThievesToolsSubstitutionHint;

  /// Message d'état vide de l'étape "Expertise" (aucune compétence candidate).
  ///
  /// In fr, this message translates to:
  /// **'Aucune compétence déjà maîtrisée à faire passer en Expertise.'**
  String get levelUpScreenNoExpertiseCandidatesMessage;

  /// `stepLabel` de l'étape "Ascendance draconique" (Ensorceleur, Lignage draconique, niveau 1 de sous-classe).
  ///
  /// In fr, this message translates to:
  /// **'Étape {stepNumber} sur {totalSteps} · Ascendance draconique'**
  String levelUpScreenDraconicAncestryStepLabel(int stepNumber, int totalSteps);

  /// Titre de section de l'étape "Ascendance draconique", déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'TYPE DE DÉGÂTS'**
  String get levelUpScreenDamageTypeTitle;

  /// Titre de `GainRow` "Nouveaux emplacements de sorts" (déblocage net d'un palier) — étape "Sorts" et récapitulatif.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux emplacements de sorts'**
  String get levelUpScreenNewSpellSlotsTitle;

  /// Titre de `GainRow` "Emplacements de sorts renforcés" (renfort d'un palier déjà actif) — étape "Sorts" et récapitulatif.
  ///
  /// In fr, this message translates to:
  /// **'Emplacements de sorts renforcés'**
  String get levelUpScreenReinforcedSpellSlotsTitle;

  /// Sous-titre de `GainRow` d'un palier d'emplacements nouvellement débloqué.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {spellLevel} débloqué'**
  String levelUpScreenSpellSlotUnlockedSubtitle(int spellLevel);

  /// Sous-titre de `GainRow` d'un palier d'emplacements renforcé.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {spellLevel} : {oldTotal} → {newTotal} (+{delta})'**
  String levelUpScreenSpellSlotReinforcedSubtitle(
    int spellLevel,
    int oldTotal,
    int newTotal,
    int delta,
  );

  /// Titre de `GainRow` de magie de pacte (Occultiste), premier dip.
  ///
  /// In fr, this message translates to:
  /// **'Magie de pacte débloquée'**
  String get levelUpScreenPactMagicUnlockedTitle;

  /// Sous-titre de `GainRow` de magie de pacte, premier dip.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {slotLevel} · {charges} charge(s)'**
  String levelUpScreenPactMagicUnlockedSubtitle(int slotLevel, int charges);

  /// Titre de `GainRow` de magie de pacte, charges renforcées (niveau de charge inchangé, ou les deux changent).
  ///
  /// In fr, this message translates to:
  /// **'Charges de pacte renforcées'**
  String get levelUpScreenPactChargesReinforcedTitle;

  /// Sous-titre de `GainRow` de magie de pacte, charges renforcées à niveau de charge inchangé.
  ///
  /// In fr, this message translates to:
  /// **'{oldCharges} → {newCharges} charges (niveau {slotLevel})'**
  String levelUpScreenPactChargesReinforcedSubtitle(
    int oldCharges,
    int newCharges,
    int slotLevel,
  );

  /// Titre de `GainRow` de magie de pacte, niveau de charge amélioré à charges inchangées.
  ///
  /// In fr, this message translates to:
  /// **'Charges de pacte améliorées'**
  String get levelUpScreenPactChargesImprovedTitle;

  /// Sous-titre de `GainRow` de magie de pacte, niveau de charge amélioré à charges inchangées.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {oldSlotLevel} → {newSlotLevel} ({newCharges} charges)'**
  String levelUpScreenPactChargesImprovedSubtitle(
    int oldSlotLevel,
    int newSlotLevel,
    int newCharges,
  );

  /// Sous-titre de `GainRow` de magie de pacte, charges ET niveau de charge changent à la fois.
  ///
  /// In fr, this message translates to:
  /// **'{oldCharges} → {newCharges} charges, niveau {oldSlotLevel} → {newSlotLevel}'**
  String levelUpScreenPactChargesBothSubtitle(
    int oldCharges,
    int newCharges,
    int oldSlotLevel,
    int newSlotLevel,
  );

  /// Titre de `GainRow` du récapitulatif, étape "Choix à faire" en mode don (ASI).
  ///
  /// In fr, this message translates to:
  /// **'Don'**
  String get levelUpScreenFeatSummaryTitle;

  /// Sous-titre de `GainRow` du récapitulatif, don avec augmentation de caractéristique choisie.
  ///
  /// In fr, this message translates to:
  /// **'{featName} ({abilityLabel} +1)'**
  String levelUpScreenFeatAbilityBonusSubtitle(
    String featName,
    String abilityLabel,
  );

  /// Un élément de la liste jointe du sous-titre de `GainRow` du récapitulatif, mode allocation ASI.
  ///
  /// In fr, this message translates to:
  /// **'{label} +{amount}'**
  String levelUpScreenAbilityAllocationSummaryItem(String label, int amount);

  /// Titre de `GainRow` du récapitulatif, étape "Choix à faire" en mode allocation ASI.
  ///
  /// In fr, this message translates to:
  /// **'Amélioration de caractéristique'**
  String get levelUpScreenAbilityScoreImprovementTitle;

  /// Titre de `GainRow` du récapitulatif, bloc "Sorts appris" (sorts mineurs).
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux sorts mineurs'**
  String get levelUpScreenNewCantripsTitle;

  /// Titre de `GainRow` du récapitulatif, bloc "Sorts appris" (niveau 1+).
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux sorts appris'**
  String get levelUpScreenNewSpellsLearnedTitle;

  /// Titre de `GainRow` du récapitulatif, bloc "Sorts appris" (Livre des ombres).
  ///
  /// In fr, this message translates to:
  /// **'Livre des ombres'**
  String get levelUpScreenShadowBookGainTitle;

  /// Titre de `GainRow` du récapitulatif, ajout du sort "Appel de familier" (Pacte de la chaîne).
  ///
  /// In fr, this message translates to:
  /// **'Appel de familier ajouté'**
  String get levelUpScreenFamiliarAddedTitle;

  /// Sous-titre de `GainRow` "Appel de familier ajouté".
  ///
  /// In fr, this message translates to:
  /// **'Pacte de la chaîne'**
  String get levelUpScreenChainPactSubtitle;

  /// Titre de `GainRow` du récapitulatif, un sort inné racial nouvellement accordé.
  ///
  /// In fr, this message translates to:
  /// **'Sort inné racial'**
  String get levelUpScreenRacialInnateSpellTitle;

  /// Titre de `GainRow` du récapitulatif, bloc "Invocation(s)".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouvelle invocation occultiste} other{Nouvelles invocations occultistes}}'**
  String levelUpScreenNewInvocationsSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, bloc "Discipline(s) élémentaire(s)".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouvelle discipline élémentaire} other{Nouvelles disciplines élémentaires}}'**
  String levelUpScreenNewElementalDisciplinesSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, bloc "Manœuvre(s)".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouvelle manœuvre} other{Nouvelles manœuvres}}'**
  String levelUpScreenNewManeuversSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, bloc "Tir(s) arcanique(s)".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouveau tir arcanique} other{Nouveaux tirs arcaniques}}'**
  String levelUpScreenNewArcaneShotsSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, bloc "Rune(s)".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouvelle rune} other{Nouvelles runes}}'**
  String levelUpScreenNewRunesSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, bloc "Infusion(s)".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouvelle infusion} other{Nouvelles infusions}}'**
  String levelUpScreenNewInfusionsSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, échange d'infusion.
  ///
  /// In fr, this message translates to:
  /// **'Infusion remplacée'**
  String get levelUpScreenInfusionSwapTitle;

  /// Sous-titre de `GainRow` du récapitulatif, échange d'infusion ou de Métamagie.
  ///
  /// In fr, this message translates to:
  /// **'{removedName} → {addedName}'**
  String levelUpScreenSwapSubtitle(String removedName, String addedName);

  /// Titre de `GainRow` du récapitulatif, bloc "Métamagie".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Nouvelle option de Métamagie} other{Nouvelles options de Métamagie}}'**
  String levelUpScreenNewMetamagicOptionsSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, échange de Métamagie.
  ///
  /// In fr, this message translates to:
  /// **'Métamagie remplacée'**
  String get levelUpScreenMetamagicSwapTitle;

  /// Titre de `GainRow` du récapitulatif, bloc "Expertise".
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Expertise} other{Expertises}}'**
  String levelUpScreenExpertiseSummaryTitle(int count);

  /// Titre de `GainRow` du récapitulatif, bloc "Ascendance draconique".
  ///
  /// In fr, this message translates to:
  /// **'Ascendance draconique'**
  String get levelUpScreenDraconicAncestryTitle;

  /// Message de `_EmptyFeaturesState` (état vide de l'étape "Aptitudes").
  ///
  /// In fr, this message translates to:
  /// **'Aucune nouvelle aptitude de classe à ce niveau.'**
  String get levelUpScreenNoNewFeaturesMessage;

  /// Message générique de repli de `_EmptyChoiceState` (étape "Choix à faire", cas défensif).
  ///
  /// In fr, this message translates to:
  /// **'Aucune option disponible pour ce choix.'**
  String get levelUpScreenNoOptionAvailableMessage;

  /// Titre de l'écran de blocage (`_buildBlocked`) — `level` est le niveau DANS la classe concernée, jamais le niveau total.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level} : choix requis'**
  String levelUpScreenBlockedLevelTitle(int level);

  /// Bouton primaire de l'écran de blocage (`_buildBlocked`).
  ///
  /// In fr, this message translates to:
  /// **'Retour à la fiche'**
  String get levelUpScreenBackToSheetButton;

  /// Bouton secondaire "Réessayer" de `_ErrorState`.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get levelUpScreenRetryButton;

  /// Titre de `CharacterClassChoicesCard`, onglet "Compétences".
  ///
  /// In fr, this message translates to:
  /// **'CHOIX DE CLASSE'**
  String get characterClassChoicesCardTitle;

  /// Libellé d'une entrée "Sous-classe" quand une seule classe du personnage a une sous-classe choisie (cas le plus courant).
  ///
  /// In fr, this message translates to:
  /// **'Sous-classe'**
  String get characterClassChoicesCardSubclassLabel;

  /// Libellé d'une entrée "Sous-classe" désambiguïsé par nom de classe, quand plus d'une classe du personnage a une sous-classe choisie (multiclassage).
  ///
  /// In fr, this message translates to:
  /// **'Sous-classe ({className})'**
  String characterClassChoicesCardSubclassLabelWithClass(String className);

  /// Titre par défaut de `CharacterClassFeaturesCard` (surchargeable via son paramètre `title`, voir `character_spells_tab_body.dart`).
  ///
  /// In fr, this message translates to:
  /// **'APTITUDES DE CLASSE'**
  String get characterClassFeaturesCardTitle;

  /// Libellé affiché à droite d'une aptitude de classe passive (sans compteur d'usage), carte `CharacterClassFeaturesCard`.
  ///
  /// In fr, this message translates to:
  /// **'Passive'**
  String get characterClassFeaturesCardPassiveLabel;

  /// Badge "Niv. {N}" d'une aptitude de classe passive sans sort inné (matrice d'états, ticket Project #7 #371), carte `CharacterClassFeaturesCard`.
  ///
  /// In fr, this message translates to:
  /// **'Niv. {level}'**
  String characterClassFeaturesCardLevelBadge(int level);

  /// Badge violet "Sort : {nom}" d'une aptitude de classe liée à un seul sort inné (`class_features.innate_spell_id`, matrice d'états, ticket Project #7 #371), carte `CharacterClassFeaturesCard`.
  ///
  /// In fr, this message translates to:
  /// **'Sort : {name}'**
  String characterClassFeaturesCardSpellBadgeSingular(String name);

  /// Badge affiché quand une aptitude de classe à usage limité n'a plus de charge disponible (matrice d'états, ticket Project #7 #371 — libellé "Épuisée", jamais "Utilisée", décision de Matthias), carte `CharacterClassFeaturesCard`.
  ///
  /// In fr, this message translates to:
  /// **'Épuisée'**
  String get characterClassFeaturesCardExhaustedBadge;

  /// Compteur "X/Y" (objets actifs / plafond dynamique) de "Bricolage magique" (Artificier, plafond de concurrence, ticket Project #7 #374) — jamais une valeur figée, [cap] suit le modificateur d'Intelligence courant. Carte `CharacterClassFeaturesCard`.
  ///
  /// In fr, this message translates to:
  /// **'{activeCount}/{cap}'**
  String characterClassFeaturesCardConcurrencyCapCounter(
    int activeCount,
    int cap,
  );

  /// Lu par un lecteur d'écran à la place du compteur "X/Y" muet (même convention que `ClassFeatureUsageFormatter.format` ailleurs sur cette carte), ticket Project #7 #374.
  ///
  /// In fr, this message translates to:
  /// **'Bricolage magique : {activeCount} objet(s) actif(s) sur {cap}'**
  String characterClassFeaturesCardConcurrencyCapSemanticLabel(
    int activeCount,
    int cap,
  );

  /// Libellé "Utiliser" affiché à droite du compteur "X/Y" de "Bricolage magique" (retour direction-artistique du 22/12/2026, ticket Project #7 #374) — remplace le chevron générique trompeur. Clé dédiée à ce site d'appel, jamais réutilisée pour `classFeatureInfoPanelUseButton` (convention du dépôt).
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get characterClassFeaturesCardMagicalTinkeringUseLabel;

  /// Libellé "Gérer" affiché à droite de la ligne "Infusion d'objets" (Artificier, ticket Project #7 #375, lève D93) — remplace le chevron générique trompeur, même précédent que `characterClassFeaturesCardMagicalTinkeringUseLabel`. Ouvre `showInfusionManagementSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Gérer'**
  String get characterClassFeaturesCardInfusionManagementManageLabel;

  /// Titre de `CharacterFeatsCard`, onglet "Aptitudes".
  ///
  /// In fr, this message translates to:
  /// **'DONS'**
  String get characterFeatsCardTitle;

  /// Badge affiché quand un don à usage limité par repos n'a plus de charge disponible (ticket Project #7 #372, même matrice d'états que `characterClassFeaturesCardExhaustedBadge`), carte `CharacterFeatsCard`.
  ///
  /// In fr, this message translates to:
  /// **'Épuisée'**
  String get characterFeatsCardExhaustedBadge;

  /// Titre de `CharacterRacialTraitsCard`, onglet "Aptitudes".
  ///
  /// In fr, this message translates to:
  /// **'TRAITS RACIAUX'**
  String get characterRacialTraitsCardTitle;

  /// Libellé affiché à droite d'un trait racial quand `CharacterRacialTrait.isUsableAtLevel` est faux pour le niveau du personnage (ticket Project #7 #373) : soit le trait n'a aucun usage limité applicable (aucune correspondance dans `race_trait_limited_uses`), soit son `minLevel` requis n'est pas encore atteint (ex. "Révélation céleste" de l'Aasimar avant le niveau 3) — voir la doc de classe de `CharacterRacialTraitsCard`.
  ///
  /// In fr, this message translates to:
  /// **'Passive'**
  String get characterRacialTraitsCardPassiveLabel;

  /// Badge affiché quand un trait racial à usage limité par repos n'a plus de charge disponible (ticket Project #7 #373, même matrice d'états que `characterFeatsCardExhaustedBadge`/`characterClassFeaturesCardExhaustedBadge`), carte `CharacterRacialTraitsCard`.
  ///
  /// In fr, this message translates to:
  /// **'Épuisée'**
  String get characterRacialTraitsCardExhaustedBadge;

  /// Badge violet "Sort : {nom}" posé sur un trait racial rattaché à un seul sort inné (`RacialSpellBadgeResolver`, ticket Project #7 #371), carte `CharacterRacialTraitsCard`.
  ///
  /// In fr, this message translates to:
  /// **'Sort : {name}'**
  String characterRacialTraitsCardSpellBadgeSingular(String name);

  /// Badge violet "Sorts : {nom1}, {nom2}…" posé sur un trait racial rattaché à 2+ sorts innés à des paliers différents (ex. Tieffelin), `names` déjà joints par l'appelant (triés par niveau de personnage croissant), tronqué visuellement par l'ellipse du widget (`maxLines: 1`) plutôt que par ce message — carte `CharacterRacialTraitsCard`.
  ///
  /// In fr, this message translates to:
  /// **'Sorts : {names}'**
  String characterRacialTraitsCardSpellBadgePlural(String names);

  /// Titre de `CharacterRaceChoicesCard`, onglet "Compétences".
  ///
  /// In fr, this message translates to:
  /// **'CHOIX DE RACE'**
  String get characterRaceChoicesCardTitle;

  /// Libellé d'une entrée de compétence de race à choix, carte `CharacterRaceChoicesCard`.
  ///
  /// In fr, this message translates to:
  /// **'Compétence'**
  String get characterRaceChoicesCardSkillLabel;

  /// Libellé d'une entrée d'outil de race à choix, carte `CharacterRaceChoicesCard`.
  ///
  /// In fr, this message translates to:
  /// **'Outil'**
  String get characterRaceChoicesCardToolLabel;

  /// Titre de `CharacterProficienciesCard`, volet "Compétences".
  ///
  /// In fr, this message translates to:
  /// **'MAÎTRISES'**
  String get characterProficienciesCardTitle;

  /// Libellé de la ligne des maîtrises d'armures de `CharacterProficienciesCard`. Colonne étroite : un mot court.
  ///
  /// In fr, this message translates to:
  /// **'Armures'**
  String get characterProficienciesCardArmorLabel;

  /// Libellé de la ligne des maîtrises d'armes de `CharacterProficienciesCard`. Colonne étroite : un mot court.
  ///
  /// In fr, this message translates to:
  /// **'Armes'**
  String get characterProficienciesCardWeaponsLabel;

  /// Libellé de la ligne des maîtrises d'outils de `CharacterProficienciesCard`. Colonne étroite : un mot court.
  ///
  /// In fr, this message translates to:
  /// **'Outils'**
  String get characterProficienciesCardToolsLabel;

  /// Titre de `CharacterLanguagesCard`, volet "Compétences".
  ///
  /// In fr, this message translates to:
  /// **'LANGUES CONNUES'**
  String get characterLanguagesCardTitle;

  /// Libellé de la seule ligne de `CharacterLanguagesCard` (langues parlées). Colonne étroite : un mot court.
  ///
  /// In fr, this message translates to:
  /// **'Parlées'**
  String get characterLanguagesCardSpokenLabel;

  /// Titre de `CharacterInvocationsCard`, onglet "Compétences".
  ///
  /// In fr, this message translates to:
  /// **'INVOCATIONS CONNUES'**
  String get characterInvocationsCardTitle;

  /// Titre de `CharacterPactWeaponCard`, onglet "Personnage" (Occultiste, Pacte de la lame).
  ///
  /// In fr, this message translates to:
  /// **'ARME DE PACTE'**
  String get characterPactWeaponCardTitle;

  /// Ligne d'information affichée quand la sous-classe du personnage est Lame maudite, carte `CharacterPactWeaponCard`.
  ///
  /// In fr, this message translates to:
  /// **'Lame maudite : vous pouvez utiliser le Charisme à la place de la Force ou de la Dextérité pour l\'attaque et les dégâts.'**
  String get characterPactWeaponCardCursedBladeText;

  /// Rappel de règle toujours affiché en pied de `CharacterPactWeaponCard`.
  ///
  /// In fr, this message translates to:
  /// **'Invoquée par une action. Disparaît si elle reste à plus de 1,50 m de vous pendant 1 minute, ou si vous l\'invoquez à nouveau.'**
  String get characterPactWeaponCardReminderText;

  /// Chip "Arme magique" de `CharacterPactWeaponCard` quand une forme est choisie.
  ///
  /// In fr, this message translates to:
  /// **'Arme magique'**
  String get characterPactWeaponCardMagicWeaponChip;

  /// Chip "Maîtrisée" de `CharacterPactWeaponCard` quand une forme est choisie.
  ///
  /// In fr, this message translates to:
  /// **'Maîtrisée'**
  String get characterPactWeaponCardProficientChip;

  /// Titre de l'état vide de `CharacterPactWeaponCard` (aucune forme choisie encore).
  ///
  /// In fr, this message translates to:
  /// **'Aucune forme choisie'**
  String get characterPactWeaponCardEmptyTitle;

  /// Description de l'état vide de `CharacterPactWeaponCard`.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la forme que prend votre arme lorsque vous l\'invoquez.'**
  String get characterPactWeaponCardEmptyDescription;

  /// Libellé du bouton de `CharacterPactWeaponCard` quand aucune forme n'est encore choisie.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une forme'**
  String get characterPactWeaponCardChooseFormButton;

  /// Libellé du bouton de `CharacterPactWeaponCard` quand une forme est déjà choisie.
  ///
  /// In fr, this message translates to:
  /// **'Changer de forme'**
  String get characterPactWeaponCardChangeFormButton;

  /// Libellé d'accessibilité (`Semantics.label`) de la forme choisie quand aucun dé de dégâts n'est connu, `CharacterPactWeaponCard`.
  ///
  /// In fr, this message translates to:
  /// **'Arme de pacte : {name}'**
  String characterPactWeaponCardSemanticLabel(String name);

  /// Libellé d'accessibilité (`Semantics.label`) de la forme choisie quand un dé de dégâts est connu, `CharacterPactWeaponCard`.
  ///
  /// In fr, this message translates to:
  /// **'Arme de pacte : {name}, {damage}'**
  String characterPactWeaponCardSemanticLabelWithDamage(
    String name,
    String damage,
  );

  /// Libellé de l'action "Infos" de `showClassFeatureActionSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Infos'**
  String get classFeatureActionSheetInfoLabel;

  /// Libellé de l'action "Utiliser" de `showClassFeatureActionSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get classFeatureActionSheetUseLabel;

  /// Texte de fin de ligne de l'action "Utiliser" quand l'aptitude n'a plus d'utilisation restante, `showClassFeatureActionSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Épuisée'**
  String get classFeatureActionSheetExhaustedLabel;

  /// Ligne "niveau d'obtention" du panneau "Infos" d'une aptitude de classe, `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Obtenue au niveau {level}.'**
  String classFeatureInfoPanelObtainedAtLevel(int level);

  /// Libellé de la ligne "Utilisations" du panneau "Infos" d'une aptitude de classe, `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Utilisations'**
  String get classFeatureInfoPanelUsesLabel;

  /// Valeur de la ligne "Utilisations" quand l'aptitude est passive, `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Passive'**
  String get classFeatureInfoPanelPassiveLabel;

  /// Aptitude de classe utilisable sans limite (Rage, Forme sauvage au niveau 20) : badge de la carte "APTITUDES DE CLASSE" à la place des pastilles, et valeur de la ligne "Utilisations" du panneau "Infos".
  ///
  /// In fr, this message translates to:
  /// **'Illimité'**
  String get classFeatureUnlimitedLabel;

  /// Titre de section "DESCRIPTION" du panneau "Infos" d'une aptitude de classe, `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'DESCRIPTION'**
  String get classFeatureInfoPanelDescriptionLabel;

  /// Repli affiché quand la description de l'aptitude est vide, `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Description indisponible.'**
  String get classFeatureInfoPanelDescriptionUnavailable;

  /// Bouton primaire de pied du panneau "Infos" d'une aptitude de classe à usage limité, `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get classFeatureInfoPanelUseButton;

  /// Libellé de la ligne "Activation" du panneau "Infos" d'une aptitude de classe (ticket Project #7 #371), `showClassFeatureInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Activation'**
  String get classFeatureInfoPanelActivationLabel;

  /// Libellé de la ligne "Déclencheur" du panneau "Infos" d'une aptitude de classe à réaction (ticket Project #7 #371), `showClassFeatureInfoPanel` — même libellé que `spellInfoPanelReactionTriggerLabel`, clé séparée (voir le rationale de duplication de ce panneau).
  ///
  /// In fr, this message translates to:
  /// **'Déclencheur'**
  String get classFeatureInfoPanelReactionTriggerLabel;

  /// Libellé de la ligne "Portée" du panneau "Infos" d'une aptitude de classe (ticket Project #7 #371), `showClassFeatureInfoPanel`, quand `class_features.range` est renseigné.
  ///
  /// In fr, this message translates to:
  /// **'Portée'**
  String get classFeatureInfoPanelRangeLabel;

  /// Libellé FR/EN de `FeatureActivation.action` (ticket Project #7 #371), partagé par les panneaux "Infos" d'une aptitude de classe et d'un don — voir `feature_activation_label.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Action'**
  String get featureActivationActionLabel;

  /// Libellé FR/EN de `FeatureActivation.actionBonus` (ticket Project #7 #371) — voir `feature_activation_label.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Action bonus'**
  String get featureActivationActionBonusLabel;

  /// Libellé FR/EN de `FeatureActivation.reaction` (ticket Project #7 #371) — voir `feature_activation_label.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Réaction'**
  String get featureActivationReactionLabel;

  /// Libellé FR/EN de `FeatureActivation.passive` (ticket Project #7 #371) — voir `feature_activation_label.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Passif'**
  String get featureActivationPassiveLabel;

  /// Ligne "Prérequis" du panneau "Infos" d'un don, `showFeatInfoPanel`, quand renseigné.
  ///
  /// In fr, this message translates to:
  /// **'Prérequis : {prerequisite}'**
  String featInfoPanelPrerequisiteLabel(String prerequisite);

  /// Libellé de la ligne "Activation" du panneau "Infos" d'un don (ticket Project #7 #371), `showFeatInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Activation'**
  String get featInfoPanelActivationLabel;

  /// Libellé de la ligne "Déclencheur" du panneau "Infos" d'un don à réaction (ticket Project #7 #371), `showFeatInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Déclencheur'**
  String get featInfoPanelReactionTriggerLabel;

  /// Libellé de la ligne "Portée" du panneau "Infos" d'un don (ticket Project #7 #371), `showFeatInfoPanel`, quand `feats.range` est renseigné.
  ///
  /// In fr, this message translates to:
  /// **'Portée'**
  String get featInfoPanelRangeLabel;

  /// Titre de section "DESCRIPTION" du panneau "Infos" d'un don, `showFeatInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'DESCRIPTION'**
  String get featInfoPanelDescriptionLabel;

  /// Libellé de la ligne "Utilisations" du panneau "Infos" d'un don à usage limité par repos (ticket Project #7 #372), `showFeatInfoPanel` — cette ligne n'est affichée que pour un don à usage limité, jamais pour un don passif (voir la doc de classe de `showFeatInfoPanel`).
  ///
  /// In fr, this message translates to:
  /// **'Utilisations'**
  String get featInfoPanelUsesLabel;

  /// Bouton primaire de pied du panneau "Infos" d'un don à usage limité par repos (ticket Project #7 #372), `showFeatInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get featInfoPanelUseButton;

  /// Titre de section "DESCRIPTION" du panneau "Infos" d'un trait racial, `showRacialTraitInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'DESCRIPTION'**
  String get racialTraitInfoPanelDescriptionLabel;

  /// Repli affiché quand la description du trait racial est vide, `showRacialTraitInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Description indisponible.'**
  String get racialTraitInfoPanelDescriptionUnavailable;

  /// Libellé de la ligne "Utilisations" du panneau "Infos" d'un trait racial à usage limité par repos (ticket Project #7 #373), `showRacialTraitInfoPanel` — cette ligne n'est affichée que pour un trait à usage limité ET déjà utilisable au niveau du personnage (voir `CharacterRacialTrait.isUsableAtLevel`).
  ///
  /// In fr, this message translates to:
  /// **'Utilisations'**
  String get racialTraitInfoPanelUsesLabel;

  /// Bouton primaire de pied du panneau "Infos" d'un trait racial à usage limité par repos (ticket Project #7 #373), `showRacialTraitInfoPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get racialTraitInfoPanelUseButton;

  /// Message d'erreur de chargement du catalogue, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le catalogue. Réessayez.'**
  String get proficiencyDetailPanelLoadErrorMessage;

  /// Message d'état vide dédié au token 'boucliers (non métalliques)', toujours vide dans ce catalogue — voir `DruidNonMetallicEquipment`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun bouclier non métallique disponible dans le catalogue actuel.'**
  String get proficiencyDetailPanelNoNonMetallicShieldMessage;

  /// Message d'état vide générique de repli (cas défensif, non couvert par la spec direction-artistique), `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet correspondant disponible dans le catalogue actuel.'**
  String get proficiencyDetailPanelNoMatchingItemMessage;

  /// Préfixe de la ligne "Propriétés" d'une arme, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Propriétés : '**
  String get proficiencyDetailPanelPropertiesLabel;

  /// Libellé de la ligne "CA" du gabarit réduit d'un bouclier, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'CA'**
  String get proficiencyDetailPanelAcLabel;

  /// Libellé de la ligne "CA de base" du gabarit complet d'une armure, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'CA de base'**
  String get proficiencyDetailPanelAcBaseLabel;

  /// Libellé de la ligne "Bonus Dex" du gabarit complet d'une armure, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Bonus Dex'**
  String get proficiencyDetailPanelDexBonusLabel;

  /// Libellé de la ligne "Force requise" du gabarit complet d'une armure, quand renseignée, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Force requise'**
  String get proficiencyDetailPanelStrengthRequirementLabel;

  /// Libellé de la ligne "Désavantage discrétion" du gabarit complet d'une armure, quand vrai, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Désavantage discrétion'**
  String get proficiencyDetailPanelStealthDisadvantageLabel;

  /// Valeur de la ligne "Désavantage discrétion" quand vrai, `showProficiencyDetailPanel`.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get proficiencyDetailPanelYesLabel;

  /// Titre de la feuille `showPactWeaponPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Forme de l\'arme'**
  String get pactWeaponPickerSheetTitle;

  /// Texte d'indice du champ de recherche de `showPactWeaponPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une arme...'**
  String get pactWeaponPickerSheetSearchHint;

  /// Message d'erreur de chargement des armes éligibles, `showPactWeaponPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les armes. Réessayez.'**
  String get pactWeaponPickerSheetLoadErrorMessage;

  /// Message d'état vide (catalogue sans arme éligible), `showPactWeaponPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Aucune arme disponible.'**
  String get pactWeaponPickerSheetEmptyMessage;

  /// Message affiché quand la recherche ne trouve aucune arme, `showPactWeaponPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Aucune arme trouvée.'**
  String get pactWeaponPickerSheetNoResultsMessage;

  /// Titre de la feuille `showWeaponSlotPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un set'**
  String get weaponSlotPickerSheetTitle;

  /// Texte affiché en fin de ligne pour un set sans arme équipée, `showWeaponSlotPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Vide'**
  String get weaponSlotPickerSheetEmptyLabel;

  /// Titre de la feuille `showMagicalTinkeringItemPickerSheet` (action "Utiliser" de "Bricolage magique", ticket Project #7 #374).
  ///
  /// In fr, this message translates to:
  /// **'Choisir un objet'**
  String get magicalTinkeringItemPickerSheetTitle;

  /// Titre de la sheet "Gérer mes infusions" (Artificier, ligne "Infusion d'objets" de la carte "Aptitudes de classe", ticket Project #7 #375, lève D93).
  ///
  /// In fr, this message translates to:
  /// **'Gérer mes infusions'**
  String get infusionManagementSheetTitle;

  /// Plafond affiché en tête de la sheet "Gérer mes infusions" (ticket Project #7 #375) : nombre d'objets portant actuellement une infusion active / plafond RAW par niveau d'Artificier (`domain/infused_items_cap.dart`).
  ///
  /// In fr, this message translates to:
  /// **'{activeCount}/{cap} objets infusés'**
  String infusionManagementSheetCapLabel(int activeCount, int cap);

  /// Lu par un lecteur d'écran à la place du compteur "X/Y" muet (même convention que `characterClassFeaturesCardConcurrencyCapSemanticLabel`), ticket Project #7 #375.
  ///
  /// In fr, this message translates to:
  /// **'{activeCount} objets infusés sur {cap}'**
  String infusionManagementSheetCapSemanticLabel(int activeCount, int cap);

  /// Rappel textuel de la fenêtre de réassignation RAW (décision de Matthias, 22/12/2026, ticket Project #7 #375) — purement informatif, ne bloque jamais le tap d'une ligne (vérifié côté client nulle part, même précédent que l'exclusivité armure/bouclier).
  ///
  /// In fr, this message translates to:
  /// **'Rappel RAW : une infusion ne peut être posée ou déplacée qu\'à la fin d\'un repos long.'**
  String get infusionManagementSheetRawReminder;

  /// `trailingText` d'une ligne d'infusion connue sans objet assigné (ticket Project #7 #375).
  ///
  /// In fr, this message translates to:
  /// **'Non assignée'**
  String get infusionManagementSheetUnassignedLabel;

  /// Titre de la feuille "Choisir un objet" de la sheet "Gérer mes infusions" (Artificier, ticket Project #7 #375, lève D93) — même texte que `magicalTinkeringItemPickerSheetTitle`, clé dédiée (sheet distincte).
  ///
  /// In fr, this message translates to:
  /// **'Choisir un objet'**
  String get infusionItemPickerSheetTitle;

  /// Message affiché quand l'inventaire ne contient aucun objet non magique à infuser (ticket Project #7 #375) — même texte que `magicalTinkeringItemPickerSheetEmptyMessage`, clé dédiée.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet non magique dans l\'inventaire.'**
  String get infusionItemPickerSheetEmptyMessage;

  /// Message affiché quand aucun objet d'inventaire n'est éligible (`MagicalTinkeringEligibleItems.filter` vide), `showMagicalTinkeringItemPickerSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet non magique dans l\'inventaire.'**
  String get magicalTinkeringItemPickerSheetEmptyMessage;

  /// SnackBar de succès de `_useMagicalTinkering` (onglet "Aptitudes", investissement de "Bricolage magique" dans un objet, ticket Project #7 #374) — même principe que `characterDetailFeatureUseSuccessMessage`.
  ///
  /// In fr, this message translates to:
  /// **'{itemName} investi.'**
  String characterDetailMagicalTinkeringUseSuccessMessage(String itemName);

  /// SnackBar d'échec de `_useMagicalTinkering`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'investir cet objet. Réessayez.'**
  String get characterDetailMagicalTinkeringUseErrorMessage;

  /// Libellé de la tuile pointillée "+ Objet" en pied de l'onglet Butin d'un groupe (`DashedAddTile`).
  ///
  /// In fr, this message translates to:
  /// **'Objet'**
  String get characterInventoryTabBodyAddItemButtonLabel;

  /// Libellé du bouton "Récompense" de `InventoryAddRowButtons` (`_RewardButton`), sans usage à l'écran depuis le ticket #416.
  ///
  /// In fr, this message translates to:
  /// **'RÉCOMPENSE'**
  String get characterInventoryTabBodyRewardButtonLabel;

  /// Message affiché quand au moins un objet existe dans l'inventaire mais qu'aucun ne correspond au filtre de catégorie actif (`SheetMessageCard`).
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet dans cette catégorie.'**
  String get characterInventoryTabBodyNoFilterMatchMessage;

  /// Lien sous le message « Aucun objet dans cette catégorie » de l'onglet Sac (`SheetMessageCard`, ticket #377) : remet le filtre de catégorie sur « Tout ».
  ///
  /// In fr, this message translates to:
  /// **'Tout afficher'**
  String get characterInventoryTabBodyShowAllButton;

  /// Titre (majuscules) de la carte des objets équipés de l'onglet Sac, et pastille d'état de ses lignes (`V3Sac.dc.html:57, :66`).
  ///
  /// In fr, this message translates to:
  /// **'ÉQUIPÉ'**
  String get characterInventoryTabBodyEquippedSectionTitle;

  /// Titre (majuscules) de la carte des objets non équipés de l'onglet Sac (`V3Sac.dc.html:111`).
  ///
  /// In fr, this message translates to:
  /// **'DANS LE SAC'**
  String get characterInventoryTabBodyBagSectionTitle;

  /// Titre de l'état vide de l'onglet Sac (`SheetMessageCard`), aucun objet du tout dans l'inventaire.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire vide'**
  String get characterInventoryTabBodyEmptyTitle;

  /// Sous-titre de l'état vide de l'onglet Sac (`SheetMessageCard`).
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet dans cet inventaire pour l\'instant.'**
  String get characterInventoryTabBodyEmptyMessage;

  /// Nombre d'objets visibles d'une carte de l'onglet Sac, à droite de son titre (`SheetCardMeta`, `V3Sac.dc.html:58`) : suit le filtre et la recherche, jamais 0 (carte masquée).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 objet} other{{count} objets}}'**
  String characterInventoryTabBodySectionCount(int count);

  /// Libellé (majuscules) d'une tuile de monnaie de l'onglet Sac (`V3Sac.dc.html:31`) — `currency` = `CurrencyKind.code`. Le butin de groupe garde ses abréviations.
  ///
  /// In fr, this message translates to:
  /// **'{currency, select, pp{PIÈCES DE PLATINE} gp{PIÈCES D\'OR} ep{PIÈCES D\'ÉLECTRUM} sp{PIÈCES D\'ARGENT} other{PIÈCES DE CUIVRE}}'**
  String characterInventoryCurrencyTileLabel(String currency);

  /// `tooltip` du « + » de l'en-tête bois de l'onglet Sac : ouvre la feuille « Depuis le catalogue » / « Objet personnalisé » / « Récompense ».
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un objet ou une récompense'**
  String get characterInventoryHeaderAddTooltip;

  /// Invite du champ de recherche de l'onglet Sac, ouvert par la loupe de l'en-tête.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un objet'**
  String get characterInventorySearchHint;

  /// Lien sous « Aucun objet pour… » et `tooltip` de la croix du champ de recherche de l'onglet Sac quand il contient du texte.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get characterInventorySearchClear;

  /// `tooltip` de la croix du champ de recherche de l'onglet Sac quand il est vide.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la recherche'**
  String get characterInventorySearchClose;

  /// Message de l'onglet Sac quand la recherche ne trouve rien (catégorie filtrée comprise).
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet pour « {query} ».'**
  String characterInventorySearchNoMatch(String query);

  /// Premier segment du sous-titre d'une ligne de l'onglet Sac (« Arme · 1 kg ») — `category` = `InventoryRowKind.labelKey`, ou `armure_{catégorie}` pour une armure personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'{category, select, arme{Arme} armure{Armure} armure_legere{Armure légère} armure_intermediaire{Armure intermédiaire} armure_lourde{Armure lourde} consommable{Consommable} tresor{Trésor} outil{Outil} equipement_general{Divers} objet_magique{Objet magique} monture_vehicule{Monture/Véhicule} personnalise{Objet personnalisé} other{Équipement}}'**
  String characterInventoryRowCategory(String category);

  /// Quantité dans le sous-titre d'une ligne de l'onglet Sac (« Consommable · ×2 »).
  ///
  /// In fr, this message translates to:
  /// **'×{quantity}'**
  String characterInventoryRowQuantity(int quantity);

  /// CA d'une armure personnalisée dans le sous-titre d'une ligne de l'onglet Sac.
  ///
  /// In fr, this message translates to:
  /// **'CA {armorClass}'**
  String characterInventoryRowArmorClass(int armorClass);

  /// Bonus de CA d'un bouclier personnalisé dans le sous-titre d'une ligne de l'onglet Sac.
  ///
  /// In fr, this message translates to:
  /// **'+{bonus} CA'**
  String characterInventoryRowShieldBonus(int bonus);

  /// Dernier segment du sous-titre d'une ligne de l'onglet Sac : l'objet demande une harmonisation qui n'est pas faite.
  ///
  /// In fr, this message translates to:
  /// **'à harmoniser'**
  String get characterInventoryRowToAttune;

  /// Pastille (majuscules) d'une arme du set secondaire dans la carte « ÉQUIPÉ » de l'onglet Sac (`V3Sac.dc.html:90`).
  ///
  /// In fr, this message translates to:
  /// **'SET 2'**
  String get characterInventoryRowSecondSetBadge;

  /// Sous-titre d'une carte d'objet du butin de groupe (`CharacterInventoryItemCard`) — `category` reste `InventoryCategoryRules.labelFor`, non traduit (classe domain sans `BuildContext`, hors périmètre de ce lot, voir le registre de dette technique).
  ///
  /// In fr, this message translates to:
  /// **'{category} · x{quantity}'**
  String characterInventoryItemCardSubtitle(String category, int quantity);

  /// Poids affiché à droite d'un objet, équipé ou non (`_Trailing`) — unité métrique volontairement gardée telle quelle en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{weight} kg'**
  String characterInventoryItemCardWeightValue(String weight);

  /// Titre de la jauge "CHARGE" de l'onglet "Inventaire" (`CharacterInventoryCapacityGauge`).
  ///
  /// In fr, this message translates to:
  /// **'CHARGE'**
  String get characterInventoryCapacityGaugeTitle;

  /// Valeur "poids porté / capacité" affichée à droite du titre de la jauge "CHARGE" — unité métrique volontairement gardée telle quelle en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{weight} / {capacity} kg'**
  String characterInventoryCapacityGaugeValueLabel(
    String weight,
    String capacity,
  );

  /// Message d'alerte affiché sous la jauge "CHARGE" quand le poids porté dépasse la capacité de transport.
  ///
  /// In fr, this message translates to:
  /// **'Surchargé — poids supérieur à la capacité de transport.'**
  String get characterInventoryCapacityGaugeOverloadedWarning;

  /// Libellé d'accessibilité de la jauge "CHARGE", cas non surchargé.
  ///
  /// In fr, this message translates to:
  /// **'Charge : {weight} kilogrammes sur {capacity} kilogrammes'**
  String characterInventoryCapacityGaugeSemanticsLabel(
    String weight,
    String capacity,
  );

  /// Libellé d'accessibilité de la jauge "CHARGE", cas surchargé.
  ///
  /// In fr, this message translates to:
  /// **'Charge : {weight} kilogrammes sur {capacity} kilogrammes, surchargé'**
  String characterInventoryCapacityGaugeSemanticsLabelOverloaded(
    String weight,
    String capacity,
  );

  /// Titre de la carte « ARMES ÉQUIPÉES » de l'onglet « Personnage » (`CharacterEquippedWeaponsCard`).
  ///
  /// In fr, this message translates to:
  /// **'ARMES ÉQUIPÉES'**
  String get characterEquippedWeaponsCardTitle;

  /// Lien à côté du titre de `CharacterWornEquipmentCard` (onglet "Équip.") : ouvre l'onglet "Sac".
  ///
  /// In fr, this message translates to:
  /// **'Voir le sac ›'**
  String get characterEquippedWeaponsCardViewBagLink;

  /// Lien à côté du titre de `CharacterEquippedWeaponsCard` (onglet "Personnage", ticket Project #7 #416) : ouvre l'onglet "Équip.".
  ///
  /// In fr, this message translates to:
  /// **'Équipement ›'**
  String get characterEquippedWeaponsCardEquipmentLink;

  /// Titre de la sous-section "Set principal" de `CharacterEquippedWeaponsCard`.
  ///
  /// In fr, this message translates to:
  /// **'SET PRINCIPAL'**
  String get characterEquippedWeaponsCardPrimarySetTitle;

  /// Titre de la sous-section "Set secondaire" de `CharacterEquippedWeaponsCard`.
  ///
  /// In fr, this message translates to:
  /// **'SET SECONDAIRE'**
  String get characterEquippedWeaponsCardSecondarySetTitle;

  /// Message d'un set sans arme équipée dans `CharacterEquippedWeaponsCard`.
  ///
  /// In fr, this message translates to:
  /// **'Aucune arme dans ce set.'**
  String get characterEquippedWeaponsCardEmptySetMessage;

  /// Titre de l'état vide de `CharacterEquippedWeaponsCard` (`_EmptyWeapons`), aucune arme équipée.
  ///
  /// In fr, this message translates to:
  /// **'Aucune arme équipée'**
  String get characterEquippedWeaponsCardEmptyTitle;

  /// Sous-titre de l'état vide de `CharacterEquippedWeaponsCard` (`_EmptyWeapons`).
  ///
  /// In fr, this message translates to:
  /// **'Équipez une arme depuis l\'onglet Sac pour qu\'elle apparaisse ici.'**
  String get characterEquippedWeaponsCardEmptyDescription;

  /// Libellé d'accessibilité d'une arme équipée sans données de combat (`_WeaponRow` de `CharacterEquippedWeaponsCard`) — `name` reste `item.name`, donnée de contenu D&D.
  ///
  /// In fr, this message translates to:
  /// **'Arme équipée : {name}'**
  String characterEquippedWeaponsCardSemanticsLabel(String name);

  /// Segment "Portée" ajouté au libellé d'accessibilité d'une arme équipée à portée (arme à distance).
  ///
  /// In fr, this message translates to:
  /// **', Portée : {range}'**
  String characterEquippedWeaponsCardSemanticsRangeSuffix(String range);

  /// Portée d'une arme équipée sans portée maximale distincte — unité métrique volontairement gardée telle quelle en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{rangeNormal} m'**
  String characterEquippedWeaponsCardRangeValue(String rangeNormal);

  /// Portée d'une arme équipée avec portée maximale distincte.
  ///
  /// In fr, this message translates to:
  /// **'{rangeNormal} m (max {rangeMax} m)'**
  String characterEquippedWeaponsCardRangeValueWithMax(
    String rangeNormal,
    String rangeMax,
  );

  /// Début du sous-titre d'une arme de corps à corps équipée, suivi de « · {type de dégâts} » (ticket Project #7 #416).
  ///
  /// In fr, this message translates to:
  /// **'Corps à corps'**
  String get characterEquippedWeaponsCardMeleeSubtitle;

  /// Début du sous-titre d'une arme à distance équipée dont la portée n'est pas chiffrée, suivi de « · {type de dégâts} » (ticket Project #7 #416).
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get characterEquippedWeaponsCardRangedSubtitle;

  /// Même sous-titre, portée sans maximum distinct. Unité métrique gardée en anglais aussi.
  ///
  /// In fr, this message translates to:
  /// **'Distance {rangeNormal} m'**
  String characterEquippedWeaponsCardRangedSubtitleValue(String rangeNormal);

  /// Même sous-titre, portée normale et maximale (« Distance 24 / 96 m »).
  ///
  /// In fr, this message translates to:
  /// **'Distance {rangeNormal} / {rangeMax} m'**
  String characterEquippedWeaponsCardRangedSubtitleValueWithMax(
    String rangeNormal,
    String rangeMax,
  );

  /// Sous-titre d'une arme équipée sans données de combat (ticket Project #7 #416).
  ///
  /// In fr, this message translates to:
  /// **'Arme'**
  String get characterEquippedWeaponsCardUnknownWeaponSubtitle;

  /// Pastille du bouclier équipé : ce qu'il apporte à la CA, déjà signé (« +2 CA », ticket Project #7 #416).
  ///
  /// In fr, this message translates to:
  /// **'{bonus} CA'**
  String characterEquippedWeaponsCardShieldArmorClassBadge(String bonus);

  /// Mini-badge violet collé au nom d'un objet qui porte une infusion d'Artificier. Le nom de l'infusion est dans le détail et le libellé d'accessibilité (ticket Project #7 #416).
  ///
  /// In fr, this message translates to:
  /// **'Infusion'**
  String get characterItemInfusionBadge;

  /// Badge du set d'armes actuellement "en main" (ticket Project #7 #369).
  ///
  /// In fr, this message translates to:
  /// **'EN MAIN'**
  String get characterEquippedWeaponsCardActiveSlotBadge;

  /// Lien pour rendre actif le set d'armes inactif (ticket Project #7 #369).
  ///
  /// In fr, this message translates to:
  /// **'Prendre en main'**
  String get characterEquippedWeaponsCardTakeInHandLink;

  /// Titre de la carte "Sorts prêts" de l'onglet "Personnage" (ticket Project #7 #369).
  ///
  /// In fr, this message translates to:
  /// **'SORTS PRÊTS'**
  String get characterReadySpellsCardTitle;

  /// Lien de navigation vers l'onglet "Sorts" depuis la carte "Sorts prêts".
  ///
  /// In fr, this message translates to:
  /// **'Gérer ›'**
  String get characterReadySpellsCardManageLink;

  /// Message affiché quand le personnage lance des sorts mais n'en a actuellement aucun de prêt (carte jamais masquée dans ce cas, seulement pour un personnage non lanceur).
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort prêt à être lancé pour l\'instant.'**
  String get characterReadySpellsCardEmptyMessage;

  /// Pastille "Attaque +X" du bonus d'attaque de sorts d'une classe lanceuse.
  ///
  /// In fr, this message translates to:
  /// **'Attaque {attackBonus}'**
  String characterReadySpellsCardAttackBadge(String attackBonus);

  /// Pastille "DD Y" du DD de sauvegarde de sorts d'une classe lanceuse.
  ///
  /// In fr, this message translates to:
  /// **'DD {saveDc}'**
  String characterReadySpellsCardSaveDcBadge(int saveDc);

  /// Rond en tête de la ligne d'un sort mineur, à la place du niveau (planche V3Perso).
  ///
  /// In fr, this message translates to:
  /// **'M'**
  String get characterReadySpellsCardCantripMarker;

  /// Niveau d'un sort prêt, après son nom dans le libellé lu d'une ligne de la carte « Sorts prêts ».
  ///
  /// In fr, this message translates to:
  /// **'{level, plural, =0{sort mineur} other{niveau {level}}}'**
  String characterReadySpellsCardLevelSemanticsLabel(int level);

  /// Libellé lu du bouton doré d'un sort de la carte « Sorts prêts » (lance le sort).
  ///
  /// In fr, this message translates to:
  /// **'Lancer {name}'**
  String characterReadySpellsCardCastSemanticsLabel(String name);

  /// Libellé lu du même bouton quand le sort a encore un lancer gratuit en plus des emplacements : il ouvre le panneau « Infos », qui propose les deux.
  ///
  /// In fr, this message translates to:
  /// **'Choisir comment lancer {name}'**
  String characterReadySpellsCardChooseCastSemanticsLabel(String name);

  /// Titre du groupe des sorts du Legs fiélon (Tieffelin 2024) de la carte "Sorts prêts" (ticket Nexus #403) : affiché en majuscules, suivi de la caractéristique d'incantation raciale ; repris en casse normale dans le libellé d'accessibilité.
  ///
  /// In fr, this message translates to:
  /// **'Legs fiélon'**
  String get characterReadySpellsCardFiendishLegacyTitle;

  /// Première option de la sheet d'entrée "+ Ajouter un objet" (`_AddItemEntrySheetContent`).
  ///
  /// In fr, this message translates to:
  /// **'Depuis le catalogue'**
  String get addItemFlowCatalogEntryLabel;

  /// Seconde option de la sheet d'entrée "+ Ajouter un objet" (`_AddItemEntrySheetContent`).
  ///
  /// In fr, this message translates to:
  /// **'Objet personnalisé'**
  String get addItemFlowCustomEntryLabel;

  /// Troisième option, propre au « + » de l'onglet Sac, de la sheet d'entrée "+ Ajouter un objet" (`_AddItemEntrySheetContent`).
  ///
  /// In fr, this message translates to:
  /// **'Récompense'**
  String get addItemFlowRewardEntryLabel;

  /// Titre du menu `showAddItemEntrySheet` et de la sheet "Depuis le catalogue" en sélection simple (`_ItemCatalogPickerContent`, `multiSelect: false`).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un objet'**
  String get addItemFlowCatalogTitleSingle;

  /// Titre de la sheet "Depuis le catalogue" en sélection multiple (`_ItemCatalogPickerContent`, `multiSelect: true`).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des objets'**
  String get addItemFlowCatalogTitleMulti;

  /// Texte d'indice du champ de recherche de la sheet "Depuis le catalogue".
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un objet...'**
  String get addItemFlowSearchHint;

  /// Message d'erreur de repli affiché quand le chargement du catalogue échoue sans `CharacterFailure` exploitable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le catalogue d\'objets. Réessayez.'**
  String get addItemFlowCatalogLoadErrorMessage;

  /// Message de la sheet "Depuis le catalogue" quand le catalogue n'a jamais été chargé et que l'appareil est hors ligne (F20) : propose l'objet personnalisé, disponible hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Le catalogue d\'objets n\'est pas encore disponible : il n\'a jamais été chargé sur cet appareil et la connexion est indisponible. Vous pouvez ajouter un objet personnalisé dès maintenant, ou réessayer une fois reconnecté.'**
  String get addItemFlowCatalogOfflineMessage;

  /// Bouton de l'état « catalogue indisponible hors ligne » de la sheet "Depuis le catalogue" : ouvre la saisie d'un objet personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un objet personnalisé'**
  String get addItemFlowCatalogOfflineCustomButton;

  /// Bouton de l'état « catalogue indisponible hors ligne » de la sheet "Depuis le catalogue" : relance le chargement du catalogue.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get addItemFlowCatalogOfflineRetryButton;

  /// Libellé du bouton "Ajouter" de la sheet "Depuis le catalogue" en sélection multiple, aucun objet coché.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addItemFlowAddButtonLabel;

  /// Libellé du bouton "Ajouter" de la sheet "Depuis le catalogue" en sélection multiple, avec le compte d'objets cochés entre parenthèses — même recette que `characterDeleteConfirmationMultipleConfirmButton`.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter ({count})'**
  String addItemFlowAddButtonLabelWithCount(int count);

  /// Message affiché quand la recherche de la sheet "Depuis le catalogue" ne trouve aucun objet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet trouvé.'**
  String get addItemFlowNoResultsMessage;

  /// Sous-titre d'une ligne du catalogue avec un poids connu (`_CatalogItemRow`) — unités "po"/"kg" volontairement gardées telles quelles en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{cost} po · {weight} kg'**
  String addItemFlowCatalogItemSubtitleWithWeight(String cost, String weight);

  /// Sous-titre d'une ligne du catalogue sans poids connu (`_CatalogItemRow`).
  ///
  /// In fr, this message translates to:
  /// **'{cost} po'**
  String addItemFlowCatalogItemSubtitleNoWeight(String cost);

  /// Titre de la sheet légère de quantité ouverte au tap sur une ligne du catalogue (`_ItemQuantitySheetContent`) — `itemName` reste le nom de l'objet, donnée de contenu D&D.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter {itemName}'**
  String addItemFlowQuantitySheetTitle(String itemName);

  /// Bouton "Ajouter" de la sheet légère de quantité (`_ItemQuantitySheetContent`).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addItemFlowQuantitySheetAddButton;

  /// Titre de la sheet "Objet personnalisé" (`_CustomItemPickerContent`).
  ///
  /// In fr, this message translates to:
  /// **'Objet personnalisé'**
  String get addItemFlowCustomSheetTitle;

  /// Libellé de section "Nom de l'objet" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'objet'**
  String get addItemFlowCustomNameSectionLabel;

  /// Texte d'indice du champ "Nom de l'objet" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Ex. Amulette de famille'**
  String get addItemFlowCustomNameHint;

  /// Libellé de section "Description" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get addItemFlowCustomDescriptionSectionLabel;

  /// Texte d'indice du champ "Description" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Ex. Un médaillon gravé aux armes de votre famille.'**
  String get addItemFlowCustomDescriptionHint;

  /// Libellé de section "Type d'objet" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Type d\'objet'**
  String get addItemFlowCustomTypeSectionLabel;

  /// Option "Objet simple" du `SegmentedToggle` "Type d'objet" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Objet simple'**
  String get addItemFlowCustomTypeSimpleOption;

  /// Option "Arme" du `SegmentedToggle` "Type d'objet" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Arme'**
  String get addItemFlowCustomTypeWeaponOption;

  /// Libellé de section "Dé de dégâts" de la sheet "Objet personnalisé" (visible seulement pour le type "Arme").
  ///
  /// In fr, this message translates to:
  /// **'Dé de dégâts'**
  String get addItemFlowCustomDiceSectionLabel;

  /// Lettre "d" affichée entre le nombre de dés et le nombre de faces du dé de dégâts (notation D&D "NdM", ex. "1d8") — gardée telle quelle en anglais aussi, notation de dés internationale.
  ///
  /// In fr, this message translates to:
  /// **'d'**
  String get addItemFlowCustomDiceNotationSeparator;

  /// Libellé de section "Type de dégâts" de la sheet "Objet personnalisé" (visible seulement pour le type "Arme").
  ///
  /// In fr, this message translates to:
  /// **'Type de dégâts'**
  String get addItemFlowCustomDamageTypeSectionLabel;

  /// Texte d'indice du menu déroulant "Type de dégâts" de la sheet "Objet personnalisé", aucune valeur choisie.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner'**
  String get addItemFlowCustomDamageTypeHint;

  /// Libellé affiché pour le type de dégâts "tranchant" dans le menu déroulant de la sheet "Objet personnalisé" (valeur stockée inchangée).
  ///
  /// In fr, this message translates to:
  /// **'Tranchant'**
  String get addItemFlowDamageTypeSlashingLabel;

  /// Libellé affiché pour le type de dégâts "perforant" dans le menu déroulant de la sheet "Objet personnalisé" (valeur stockée inchangée).
  ///
  /// In fr, this message translates to:
  /// **'Perforant'**
  String get addItemFlowDamageTypePiercingLabel;

  /// Libellé affiché pour le type de dégâts "contondant" dans le menu déroulant de la sheet "Objet personnalisé" (valeur stockée inchangée).
  ///
  /// In fr, this message translates to:
  /// **'Contondant'**
  String get addItemFlowDamageTypeBludgeoningLabel;

  /// Libellé de section "Propriétés" de la sheet "Objet personnalisé" (visible seulement pour le type "Arme").
  ///
  /// In fr, this message translates to:
  /// **'Propriétés'**
  String get addItemFlowCustomPropertiesSectionLabel;

  /// Texte d'indice du champ "Propriétés" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Ex. légère, finesse'**
  String get addItemFlowCustomPropertiesHint;

  /// Légende sous le champ "Propriétés" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Séparez plusieurs propriétés par une virgule.'**
  String get addItemFlowCustomPropertiesCaption;

  /// Libellé de section "Quantité" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get addItemFlowCustomQuantitySectionLabel;

  /// Bouton secondaire "Annuler" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get addItemFlowCustomCancelButton;

  /// Bouton primaire "Ajouter" de la sheet "Objet personnalisé".
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addItemFlowCustomAddButton;

  /// Action "Infos" de la sheet d'actions d'objet (`_ItemActionSheetContent`), toujours affichée.
  ///
  /// In fr, this message translates to:
  /// **'Infos'**
  String get itemActionSheetInfoLabel;

  /// Action "Utiliser" de la sheet d'actions d'objet, affichée pour un objet consommable.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get itemActionSheetUseLabel;

  /// Action "Équiper" de la sheet d'actions d'objet (arme non équipée, ou armure/bouclier non équipé).
  ///
  /// In fr, this message translates to:
  /// **'Équiper'**
  String get itemActionSheetEquipLabel;

  /// Action "Changer de set" de la sheet d'actions d'objet, pour une arme déjà équipée.
  ///
  /// In fr, this message translates to:
  /// **'Changer de set'**
  String get itemActionSheetChangeSetLabel;

  /// Action "Déséquiper" de la sheet d'actions d'objet (arme, armure ou bouclier déjà équipé).
  ///
  /// In fr, this message translates to:
  /// **'Déséquiper'**
  String get itemActionSheetUnequipLabel;

  /// Texte de fin de ligne de l'action d'harmonisation quand le plafond `CharacterDetail.attunementCap` est atteint pour un objet pas encore harmonisé.
  ///
  /// In fr, this message translates to:
  /// **'Limite ({cap}) atteinte'**
  String itemActionSheetAttunementCapReachedLabel(int cap);

  /// Action "Retirer" de la sheet d'actions d'objet, toujours affichée.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get itemActionSheetRemoveLabel;

  /// Sous-titre de l'objet en tête de la sheet d'actions d'objet — `category` reste `InventoryCategoryRules.labelFor`, non traduit (classe domain sans `BuildContext`, hors périmètre de ce lot, voir le registre de dette technique).
  ///
  /// In fr, this message translates to:
  /// **'{category} · x{quantity}'**
  String itemActionSheetSubtitle(String category, int quantity);

  /// Titre du dialogue de confirmation "Retirer {nom} ?" — `itemName` reste le nom de l'objet, donnée de contenu D&D.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {itemName} ?'**
  String itemActionSheetRemoveConfirmationTitle(String itemName);

  /// Corps du dialogue de confirmation "Retirer {nom} ?".
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive.'**
  String get itemActionSheetRemoveConfirmationBody;

  /// Bouton secondaire "Annuler" du dialogue de confirmation "Retirer {nom} ?".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get itemActionSheetRemoveConfirmationCancelButton;

  /// Bouton destructif de confirmation du dialogue "Retirer {nom} ?".
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get itemActionSheetRemoveConfirmationConfirmButton;

  /// Libellé de la ligne "Poids unitaire" du panneau "Infos" d'un objet.
  ///
  /// In fr, this message translates to:
  /// **'Poids unitaire'**
  String get itemInfoPanelWeightLabel;

  /// Valeur de la ligne "Poids unitaire" du panneau "Infos" d'un objet — unité métrique volontairement gardée telle quelle en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{weight} kg'**
  String itemInfoPanelWeightValue(String weight);

  /// Libellé de la ligne "Prix" du panneau "Infos" d'un objet (spec du prix d'un objet modifiable) — remplace l'ancienne ligne "Coût" (`itemInfoPanelCostLabel`, retirée).
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get itemPriceLabel;

  /// Valeur de la ligne "Prix" d'un objet — devise-agnostique (`unit` = `CurrencyKind.unitLabel`, ex. "PO"), remplace l'ancienne `itemInfoPanelCostValue` qui codait "po" en dur.
  ///
  /// In fr, this message translates to:
  /// **'{amount} {unit}'**
  String itemPriceValue(String amount, String unit);

  /// Valeur de la ligne "Prix" quand aucun prix n'est connu (objet personnalisé sans prix fixé, ou objet du catalogue sans coût officiel ni surcharge — spec du prix d'un objet modifiable).
  ///
  /// In fr, this message translates to:
  /// **'Non estimé'**
  String get itemPriceNotEstimatedValue;

  /// Texte de la pastille "Modifié" (`core/widgets/modified_badge.dart`) affichée à côté du prix d'un objet du catalogue dont le prix officiel a été surchargé.
  ///
  /// In fr, this message translates to:
  /// **'Modifié'**
  String get itemPriceOverriddenBadge;

  /// Lien "Fixer un prix" affiché à droite de "Non estimé" (module personnages, vouvoiement) — ouvre l'éditeur de prix pertinent.
  ///
  /// In fr, this message translates to:
  /// **'Fixer un prix'**
  String get itemPriceSetLink;

  /// Titre de la sheet autonome de surcharge de prix d'un objet du catalogue (`item_price_override_sheet.dart`) — `itemName` reste le nom de l'objet, donnée de contenu D&D.
  ///
  /// In fr, this message translates to:
  /// **'Prix de {itemName}'**
  String itemPriceOverrideSheetTitle(String itemName);

  /// Légende rappelant le prix officiel actuel d'un objet du catalogue, dans la sheet de surcharge de prix et la section "Prix" de la sheet de quantité du butin — `officialPrice` est déjà formaté (`itemPriceValue`).
  ///
  /// In fr, this message translates to:
  /// **'Prix officiel : {officialPrice}'**
  String itemPriceOverrideOfficialCaption(String officialPrice);

  /// Lien "Retirer la surcharge" (module personnages, vouvoiement) de la sheet de surcharge de prix d'un objet du catalogue — visible seulement si une surcharge existe déjà, aucune confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la surcharge'**
  String get itemPriceOverrideRemoveLink;

  /// Snackbar affiché après le lien "Retirer la surcharge" (module personnages).
  ///
  /// In fr, this message translates to:
  /// **'Prix réinitialisé.'**
  String get itemPriceOverrideRemovedSnack;

  /// Bouton principal de la sheet de surcharge de prix d'un objet du catalogue.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get itemPriceOverrideSaveButton;

  /// Libellé "Prix" du champ de prix du formulaire d'objet personnalisé (`AdvancedSection`, spec du prix d'un objet modifiable, §2a) et de la section "Prix" de la sheet de quantité du butin — formulaire partagé, une seule clé.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get customItemPriceSectionLabel;

  /// Libellé "Devise" du sélecteur de devise du champ de prix du formulaire d'objet personnalisé (`CurrencyPickerChips`, spec du prix d'un objet modifiable, §2a).
  ///
  /// In fr, this message translates to:
  /// **'Devise'**
  String get customItemPriceCurrencySectionLabel;

  /// Libellé de la ligne facultative du panneau "Infos" qui donne le nom de l'infusion d'Artificier posée sur l'objet (ticket Project #7 #416).
  ///
  /// In fr, this message translates to:
  /// **'Infusion'**
  String get itemInfoPanelInfusionLabel;

  /// Libellé de la ligne "Set" du panneau "Infos" d'une arme équipée dont le set est connu — la valeur affichée reste `WeaponSlot.label`, non traduite (classe domain sans `BuildContext`, hors périmètre de ce lot, voir le registre de dette technique).
  ///
  /// In fr, this message translates to:
  /// **'Set'**
  String get itemInfoPanelSetLabel;

  /// Libellé de la ligne "Attaque" du panneau "Infos" d'une arme.
  ///
  /// In fr, this message translates to:
  /// **'Attaque'**
  String get itemInfoPanelAttackLabel;

  /// Libellé de la ligne "Dégâts" du panneau "Infos" d'une arme.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts'**
  String get itemInfoPanelDamageLabel;

  /// Libellé de la ligne "Propriétés" du panneau "Infos" d'une arme.
  ///
  /// In fr, this message translates to:
  /// **'Propriétés'**
  String get itemInfoPanelPropertiesLabel;

  /// Libellé de la ligne "Portée" du panneau "Infos" d'une arme à distance.
  ///
  /// In fr, this message translates to:
  /// **'Portée'**
  String get itemInfoPanelRangeLabel;

  /// Valeur de la ligne "Portée" sans portée maximale distincte — unité métrique volontairement gardée telle quelle en anglais aussi, même rationale que `characterStatPillsSpeedValue`.
  ///
  /// In fr, this message translates to:
  /// **'{rangeNormal} m'**
  String itemInfoPanelRangeValue(String rangeNormal);

  /// Valeur de la ligne "Portée" avec portée maximale distincte.
  ///
  /// In fr, this message translates to:
  /// **'{rangeNormal} m (max {rangeMax} m)'**
  String itemInfoPanelRangeValueWithMax(String rangeNormal, String rangeMax);

  /// Libellé de la ligne "CA de base" du panneau "Infos" d'une armure/bouclier.
  ///
  /// In fr, this message translates to:
  /// **'CA de base'**
  String get itemInfoPanelArmorClassLabel;

  /// Libellé de la ligne "Bonus Dex" du panneau "Infos" d'une armure/bouclier — la valeur affichée reste `InventoryArmorDexBonusFormatter.format`, non traduite (classe domain sans `BuildContext`, hors périmètre de ce lot, voir le registre de dette technique).
  ///
  /// In fr, this message translates to:
  /// **'Bonus Dex'**
  String get itemInfoPanelDexBonusLabel;

  /// Libellé de la ligne "Force requise" du panneau "Infos" d'une armure, affichée seulement si renseignée.
  ///
  /// In fr, this message translates to:
  /// **'Force requise'**
  String get itemInfoPanelStrengthRequirementLabel;

  /// Libellé de la ligne "Désavantage discrétion" du panneau "Infos" d'une armure/bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Désavantage discrétion'**
  String get itemInfoPanelStealthDisadvantageLabel;

  /// Valeur "Oui" de la ligne "Désavantage discrétion" du panneau "Infos" d'une armure/bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get itemInfoPanelYesLabel;

  /// Valeur "Non" de la ligne "Désavantage discrétion" du panneau "Infos" d'une armure/bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get itemInfoPanelNoLabel;

  /// Libellé de la ligne "Rareté" du panneau "Infos" d'un objet, affichée seulement si renseignée.
  ///
  /// In fr, this message translates to:
  /// **'Rareté'**
  String get itemInfoPanelRarityLabel;

  /// Titre de la section "Description" du panneau "Infos" d'un objet.
  ///
  /// In fr, this message translates to:
  /// **'DESCRIPTION'**
  String get itemInfoPanelDescriptionSectionLabel;

  /// Texte de repli de la section "Description" du panneau "Infos", objet sans description renseignée.
  ///
  /// In fr, this message translates to:
  /// **'Aucune description disponible.'**
  String get itemInfoPanelDescriptionUnavailable;

  /// Bouton de pied "Utiliser" du panneau "Infos", objet consommable.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser'**
  String get itemInfoPanelUseButton;

  /// Bouton de pied "Équiper" du panneau "Infos" (armure/bouclier non équipé).
  ///
  /// In fr, this message translates to:
  /// **'Équiper'**
  String get itemInfoPanelEquipButton;

  /// Bouton de pied "Déséquiper" du panneau "Infos" (armure/bouclier équipé).
  ///
  /// In fr, this message translates to:
  /// **'Déséquiper'**
  String get itemInfoPanelUnequipButton;

  /// Titre de la sheet d'ajustement de monnaie — `currencyLabel` reste `CurrencyKind.fullLabel`, non traduit (classe domain sans `BuildContext`, hors périmètre de ce lot, voir le registre de dette technique).
  ///
  /// In fr, this message translates to:
  /// **'Ajuster les {currencyLabel}'**
  String currencyAdjustmentSheetTitle(String currencyLabel);

  /// Option "Ajouter" du `SegmentedToggle` de la sheet d'ajustement de monnaie.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get currencyAdjustmentSheetAddOption;

  /// Option "Retirer" du `SegmentedToggle` de la sheet d'ajustement de monnaie.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get currencyAdjustmentSheetRemoveOption;

  /// Bouton secondaire "Annuler" de la sheet d'ajustement de monnaie.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get currencyAdjustmentSheetCancelButton;

  /// Bouton primaire "Appliquer" de la sheet d'ajustement de monnaie.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get currencyAdjustmentSheetApplyButton;

  /// Bouton secondaire de la sheet d'ajustement de monnaie qui ouvre la conversion entre pièces.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get currencyAdjustmentSheetConvertButton;

  /// Libellé d'accessibilité du bouton moins du champ de montant (PV, monnaies).
  ///
  /// In fr, this message translates to:
  /// **'Diminuer'**
  String get numericAmountDecreaseLabel;

  /// Libellé d'accessibilité du bouton plus du champ de montant (PV, monnaies).
  ///
  /// In fr, this message translates to:
  /// **'Augmenter'**
  String get numericAmountIncreaseLabel;

  /// Libellé d'accessibilité du champ de montant de la feuille d'ajustement des PV.
  ///
  /// In fr, this message translates to:
  /// **'Montant de PV'**
  String get hpAdjustmentSheetAmountFieldLabel;

  /// Libellé d'accessibilité du champ de montant de la feuille d'ajustement de monnaie.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get currencyAdjustmentSheetAmountFieldLabel;

  /// Aide sous le champ de montant : borne maximale saisissable.
  ///
  /// In fr, this message translates to:
  /// **'Max {max}'**
  String numericAmountMaxHint(int max);

  /// Aide sous le champ de montant en mode Retirer : solde de la monnaie, borne du retrait.
  ///
  /// In fr, this message translates to:
  /// **'Solde : {balance}'**
  String currencyAdjustmentSheetBalanceHint(int balance);

  /// Titre de la sheet de conversion de pièces.
  ///
  /// In fr, this message translates to:
  /// **'Changer des pièces'**
  String get currencyConversionSheetTitle;

  /// Intitulé du choix de la pièce source.
  ///
  /// In fr, this message translates to:
  /// **'Pièce à changer'**
  String get currencyConversionSheetFromLabel;

  /// Intitulé du choix de la pièce cible.
  ///
  /// In fr, this message translates to:
  /// **'Contre'**
  String get currencyConversionSheetToLabel;

  /// Intitulé du champ de montant de la conversion.
  ///
  /// In fr, this message translates to:
  /// **'Montant à changer'**
  String get currencyConversionSheetAmountLabel;

  /// Aperçu du résultat de la conversion avant validation.
  ///
  /// In fr, this message translates to:
  /// **'{spent} {fromUnit} contre {obtained} {toUnit}'**
  String currencyConversionSheetPreview(
    int spent,
    String fromUnit,
    int obtained,
    String toUnit,
  );

  /// Précise la part du montant qui n'est pas convertie (jamais perdue).
  ///
  /// In fr, this message translates to:
  /// **'{unconverted} {fromUnit} non converties restent dans votre bourse.'**
  String currencyConversionSheetRemainder(int unconverted, String fromUnit);

  /// Erreur : le montant est trop faible pour une seule pièce cible.
  ///
  /// In fr, this message translates to:
  /// **'Ce montant ne suffit pas pour obtenir une pièce entière.'**
  String get currencyConversionSheetTooSmall;

  /// Message quand tous les soldes sont à zéro.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pièce à changer.'**
  String get currencyConversionSheetNothingToConvert;

  /// Bouton secondaire d'annulation de la sheet de conversion.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get currencyConversionSheetCancelButton;

  /// Bouton primaire de validation de la conversion.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get currencyConversionSheetApplyButton;

  /// `Semantics.label` de `SpellSlotDots` pour un emplacement de pacte (`slot.isPact`).
  ///
  /// In fr, this message translates to:
  /// **'Emplacements de pacte : {remaining} restants sur {total} (niveau {level})'**
  String characterSpellsSectionPactSlotsSemanticLabel(
    int remaining,
    int total,
    int level,
  );

  /// `Semantics.label` de `SpellSlotDots` pour un emplacement classique.
  ///
  /// In fr, this message translates to:
  /// **'Emplacements de sorts : {remaining} restants sur {total}'**
  String characterSpellsSectionSlotsSemanticLabel(int remaining, int total);

  /// `Semantics.label` d'un niveau de la carte des emplacements.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level} : {remaining} sur {total} emplacements disponibles'**
  String characterSpellsSectionSlotLevelSemanticLabel(
    int level,
    int remaining,
    int total,
  );

  /// Badge d'un sort inné dont la race n'est pas connue (import, ancien cache) ; sinon le badge porte le nom de la race.
  ///
  /// In fr, this message translates to:
  /// **'Inné'**
  String get characterSpellsSectionInnateBadgeLabel;

  /// Pastille affichée à la place du point quand l'usage inné est épuisé (`InnateSpellUsageMark`).
  ///
  /// In fr, this message translates to:
  /// **'Épuisé'**
  String get characterSpellsSectionInnateExhaustedLabel;

  /// `Semantics.label` de `InnateSpellUsageMark` quand il reste au moins un usage.
  ///
  /// In fr, this message translates to:
  /// **'Sort inné, sans emplacement, {remaining, plural, =1{1 utilisation restante} other{{remaining} utilisations restantes}} sur {max}, repos long'**
  String characterSpellsSectionInnateAvailableSemanticLabel(
    int remaining,
    int max,
  );

  /// `Semantics.label` de `InnateSpellUsageMark` une fois l'usage épuisé.
  ///
  /// In fr, this message translates to:
  /// **'Sort inné, épuisé, disponible après un repos long'**
  String get characterSpellsSectionInnateExhaustedSemanticLabel;

  /// `hintText` du champ de recherche de l'onglet "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un sort'**
  String get characterSpellsTabBodySearchHint;

  /// Tooltip du bouton d'effacement du champ de recherche de l'onglet "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get characterSpellsTabBodySearchClearTooltip;

  /// Tooltip de la croix du champ de recherche de l'onglet "Sorts" quand il est vide : ferme le champ et retire les filtres.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la recherche'**
  String get characterSpellsTabBodySearchCloseTooltip;

  /// Libellé "kind" des messages sans résultat pour le filtre `SpellPreparationFilter.all`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort'**
  String get characterSpellsTabBodyNoMatchAllLabel;

  /// Libellé "kind" des messages sans résultat pour le filtre `SpellPreparationFilter.prepared`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort préparé'**
  String get characterSpellsTabBodyNoMatchPreparedLabel;

  /// Libellé "kind" des messages sans résultat pour le filtre `SpellPreparationFilter.unprepared`.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort non préparé'**
  String get characterSpellsTabBodyNoMatchUnpreparedLabel;

  /// Message quand le filtre de préparation ne laisse aucun sort (`kind` déjà localisé, ex. `characterSpellsTabBodyNoMatchPreparedLabel`).
  ///
  /// In fr, this message translates to:
  /// **'{kind}.'**
  String characterSpellsTabBodyNoMatchMessageEmpty(String kind);

  /// Message quand la recherche en cours ne donne aucun résultat.
  ///
  /// In fr, this message translates to:
  /// **'{kind} pour « {query} ».'**
  String characterSpellsTabBodyNoMatchMessageQuery(String kind, String query);

  /// Titre de la carte d'un lanceur sans aucun sort sur sa fiche.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort'**
  String get characterSpellsTabBodyEmptyStateTitle;

  /// Texte de la carte d'un lanceur sans aucun sort sur sa fiche.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort sur cette fiche pour l\'instant. Pour les classes qui lancent des sorts, ils se choisissent depuis l\'assistant de création ou à la montée de niveau.'**
  String get characterSpellsTabBodyEmptyStateBody;

  /// Message de l'onglet "Sorts" d'un personnage qui ne lance pas de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Ce personnage ne lance pas de sorts.'**
  String get characterSpellsTabBodyNonCasterMessage;

  /// Titre de la carte des emplacements de sorts, en tête de sa première rangée.
  ///
  /// In fr, this message translates to:
  /// **'EMPLACEMENTS'**
  String get characterSpellsTabBodySlotsCardTitle;

  /// Libellé d'une ligne de pastilles de la carte des emplacements de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level}'**
  String characterSpellsTabBodySlotsLevelLabel(int level);

  /// Libellé de la tuile « bonus d'attaque des sorts » de l'onglet "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'ATTAQUE'**
  String get characterSpellsStatAttackLabel;

  /// Libellé lecteur d'écran de la tuile ATTAQUE (`value` : bonus signé).
  ///
  /// In fr, this message translates to:
  /// **'Attaque : {value}'**
  String characterSpellsStatAttackSemantics(String value);

  /// Libellé de la tuile « DD de sauvegarde des sorts » de l'onglet "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'DD DE SAUVEGARDE'**
  String get characterSpellsStatSaveDcLabel;

  /// Libellé lecteur d'écran de la tuile DD DE SAUVEGARDE.
  ///
  /// In fr, this message translates to:
  /// **'DD de sauvegarde : {value}'**
  String characterSpellsStatSaveDcSemantics(int value);

  /// Libellé de la tuile « caractéristique d'incantation » de l'onglet "Sorts".
  ///
  /// In fr, this message translates to:
  /// **'CARACTÉRISTIQUE'**
  String get characterSpellsStatAbilityLabel;

  /// Libellé lecteur d'écran de la tuile CARACTÉRISTIQUE (`ability` : nom complet, ex. « Intelligence »).
  ///
  /// In fr, this message translates to:
  /// **'Caractéristique : {ability}'**
  String characterSpellsStatAbilitySemantics(String ability);

  /// Niveau d'emplacements dans la carte EMPLACEMENTS, devant ses points.
  ///
  /// In fr, this message translates to:
  /// **'Niv. {level}'**
  String characterSpellsSlotLevelShortLabel(int level);

  /// Emplacements de pacte (Occultiste) dans la carte EMPLACEMENTS, devant leurs points.
  ///
  /// In fr, this message translates to:
  /// **'Pacte niv. {level}'**
  String characterSpellsSlotPactShortLabel(int level);

  /// À droite du titre du groupe « Sorts mineurs ».
  ///
  /// In fr, this message translates to:
  /// **'toujours prêts'**
  String get characterSpellsCantripsMeta;

  /// À droite du titre d'un groupe « Niveau N » : nombre total d'emplacements classiques de ce niveau, dépensés compris.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 emplacement} other{{count} emplacements}}'**
  String characterSpellsSlotTotalMeta(int count);

  /// Libellé lecteur d'écran du rond à cadenas d'un sort (sort mineur, accordé par une sous-classe, inné, ou d'une classe à sorts connus).
  ///
  /// In fr, this message translates to:
  /// **'Toujours prêt'**
  String get characterSpellsMarkerAlwaysReady;

  /// Libellé lecteur d'écran du rond doré d'un sort préparé.
  ///
  /// In fr, this message translates to:
  /// **'Préparé'**
  String get characterSpellsMarkerPrepared;

  /// Libellé lecteur d'écran du rond pointillé d'un sort à préparer.
  ///
  /// In fr, this message translates to:
  /// **'Non préparé'**
  String get characterSpellsMarkerUnprepared;

  /// Bouton du rond pointillé d'un sort : le prépare.
  ///
  /// In fr, this message translates to:
  /// **'Préparer {spellName}'**
  String characterSpellsPrepareAction(String spellName);

  /// Bouton du rond doré d'un sort : ne le prépare plus.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus préparer {spellName}'**
  String characterSpellsUnprepareAction(String spellName);

  /// Mention d'un sort rituel dans le sous-titre de sa ligne (« Divination · action · rituel »).
  ///
  /// In fr, this message translates to:
  /// **'rituel'**
  String get characterSpellsRitualSubtitle;

  /// Titre de la sheet de choix d'emplacement (`_SpellSlotChoiceSheetContent`), `castSpellFlow`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer {spellName}'**
  String spellActionSheetTitle(String spellName);

  /// Sous-titre de la sheet de choix d'emplacement.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le niveau d\'emplacement à utiliser.'**
  String get spellActionSheetSubtitle;

  /// Bouton secondaire "Annuler" de la sheet de choix d'emplacement.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get spellActionSheetCancelButton;

  /// Bouton primaire "Lancer" de la sheet de choix d'emplacement.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get spellActionSheetCastButton;

  /// Libellé `leading` de `_SpellSlotOptionRow` pour un emplacement épuisé.
  ///
  /// In fr, this message translates to:
  /// **'Épuisé'**
  String get spellActionSheetSlotExhaustedLabel;

  /// Libellé `leading` de `_SpellSlotOptionRow` quand `slot.total <= 0` (repli sans pastilles).
  ///
  /// In fr, this message translates to:
  /// **'{remaining}/{total} restants'**
  String spellActionSheetSlotRemainingLabel(int remaining, int total);

  /// Titre de `_SpellSlotOptionRow` pour un emplacement de pacte.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level} (pacte)'**
  String spellActionSheetPactSlotLevelLabel(int level);

  /// Titre de `_SpellSlotOptionRow` pour un emplacement classique.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level}'**
  String spellActionSheetSlotLevelLabel(int level);

  /// Libellé de la ligne "Sauvegarde" du panneau "Infos" (ticket Project #7 #376) — jet de sauvegarde que la cible du sort doit réussir, DD calculé par la classe de lancement du personnage (même calcul que la carte "Sorts prêts" de l'onglet "Personnage", ticket #369).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde'**
  String get spellInfoPanelSaveLabel;

  /// Valeur de la ligne "Sauvegarde" du panneau "Infos" — ability est déjà un libellé français de caractéristique ("Sagesse", "Intelligence", "Charisme"), dc le DD de sauvegarde. Utilisé seulement quand une SEULE classe lanceuse du personnage correspond à ce sort (cas le plus fréquent) ; sinon voir spellInfoPanelSaveValueWithClass.
  ///
  /// In fr, this message translates to:
  /// **'{ability} · DD {dc}'**
  String spellInfoPanelSaveValue(String ability, int dc);

  /// Variante de spellInfoPanelSaveValue quand un sort est partagé entre PLUSIEURS classes lanceuses du personnage (RAW : pas de DD canonique unique, voir SpellcastingStatsCalculator.statsForSpell) — une ligne par classe, className précise laquelle pour lever l'ambiguïté.
  ///
  /// In fr, this message translates to:
  /// **'{ability} · DD {dc} ({className})'**
  String spellInfoPanelSaveValueWithClass(
    String ability,
    int dc,
    String className,
  );

  /// Libellé de la ligne "Utilisations" du panneau "Infos" (sort inné à charge).
  ///
  /// In fr, this message translates to:
  /// **'Utilisations'**
  String get spellInfoPanelUsagesLabel;

  /// Libellé de la ligne "Temps d'incantation" du panneau "Infos".
  ///
  /// In fr, this message translates to:
  /// **'Temps d\'incantation'**
  String get spellInfoPanelCastingTimeLabel;

  /// Libellé de la ligne "Portée" du panneau "Infos".
  ///
  /// In fr, this message translates to:
  /// **'Portée'**
  String get spellInfoPanelRangeLabel;

  /// Libellé de la ligne "Durée" du panneau "Infos".
  ///
  /// In fr, this message translates to:
  /// **'Durée'**
  String get spellInfoPanelDurationLabel;

  /// Libellé de la ligne "Concentration" du panneau "Infos".
  ///
  /// In fr, this message translates to:
  /// **'Concentration'**
  String get spellInfoPanelConcentrationLabel;

  /// Valeur de la ligne "Concentration" quand `spell.concentration` est vrai.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get spellInfoPanelConcentrationYes;

  /// Valeur de la ligne "Concentration" quand `spell.concentration` est faux.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get spellInfoPanelConcentrationNo;

  /// Note affichée pour un sort accordé par une sous-classe — `sourceLabel` reste `SpellGrantSource.label.toLowerCase()` (domain, non traduit, voir le registre de dette technique).
  ///
  /// In fr, this message translates to:
  /// **'Toujours préparé — sort de {sourceLabel} (ne compte pas dans la limite de sorts préparés)'**
  String spellInfoPanelGrantSourceNote(String sourceLabel);

  /// Note affichée pour un sort inné à charge limitée.
  ///
  /// In fr, this message translates to:
  /// **'Sort inné — se lance sans emplacement, {usesPerLongRest} fois par repos long'**
  String spellInfoPanelInnateNote(int usesPerLongRest);

  /// Titre de section "DESCRIPTION" du panneau "Infos" (texte de description lui-même non traduit, contenu D&D).
  ///
  /// In fr, this message translates to:
  /// **'DESCRIPTION'**
  String get spellInfoPanelDescriptionTitle;

  /// Bouton primaire "Lancer" en pied du panneau "Infos" (route ordinaire).
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get spellInfoPanelCastButton;

  /// Second bouton "Lancer (sort inné)" d'un sort à double route (D43).
  ///
  /// In fr, this message translates to:
  /// **'Lancer (sort inné)'**
  String get spellInfoPanelCastInnateButton;

  /// Lien `_TogglePreparedLink` quand le sort est déjà préparé.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus préparer'**
  String get spellInfoPanelUnprepareLink;

  /// Lien `_TogglePreparedLink` quand le sort n'est pas encore préparé.
  ///
  /// In fr, this message translates to:
  /// **'Préparer ce sort'**
  String get spellInfoPanelPrepareLink;

  /// Libellé de la ligne "Composantes" du panneau "Infos" (`_SpellComponentsInfoRow`).
  ///
  /// In fr, this message translates to:
  /// **'Composantes'**
  String get spellInfoPanelComponentsLabel;

  /// Titre de la note ouverte par le ⓘ de `SpellPreparationCard` (`showSpellPreparationInfoSheet`).
  ///
  /// In fr, this message translates to:
  /// **'Préparation des sorts'**
  String get spellPreparationCardTitle;

  /// Tooltip de l'icône ⓘ de `SpellPreparationCard`.
  ///
  /// In fr, this message translates to:
  /// **'Comment fonctionne la préparation des sorts ?'**
  String get spellPreparationCardInfoTooltip;

  /// Base du `Semantics.label` du décompte d'une classe donnée, quand le personnage a plusieurs classes qui préparent (`PreparedSpellsCounter`).
  ///
  /// In fr, this message translates to:
  /// **'SORTS PRÉPARÉS — {className}'**
  String spellPreparationCardClassLabel(String className);

  /// Titre de `PreparedSpellsCounter`, et base du `Semantics.label` de son décompte quand une seule classe prépare.
  ///
  /// In fr, this message translates to:
  /// **'SORTS PRÉPARÉS'**
  String get spellPreparationCardDefaultLabel;

  /// Phrase d'état de `PreparedSpellsCounter` quand `count > limit`, à la suite du décompte (« 7 / 6 · limite dépassée de 1 »).
  ///
  /// In fr, this message translates to:
  /// **'limite dépassée de {overBy}'**
  String spellPreparationCardOverLimitStatus(int overBy);

  /// Phrase d'état de `PreparedSpellsCounter` quand `count == limit`, à la suite du décompte.
  ///
  /// In fr, this message translates to:
  /// **'limite atteinte'**
  String get spellPreparationCardLimitReachedStatus;

  /// Phrase d'état de `PreparedSpellsCounter` quand `count < limit`, à la suite du décompte (« 4 / 6 · encore 2 à choisir »).
  ///
  /// In fr, this message translates to:
  /// **'encore {remaining} à choisir'**
  String spellPreparationCardRemainingToPrepareStatus(int remaining);

  /// Base du `Semantics.label` de `PreparedSpellsCounter` — complété par `spellPreparationCardCounterOverLimitSuffix` si la limite est dépassée.
  ///
  /// In fr, this message translates to:
  /// **'{label} : {count} sur {limit}'**
  String spellPreparationCardCounterSemanticLabel(
    String label,
    int count,
    int limit,
  );

  /// Suffixe du `Semantics.label` de `PreparedSpellsCounter` quand la limite est dépassée.
  ///
  /// In fr, this message translates to:
  /// **', limite dépassée'**
  String get spellPreparationCardCounterOverLimitSuffix;

  /// Titre de la première entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Préparer pour lancer'**
  String get spellPreparationCardInfoEntryPrepareTitle;

  /// Corps de la première entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Seuls les sorts préparés peuvent être lancés. Dans la liste, un rond doré marque un sort préparé, un rond pointillé un sort qui ne l\'est pas. Touchez ce rond pour préparer le sort ou annuler sa préparation.'**
  String get spellPreparationCardInfoEntryPrepareBody;

  /// Titre de la deuxième entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Combien de sorts ?'**
  String get spellPreparationCardInfoEntryHowManyTitle;

  /// Corps de la deuxième entrée de `showSpellPreparationInfoSheet` — `limitsSentence` reste `spellPreparationCardSingleLimitSentence`/`spellPreparationCardMultipleLimitsSentence` (ou chaîne vide si `classLimits` est vide).
  ///
  /// In fr, this message translates to:
  /// **'Clerc, Druide et Magicien : modificateur de caractéristique d\'incantation + niveau de classe. Paladin et Artificier (demi-lanceurs) : modificateur + moitié du niveau. Minimum 1. Multiclassé avec plusieurs classes qui préparent : chaque classe a sa propre limite, jamais un total commun.{limitsSentence} Une fois la limite atteinte, impossible de préparer un nouveau sort de cette classe sans en dé-préparer un autre d\'abord.'**
  String spellPreparationCardInfoEntryHowManyBody(String limitsSentence);

  /// `limitsSentence` quand `classLimits` compte exactement un élément.
  ///
  /// In fr, this message translates to:
  /// **' Votre limite actuelle : {limit}.'**
  String spellPreparationCardSingleLimitSentence(int limit);

  /// `limitsSentence` quand `classLimits` compte plusieurs éléments — `limitsList` reste une concaténation "{className} {limit}" (noms de classe déjà traduits), non recomposée via `.arb`.
  ///
  /// In fr, this message translates to:
  /// **' Vos limites actuelles : {limitsList}.'**
  String spellPreparationCardMultipleLimitsSentence(String limitsList);

  /// Titre de la troisième entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Sans préparation'**
  String get spellPreparationCardInfoEntryNoPreparationTitle;

  /// Corps de la troisième entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Les sorts mineurs, les sorts innés et les sorts de domaine ou de serment n\'ont jamais à être préparés et ne comptent pas dans la limite. Un sort inné de niveau 1 ou plus se lance sans emplacement, une fois par repos long.'**
  String get spellPreparationCardInfoEntryNoPreparationBody;

  /// Titre de la quatrième entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer ne dé-prépare pas'**
  String get spellPreparationCardInfoEntryCastDoesNotUnprepareTitle;

  /// Corps de la quatrième entrée de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer un sort consomme un emplacement, mais le sort reste préparé : vous pouvez le relancer tant qu\'il vous reste des emplacements.'**
  String get spellPreparationCardInfoEntryCastDoesNotUnprepareBody;

  /// Titre de la cinquième entrée (dernière) de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Changer sa liste'**
  String get spellPreparationCardInfoEntryChangeListTitle;

  /// Corps de la cinquième entrée (dernière) de `showSpellPreparationInfoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'La liste de sorts préparés se change après un repos long : le repos long vous propose de garder votre liste ou de la modifier.'**
  String get spellPreparationCardInfoEntryChangeListBody;

  /// Titre de `showPrepareSpellsSheet`, affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Préparer mes sorts'**
  String get prepareSpellsSheetTitle;

  /// `hintText` du champ de recherche de `showPrepareSpellsSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un sort'**
  String get prepareSpellsSheetSearchHint;

  /// Tooltip du bouton d'effacement du champ de recherche de `showPrepareSpellsSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get prepareSpellsSheetSearchClearTooltip;

  /// Message de `_NoMatchState` de `showPrepareSpellsSheet` quand la recherche est vide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort disponible.'**
  String get prepareSpellsSheetNoMatchEmptyMessage;

  /// Message de `_NoMatchState` de `showPrepareSpellsSheet` quand la recherche en cours ne donne aucun résultat.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort pour « {query} ».'**
  String prepareSpellsSheetNoMatchQueryMessage(String query);

  /// Tooltip du bouton ⓘ de `_SpellCheckRow`.
  ///
  /// In fr, this message translates to:
  /// **'Description de {spellName}'**
  String prepareSpellsSheetInfoTooltip(String spellName);

  /// Titre de `showCastInnateSpellConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer {spellName} ?'**
  String castInnateSpellConfirmationDialogTitle(String spellName);

  /// Message de `showCastInnateSpellConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Cette action consomme un usage de ce sort inné, récupéré seulement au prochain repos long.'**
  String get castInnateSpellConfirmationDialogMessage;

  /// Bouton secondaire "Annuler" de `showCastInnateSpellConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get castInnateSpellConfirmationDialogCancelButton;

  /// Bouton primaire "Lancer" de `showCastInnateSpellConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get castInnateSpellConfirmationDialogCastButton;

  /// SnackBar de succès de `_castSpell` pour un sort de niveau 0 (rien à persister).
  ///
  /// In fr, this message translates to:
  /// **'{spellName} lancé.'**
  String characterDetailCastSpellSuccessMessage(String spellName);

  /// SnackBar d'échec générique de `_castSpell`/`_castPactSpell`/`_castInnateSpell`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lancer ce sort. Réessayez.'**
  String get characterDetailCastSpellErrorMessage;

  /// SnackBar de `_castSpell` quand le dernier emplacement de ce niveau a été dépensé depuis l'ouverture de la fenêtre : rien n'est écrit.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'emplacement de niveau {level} disponible.'**
  String characterDetailNoSlotLeftMessage(int level);

  /// SnackBar de "Utiliser" (aptitude de classe, don, trait racial) quand la dernière utilisation a été dépensée, ou l'aptitude perdue, depuis l'ouverture de la fenêtre : rien n'est écrit.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'utilisation disponible : {name}.'**
  String characterDetailNoUsesLeftMessage(String name);

  /// Même cas que `characterDetailNoSlotLeftMessage`, pour la magie de pacte (`_castPactSpell`).
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'emplacement de pacte disponible.'**
  String get characterDetailNoPactSlotLeftMessage;

  /// SnackBar de succès de `_castInnateSpell`.
  ///
  /// In fr, this message translates to:
  /// **'{spellName} lancé (sort inné).'**
  String characterDetailCastInnateSpellSuccessMessage(String spellName);

  /// SnackBar d'échec de `_reassertInnateUsesState`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de synchroniser les sorts innés. Réessayez.'**
  String get characterDetailInnateSpellSyncErrorMessage;

  /// Titre de `_EmptyStoryState` (les 9 champs de texte libre sont tous vides).
  ///
  /// In fr, this message translates to:
  /// **'AUCUNE HISTOIRE RENSEIGNÉE'**
  String get characterStoryTabBodyEmptyStateTitle;

  /// Sous-titre de `_EmptyStoryState`, absent en lecture seule (`actionsDisabled`).
  ///
  /// In fr, this message translates to:
  /// **'Apparence, traits, idéaux... raconte l\'histoire de ton personnage quand tu veux.'**
  String get characterStoryTabBodyEmptyStateSubtitle;

  /// `PrimaryButton` de `_EmptyStoryState` (met son libellé en majuscules à l'affichage), absent en lecture seule.
  ///
  /// In fr, this message translates to:
  /// **'Renseigner mon histoire'**
  String get characterStoryTabBodyEmptyStateButtonLabel;

  /// Titre de la sheet "Modifier l'histoire", affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'histoire'**
  String get characterStoryEditSheetTitle;

  /// `SecondaryButton` "Annuler" (met son libellé en majuscules à l'affichage).
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterStoryEditSheetCancelButton;

  /// `PrimaryButton` "Enregistrer" (met son libellé en majuscules à l'affichage).
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get characterStoryEditSheetSaveButton;

  /// Libellé du 1er des 9 champs (`appearanceText`).
  ///
  /// In fr, this message translates to:
  /// **'Apparence physique'**
  String get characterStoryEditSheetAppearanceLabel;

  /// Placeholder du 1er des 9 champs (`appearanceText`).
  ///
  /// In fr, this message translates to:
  /// **'Décris l\'apparence physique de ton personnage…'**
  String get characterStoryEditSheetAppearanceHint;

  /// Libellé du 2e des 9 champs (`traitsText`).
  ///
  /// In fr, this message translates to:
  /// **'Traits de personnalité'**
  String get characterStoryEditSheetTraitsLabel;

  /// Placeholder du 2e des 9 champs (`traitsText`).
  ///
  /// In fr, this message translates to:
  /// **'Décris les traits de personnalité de ton personnage…'**
  String get characterStoryEditSheetTraitsHint;

  /// Libellé du 3e des 9 champs (`idealsText`).
  ///
  /// In fr, this message translates to:
  /// **'Idéaux'**
  String get characterStoryEditSheetIdealsLabel;

  /// Placeholder du 3e des 9 champs (`idealsText`).
  ///
  /// In fr, this message translates to:
  /// **'Quels idéaux guident ton personnage ?'**
  String get characterStoryEditSheetIdealsHint;

  /// Libellé du 4e des 9 champs (`bondsText`).
  ///
  /// In fr, this message translates to:
  /// **'Liens'**
  String get characterStoryEditSheetBondsLabel;

  /// Placeholder du 4e des 9 champs (`bondsText`).
  ///
  /// In fr, this message translates to:
  /// **'Quels liens unissent ton personnage à d\'autres ?'**
  String get characterStoryEditSheetBondsHint;

  /// Libellé du 5e des 9 champs (`flawsText`).
  ///
  /// In fr, this message translates to:
  /// **'Défauts'**
  String get characterStoryEditSheetFlawsLabel;

  /// Placeholder du 5e des 9 champs (`flawsText`).
  ///
  /// In fr, this message translates to:
  /// **'Quels défauts ou faiblesses a ton personnage ?'**
  String get characterStoryEditSheetFlawsHint;

  /// Libellé du 6e des 9 champs (`backstoryText`).
  ///
  /// In fr, this message translates to:
  /// **'Histoire personnelle'**
  String get characterStoryEditSheetBackstoryLabel;

  /// Placeholder du 6e des 9 champs (`backstoryText`).
  ///
  /// In fr, this message translates to:
  /// **'Raconte l\'histoire personnelle de ton personnage…'**
  String get characterStoryEditSheetBackstoryHint;

  /// Libellé du 7e des 9 champs (`alliesText`).
  ///
  /// In fr, this message translates to:
  /// **'Alliés'**
  String get characterStoryEditSheetAlliesLabel;

  /// Placeholder du 7e des 9 champs (`alliesText`).
  ///
  /// In fr, this message translates to:
  /// **'Quels alliés ou organisations soutiennent ton personnage ?'**
  String get characterStoryEditSheetAlliesHint;

  /// Libellé du 8e des 9 champs (`featuresText`).
  ///
  /// In fr, this message translates to:
  /// **'Particularités'**
  String get characterStoryEditSheetFeaturesLabel;

  /// Placeholder du 8e des 9 champs (`featuresText`).
  ///
  /// In fr, this message translates to:
  /// **'Décris les particularités de ton personnage…'**
  String get characterStoryEditSheetFeaturesHint;

  /// Libellé du 9e des 9 champs (`treasureText`).
  ///
  /// In fr, this message translates to:
  /// **'Trésor'**
  String get characterStoryEditSheetTreasureLabel;

  /// Placeholder du 9e des 9 champs (`treasureText`).
  ///
  /// In fr, this message translates to:
  /// **'Quels trésors ou objets précieux possède ton personnage ?'**
  String get characterStoryEditSheetTreasureHint;

  /// Bandeau d'alerte inline sur échec inattendu (pas une `CharacterFailure`) de `_submit`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer les modifications. Réessayez.'**
  String get characterStoryEditSheetGenericErrorMessage;

  /// SnackBar de confirmation affiché par `showCharacterStoryEditSheet` une fois la sheet refermée avec succès.
  ///
  /// In fr, this message translates to:
  /// **'Histoire mise à jour.'**
  String get characterStoryEditSheetUpdatedMessage;

  /// Titre de la carte "Journal de campagne" de l'onglet "Histoire".
  ///
  /// In fr, this message translates to:
  /// **'JOURNAL DE CAMPAGNE'**
  String get characterJournalCardTitle;

  /// `DashedAddTile` de `CharacterJournalCard`, absente en lecture seule (`actionsDisabled`).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note'**
  String get characterJournalCardAddButtonLabel;

  /// Titre du menu d'une note du journal (`character_journal_card.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Note du journal'**
  String get characterJournalEntryActionSheetTitle;

  /// Ligne "Modifier" de la sheet d'actions ouverte au tap sur une entrée de journal.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get characterJournalCardEditAction;

  /// Ligne "Supprimer" de la sheet d'actions ouverte au tap sur une entrée de journal.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get characterJournalCardRemoveAction;

  /// Titre de `showRemoveJournalEntryConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette note ?'**
  String get characterJournalCardRemoveConfirmationTitle;

  /// Sous-titre de `showRemoveJournalEntryConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive.'**
  String get characterJournalCardRemoveConfirmationMessage;

  /// `SecondaryButton` "Annuler" de `showRemoveJournalEntryConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterJournalCardRemoveConfirmationCancelButton;

  /// `DestructiveButton` "Supprimer" de `showRemoveJournalEntryConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get characterJournalCardRemoveConfirmationConfirmButton;

  /// SnackBar de confirmation de `_confirmAndRemove`.
  ///
  /// In fr, this message translates to:
  /// **'Note supprimée.'**
  String get characterJournalCardRemovedMessage;

  /// SnackBar d'échec inattendu de `_confirmAndRemove`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer cette note. Réessayez.'**
  String get characterJournalCardRemoveGenericErrorMessage;

  /// Titre de `showJournalEntryEditSheet` en mode ajout (`entry` null), affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note'**
  String get characterJournalEntryEditSheetAddTitle;

  /// Titre de `showJournalEntryEditSheet` en mode édition (`entry` non null), affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la note'**
  String get characterJournalEntryEditSheetEditTitle;

  /// Placeholder du champ de texte de la note.
  ///
  /// In fr, this message translates to:
  /// **'Note de séance, événement marquant…'**
  String get characterJournalEntryEditSheetHint;

  /// `SecondaryButton` "Annuler".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterJournalEntryEditSheetCancelButton;

  /// `PrimaryButton` "Enregistrer".
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get characterJournalEntryEditSheetSaveButton;

  /// Bandeau d'alerte inline sur échec inattendu (pas une `CharacterFailure`) de `_submit`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer cette note. Réessayez.'**
  String get characterJournalEntryEditSheetGenericErrorMessage;

  /// SnackBar de confirmation affiché par `showJournalEntryEditSheet` en mode ajout.
  ///
  /// In fr, this message translates to:
  /// **'Note ajoutée.'**
  String get characterJournalEntryEditSheetAddedMessage;

  /// SnackBar de confirmation affiché par `showJournalEntryEditSheet` en mode édition.
  ///
  /// In fr, this message translates to:
  /// **'Note modifiée.'**
  String get characterJournalEntryEditSheetUpdatedMessage;

  /// Titre de la carte "Galerie" de l'onglet "Histoire".
  ///
  /// In fr, this message translates to:
  /// **'GALERIE'**
  String get characterGalleryCardTitle;

  /// Titre du menu `showAddGalleryPhotoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get galleryPhotoUploadSheetTitle;

  /// Ligne "Prendre une photo" du bottom sheet "Ajouter une photo".
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get galleryPhotoUploadSheetCameraAction;

  /// Ligne "Choisir dans la galerie" du bottom sheet "Ajouter une photo".
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get galleryPhotoUploadSheetGalleryAction;

  /// Ligne "Utiliser une URL" du bottom sheet "Ajouter une photo".
  ///
  /// In fr, this message translates to:
  /// **'Utiliser une URL'**
  String get galleryPhotoUploadSheetUrlAction;

  /// SnackBar de confirmation de `showAddGalleryPhotoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Photo ajoutée.'**
  String get galleryPhotoUploadSheetAddedMessage;

  /// SnackBar d'échec de `showAddGalleryPhotoSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ajouter cette photo. Réessayez.'**
  String get galleryPhotoUploadSheetGenericErrorMessage;

  /// Titre du dialogue "Utiliser une URL".
  ///
  /// In fr, this message translates to:
  /// **'URL de la photo'**
  String get galleryPhotoUploadSheetUrlDialogTitle;

  /// Placeholder du champ URL — identique quelle que soit la langue (syntaxe d'URL, pas du texte naturel).
  ///
  /// In fr, this message translates to:
  /// **'https://...'**
  String get galleryPhotoUploadSheetUrlDialogHint;

  /// Repli affiché quand l'échec n'est pas une `PortraitUrlFetchFailure` (message déjà localisé par l'appelant) — voir D147 du registre de dette technique pour `PortraitUrlFetchFailure.message` elle-même, qui reste figée en français.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger cette image.'**
  String get galleryPhotoUploadSheetUrlDialogGenericError;

  /// `SecondaryButton` "Annuler" du dialogue "Utiliser une URL".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get galleryPhotoUploadSheetUrlDialogCancelButton;

  /// `PrimaryButton` "Suivant" du dialogue "Utiliser une URL".
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get galleryPhotoUploadSheetUrlDialogNextButton;

  /// `DestructiveButton` de la visionneuse plein écran, absent en lecture seule (`actionsDisabled`).
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette photo'**
  String get galleryPhotoViewerScreenRemoveButtonLabel;

  /// SnackBar de confirmation de `_confirmAndRemove`.
  ///
  /// In fr, this message translates to:
  /// **'Photo retirée.'**
  String get galleryPhotoViewerScreenRemovedMessage;

  /// SnackBar d'échec de `_confirmAndRemove`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de retirer cette photo. Réessayez.'**
  String get galleryPhotoViewerScreenRemoveGenericErrorMessage;

  /// Titre de `showRemoveGalleryPhotoConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette photo ?'**
  String get galleryPhotoViewerScreenRemoveConfirmationTitle;

  /// `SecondaryButton` "Annuler" de `showRemoveGalleryPhotoConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get galleryPhotoViewerScreenRemoveConfirmationCancelButton;

  /// `DestructiveButton` "Retirer" de `showRemoveGalleryPhotoConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get galleryPhotoViewerScreenRemoveConfirmationConfirmButton;

  /// Titre du menu `portrait_upload_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Portrait'**
  String get portraitUploadSheetTitle;

  /// Ligne "Prendre une photo" du bottom sheet "changer le portrait".
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get portraitUploadSheetCameraAction;

  /// Ligne "Choisir dans la galerie" du bottom sheet "changer le portrait".
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get portraitUploadSheetGalleryAction;

  /// Ligne "Utiliser une URL" du bottom sheet "changer le portrait".
  ///
  /// In fr, this message translates to:
  /// **'Utiliser une URL'**
  String get portraitUploadSheetUrlAction;

  /// Ligne "Retirer le portrait" du bottom sheet "changer le portrait", proposée seulement si `hasPortrait`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le portrait'**
  String get portraitUploadSheetRemoveAction;

  /// SnackBar de confirmation de `_confirmAndRemove`.
  ///
  /// In fr, this message translates to:
  /// **'Portrait retiré.'**
  String get portraitUploadSheetRemovedMessage;

  /// SnackBar d'échec de `_confirmAndRemove`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de retirer le portrait. Réessayez.'**
  String get portraitUploadSheetRemoveGenericErrorMessage;

  /// Titre du dialogue "Utiliser une URL" de `showPortraitUrlDialog`.
  ///
  /// In fr, this message translates to:
  /// **'URL du portrait'**
  String get portraitUploadSheetUrlDialogTitle;

  /// Placeholder du champ URL — identique quelle que soit la langue (syntaxe d'URL, pas du texte naturel).
  ///
  /// In fr, this message translates to:
  /// **'https://...'**
  String get portraitUploadSheetUrlDialogHint;

  /// Repli affiché quand l'échec n'est pas une `PortraitUrlFetchFailure` (message déjà localisé par l'appelant) — voir D147 du registre de dette technique.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger cette image.'**
  String get portraitUploadSheetUrlDialogGenericError;

  /// `SecondaryButton` "Annuler" du dialogue "Utiliser une URL".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get portraitUploadSheetUrlDialogCancelButton;

  /// `PrimaryButton` "Suivant" du dialogue "Utiliser une URL".
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get portraitUploadSheetUrlDialogNextButton;

  /// Titre de `showRemovePortraitConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le portrait ?'**
  String get portraitUploadSheetRemoveConfirmationTitle;

  /// `SecondaryButton` "Annuler" de `showRemovePortraitConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get portraitUploadSheetRemoveConfirmationCancelButton;

  /// `DestructiveButton` "Retirer" de `showRemovePortraitConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get portraitUploadSheetRemoveConfirmationConfirmButton;

  /// Titre du `WoodBackHeader` de l'écran de recadrage.
  ///
  /// In fr, this message translates to:
  /// **'RECADRAGE'**
  String get portraitCropScreenTitle;

  /// Texte d'aide sous le cadre de recadrage.
  ///
  /// In fr, this message translates to:
  /// **'Pincez pour zoomer, glissez pour cadrer.'**
  String get portraitCropScreenInstructions;

  /// `SecondaryButton` "Annuler".
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get portraitCropScreenCancelButton;

  /// `PrimaryButton` "Valider".
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get portraitCropScreenSaveButton;

  /// Bandeau d'alerte inline quand la capture du cadre recadré échoue (`byteData == null`) — géré directement, sans passer par une `CharacterFailure` (évite d'embarquer un message figé en français dans une exception du domaine).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de préparer l\'image. Réessayez.'**
  String get portraitCropScreenPrepareImageErrorMessage;

  /// Bandeau d'alerte inline sur échec inattendu (pas une `CharacterFailure`) de `_submit`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer le portrait. Réessayez.'**
  String get portraitCropScreenGenericErrorMessage;

  /// Titre de la carte "Aventures" de l'onglet "Personnage".
  ///
  /// In fr, this message translates to:
  /// **'AVENTURES'**
  String get characterAdventuresCardTitle;

  /// Sous-titre de `_AdventureRow` affiché quand `gmDisplayName` est renseigné (`gmName` est une donnée joueur, jamais traduite).
  ///
  /// In fr, this message translates to:
  /// **'MJ : {gmName}'**
  String characterAdventuresCardGmLabel(String gmName);

  /// Tooltip de l'`IconButton` "Quitter" (`Icons.logout`) de `_AdventureRow`.
  ///
  /// In fr, this message translates to:
  /// **'Quitter l\'histoire'**
  String get characterAdventuresCardLeaveTooltip;

  /// SnackBar de confirmation de `_confirmAndLeave` (`storyTitle` est une donnée joueur, jamais traduite).
  ///
  /// In fr, this message translates to:
  /// **'Tu as quitté {storyTitle}.'**
  String characterAdventuresCardLeftMessage(String storyTitle);

  /// SnackBar d'échec de `_confirmAndLeave`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de quitter cette histoire. Réessayez.'**
  String get characterAdventuresCardLeaveGenericErrorMessage;

  /// Titre de `showLeaveAdventureConfirmationDialog` (`storyTitle` est une donnée joueur, jamais traduite).
  ///
  /// In fr, this message translates to:
  /// **'Quitter « {storyTitle} » ?'**
  String characterAdventuresCardLeaveConfirmationTitle(String storyTitle);

  /// Sous-titre de `showLeaveAdventureConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Ton personnage garde toutes ses données. Seul le lien avec cette histoire disparaît.'**
  String get characterAdventuresCardLeaveConfirmationMessage;

  /// `SecondaryButton` "Annuler" de `showLeaveAdventureConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterAdventuresCardLeaveConfirmationCancelButton;

  /// `DestructiveButton` "Quitter" de `showLeaveAdventureConfirmationDialog`.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get characterAdventuresCardLeaveConfirmationConfirmButton;

  /// Libellé de la condition D&D 5e « blinded » (clé serveur `blinded`).
  ///
  /// In fr, this message translates to:
  /// **'Aveuglé'**
  String get conditionBlindedLabel;

  /// Règle résumée de la condition « blinded » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Ne voit pas ; ses attaques ont le désavantage, celles contre lui l\'avantage.'**
  String get conditionBlindedRule;

  /// Libellé de la condition D&D 5e « charmed » (clé serveur `charmed`).
  ///
  /// In fr, this message translates to:
  /// **'Charmé'**
  String get conditionCharmedLabel;

  /// Règle résumée de la condition « charmed » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Ne peut cibler le charmeur de façon nuisible ; celui-ci a l\'avantage social.'**
  String get conditionCharmedRule;

  /// Libellé de la condition D&D 5e « deafened » (clé serveur `deafened`).
  ///
  /// In fr, this message translates to:
  /// **'Assourdi'**
  String get conditionDeafenedLabel;

  /// Règle résumée de la condition « deafened » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'N\'entend rien et rate automatiquement les tests d\'ouïe.'**
  String get conditionDeafenedRule;

  /// Libellé de la condition D&D 5e « frightened » (clé serveur `frightened`).
  ///
  /// In fr, this message translates to:
  /// **'Effrayé'**
  String get conditionFrightenedLabel;

  /// Règle résumée de la condition « frightened » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Désavantage aux tests et attaques tant que la source est en vue ; ne s\'en approche pas.'**
  String get conditionFrightenedRule;

  /// Libellé de la condition D&D 5e « grappled » (clé serveur `grappled`).
  ///
  /// In fr, this message translates to:
  /// **'Agrippé'**
  String get conditionGrappledLabel;

  /// Règle résumée de la condition « grappled » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse 0, sans bonus de vitesse ; fin si l\'agrippeur est neutralisé.'**
  String get conditionGrappledRule;

  /// Libellé de la condition D&D 5e « incapacitated » (clé serveur `incapacitated`).
  ///
  /// In fr, this message translates to:
  /// **'Neutralisé'**
  String get conditionIncapacitatedLabel;

  /// Règle résumée de la condition « incapacitated » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Ne peut effectuer ni action ni réaction.'**
  String get conditionIncapacitatedRule;

  /// Libellé de la condition D&D 5e « invisible » (clé serveur `invisible`).
  ///
  /// In fr, this message translates to:
  /// **'Invisible'**
  String get conditionInvisibleLabel;

  /// Règle résumée de la condition « invisible » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Attaques avantagées, celles contre lui désavantagées (sauf magie ou sens spécial).'**
  String get conditionInvisibleRule;

  /// Libellé de la condition D&D 5e « paralyzed » (clé serveur `paralyzed`).
  ///
  /// In fr, this message translates to:
  /// **'Paralysé'**
  String get conditionParalyzedLabel;

  /// Règle résumée de la condition « paralyzed » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Neutralisé, immobile ; rate For/Dex ; attaques contre lui avantagées, critique ≤ 1,50 m.'**
  String get conditionParalyzedRule;

  /// Libellé de la condition D&D 5e « petrified » (clé serveur `petrified`).
  ///
  /// In fr, this message translates to:
  /// **'Pétrifié'**
  String get conditionPetrifiedLabel;

  /// Règle résumée de la condition « petrified » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Pierre : neutralisé, avantage contre lui, rate For/Dex, résiste à tout, immunisé poison.'**
  String get conditionPetrifiedRule;

  /// Libellé de la condition D&D 5e « poisoned » (clé serveur `poisoned`).
  ///
  /// In fr, this message translates to:
  /// **'Empoisonné'**
  String get conditionPoisonedLabel;

  /// Règle résumée de la condition « poisoned » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Désavantage aux jets d\'attaque et aux tests de caractéristique.'**
  String get conditionPoisonedRule;

  /// Libellé de la condition D&D 5e « prone » (clé serveur `prone`).
  ///
  /// In fr, this message translates to:
  /// **'À terre'**
  String get conditionProneLabel;

  /// Règle résumée de la condition « prone » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Rampe ; désavantage à ses attaques ; contre lui : avantage ≤ 1,50 m, sinon désavantage.'**
  String get conditionProneRule;

  /// Libellé de la condition D&D 5e « restrained » (clé serveur `restrained`).
  ///
  /// In fr, this message translates to:
  /// **'Entravé'**
  String get conditionRestrainedLabel;

  /// Règle résumée de la condition « restrained » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse 0 ; attaques contre lui avantagées, les siennes et ses JS Dex désavantagés.'**
  String get conditionRestrainedRule;

  /// Libellé de la condition D&D 5e « stunned » (clé serveur `stunned`).
  ///
  /// In fr, this message translates to:
  /// **'Étourdi'**
  String get conditionStunnedLabel;

  /// Règle résumée de la condition « stunned » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Neutralisé, immobile, parle à peine ; rate For/Dex ; attaques contre lui avantagées.'**
  String get conditionStunnedRule;

  /// Libellé de la condition D&D 5e « unconscious » (clé serveur `unconscious`).
  ///
  /// In fr, this message translates to:
  /// **'Inconscient'**
  String get conditionUnconsciousLabel;

  /// Règle résumée de la condition « unconscious » (D&D 5e, édition 2014), ≤ 90 caractères, purement informative.
  ///
  /// In fr, this message translates to:
  /// **'Neutralisé, lâche tout, à terre ; rate For/Dex ; contre lui : avantage, critique ≤ 1,50 m.'**
  String get conditionUnconsciousRule;

  /// Libellé du bouton discret d'ajout de la zone d'état (précédé d'une icône +).
  ///
  /// In fr, this message translates to:
  /// **'État'**
  String get conditionsAddButtonLabel;

  /// Libellé d'accessibilité du bouton d'ajout d'un état (aucune condition active).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un état'**
  String get conditionsAddSemanticsLabel;

  /// Libellé d'accessibilité du bouton d'édition des états (au moins une condition active).
  ///
  /// In fr, this message translates to:
  /// **'Modifier les états'**
  String get conditionsEditSemanticsLabel;

  /// Libellé d'accessibilité de la zone d'état : liste des conditions actives.
  ///
  /// In fr, this message translates to:
  /// **'États actifs : {names}'**
  String conditionsZoneSemanticsLabel(String names);

  /// Pastille de dépassement (« +N ») quand toutes les conditions ne tiennent pas.
  ///
  /// In fr, this message translates to:
  /// **'+{count}'**
  String conditionsMoreChipLabel(int count);

  /// Libellé d'accessibilité de la pastille « +N » : liste des conditions masquées.
  ///
  /// In fr, this message translates to:
  /// **'{count} autres états : {names}'**
  String conditionsMoreChipSemanticsLabel(int count, String names);

  /// Libellé d'accessibilité d'une pastille : nom puis règle de la condition.
  ///
  /// In fr, this message translates to:
  /// **'{label} : {rule}'**
  String conditionChipSemanticsLabel(String label, String rule);

  /// Titre de la feuille de sélection des conditions, affiché en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'États'**
  String get conditionsSheetTitle;

  /// Sous-titre rappelant que les états sont informatifs.
  ///
  /// In fr, this message translates to:
  /// **'Informatif : n\'a aucun effet sur les calculs.'**
  String get conditionsSheetSubtitle;

  /// Bouton d'enregistrement de la feuille des conditions.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get conditionsSheetSaveButton;

  /// Bouton d'annulation de la feuille des conditions.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get conditionsSheetCancelButton;

  /// Lien qui décoche toutes les conditions (visible si au moins une est cochée).
  ///
  /// In fr, this message translates to:
  /// **'Tout décocher'**
  String get conditionsSheetClearAllButton;

  /// Erreur générique à l'enregistrement des conditions.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer les états. Réessayez.'**
  String get conditionsSheetGenericError;

  /// Annonce d'accessibilité après enregistrement.
  ///
  /// In fr, this message translates to:
  /// **'États mis à jour : {names}'**
  String conditionsUpdatedAnnouncement(String names);

  /// Annonce d'accessibilité quand plus aucune condition n'est active.
  ///
  /// In fr, this message translates to:
  /// **'Aucun état actif'**
  String get conditionsNoneAnnouncement;

  /// Refus d'accès (RLS) à l'enregistrement des conditions d'un personnage (singulier).
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas accès à ce personnage.'**
  String get conditionsAccessDeniedMessage;

  /// Bandeau de synchro (`SyncStatusBanner`) : synchronisation en cours, visible après 1 s.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation…'**
  String get syncBannerSyncing;

  /// Bandeau de synchro : hors ligne, aucune modification en attente (fiche seulement).
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne. Tes modifications seront envoyées au retour du réseau.'**
  String get syncBannerOfflineEmpty;

  /// Bandeau de synchro : hors ligne avec des modifications en attente.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Hors ligne · 1 modification en attente} other{Hors ligne · {count} modifications en attente}}'**
  String syncBannerOfflinePending(int count);

  /// Bandeau de synchro : en ligne, des modifications attendent depuis plus de 3 s.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 modification en attente d\'envoi} other{{count} modifications en attente d\'envoi}}'**
  String syncBannerPendingOnline(int count);

  /// Bandeau de synchro : confirmation transitoire (2 s) après un état hors ligne/en attente.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisé'**
  String get syncBannerSynced;

  /// Libellé d'accessibilité fixe (sans compteur, pour ne pas être ré-annoncé à chaque changement) de la région live du bandeau hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get syncBannerOfflineSemantics;

  /// Repli du nom de personnage dans une alerte de synchro quand le nom n'a pas pu être retrouvé.
  ///
  /// In fr, this message translates to:
  /// **'ce personnage'**
  String get syncAlertUnknownCharacter;

  /// Alerte d'abandon d'une écriture de PV.
  ///
  /// In fr, this message translates to:
  /// **'Modification non enregistrée : la dernière valeur connue des PV de {name} est {value}/{max}.'**
  String syncAlertAbandonHp(String name, int value, int max);

  /// Alerte d'abandon d'une écriture d'emplacement de sort.
  ///
  /// In fr, this message translates to:
  /// **'Modification non enregistrée : la dernière valeur connue des emplacements de niveau {level} de {name} est {value}/{max}.'**
  String syncAlertAbandonSlot(String name, int level, int value, int max);

  /// Alerte d'abandon de repli (aptitude, sort inné, repos, valeur serveur inconnue).
  ///
  /// In fr, this message translates to:
  /// **'Une modification de {name} n\'a pas pu être enregistrée. La fiche affiche la valeur du serveur.'**
  String syncAlertAbandonFallback(String name);

  /// Alerte de conflit F19 (même compte, deux appareils) sur les PV. `server`/`queued` sont déjà formatés (ex. « 12/30 + 3 temp. », ou « 12 » si le maximum est inconnu). `server` = valeur AVANT l'envoi, `queued` = valeur appliquée.
  ///
  /// In fr, this message translates to:
  /// **'{name} : les PV ont été modifiés sur un autre appareil (serveur : {server}). Ta modification hors ligne ({queued}) les a remplacés.'**
  String syncAlertConflictHp(String name, String server, String queued);

  /// Alerte de conflit F19 quand seuls les PV temporaires diffèrent.
  ///
  /// In fr, this message translates to:
  /// **'{name} : les PV temporaires ont été modifiés sur un autre appareil (serveur : {server}). Ta modification hors ligne ({queued}) les a remplacés.'**
  String syncAlertConflictTempHp(String name, int server, int queued);

  /// Suffixe d'une valeur de PV citée dans une alerte quand les PV temporaires sont > 0.
  ///
  /// In fr, this message translates to:
  /// **' + {temp} temp.'**
  String syncAlertTempHpSuffix(int temp);

  /// Alerte de conflit F19 sur les monnaies. `server`/`queued` sont des listes déjà formatées (« 120 PO, 4 PA »), mêmes monnaies, même ordre.
  ///
  /// In fr, this message translates to:
  /// **'{name} : tes pièces ont été modifiées sur un autre appareil (serveur : {server}). Ta modification hors ligne ({queued}) les a remplacées.'**
  String syncAlertConflictCurrency(String name, String server, String queued);

  /// Unité courte cuivre dans une alerte de synchro.
  ///
  /// In fr, this message translates to:
  /// **'PC'**
  String get syncAlertCurrencyUnitCp;

  /// Unité courte argent dans une alerte de synchro.
  ///
  /// In fr, this message translates to:
  /// **'PA'**
  String get syncAlertCurrencyUnitSp;

  /// Unité courte électrum dans une alerte de synchro.
  ///
  /// In fr, this message translates to:
  /// **'PE'**
  String get syncAlertCurrencyUnitEp;

  /// Unité courte or dans une alerte de synchro.
  ///
  /// In fr, this message translates to:
  /// **'PO'**
  String get syncAlertCurrencyUnitGp;

  /// Unité courte platine dans une alerte de synchro.
  ///
  /// In fr, this message translates to:
  /// **'PP'**
  String get syncAlertCurrencyUnitPp;

  /// Alerte de conflit F19 sur la quantité d'un objet (un seul objet).
  ///
  /// In fr, this message translates to:
  /// **'{name} : la quantité de « {item} » a été modifiée sur un autre appareil (serveur : {server}). Ta modification hors ligne ({queued}) l\'a remplacée.'**
  String syncAlertConflictItem(
    String name,
    String item,
    int server,
    int queued,
  );

  /// Alerte de conflit F19 agrégée : plusieurs objets d'un même personnage dans une passe de rejeu. Au plus deux noms cités, `more` = nombre d'objets restants.
  ///
  /// In fr, this message translates to:
  /// **'{name} : les quantités de « {first} » et « {second} » ont été modifiées sur un autre appareil{more, plural, =0{} =1{ (+1 autre)} other{ (+{more} autres)}}. Tes modifications hors ligne les ont remplacées.'**
  String syncAlertConflictItems(
    String name,
    String first,
    String second,
    int more,
  );

  /// Alerte de conflit de repli (valeur serveur inconnue).
  ///
  /// In fr, this message translates to:
  /// **'{name} a été modifié sur un autre appareil. Ta modification hors ligne a été appliquée par-dessus.'**
  String syncAlertConflictFallback(String name);

  /// Titre du dialogue du retour Android depuis la liste racine quand des écritures sont en attente.
  ///
  /// In fr, this message translates to:
  /// **'Quitter l\'app ?'**
  String get syncExitDialogTitle;

  /// Corps du dialogue de sortie Android.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 modification en attente d\'envoi. Elle reste enregistrée sur l\'appareil et partira à la prochaine ouverture avec du réseau.} other{{count} modifications en attente d\'envoi. Elles restent enregistrées sur l\'appareil et partiront à la prochaine ouverture avec du réseau.}}'**
  String syncExitDialogBody(int count);

  /// Bouton primaire du dialogue de sortie : ferme le dialogue.
  ///
  /// In fr, this message translates to:
  /// **'Rester'**
  String get syncExitDialogStay;

  /// Bouton secondaire du dialogue de sortie : quitte l'app.
  ///
  /// In fr, this message translates to:
  /// **'Quitter quand même'**
  String get syncExitDialogLeave;

  /// Ligne du pied de page du Profil. {when} : durée relative ou date absolue.
  ///
  /// In fr, this message translates to:
  /// **'Dernière synchronisation : {when}'**
  String profileLastSync(String when);

  /// Pied de page du Profil : aucune synchro réussie connue pour ce compte.
  ///
  /// In fr, this message translates to:
  /// **'Dernière synchronisation : jamais'**
  String get profileLastSyncNever;

  /// Durée relative < 1 min.
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get profileLastSyncJustNow;

  /// Durée relative < 60 min.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} min'**
  String profileLastSyncMinutes(int count);

  /// Durée relative < 24 h.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} h'**
  String profileLastSyncHours(int count);

  /// Date absolue locale (au-delà de 24 h). date/time déjà formatés par intl.
  ///
  /// In fr, this message translates to:
  /// **'{date} à {time}'**
  String profileLastSyncAbsolute(String date, String time);

  /// Suffixe de la ligne de dernière synchro quand des modifications attendent.
  ///
  /// In fr, this message translates to:
  /// **' · {count} en attente'**
  String profileLastSyncPendingSuffix(int count);

  /// Message du SnackBar affiché après un lancer qui consomme un emplacement classique (remplace l'ancien message « sort lancé (emplacement niveau N) »).
  ///
  /// In fr, this message translates to:
  /// **'Emplacement de niveau {level} utilisé'**
  String spellSlotUsedSnackBarMessage(int level);

  /// Message du SnackBar affiché après un lancer qui consomme un emplacement de magie de pacte.
  ///
  /// In fr, this message translates to:
  /// **'Emplacement de pacte utilisé'**
  String get spellPactSlotUsedSnackBarMessage;

  /// Action du SnackBar de lancer : rend l'emplacement consommé (correction, pas une règle D&D).
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get spellSlotUsedSnackBarUndoLabel;

  /// Annonce lecteur d'écran (liveRegion) du SnackBar de lancer ; {message} est le texte du SnackBar.
  ///
  /// In fr, this message translates to:
  /// **'{message}. Bouton Annuler.'**
  String spellSlotUsedSnackBarAnnouncement(String message);

  /// Ligne ajoutée au SnackBar de lancer d'un sort à concentration (informatif, aucun suivi d'état).
  ///
  /// In fr, this message translates to:
  /// **'Concentration requise'**
  String get spellConcentrationRequiredMessage;

  /// Encadré d'aide du panneau d'information d'un sort à concentration : règle du jet de Constitution quand le lanceur subit des dégâts.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts subis : jet de Constitution, DD 10 ou moitié des dégâts (le plus haut). Un jet par source.'**
  String get spellInfoPanelConcentrationHint;

  /// Libellé de la pastille marquant un sort à concentration dans la liste des sorts.
  ///
  /// In fr, this message translates to:
  /// **'C'**
  String get characterSpellsSectionConcentrationBadgeLabel;

  /// Libellé lecteur d'écran de la pastille « C » d'un sort à concentration.
  ///
  /// In fr, this message translates to:
  /// **'Concentration'**
  String get characterSpellsSectionConcentrationSemanticLabel;

  /// Titre de la feuille de correction des emplacements, et infobulle du crayon qui l'ouvre.
  ///
  /// In fr, this message translates to:
  /// **'Corriger les emplacements'**
  String get spellSlotCorrectionSheetTitle;

  /// Texte d'aide de la feuille de correction : cas légitimes d'ajustement.
  ///
  /// In fr, this message translates to:
  /// **'Pour une Récupération arcanique, une Perle de pouvoir ou la magie de pacte.'**
  String get spellSlotCorrectionHintRecover;

  /// Texte d'aide de la feuille de correction : précise qu'il s'agit d'une correction de suivi.
  ///
  /// In fr, this message translates to:
  /// **'Les règles n\'ont pas d\'annulation : ceci corrige le suivi de vos emplacements.'**
  String get spellSlotCorrectionHintNoUndo;

  /// Bouton primaire qui ferme la feuille de correction (chaque appui est déjà écrit).
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get spellSlotCorrectionDoneButton;

  /// Libellé de la ligne de magie de pacte dans la feuille de correction.
  ///
  /// In fr, this message translates to:
  /// **'Pacte (niveau {level})'**
  String spellSlotCorrectionPactRowLabel(int level);

  /// Sémantique d'une ligne de niveau de la feuille de correction.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level} : {remaining} restants sur {total}'**
  String spellSlotCorrectionRowSemanticLabel(
    int level,
    int remaining,
    int total,
  );

  /// Sémantique de la ligne de pacte de la feuille de correction.
  ///
  /// In fr, this message translates to:
  /// **'Pacte, niveau {level} : {remaining} restants sur {total}'**
  String spellSlotCorrectionPactRowSemanticLabel(
    int level,
    int remaining,
    int total,
  );

  /// Libellé du bouton + (rend un emplacement) de la feuille de correction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un emplacement'**
  String get spellSlotCorrectionAddLabel;

  /// Libellé du bouton − (consomme un emplacement) de la feuille de correction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer un emplacement'**
  String get spellSlotCorrectionRemoveLabel;

  /// SnackBar d'échec d'une annulation de lancer ou d'une correction d'emplacement.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de corriger les emplacements. Réessayez.'**
  String get spellSlotCorrectionErrorMessage;

  /// Libellé du bouton d'ouverture des filtres de l'onglet Sorts.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get spellFilterButtonLabel;

  /// Libellé d'accessibilité du bouton Filtres quand des filtres sont actifs.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Filtres, 1 actif} other{Filtres, {count} actifs}}'**
  String spellFilterButtonActiveSemanticLabel(int count);

  /// Titre de la feuille de filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer les sorts'**
  String get spellFilterSheetTitle;

  /// Section Niveau de la feuille de filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Niveau'**
  String get spellFilterLevelSection;

  /// Section École de la feuille de filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'École'**
  String get spellFilterSchoolSection;

  /// Section Concentration de la feuille de filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Concentration'**
  String get spellFilterConcentrationSection;

  /// Libellé du niveau 0 dans les filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Sorts mineurs'**
  String get spellFilterCantripsLabel;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Abjuration'**
  String get spellFilterSchoolAbjuration;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Invocation'**
  String get spellFilterSchoolConjuration;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Divination'**
  String get spellFilterSchoolDivination;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Enchantement'**
  String get spellFilterSchoolEnchantment;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Évocation'**
  String get spellFilterSchoolEvocation;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Illusion'**
  String get spellFilterSchoolIllusion;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Nécromancie'**
  String get spellFilterSchoolNecromancy;

  /// École de magie.
  ///
  /// In fr, this message translates to:
  /// **'Transmutation'**
  String get spellFilterSchoolTransmutation;

  /// Concentration : pas de filtre.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get spellFilterConcentrationAll;

  /// Concentration : uniquement les sorts à concentration.
  ///
  /// In fr, this message translates to:
  /// **'Concentration'**
  String get spellFilterConcentrationOnly;

  /// Concentration : uniquement les sorts sans concentration.
  ///
  /// In fr, this message translates to:
  /// **'Sans concentration'**
  String get spellFilterConcentrationNone;

  /// Bouton secondaire de la feuille de filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get spellFilterResetButton;

  /// Bouton primaire de la feuille de filtres, aucun filtre sélectionné.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get spellFilterApplyButton;

  /// Bouton primaire de la feuille de filtres avec le nombre de filtres sélectionnés.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer ({count})'**
  String spellFilterApplyCountButton(int count);

  /// Lien d'effacement de tous les filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get spellFilterClearAll;

  /// Libellé d'accessibilité de la croix d'une puce de filtre actif.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le filtre {label}'**
  String spellFilterRemoveSemanticLabel(String label);

  /// Libellé d'accessibilité d'une puce de la feuille de filtres sélectionnée.
  ///
  /// In fr, this message translates to:
  /// **'{label}, sélectionné'**
  String spellFilterSelectedSemanticLabel(String label);

  /// Annonce d'accessibilité après un changement de filtre.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun sort affiché} =1{1 sort affiché} other{{count} sorts affichés}}'**
  String spellFilterResultCountAnnouncement(int count);

  /// Message de l'état vide quand les filtres de sorts ne laissent rien.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sort ne correspond à ces filtres.'**
  String get spellFilterNoMatchMessage;

  /// Bouton de l'état vide des filtres de sorts.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser les filtres'**
  String get spellFilterNoMatchResetButton;

  /// Pastille (`NotProficientBadge`) d'une armure ou d'un bouclier que le personnage ne maîtrise pas — informative, sans effet sur la CA ni les jets.
  ///
  /// In fr, this message translates to:
  /// **'Non maîtrisé'**
  String get characterInventoryItemCardNotProficientBadge;

  /// Complément du libellé d'accessibilité de la ligne d'inventaire et de l'en-tête de feuille pour un objet non maîtrisé (la pastille elle-même est exclue de la sémantique).
  ///
  /// In fr, this message translates to:
  /// **'non maîtrisé : désavantage aux tests, sauvegardes et attaques de Force ou Dextérité, sorts impossibles'**
  String get characterInventoryItemCardNotProficientSemantics;

  /// Ligne affichée sous le sous-titre d'une carte d'objet de l'onglet "Inventaire" (Sac) quand cet objet porte actuellement une infusion active (Artificier, ticket Project #7 #375, lève D93) — critère d'acceptation "affichée sur Perso/Apt./Sac".
  ///
  /// In fr, this message translates to:
  /// **'Infusion : {infusionName}'**
  String characterInventoryItemCardInfusedLabel(String infusionName);

  /// Bannière informative (`InfoBanner`) au-dessus du bouton Équiper/Déséquiper d'une armure non maîtrisée (feuille d'actions et panneau Infos). RAW, identique 2014/2024 ; rien sur la CA.
  ///
  /// In fr, this message translates to:
  /// **'Armure non maîtrisée : désavantage aux tests, sauvegardes et attaques de Force/Dextérité ; sorts impossibles.'**
  String get inventoryNotProficientArmorBanner;

  /// Même bannière que `inventoryNotProficientArmorBanner`, pour un bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Bouclier non maîtrisé : désavantage aux tests, sauvegardes et attaques de Force/Dextérité ; sorts impossibles.'**
  String get inventoryNotProficientShieldBanner;

  /// Snackbar après avoir équipé une armure/un bouclier/un objet. Formulation sans accord (le genre de l'objet varie : « Cotte de mailles équipé » était fautif — F16).
  ///
  /// In fr, this message translates to:
  /// **'Équipé : {item}.'**
  String characterDetailItemEquippedMessage(String item);

  /// Snackbar après avoir déséquipé un objet, même formulation sans accord que `characterDetailItemEquippedMessage`.
  ///
  /// In fr, this message translates to:
  /// **'Déséquipé : {item}.'**
  String characterDetailItemUnequippedMessage(String item);

  /// Mention affichée sur un 20 naturel d'un jet qui n'est pas une attaque (caractéristique, compétence, sauvegarde, initiative) dans `dice_roll_sheet.dart`, déjà en majuscules. Pas le mot « critique » : RAW, le critique n'existe que pour les attaques.
  ///
  /// In fr, this message translates to:
  /// **'20 NATUREL'**
  String get diceRollSheetNatural20;

  /// Mention affichée sur un 1 naturel d'un jet qui n'est pas une attaque dans `dice_roll_sheet.dart`, déjà en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'1 NATUREL'**
  String get diceRollSheetNatural1;

  /// Libellé d'accessibilité du sélecteur Normal/Avantage/Désavantage de `dice_roll_sheet.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Mode du jet'**
  String get diceRollModeGroupLabel;

  /// Mode de jet normal (un seul d20).
  ///
  /// In fr, this message translates to:
  /// **'Normal'**
  String get diceRollModeNormal;

  /// Mode de jet avec avantage (on garde le plus haut de deux d20).
  ///
  /// In fr, this message translates to:
  /// **'Avantage'**
  String get diceRollModeAdvantage;

  /// Mode de jet avec désavantage (on garde le plus bas de deux d20).
  ///
  /// In fr, this message translates to:
  /// **'Désavantage'**
  String get diceRollModeDisadvantage;

  /// Mode utilisé pour le jet affiché dans `dice_roll_sheet.dart` (`mode` : Normal/Avantage/Désavantage).
  ///
  /// In fr, this message translates to:
  /// **'Jet en mode {mode}'**
  String diceRollResultMode(String mode);

  /// Début de la ligne de détail d'un jet avec avantage/désavantage, ex. « Avantage : 17 et 4 → 17 + 3 = 20 ».
  ///
  /// In fr, this message translates to:
  /// **'{mode} :'**
  String diceRollDetailLead(String mode);

  /// Conjonction entre les deux d20 de la ligne de détail d'un jet avec avantage/désavantage.
  ///
  /// In fr, this message translates to:
  /// **'et'**
  String get diceRollDetailAnd;

  /// Mot accolé au d20 écarté (barré) d'un jet avec avantage/désavantage ; jamais la couleur seule.
  ///
  /// In fr, this message translates to:
  /// **'écarté'**
  String get diceRollDiscarded;

  /// Fin de la ligne de détail d'un jet avec avantage/désavantage ; `modifier` est signé et espacé (« + 3 », « − 2 »).
  ///
  /// In fr, this message translates to:
  /// **'→ {kept} {modifier} = {total}'**
  String diceRollDetailTail(int kept, String modifier, int total);

  /// Libellé d'accessibilité du résultat de `dice_roll_sheet.dart` ; `modifier` vient de `diceRollSemanticsModifierPlus`/`diceRollSemanticsModifierMinus`.
  ///
  /// In fr, this message translates to:
  /// **'Résultat : d20 {kept}, {modifier}, total {total}'**
  String diceRollSemanticsResult(int kept, String modifier, int total);

  /// Modificateur positif ou nul dans le libellé d'accessibilité du résultat.
  ///
  /// In fr, this message translates to:
  /// **'plus {value}'**
  String diceRollSemanticsModifierPlus(int value);

  /// Modificateur négatif dans le libellé d'accessibilité du résultat.
  ///
  /// In fr, this message translates to:
  /// **'moins {value}'**
  String diceRollSemanticsModifierMinus(int value);

  /// Précision d'accessibilité d'un jet avec avantage/désavantage.
  ///
  /// In fr, this message translates to:
  /// **'{mode}, dés {first} et {second}, {discarded} écarté'**
  String diceRollSemanticsDice(
    String mode,
    int first,
    int second,
    int discarded,
  );

  /// Libellé accessible et titre de feuille de dés d'une ligne de `CharacterSavingThrowsCard` (str).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde de Force'**
  String get characterSavingThrowLabelStr;

  /// Libellé accessible et titre de feuille de dés d'une ligne de `CharacterSavingThrowsCard` (dex).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde de Dextérité'**
  String get characterSavingThrowLabelDex;

  /// Libellé accessible et titre de feuille de dés d'une ligne de `CharacterSavingThrowsCard` (con).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde de Constitution'**
  String get characterSavingThrowLabelCon;

  /// Libellé accessible et titre de feuille de dés d'une ligne de `CharacterSavingThrowsCard` (int).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde d\'Intelligence'**
  String get characterSavingThrowLabelInt;

  /// Libellé accessible et titre de feuille de dés d'une ligne de `CharacterSavingThrowsCard` (wis).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde de Sagesse'**
  String get characterSavingThrowLabelWis;

  /// Libellé accessible et titre de feuille de dés d'une ligne de `CharacterSavingThrowsCard` (cha).
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde de Charisme'**
  String get characterSavingThrowLabelCha;

  /// État lu par les lecteurs d'écran sur une ligne de `CharacterSavingThrowsCard` dont la maîtrise est acquise.
  ///
  /// In fr, this message translates to:
  /// **'maîtrisé'**
  String get characterSavingThrowProficient;

  /// État lu par les lecteurs d'écran sur une ligne de `CharacterSavingThrowsCard` sans maîtrise.
  ///
  /// In fr, this message translates to:
  /// **'non maîtrisé'**
  String get characterSavingThrowNotProficient;

  /// Étiquette sous le d20 retenu d'un jet avec avantage/désavantage (dé animé, P2b).
  ///
  /// In fr, this message translates to:
  /// **'Retenu'**
  String get diceRollKeptLabel;

  /// Étiquette sous le d20 écarté (55 %, barré) d'un jet avec avantage/désavantage (dé animé, P2b).
  ///
  /// In fr, this message translates to:
  /// **'Écarté'**
  String get diceRollDiscardedLabel;

  /// Étiquette sous le d10 « dizaines » d'un lancer de d100 (paire de d10, dé animé) — voir `d100_tens_labels.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Dizaines'**
  String get diceRollTensLabel;

  /// Étiquette sous le d10 « unités » d'un lancer de d100 (paire de d10, dé animé).
  ///
  /// In fr, this message translates to:
  /// **'Unités'**
  String get diceRollUnitsLabel;

  /// Texte visible du lien « Lancer les dégâts » (`roll_damage_link.dart`), jamais la formule répétée (déjà visible une ligne au-dessus).
  ///
  /// In fr, this message translates to:
  /// **'Lancer les dégâts'**
  String get rollDamageLinkLabel;

  /// Fragment « Lancer {dice} » (ex. « Lancer 1d8 ») : tête du libellé d'accessibilité du lien « Lancer les dégâts », et texte du bouton « suivant » d'un lancer de dégâts mixte (`damage_roll_sheet.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Lancer {dice}'**
  String rollDamageActionLabel(String dice);

  /// Fragment « dégâts {type} » (ex. « dégâts tranchant ») du libellé d'accessibilité du lien « Lancer les dégâts » et de l'annonce du résultat d'un lancer de dégâts ; omis quand le type de dégâts est inconnu.
  ///
  /// In fr, this message translates to:
  /// **'dégâts {type}'**
  String damageRollSemanticsType(String type);

  /// Début de l'annonce d'accessibilité du résultat d'un lancer de dégâts (`damage_roll_sheet.dart`), ex. « Dégâts : d6 4, d6 2, d6 6, plus 3, total 15 ».
  ///
  /// In fr, this message translates to:
  /// **'Dégâts :'**
  String get damageRollSheetResultLead;

  /// Fragment décrivant un dé de dégâts dans l'annonce d'accessibilité (ex. « d6 4 »), un par dé, joints par une virgule.
  ///
  /// In fr, this message translates to:
  /// **'d{sides} {value}'**
  String damageRollSheetSemanticsDie(int sides, int value);

  /// Fragment décrivant la paire de d10 d'un lancer de d100 dans l'annonce d'accessibilité.
  ///
  /// In fr, this message translates to:
  /// **'d100, dizaines {tens}, unités {units}'**
  String damageRollSheetSemanticsD100(int tens, int units);

  /// Fragment final de l'annonce d'accessibilité du résultat d'un lancer de dégâts.
  ///
  /// In fr, this message translates to:
  /// **'total {total}'**
  String damageRollSheetSemanticsTotal(int total);

  /// Ligne de formule (1 ou 2 dés animés) d'un lancer de dégâts, ex. « 2d6 (4, 5) +1 = 10 » ; `values` est la liste des dés déjà jointe par «, » (pas de pluriel ICU, nombre variable de dés).
  ///
  /// In fr, this message translates to:
  /// **'{notation} ({values}) {modifier} = {total}'**
  String damageRollSheetFormula(
    String notation,
    String values,
    String modifier,
    int total,
  );

  /// Ligne de formule d'un lancer de d100 (paire de d10 animée), ex. « d100 (70 + 4) +0 = 74 ».
  ///
  /// In fr, this message translates to:
  /// **'d100 ({tens} + {units}) {modifier} = {total}'**
  String damageRollSheetFormulaD100(
    int tens,
    int units,
    String modifier,
    int total,
  );

  /// Ligne de total agrégé d'un lancer de dégâts à 3 dés ou plus (repli groupé, pastilles statiques) : les valeurs individuelles sont déjà visibles sur les pastilles, pas répétées ici.
  ///
  /// In fr, this message translates to:
  /// **'{notation} {modifier} = {total}'**
  String damageRollSheetGroupedFormula(
    String notation,
    String modifier,
    int total,
  );

  /// Confirmation (SnackBar) d'un repos long synchronisé, quand aucun dé de vie n'a été récupéré (`character_detail_screen.dart::_applyRest`).
  ///
  /// In fr, this message translates to:
  /// **'Repos long effectué. PV restaurés au maximum.'**
  String get characterDetailRestLongDoneMessage;

  /// Confirmation (SnackBar) d'un repos long synchronisé avec {count} dé(s) de vie récupéré(s) (somme de `hitDiceRecoveredByClassId`) ; jamais utilisée quand count vaut 0.
  ///
  /// In fr, this message translates to:
  /// **'Repos long effectué. PV restaurés au maximum. {count, plural, =1{+1 dé de vie récupéré} other{+{count} dés de vie récupérés}}.'**
  String characterDetailRestLongDoneWithHitDiceMessage(int count);

  /// Confirmation (SnackBar) d'un repos court sans dé de vie dépensé.
  ///
  /// In fr, this message translates to:
  /// **'Repos court effectué.'**
  String get characterDetailRestShortDoneMessage;

  /// Confirmation (SnackBar) d'un repos court avec {count} dé(s) de vie dépensé(s) pour {gain} PV regagnés.
  ///
  /// In fr, this message translates to:
  /// **'Repos court effectué. +{gain} PV ({count, plural, =1{1 dé de vie dépensé} other{{count} dés de vie dépensés}}).'**
  String characterDetailRestShortDoneWithHitDiceMessage(int gain, int count);

  /// Erreur générique (SnackBar) d'un repos qui a échoué sans message métier (`_applyRest`).
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'effectuer le repos. Réessayez.'**
  String get characterDetailRestFailedMessage;

  /// Titre du bandeau bois de `character_share_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'PARTAGER LE PERSONNAGE'**
  String get characterShareScreenTitle;

  /// Texte d'introduction de `character_share_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Génère un lien pour montrer cette fiche en lecture seule à un ami ou à ton MJ, sans qu\'il ait besoin d\'un compte Nexus JDR.'**
  String get characterShareIntro;

  /// Bandeau de succès affiché quand un lien de partage est actif.
  ///
  /// In fr, this message translates to:
  /// **'Partage actif'**
  String get characterShareActiveBanner;

  /// Étiquette (DisplayText) au-dessus du lien de partage.
  ///
  /// In fr, this message translates to:
  /// **'LIEN DE PARTAGE'**
  String get characterShareLinkLabel;

  /// Infobulle/sémantique du bouton carré de copie du lien.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get characterShareCopyTooltip;

  /// Mise en garde sous le lien de partage.
  ///
  /// In fr, this message translates to:
  /// **'Quiconque possède ce lien peut consulter la fiche tant que le partage reste actif.'**
  String get characterShareLinkNotice;

  /// Libellé de la ligne de menu qui régénère le lien.
  ///
  /// In fr, this message translates to:
  /// **'Régénérer le lien'**
  String get characterShareRegenerateLabel;

  /// Étiquette de la zone dangereuse (désactivation du partage).
  ///
  /// In fr, this message translates to:
  /// **'ZONE DANGEREUSE'**
  String get characterShareDangerZone;

  /// Bouton destructif de désactivation ; le widget le met en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver le partage'**
  String get characterShareDisableButton;

  /// Avertissement sous le bouton de désactivation et contenu du dialogue de confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Le lien actuel cessera immédiatement de fonctionner. Tu pourras en générer un nouveau plus tard.'**
  String get characterShareDisableWarning;

  /// Bouton primaire d'activation ; le widget le met en majuscules.
  ///
  /// In fr, this message translates to:
  /// **'Activer le partage'**
  String get characterShareEnableButton;

  /// Titre du dialogue de confirmation de désactivation.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver le partage ?'**
  String get characterShareDisableDialogTitle;

  /// Bouton d'annulation du dialogue de désactivation.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get characterShareDisableDialogCancel;

  /// Bouton de confirmation du dialogue de désactivation.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get characterShareDisableDialogConfirm;

  /// SnackBar après la première activation du partage.
  ///
  /// In fr, this message translates to:
  /// **'Partage activé.'**
  String get characterShareEnabledMessage;

  /// SnackBar après régénération d'un lien déjà actif.
  ///
  /// In fr, this message translates to:
  /// **'Lien de partage régénéré.'**
  String get characterShareRegeneratedMessage;

  /// SnackBar après désactivation du partage.
  ///
  /// In fr, this message translates to:
  /// **'Partage désactivé.'**
  String get characterShareDisabledMessage;

  /// SnackBar après copie du lien dans le presse-papiers.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié.'**
  String get characterShareLinkCopiedMessage;

  /// SnackBar d'erreur inattendue (activation/régénération/désactivation).
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get characterShareGenericError;

  /// Message de l'état d'erreur de chargement de `character_share_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger ce personnage. Réessayez.'**
  String get characterShareLoadError;

  /// Bouton de relance de l'état d'erreur de `character_share_screen.dart`.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get characterShareRetryButton;

  /// `InfoBanner` en tête de l'onglet « Personnage » de `shared_character_view_screen.dart` (ticket Project #7 #361) — remplace l'ancien libellé « Vue en lecture seule », qui laissait croire que rien n'était actif alors que le jet de dé (cercles de caractéristiques, jets de sauvegarde) reste fonctionnel sur cette vue.
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule — les jets de dé restent disponibles'**
  String get sharedCharacterViewReadOnlyBannerMessage;

  /// SnackBar affiché après l'archivage d'un personnage depuis la liste (P18).
  ///
  /// In fr, this message translates to:
  /// **'{name} archivé'**
  String characterListArchivedSnackBarMessage(String name);

  /// Annonce sémantique (liveRegion) du SnackBar d'archivage (P18).
  ///
  /// In fr, this message translates to:
  /// **'{name} archivé. Bouton Annuler disponible.'**
  String characterListArchivedSnackBarAnnouncement(String name);

  /// Valeur PV sur la carte de la liste (P18).
  ///
  /// In fr, this message translates to:
  /// **'PV {current}/{max}'**
  String characterCardHpValue(int current, int max);

  /// Valeur CA sur la carte de la liste (P18).
  ///
  /// In fr, this message translates to:
  /// **'CA {value}'**
  String characterCardArmorClassValue(int value);

  /// Libellé sémantique des PV de la carte (P18).
  ///
  /// In fr, this message translates to:
  /// **'Points de vie : {current} sur {max}'**
  String characterCardHpSemantics(int current, int max);

  /// Libellé sémantique de la CA de la carte (P18).
  ///
  /// In fr, this message translates to:
  /// **'Classe d\'armure : {value}'**
  String characterCardArmorClassSemantics(int value);

  /// Libellé sémantique de l'état « À 0 PV » de la carte (P18).
  ///
  /// In fr, this message translates to:
  /// **'À 0 points de vie sur {max}'**
  String characterCardZeroHpSemantics(int max);

  /// Libellé de la section de tri de la feuille de filtre (P18).
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get characterListFilterSheetSortSection;

  /// Option de tri « Par défaut » (P18).
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get characterListSortDefaultTitle;

  /// Sous-titre de l'option de tri par défaut (P18).
  ///
  /// In fr, this message translates to:
  /// **'En jeu, archivés, puis morts, par date de création'**
  String get characterListSortDefaultSubtitle;

  /// Option de tri par nom (P18).
  ///
  /// In fr, this message translates to:
  /// **'Nom (A → Z)'**
  String get characterListSortNameTitle;

  /// Sous-titre de l'option de tri par nom (P18).
  ///
  /// In fr, this message translates to:
  /// **'Au sein de chaque groupe'**
  String get characterListSortNameSubtitle;

  /// Option de tri par dernière ouverture (P18).
  ///
  /// In fr, this message translates to:
  /// **'Dernière ouverture'**
  String get characterListSortLastOpenedTitle;

  /// Sous-titre de l'option de tri par dernière ouverture (P18).
  ///
  /// In fr, this message translates to:
  /// **'Les plus récents d\'abord, au sein de chaque groupe'**
  String get characterListSortLastOpenedSubtitle;

  /// Message de `_NonCasterEmptyState` pour un tiers-lanceur non géré (Chevalier occulte, Escroc arcanique) : le personnage lance des sorts, mais l'app n'en gère ni les emplacements ni la liste (V2-5).
  ///
  /// In fr, this message translates to:
  /// **'Les sorts de ce personnage ne sont pas gérés par l\'app.'**
  String get characterSpellsTabBodyUnsupportedCasterMessage;

  /// Message de `UpdateSuggestedBanner` (bandeau de mise à jour suggérée de la liste des personnages).
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version disponible'**
  String get updateBannerMessage;

  /// Lien d'action de `UpdateSuggestedBanner` : ouvre la fiche de l'application sur le store.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get updateBannerAction;

  /// Info-bulle/sémantique du bouton qui referme `UpdateSuggestedBanner` pour la version proposée.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get updateBannerDismissTooltip;

  /// Première ligne du titre de `ForceUpdateScreen` (écran bloquant).
  ///
  /// In fr, this message translates to:
  /// **'MISE À JOUR'**
  String get forceUpdateTitleLine1;

  /// Seconde ligne du titre de `ForceUpdateScreen`.
  ///
  /// In fr, this message translates to:
  /// **'REQUISE'**
  String get forceUpdateTitleLine2;

  /// Texte explicatif de `ForceUpdateScreen`.
  ///
  /// In fr, this message translates to:
  /// **'Cette version de Nexus JDR n\'est plus prise en charge. Mets à jour l\'application pour continuer à gérer tes personnages en toute sécurité.'**
  String get forceUpdateBody;

  /// Libellé du bouton primaire de `ForceUpdateScreen` (ouvre le store).
  ///
  /// In fr, this message translates to:
  /// **'↓ Mettre à jour'**
  String get forceUpdateButton;

  /// Ligne de versions en bas de `ForceUpdateScreen`.
  ///
  /// In fr, this message translates to:
  /// **'Version installée : {installed} · minimum requis : {minimum}'**
  String forceUpdateVersionLine(String installed, String minimum);

  /// SnackBar affiché par `openAppStorePage` quand la fiche store ne peut pas être ouverte.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la fiche de l\'application. Réessayez.'**
  String get updateStoreOpenError;

  /// `CharacterErrorCode.loadFailed` et repli des états d'erreur « charger vos personnages » (D141, D195 f).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger vos personnages. Réessayez.'**
  String get characterLoadFailedErrorMessage;

  /// `CharacterErrorCode.characterNotFound` / `CharacterCreationErrorCode.characterNotFound` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Personnage introuvable.'**
  String get characterNotFoundErrorMessage;

  /// `CharacterErrorCode.itemNotFound` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Objet introuvable.'**
  String get characterItemNotFoundErrorMessage;

  /// `CharacterErrorCode.invalidQuantity` (D141).
  ///
  /// In fr, this message translates to:
  /// **'La quantité doit être au moins 1.'**
  String get characterInvalidQuantityErrorMessage;

  /// `CharacterErrorCode.noteAlreadyDeleted` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Cette note a déjà été supprimée.'**
  String get characterNoteAlreadyDeletedErrorMessage;

  /// `CharacterErrorCode.characterNotOwned` : régénération du lien de partage refusée (D141).
  ///
  /// In fr, this message translates to:
  /// **'Ce personnage est introuvable ou ne vous appartient plus.'**
  String get characterNotOwnedErrorMessage;

  /// `CharacterErrorCode.sessionExpired` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous.'**
  String get characterSessionExpiredErrorMessage;

  /// `CharacterErrorCode.armorAlreadyEquipped` : refus d'équiper une seconde armure (décision n° 37, `domain/armor_slot_rules.dart`), en ligne comme hors ligne. Vouvoiement, comme les autres messages de l'inventaire.
  ///
  /// In fr, this message translates to:
  /// **'Vous portez déjà une armure : déséquipez-la d\'abord pour en équiper une autre.'**
  String get characterArmorAlreadyEquippedErrorMessage;

  /// `CharacterErrorCode.shieldAlreadyEquipped` : refus d'équiper un second bouclier (décision n° 37), même formulation que `characterArmorAlreadyEquippedErrorMessage`.
  ///
  /// In fr, this message translates to:
  /// **'Vous portez déjà un bouclier : déséquipez-le d\'abord pour en équiper un autre.'**
  String get characterShieldAlreadyEquippedErrorMessage;

  /// `CharacterErrorCode.itemAlreadyInfused` : erreur serveur `inventory_item_already_infused` de la RPC `set_character_infused_item` (ticket Project #7 #375, lève D93).
  ///
  /// In fr, this message translates to:
  /// **'Cet objet porte déjà une autre infusion.'**
  String get characterItemAlreadyInfusedErrorMessage;

  /// `CharacterErrorCode.infusedItemsLimitReached` : erreur serveur `infused_items_limit_reached` de la RPC `set_character_infused_item`.
  ///
  /// In fr, this message translates to:
  /// **'Plafond d\'objets infusés atteint : retirez une infusion avant d\'en poser une nouvelle.'**
  String get characterInfusedItemsLimitReachedErrorMessage;

  /// `GroupErrorCode.accessDenied` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas accès à ce groupe.'**
  String get groupAccessDeniedErrorMessage;

  /// `GroupErrorCode.groupNotFound` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Groupe introuvable.'**
  String get groupNotFoundErrorMessage;

  /// `GroupErrorCode.sessionExpired` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous pour continuer.'**
  String get groupSessionExpiredErrorMessage;

  /// `GroupErrorCode.inviteCodeGenerationFailed` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de générer un nouveau code. Réessayez.'**
  String get groupInviteCodeGenerationFailedErrorMessage;

  /// `GroupErrorCode.combatActive` (refus serveur `combat_active`), texte par défaut quand l'action n'a pas de message dédié.
  ///
  /// In fr, this message translates to:
  /// **'Action impossible pendant un combat en cours. Termine d\'abord le combat.'**
  String get groupCombatActiveErrorMessage;

  /// `GroupErrorCode.mjAlreadyAssigned` (refus serveur `mj_already_assigned` de « Devenir MJ ») : personne n'est rétrogradé (décision de Matthias du 19/11/2026).
  ///
  /// In fr, this message translates to:
  /// **'Un autre membre est déjà MJ de ce groupe. Rien n\'a changé : il doit d\'abord quitter le groupe, ou tu peux l\'exclure depuis l\'onglet Membres.'**
  String get groupMjAlreadyAssignedErrorMessage;

  /// `GroupErrorCode.notGroupOwner` (refus serveur `not_group_owner`).
  ///
  /// In fr, this message translates to:
  /// **'Seul le créateur du groupe peut faire cela.'**
  String get groupNotGroupOwnerErrorMessage;

  /// `GroupErrorCode.notMember` (refus serveur `not_member`).
  ///
  /// In fr, this message translates to:
  /// **'Tu ne fais plus partie de ce groupe.'**
  String get groupNotMemberErrorMessage;

  /// `GroupErrorCode.transientConflict` (SQLSTATE `40P01` ou `40001`, transaction annulée sans effet).
  ///
  /// In fr, this message translates to:
  /// **'Le serveur était occupé : rien n\'a été modifié. Réessaie.'**
  String get groupTransientConflictErrorMessage;

  /// `GroupErrorCode.serverOutdated` (`PGRST202` : fonction serveur absente, migration DeepCore pas encore appliquée).
  ///
  /// In fr, this message translates to:
  /// **'Cette action n\'est pas encore disponible sur le serveur. Réessaie plus tard.'**
  String get groupServerOutdatedErrorMessage;

  /// Titre de la section « Devenir MJ » des paramètres du groupe (propriétaire qui joue un personnage).
  ///
  /// In fr, this message translates to:
  /// **'MAÎTRE DU JEU'**
  String get groupBecomeGameMasterSectionTitle;

  /// Explication sous le titre de la section « Devenir MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Pour lancer les combats dans l\'app, deviens-en le MJ : {characterName} quittera le groupe mais restera dans ta liste de personnages.'**
  String groupBecomeGameMasterExplain(String characterName);

  /// Bouton « Devenir MJ » des paramètres du groupe.
  ///
  /// In fr, this message translates to:
  /// **'Devenir MJ'**
  String get groupBecomeGameMasterAction;

  /// Libellé du bouton « Devenir MJ » pendant l'appel serveur (bouton bloqué).
  ///
  /// In fr, this message translates to:
  /// **'Passage en MJ…'**
  String get groupBecomeGameMasterInProgress;

  /// Indice sous le bouton « Devenir MJ » désactivé hors ligne (jamais mis en file d'attente).
  ///
  /// In fr, this message translates to:
  /// **'Indisponible hors ligne : cette action a besoin du serveur.'**
  String get groupBecomeGameMasterOffline;

  /// Titre de la confirmation « Devenir MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Devenir MJ de « {groupName} » ?'**
  String groupBecomeGameMasterConfirmTitle(String groupName);

  /// Corps de la confirmation « Devenir MJ » (redevenir joueur n'est pas prévu).
  ///
  /// In fr, this message translates to:
  /// **'{characterName} quittera ce groupe mais restera dans ta liste de personnages, avec toutes ses données. Tu deviendras MJ sans personnage et tu pourras lancer les combats. Impossible de revenir en arrière pour l\'instant.'**
  String groupBecomeGameMasterConfirmBody(String characterName);

  /// Bouton de confirmation « Devenir MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Devenir MJ'**
  String get groupBecomeGameMasterConfirmAction;

  /// Bouton d'annulation de la confirmation « Devenir MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get groupBecomeGameMasterCancel;

  /// Message après « Devenir MJ » réussi.
  ///
  /// In fr, this message translates to:
  /// **'Tu es maintenant MJ de ce groupe. Ton personnage reste dans ta liste.'**
  String get groupBecomeGameMasterSuccess;

  /// Refus serveur `combat_active` de « Devenir MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Impossible de devenir MJ pendant un combat en cours. Termine d\'abord le combat.'**
  String get groupBecomeGameMasterCombatActive;

  /// Échec non reconnu de « Devenir MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Impossible de devenir MJ. Réessaie.'**
  String get groupBecomeGameMasterGenericError;

  /// Bouton de la zone dangereuse des paramètres du groupe.
  ///
  /// In fr, this message translates to:
  /// **'Dissoudre le groupe'**
  String get groupSettingsDissolveAction;

  /// Légende sous « Dissoudre le groupe » (D228 : suppressions en cascade de DeepCore).
  ///
  /// In fr, this message translates to:
  /// **'Réservé au créateur du groupe. Retire tous les membres et supprime le butin commun, les carnets de notes des joueurs et l\'historique des combats ; les personnages et leurs données restent intacts.'**
  String get groupSettingsDissolveCaption;

  /// Titre de la feuille de dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Dissoudre le groupe'**
  String get groupDissolveSheetTitle;

  /// Introduction de l'avertissement de dissolution (bandeau d'alerte), suivie de la liste des suppressions (D228).
  ///
  /// In fr, this message translates to:
  /// **'Cette action est irréversible. Elle supprimera définitivement, pour tous les membres :'**
  String get groupDissolveWarningIntro;

  /// Élément de la liste des suppressions de la dissolution (`group_members`).
  ///
  /// In fr, this message translates to:
  /// **'le groupe et l\'accès de tous ses membres ;'**
  String get groupDissolveWarningItemAccess;

  /// Élément de la liste des suppressions de la dissolution (`group_treasure`).
  ///
  /// In fr, this message translates to:
  /// **'le butin commun ;'**
  String get groupDissolveWarningItemTreasure;

  /// Élément de la liste des suppressions de la dissolution (`group_notes`, `group_journal_entries`).
  ///
  /// In fr, this message translates to:
  /// **'les carnets de notes des joueurs pour ce groupe (onglet Notes, toutes les entrées du journal comprises) ;'**
  String get groupDissolveWarningItemNotes;

  /// Élément de la liste des suppressions de la dissolution (`combats`, `combat_participants`).
  ///
  /// In fr, this message translates to:
  /// **'l\'historique des combats du groupe.'**
  String get groupDissolveWarningItemCombats;

  /// Phrase finale de l'avertissement de dissolution : aucune table de personnages ne dépend de `groups`.
  ///
  /// In fr, this message translates to:
  /// **'Les personnages des joueurs restent intacts : ils gardent toutes leurs données.'**
  String get groupDissolveWarningCharactersKept;

  /// Bouton d'annulation de la feuille de dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get groupDissolveCancel;

  /// Passage à l'étape de confirmation de la feuille de dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get groupDissolveContinue;

  /// Libellé du champ de confirmation de la dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Retape le nom du groupe pour confirmer'**
  String get groupDissolveRetypeLabel;

  /// Indication du champ de confirmation de la dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Nom du groupe'**
  String get groupDissolveRetypeHint;

  /// Bouton final de la dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Dissoudre définitivement'**
  String get groupDissolveConfirm;

  /// Bouton final de la dissolution pendant l'appel serveur.
  ///
  /// In fr, this message translates to:
  /// **'Dissolution en cours…'**
  String get groupDissolveInProgress;

  /// Message après une dissolution réussie.
  ///
  /// In fr, this message translates to:
  /// **'Groupe dissous.'**
  String get groupDissolveSuccess;

  /// Échec non reconnu de la dissolution.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de dissoudre le groupe. Réessaie.'**
  String get groupDissolveGenericError;

  /// Dissolution refusée pendant un combat actif (garde cliente ou refus serveur `combat_active`, D224).
  ///
  /// In fr, this message translates to:
  /// **'Tu ne peux pas dissoudre le groupe pendant un combat en cours. Termine d\'abord le combat.'**
  String get groupDissolveBlockedByCombat;

  /// Préfixe du titre de la campagne associée au groupe (carte « Campagne » de l'écran Groupe, aperçu d'invitation), suivi du titre écrit par le MJ dans Grimoire, jamais traduit. Espace insécable avant les deux-points, espace finale conservée.
  ///
  /// In fr, this message translates to:
  /// **'Campagne : '**
  String get groupCampaignPrefix;

  /// En-tête repliable du résumé public de la campagne (carte « Campagne » de l'écran Groupe). Le résumé, écrit par le MJ, n'est jamais traduit.
  ///
  /// In fr, this message translates to:
  /// **'Résumé de la campagne'**
  String get groupCampaignSummaryToggle;

  /// État de chargement de l'aperçu d'invitation, sous le champ du code (écran « Rejoindre un groupe »).
  ///
  /// In fr, this message translates to:
  /// **'Recherche du groupe…'**
  String get groupInvitePreviewLoading;

  /// Bouton principal de l'écran « Rejoindre un groupe » tant que l'aperçu du groupe n'est pas affiché : le toucher charge l'aperçu, sans rejoindre (décision n° 34).
  ///
  /// In fr, this message translates to:
  /// **'Voir le groupe'**
  String get groupJoinSeeGroupAction;

  /// Bouton principal de l'écran « Rejoindre un groupe » une fois l'aperçu du groupe affiché : le toucher rejoint le groupe.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get groupJoinAction;

  /// Nombre de membres du groupe dans l'aperçu d'invitation (écran « Rejoindre un groupe »). `{count}` dans la branche `=1` (et non « 1 ») : en français, 0 relève aussi de cette branche et doit afficher « 0 membre ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{count} membre} other{{count} membres}}'**
  String groupInvitePreviewMemberCount(int count);

  /// Nombre de JOUEURS réels (RPC api_v1.my_groups_overview, champ players_count -- exclut le MJ et la ligne orpheline du propriétaire sans personnage) sous le nom d'un groupe, écran « Groupes — Liste » (`group_list_screen.dart::_GroupRow`, ticket Project #7 "Liste de groupe : portraits des membres au lieu des pastilles de couleur, MJ exclu"). `{count}` dans la branche `=1` (et non « 1 »), même convention que `groupInvitePreviewMemberCount` : en français, 0 relève aussi de cette branche et doit afficher « 0 joueur ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{count} joueur} other{{count} joueurs}}'**
  String groupListPlayersCount(int count);

  /// Titre de l'en-tête de l'écran « Rejoindre un groupe » (D233).
  ///
  /// In fr, this message translates to:
  /// **'REJOINDRE UN GROUPE'**
  String get groupJoinTitle;

  /// Texte d'introduction de l'écran « Rejoindre un groupe » (D233). Tutoiement.
  ///
  /// In fr, this message translates to:
  /// **'Demande le code d\'invitation à un membre du groupe, puis choisis le personnage qui rejoindra le groupe.'**
  String get groupJoinIntro;

  /// Libellé de section au-dessus du champ du code (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation'**
  String get groupJoinCodeLabel;

  /// Libellé de section au-dessus du choix du rôle (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Qui te représente dans ce groupe ?'**
  String get groupJoinRoleLabel;

  /// Aide sous « Qui te représente dans ce groupe ? » (correctif F01, D233). Le rôle cité doit reprendre exactement `groupJoinGameMasterRoleTitle`.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton personnage, ou sélectionne « MJ — sans personnage » si tu animes la partie sans fiche.'**
  String get groupJoinRoleHelp;

  /// Titre de la feuille de choix du rôle (écrans « Rejoindre un groupe » et « Créer un groupe »).
  ///
  /// In fr, this message translates to:
  /// **'Choisir ton rôle'**
  String get groupJoinRolePickerTitle;

  /// Rôle « MJ sans personnage » : tuile du rôle choisi et ligne de la feuille de choix (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'MJ — sans personnage'**
  String get groupJoinGameMasterRoleTitle;

  /// Sous-titre du rôle « MJ — sans personnage » (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Suit le groupe sans fiche de personnage.'**
  String get groupJoinGameMasterRoleSubtitle;

  /// Liste de personnages vide : tuile du rôle et feuille de choix (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Tu n\'as pas encore de personnage à rattacher.'**
  String get groupJoinNoCharacter;

  /// Tuile du rôle tant que rien n'est choisi ni chargé (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Choisir un personnage ou un rôle'**
  String get groupJoinChooseRolePlaceholder;

  /// Relance du chargement des personnages dans la feuille de choix du rôle (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get groupJoinCharactersRetryButton;

  /// Message après un rattachement réussi (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Groupe rejoint !'**
  String get groupJoinSuccess;

  /// Voile affiché pendant le rattachement au groupe (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Rattachement au groupe…'**
  String get groupJoinInProgress;

  /// Code invalide, à l'aperçu ou au rattachement : texte d'aide sous le champ du code (écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Ce code d\'invitation n\'est pas valide.'**
  String get groupJoinInvalidCodeError;

  /// Échec non reconnu ou réseau, à l'aperçu ou au rattachement : bandeau en tête d'écran (écran « Rejoindre un groupe », D233). Tutoiement.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de rejoindre ce groupe. Réessaie.'**
  String get groupJoinGenericError;

  /// Rattachement refusé : le personnage est déjà dans ce groupe (bandeau, écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Ce personnage est déjà membre de ce groupe.'**
  String get groupJoinAlreadyInGroupError;

  /// Rattachement en MJ refusé : le groupe a déjà un MJ sans personnage (bandeau, écran « Rejoindre un groupe », D233).
  ///
  /// In fr, this message translates to:
  /// **'Ce groupe a déjà un MJ sans personnage.'**
  String get groupJoinGameMasterAlreadyAssignedError;

  /// Texte du lien « Exclure » en pied de la carte d'un membre, à partir de la taille de texte ×1,4 (onglet Membres, D232). Le lecteur d'écran lit `groupMemberRemoveLabel`.
  ///
  /// In fr, this message translates to:
  /// **'Exclure'**
  String get groupMemberRemoveAction;

  /// Libellé du lecteur d'écran et info-bulle de la commande qui exclut un membre du groupe (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'Exclure {name}'**
  String groupMemberRemoveLabel(String name);

  /// Libellé du lecteur d'écran de la commande « Exclure » désactivée pendant l'exclusion du membre (onglet Membres, D232). Nom en tête : évite « de Eldrin ».
  ///
  /// In fr, this message translates to:
  /// **'{name} : exclusion en cours'**
  String groupMemberRemoveInProgress(String name);

  /// Message après l'exclusion d'un membre par le propriétaire (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'{name} a été exclu du groupe.'**
  String groupMemberRemovedSuccess(String name);

  /// Échec non reconnu de l'exclusion d'un membre (onglet Membres, D232). Tutoiement.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'exclure ce membre. Réessaie.'**
  String get groupMemberRemoveGenericError;

  /// Titre de la boîte de confirmation de l'exclusion d'un membre (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'Exclure {name} du groupe ?'**
  String groupMemberRemoveConfirmTitle(String name);

  /// Texte de la boîte de confirmation de l'exclusion d'un membre avec personnage (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'Son personnage garde toutes ses données, mais quitte immédiatement le groupe.'**
  String get groupMemberRemoveConfirmBodyCharacter;

  /// Texte de la boîte de confirmation de l'exclusion d'un MJ sans personnage (onglet Membres, D232). Jamais le texte du membre orphelin.
  ///
  /// In fr, this message translates to:
  /// **'Il/elle quitte immédiatement le groupe.'**
  String get groupMemberRemoveConfirmBodyGameMaster;

  /// Texte de la boîte de confirmation de l'exclusion d'un membre orphelin, dont le personnage a été supprimé (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'Son personnage a déjà été supprimé ; il/elle quitte immédiatement le groupe.'**
  String get groupMemberRemoveConfirmBodyAwaitingCharacter;

  /// Bouton de confirmation de la boîte d'exclusion d'un membre (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'Exclure'**
  String get groupMemberRemoveConfirmAction;

  /// Bouton d'annulation de la boîte d'exclusion d'un membre (onglet Membres, D232).
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get groupMemberRemoveCancel;

  /// `CharacterCreationErrorCode.accessDenied` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas accès à cette action.'**
  String get creationAccessDeniedErrorMessage;

  /// `CharacterCreationErrorCode.sessionExpiredCreate` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous pour créer un personnage.'**
  String get creationSessionExpiredCreateErrorMessage;

  /// `CharacterCreationErrorCode.sessionExpiredEdit` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous puis réessayez.'**
  String get creationSessionExpiredEditErrorMessage;

  /// `CharacterCreationErrorCode.sessionExpiredImport` (D141).
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Reconnectez-vous pour importer un personnage.'**
  String get creationSessionExpiredImportErrorMessage;

  /// Titre de la feuille en lecture seule listant tous les états d'un membre (V3-5).
  ///
  /// In fr, this message translates to:
  /// **'États de {name}'**
  String memberConditionsSheetTitle(String name);

  /// Indication d'accessibilité (hint) de la pastille « +N » d'une carte membre (V3-5).
  ///
  /// In fr, this message translates to:
  /// **'Ouvre la liste des états'**
  String get conditionsMoreChipHint;

  /// État vide de la feuille des états d'un membre (V3-5).
  ///
  /// In fr, this message translates to:
  /// **'Aucun état actif.'**
  String get memberConditionsSheetEmpty;

  /// `CharacterErrorCode.detailNotCachedOffline` (`domain/character_failure.dart`) — fiche ouverte hors ligne sans copie en cache (V5-5), à garder cohérent avec `SupabaseCharacterRepository.fetchCharacterDetail`.
  ///
  /// In fr, this message translates to:
  /// **'Cette fiche n\'a jamais été ouverte sur cet appareil. Elle sera disponible hors ligne après une première ouverture en ligne.'**
  String get characterDetailNotCachedOfflineMessage;

  /// Titre de la feuille listant les alertes de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Alertes de synchro'**
  String get syncAlertsSheetTitle;

  /// Texte d'introduction de la feuille des alertes de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Ces messages signalent des modifications faites hors ligne qui ont été écrasées ou abandonnées.'**
  String get syncAlertsSheetIntro;

  /// Bouton qui écarte toutes les alertes de synchronisation (affiché à partir de 2 alertes).
  ///
  /// In fr, this message translates to:
  /// **'TOUT ÉCARTER'**
  String get syncAlertsDismissAll;

  /// Bouton qui écarte une alerte de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Écarter'**
  String get syncAlertsDismiss;

  /// Libellé d'accessibilité du bouton « Écarter » d'une alerte (nom du personnage complet).
  ///
  /// In fr, this message translates to:
  /// **'Écarter l\'alerte : {name}'**
  String syncAlertsDismissSemantics(String name);

  /// Message du SnackBar après avoir écarté une alerte.
  ///
  /// In fr, this message translates to:
  /// **'Alerte écartée'**
  String get syncAlertsDismissedSnack;

  /// Message du SnackBar après « Tout écarter ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 alerte écartée} other{{count} alertes écartées}}'**
  String syncAlertsDismissedAllSnack(int count);

  /// Annonce d'accessibilité après avoir écarté une alerte.
  ///
  /// In fr, this message translates to:
  /// **'Alerte écartée. Annuler disponible.'**
  String get syncAlertsDismissedAnnouncement;

  /// Annonce d'accessibilité après « Tout écarter ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 alerte écartée. Annuler disponible.} other{{count} alertes écartées. Annuler disponible.}}'**
  String syncAlertsDismissedAllAnnouncement(int count);

  /// Titre de l'état vide de la feuille des alertes de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte de synchronisation.'**
  String get syncAlertsEmptyTitle;

  /// Texte de l'état vide de la feuille des alertes de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Les conflits et les modifications non envoyées apparaîtront ici.'**
  String get syncAlertsEmptyBody;

  /// Erreur de lecture de la liste locale des alertes de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'afficher les alertes.'**
  String get syncAlertsLoadError;

  /// Type d'alerte : conflit entre une modification hors ligne et le serveur.
  ///
  /// In fr, this message translates to:
  /// **'Modification concurrente'**
  String get syncAlertsKindConflict;

  /// Type d'alerte : modification hors ligne abandonnée.
  ///
  /// In fr, this message translates to:
  /// **'Modification non envoyée'**
  String get syncAlertsKindAbandon;

  /// Ligne d'une alerte dont le personnage n'est plus dans la liste chargée.
  ///
  /// In fr, this message translates to:
  /// **'Ce personnage n\'est plus dans ta liste (supprimé ou devenu inaccessible). Cette alerte n\'a plus d\'objet.'**
  String get syncAlertsOrphan;

  /// Libellé du bandeau de synchro quand des alertes existent.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 alerte de synchronisation} other{{count} alertes de synchronisation}}'**
  String syncAlertsBannerCount(int count);

  /// Seconde ligne du bandeau d'alertes de synchronisation (ouvre la feuille).
  ///
  /// In fr, this message translates to:
  /// **'Voir les alertes'**
  String get syncAlertsBannerAction;

  /// Libellé d'accessibilité (région live à l'apparition) du bandeau d'alertes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 alerte de synchronisation. Ouvrir la liste.} other{{count} alertes de synchronisation. Ouvrir la liste.}}'**
  String syncAlertsBannerSemantics(int count);

  /// Ligne du Profil qui ouvre la feuille des alertes de synchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Alertes de synchronisation'**
  String get syncAlertsProfileRowLabel;

  /// Sous-libellé de la ligne du Profil quand il n'y a aucune alerte.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get syncAlertsProfileRowNone;

  /// Libellé d'accessibilité de la ligne du Profil quand il y a des alertes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Alertes de synchronisation : 1 alerte. Ouvrir la liste.} other{Alertes de synchronisation : {count} alertes. Ouvrir la liste.}}'**
  String syncAlertsProfileRowSemantics(int count);

  /// SnackBar affiché après le désarchivage d'un personnage depuis la fiche (V5-6), sans action Annuler.
  ///
  /// In fr, this message translates to:
  /// **'{name} désarchivé'**
  String characterDetailUnarchivedSnackBarMessage(String name);

  /// Pastille « Épopée » d'un don proposé au choix (faveur épique) — informative, le don reste choisissable.
  ///
  /// In fr, this message translates to:
  /// **'Épopée'**
  String get featTagEpic;

  /// Pastille « Campagne » d'un don issu d'un supplément de campagne — informative, le don reste choisissable.
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get featTagCampaign;

  /// Tuile « Arme » de l'étape 1 du formulaire d'objet personnalisé, et valeur de la ligne « Type ».
  ///
  /// In fr, this message translates to:
  /// **'Arme'**
  String get customItemTypeWeaponTitle;

  /// Sous-titre de la tuile « Arme » (étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Dégâts, type de dégâts, bonus magique'**
  String get customItemTypeWeaponSubtitle;

  /// Tuile « Objet magique ou autre » de l'étape 1, et valeur de la ligne « Type ».
  ///
  /// In fr, this message translates to:
  /// **'Objet magique ou autre'**
  String get customItemTypeOtherTitle;

  /// Sous-titre de la tuile « Objet magique ou autre » (étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Nom, poids, harmonisation'**
  String get customItemTypeOtherSubtitle;

  /// Ligne de rappel du type choisi, au-dessus du formulaire (étape 2).
  ///
  /// In fr, this message translates to:
  /// **'Type : {kind}'**
  String customItemTypeLine(String kind);

  /// Bouton qui ramène à l'étape 1 sans perdre les champs saisis.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get customItemChangeTypeButton;

  /// Libellé d'accessibilité du bouton « Changer ».
  ///
  /// In fr, this message translates to:
  /// **'Changer le type d\'objet'**
  String get customItemChangeTypeSemantics;

  /// Type de dégâts « acide » (valeur stockée : acide).
  ///
  /// In fr, this message translates to:
  /// **'Acide'**
  String get customItemDamageTypeAcid;

  /// Type de dégâts « feu » (valeur stockée : feu).
  ///
  /// In fr, this message translates to:
  /// **'Feu'**
  String get customItemDamageTypeFire;

  /// Type de dégâts « foudre » (valeur stockée : foudre).
  ///
  /// In fr, this message translates to:
  /// **'Foudre'**
  String get customItemDamageTypeLightning;

  /// Type de dégâts « froid » (valeur stockée : froid).
  ///
  /// In fr, this message translates to:
  /// **'Froid'**
  String get customItemDamageTypeCold;

  /// Type de dégâts « force » (valeur stockée : force).
  ///
  /// In fr, this message translates to:
  /// **'Force'**
  String get customItemDamageTypeForce;

  /// Type de dégâts « nécrotique » (valeur stockée : nécrotique).
  ///
  /// In fr, this message translates to:
  /// **'Nécrotique'**
  String get customItemDamageTypeNecrotic;

  /// Type de dégâts « poison » (valeur stockée : poison).
  ///
  /// In fr, this message translates to:
  /// **'Poison'**
  String get customItemDamageTypePoison;

  /// Type de dégâts « psychique » (valeur stockée : psychique).
  ///
  /// In fr, this message translates to:
  /// **'Psychique'**
  String get customItemDamageTypePsychic;

  /// Type de dégâts « radiant » (valeur stockée : radiant).
  ///
  /// In fr, this message translates to:
  /// **'Radiant'**
  String get customItemDamageTypeRadiant;

  /// Type de dégâts « tonnerre » (valeur stockée : tonnerre).
  ///
  /// In fr, this message translates to:
  /// **'Tonnerre'**
  String get customItemDamageTypeThunder;

  /// Libellé de section de la catégorie d'une arme personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie d\'arme'**
  String get customItemWeaponCategorySectionLabel;

  /// Catégorie d'arme « courante » (valeur stockée : courante).
  ///
  /// In fr, this message translates to:
  /// **'Courante'**
  String get customItemWeaponCategoryCommon;

  /// Catégorie d'arme « de guerre » (valeur stockée : guerre).
  ///
  /// In fr, this message translates to:
  /// **'De guerre'**
  String get customItemWeaponCategoryMartial;

  /// Aide sous la catégorie d'arme.
  ///
  /// In fr, this message translates to:
  /// **'Non renseignée : la maîtrise de l\'arme ne sera pas évaluée.'**
  String get customItemWeaponCategoryHint;

  /// Libellé de section de la portée d'une arme personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'Portée'**
  String get customItemWeaponRangeSectionLabel;

  /// Portée « corps à corps » (valeur stockée : melee).
  ///
  /// In fr, this message translates to:
  /// **'Corps à corps'**
  String get customItemWeaponRangeMelee;

  /// Portée « distance » (valeur stockée : distance).
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get customItemWeaponRangeRanged;

  /// Aide sous la portée de l'arme.
  ///
  /// In fr, this message translates to:
  /// **'Non renseignée : traitée comme une arme de corps à corps (Force).'**
  String get customItemWeaponRangeHint;

  /// En-tête de la section repliable du formulaire d'objet personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Options avancées'**
  String get customItemAdvancedTitle;

  /// Libellé de section du bonus magique (+1 à +3).
  ///
  /// In fr, this message translates to:
  /// **'Bonus magique'**
  String get customItemMagicBonusSectionLabel;

  /// Segment « aucun bonus magique ».
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get customItemMagicBonusNone;

  /// Libellé de section du poids d'un objet personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Poids (kg par unité)'**
  String get customItemWeightSectionLabel;

  /// Exemple dans le champ poids.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 1,5'**
  String get customItemWeightHint;

  /// Erreur inline du champ poids.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un poids entre 0 et 9 999,99 kg.'**
  String get customItemWeightError;

  /// Erreur inline du champ nom trop long.
  ///
  /// In fr, this message translates to:
  /// **'{max} caractères au plus.'**
  String customItemNameTooLongError(int max);

  /// Interrupteur d'harmonisation requise d'un objet personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Nécessite une harmonisation'**
  String get customItemRequiresAttunementLabel;

  /// Interrupteur qui crée l'objet déjà harmonisé.
  ///
  /// In fr, this message translates to:
  /// **'Harmoniser maintenant'**
  String get customItemAttuneNowLabel;

  /// Légende de « Harmoniser maintenant » désactivé (plafond atteint).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Vous avez déjà 1 objet harmonisé. Cet objet sera créé non harmonisé ; vous pourrez l\'harmoniser plus tard.} other{Vous avez déjà {count} objets harmonisés. Cet objet sera créé non harmonisé ; vous pourrez l\'harmoniser plus tard.}}'**
  String customItemAttunementCapCaption(int count);

  /// Ligne au-dessus du pied du formulaire listant les champs requis manquants.
  ///
  /// In fr, this message translates to:
  /// **'Il manque : {fields}'**
  String customItemMissingLine(String fields);

  /// Champ requis manquant : le nom.
  ///
  /// In fr, this message translates to:
  /// **'nom'**
  String get customItemMissingName;

  /// Champ requis manquant : le type de dégâts.
  ///
  /// In fr, this message translates to:
  /// **'type de dégâts'**
  String get customItemMissingDamageType;

  /// Libellé d'accessibilité de la pastille de bonus magique.
  ///
  /// In fr, this message translates to:
  /// **'Bonus magique +{bonus}'**
  String magicBonusBadgeSemantics(int bonus);

  /// Sous-titre d'une carte d'arme personnalisée avec type de dégâts.
  ///
  /// In fr, this message translates to:
  /// **'Arme · {damageType} · x{quantity}'**
  String inventoryCardSubtitleWeaponWithType(String damageType, int quantity);

  /// Sous-titre d'une carte d'arme personnalisée sans type de dégâts.
  ///
  /// In fr, this message translates to:
  /// **'Arme · x{quantity}'**
  String inventoryCardSubtitleWeapon(int quantity);

  /// Sémantique de l'icône « harmonisation requise » d'une carte d'objet.
  ///
  /// In fr, this message translates to:
  /// **'harmonisation requise, objet non harmonisé'**
  String get inventoryCardAttunementPendingSemantics;

  /// Ligne « Type » du panneau Infos d'un objet personnalisé enrichi.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get itemInfoPanelTypeLabel;

  /// Ligne « Bonus magique » du panneau Infos.
  ///
  /// In fr, this message translates to:
  /// **'Bonus magique'**
  String get itemInfoPanelMagicBonusLabel;

  /// Ligne « Harmonisation » du panneau Infos d'un objet personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation'**
  String get itemInfoPanelAttunementLabel;

  /// Harmonisation requise (valeur de la ligne).
  ///
  /// In fr, this message translates to:
  /// **'Requise'**
  String get itemInfoPanelAttunementRequiredValue;

  /// Harmonisation requise et réalisée.
  ///
  /// In fr, this message translates to:
  /// **'Requise · harmonisé'**
  String get itemInfoPanelAttunementAttunedValue;

  /// Harmonisation requise mais non réalisée.
  ///
  /// In fr, this message translates to:
  /// **'Requise · non harmonisé'**
  String get itemInfoPanelAttunementPendingValue;

  /// Légende quand le bonus magique est suspendu faute d'harmonisation.
  ///
  /// In fr, this message translates to:
  /// **'Bonus magique inactif tant que l\'objet n\'est pas harmonisé.'**
  String get itemInfoPanelMagicBonusInactiveLegend;

  /// Ligne « Catégorie d'arme » du panneau Infos d'une arme personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie d\'arme'**
  String get itemInfoPanelWeaponCategoryLabel;

  /// Valeur de la ligne Attaque d'une arme à bonus magique actif.
  ///
  /// In fr, this message translates to:
  /// **'{bonus} (dont +{magic} magique)'**
  String itemInfoPanelAttackValueWithMagic(String bonus, int magic);

  /// Légende quand la catégorie d'une arme personnalisée est absente.
  ///
  /// In fr, this message translates to:
  /// **'Maîtrise non évaluée : la catégorie de l\'arme n\'est pas renseignée, aucun bonus de maîtrise n\'est ajouté.'**
  String get itemInfoPanelProficiencyUnknownLegend;

  /// Légende quand la portée d'une arme personnalisée est absente (corps à corps par défaut).
  ///
  /// In fr, this message translates to:
  /// **'Portée non précisée : le modificateur de Force est utilisé.'**
  String get itemInfoPanelRangeUnspecifiedLegend;

  /// Mention discrète sous une arme personnalisée sans catégorie.
  ///
  /// In fr, this message translates to:
  /// **'Maîtrise non évaluée'**
  String get characterEquippedWeaponsCardProficiencyUnknown;

  /// Tuile « Armure » de l'étape 1 du formulaire d'objet personnalisé, et valeur de la ligne « Type ».
  ///
  /// In fr, this message translates to:
  /// **'Armure'**
  String get customItemTypeArmorTitle;

  /// Sous-titre de la tuile « Armure » (étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Catégorie, CA de base, bonus magique'**
  String get customItemTypeArmorSubtitle;

  /// Tuile « Bouclier » de l'étape 1, et valeur de la ligne « Type ».
  ///
  /// In fr, this message translates to:
  /// **'Bouclier'**
  String get customItemTypeShieldTitle;

  /// Sous-titre de la tuile « Bouclier » (étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Bonus de CA, bonus magique'**
  String get customItemTypeShieldSubtitle;

  /// Tuile « Consommable » de l'étape 1 du formulaire d'objet personnalisé, et valeur de la ligne « Type » (ticket Project #7 "Icônes par catégorie d'objet + catégories manquantes", 11/12/2026).
  ///
  /// In fr, this message translates to:
  /// **'Consommable'**
  String get customItemTypeConsumableTitle;

  /// Sous-titre de la tuile « Consommable » (étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Nom, poids, quantité'**
  String get customItemTypeConsumableSubtitle;

  /// Tuile « Trésor » de l'étape 1 du formulaire d'objet personnalisé, et valeur de la ligne « Type » (même ticket que customItemTypeConsumableTitle).
  ///
  /// In fr, this message translates to:
  /// **'Trésor'**
  String get customItemTypeTreasureTitle;

  /// Sous-titre de la tuile « Trésor » (étape 1).
  ///
  /// In fr, this message translates to:
  /// **'Nom, poids, prix'**
  String get customItemTypeTreasureSubtitle;

  /// Libellé de section de la catégorie d'une armure personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie d\'armure'**
  String get customItemArmorCategorySectionLabel;

  /// Catégorie d'armure « légère » (valeur stockée : legere).
  ///
  /// In fr, this message translates to:
  /// **'Légère'**
  String get customItemArmorCategoryLight;

  /// Catégorie d'armure « intermédiaire » (valeur stockée : intermediaire).
  ///
  /// In fr, this message translates to:
  /// **'Intermédiaire'**
  String get customItemArmorCategoryMedium;

  /// Catégorie d'armure « lourde » (valeur stockée : lourde).
  ///
  /// In fr, this message translates to:
  /// **'Lourde'**
  String get customItemArmorCategoryHeavy;

  /// Libellé de section de la CA de base d'une armure personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'CA de base'**
  String get customItemArmorClassSectionLabel;

  /// Exemple dans le champ CA de base.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 14'**
  String get customItemArmorClassHint;

  /// Légende sous le champ CA de base : une aide, jamais une limite.
  ///
  /// In fr, this message translates to:
  /// **'Légère 11-12, intermédiaire 12-15, lourde 14-18 (indicatif : vous pouvez saisir une autre valeur).'**
  String get customItemArmorClassLegend;

  /// Erreur inline du champ CA de base d'une armure.
  ///
  /// In fr, this message translates to:
  /// **'Entrez une CA entre 1 et 30.'**
  String get customItemArmorClassError;

  /// Ligne en lecture seule du bonus de Dextérité selon la catégorie d'armure.
  ///
  /// In fr, this message translates to:
  /// **'Bonus de Dextérité : {value}'**
  String customItemArmorDexLine(String value);

  /// Valeur du bonus de Dextérité d'une armure légère.
  ///
  /// In fr, this message translates to:
  /// **'illimité'**
  String get customItemArmorDexUnlimited;

  /// Valeur du bonus de Dextérité d'une armure intermédiaire.
  ///
  /// In fr, this message translates to:
  /// **'plafonné à +2'**
  String get customItemArmorDexCapped;

  /// Valeur du bonus de Dextérité d'une armure lourde.
  ///
  /// In fr, this message translates to:
  /// **'aucun'**
  String get customItemArmorDexNone;

  /// Libellé de section du bonus de CA d'un bouclier personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Bonus de CA'**
  String get customItemShieldBonusSectionLabel;

  /// Exemple dans le champ bonus de CA du bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 2'**
  String get customItemShieldBonusHint;

  /// Légende sous le champ bonus de CA du bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Un bouclier standard donne +2 à la CA.'**
  String get customItemShieldBonusLegend;

  /// Erreur inline du champ bonus de CA du bouclier.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un bonus entre 1 et 5.'**
  String get customItemShieldBonusError;

  /// Champ requis manquant : la CA de base d'une armure.
  ///
  /// In fr, this message translates to:
  /// **'CA de base'**
  String get customItemMissingArmorClass;

  /// Champ requis manquant : le bonus de CA d'un bouclier.
  ///
  /// In fr, this message translates to:
  /// **'bonus de CA'**
  String get customItemMissingShieldBonus;

  /// Sous-titre d'une carte d'armure personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'{category, select, legere{Armure légère} intermediaire{Armure intermédiaire} lourde{Armure lourde} other{Armure}} · CA {armorClass} · x{quantity}'**
  String inventoryCardSubtitleArmor(
    String category,
    int armorClass,
    int quantity,
  );

  /// Sous-titre d'une carte de bouclier personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Bouclier · +{bonus} CA · x{quantity}'**
  String inventoryCardSubtitleShield(int bonus, int quantity);

  /// Ligne « Bonus de CA » du panneau Infos d'un bouclier personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Bonus de CA'**
  String get itemInfoPanelShieldBonusLabel;

  /// Ligne « Catégorie d'armure » du panneau Infos d'une armure personnalisée.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie d\'armure'**
  String get itemInfoPanelArmorCategoryLabel;

  /// Titre de la feuille d'édition d'un objet personnalisé typé (P7 PR 4).
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'objet'**
  String get customItemEditTitle;

  /// Titre de la feuille d'enrichissement d'un ancien objet personnalisé sans type (P7 PR 4).
  ///
  /// In fr, this message translates to:
  /// **'Enrichir l\'objet'**
  String get customItemEnrichTitle;

  /// Bouton de validation de la feuille d'édition/enrichissement d'un objet personnalisé (à la place de « Ajouter »).
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get customItemSaveButton;

  /// Confirmation affichée après la modification d'un objet personnalisé.
  ///
  /// In fr, this message translates to:
  /// **'Objet mis à jour'**
  String get customItemUpdatedSnackbar;

  /// Action « Modifier » de la sheet d'actions d'un objet personnalisé typé.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get itemActionSheetEditLabel;

  /// Action « Enrichir » de la sheet d'actions d'un ancien objet personnalisé sans type.
  ///
  /// In fr, this message translates to:
  /// **'Enrichir'**
  String get itemActionSheetEnrichLabel;

  /// Message affiché quand on tente de changer le type d'un objet personnalisé équipé (la CA et les emplacements d'armes dépendent du type).
  ///
  /// In fr, this message translates to:
  /// **'Déséquipez l\'objet avant de changer son type'**
  String get customItemKindChangeBlockedEquipped;

  /// Sémantique de la tuile du type actuel de l'objet à l'étape « Type d'objet » de l'édition.
  ///
  /// In fr, this message translates to:
  /// **'Type actuel'**
  String get customItemKindCurrentSemantics;

  /// Libellé court de la forme compacte de `UpdateSuggestedBanner` (affichée pendant une alerte de synchronisation), à côté du bouton de mise à jour.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version'**
  String get updateBannerCompactMessage;

  /// Sémantique (bouton unique) de la forme compacte de `UpdateSuggestedBanner`.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle version disponible. Ouvrir la page de mise à jour.'**
  String get updateBannerCompactSemantics;

  /// Libellé de la ligne « Rituel » du panneau « Infos » d'un sort.
  ///
  /// In fr, this message translates to:
  /// **'Rituel'**
  String get spellInfoPanelRitualLabel;

  /// Valeur de la ligne « Rituel » : le +10 min est un libellé fixe, castingTime n'est jamais modifié.
  ///
  /// In fr, this message translates to:
  /// **'Oui · +10 min d\'incantation'**
  String get spellInfoPanelRitualValue;

  /// Libellé de la ligne « Déclencheur » du panneau « Infos » d'un sort (ticket Project #7, sorts à réaction avec un déclencheur documenté, ex. Bouclier, Contresort).
  ///
  /// In fr, this message translates to:
  /// **'Déclencheur'**
  String get spellInfoPanelReactionTriggerLabel;

  /// Libellé de la ligne « Déclencheur » du panneau d'information d'un sort à l'étape 6/9 de l'assistant de création — même libellé que `spellInfoPanelReactionTriggerLabel`, clé séparée tant que ce panneau n'est pas unifié avec celui de la fiche personnage.
  ///
  /// In fr, this message translates to:
  /// **'Déclencheur'**
  String get spellOptionInfoSheetReactionTriggerLabel;

  /// Fiche d'un objet du butin de groupe (décision 91) : libellé de la ligne Provenance.
  ///
  /// In fr, this message translates to:
  /// **'Provenance'**
  String get groupTreasureItemSourceLabel;

  /// Fiche d'un objet du butin : valeur de Provenance pour un objet du catalogue.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get groupTreasureItemSourceCatalog;

  /// Fiche d'un objet du butin : libellé de la ligne Quantité.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get groupTreasureItemQuantityLabel;

  /// Fiche d'un objet du butin : valeur de la ligne Quantité.
  ///
  /// In fr, this message translates to:
  /// **'×{quantity}'**
  String groupTreasureItemQuantityValue(int quantity);

  /// Butin de groupe : bouton S'attribuer (fiche d'un objet, sheet de quantité, sheet de monnaie).
  ///
  /// In fr, this message translates to:
  /// **'S\'attribuer'**
  String get groupTreasureClaimButton;

  /// Titre de la sheet de quantité de l'attribution d'un objet du butin.
  ///
  /// In fr, this message translates to:
  /// **'S\'attribuer {itemName}'**
  String groupTreasureClaimSheetTitle(String itemName);

  /// Fiche d'un objet du butin : légende sous S'attribuer désactivé (MJ sans personnage).
  ///
  /// In fr, this message translates to:
  /// **'Il te faut un personnage dans ce groupe pour t\'attribuer un objet.'**
  String get groupTreasureClaimNoCharacterCaption;

  /// Fiche d'un objet du butin : bouton destructif de retrait.
  ///
  /// In fr, this message translates to:
  /// **'Retirer du butin'**
  String get groupTreasureRemoveButton;

  /// Titre du dialogue de confirmation du retrait d'un objet du butin.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {itemName} du butin ?'**
  String groupTreasureRemoveConfirmTitle(String itemName);

  /// Texte du dialogue de confirmation du retrait d'un objet du butin.
  ///
  /// In fr, this message translates to:
  /// **'{quantity, plural, =1{L\'objet disparaît du butin pour tout le groupe.} other{Les {quantity} exemplaires disparaissent du butin pour tout le groupe.}} Cette action est définitive.'**
  String groupTreasureRemoveConfirmBody(int quantity);

  /// Snackbar après le retrait d'un objet du butin.
  ///
  /// In fr, this message translates to:
  /// **'{itemName} retiré du butin.'**
  String groupTreasureRemovedSnack(String itemName);

  /// Snackbar après la modification d'un objet du butin.
  ///
  /// In fr, this message translates to:
  /// **'Objet modifié.'**
  String get groupTreasureUpdatedSnack;

  /// Titre de la sheet de quantité d'un objet du catalogue du butin (Modifier).
  ///
  /// In fr, this message translates to:
  /// **'Quantité de {itemName}'**
  String groupTreasureQuantitySheetTitle(String itemName);

  /// Lien « Fixer un prix » de la fiche d'un objet du butin (tutoiement, spec du prix d'un objet modifiable) — ouvre l'éditeur de prix pertinent (rejoue l'action Modifier).
  ///
  /// In fr, this message translates to:
  /// **'Fixe un prix'**
  String get groupTreasureItemPriceSetLink;

  /// Lien « Retirer la surcharge » (tutoiement) de la section Prix de la sheet de quantité d'un objet du catalogue du butin — visible seulement si une surcharge existe déjà, aucune confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la surcharge'**
  String get groupTreasureItemPriceOverrideRemoveLink;

  /// Snackbar après le lien « Retirer la surcharge » d'un objet du catalogue du butin.
  ///
  /// In fr, this message translates to:
  /// **'Prix réinitialisé.'**
  String get groupTreasureItemPriceOverrideRemovedSnack;

  /// Butin modifié entre-temps par un autre membre : rien n'a été écrit, le butin est rechargé.
  ///
  /// In fr, this message translates to:
  /// **'Un autre membre vient de modifier ou d\'attribuer cet objet. Vérifie et recommence.'**
  String get groupTreasureStaleError;

  /// Snackbar d'une écriture du butin impossible faute de réseau.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion : le butin n\'a pas été modifié. Réessaie une fois connecté.'**
  String get groupTreasureOfflineError;

  /// Bandeau de l'onglet Butin et légende de la fiche d'un objet hors connexion (actions désactivées).
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion : le butin est en lecture seule jusqu\'au retour du réseau.'**
  String get groupTreasureOfflineBanner;

  /// Fiche d'un objet du catalogue du butin : erreur de lecture de la description.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la description.'**
  String get groupTreasureDetailsLoadError;

  /// Bandeau de l'onglet Butin pour un MJ sans personnage.
  ///
  /// In fr, this message translates to:
  /// **'En tant que MJ sans personnage, tu peux gérer le butin commun mais pas t\'attribuer une part — seuls les membres avec un personnage le peuvent.'**
  String get groupTreasureGameMasterBanner;

  /// Onglet Butin : titre de la section monnaie.
  ///
  /// In fr, this message translates to:
  /// **'MONNAIE COMMUNE'**
  String get groupTreasureCurrencySectionLabel;

  /// Onglet Butin : bouton qui ouvre la sheet S'attribuer de la monnaie.
  ///
  /// In fr, this message translates to:
  /// **'Répartir vers mon inventaire'**
  String get groupTreasureSplitCurrencyButton;

  /// Onglet Butin : titre de la section objets.
  ///
  /// In fr, this message translates to:
  /// **'OBJETS EN ATTENTE'**
  String get groupTreasureItemsSectionLabel;

  /// Onglet Butin : état vide de la liste d'objets.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet en attente.'**
  String get groupTreasureEmptyItems;

  /// Onglet Butin : erreur de chargement.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le butin commun. Réessaie.'**
  String get groupTreasureLoadError;

  /// Snackbar après un ajout d'objets ou un changement de monnaie du butin.
  ///
  /// In fr, this message translates to:
  /// **'Butin mis à jour.'**
  String get groupTreasureSavedSnack;

  /// Snackbar d'une écriture du butin en échec (cause inconnue).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour le butin. Réessaie.'**
  String get groupTreasureWriteError;

  /// Snackbar après l'attribution d'un objet du butin.
  ///
  /// In fr, this message translates to:
  /// **'Objet ajouté à ton inventaire.'**
  String get groupTreasureClaimedItemSnack;

  /// Snackbar d'une attribution d'objet en échec (cause inconnue).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de t\'attribuer cet objet. Réessaie.'**
  String get groupTreasureClaimItemError;

  /// Snackbar après Répartir vers mon inventaire réussi.
  ///
  /// In fr, this message translates to:
  /// **'Monnaie récupérée.'**
  String get groupTreasureCurrencyClaimedSnack;

  /// Snackbar quand aucune pièce n'a pu être récupérée (butin modifié entre-temps).
  ///
  /// In fr, this message translates to:
  /// **'Un autre membre vient de modifier le butin. Réessaie.'**
  String get groupTreasureCurrencyClaimFailed;

  /// Snackbar d'une récupération de monnaie partielle.
  ///
  /// In fr, this message translates to:
  /// **'Butin modifié entretemps : {currencies} non récupérées, le reste a été ajouté à ton inventaire.'**
  String groupTreasureCurrencyClaimPartial(String currencies);

  /// Titre de la sheet Répartir vers mon inventaire.
  ///
  /// In fr, this message translates to:
  /// **'S\'attribuer de la monnaie'**
  String get groupTreasureClaimCurrencySheetTitle;

  /// Sheet S'attribuer de la monnaie : bouton Annuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get groupTreasureClaimCurrencyCancelButton;

  /// Sheet S'attribuer de la monnaie : solde disponible sous un champ.
  ///
  /// In fr, this message translates to:
  /// **'/ {max}'**
  String groupTreasureClaimCurrencyMaxHint(int max);

  /// Écran Groupe : bouton Réessayer de l'état d'erreur des onglets (détail du groupe, Butin, Notes).
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get groupErrorStateRetryButton;

  /// Libellé d'accessibilité (`Semantics.label`) du bouton rond `_ViewCharactersButton` de `group_list_screen.dart` (inversion accueil Groupes/Personnages, ticket Project #7 du 08/12/2026), qui navigue vers `/characters`.
  ///
  /// In fr, this message translates to:
  /// **'Voir mes personnages'**
  String get groupListViewCharactersButtonLabel;

  /// Libellé d'accessibilité du bouton rond flottant « dé libre » (`free_dice_roll_button.dart`), posé au-dessus de la barre d'onglets de la fiche personnage, de l'écran de groupe et de la vue partagée en lecture seule — ouvre `showFreeDiceRollSheet`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer un dé'**
  String get freeDiceRollButtonLabel;

  /// Titre de la feuille de configuration du dé libre (`free_dice_roll_sheet.dart`), affiché en majuscules par `DiceSheetHeaderBar`.
  ///
  /// In fr, this message translates to:
  /// **'Lancer un dé'**
  String get freeDiceRollSheetTitle;

  /// Libellé visible et d'accessibilité (conteneur `Semantics`) du sélecteur de type de dé (grille de 7 tuiles d4 à d100).
  ///
  /// In fr, this message translates to:
  /// **'Type de dé'**
  String get freeDiceRollSheetDiceTypeGroupLabel;

  /// Libellé d'accessibilité d'une tuile du sélecteur de type de dé.
  ///
  /// In fr, this message translates to:
  /// **'dé à {sides} faces'**
  String freeDiceRollSheetDieOptionLabel(int sides);

  /// Libellé visible au-dessus du `StepperCounter` de nombre de dés.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de dés'**
  String get freeDiceRollSheetCountGroupLabel;

  /// Libellé d'accessibilité du bouton « - » du `StepperCounter` de nombre de dés.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer le nombre de dés'**
  String get freeDiceRollSheetCountDecrementLabel;

  /// Libellé d'accessibilité du bouton « + » du `StepperCounter` de nombre de dés.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter le nombre de dés'**
  String get freeDiceRollSheetCountIncrementLabel;

  /// Mention statique non interactive qui remplace le `StepperCounter` de nombre de dés quand le d100 est sélectionné (toujours un seul jet, voir `DamageRollSpec`).
  ///
  /// In fr, this message translates to:
  /// **'1 jet (d100 = 2d10)'**
  String get freeDiceRollSheetD100CountNote;

  /// Libellé visible au-dessus du composeur de modificateur (-20 à +20).
  ///
  /// In fr, this message translates to:
  /// **'Modificateur'**
  String get freeDiceRollSheetModifierGroupLabel;

  /// Libellé d'accessibilité du bouton « - » du composeur de modificateur.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer le modificateur'**
  String get freeDiceRollSheetModifierDecrementLabel;

  /// Libellé d'accessibilité du bouton « + » du composeur de modificateur.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter le modificateur'**
  String get freeDiceRollSheetModifierIncrementLabel;

  /// Bouton d'action (pied fixe) de la feuille de configuration du dé libre : ferme la feuille et ouvre `showDamageRollSheet` avec le dé/nombre/modificateur choisis.
  ///
  /// In fr, this message translates to:
  /// **'Lancer'**
  String get freeDiceRollSheetRollButton;

  /// Ligne sous la formule d'un jet de dégâts dont le total brut était négatif, ramené à 0 (`damage_roll_sheet.dart`, ticket #378). Jamais affichée pour le lancer libre.
  ///
  /// In fr, this message translates to:
  /// **'Les dégâts ne descendent jamais sous 0.'**
  String get damageRollSheetFloorNote;

  /// Libellé sémantique du groupe de puces de montant rapide (1/5/8/10/20) de la feuille PV (`hp_adjustment_sheet.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Montants rapides'**
  String get hpAdjustmentSheetQuickAmountsLabel;

  /// Libellé sémantique d'une puce de montant rapide de la feuille PV : un appui remplace le montant saisi.
  ///
  /// In fr, this message translates to:
  /// **'Montant {amount}'**
  String hpAdjustmentSheetQuickAmountLabel(int amount);

  /// Aperçu de la feuille PV quand le montant vaut 0, suivi de « · Max 9999 ».
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un montant'**
  String get hpAdjustmentSheetPreviewEmpty;

  /// Aperçu de la feuille PV, partie « départ » : PV actuels, suivis du résultat (`hpAdjustmentSheetPreviewHpAfter`) dans une autre couleur.
  ///
  /// In fr, this message translates to:
  /// **'{hp} PV'**
  String hpAdjustmentSheetPreviewHpBefore(int hp);

  /// Aperçu de la feuille PV, partie « résultat » : PV après les dégâts ou les soins.
  ///
  /// In fr, this message translates to:
  /// **'→ {hp} PV'**
  String hpAdjustmentSheetPreviewHpAfter(int hp);

  /// Aperçu de la feuille PV, note après « · » : les dégâts emportent tous les PV temporaires puis des PV. Un lecteur d'écran lit à la place `hpAdjustmentSheetPreviewTempAbsorbed`, plus complet.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{le PV temporaire part d\'abord} other{les {count} PV temporaires partent d\'abord}}'**
  String hpAdjustmentSheetPreviewTempLostFirst(int count);

  /// Aperçu de la feuille PV quand des dégâts ne changent pas les PV (absorbés par les PV temporaires, ou déjà à 0).
  ///
  /// In fr, this message translates to:
  /// **'{hp} PV (inchangés)'**
  String hpAdjustmentSheetPreviewUnchanged(int hp);

  /// Aperçu de la feuille PV : soins alors que les PV sont déjà au maximum.
  ///
  /// In fr, this message translates to:
  /// **'{hp} PV (déjà au maximum)'**
  String hpAdjustmentSheetPreviewAlreadyMax(int hp);

  /// Aperçu de la feuille PV, note après « · » : PV temporaires consommés par des dégâts entièrement absorbés. Lu aussi par un lecteur d'écran dès que des PV temporaires sont consommés.
  ///
  /// In fr, this message translates to:
  /// **'{absorbed, plural, =1{1 PV temporaire absorbé} other{{absorbed} PV temporaires absorbés}} ({from} → {to})'**
  String hpAdjustmentSheetPreviewTempAbsorbed(int absorbed, int from, int to);

  /// Aperçu de la feuille PV, note après « · » : soins plafonnés au maximum de PV.
  ///
  /// In fr, this message translates to:
  /// **'Maximum atteint ({max})'**
  String hpAdjustmentSheetPreviewMaxReached(int max);

  /// Aperçu de la feuille PV en mode PV temporaires, partie « départ » : PV temporaires actuels, suivis du résultat (`hpAdjustmentSheetPreviewTempAfter`) dans une autre couleur.
  ///
  /// In fr, this message translates to:
  /// **'PV temporaires : {temp}'**
  String hpAdjustmentSheetPreviewTempBefore(int temp);

  /// Aperçu de la feuille PV en mode PV temporaires, partie « résultat » : le nouveau montant remplace l'actuel.
  ///
  /// In fr, this message translates to:
  /// **'→ {temp}'**
  String hpAdjustmentSheetPreviewTempAfter(int temp);

  /// Aperçu de la feuille PV en mode PV temporaires quand le montant saisi ne dépasse pas l'actuel.
  ///
  /// In fr, this message translates to:
  /// **'PV temporaires : {temp} (inchangés)'**
  String hpAdjustmentSheetPreviewTempUnchanged(int temp);

  /// Seconde ligne de l'aperçu de la feuille PV : explique pourquoi « Ajouter » est désactivé (montant inférieur ou égal aux PV temporaires actuels).
  ///
  /// In fr, this message translates to:
  /// **'Les PV temporaires ne se cumulent pas : vous gardez le total le plus élevé.'**
  String get hpAdjustmentSheetPreviewTempNoStack;

  /// Libellé sémantique de l'aperçu de la feuille PV quand les PV actuels changent.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu : {current} points de vie, deviendront {next}'**
  String hpAdjustmentSheetPreviewSemantics(int current, int next);

  /// Libellé sémantique de l'aperçu de la feuille PV quand les PV temporaires changent.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu : {current} points de vie temporaires, deviendront {next}'**
  String hpAdjustmentSheetPreviewTempSemantics(int current, int next);

  /// Libellé sémantique de l'aperçu de la feuille PV quand rien ne change (texte de l'aperçu repris tel quel).
  ///
  /// In fr, this message translates to:
  /// **'Aperçu : {text}'**
  String hpAdjustmentSheetPreviewSemanticsGeneric(String text);

  /// Suite de la ligne d'aperçu du lancer libre, après la notation (ex. « 2d6 + 3 »). Les bornes peuvent être négatives (pas de plancher pour le lancer libre).
  ///
  /// In fr, this message translates to:
  /// **' — résultat entre {min} et {max}'**
  String freeDiceRollSheetRangeSuffix(int min, int max);

  /// Libellé sémantique de la ligne d'aperçu du lancer libre.
  ///
  /// In fr, this message translates to:
  /// **'Résultat entre {min} et {max}'**
  String freeDiceRollSheetRangeSemantics(int min, int max);

  /// Texte d'aide du repos court (`rest_sheet.dart`), sous la bascule, quand au moins un pool de dés de vie est connu.
  ///
  /// In fr, this message translates to:
  /// **'Recharge les aptitudes de classe, dons et traits raciaux qui se récupèrent au repos court. Vous pouvez dépenser des dés de vie pour regagner des PV.'**
  String get restSheetShortHelpText;

  /// Texte d'aide du repos court quand aucun pool de dés de vie n'est connu (aucune dépense possible : la phrase sur les dés de vie est retirée pour rester vraie).
  ///
  /// In fr, this message translates to:
  /// **'Recharge les aptitudes de classe, dons et traits raciaux qui se récupèrent au repos court.'**
  String get restSheetShortHelpTextWithoutHitDice;

  /// Phrase ajoutée à l'aide du repos court pour un personnage qui a des niveaux d'Occultiste.
  ///
  /// In fr, this message translates to:
  /// **'Vos emplacements de magie de pacte sont aussi rechargés.'**
  String get restSheetShortHelpPactSuffix;

  /// Libellé sémantique (bouton) d'une ligne de la carte « Armes équipées » qui ouvre la feuille de jet d'attaque (ticket #378). Suivi des dégâts, propriétés et portée.
  ///
  /// In fr, this message translates to:
  /// **'Jet d\'attaque : {name}, {attackBonus}'**
  String characterEquippedWeaponsCardAttackRollSemantics(
    String name,
    String attackBonus,
  );

  /// Infobulle et libellé d'accessibilité de la tuile d'une ligne d'arme : ouvre le panneau d'infos en lecture seule.
  ///
  /// In fr, this message translates to:
  /// **'Détails : {name}'**
  String characterEquippedWeaponsCardDetailsTooltip(String name);

  /// Feuille de jet d'attaque d'arme (`weapon_attack_sheet.dart`) : libellé de la ligne du bonus total.
  ///
  /// In fr, this message translates to:
  /// **'Bonus d\'attaque'**
  String get weaponAttackSheetAttackBonusLabel;

  /// Segment du détail du bonus d'attaque : caractéristique Force retenue.
  ///
  /// In fr, this message translates to:
  /// **'Force {modifier}'**
  String weaponAttackSheetDetailStrength(String modifier);

  /// Segment du détail du bonus d'attaque : caractéristique Dextérité retenue.
  ///
  /// In fr, this message translates to:
  /// **'Dextérité {modifier}'**
  String weaponAttackSheetDetailDexterity(String modifier);

  /// Segment du détail du bonus d'attaque : Dextérité retenue grâce à la propriété finesse.
  ///
  /// In fr, this message translates to:
  /// **'Dextérité {modifier} (finesse)'**
  String weaponAttackSheetDetailDexterityFinesse(String modifier);

  /// Segment du détail du bonus d'attaque : Dextérité retenue grâce aux Arts martiaux du Moine.
  ///
  /// In fr, this message translates to:
  /// **'Dextérité {modifier} (arts martiaux)'**
  String weaponAttackSheetDetailDexterityMartialArts(String modifier);

  /// Segment du détail du bonus d'attaque : bonus de maîtrise appliqué.
  ///
  /// In fr, this message translates to:
  /// **'maîtrise {modifier}'**
  String weaponAttackSheetDetailProficiency(String modifier);

  /// Segment du détail du bonus d'attaque : bonus magique de l'arme.
  ///
  /// In fr, this message translates to:
  /// **'magique {modifier}'**
  String weaponAttackSheetDetailMagic(String modifier);

  /// Segment du détail du bonus d'attaque : infusion d'Artificier posée sur l'arme.
  ///
  /// In fr, this message translates to:
  /// **'{name} {modifier}'**
  String weaponAttackSheetDetailInfusion(String name, String modifier);

  /// Segment du détail du bonus d'attaque : style de combat Archerie.
  ///
  /// In fr, this message translates to:
  /// **'Archerie {modifier}'**
  String weaponAttackSheetDetailArchery(String modifier);

  /// Feuille de jet d'attaque : bonus magique d'une arme qui requiert une harmonisation non faite.
  ///
  /// In fr, this message translates to:
  /// **'Bonus magique {bonus} inactif : harmonisation requise'**
  String weaponAttackSheetMagicSuspended(String bonus);

  /// Titre des rappels de désavantage (simple texte, le mode reste choisi par le joueur).
  ///
  /// In fr, this message translates to:
  /// **'À prendre en compte'**
  String get weaponAttackSheetRemindersTitle;

  /// Rappel de désavantage (2014) : arme lourde, personnage de taille P seulement.
  ///
  /// In fr, this message translates to:
  /// **'Arme lourde : désavantage pour une créature de taille P.'**
  String get weaponAttackSheetReminderHeavy;

  /// Rappel de désavantage (2024) : arme lourde de corps à corps avec une Force inférieure à 13.
  ///
  /// In fr, this message translates to:
  /// **'Arme lourde et Force inférieure à 13 : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderHeavyLowStrength;

  /// Rappel de désavantage (2024) : arme lourde à distance avec une Dextérité inférieure à 13.
  ///
  /// In fr, this message translates to:
  /// **'Arme lourde et Dextérité inférieure à 13 : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderHeavyLowDexterity;

  /// Rappel de désavantage (2014 seulement) : bouclier équipé non maîtrisé.
  ///
  /// In fr, this message translates to:
  /// **'Bouclier non maîtrisé : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderNonProficientShield;

  /// Rappel de désavantage : armure portée non maîtrisée.
  ///
  /// In fr, this message translates to:
  /// **'Armure non maîtrisée : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderNonProficientArmor;

  /// Rappel de désavantage : état empoisonné actif.
  ///
  /// In fr, this message translates to:
  /// **'Empoisonné : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderPoisoned;

  /// Rappel de désavantage : état à terre actif.
  ///
  /// In fr, this message translates to:
  /// **'À terre : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderProne;

  /// Rappel de désavantage : état aveuglé actif.
  ///
  /// In fr, this message translates to:
  /// **'Aveuglé : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderBlinded;

  /// Rappel de désavantage : état entravé actif.
  ///
  /// In fr, this message translates to:
  /// **'Entravé : désavantage aux jets d\'attaque.'**
  String get weaponAttackSheetReminderRestrained;

  /// Rappel de désavantage : état effrayé actif.
  ///
  /// In fr, this message translates to:
  /// **'Effrayé : désavantage tant que la source de votre peur est visible.'**
  String get weaponAttackSheetReminderFrightened;

  /// Rappel de désavantage : arme à distance ou lancée.
  ///
  /// In fr, this message translates to:
  /// **'Au-delà de la portée normale : désavantage.'**
  String get weaponAttackSheetReminderBeyondRange;

  /// Rappel de désavantage : arme à distance ou lancée.
  ///
  /// In fr, this message translates to:
  /// **'Un ennemi à 1,5 m ou moins, qui vous voit et n\'est pas neutralisé : désavantage aux attaques à distance (y compris lancées).'**
  String get weaponAttackSheetReminderEnemyNearby;

  /// Sous le résultat d'un jet d'attaque hors 20/1 naturel : la CA de la cible est inconnue, jamais « touché »/« raté ».
  ///
  /// In fr, this message translates to:
  /// **'À comparer à la CA de la cible'**
  String get weaponAttackSheetCompareAc;

  /// Bandeau d'un 20 naturel (dé gardé) sur un jet d'attaque.
  ///
  /// In fr, this message translates to:
  /// **'COUP CRITIQUE'**
  String get weaponAttackSheetCriticalTitle;

  /// Texte sous le bandeau « COUP CRITIQUE ».
  ///
  /// In fr, this message translates to:
  /// **'Touche automatiquement, quelle que soit la CA.'**
  String get weaponAttackSheetCriticalBody;

  /// Bandeau d'un 1 naturel (dé gardé) sur un jet d'attaque.
  ///
  /// In fr, this message translates to:
  /// **'ÉCHEC AUTOMATIQUE'**
  String get weaponAttackSheetFumbleTitle;

  /// Texte sous le bandeau « ÉCHEC AUTOMATIQUE ».
  ///
  /// In fr, this message translates to:
  /// **'L\'attaque rate, quelle que soit la CA.'**
  String get weaponAttackSheetFumbleBody;

  /// Annonce lecteur d'écran d'un jet d'attaque.
  ///
  /// In fr, this message translates to:
  /// **'Attaque : d20 {kept}, {modifier}, total {total}'**
  String weaponAttackSheetSemanticsResult(int kept, String modifier, int total);

  /// Fin de l'annonce d'un jet d'attaque hors 20/1 naturel.
  ///
  /// In fr, this message translates to:
  /// **'à comparer à la CA de la cible'**
  String get weaponAttackSheetSemanticsCompare;

  /// Fin de l'annonce d'un jet d'attaque sur un 20 naturel.
  ///
  /// In fr, this message translates to:
  /// **'coup critique, touche automatiquement'**
  String get weaponAttackSheetSemanticsCritical;

  /// Fin de l'annonce d'un jet d'attaque sur un 1 naturel.
  ///
  /// In fr, this message translates to:
  /// **'échec automatique'**
  String get weaponAttackSheetSemanticsFumble;

  /// Titre du bloc dégâts de la feuille de jet d'attaque.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts'**
  String get weaponAttackSheetDamageTitle;

  /// Bascule d'une arme polyvalente : dé à deux mains.
  ///
  /// In fr, this message translates to:
  /// **'À deux mains (corps à corps)'**
  String get weaponAttackSheetTwoHandedTitle;

  /// Sous-titre de la bascule « À deux mains ».
  ///
  /// In fr, this message translates to:
  /// **'Dégâts {versatile} au lieu de {base}'**
  String weaponAttackSheetTwoHandedSubtitle(String versatile, String base);

  /// Raison affichée sous la bascule « À deux mains » désactivée.
  ///
  /// In fr, this message translates to:
  /// **'Impossible : un bouclier est équipé.'**
  String get weaponAttackSheetTwoHandedShield;

  /// Bascule d'une arme de corps à corps légère : attaque bonus de la main secondaire.
  ///
  /// In fr, this message translates to:
  /// **'Attaque bonus (main secondaire)'**
  String get weaponAttackSheetOffHandTitle;

  /// Sous-titre de la bascule main secondaire, sans le style Combat à deux armes.
  ///
  /// In fr, this message translates to:
  /// **'Sans modificateur de caractéristique positif'**
  String get weaponAttackSheetOffHandSubtitle;

  /// Sous-titre de la bascule main secondaire avec le style Combat à deux armes.
  ///
  /// In fr, this message translates to:
  /// **'Combat à deux armes : modificateur conservé'**
  String get weaponAttackSheetOffHandTwoWeaponSubtitle;

  /// Bascule du critique (cochée automatiquement sur un 20 naturel, décochable).
  ///
  /// In fr, this message translates to:
  /// **'Critique : dés de dégâts doublés'**
  String get weaponAttackSheetCriticalToggleTitle;

  /// Sous-titre de la bascule Critique sur un 20 naturel.
  ///
  /// In fr, this message translates to:
  /// **'Activé par le 20 naturel'**
  String get weaponAttackSheetCriticalToggleAuto;

  /// Sous-titre de la bascule Critique hors 20 naturel.
  ///
  /// In fr, this message translates to:
  /// **'Pour un critique sur 19-20, une cible paralysée ou inconsciente à 1,5 m…'**
  String get weaponAttackSheetCriticalToggleManual;

  /// Formule de dégâts au critique.
  ///
  /// In fr, this message translates to:
  /// **'{formula} (dés doublés)'**
  String weaponAttackSheetDiceDoubled(String formula);

  /// Formule de dégâts fixes (Sarbacane).
  ///
  /// In fr, this message translates to:
  /// **'{formula} (fixes, aucun dé à lancer)'**
  String weaponAttackSheetFixedDamage(String formula);

  /// Mention sous des dégâts fixes sur un 20 naturel.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts fixes : non doublés au critique.'**
  String get weaponAttackSheetFixedNotDoubled;

  /// Mention discrète sous la formule de dégâts.
  ///
  /// In fr, this message translates to:
  /// **'Bonus non inclus (Attaque sournoise, Châtiment divin, Rage…) : ajoutez-les vous-même.'**
  String get weaponAttackSheetExtraBonusNote;

  /// Suite de la mention des bonus non inclus quand le critique est actif.
  ///
  /// In fr, this message translates to:
  /// **'Au critique, leurs dés sont aussi doublés.'**
  String get weaponAttackSheetExtraBonusCriticalNote;

  /// Filet : texte affiché à la place du bloc dégâts (attaque seule).
  ///
  /// In fr, this message translates to:
  /// **'Pas de jet de dégâts. Si l\'attaque touche, une créature de taille G ou inférieure est entravée.'**
  String get weaponAttackSheetNetNote;

  /// Bouton principal du pied de la feuille d'attaque quand le critique est actif (sinon « Lancer les dégâts »).
  ///
  /// In fr, this message translates to:
  /// **'Dégâts critiques'**
  String get weaponAttackSheetCriticalDamageButton;

  /// Titre de la feuille de dégâts empilée (mis en majuscules par la feuille).
  ///
  /// In fr, this message translates to:
  /// **'Dégâts — {weapon}'**
  String weaponAttackSheetDamageSheetTitle(String weapon);

  /// Titre de la feuille de dégâts empilée au critique.
  ///
  /// In fr, this message translates to:
  /// **'Dégâts critiques — {weapon}'**
  String weaponAttackSheetCriticalDamageSheetTitle(String weapon);

  /// Ligne de prérequis d'harmonisation (feuille d'action d'objet, tuile de la feuille de repos) — ticket #379.
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation : {prerequisite}'**
  String attunementPrerequisiteLabel(String prerequisite);

  /// Ligne d'harmonisation d'un objet sans prérequis (feuille d'action d'objet).
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation requise'**
  String get attunementRequiredLabel;

  /// Suffixe de la ligne d'harmonisation quand le prérequis n'est pas vérifiable par l'app (espace initiale comprise).
  ///
  /// In fr, this message translates to:
  /// **' · à vérifier avec votre MJ'**
  String get attunementGmCheckSuffix;

  /// Disjonction de deux termes de prérequis d'harmonisation.
  ///
  /// In fr, this message translates to:
  /// **'{first} ou {second}'**
  String attunementPrerequisiteJoin(String first, String second);

  /// Terme de prérequis « lanceur de sorts ».
  ///
  /// In fr, this message translates to:
  /// **'lanceur de sorts'**
  String get attunementPrerequisiteSpellcaster;

  /// Terme de prérequis « déjà harmonisé à l'objet X ».
  ///
  /// In fr, this message translates to:
  /// **'harmonisation à l\'objet {item}'**
  String attunementPrerequisiteAttunedToItem(String item);

  /// Terme de prérequis de classe dont le nom est inconnu.
  ///
  /// In fr, this message translates to:
  /// **'une classe précise'**
  String get attunementPrerequisiteSomeClass;

  /// Terme de prérequis d'espèce dont le nom est inconnu.
  ///
  /// In fr, this message translates to:
  /// **'une espèce précise'**
  String get attunementPrerequisiteSomeSpecies;

  /// Terme de prérequis d'objet dont le nom est inconnu.
  ///
  /// In fr, this message translates to:
  /// **'un objet précis'**
  String get attunementPrerequisiteSomeItem;

  /// Terme de prérequis d'alignement (aucun objet du catalogue ne l'utilise aujourd'hui).
  ///
  /// In fr, this message translates to:
  /// **'un alignement précis'**
  String get attunementPrerequisiteAlignment;

  /// Terme de prérequis d'un type inconnu de cette version.
  ///
  /// In fr, this message translates to:
  /// **'une condition particulière'**
  String get attunementPrerequisiteOther;

  /// Raison de blocage : doublon du même objet du catalogue.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes déjà harmonisé à un autre exemplaire de cet objet.'**
  String get attunementBlockedDuplicateMessage;

  /// Raison de blocage : prérequis non rempli.
  ///
  /// In fr, this message translates to:
  /// **'Prérequis non rempli : {prerequisite}.'**
  String attunementBlockedPrerequisiteMessage(String prerequisite);

  /// Explication sous une action d'harmonisation désactivée (plafond atteint).
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes harmonisé à {count} objets sur {cap}. Rompez une harmonisation pour en libérer une.'**
  String attunementBlockedCapMessage(int count, int cap);

  /// Avertissement non bloquant : prérequis non vérifiable par l'app.
  ///
  /// In fr, this message translates to:
  /// **'Prérequis à vérifier avec votre MJ : {prerequisite}.'**
  String attunementGmCheckWarning(String prerequisite);

  /// Avertissement non bloquant : objet personnalisé portant le nom d'un objet déjà harmonisé.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes déjà harmonisé à un objet nommé « {name} ». Vérifiez avec votre MJ qu\'il s\'agit d\'un objet différent.'**
  String attunementSameNameWarning(String name);

  /// Action de la feuille d'objet / lien du panneau Infos : ouvre la feuille de repos avec cet objet présélectionné.
  ///
  /// In fr, this message translates to:
  /// **'S\'harmoniser pendant un repos'**
  String get attunementDuringRestLabel;

  /// Texte de fin de l'action désactivée (doublon).
  ///
  /// In fr, this message translates to:
  /// **'Déjà harmonisé'**
  String get attunementAlreadyAttunedTrailing;

  /// Texte de fin de l'action désactivée (prérequis).
  ///
  /// In fr, this message translates to:
  /// **'Prérequis non rempli'**
  String get attunementRequirementNotMetTrailing;

  /// Action de la feuille d'objet / lien du panneau Infos.
  ///
  /// In fr, this message translates to:
  /// **'Rompre l\'harmonisation'**
  String get attunementEndLabel;

  /// SnackBar (avec Annuler) après la rupture d'une harmonisation.
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation à {name} rompue.'**
  String attunementEndedMessage(String name);

  /// Annonce sémantique du SnackBar de rupture.
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation à {name} rompue. Bouton Annuler disponible.'**
  String attunementEndedAnnouncement(String name);

  /// Bandeau d'alerte de la feuille d'objet pour une harmonisation invalide.
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation invalide : le prérequis « {prerequisite} » n\'est plus rempli. Les bonus de l\'objet sont suspendus ; rompez l\'harmonisation pour libérer l\'emplacement.'**
  String attunementInvalidBanner(String prerequisite);

  /// Ajouté au texte de confirmation « Retirer » d'un objet harmonisé.
  ///
  /// In fr, this message translates to:
  /// **'Votre harmonisation à cet objet sera rompue.'**
  String get attunementRemoveEndsNotice;

  /// SnackBar : objet harmonisé (repos, objet personnalisé).
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation à {name} effectuée.'**
  String attunementItemAttunedMessage(String name);

  /// Libellé lu de l'icône d'alerte d'une harmonisation invalide (carte du Sac).
  ///
  /// In fr, this message translates to:
  /// **'harmonisation invalide, bonus suspendus'**
  String get attunementInvalidCardSemantics;

  /// Ligne sous le sous-titre d'une carte du Sac (harmonisation invalide).
  ///
  /// In fr, this message translates to:
  /// **'Harmonisation invalide · bonus suspendus'**
  String get attunementInvalidCardLabel;

  /// Pastille/étiquette d'un objet porté dont l'harmonisation est invalide (équipement porté, cercle Accessoire).
  ///
  /// In fr, this message translates to:
  /// **'INVALIDE'**
  String get attunementInvalidPill;

  /// Libellé lu de la tuile HARMONISÉS de l'onglet Équipement.
  ///
  /// In fr, this message translates to:
  /// **'{invalid, plural, =0{Objets harmonisés : {count} sur {cap}} =1{Objets harmonisés : {count} sur {cap}, dont 1 invalide} other{Objets harmonisés : {count} sur {cap}, dont {invalid} invalides}}'**
  String attunementSummarySemantics(int count, int cap, int invalid);

  /// Bandeau d'alerte des onglets Équipement et Sac (harmonisations invalides).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Une harmonisation n\'est plus valide : ses bonus sont suspendus.} other{{count} harmonisations ne sont plus valides : leurs bonus sont suspendus.}}'**
  String attunementInvalidSummaryBanner(int count);

  /// Action du bandeau d'harmonisation invalide (un seul objet).
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'objet'**
  String get attunementInvalidViewItem;

  /// En-tête de la section d'harmonisation de la feuille de repos.
  ///
  /// In fr, this message translates to:
  /// **'HARMONISATION'**
  String get restSheetAttunementTitle;

  /// Compteur de la section d'harmonisation de la feuille de repos.
  ///
  /// In fr, this message translates to:
  /// **'Objets harmonisés : {count} / {cap}'**
  String restSheetAttunementCount(int count, int cap);

  /// Aide de la section d'harmonisation de la feuille de repos.
  ///
  /// In fr, this message translates to:
  /// **'Passez ce repos au contact d\'un objet pour vous y harmoniser. Un seul objet par repos.'**
  String get restSheetAttunementHelp;

  /// Première tuile (par défaut) du choix d'objet à harmoniser.
  ///
  /// In fr, this message translates to:
  /// **'Aucun objet'**
  String get restSheetAttunementNoItem;

  /// Titre de la liste des objets non harmonisables à ce repos.
  ///
  /// In fr, this message translates to:
  /// **'Non disponibles à ce repos :'**
  String get restSheetAttunementUnavailableTitle;

  /// Section d'harmonisation de la feuille de repos quand le plafond est atteint.
  ///
  /// In fr, this message translates to:
  /// **'Limite atteinte ({count} / {cap}). Rompez une harmonisation depuis la fiche de l\'objet pour en libérer une.'**
  String restSheetAttunementCapReached(int count, int cap);

  /// Titre de la confirmation « Marquer comme mort » (affichée si au moins un objet est harmonisé).
  ///
  /// In fr, this message translates to:
  /// **'Marquer {name} comme mort ?'**
  String characterDeathConfirmationTitle(String name);

  /// Corps de la confirmation « Marquer comme mort ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Son harmonisation à {items} sera rompue.} other{Ses harmonisations à {count} objets ({items}) seront rompues.}}'**
  String characterDeathConfirmationBody(int count, String items);

  /// Corps de la confirmation « Marquer comme mort » depuis la liste quand les noms des objets n'ont pas pu être lus.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Son harmonisation sera rompue.} other{Ses {count} harmonisations seront rompues.}}'**
  String characterDeathConfirmationBodyWithoutNames(int count);

  /// Bascule du choix d'objet d'une infusion qui requiert l'harmonisation.
  ///
  /// In fr, this message translates to:
  /// **'S\'harmoniser maintenant'**
  String get infusionAttuneNowLabel;

  /// Aide sous la bascule « S'harmoniser maintenant » du choix d'objet d'infusion.
  ///
  /// In fr, this message translates to:
  /// **'Cette infusion demande une harmonisation. Sinon, vous pourrez vous y harmoniser plus tard pendant un repos.'**
  String get infusionAttuneNowHelp;

  /// Texte de fin d'une infusion posée sur un objet harmonisé (Gérer mes infusions).
  ///
  /// In fr, this message translates to:
  /// **'{item} · harmonisation active'**
  String infusionManagementSheetAttunedItem(String item);

  /// Bascule du choix d'objet de l'infusion « Réplique d'objet magique » (ticket #379).
  ///
  /// In fr, this message translates to:
  /// **'Cette réplique requiert l\'harmonisation'**
  String get infusionReplicaRequiresAttunementLabel;

  /// `CharacterErrorCode.infusionAttunementNotConfigurable` : erreur serveur `infusion_attunement_not_configurable` de la RPC `set_character_infused_item`.
  ///
  /// In fr, this message translates to:
  /// **'Seule une réplique d\'objet magique peut requérir l\'harmonisation.'**
  String get characterInfusionAttunementNotConfigurableErrorMessage;

  /// Mention d'un sort inné racial lancé à un niveau supérieur à son niveau de base (racial_innate_spells.cast_at_spell_level, ex. Représailles infernales du Tieffelin 2014), panneau « Infos » du sort.
  ///
  /// In fr, this message translates to:
  /// **'Lancé comme un sort de niveau {level}'**
  String innateSpellCastAtLevelNote(int level);

  /// Mention d'un sort inné racial lançable aussi avec un emplacement (Legs fiélon 2024), panneau « Infos » du sort.
  ///
  /// In fr, this message translates to:
  /// **'Peut aussi se lancer avec un emplacement de niveau {level} ou plus'**
  String innateSpellSlotRouteNote(int level);

  /// Ligne « Sauvegarde » raciale d'un sort à la fois inné et de classe (plusieurs lignes) : ability est un libellé français de caractéristique, dc le DD.
  ///
  /// In fr, this message translates to:
  /// **'{ability} · DD {dc} (sort inné)'**
  String innateSpellSaveValueRacial(String ability, int dc);

  /// Valeur de la ligne « Sauvegarde » d'un sort inné racial quand la caractéristique d'incantation raciale n'est pas encore choisie (Tieffelin 2024).
  ///
  /// In fr, this message translates to:
  /// **'Caractéristique à choisir'**
  String get innateSpellAbilityPendingValue;

  /// Bandeau de l'onglet « Sorts » d'un personnage 2024 qui n'a pas encore choisi la caractéristique d'incantation de ses sorts innés raciaux.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la caractéristique d\'incantation de vos sorts innés raciaux.'**
  String get racialSpellcastingAbilityBannerMessage;

  /// Bouton du bandeau de choix de la caractéristique d'incantation raciale (onglet « Sorts »).
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get racialSpellcastingAbilityChooseButton;

  /// Titre de la sheet de choix de la caractéristique d'incantation des sorts innés raciaux.
  ///
  /// In fr, this message translates to:
  /// **'Caractéristique d\'incantation'**
  String get racialSpellcastingAbilitySheetTitle;

  /// Sous-titre de la sheet de choix de la caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Utilisée pour le DD et l\'attaque de vos sorts innés raciaux.'**
  String get racialSpellcastingAbilitySheetSubtitle;

  /// Bouton de validation de la sheet de choix de la caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get racialSpellcastingAbilityConfirmButton;

  /// Bouton d'annulation de la sheet de choix de la caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get racialSpellcastingAbilityCancelButton;

  /// Option Intelligence du choix de caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Intelligence'**
  String get racialSpellcastingAbilityInt;

  /// Option Sagesse du choix de caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Sagesse'**
  String get racialSpellcastingAbilityWis;

  /// Option Charisme du choix de caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Charisme'**
  String get racialSpellcastingAbilityCha;

  /// SnackBar après l'enregistrement de la caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Caractéristique d\'incantation enregistrée.'**
  String get racialSpellcastingAbilitySavedMessage;

  /// SnackBar d'échec de l'enregistrement de la caractéristique d'incantation raciale.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'enregistrer la caractéristique d\'incantation. Réessayez.'**
  String get racialSpellcastingAbilityErrorMessage;

  /// SnackBar quand la colonne characters.racial_spellcasting_ability n'existe pas encore côté serveur.
  ///
  /// In fr, this message translates to:
  /// **'Ce choix n\'est pas encore disponible sur le serveur. Réessayez plus tard.'**
  String get racialSpellcastingAbilityUnavailableMessage;

  /// Titre du choix de caractéristique d'incantation (Int/Sag/Cha) sous les lignées à sorts innés, écran « Lignée » de la création (Tieffelin 2024).
  ///
  /// In fr, this message translates to:
  /// **'Caractéristique d\'incantation des sorts innés'**
  String get lineageStepSpellcastingAbilityTitle;

  /// Sous-titre de la ligne « Sort inné racial » du récapitulatif de montée de niveau pour un sort lancé à un niveau supérieur (Représailles infernales du Tieffelin 2014).
  ///
  /// In fr, this message translates to:
  /// **'{spell} (lancé comme un sort de niveau {level})'**
  String levelUpScreenRacialInnateSpellCastAtLevelSubtitle(
    String spell,
    int level,
  );

  /// Titre du menu d'une note de groupe (`group_notes_tab_body.dart`).
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get groupNoteEntryActionSheetTitle;

  /// Confirmation d'abandon de l'assistant (`abandon_creation_flow.dart`) : titre, pendant une création.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner la création ?'**
  String get abandonCreationTitle;

  /// Confirmation d'abandon de l'assistant (`abandon_creation_flow.dart`) : texte, pendant une création.
  ///
  /// In fr, this message translates to:
  /// **'Les choix déjà faits dans ce brouillon seront perdus. Cette action est définitive.'**
  String get abandonCreationMessage;

  /// Confirmation d'abandon de l'assistant (`abandon_creation_flow.dart`) : titre, pendant une modification.
  ///
  /// In fr, this message translates to:
  /// **'Annuler les modifications ?'**
  String get abandonEditTitle;

  /// Confirmation d'abandon de l'assistant (`abandon_creation_flow.dart`) : texte, pendant une modification.
  ///
  /// In fr, this message translates to:
  /// **'Le personnage reste tel qu\'il était : rien de ce qui a été changé dans cet assistant ne sera enregistré.'**
  String get abandonEditMessage;

  /// Confirmation d'abandon de l'assistant de création ou de modification (`abandon_creation_flow.dart`) : rester dans l'assistant.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get abandonCreationContinueButton;

  /// Confirmation d'abandon de l'assistant de création ou de modification (`abandon_creation_flow.dart`) : tout perdre.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get abandonCreationDiscardButton;

  /// Bandeau du combat, ligne 1.
  ///
  /// In fr, this message translates to:
  /// **'Combat en cours · round {round}'**
  String combatBannerTitle(int round);

  /// Bandeau du combat, ligne 2 avec tour actif.
  ///
  /// In fr, this message translates to:
  /// **'Tour de {name} · Ouvrir le combat'**
  String combatBannerTurn(String name);

  /// Bandeau du combat, ligne 2 sans tour actif.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tour actif · Ouvrir le combat'**
  String get combatBannerNoTurn;

  /// Bandeau du combat, ligne 2 quand le MJ est absent.
  ///
  /// In fr, this message translates to:
  /// **'En attente du MJ'**
  String get combatBannerAwaitingMaster;

  /// Bandeau du combat hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne · état de {time}'**
  String combatBannerOffline(String time);

  /// Titre de l'écran Combat (en-tête bois) et de son menu d'actions.
  ///
  /// In fr, this message translates to:
  /// **'Combat'**
  String get combatScreenTitle;

  /// Ligne 1 de l'en-tête du combat.
  ///
  /// In fr, this message translates to:
  /// **'Round {round}'**
  String combatRound(int round);

  /// Ligne 2 de l'en-tête : participant dont c'est le tour.
  ///
  /// In fr, this message translates to:
  /// **'Tour de {name}'**
  String combatTurnOf(String name);

  /// Aucun participant n'a encore la main.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tour actif'**
  String get combatNoActiveTurn;

  /// Progression des initiatives saisies.
  ///
  /// In fr, this message translates to:
  /// **'initiatives {done}/{total}'**
  String combatInitiativeProgress(int done, int total);

  /// Libellé de la ligne dont c'est le tour.
  ///
  /// In fr, this message translates to:
  /// **'Tour en cours'**
  String get combatCurrentTurnLabel;

  /// Libellé d'une ligne sans initiative.
  ///
  /// In fr, this message translates to:
  /// **'Initiative à saisir'**
  String get combatInitiativeToEnter;

  /// Bouton de saisie d'initiative sur une ligne.
  ///
  /// In fr, this message translates to:
  /// **'Renseigner'**
  String get combatFillInitiative;

  /// Badge personnage joueur.
  ///
  /// In fr, this message translates to:
  /// **'PJ'**
  String get combatBadgePc;

  /// Badge personnage non joueur / monstre.
  ///
  /// In fr, this message translates to:
  /// **'PNJ'**
  String get combatBadgeNpc;

  /// Pastille sur la ligne du joueur connecté.
  ///
  /// In fr, this message translates to:
  /// **'Toi'**
  String get combatYouTag;

  /// Libellé d'une ligne en attente.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get combatStatusWaiting;

  /// Libellé d'une ligne retirée.
  ///
  /// In fr, this message translates to:
  /// **'Retiré'**
  String get combatStatusRemoved;

  /// Section repliable des participants retirés (MJ).
  ///
  /// In fr, this message translates to:
  /// **'Retirés ({count})'**
  String combatRemovedSection(int count);

  /// Menu de ligne (MJ).
  ///
  /// In fr, this message translates to:
  /// **'Éditer l\'initiative'**
  String get combatMenuEditInitiative;

  /// Menu de ligne (joueur, sa propre ligne).
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon initiative'**
  String get combatMenuEditMine;

  /// Menu de ligne (MJ).
  ///
  /// In fr, this message translates to:
  /// **'Retirer du combat'**
  String get combatMenuRemove;

  /// Menu de ligne (MJ, V2) : participant actif.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en attente'**
  String get combatMenuSetWaiting;

  /// Menu de ligne (MJ, V2) : participant en attente.
  ///
  /// In fr, this message translates to:
  /// **'Remettre actif'**
  String get combatMenuSetActive;

  /// Légende discrète sous l'entrée de mise en attente/remise active (V2).
  ///
  /// In fr, this message translates to:
  /// **'Outil de table, pas une règle du Manuel des Joueurs.'**
  String get combatMenuWaitingLegend;

  /// Titre de la confirmation de retrait.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} du combat ?'**
  String combatRemoveConfirmTitle(String name);

  /// Corps de la confirmation de retrait.
  ///
  /// In fr, this message translates to:
  /// **'Il ne pourra pas être réintégré dans ce combat.'**
  String get combatRemoveConfirmBody;

  /// Bouton de confirmation du retrait.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get combatRemoveConfirmAction;

  /// Entrée du menu et du mode de réordonnancement.
  ///
  /// In fr, this message translates to:
  /// **'Réordonner les égalités'**
  String get combatReorderMode;

  /// Sortie du mode de réordonnancement.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get combatReorderDone;

  /// Action de réordonnancement.
  ///
  /// In fr, this message translates to:
  /// **'Monter {name}'**
  String combatMoveUp(String name);

  /// Action de réordonnancement.
  ///
  /// In fr, this message translates to:
  /// **'Descendre {name}'**
  String combatMoveDown(String name);

  /// Indice d'une flèche désactivée.
  ///
  /// In fr, this message translates to:
  /// **'Limite de l\'égalité'**
  String get combatReorderLimit;

  /// Bouton de défilement vers le tour actif.
  ///
  /// In fr, this message translates to:
  /// **'Voir le tour en cours'**
  String get combatJumpToTurn;

  /// Pied fixe du MJ (advance_turn, V2).
  ///
  /// In fr, this message translates to:
  /// **'Tour suivant'**
  String get combatNextTurn;

  /// Pied fixe du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un monstre'**
  String get combatAddMonster;

  /// Menu du MJ et bouton de confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Terminer le combat'**
  String get combatEnd;

  /// Titre de la confirmation de fin.
  ///
  /// In fr, this message translates to:
  /// **'Terminer le combat ?'**
  String get combatEndConfirmTitle;

  /// Corps de la confirmation de fin.
  ///
  /// In fr, this message translates to:
  /// **'Le combat disparaît pour tous les joueurs. Round atteint : {round}.'**
  String combatEndConfirmBody(int round);

  /// Bouton MJ de l'onglet Membres.
  ///
  /// In fr, this message translates to:
  /// **'Lancer un combat'**
  String get combatStart;

  /// Indice des actions désactivées hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible hors ligne'**
  String get combatStartUnavailableOffline;

  /// Conflit au lancement.
  ///
  /// In fr, this message translates to:
  /// **'Un combat est déjà en cours.'**
  String get combatStartAlreadyActive;

  /// Bandeau du propriétaire sans rôle MJ.
  ///
  /// In fr, this message translates to:
  /// **'Pas de combat sans MJ dans l\'app.'**
  String get combatNoMasterExplain;

  /// Lien du bandeau « Pas de combat sans MJ ».
  ///
  /// In fr, this message translates to:
  /// **'Paramètres du groupe'**
  String get combatNoMasterSettings;

  /// Titre de la feuille d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Initiative de {name}'**
  String combatInitiativeSheetTitle(String name);

  /// Libellé du champ d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Initiative'**
  String get combatInitiativeField;

  /// Erreur de saisie d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Entre -20 et 60'**
  String get combatInitiativeRangeError;

  /// Compteur moins.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer l\'initiative'**
  String get combatInitiativeDecrease;

  /// Compteur plus.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter l\'initiative'**
  String get combatInitiativeIncrease;

  /// Aide sous le champ d'initiative d'un PJ : `mod` = modificateur de Dextérité signé (+3). Ne compte pas les bonus de dons et d'aptitudes.
  ///
  /// In fr, this message translates to:
  /// **'Modificateur de Dextérité : {mod} (hors bonus de dons et d\'aptitudes)'**
  String combatDexHelp(String mod);

  /// Bouton du lanceur (PR3).
  ///
  /// In fr, this message translates to:
  /// **'Lancer un d20'**
  String get combatRollD20;

  /// Bouton du lanceur (PR3).
  ///
  /// In fr, this message translates to:
  /// **'Utiliser {total}'**
  String combatUseRoll(int total);

  /// Annonce (PR3).
  ///
  /// In fr, this message translates to:
  /// **'Résultat repris : {total}'**
  String combatRollUsedAnnounce(int total);

  /// Bouton primaire des feuilles.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get combatSave;

  /// Bouton secondaire des feuilles et confirmations.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get combatCancel;

  /// Champ du nom du monstre.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get combatMonsterName;

  /// Compteur de quantité.
  ///
  /// In fr, this message translates to:
  /// **'Quantité ×N'**
  String get combatMonsterQuantity;

  /// Compteur moins.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer la quantité'**
  String get combatQuantityDecrease;

  /// Compteur plus.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter la quantité'**
  String get combatQuantityIncrease;

  /// Aperçu de la numérotation.
  ///
  /// In fr, this message translates to:
  /// **'Sera ajouté : {names}'**
  String combatMonsterPreview(String names);

  /// Aperçu au-delà de 4 monstres.
  ///
  /// In fr, this message translates to:
  /// **'{first} … {last} ({count} monstres)'**
  String combatMonsterPreviewMany(String first, String last, int count);

  /// Ajout d'un monstre.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get combatAdd;

  /// Ajout sans fermer la feuille.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter et continuer'**
  String get combatAddAndContinue;

  /// Annonce après « Ajouter et continuer ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 ajouté} other{{count} ajoutés}}'**
  String combatAddedAnnounce(int count);

  /// État vide du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Le combat est lancé'**
  String get combatEmptyMasterTitle;

  /// État vide du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute des monstres et attends les initiatives.'**
  String get combatEmptyMasterBody;

  /// État vide du joueur.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ prépare le combat.'**
  String get combatEmptyPlayer;

  /// Libellé sémantique du chargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du combat'**
  String get combatLoading;

  /// Erreur de chargement.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le combat.'**
  String get combatLoadError;

  /// Bandeau hors ligne de l'écran Combat.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne · dernier état connu à {time}. Lecture seule.'**
  String combatOfflineBanner(String time);

  /// Bandeau MJ absent.
  ///
  /// In fr, this message translates to:
  /// **'En attente du MJ. Seul le MJ peut terminer le combat.'**
  String get combatAwaitingMasterBody;

  /// Résumé d'un combat terminé.
  ///
  /// In fr, this message translates to:
  /// **'Combat terminé · {rounds, plural, one{{rounds} round} other{{rounds} rounds}} · {count, plural, one{{count} participant} other{{count} participants}}'**
  String combatEndedSummary(int rounds, int count);

  /// Sortie du résumé de fin.
  ///
  /// In fr, this message translates to:
  /// **'Retour au groupe'**
  String get combatBackToGroup;

  /// Annonce polie d'un changement de tour.
  ///
  /// In fr, this message translates to:
  /// **'Round {round}. Tour de {name}.'**
  String combatAnnounceTurn(int round, String name);

  /// Annonce polie quand c'est le tour du joueur.
  ///
  /// In fr, this message translates to:
  /// **'C\'est ton tour.'**
  String get combatAnnounceYourTurn;

  /// Annonce polie de fin de combat.
  ///
  /// In fr, this message translates to:
  /// **'Le combat est terminé.'**
  String get combatAnnounceEnded;

  /// Petit libellé sous la valeur d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Init.'**
  String get combatInitLabel;

  /// Sémantique d'une ligne avec initiative.
  ///
  /// In fr, this message translates to:
  /// **'{rank}. {name}, {kind}, initiative {initiative}'**
  String combatRowSemantics(int rank, String name, String kind, int initiative);

  /// Sémantique d'une ligne sans initiative.
  ///
  /// In fr, this message translates to:
  /// **'{name}, {kind}, initiative à saisir'**
  String combatRowSemanticsPending(String name, String kind);

  /// Libellé du menu de l'en-tête.
  ///
  /// In fr, this message translates to:
  /// **'Actions du combat'**
  String get combatKebabLabel;

  /// Libellé du menu de ligne.
  ///
  /// In fr, this message translates to:
  /// **'Actions pour {name}'**
  String combatRowMenuLabel(String name);

  /// Message au joueur retiré.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ t\'a retiré de ce combat. Tu ne peux pas le rejoindre à nouveau.'**
  String get combatPlayerRemoved;

  /// Garde du propriétaire.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne peux pas quitter le groupe pendant un combat en cours. Termine d\'abord le combat.'**
  String get combatLeaveBlocked;

  /// Échec générique.
  ///
  /// In fr, this message translates to:
  /// **'Action impossible. Réessaie.'**
  String get combatFailureGeneric;

  /// Échec local : aucun combat actif connu.
  ///
  /// In fr, this message translates to:
  /// **'Aucun combat actif.'**
  String get combatFailureNoActive;

  /// Réponse serveur combat_not_found.
  ///
  /// In fr, this message translates to:
  /// **'Ce combat n\'existe plus ou n\'est plus accessible.'**
  String get combatFailureNotFound;

  /// Échec de transport.
  ///
  /// In fr, this message translates to:
  /// **'Connexion instable. Réessaie.'**
  String get combatFailureNetwork;

  /// Réponse serveur not_group_owner.
  ///
  /// In fr, this message translates to:
  /// **'Seul le MJ peut faire cela.'**
  String get combatFailureNotOwner;

  /// Réponse serveur gm_absent.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ n\'est plus dans le groupe : lecture seule.'**
  String get combatFailureGmAbsent;

  /// Réponse serveur npc_limit_per_call.
  ///
  /// In fr, this message translates to:
  /// **'20 monstres au maximum à la fois.'**
  String get combatFailureNpcLimitCall;

  /// Réponse serveur npc_limit_per_combat.
  ///
  /// In fr, this message translates to:
  /// **'60 monstres au maximum par combat.'**
  String get combatFailureNpcLimitCombat;

  /// Réponse serveur invalid_name.
  ///
  /// In fr, this message translates to:
  /// **'Nom invalide (1 à 80 caractères).'**
  String get combatFailureInvalidName;

  /// Réponse serveur combat_not_active.
  ///
  /// In fr, this message translates to:
  /// **'Ce combat est déjà terminé.'**
  String get combatFailureNotActive;

  /// Réponse serveur participant_removed.
  ///
  /// In fr, this message translates to:
  /// **'Ce participant a été retiré du combat.'**
  String get combatFailureParticipantRemoved;

  /// Bouton de l'écran Combat pour un joueur dont la ligne n'existe pas encore.
  ///
  /// In fr, this message translates to:
  /// **'Renseigner mon initiative'**
  String get combatFillMine;

  /// Réponse serveur no_character.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un personnage dans ce groupe pour renseigner ton initiative.'**
  String get combatFailureNoCharacter;

  /// Bandeau de la fiche hors ligne (pas de second « Hors ligne », celui de la synchro suffit).
  ///
  /// In fr, this message translates to:
  /// **'Combat en cours · round {round} · état de {time}'**
  String combatSheetBannerOffline(int round, String time);

  /// Libellé lecteur d'écran du bandeau de la fiche.
  ///
  /// In fr, this message translates to:
  /// **'Combat en cours, round {round}. Ouvrir le combat.'**
  String combatSheetBannerSemantics(int round);

  /// Libellé lecteur d'écran du bandeau de la fiche hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Combat en cours, round {round}, état de {time}. Ouvrir le combat.'**
  String combatSheetBannerSemanticsOffline(int round, String time);

  /// Ligne de source discrète de l'en-tête d'un combat mené depuis Grimoire (décision 63).
  ///
  /// In fr, this message translates to:
  /// **'Mené depuis Grimoire'**
  String get combatGrimoireSource;

  /// Bandeau d'information du meneur qui ouvre le combat dans Nexus.
  ///
  /// In fr, this message translates to:
  /// **'Tu mènes ce combat depuis Grimoire. Ici, tu le suis comme les joueurs.'**
  String get combatGrimoireLeaderInfo;

  /// Ligne 1 de l'en-tête pendant la préparation.
  ///
  /// In fr, this message translates to:
  /// **'Combat !'**
  String get combatShout;

  /// Ligne 2 de l'en-tête pendant la préparation.
  ///
  /// In fr, this message translates to:
  /// **'En préparation'**
  String get combatPreparingStatus;

  /// Ligne 3 de l'en-tête pendant la préparation.
  ///
  /// In fr, this message translates to:
  /// **'L\'ordre d\'initiative apparaîtra au premier tour.'**
  String get combatPreparingHint;

  /// Bandeau Groupe (ligne 1) et fiche pendant la préparation.
  ///
  /// In fr, this message translates to:
  /// **'Combat en préparation'**
  String get combatBannerPreparing;

  /// Bandeau Groupe, ligne 2 sans autre information.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le combat'**
  String get combatBannerOpen;

  /// Bandeau Groupe, ligne 2 : initiative demandée, pas encore envoyée.
  ///
  /// In fr, this message translates to:
  /// **'Envoie ton initiative · Ouvrir le combat'**
  String get combatBannerSendInitiative;

  /// Bandeau Groupe, ligne 2 : initiative envoyée.
  ///
  /// In fr, this message translates to:
  /// **'Initiative envoyée · Ouvrir le combat'**
  String get combatBannerInitiativeSent;

  /// Bandeau de la fiche : initiative demandée, pas encore envoyée.
  ///
  /// In fr, this message translates to:
  /// **'Combat ! Envoie ton initiative'**
  String get combatSheetBannerInitiativeRequested;

  /// Libellé lecteur d'écran du bandeau de la fiche pendant la préparation.
  ///
  /// In fr, this message translates to:
  /// **'Combat en préparation. Ouvrir le combat.'**
  String get combatSheetBannerPreparingSemantics;

  /// Libellé lecteur d'écran du bandeau de la fiche : initiative demandée.
  ///
  /// In fr, this message translates to:
  /// **'Combat ! Envoie ton initiative. Ouvrir le combat.'**
  String get combatSheetBannerInitiativeRequestedSemantics;

  /// Titre de la carte d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ demande ton initiative'**
  String get combatInitiativeRequestTitle;

  /// Personnage concerné par la demande d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Pour {name}'**
  String combatInitiativeRequestFor(String name);

  /// Bouton de la carte d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer mon initiative'**
  String get combatSendInitiative;

  /// Bouton primaire de la feuille d'initiative envoyée au MJ.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer au MJ'**
  String get combatSendToGm;

  /// Aide de la feuille d'initiative envoyée au MJ (décision 62).
  ///
  /// In fr, this message translates to:
  /// **'Une fois reçue, seul le MJ peut la modifier.'**
  String get combatSendHint;

  /// Carte d'initiative : valeur envoyée.
  ///
  /// In fr, this message translates to:
  /// **'{value} · envoyée au MJ'**
  String combatInitiativeSent(int value);

  /// Carte d'initiative : envoi pas encore confirmé.
  ///
  /// In fr, this message translates to:
  /// **'En attente de confirmation du MJ…'**
  String get combatInitiativeAwaitingReceipt;

  /// Carte d'initiative : valeur reçue par le MJ.
  ///
  /// In fr, this message translates to:
  /// **'{value} · reçue par le MJ'**
  String combatInitiativeReceived(int value);

  /// Carte d'initiative : reçue, valeur inconnue.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ a ton initiative'**
  String get combatInitiativeKnownByGm;

  /// Carte d'initiative reçue pendant la préparation.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ peut l\'ajuster : la valeur retenue s\'affichera au premier tour.'**
  String get combatInitiativeMayAdjust;

  /// Carte d'initiative : envoi non reçu.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ n\'a pas reçu ton initiative. Renvoie-la.'**
  String get combatInitiativeNotReceived;

  /// Carte d'initiative : nouvelle demande du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ te redemande ton initiative.'**
  String get combatInitiativeRequestedAgain;

  /// Libellé de statut de la ligne du joueur après l'envoi.
  ///
  /// In fr, this message translates to:
  /// **'Envoyée au MJ'**
  String get combatInitiativeSentLabel;

  /// Libellé de statut de la ligne du joueur quand le MJ a retenu une autre valeur.
  ///
  /// In fr, this message translates to:
  /// **'Corrigée par le MJ (envoyé : {sent})'**
  String combatInitiativeCorrected(int sent);

  /// Envoi d'initiative indisponible : MJ hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible tant que le MJ est hors ligne.'**
  String get combatUnavailableGmOffline;

  /// Échec d'envoi rate_limited.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'envois. Réessaie dans {seconds} s.'**
  String combatSendRateLimited(int seconds);

  /// Échec d'envoi générique.
  ///
  /// In fr, this message translates to:
  /// **'Envoi impossible. Réessaie.'**
  String get combatSendFailed;

  /// Échec d'envoi group_not_found.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne fais plus partie de ce groupe.'**
  String get combatNotMemberAnymore;

  /// Badge d'un héros mort dans l'ordre d'initiative (décision 58).
  ///
  /// In fr, this message translates to:
  /// **'Mort'**
  String get combatBadgeDead;

  /// Libellé de statut d'un héros mort.
  ///
  /// In fr, this message translates to:
  /// **'Tour sauté'**
  String get combatTurnSkipped;

  /// Ajout à l'étiquette lecteur d'écran d'une ligne de héros mort.
  ///
  /// In fr, this message translates to:
  /// **'mort, tour sauté'**
  String get combatRowDeadSemantics;

  /// Bandeau du joueur retiré d'un combat mené depuis Grimoire.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ t\'a retiré de ce combat.'**
  String get combatRemovedByGm;

  /// En-tête en mode « à toi de jouer ».
  ///
  /// In fr, this message translates to:
  /// **'À toi de jouer'**
  String get combatYourTurn;

  /// Bandeaux Groupe et fiche en mode « à toi de jouer ».
  ///
  /// In fr, this message translates to:
  /// **'À toi de jouer · round {round}'**
  String combatBannerYourTurn(int round);

  /// Libellé lecteur d'écran du bandeau de la fiche, mode « à toi de jouer ».
  ///
  /// In fr, this message translates to:
  /// **'À toi de jouer, round {round}. Ouvrir le combat.'**
  String combatSheetBannerYourTurnSemantics(int round);

  /// Signal global (PR 2) : le MJ redemande l'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Initiative demandée'**
  String get combatCalloutInitiativeTitle;

  /// Signal global (PR 2), ligne 2.
  ///
  /// In fr, this message translates to:
  /// **'{group} · Envoie ton initiative'**
  String combatCalloutSendInitiative(String group);

  /// Signal global (PR 2), ligne 2.
  ///
  /// In fr, this message translates to:
  /// **'{group} · Ouvrir le combat'**
  String combatCalloutOpen(String group);

  /// Signal global (PR 2), variante tour.
  ///
  /// In fr, this message translates to:
  /// **'{group} · round {round} · Ouvrir le combat'**
  String combatCalloutYourTurnBody(String group, int round);

  /// Signal global (PR 2), bouton de fermeture.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get combatCalloutClose;

  /// Bandeau de l'écran Combat après 90 s sans message du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ semble hors ligne. Dernier état reçu à {time} ; le combat reprendra dès son retour.'**
  String combatGmOfflineBanner(String time);

  /// Bandeau Groupe, ligne 2 : MJ hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'MJ hors ligne · état de {time}'**
  String combatBannerGmOffline(String time);

  /// Bandeau de la fiche : MJ hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Combat · MJ hors ligne (état de {time})'**
  String combatSheetBannerGmOffline(String time);

  /// Libellé lecteur d'écran du bandeau de la fiche : MJ hors ligne.
  ///
  /// In fr, this message translates to:
  /// **'Combat en cours, MJ hors ligne, état de {time}. Ouvrir le combat.'**
  String combatSheetBannerGmOfflineSemantics(String time);

  /// Écran Combat après 10 min sans message du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Pas de nouvelles du MJ'**
  String get combatInterruptedTitle;

  /// Écran Combat après 10 min sans message du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Dernier état reçu à {time}. Le combat réapparaîtra ici s\'il reprend.'**
  String combatInterruptedBody(String time);

  /// Libellé visible du chargement de l'écran Combat sans état connu.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au combat…'**
  String get combatConnecting;

  /// Écran Combat sans combat.
  ///
  /// In fr, this message translates to:
  /// **'Aucun combat en cours'**
  String get combatNoneTitle;

  /// Écran Combat sans combat.
  ///
  /// In fr, this message translates to:
  /// **'Le combat est peut-être terminé, ou le MJ n\'est pas connecté. Il s\'affichera ici dès qu\'il reprend.'**
  String get combatNoneBody;

  /// Ouverture depuis une notification (PR 2) d'un groupe quitté.
  ///
  /// In fr, this message translates to:
  /// **'Ce groupe n\'est plus accessible.'**
  String get combatGroupNotAccessible;

  /// Fin d'un combat terminé avant le dévoilement de l'ordre.
  ///
  /// In fr, this message translates to:
  /// **'Combat terminé'**
  String get combatEndedTitle;

  /// Fin d'un combat terminé avant le dévoilement de l'ordre.
  ///
  /// In fr, this message translates to:
  /// **'Le combat s\'est terminé avant que l\'ordre soit dévoilé.'**
  String get combatEndedBeforeOrder;

  /// Annonce polie du début d'un combat.
  ///
  /// In fr, this message translates to:
  /// **'Combat ! Le MJ lance un combat dans {group}.'**
  String combatAnnounceStart(String group);

  /// Annonce polie d'une demande d'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ demande ton initiative.'**
  String get combatAnnounceInitiativeRequested;

  /// Annonce polie d'un envoi d'initiative réussi.
  ///
  /// In fr, this message translates to:
  /// **'Initiative {value} envoyée au MJ.'**
  String combatAnnounceInitiativeSent(int value);

  /// Annonce polie de la réception de l'initiative.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ a reçu ton initiative.'**
  String get combatAnnounceInitiativeReceived;

  /// Annonce polie d'une initiative corrigée par le MJ.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ a retenu {value}.'**
  String combatAnnounceInitiativeCorrected(int value);

  /// Annonce polie du dévoilement de l'ordre.
  ///
  /// In fr, this message translates to:
  /// **'L\'ordre d\'initiative est dévoilé.'**
  String get combatAnnounceOrderRevealed;

  /// Annonce polie après 90 s sans message du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ semble hors ligne. La dernière vue reste affichée.'**
  String get combatAnnounceGmOffline;

  /// Annonce polie au retour des messages du MJ.
  ///
  /// In fr, this message translates to:
  /// **'Le MJ est de retour.'**
  String get combatAnnounceGmBack;

  /// Indice de « Lancer un combat » désactivé pendant un combat Grimoire vivant (décision 61).
  ///
  /// In fr, this message translates to:
  /// **'Un combat est mené depuis Grimoire.'**
  String get combatStartBlockedByGrimoire;

  /// Bouton de l'écran Combat quand le joueur ne fait plus partie du groupe (décision 50) : retour à l'accueil.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get combatBackHome;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
