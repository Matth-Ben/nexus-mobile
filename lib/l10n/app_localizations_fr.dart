// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get profileLanguageMenuEntry => 'Langue';

  @override
  String get profileLanguageScreenTitle => 'LANGUE';

  @override
  String get profileLanguagePhoneOption => 'Langue du téléphone';

  @override
  String get profileLanguagePhoneOptionSubtitle => 'Phone language';

  @override
  String get profileLanguagePhoneOptionDetail =>
      'Suit la langue de l\'appareil (FR/EN) ; repli sur le français si l\'appareil utilise une autre langue. / Follows the device\'s language (FR/EN); falls back to French otherwise.';

  @override
  String get profileLanguageFrenchOption => 'Français';

  @override
  String get profileLanguageEnglishOption => 'English';

  @override
  String get profileLanguageSaveError =>
      'Impossible d\'enregistrer ce réglage. Réessaie.';

  @override
  String get authLoginBrandTitle => 'NEXUS JDR';

  @override
  String get authLoginTagline => 'Le registre des aventuriers';

  @override
  String get authLoginSharedAccountNotice => 'Même compte que l\'app Histoires';

  @override
  String get authLoginCardTitleSignUp => 'CRÉER UN COMPTE';

  @override
  String get authLoginCardTitleLogin => 'ENTRER DANS LA TAVERNE';

  @override
  String get authLoginEmailLabel => 'Adresse e-mail';

  @override
  String get authLoginEmailHint => 'nom@exemple.com';

  @override
  String get authLoginPasswordLabel => 'Mot de passe';

  @override
  String get authLoginPasswordHint => '••••••••';

  @override
  String get authLoginForgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get authLoginConfirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get authLoginPseudoLabel => 'Pseudo';

  @override
  String get authLoginPseudoHint => 'Comment veux-tu qu\'on t\'appelle ?';

  @override
  String get authLoginPseudoHelper =>
      'Facultatif — tu pourras le changer plus tard dans ton profil.';

  @override
  String get authLoginSubmitSignUp => 'Créer le compte';

  @override
  String get authLoginSubmitLogin => 'Entrer';

  @override
  String get authLoginOrDivider => 'OU';

  @override
  String get authLoginContinueWithApple => 'Continuer avec Apple';

  @override
  String get authLoginContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authLoginSwitchModePromptLogin => 'Déjà un compte ? ';

  @override
  String get authLoginSwitchModePromptSignUp => 'Pas encore de compte ? ';

  @override
  String get authLoginSwitchModeActionLogin => 'Se connecter';

  @override
  String get authLoginSwitchModeActionSignUp => 'Créer un compte';

  @override
  String get authLoginSignUpConfirmationTitle => 'VÉRIFIEZ VOS E-MAILS';

  @override
  String authLoginSignUpConfirmationBody(String email) {
    return 'Un e-mail de confirmation vient d\'être envoyé à $email. Cliquez sur le lien qu\'il contient pour activer votre compte.';
  }

  @override
  String get authLoginBackToLogin => 'Retour à la connexion';

  @override
  String get authForgotPasswordTitle => 'Mot de passe oublié ?';

  @override
  String get authForgotPasswordDescription =>
      'Saisissez votre adresse e-mail : nous vous enverrons un lien pour définir un nouveau mot de passe.';

  @override
  String get authForgotPasswordEmailHint => 'nom@exemple.com';

  @override
  String get authForgotPasswordCancel => 'Annuler';

  @override
  String get authForgotPasswordSubmit => 'Envoyer le lien';

  @override
  String get authForgotPasswordNeutralMessage =>
      'Si un compte existe avec cet email, un lien de réinitialisation vient d\'être envoyé.';

  @override
  String get authErrorInvalidCredentials =>
      'Adresse e-mail ou mot de passe incorrect.';

  @override
  String get authErrorEmailAlreadyExists =>
      'Un compte existe déjà avec cette adresse e-mail.';

  @override
  String authErrorWeakPassword(int minLength) {
    return 'Le mot de passe doit contenir au moins $minLength caractères.';
  }

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirmez votre adresse e-mail avant de vous connecter (vérifiez votre boîte de réception).';

  @override
  String get authErrorInvalidEmail => 'Adresse e-mail invalide.';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives. Réessayez dans quelques instants.';

  @override
  String get authErrorNetwork =>
      'Impossible de contacter le serveur. Vérifiez votre connexion internet et réessayez.';

  @override
  String get authErrorBrowserLaunchFailed =>
      'Impossible d\'ouvrir le navigateur pour continuer avec Google. Réessayez.';

  @override
  String get authErrorUnexpected =>
      'Une erreur inattendue est survenue. Réessayez.';

  @override
  String get authValidationEmailRequired => 'Saisissez votre adresse e-mail.';

  @override
  String get authValidationEmailInvalid => 'Adresse e-mail invalide.';

  @override
  String get authValidationPasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String authValidationPasswordTooShort(int minLength) {
    return 'Le mot de passe doit contenir au moins $minLength caractères.';
  }

  @override
  String get authValidationPasswordConfirmationRequired =>
      'Confirmez votre mot de passe.';

  @override
  String get authValidationPasswordConfirmationMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get profileMenuTitle => 'PROFIL';

  @override
  String get profileMenuEditProfile => 'Modifier le profil';

  @override
  String get profileMenuNotifications => 'Notifications';

  @override
  String get profileMenuPrivacy => 'Confidentialité et données';

  @override
  String get profileMenuHelp => 'Aide et support';

  @override
  String get profileMenuSignOut => 'Se déconnecter';

  @override
  String get profileCreditsScreenTitle => 'CRÉDITS & LICENCES';

  @override
  String get profileCreditsGameContentTitle => 'Contenu de jeu';

  @override
  String get profileCreditsGameContentPara1 =>
      'Une partie du contenu de règles utilisé par Nexus JDR provient du System Reference Document (SRD), publié sous licence Creative Commons Attribution 4.0 International (CC BY 4.0). Voici les déclarations d\'attribution correspondantes et les modifications apportées.';

  @override
  String get profileCreditsModifiedPrefix => 'Modifié : ';

  @override
  String get profileCreditsSrd51Label => 'SRD 5.1 (règles 2014)';

  @override
  String get profileCreditsSrd51Attribution =>
      'Ce travail comprend la documentation tirée du Document de Référence du Système 5.1 (« SRD 5.1 ») par Wizards of the Coast LLC et disponible à l\'adresse https://dnd.wizards.com/fr/resources/systems-reference-document. Le SRD 5.1 est distribué en vertu de la licence Creative Commons Attribution 4.0 International disponible à l\'adresse https://creativecommons.org/licenses/by/4.0/legalcode.fr.';

  @override
  String get profileCreditsSrd51Modified =>
      'textes repris en tout ou en partie du SRD 5.1 français, ou traduits du SRD 5.1 anglais (traduction non officielle) et parfois résumés ; certains noms diffèrent de la traduction officielle ; poids et distances exprimés en kilogrammes et en mètres ; contenu réparti en champs et présentation adaptée à l\'application.';

  @override
  String get profileCreditsSrd52Label =>
      'SRD 5.2 (règles 2024, déclaration en anglais)';

  @override
  String get profileCreditsSrd52Attribution =>
      'This work includes material from the System Reference Document 5.2 (“SRD 5.2”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.';

  @override
  String get profileCreditsSrd52Modified =>
      'traduit de l\'anglais en français (traduction non officielle), parfois résumé ; distances et poids convertis en mètres et en kilogrammes ; contenu réparti en champs et présentation adaptée à l\'application.';

  @override
  String get profileCreditsNonSrdContent =>
      'Une partie du contenu de jeu de Nexus JDR ne fait pas partie du SRD (notamment de nombreux sorts, sous-classes, dons, historiques, races et options de classe). Ce contenu n\'est pas couvert par la licence Creative Commons Attribution 4.0 citée ci-dessus.';

  @override
  String get profileCreditsGameContentPara2 =>
      'Donjons & Dragons et D&D sont des marques de Wizards of the Coast LLC. Nexus JDR n\'est ni affilié à Wizards of the Coast, ni approuvé par cette société.';

  @override
  String get profileCreditsFontsTitle => 'Polices';

  @override
  String get profileCreditsFontsPara1 =>
      'Press Start 2P (The Press Start 2P Project Authors) et Work Sans (The Work Sans Project Authors) sont distribuées sous licence SIL Open Font License, version 1.1 (scripts.sil.org/OFL), et embarquées telles quelles dans l\'application depuis le dépôt officiel Google Fonts (github.com/google/fonts).';

  @override
  String get profileCreditsOpenSourceTitle => 'Bibliothèques open source';

  @override
  String get profileCreditsOpenSourcePara1 =>
      'Flutter · Riverpod · Supabase Flutter · Drift · Freezed · go_router · image_picker · file_picker · connectivity_plus · package_info_plus · share_plus · app_settings · url_launcher · Firebase (Core, Messaging) · shared_preferences';

  @override
  String get profileCreditsOpenSourcePara2 =>
      'Ainsi que les autres bibliothèques listées dans le fichier pubspec.yaml du projet, chacune sous sa licence open source d\'origine.';

  @override
  String get profileCreditsLastUpdated =>
      'Dernière mise à jour : 25 novembre 2026';

  @override
  String get profileDeleteAccountScreenTitle => 'SUPPRIMER LE COMPTE';

  @override
  String get profileDeleteAccountOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileDeleteAccountGenericError =>
      'Impossible de supprimer le compte. Réessayez.';

  @override
  String get profileDeleteAccountWrongPassword => 'Mot de passe incorrect.';

  @override
  String get profileDeleteAccountWarningTitle => 'ACTION IRRÉVERSIBLE';

  @override
  String get profileDeleteAccountWarningMessage =>
      'Cette action est irréversible. Elle supprimera définitivement :\n• Tous tes personnages et leurs portraits\n• Tes rattachements aux histoires que tu as rejointes\n• Toutes les histoires que tu as créées en tant que MJ sur l\'app Histoires (et l\'accès de tes joueurs à ces histoires)\n\nCette action ne peut pas être annulée.';

  @override
  String get profileDeleteAccountConfirmationCheckboxLabel =>
      'Je comprends que cette action est définitive et que mes données ne pourront pas être récupérées.';

  @override
  String get profileDeleteAccountWhatWillBeDeletedTitle =>
      'CE QUI SERA SUPPRIMÉ';

  @override
  String get profileDeleteAccountChecklistCharacters =>
      'Tous tes personnages et leurs fiches';

  @override
  String get profileDeleteAccountChecklistStories =>
      'Ton accès aux histoires partagées';

  @override
  String get profileDeleteAccountChecklistProfile =>
      'Ton profil et tes préférences';

  @override
  String get profileDeleteAccountPasswordSectionTitle =>
      'SAISIS TON MOT DE PASSE POUR CONFIRMER';

  @override
  String get profileDeleteAccountPasswordHint => '••••••••';

  @override
  String get profileDeleteAccountSubmitInProgress => 'Suppression en cours…';

  @override
  String get profileDeleteAccountSubmitLabel => 'Supprimer définitivement';

  @override
  String get profileDeleteAccountCancel => 'Annuler';

  @override
  String get profileEditScreenTitle => 'MODIFIER LE PROFIL';

  @override
  String get profileEditPseudoLabel => 'Pseudo';

  @override
  String get profileEditPseudoHint => 'Comment veux-tu qu\'on t\'appelle ?';

  @override
  String get profileEditEmailLabel => 'E-mail';

  @override
  String get profileEditEmailChangeNotice =>
      'Modifier l\'e-mail envoie un lien de confirmation à la nouvelle adresse.';

  @override
  String get profileEditChangePassword => 'Changer le mot de passe';

  @override
  String get profileEditSaveButton => 'Enregistrer';

  @override
  String get profileEditSavedSnackbar => 'Pseudo mis à jour.';

  @override
  String get profileEditOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileEditGenericError =>
      'Impossible d\'enregistrer les modifications. Réessayez.';

  @override
  String get profileEditTakePhoto => 'Prendre une photo';

  @override
  String get profileEditChoosePhoto => 'Choisir dans la galerie';

  @override
  String get profileFaqScreenTitle => 'QUESTIONS FRÉQUENTES';

  @override
  String get profileFaqQuestion1 =>
      'Comment importer un personnage depuis aidedd.org ?';

  @override
  String get profileFaqAnswer1 =>
      'Sur aidedd.org, ouvre la fiche de ton personnage puis utilise son export XML (bouton d\'export du site). Dans Nexus JDR, va dans la liste des Personnages et appuie sur « Importer XML », en bas de l\'écran à côté de « + Créer », puis sélectionne ce fichier .xml. L\'app pré-remplit automatiquement la fiche (caractéristiques, classe, race, sorts, inventaire...) et te montre un écran de vérification avant de l\'enregistrer, avec un badge sur les champs qu\'elle n\'a pas reconnus pour que tu les complètes toi-même.';

  @override
  String get profileFaqQuestion2 => 'Comment rejoindre l\'histoire de mon MJ ?';

  @override
  String get profileFaqAnswer2 =>
      'Ton MJ t\'envoie un lien d\'invitation depuis l\'app « Histoires ». Sur Android, ouvre ce lien sur ton téléphone : Nexus JDR s\'ouvre sur l\'invitation (connecte-toi d\'abord si besoin, tu y reviens ensuite). L\'app te montre le nom de l\'histoire et celui du MJ ; en rejoignant, ton personnage devient visible par le MJ en lecture seule, et tu pourras quitter l\'histoire à tout moment depuis sa fiche. Tu choisis ensuite le personnage à rattacher, ou tu en crées un nouveau. L\'app n\'envoie pas de notification d\'invitation et ne propose pas, pour l\'instant, de saisir le code à la main ; l\'ouverture du lien dans l\'app n\'est pas encore disponible sur iPhone/iPad.';

  @override
  String get profileFaqQuestion3 =>
      'Mes personnages sont-ils sauvegardés hors ligne ?';

  @override
  String get profileFaqAnswer3 =>
      'En grande partie. Sans connexion, tu peux consulter ta liste et les fiches déjà ouvertes, et modifier points de vie (et PV temporaires), emplacements de sorts, sorts innés, aptitudes, conditions, repos, sorts préparés, objets équipés ou harmonisés, inspiration, bonus de CA, monnaies, journal et inventaire (objet personnalisé, retrait, usage, butin). Ces changements sont mis en attente sur ton appareil, puis envoyés automatiquement au retour du réseau. Un seul repos est mis en attente à la fois par personnage : tant qu\'il n\'est pas envoyé, un second repos est refusé ; attends le retour du réseau. Pour ajouter un objet du catalogue hors ligne, ouvre le catalogue au moins une fois en ligne ; l\'objet personnalisé marche toujours. La bannière en haut de l\'écran indique l\'état : « Hors ligne », « N modifications en attente » ou « Synchronisé ». Si la même fiche a été modifiée sur un autre appareil, une alerte te l\'indique ; ta modification hors ligne est appliquée par-dessus. Demandent toujours une connexion : création de personnage, montée de niveau, marquer mort ou ressusciter, archiver ou supprimer un personnage, histoire du personnage, arme de pacte, portrait, partage, groupes, import et export XML, suppression de compte et signalement de bug.';

  @override
  String get profileFaqQuestion4 => 'Comment fonctionne la montée de niveau ?';

  @override
  String get profileFaqAnswer4 =>
      'Depuis la fiche de personnage, l\'écran « Monter de niveau » te guide pas à pas : nouveaux points de vie, capacités de classe débloquées, nouveaux emplacements de sorts si ta classe en lance, et augmentation de caractéristique si le niveau l\'autorise. Rien n\'est appliqué avant que tu valides l\'écran récapitulatif.';

  @override
  String get profileFaqQuestion5 =>
      'Comment changer le portrait de mon personnage ?';

  @override
  String get profileFaqAnswer5 =>
      'Ouvre la fiche du personnage, appuie sur son portrait puis choisis « Prendre une photo » ou « Choisir dans la galerie ». Tu peux ensuite recadrer l\'image avant de l\'enregistrer — elle est stockée de façon sécurisée et associée uniquement à ce personnage.';

  @override
  String get profileFaqQuestion6 => 'Comment supprimer mon compte ?';

  @override
  String get profileFaqAnswer6 =>
      'Depuis Profil > Confidentialité et données > Supprimer mon compte, en bas de l\'écran (zone dangereuse). Cette action est irréversible : elle supprime définitivement tes personnages, leurs portraits et tous les rattachements à des histoires. Tu peux exporter tes données avant de confirmer.';

  @override
  String get profileHelpScreenTitle => 'AIDE ET SUPPORT';

  @override
  String get profileHelpSectionFaq => 'QUESTIONS FRÉQUENTES';

  @override
  String get profileHelpFaqQuestion1 =>
      'Comment importer un personnage aidedd.org ?';

  @override
  String get profileHelpFaqQuestion2 =>
      'Comment rejoindre l\'histoire de mon MJ ?';

  @override
  String get profileHelpFaqQuestion3 =>
      'Mes personnages sont-ils sauvegardés hors ligne ?';

  @override
  String get profileHelpFaqSeeAll => 'Voir toutes les questions';

  @override
  String get profileHelpSectionContact => 'NOUS CONTACTER';

  @override
  String get profileHelpContactSupport => 'Contacter le support';

  @override
  String get profileHelpReportBug => 'Signaler un bug';

  @override
  String get profileHelpContactFooterNote =>
      'Réponse sous 48h en semaine. Un aperçu des infos techniques de l\'appareil est joint automatiquement.';

  @override
  String get profileHelpSectionAbout => 'À PROPOS';

  @override
  String get profileHelpReplayOnboarding => 'Revoir la présentation de l\'app';

  @override
  String get profileHelpLegalMentions => 'Mentions légales / CGU';

  @override
  String get profileHelpCredits => 'Crédits & licences';

  @override
  String get profileHelpAboutFooterNote =>
      'Une partie du contenu de jeu provient du SRD (CC BY 4.0). Détail des sources et des attributions dans « Crédits & licences ».';

  @override
  String profileHelpFooterVersionWithNumber(String version) {
    return 'Nexus JDR — Personnages · v$version';
  }

  @override
  String get profileHelpFooterVersionWithoutNumber => 'Nexus JDR — Personnages';

  @override
  String get profileHelpNoMailApp =>
      'Aucune application e-mail n\'est configurée sur cet appareil.';

  @override
  String get profileHelpGenericMailError =>
      'Impossible d\'ouvrir l\'application e-mail. Réessayez.';

  @override
  String get profileLegalScreenTitle => 'MENTIONS LÉGALES / CGU';

  @override
  String get profileLegalEditorTitle => 'Éditeur';

  @override
  String get profileLegalEditorPara1 => 'Matthias Benoit';

  @override
  String get profileLegalEditorPara2 => 'Contact : support@nexus-jdr.app';

  @override
  String get profileLegalHostingTitle => 'Hébergement';

  @override
  String get profileLegalHostingPara1 =>
      'L\'application et ses données sont hébergées par Supabase (base de données, authentification, stockage des fichiers).';

  @override
  String get profileLegalPurposeTitle => 'Objet de l\'application';

  @override
  String get profileLegalPurposePara1 =>
      'Nexus JDR — Personnages permet de créer, importer et gérer des personnages de Donjons & Dragons 5e, seul ou synchronisé avec l\'app « Histoires » utilisée par ton Maître du Jeu.';

  @override
  String get profileLegalTermsTitle => 'Conditions d\'utilisation';

  @override
  String get profileLegalTermsPara1 =>
      'L\'usage de l\'application nécessite un compte. Tu es responsable de l\'exactitude des informations que tu y renseignes et de la confidentialité de tes identifiants. L\'éditeur se réserve le droit de suspendre un compte en cas d\'usage abusif.';

  @override
  String get profileLegalIntellectualPropertyTitle =>
      'Propriété intellectuelle';

  @override
  String get profileLegalIntellectualPropertyPara1 =>
      'Une partie du contenu de règles de Donjons & Dragons 5e provient du System Reference Document (SRD 5.1 et 5.2), sous licence Creative Commons Attribution 4.0 International (CC BY 4.0) ; le reste du contenu de jeu n\'est pas issu du SRD et n\'est pas couvert par cette licence. Les déclarations d\'attribution et les modifications apportées figurent dans « Crédits & licences ». Le code, le design et la marque « Nexus JDR » appartiennent à l\'éditeur de l\'application.';

  @override
  String get profileLegalTerminationTitle => 'Résiliation';

  @override
  String get profileLegalTerminationPara1 =>
      'Tu peux supprimer ton compte à tout moment depuis Profil > Confidentialité et données > Supprimer mon compte.';

  @override
  String get profileLegalGoverningLawTitle => 'Droit applicable';

  @override
  String get profileLegalGoverningLawPara1 =>
      'Ces mentions sont soumises au droit français.';

  @override
  String get profileLegalLastUpdated =>
      'Dernière mise à jour : 25 novembre 2026';

  @override
  String get profileNotificationsScreenTitle => 'NOTIFICATIONS';

  @override
  String get profileNotificationsOsPermissionDenied =>
      'Les notifications sont désactivées au niveau du téléphone. Active-les dans les réglages de l\'appareil pour les recevoir.';

  @override
  String get profileNotificationsPushToggle => 'Notifications push';

  @override
  String get profileNotificationsSectionTriggers => 'DÉCLENCHEURS';

  @override
  String get profileNotificationsGmCombat => 'Combat et révélations du MJ';

  @override
  String get profileNotificationsGmCombatSubtitle =>
      'Début du combat, ton tour et ce que le MJ te montre.';

  @override
  String get profileNotificationsRestReminder =>
      'Repos long non pris depuis longtemps';

  @override
  String get profileNotificationsAccessRevoked =>
      'Accès retiré ou modifié par le MJ';

  @override
  String get profileNotificationsNewVersion =>
      'Nouvelle mise à jour disponible';

  @override
  String get profileNotificationsSectionEmail => 'E-MAIL';

  @override
  String get profileNotificationsEmailDigest => 'Recevoir un résumé par e-mail';

  @override
  String get profileNotificationsEmailDigestSubtitle =>
      'Résumé hebdomadaire des personnages qui ont progressé.';

  @override
  String get profileNotificationsSystemNote =>
      'Les autorisations système (notifications) se gèrent aussi depuis les réglages du téléphone.';

  @override
  String get profileNotificationsGenericError =>
      'Impossible d\'enregistrer ce réglage. Réessaie.';

  @override
  String get profileNotificationsLoadError =>
      'Impossible de charger tes préférences de notifications. Réessaie.';

  @override
  String get profileNotificationsRetry => 'Réessayer';

  @override
  String get profilePrivacyPolicyScreenTitle => 'POLITIQUE DE CONFIDENTIALITÉ';

  @override
  String get profilePrivacyPolicyIntroductionTitle => 'Introduction';

  @override
  String get profilePrivacyPolicyIntroductionPara1 =>
      'Cette politique explique quelles données Nexus JDR collecte, pourquoi, avec qui elles sont partagées, et comment tu peux y accéder, les exporter ou les supprimer.';

  @override
  String get profilePrivacyPolicySection1Title =>
      '1. Qui est responsable de tes données';

  @override
  String get profilePrivacyPolicySection1Para1 =>
      'Cette politique s\'applique à l\'application mobile Nexus JDR — Personnages (Android) et à l\'application web Nexus JDR « Histoires » (nexus-jdr.app), qui partagent le même compte.';

  @override
  String get profilePrivacyPolicySection1Para2 =>
      'Responsable du traitement : Matthias Benoit, éditeur de Nexus JDR. Contact : support@nexus-jdr.app.';

  @override
  String get profilePrivacyPolicySection2Title => '2. Données collectées';

  @override
  String get profilePrivacyPolicySection2Para1 =>
      '• Compte : adresse e-mail et mot de passe (le mot de passe est stocké chiffré par notre service d\'authentification, nous ne le voyons jamais), pseudo affiché et avatar facultatif.';

  @override
  String get profilePrivacyPolicySection2Para2 =>
      '• Contenu de jeu : tout ce que tu crées — personnages (caractéristiques, compétences, sorts, inventaire, apparence, histoire), journal, notes de groupe, groupes et histoires rejoints, fichiers de personnage que tu importes.';

  @override
  String get profilePrivacyPolicySection2Para3 =>
      '• Photos : portrait de personnage, galerie et avatar, uniquement les images que tu choisis de prendre avec l\'appareil photo, d\'importer depuis ta galerie ou depuis une adresse web.';

  @override
  String get profilePrivacyPolicySection2Para4 =>
      '• Dictée vocale (notes de groupe, facultative) : le micro n\'est utilisé que pendant que tu dictes. La reconnaissance vocale est assurée par le service de ton téléphone (par exemple Google sur Android) ; nous ne recevons que le texte obtenu, jamais l\'enregistrement audio.';

  @override
  String get profilePrivacyPolicySection2Para5 =>
      '• Notifications : un identifiant technique de ton appareil (jeton de notification) et tes préférences de notification, pour t\'envoyer les rappels et nouvelles de tes groupes.';

  @override
  String get profilePrivacyPolicySection2Para6 =>
      '• Statistiques d\'utilisation : écrans consultés et actions réalisées dans l\'app, accompagnés d\'informations techniques (modèle d\'appareil, système, version de l\'app) et d\'un identifiant pseudonyme généré par l\'outil de mesure. Ces statistiques ne sont pas rattachées à ton compte ni à ton adresse e-mail.';

  @override
  String get profilePrivacyPolicySection2Para7 =>
      '• Signalements de bug : titre, description et gravité que tu saisis, version de l\'app, plateforme et, si tu le choisis, le personnage concerné.';

  @override
  String get profilePrivacyPolicySection3Title =>
      '3. Ce que nous ne collectons pas';

  @override
  String get profilePrivacyPolicySection3Para1 =>
      'Aucune donnée de localisation, aucun contact, aucune donnée de paiement. Aucune publicité n\'est affichée et aucune donnée n\'est vendue.';

  @override
  String get profilePrivacyPolicySection4Title =>
      '4. Pourquoi nous utilisons ces données';

  @override
  String get profilePrivacyPolicySection4Para1 =>
      '• Fournir le service (compte, fiches, groupes, synchronisation avec ton MJ, photos, notifications que tu actives) : c’est nécessaire à l\'exécution du service que tu utilises.';

  @override
  String get profilePrivacyPolicySection4Para2 =>
      '• Améliorer l\'app (statistiques d\'utilisation) : intérêt légitime à comprendre quelles fonctionnalités sont utilisées. Tu peux t\'y opposer à tout moment dans Profil > Confidentialité et données > Partager mes données d\'usage.';

  @override
  String get profilePrivacyPolicySection4Para3 =>
      '• Corriger les bugs que tu nous signales.';

  @override
  String get profilePrivacyPolicySection5Title =>
      '5. Avec qui tes données sont partagées';

  @override
  String get profilePrivacyPolicySection5Para1 =>
      'Avec d\'autres utilisateurs, uniquement à ton initiative : le MJ et les membres des histoires ou groupes que tu rejoins voient les personnages que tu y rattaches ; si tu crées un lien de partage de fiche, toute personne disposant de ce lien peut consulter la fiche en lecture seule, jusqu\'à ce que tu le désactives.';

  @override
  String get profilePrivacyPolicySection5Para2 =>
      'Avec nos prestataires techniques, qui traitent les données pour notre compte :';

  @override
  String get profilePrivacyPolicySection5Para3 =>
      '• Supabase — hébergement de la base de données, de l\'authentification et des photos.';

  @override
  String get profilePrivacyPolicySection5Para4 =>
      '• Google Firebase — envoi des notifications (Firebase Cloud Messaging) et statistiques d\'utilisation (Firebase Analytics).';

  @override
  String get profilePrivacyPolicySection5Para5 =>
      '• Google Firebase Crashlytics — rapports de plantage (traces techniques de l\'erreur et informations sur ton appareil), collectés systématiquement pour maintenir la stabilité de l\'app. Contrairement aux statistiques d\'utilisation (Firebase Analytics/PostHog, voir ci-dessus), ce recueil ne peut pas être désactivé depuis l\'app : notre intérêt légitime à diagnostiquer et corriger les plantages de l\'app prévaut ici.';

  @override
  String get profilePrivacyPolicySection5Para6 =>
      '• PostHog (hébergement dans l\'Union européenne) — statistiques d\'utilisation.';

  @override
  String get profilePrivacyPolicySection5Para7 =>
      '• GitHub — suivi des bugs signalés : le contenu d\'un signalement (titre, description, gravité, version, plateforme) est publié comme ticket dans un dépôt public, sans ton adresse e-mail ni ton nom. N\'y indique donc aucune information personnelle.';

  @override
  String get profilePrivacyPolicySection5Para8 =>
      '• Resend — envoi des e-mails transactionnels (confirmation de compte, réinitialisation de mot de passe).';

  @override
  String get profilePrivacyPolicySection5Para9 =>
      '• Vercel — hébergement du site nexus-jdr.app.';

  @override
  String get profilePrivacyPolicySection5Para10 =>
      'Certains de ces prestataires peuvent traiter des données hors de l\'Union européenne ; ces transferts sont encadrés par les garanties prévues par le RGPD (clauses contractuelles types de la Commission européenne ou cadre de protection des données UE–États-Unis).';

  @override
  String get profilePrivacyPolicySection6Title => '6. Durée de conservation';

  @override
  String get profilePrivacyPolicySection6Para1 =>
      '• Compte, contenu de jeu et photos : tant que ton compte existe. Ils sont supprimés définitivement dès que tu supprimes ton compte.';

  @override
  String get profilePrivacyPolicySection6Para2 =>
      '• Statistiques d\'utilisation : conservées sous forme pseudonyme, sans lien avec ton compte, pendant la durée de conservation paramétrée dans les outils de mesure.';

  @override
  String get profilePrivacyPolicySection6Para3 =>
      '• Signalements de bug : le temps nécessaire à leur traitement.';

  @override
  String get profilePrivacyPolicySection7Title => '7. Tes droits';

  @override
  String get profilePrivacyPolicySection7Para1 =>
      'Conformément au RGPD, tu disposes d\'un droit d\'accès, de rectification, d\'effacement, de portabilité, d\'opposition et de limitation du traitement. Directement depuis l\'app :';

  @override
  String get profilePrivacyPolicySection7Para2 =>
      '• Exporter tes données : Profil > Confidentialité et données > Exporter mes données.';

  @override
  String get profilePrivacyPolicySection7Para3 =>
      '• Supprimer ton compte et toutes tes données : Profil > Confidentialité et données > Supprimer mon compte.';

  @override
  String get profilePrivacyPolicySection7Para4 =>
      '• Désactiver les statistiques d\'utilisation : Profil > Confidentialité et données.';

  @override
  String get profilePrivacyPolicySection7Para5 =>
      '• Désactiver les notifications : dans les réglages de notification de l\'app ou de ton téléphone.';

  @override
  String get profilePrivacyPolicySection7Para6 =>
      'Pour toute autre demande, écris à support@nexus-jdr.app. Tu peux aussi introduire une réclamation auprès de la CNIL (www.cnil.fr).';

  @override
  String get profilePrivacyPolicySection8Title => '8. Sécurité';

  @override
  String get profilePrivacyPolicySection8Para1 =>
      'Les échanges avec nos serveurs sont chiffrés (HTTPS). L’accès à tes données est protégé par l\'authentification de ton compte et par des règles d\'accès qui empêchent tout autre utilisateur de lire ou modifier ce que tu ne partages pas.';

  @override
  String get profilePrivacyPolicySection9Title =>
      '9. Modifications de cette politique';

  @override
  String get profilePrivacyPolicySection9Para1 =>
      'Cette politique peut évoluer avec l\'application. La date de dernière mise à jour figure en bas de cet écran ; en cas de changement important, tu en seras informé dans l\'app.';

  @override
  String get profilePrivacyPolicyLastUpdated =>
      'Dernière mise à jour : 1er novembre 2026';

  @override
  String get profilePrivacyScreenTitle => 'CONFIDENTIALITÉ';

  @override
  String get profilePrivacyDataSectionTitle => 'MES DONNÉES';

  @override
  String get profilePrivacyExportData => 'Exporter mes données';

  @override
  String get profilePrivacyPolicyLink => 'Politique de confidentialité';

  @override
  String get profilePrivacyDevicePermissions => 'Autorisations de l\'appareil';

  @override
  String get profilePrivacyExportNote =>
      'L\'export contient ton profil, tes personnages (leur inventaire, leurs sorts et leur historique), tes groupes et tes notes de groupe (JSON, proposé au partage depuis ton appareil).';

  @override
  String get profilePrivacyShareUsageData => 'Partager mes données d\'usage';

  @override
  String get profilePrivacyShareUsageDataSubtitle =>
      'Statistiques d\'utilisation anonymes (Firebase Analytics, PostHog), pour améliorer l\'app. Désactivable à tout moment — les rapports de plantage restent toujours actifs pour la stabilité de l\'app (voir Politique de confidentialité).';

  @override
  String get profilePrivacyDangerZoneTitle => 'ZONE DANGEREUSE';

  @override
  String get profilePrivacyDeleteAccount => 'Supprimer mon compte';

  @override
  String get profileAvatarCropScreenTitle => 'RECADRAGE';

  @override
  String get profileAvatarCropInstructions =>
      'Pincez pour zoomer, glissez pour cadrer.';

  @override
  String get profileAvatarCropCancel => 'Annuler';

  @override
  String get profileAvatarCropConfirm => 'Valider';

  @override
  String get profileAvatarCropOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileAvatarCropGenericError =>
      'Impossible de mettre à jour l\'avatar. Réessayez.';

  @override
  String get profileAvatarCropPrepareImageError =>
      'Impossible de préparer l\'image. Réessayez.';

  @override
  String get profileAvatarEditSheetTitle => 'Avatar';

  @override
  String get profileAvatarEditTakePhoto => 'Prendre une photo';

  @override
  String get profileAvatarEditChooseGallery => 'Choisir dans la galerie';

  @override
  String get profileAvatarEditRemovePhoto => 'Retirer la photo';

  @override
  String get profileAvatarEditRemovedSnackbar => 'Photo retirée.';

  @override
  String get profileAvatarEditGenericError =>
      'Impossible de mettre à jour l\'avatar. Réessayez.';

  @override
  String get profileAvatarEditRemoveConfirmTitle => 'Retirer la photo ?';

  @override
  String get profileAvatarEditRemoveConfirmCancel => 'Annuler';

  @override
  String get profileAvatarEditRemoveConfirmAction => 'Retirer';

  @override
  String get profileChangeEmailTitle => 'Adresse email';

  @override
  String get profileChangeEmailInfoBanner =>
      'Un email de confirmation sera envoyé à cette adresse. Le changement ne sera effectif qu\'après confirmation.';

  @override
  String get profileChangeEmailFieldLabel => 'Nouvelle adresse email';

  @override
  String get profileChangeEmailHint => 'nom@exemple.com';

  @override
  String profileChangeEmailCurrentAddress(String email) {
    return 'Adresse actuelle : $email';
  }

  @override
  String get profileChangeEmailCancel => 'Annuler';

  @override
  String get profileChangeEmailSave => 'Enregistrer';

  @override
  String get profileChangeEmailConfirmationSnackbar =>
      'Email de confirmation envoyé. Vérifie ta boîte de réception pour finaliser le changement.';

  @override
  String get profileChangeEmailOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileChangeEmailGenericError =>
      'Impossible d\'envoyer le nouvel email. Réessayez.';

  @override
  String get profileChangePasswordTitle => 'Mot de passe';

  @override
  String get profileChangePasswordNewLabel => 'Nouveau mot de passe';

  @override
  String get profileChangePasswordHint => '••••••••';

  @override
  String get profileChangePasswordConfirmLabel => 'Confirmer le mot de passe';

  @override
  String get profileChangePasswordCancel => 'Annuler';

  @override
  String get profileChangePasswordSave => 'Enregistrer';

  @override
  String get profileChangePasswordUpdatedSnackbar => 'Mot de passe mis à jour.';

  @override
  String get profileChangePasswordOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileChangePasswordGenericError =>
      'Impossible de mettre à jour le mot de passe. Réessayez.';

  @override
  String get profileDevicePermissionsTitle =>
      'Gestion des autorisations appareil';

  @override
  String get profileDevicePermissionsBody =>
      'Nexus JDR utilise l\'appareil photo et la galerie uniquement pour définir le portrait de ton personnage ou ton avatar. Pour modifier ces autorisations, ouvre les réglages de ton téléphone.';

  @override
  String get profileDevicePermissionsOpenSettings => 'Ouvrir les réglages';

  @override
  String get profileEditDisplayNameTitle => 'Pseudo';

  @override
  String get profileEditDisplayNameFieldLabel => 'Nom d\'affichage';

  @override
  String get profileEditDisplayNameHint =>
      'Comment veux-tu qu\'on t\'appelle ?';

  @override
  String get profileEditDisplayNameCancel => 'Annuler';

  @override
  String get profileEditDisplayNameSave => 'Enregistrer';

  @override
  String get profileEditDisplayNameUpdatedSnackbar => 'Pseudo mis à jour.';

  @override
  String get profileEditDisplayNameOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileEditDisplayNameGenericError =>
      'Impossible d\'enregistrer les modifications. Réessayez.';

  @override
  String get profileExportDataTitle => 'Export de mes données';

  @override
  String get profileExportDataDescription =>
      'Génère un fichier JSON contenant ton profil, tous tes personnages et leurs données associées (inventaire, sorts, historique), ainsi que tes groupes et tes notes de groupe. Le fichier te sera proposé au partage/enregistrement depuis ton appareil.';

  @override
  String get profileExportDataCancel => 'Annuler';

  @override
  String get profileExportDataGenerate => 'Générer l\'export';

  @override
  String get profileExportDataGeneratedSnackbar => 'Export généré.';

  @override
  String get profileExportDataOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileExportDataGenericError =>
      'Impossible de générer l\'export. Réessayez.';

  @override
  String get profileReportBugSentSnackbar =>
      'Merci, ton signalement a bien été envoyé !';

  @override
  String get profileReportBugSeverityMinorTitle => 'Gênant';

  @override
  String get profileReportBugSeverityMinorSubtitle =>
      'Un désagrément, mais tu peux continuer à jouer';

  @override
  String get profileReportBugSeverityMajorTitle => 'Problématique';

  @override
  String get profileReportBugSeverityMajorSubtitle =>
      'Ça complique les choses, mais il y a moyen de contourner';

  @override
  String get profileReportBugSeverityBlockingTitle => 'Ça bloque tout';

  @override
  String get profileReportBugSeverityBlockingSubtitle =>
      'Impossible de continuer sans ça';

  @override
  String get profileReportBugSeverityContentTitle => 'Contenu à corriger';

  @override
  String get profileReportBugSeverityContentSubtitle =>
      'Erreur ou oubli dans un sort, un objet, une règle ou une traduction';

  @override
  String get profileReportBugOfflineMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get profileReportBugGenericError =>
      'Impossible d\'envoyer le signalement. Réessayez.';

  @override
  String get profileReportBugScreenshotUploadError =>
      'Impossible d\'envoyer la capture. Réessayez, ou retirez-la pour envoyer le signalement sans.';

  @override
  String get profileReportBugCaptureTooLarge =>
      'Cette image est trop lourde (plus de 5 Mo), même compressée. Choisissez-en une autre.';

  @override
  String get profileReportBugCaptureUnsupportedFormat =>
      'Ce format d\'image n\'est pas pris en charge. Choisissez une autre image.';

  @override
  String get profileReportBugCaptureAccessDenied =>
      'L\'accès à vos photos ou à l\'appareil photo est refusé. Autorisez-le dans les réglages du téléphone.';

  @override
  String get profileReportBugCapturePrivacyNotice =>
      'Facultatif, une seule image. Elle reste privée : seule l\'équipe de développement la voit, elle n\'est jamais publiée avec ton signalement et elle est supprimée avec ton compte. Évite quand même d\'y laisser des infos personnelles.';

  @override
  String get profileReportBugAddCaptureSemanticLabel =>
      'Ajouter une capture d\'écran (facultatif)';

  @override
  String get profileReportBugAddCapture => 'Ajouter une capture';

  @override
  String get profileReportBugCaptureSectionTitle => 'Capture d\'écran';

  @override
  String get profileReportBugTitle => 'Signaler un bug';

  @override
  String get profileReportBugFieldTitleLabel => 'Titre';

  @override
  String get profileReportBugFieldTitleHint =>
      'Résumé en une phrase (ex. « Le bouton PV ne répond pas »)';

  @override
  String get profileReportBugFieldDescriptionLabel => 'Description';

  @override
  String get profileReportBugFieldDescriptionHint =>
      'Que s\'est-il passé ? Que faisais-tu au moment du bug ?';

  @override
  String get profileReportBugSeveritySectionTitle => 'Quel genre de souci ?';

  @override
  String get profileReportBugCancel => 'Annuler';

  @override
  String get profileReportBugSend => 'Envoyer';

  @override
  String get profileReportBugCaptureSheetTitle => 'Capture d\'écran';

  @override
  String get profileReportBugChooseGallery => 'Choisir dans la galerie';

  @override
  String get profileReportBugTakePhoto => 'Prendre une photo';

  @override
  String get profileReportBugPreparingImage => 'Préparation de l\'image…';

  @override
  String get profileReportBugPreparingImageSemanticLabel =>
      'Préparation de l\'image en cours';

  @override
  String get profileReportBugAttachedLabel => 'Capture jointe';

  @override
  String get profileReportBugReplace => 'Remplacer';

  @override
  String get profileReportBugRemove => 'Retirer';

  @override
  String get profileReportBugReplaceSemanticLabel =>
      'Remplacer la capture d\'écran';

  @override
  String get profileReportBugRemoveSemanticLabel =>
      'Retirer la capture d\'écran';

  @override
  String get profileReportBugAttachedImageSemanticLabel =>
      'Capture d\'écran jointe';

  @override
  String characterLevelAbbreviation(int level) {
    return 'Niv. $level';
  }

  @override
  String get characterOfflineNotPersistedMessage =>
      'Hors ligne : cette action n\'a pas pu être enregistrée. Réessayez une fois reconnecté.';

  @override
  String get characterAccessDeniedErrorMessage =>
      'Vous n\'avez pas accès à ces personnages.';

  @override
  String get characterNetworkErrorMessage =>
      'Impossible de contacter le serveur. Vérifiez votre connexion internet et réessayez.';

  @override
  String get characterListHeaderTitle => 'TES AVENTURIERS';

  @override
  String get characterListSearchHint => 'Rechercher un personnage';

  @override
  String get characterListSearchClearTooltip => 'Effacer';

  @override
  String get characterListFilterButtonLabel =>
      'Filtrer et trier les personnages';

  @override
  String get characterListFilterButtonActiveValue => 'Filtre ou tri actif';

  @override
  String get characterListSelectionModeButtonLabel =>
      'Sélectionner plusieurs personnages';

  @override
  String get characterListCreateButton => '+ Créer';

  @override
  String get characterListImportXmlButton => 'Importer XML';

  @override
  String get characterListImportErrorMessage =>
      'Impossible de lire ce fichier. Vérifiez qu\'il s\'agit bien d\'un export XML aidedd.org.';

  @override
  String get characterListSearchEmptyTitleNoQuery => 'AUCUN RÉSULTAT';

  @override
  String characterListSearchEmptyTitleWithQuery(String query) {
    return 'AUCUN RÉSULTAT POUR « $query »';
  }

  @override
  String get characterListSearchEmptyBodyNoQuery =>
      'Aucun personnage ne correspond à ce filtre. Réinitialise pour retrouver tous tes personnages.';

  @override
  String get characterListSearchEmptyBodyWithQuery =>
      'Vérifie l\'orthographe, ou réinitialise la recherche pour retrouver tous tes personnages.';

  @override
  String get characterListSearchEmptyResetButton => 'Réinitialiser';

  @override
  String get characterListEmptyTitle => 'AUCUN AVENTURIER POUR L\'INSTANT';

  @override
  String get characterListEmptyBody =>
      'Crée ton premier personnage, ou importe-le depuis aidedd.org, pour commencer l\'aventure.';

  @override
  String get characterListDeleteSelectionGenericError =>
      'Impossible de supprimer les personnages sélectionnés. Réessayez.';

  @override
  String characterListDeleteSelectionSucceededLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnages supprimés',
      one: '1 personnage supprimé',
    );
    return '$_temp0';
  }

  @override
  String characterListDeleteSelectionFailedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnages n\'ont pas pu être supprimés',
      one: '1 personnage n\'a pas pu être supprimé',
    );
    return '$_temp0';
  }

  @override
  String get characterListFilterSheetTitle => 'Filtrer et trier';

  @override
  String get characterListFilterSheetStatusSection => 'Statut';

  @override
  String get characterListFilterSheetClassSection => 'Classe';

  @override
  String get characterListFilterSheetResetButton => 'Réinitialiser';

  @override
  String get characterListFilterSheetApplyButton => 'Appliquer';

  @override
  String get characterListFilterSheetStatusAlive => 'Vivants';

  @override
  String get characterListFilterSheetStatusArchived => 'Archivé';

  @override
  String get characterListFilterSheetStatusDead => 'Mort';

  @override
  String get characterCardArchivedBadge => 'ARCHIVÉ';

  @override
  String get characterCardDeadBadge => 'MORT';

  @override
  String get characterCardActionSheetEdit => 'Modifier';

  @override
  String get characterCardActionSheetShare => 'Partager';

  @override
  String get characterCardActionSheetArchive => 'Archiver ce personnage';

  @override
  String get characterCardActionSheetUnarchive => 'Désarchiver';

  @override
  String get characterCardActionSheetMarkDead => 'Marquer comme mort';

  @override
  String get characterCardActionSheetRevive => 'Ressusciter';

  @override
  String get characterCardActionSheetDelete => 'Supprimer le personnage';

  @override
  String get characterCardActionSheetUpdateStatusGenericError =>
      'Impossible de mettre à jour le statut. Réessayez.';

  @override
  String get characterCardActionSheetDeleteGenericError =>
      'Impossible de supprimer le personnage. Réessayez.';

  @override
  String characterDeleteConfirmationSingleTitle(String characterName) {
    return 'Supprimer $characterName ?';
  }

  @override
  String get characterDeleteConfirmationBody =>
      'Cette action est définitive : le personnage et toutes ses données (sorts, inventaire, historique...) seront irrémédiablement supprimés.';

  @override
  String characterDeleteConfirmationMultipleTitle(int count) {
    return 'Supprimer ces $count personnages ?';
  }

  @override
  String get characterDeleteConfirmationMultipleBody =>
      'Cette action est définitive : les personnages et toutes leurs données (sorts, inventaire, historique...) seront irrémédiablement supprimés.';

  @override
  String get characterDeleteConfirmationCancelButton => 'Annuler';

  @override
  String get characterDeleteConfirmationConfirmButton => 'Supprimer';

  @override
  String characterDeleteConfirmationMultipleConfirmButton(int count) {
    return 'Supprimer ($count)';
  }

  @override
  String characterSelectionActionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnages sélectionnés',
      one: '1 personnage sélectionné',
      zero: 'Aucun personnage sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get characterSelectionActionBarCancelButton => 'Annuler';

  @override
  String get characterSelectionActionBarDeleteButton => 'Supprimer';

  @override
  String characterNameTagChipSemanticLabel(String name) {
    return '$name, voir le détail';
  }

  @override
  String get characterDetailTabCharacterLabel => 'PERSO';

  @override
  String get characterDetailTabCharacterTitle => 'FICHE';

  @override
  String get characterDetailTabSkillsLabel => 'APT.';

  @override
  String get characterDetailTabSkillsTitle => 'APTITUDES';

  @override
  String get characterDetailTabSpellsLabel => 'SORTS';

  @override
  String get characterDetailTabSpellsTitle => 'SORTS';

  @override
  String get characterDetailTabEquipmentLabel => 'ÉQUIP.';

  @override
  String get characterDetailTabEquipmentTitle => 'ÉQUIPEMENT';

  @override
  String get characterDetailTabInventoryLabel => 'SAC';

  @override
  String get characterDetailTabInventoryTitle => 'SAC';

  @override
  String get characterDetailTabStoryTitle => 'HISTOIRE';

  @override
  String get characterDetailHistoryButtonLabel => 'Histoire';

  @override
  String get characterEquipmentSummaryRowStealthLabel => 'DISCRÉTION';

  @override
  String get characterEquipmentSummaryRowStealthNormalValue => 'Normale';

  @override
  String get characterEquipmentSummaryRowStealthDisadvantageValue =>
      'Désavantage';

  @override
  String get characterEquipmentSummaryRowLoadLabel => 'CHARGE';

  @override
  String characterEquipmentSummaryRowLoadValue(String weight) {
    return '$weight kg';
  }

  @override
  String get characterEquipmentSummaryRowAttunedLabel => 'HARMONISÉS';

  @override
  String characterEquipmentSummaryRowAttunedValue(int count, int cap) {
    return '$count / $cap';
  }

  @override
  String get characterEquipmentRadialCirclePrincipalWeaponLabel =>
      'ARME PRINC.';

  @override
  String get characterEquipmentRadialCircleArmorLabel => 'ARMURE';

  @override
  String get characterEquipmentRadialCircleShieldLabel => 'BOUCLIER';

  @override
  String get characterEquipmentRadialCircleAccessoryLabel => 'ACCESSOIRE';

  @override
  String get characterEquipmentRadialCircleAttunedLabel => 'HARMONISÉ';

  @override
  String get characterEquipmentRadialCircleEmptyPillValue => 'Libre';

  @override
  String characterEquipmentRadialCircleArmorPillValue(int acBase) {
    return 'CA $acBase';
  }

  @override
  String characterEquipmentRadialCircleShieldPillValue(int acBase) {
    return '+$acBase CA';
  }

  @override
  String characterEquipmentRadialCircleOverflowSemantics(int total) {
    return '$total accessoires portés au total';
  }

  @override
  String get characterInactiveWeaponSetRowPrincipalLabel => 'ARME PRINCIPALE';

  @override
  String get characterInactiveWeaponSetRowSecondaryLabel => 'ARME SECONDAIRE';

  @override
  String get characterInactiveWeaponSetRowEmptyValue => 'Aucune arme équipée';

  @override
  String characterInactiveWeaponSetRowMultipleValue(int count) {
    return '$count armes équipées';
  }

  @override
  String get characterInactiveWeaponSetRowSwapAction => 'Échanger';

  @override
  String characterInactiveWeaponSetRowSwapSemantics(String setLabel) {
    return 'Échanger le set d\'armes actif pour $setLabel';
  }

  @override
  String get characterWornEquipmentCardTitle => 'ÉQUIPEMENT PORTÉ';

  @override
  String get characterWornEquipmentCardEmptyMessage =>
      'Aucun équipement porté pour le moment.';

  @override
  String get characterWornEquipmentCardWeaponSetPrincipalLabel =>
      'Arme principale';

  @override
  String get characterWornEquipmentCardWeaponSetSecondaryLabel =>
      'Arme secondaire';

  @override
  String characterWornEquipmentCardArmorSubtitle(
    String categoryLabel,
    int acBase,
  ) {
    return '$categoryLabel · CA $acBase + Dex';
  }

  @override
  String get characterWornEquipmentCardShieldDescriptor => 'Main secondaire';

  @override
  String characterWornEquipmentCardShieldSubtitle(int acBase) {
    return 'Main secondaire · +$acBase CA';
  }

  @override
  String characterWornEquipmentCardWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get characterDetailHelpTooltip => 'Aide';

  @override
  String get characterDetailMoreOptionsTooltip => 'Plus d\'options';

  @override
  String get characterDetailSearchTooltip => 'Rechercher';

  @override
  String get characterDetailMenuExportXml => 'Exporter en XML';

  @override
  String get characterDetailLoadErrorMessage =>
      'Impossible de charger ce personnage. Réessayez.';

  @override
  String get characterDetailInitiativeLabel => 'Initiative';

  @override
  String get characterDetailHpUpdateErrorMessage =>
      'Impossible de mettre à jour les PV. Réessayez.';

  @override
  String get characterDetailHpSyncErrorMessage =>
      'Impossible de synchroniser les PV. Réessayez.';

  @override
  String characterDetailFeatureUseSuccessMessage(String featureName) {
    return '$featureName utilisée.';
  }

  @override
  String get characterDetailFeatureUseErrorMessage =>
      'Impossible d\'utiliser cette aptitude. Réessayez.';

  @override
  String get characterDetailFeatureSyncErrorMessage =>
      'Impossible de synchroniser les aptitudes de classe. Réessayez.';

  @override
  String characterDetailFeatUseSuccessMessage(String featName) {
    return '$featName utilisé.';
  }

  @override
  String get characterDetailFeatUseErrorMessage =>
      'Impossible d\'utiliser ce don. Réessayez.';

  @override
  String get characterDetailFeatSyncErrorMessage =>
      'Impossible de synchroniser les dons. Réessayez.';

  @override
  String characterDetailRaceTraitUseSuccessMessage(String traitName) {
    return '$traitName utilisé.';
  }

  @override
  String get characterDetailRaceTraitUseErrorMessage =>
      'Impossible d\'utiliser ce trait. Réessayez.';

  @override
  String get characterDetailRaceTraitSyncErrorMessage =>
      'Impossible de synchroniser les traits raciaux. Réessayez.';

  @override
  String get characterDetailOfflineQueuedMessage =>
      'Hors ligne : sera synchronisé dès que la connexion revient.';

  @override
  String get characterDetailRestAlreadyPendingMessage =>
      'Un repos est déjà en attente de synchronisation pour ce personnage. Attendez le retour de la connexion avant d\'en faire un autre.';

  @override
  String get characterDetailArmorClassAdjustErrorMessage =>
      'Impossible d\'ajuster la Classe d\'Armure. Réessayez.';

  @override
  String get characterVitalsCardRestButton => 'Repos';

  @override
  String get characterVitalsCardHpLabel => 'POINTS DE VIE';

  @override
  String characterRadialHubHpPillValue(int current, int max) {
    return '$current / $max PV';
  }

  @override
  String characterVitalsCardTemporaryHpChip(int amount) {
    return '+$amount PV temp.';
  }

  @override
  String get characterVitalsCardZeroHpLabel => 'À 0 PV';

  @override
  String get characterVitalsCardLevelUpLink => 'Monter de niveau';

  @override
  String get characterClassesSheetTitle => 'Classes & niveaux';

  @override
  String characterClassesSheetTotalLevel(int level) {
    return 'Niveau total $level';
  }

  @override
  String get characterClassesSheetPrimaryBadge => 'PRINCIPALE';

  @override
  String characterClassesSheetHitDieLabel(int hitDie) {
    return 'Dé de vie : d$hitDie';
  }

  @override
  String characterClassesSheetLevelLabel(int level) {
    return 'Niveau $level';
  }

  @override
  String get characterLevelBubbleAbbreviation => 'NIV.';

  @override
  String get characterStatPillsSpeedLabel => 'VITESSE';

  @override
  String get characterStatPillsArmorClassLabel => 'CA';

  @override
  String get characterStatPillsInitiativeLabel => 'INITIATIVE';

  @override
  String get characterStatPillsInspirationLabel => 'INSPIRATION';

  @override
  String characterStatPillsSpeedValue(double speed) {
    final intl.NumberFormat speedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String speedString = speedNumberFormat.format(speed);

    return '$speedString m';
  }

  @override
  String get characterAbilityAbbreviationStr => 'For';

  @override
  String get characterAbilityAbbreviationDex => 'Dex';

  @override
  String get characterAbilityAbbreviationCon => 'Con';

  @override
  String get characterAbilityAbbreviationInt => 'Int';

  @override
  String get characterAbilityAbbreviationWis => 'Sag';

  @override
  String get characterAbilityAbbreviationCha => 'Cha';

  @override
  String get characterSavingThrowsCardTitle => 'JETS DE SAUVEGARDE';

  @override
  String get characterSkillsCardTitle => 'LES 18 COMPÉTENCES';

  @override
  String get characterSkillsCardMasteredLegend => 'maîtrisée';

  @override
  String get characterAppearanceCardTitle => 'APPARENCE PHYSIQUE';

  @override
  String get characterAppearanceCardSexeLabel => 'Sexe';

  @override
  String get characterAppearanceCardAgeLabel => 'Âge';

  @override
  String get characterAppearanceCardHeightLabel => 'Taille';

  @override
  String get characterAppearanceCardWeightLabel => 'Poids';

  @override
  String get characterAppearanceCardEyesLabel => 'Yeux';

  @override
  String get characterAppearanceCardSkinLabel => 'Peau';

  @override
  String get characterAppearanceCardHairLabel => 'Cheveux';

  @override
  String get characterSkillsTabBodySegmentSkills => 'Compétences';

  @override
  String get characterSkillsTabBodySegmentAbilities => 'Aptitudes';

  @override
  String get characterSkillsTabBodySearchHint => 'Rechercher une compétence';

  @override
  String characterSkillsTabBodyNoMatchMessage(String query) {
    return 'Aucune compétence pour « $query ».';
  }

  @override
  String get connectionErrorStateBannerTitle => 'CONNEXION';

  @override
  String get connectionErrorStateTitle => 'Connexion impossible';

  @override
  String get connectionErrorStateBody =>
      'Vérifie ta connexion internet et réessaie. Tes personnages restent disponibles hors ligne — les modifications se synchroniseront automatiquement dès le retour du réseau.';

  @override
  String get connectionErrorStateRetryButton => 'Réessayer';

  @override
  String get connectionErrorStateContinueOfflineLabel => 'Continuer hors ligne';

  @override
  String get connectionErrorStateContinueOfflineTooltip =>
      'Bientôt disponible : la lecture hors ligne de tes personnages arrive avec une prochaine mise à jour. Pour l\'instant, une connexion est nécessaire pour charger tes personnages.';

  @override
  String get hpAdjustmentSheetTitle => 'Ajuster les PV';

  @override
  String get hpAdjustmentSheetDamageOption => 'Dégâts';

  @override
  String get hpAdjustmentSheetHealOption => 'Soins';

  @override
  String get hpAdjustmentSheetTemporaryOption => 'PV temp.';

  @override
  String get hpAdjustmentSheetCancelButton => 'Annuler';

  @override
  String get hpAdjustmentSheetDamageApplyButton => 'Infliger';

  @override
  String get hpAdjustmentSheetHealApplyButton => 'Soigner';

  @override
  String get hpAdjustmentSheetTemporaryApplyButton => 'Ajouter';

  @override
  String get addRewardSheetTitle => 'Ajouter une récompense';

  @override
  String get addRewardSheetCurrencyLabel => 'Monnaie';

  @override
  String get addRewardSheetItemsLabel => 'Objets';

  @override
  String get addRewardSheetAddItemLabel => 'Ajouter un objet';

  @override
  String get addRewardSheetCancelButton => 'Annuler';

  @override
  String get addRewardSheetApplyButton => 'Ajouter la récompense';

  @override
  String addRewardSheetItemQuantityLabel(String name, int quantity) {
    return '$name × $quantity';
  }

  @override
  String get restSheetTitle => 'Repos';

  @override
  String restSheetCurrentHpLabel(int currentHp, int maxHp) {
    return 'PV actuels : $currentHp / $maxHp';
  }

  @override
  String get restSheetShortOption => 'Repos court';

  @override
  String get restSheetLongOption => 'Repos long';

  @override
  String get restSheetCancelButton => 'Annuler';

  @override
  String get restSheetApplyButton => 'Appliquer';

  @override
  String get restSheetPreparedSpellsTitle => 'SORTS PRÉPARÉS';

  @override
  String get restSheetKeepListOption => 'Garder ma liste';

  @override
  String get restSheetChangeSpellsOption => 'Changer mes sorts';

  @override
  String get restSheetChangeSpellsHelper =>
      'Après le repos, la liste de vos sorts s\'ouvre pour choisir ceux à préparer.';

  @override
  String get restSheetKeepListHelper =>
      'Vos sorts préparés restent les mêmes après le repos.';

  @override
  String get restSheetLongHelpText =>
      'Restaure les PV au maximum, réinitialise les emplacements de sorts et recharge toutes les aptitudes.';

  @override
  String get restSheetLongHelpTextWithoutSpellSlots =>
      'Restaure les PV au maximum et recharge toutes les aptitudes.';

  @override
  String get restSheetAfterRestHpTileLabel => 'PV après repos';

  @override
  String get restSheetSpellSlotsTileLabel => 'Emplacements';

  @override
  String get restSheetSpellSlotsTileValue => 'Tous récupérés';

  @override
  String get restSheetHitDiceSectionTitle => 'Dés de vie';

  @override
  String restSheetHitDiceTileValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récupérés',
      one: '1 récupéré',
      zero: '0 récupéré',
    );
    return '$_temp0';
  }

  @override
  String get restSheetTemporaryHpTileLabel => 'PV temporaires';

  @override
  String get restSheetTemporaryHpTileValue => 'Retirés';

  @override
  String restSheetHitDiceAvailableLabel(int remaining, int total, int hitDie) {
    return 'Dés de vie disponibles : $remaining/$total (d$hitDie)';
  }

  @override
  String get restSheetDiceToSpendLabel => 'Dés à dépenser';

  @override
  String get restSheetNoHitDiceAvailable =>
      'Aucun dé de vie disponible. Le repos court reste gratuit — aucune action supplémentaire requise.';

  @override
  String get restSheetRollMethodOption => 'Lancer les dés';

  @override
  String get restSheetAverageMethodOption => 'Valeur moyenne';

  @override
  String get restSheetRerollLink => 'Relancer les dés';

  @override
  String get restSheetAverageFormulaHint =>
      '(moitié du dé arrondie au supérieur, +1, par dé)';

  @override
  String get restSheetAlreadyMaxHpMessage =>
      'PV déjà au maximum : ce repos ne restaurera aucun PV supplémentaire.';

  @override
  String get restSheetHpRestoredTileLabel => 'PV restaurés';

  @override
  String restSheetHpRestoredTileValue(int gain) {
    String _temp0 = intl.Intl.pluralLogic(
      gain,
      locale: localeName,
      other: '+$gain',
      zero: 'Aucun',
    );
    return '$_temp0';
  }

  @override
  String restSheetPoolRolledLabel(String className, int hitDie) {
    return '$className (d$hitDie)';
  }

  @override
  String restSheetRecoveredAllocationTitle(int count) {
    return 'Dés de vie récupérés : $count — répartissez-les entre vos classes';
  }

  @override
  String restSheetSpentDiceLabel(int spent) {
    return '$spent dépensé(s)';
  }

  @override
  String restSheetRemainingToAllocateLabel(int remaining) {
    return 'Reste à répartir : $remaining';
  }

  @override
  String diceRollSheetFormula(int roll, String modifier, int total) {
    return 'd20 ($roll) $modifier = $total';
  }

  @override
  String get diceRollSheetRerollButton => 'Relancer';

  @override
  String get armorClassBonusSheetTitle => 'Ajustement de CA';

  @override
  String get armorClassBonusSheetBonusOption => 'Bonus';

  @override
  String get armorClassBonusSheetMalusOption => 'Malus';

  @override
  String get armorClassBonusSheetClearButton => 'Effacer';

  @override
  String get armorClassBonusSheetValidateButton => 'Valider';

  @override
  String get levelUpScreenEyebrow => 'MONTÉE DE NIVEAU';

  @override
  String get levelUpScreenLevelReachedEyebrow => 'NIVEAU ATTEINT';

  @override
  String levelUpScreenLevelLabel(int level) {
    return 'NIVEAU $level';
  }

  @override
  String get levelUpScreenComingSoonSnackBar => 'Bientôt disponible';

  @override
  String get levelUpScreenGenericApplyError =>
      'Impossible d\'enregistrer la montée de niveau. Réessayez.';

  @override
  String get levelUpScreenGenericLoadError =>
      'Impossible de charger les données de montée de niveau. Réessayez.';

  @override
  String get levelUpScreenClassDecisionInstruction =>
      'Choisissez comment ce niveau s\'applique.';

  @override
  String levelUpScreenContinueClassOptionTitle(String className) {
    return 'Continuer en $className';
  }

  @override
  String get levelUpScreenContinueClassBlockedSubtitle =>
      'Ce niveau nécessite un choix pas encore disponible dans l\'app.';

  @override
  String levelUpScreenContinueClassSubtitle(int currentLevel, int nextLevel) {
    return 'Vous progressez dans votre voie actuelle (niveau $currentLevel → $nextLevel).';
  }

  @override
  String levelUpScreenMulticlassOptionTitle(String className) {
    return 'Se multiclasser en $className';
  }

  @override
  String levelUpScreenMulticlassOptionSubtitle(String abilities) {
    return 'Vous débutez au niveau 1 dans cette classe. Prérequis rempli : $abilities.';
  }

  @override
  String levelUpScreenMulticlassInfoBanner(String className) {
    return 'Nouvelle classe : $className (niveau 1)';
  }

  @override
  String get levelUpScreenUpcomingStepsTitle =>
      'À venir dans les prochaines étapes';

  @override
  String levelUpScreenUpcomingChoiceStep(String choiceLabel) {
    return 'Un choix de $choiceLabel vous attendra';
  }

  @override
  String get levelUpScreenUpcomingSpellsStep =>
      'Vos emplacements de sorts vont évoluer';

  @override
  String get levelUpScreenUpcomingInvocationsStep =>
      'De nouvelles invocations vous attendront';

  @override
  String get levelUpScreenUpcomingElementalDisciplinesStep =>
      'De nouvelles disciplines élémentaires vous attendront';

  @override
  String get levelUpScreenUpcomingManeuversStep =>
      'De nouvelles manœuvres vous attendront';

  @override
  String get levelUpScreenUpcomingArcaneShotsStep =>
      'De nouveaux tirs arcaniques vous attendront';

  @override
  String get levelUpScreenUpcomingRunesStep =>
      'De nouvelles runes vous attendront';

  @override
  String get levelUpScreenUpcomingInfusionsStep => 'Vos infusions vont évoluer';

  @override
  String get levelUpScreenContinueButton => 'Continuer';

  @override
  String get levelUpScreenBackButton => 'Retour';

  @override
  String get levelUpScreenNewFeatureTitle => 'Nouvelle aptitude';

  @override
  String get levelUpScreenNewProficiencyTitle => 'Nouvelle maîtrise';

  @override
  String levelUpScreenHpStepLabel(int totalSteps) {
    return 'Étape 1 sur $totalSteps · Points de vie';
  }

  @override
  String get levelUpScreenMaxHpTitle => 'Points de vie maximum';

  @override
  String levelUpScreenMaxHpDelta(int oldHp, int newHp, int gain) {
    return '$oldHp → $newHp (+$gain)';
  }

  @override
  String levelUpScreenHitDieMulticlassLabel(String className, int hitDie) {
    return 'Dé de vie de $className (niveau 1) : d$hitDie';
  }

  @override
  String levelUpScreenHitDieClassLabel(int hitDie) {
    return 'Dé de vie de la classe : d$hitDie';
  }

  @override
  String levelUpScreenRollHitDieOption(int hitDie) {
    return 'Lancer le dé (d$hitDie)';
  }

  @override
  String levelUpScreenAverageHitDieOption(int average) {
    return 'Valeur moyenne ($average)';
  }

  @override
  String levelUpScreenConstitutionModifierLabel(String modifier) {
    return '$modifier modificateur de Constitution';
  }

  @override
  String get levelUpScreenRerollDieLink => 'Relancer le dé';

  @override
  String get levelUpScreenAverageDieFormulaHint =>
      '(moitié du dé arrondie au supérieur, +1)';

  @override
  String get levelUpScreenLevelHistoryLink => 'Voir l\'historique des niveaux';

  @override
  String levelUpScreenAbilitiesStepLabel(int totalSteps) {
    return 'Étape 2 sur $totalSteps · Aptitudes de classe';
  }

  @override
  String levelUpScreenAbilitiesStepLabelWithProficiencies(int totalSteps) {
    return 'Étape 2 sur $totalSteps · Aptitudes & maîtrises';
  }

  @override
  String get levelUpScreenAutomaticFeaturesLabel =>
      'Vous obtenez automatiquement :';

  @override
  String get levelUpScreenMulticlassProficienciesLabel =>
      'Maîtrises de multiclassage :';

  @override
  String levelUpScreenChoiceStepLabel(int totalSteps, String choiceLabel) {
    return 'Étape 3 sur $totalSteps · $choiceLabel';
  }

  @override
  String get levelUpScreenChoiceKindAbilityScoreImprovement =>
      'Amélioration ou don';

  @override
  String get levelUpScreenChoiceKindSubclass => 'Sous-classe';

  @override
  String get levelUpScreenChoiceKindFightingStyle => 'Style de combat';

  @override
  String get levelUpScreenChoiceKindFavoredEnemy => 'Ennemi juré';

  @override
  String get levelUpScreenChoiceKindPact => 'Faveur de pacte';

  @override
  String get levelUpScreenChooseSubclassInstruction =>
      'Choisissez une sous-classe.';

  @override
  String get levelUpScreenChooseFightingStyleInstruction =>
      'Choisissez un style de combat.';

  @override
  String get levelUpScreenChooseFavoredEnemyInstruction =>
      'Choisissez un ennemi juré.';

  @override
  String get levelUpScreenChoosePactInstruction =>
      'Choisissez votre Faveur de pacte.';

  @override
  String get levelUpScreenChooseProgressionInstruction =>
      'Choisissez comment progresser.';

  @override
  String get levelUpScreenAllocateAbilityOption => 'Répartir +2';

  @override
  String get levelUpScreenChooseFeatOption => 'Choisir un don';

  @override
  String get levelUpScreenChooseFeatInstruction => 'Choisissez un don.';

  @override
  String levelUpScreenFeatAbilityIncreaseLabel(String featName) {
    return 'Caractéristique augmentée par $featName (+1) :';
  }

  @override
  String levelUpScreenAllocateBudgetInstruction(int budget) {
    return 'Répartissez $budget points entre vos caractéristiques.';
  }

  @override
  String levelUpScreenPointsRemainingLabel(int remaining, int budget) {
    return 'Points restants : $remaining/$budget';
  }

  @override
  String get levelUpScreenAllPointsAllocatedLabel =>
      'Tous les points sont répartis.';

  @override
  String levelUpScreenAbilityScoreDelta(int oldScore, int newScore, int alloc) {
    return '$oldScore → $newScore (+$alloc)';
  }

  @override
  String levelUpScreenSpellSlotsStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Emplacements de sorts';
  }

  @override
  String get levelUpScreenSpellSlotsRecalculatedLabel =>
      'Vos emplacements de sorts sont recalculés :';

  @override
  String get levelUpScreenNoSpellSlotsAtThisLevel =>
      'Aucun emplacement de sorts à ce niveau.';

  @override
  String levelUpScreenSpellsStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Sorts';
  }

  @override
  String get levelUpScreenCantripTab => 'Mineurs';

  @override
  String get levelUpScreenSpellsTab => 'Sorts';

  @override
  String get levelUpScreenPactTab => 'Grimoire';

  @override
  String get levelUpScreenKnownCantripsTitle => 'SORTS MINEURS CONNUS';

  @override
  String get levelUpScreenShadowBookTitle => 'LIVRE DES OMBRES';

  @override
  String get levelUpScreenKnownSpellsTitle => 'NOUVEAUX SORTS CONNUS';

  @override
  String levelUpScreenQuotaBadge(int selected, int quota) {
    return '$selected / $quota';
  }

  @override
  String levelUpScreenSpellMetaLineWithLevel(String metaLine, int level) {
    return '$metaLine (niveau $level)';
  }

  @override
  String levelUpScreenPatronSpellSubtitle(String baseSubtitle) {
    return '$baseSubtitle · Patron';
  }

  @override
  String levelUpScreenInvocationsStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Invocations';
  }

  @override
  String get levelUpScreenKnownInvocationsTitle => 'INVOCATIONS CONNUES';

  @override
  String get levelUpScreenNoMoreInvocationsMessage =>
      'Vous connaissez déjà toutes les invocations occultistes disponibles.';

  @override
  String levelUpScreenElementalDisciplinesStepLabel(
    int stepNumber,
    int totalSteps,
  ) {
    return 'Étape $stepNumber sur $totalSteps · Disciplines élémentaires';
  }

  @override
  String get levelUpScreenKnownElementalDisciplinesTitle =>
      'DISCIPLINES ÉLÉMENTAIRES CONNUES';

  @override
  String get levelUpScreenNoMoreElementalDisciplinesMessage =>
      'Vous connaissez déjà toutes les disciplines élémentaires disponibles à ce niveau.';

  @override
  String levelUpScreenManeuversStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Manœuvres';
  }

  @override
  String get levelUpScreenKnownManeuversTitle => 'MANŒUVRES CONNUES';

  @override
  String get levelUpScreenNoMoreManeuversMessage =>
      'Vous connaissez déjà toutes les manœuvres disponibles.';

  @override
  String levelUpScreenArcaneShotsStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Tirs arcaniques';
  }

  @override
  String get levelUpScreenKnownArcaneShotsTitle => 'TIRS ARCANIQUES CONNUS';

  @override
  String get levelUpScreenNoMoreArcaneShotsMessage =>
      'Vous connaissez déjà tous les tirs arcaniques disponibles.';

  @override
  String levelUpScreenRunesStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Runes';
  }

  @override
  String get levelUpScreenKnownRunesTitle => 'RUNES CONNUES';

  @override
  String get levelUpScreenNoMoreRunesMessage =>
      'Vous connaissez déjà toutes les runes disponibles.';

  @override
  String levelUpScreenInfusionsStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Infusions';
  }

  @override
  String get levelUpScreenNewInfusionsTitle => 'NOUVELLES INFUSIONS';

  @override
  String get levelUpScreenNoMoreInfusionsMessage =>
      'Vous connaissez déjà toutes les infusions disponibles.';

  @override
  String get levelUpScreenReplaceInfusionOptionalTitle =>
      'REMPLACER UNE INFUSION (OPTIONNEL)';

  @override
  String get levelUpScreenReplacedByLabel => 'REMPLACÉE PAR';

  @override
  String levelUpScreenMetamagicStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Métamagie';
  }

  @override
  String get levelUpScreenNewMetamagicOptionsTitle =>
      'NOUVELLES OPTIONS DE MÉTAMAGIE';

  @override
  String get levelUpScreenNoMoreMetamagicMessage =>
      'Vous connaissez déjà toutes les options de Métamagie disponibles.';

  @override
  String get levelUpScreenReplaceMetamagicOptionalTitle =>
      'REMPLACER UNE OPTION (OPTIONNEL)';

  @override
  String levelUpScreenExpertiseStepLabel(int stepNumber, int totalSteps) {
    return 'Étape $stepNumber sur $totalSteps · Expertise';
  }

  @override
  String get levelUpScreenExpertiseSkillsTitle => 'COMPÉTENCES EN EXPERTISE';

  @override
  String get levelUpScreenThievesToolsLabel => 'Outils de voleur';

  @override
  String get levelUpScreenThievesToolsSubstitutionHint =>
      'Substitue une des places d\'Expertise à la maîtrise des outils de voleur.';

  @override
  String get levelUpScreenNoExpertiseCandidatesMessage =>
      'Aucune compétence déjà maîtrisée à faire passer en Expertise.';

  @override
  String levelUpScreenDraconicAncestryStepLabel(
    int stepNumber,
    int totalSteps,
  ) {
    return 'Étape $stepNumber sur $totalSteps · Ascendance draconique';
  }

  @override
  String get levelUpScreenDamageTypeTitle => 'TYPE DE DÉGÂTS';

  @override
  String get levelUpScreenNewSpellSlotsTitle =>
      'Nouveaux emplacements de sorts';

  @override
  String get levelUpScreenReinforcedSpellSlotsTitle =>
      'Emplacements de sorts renforcés';

  @override
  String levelUpScreenSpellSlotUnlockedSubtitle(int spellLevel) {
    return 'Niveau $spellLevel débloqué';
  }

  @override
  String levelUpScreenSpellSlotReinforcedSubtitle(
    int spellLevel,
    int oldTotal,
    int newTotal,
    int delta,
  ) {
    return 'Niveau $spellLevel : $oldTotal → $newTotal (+$delta)';
  }

  @override
  String get levelUpScreenPactMagicUnlockedTitle => 'Magie de pacte débloquée';

  @override
  String levelUpScreenPactMagicUnlockedSubtitle(int slotLevel, int charges) {
    return 'Niveau $slotLevel · $charges charge(s)';
  }

  @override
  String get levelUpScreenPactChargesReinforcedTitle =>
      'Charges de pacte renforcées';

  @override
  String levelUpScreenPactChargesReinforcedSubtitle(
    int oldCharges,
    int newCharges,
    int slotLevel,
  ) {
    return '$oldCharges → $newCharges charges (niveau $slotLevel)';
  }

  @override
  String get levelUpScreenPactChargesImprovedTitle =>
      'Charges de pacte améliorées';

  @override
  String levelUpScreenPactChargesImprovedSubtitle(
    int oldSlotLevel,
    int newSlotLevel,
    int newCharges,
  ) {
    return 'Niveau $oldSlotLevel → $newSlotLevel ($newCharges charges)';
  }

  @override
  String levelUpScreenPactChargesBothSubtitle(
    int oldCharges,
    int newCharges,
    int oldSlotLevel,
    int newSlotLevel,
  ) {
    return '$oldCharges → $newCharges charges, niveau $oldSlotLevel → $newSlotLevel';
  }

  @override
  String get levelUpScreenFeatSummaryTitle => 'Don';

  @override
  String levelUpScreenFeatAbilityBonusSubtitle(
    String featName,
    String abilityLabel,
  ) {
    return '$featName ($abilityLabel +1)';
  }

  @override
  String levelUpScreenAbilityAllocationSummaryItem(String label, int amount) {
    return '$label +$amount';
  }

  @override
  String get levelUpScreenAbilityScoreImprovementTitle =>
      'Amélioration de caractéristique';

  @override
  String get levelUpScreenNewCantripsTitle => 'Nouveaux sorts mineurs';

  @override
  String get levelUpScreenNewSpellsLearnedTitle => 'Nouveaux sorts appris';

  @override
  String get levelUpScreenShadowBookGainTitle => 'Livre des ombres';

  @override
  String get levelUpScreenFamiliarAddedTitle => 'Appel de familier ajouté';

  @override
  String get levelUpScreenChainPactSubtitle => 'Pacte de la chaîne';

  @override
  String get levelUpScreenRacialInnateSpellTitle => 'Sort inné racial';

  @override
  String levelUpScreenNewInvocationsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouvelles invocations occultistes',
      one: 'Nouvelle invocation occultiste',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewElementalDisciplinesSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouvelles disciplines élémentaires',
      one: 'Nouvelle discipline élémentaire',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewManeuversSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouvelles manœuvres',
      one: 'Nouvelle manœuvre',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewArcaneShotsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouveaux tirs arcaniques',
      one: 'Nouveau tir arcanique',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewRunesSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouvelles runes',
      one: 'Nouvelle rune',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewInfusionsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouvelles infusions',
      one: 'Nouvelle infusion',
    );
    return '$_temp0';
  }

  @override
  String get levelUpScreenInfusionSwapTitle => 'Infusion remplacée';

  @override
  String levelUpScreenSwapSubtitle(String removedName, String addedName) {
    return '$removedName → $addedName';
  }

  @override
  String levelUpScreenNewMetamagicOptionsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nouvelles options de Métamagie',
      one: 'Nouvelle option de Métamagie',
    );
    return '$_temp0';
  }

  @override
  String get levelUpScreenMetamagicSwapTitle => 'Métamagie remplacée';

  @override
  String levelUpScreenExpertiseSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expertises',
      one: 'Expertise',
    );
    return '$_temp0';
  }

  @override
  String get levelUpScreenDraconicAncestryTitle => 'Ascendance draconique';

  @override
  String get levelUpScreenNoNewFeaturesMessage =>
      'Aucune nouvelle aptitude de classe à ce niveau.';

  @override
  String get levelUpScreenNoOptionAvailableMessage =>
      'Aucune option disponible pour ce choix.';

  @override
  String levelUpScreenBlockedLevelTitle(int level) {
    return 'Niveau $level : choix requis';
  }

  @override
  String get levelUpScreenBackToSheetButton => 'Retour à la fiche';

  @override
  String get levelUpScreenRetryButton => 'Réessayer';

  @override
  String get characterClassChoicesCardTitle => 'CHOIX DE CLASSE';

  @override
  String get characterClassChoicesCardSubclassLabel => 'Sous-classe';

  @override
  String characterClassChoicesCardSubclassLabelWithClass(String className) {
    return 'Sous-classe ($className)';
  }

  @override
  String get characterClassFeaturesCardTitle => 'APTITUDES DE CLASSE';

  @override
  String get characterClassFeaturesCardPassiveLabel => 'Passive';

  @override
  String characterClassFeaturesCardLevelBadge(int level) {
    return 'Niv. $level';
  }

  @override
  String characterClassFeaturesCardSpellBadgeSingular(String name) {
    return 'Sort : $name';
  }

  @override
  String get characterClassFeaturesCardExhaustedBadge => 'Épuisée';

  @override
  String characterClassFeaturesCardConcurrencyCapCounter(
    int activeCount,
    int cap,
  ) {
    return '$activeCount/$cap';
  }

  @override
  String characterClassFeaturesCardConcurrencyCapSemanticLabel(
    int activeCount,
    int cap,
  ) {
    return 'Bricolage magique : $activeCount objet(s) actif(s) sur $cap';
  }

  @override
  String get characterClassFeaturesCardMagicalTinkeringUseLabel => 'Utiliser';

  @override
  String get characterClassFeaturesCardInfusionManagementManageLabel => 'Gérer';

  @override
  String get characterFeatsCardTitle => 'DONS';

  @override
  String get characterFeatsCardExhaustedBadge => 'Épuisée';

  @override
  String get characterRacialTraitsCardTitle => 'TRAITS RACIAUX';

  @override
  String get characterRacialTraitsCardPassiveLabel => 'Passive';

  @override
  String get characterRacialTraitsCardExhaustedBadge => 'Épuisée';

  @override
  String characterRacialTraitsCardSpellBadgeSingular(String name) {
    return 'Sort : $name';
  }

  @override
  String characterRacialTraitsCardSpellBadgePlural(String names) {
    return 'Sorts : $names';
  }

  @override
  String get characterRaceChoicesCardTitle => 'CHOIX DE RACE';

  @override
  String get characterRaceChoicesCardSkillLabel => 'Compétence';

  @override
  String get characterRaceChoicesCardToolLabel => 'Outil';

  @override
  String get characterProficienciesCardTitle => 'MAÎTRISES';

  @override
  String get characterProficienciesCardArmorLabel => 'Armures';

  @override
  String get characterProficienciesCardWeaponsLabel => 'Armes';

  @override
  String get characterProficienciesCardToolsLabel => 'Outils';

  @override
  String get characterLanguagesCardTitle => 'LANGUES CONNUES';

  @override
  String get characterLanguagesCardSpokenLabel => 'Parlées';

  @override
  String get characterInvocationsCardTitle => 'INVOCATIONS CONNUES';

  @override
  String get characterPactWeaponCardTitle => 'ARME DE PACTE';

  @override
  String get characterPactWeaponCardCursedBladeText =>
      'Lame maudite : vous pouvez utiliser le Charisme à la place de la Force ou de la Dextérité pour l\'attaque et les dégâts.';

  @override
  String get characterPactWeaponCardReminderText =>
      'Invoquée par une action. Disparaît si elle reste à plus de 1,50 m de vous pendant 1 minute, ou si vous l\'invoquez à nouveau.';

  @override
  String get characterPactWeaponCardMagicWeaponChip => 'Arme magique';

  @override
  String get characterPactWeaponCardProficientChip => 'Maîtrisée';

  @override
  String get characterPactWeaponCardEmptyTitle => 'Aucune forme choisie';

  @override
  String get characterPactWeaponCardEmptyDescription =>
      'Choisissez la forme que prend votre arme lorsque vous l\'invoquez.';

  @override
  String get characterPactWeaponCardChooseFormButton => 'Choisir une forme';

  @override
  String get characterPactWeaponCardChangeFormButton => 'Changer de forme';

  @override
  String characterPactWeaponCardSemanticLabel(String name) {
    return 'Arme de pacte : $name';
  }

  @override
  String characterPactWeaponCardSemanticLabelWithDamage(
    String name,
    String damage,
  ) {
    return 'Arme de pacte : $name, $damage';
  }

  @override
  String get classFeatureActionSheetInfoLabel => 'Infos';

  @override
  String get classFeatureActionSheetUseLabel => 'Utiliser';

  @override
  String get classFeatureActionSheetExhaustedLabel => 'Épuisée';

  @override
  String classFeatureInfoPanelObtainedAtLevel(int level) {
    return 'Obtenue au niveau $level.';
  }

  @override
  String get classFeatureInfoPanelUsesLabel => 'Utilisations';

  @override
  String get classFeatureInfoPanelPassiveLabel => 'Passive';

  @override
  String get classFeatureUnlimitedLabel => 'Illimité';

  @override
  String get classFeatureInfoPanelDescriptionLabel => 'DESCRIPTION';

  @override
  String get classFeatureInfoPanelDescriptionUnavailable =>
      'Description indisponible.';

  @override
  String get classFeatureInfoPanelUseButton => 'Utiliser';

  @override
  String get classFeatureInfoPanelActivationLabel => 'Activation';

  @override
  String get classFeatureInfoPanelReactionTriggerLabel => 'Déclencheur';

  @override
  String get classFeatureInfoPanelRangeLabel => 'Portée';

  @override
  String get featureActivationActionLabel => 'Action';

  @override
  String get featureActivationActionBonusLabel => 'Action bonus';

  @override
  String get featureActivationReactionLabel => 'Réaction';

  @override
  String get featureActivationPassiveLabel => 'Passif';

  @override
  String featInfoPanelPrerequisiteLabel(String prerequisite) {
    return 'Prérequis : $prerequisite';
  }

  @override
  String get featInfoPanelActivationLabel => 'Activation';

  @override
  String get featInfoPanelReactionTriggerLabel => 'Déclencheur';

  @override
  String get featInfoPanelRangeLabel => 'Portée';

  @override
  String get featInfoPanelDescriptionLabel => 'DESCRIPTION';

  @override
  String get featInfoPanelUsesLabel => 'Utilisations';

  @override
  String get featInfoPanelUseButton => 'Utiliser';

  @override
  String get racialTraitInfoPanelDescriptionLabel => 'DESCRIPTION';

  @override
  String get racialTraitInfoPanelDescriptionUnavailable =>
      'Description indisponible.';

  @override
  String get racialTraitInfoPanelUsesLabel => 'Utilisations';

  @override
  String get racialTraitInfoPanelUseButton => 'Utiliser';

  @override
  String get proficiencyDetailPanelLoadErrorMessage =>
      'Impossible de charger le catalogue. Réessayez.';

  @override
  String get proficiencyDetailPanelNoNonMetallicShieldMessage =>
      'Aucun bouclier non métallique disponible dans le catalogue actuel.';

  @override
  String get proficiencyDetailPanelNoMatchingItemMessage =>
      'Aucun objet correspondant disponible dans le catalogue actuel.';

  @override
  String get proficiencyDetailPanelPropertiesLabel => 'Propriétés : ';

  @override
  String get proficiencyDetailPanelAcLabel => 'CA';

  @override
  String get proficiencyDetailPanelAcBaseLabel => 'CA de base';

  @override
  String get proficiencyDetailPanelDexBonusLabel => 'Bonus Dex';

  @override
  String get proficiencyDetailPanelStrengthRequirementLabel => 'Force requise';

  @override
  String get proficiencyDetailPanelStealthDisadvantageLabel =>
      'Désavantage discrétion';

  @override
  String get proficiencyDetailPanelYesLabel => 'Oui';

  @override
  String get pactWeaponPickerSheetTitle => 'Forme de l\'arme';

  @override
  String get pactWeaponPickerSheetSearchHint => 'Rechercher une arme...';

  @override
  String get pactWeaponPickerSheetLoadErrorMessage =>
      'Impossible de charger les armes. Réessayez.';

  @override
  String get pactWeaponPickerSheetEmptyMessage => 'Aucune arme disponible.';

  @override
  String get pactWeaponPickerSheetNoResultsMessage => 'Aucune arme trouvée.';

  @override
  String get weaponSlotPickerSheetTitle => 'Choisir un set';

  @override
  String get weaponSlotPickerSheetEmptyLabel => 'Vide';

  @override
  String get magicalTinkeringItemPickerSheetTitle => 'Choisir un objet';

  @override
  String get infusionManagementSheetTitle => 'Gérer mes infusions';

  @override
  String infusionManagementSheetCapLabel(int activeCount, int cap) {
    return '$activeCount/$cap objets infusés';
  }

  @override
  String infusionManagementSheetCapSemanticLabel(int activeCount, int cap) {
    return '$activeCount objets infusés sur $cap';
  }

  @override
  String get infusionManagementSheetRawReminder =>
      'Rappel RAW : une infusion ne peut être posée ou déplacée qu\'à la fin d\'un repos long.';

  @override
  String get infusionManagementSheetUnassignedLabel => 'Non assignée';

  @override
  String get infusionItemPickerSheetTitle => 'Choisir un objet';

  @override
  String get infusionItemPickerSheetEmptyMessage =>
      'Aucun objet non magique dans l\'inventaire.';

  @override
  String get magicalTinkeringItemPickerSheetEmptyMessage =>
      'Aucun objet non magique dans l\'inventaire.';

  @override
  String characterDetailMagicalTinkeringUseSuccessMessage(String itemName) {
    return '$itemName investi.';
  }

  @override
  String get characterDetailMagicalTinkeringUseErrorMessage =>
      'Impossible d\'investir cet objet. Réessayez.';

  @override
  String get characterInventoryTabBodyAddItemButtonLabel => 'Objet';

  @override
  String get characterInventoryTabBodyRewardButtonLabel => 'RÉCOMPENSE';

  @override
  String get characterInventoryTabBodyNoFilterMatchMessage =>
      'Aucun objet dans cette catégorie.';

  @override
  String get characterInventoryTabBodyShowAllButton => 'Tout afficher';

  @override
  String get characterInventoryTabBodyEquippedSectionTitle => 'ÉQUIPÉ';

  @override
  String get characterInventoryTabBodyBagSectionTitle => 'DANS LE SAC';

  @override
  String get characterInventoryTabBodyEmptyTitle => 'Inventaire vide';

  @override
  String get characterInventoryTabBodyEmptyMessage =>
      'Aucun objet dans cet inventaire pour l\'instant.';

  @override
  String characterInventoryTabBodySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objets',
      one: '1 objet',
    );
    return '$_temp0';
  }

  @override
  String characterInventoryCurrencyTileLabel(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'pp': 'PIÈCES DE PLATINE',
      'gp': 'PIÈCES D\'OR',
      'ep': 'PIÈCES D\'ÉLECTRUM',
      'sp': 'PIÈCES D\'ARGENT',
      'other': 'PIÈCES DE CUIVRE',
    });
    return '$_temp0';
  }

  @override
  String get characterInventoryHeaderAddTooltip =>
      'Ajouter un objet ou une récompense';

  @override
  String get characterInventorySearchHint => 'Rechercher un objet';

  @override
  String get characterInventorySearchClear => 'Effacer la recherche';

  @override
  String get characterInventorySearchClose => 'Fermer la recherche';

  @override
  String characterInventorySearchNoMatch(String query) {
    return 'Aucun objet pour « $query ».';
  }

  @override
  String characterInventoryRowCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'arme': 'Arme',
      'armure': 'Armure',
      'armure_legere': 'Armure légère',
      'armure_intermediaire': 'Armure intermédiaire',
      'armure_lourde': 'Armure lourde',
      'consommable': 'Consommable',
      'tresor': 'Trésor',
      'outil': 'Outil',
      'equipement_general': 'Divers',
      'objet_magique': 'Objet magique',
      'monture_vehicule': 'Monture/Véhicule',
      'personnalise': 'Objet personnalisé',
      'other': 'Équipement',
    });
    return '$_temp0';
  }

  @override
  String characterInventoryRowQuantity(int quantity) {
    return '×$quantity';
  }

  @override
  String characterInventoryRowArmorClass(int armorClass) {
    return 'CA $armorClass';
  }

  @override
  String characterInventoryRowShieldBonus(int bonus) {
    return '+$bonus CA';
  }

  @override
  String get characterInventoryRowToAttune => 'à harmoniser';

  @override
  String get characterInventoryRowSecondSetBadge => 'SET 2';

  @override
  String characterInventoryItemCardSubtitle(String category, int quantity) {
    return '$category · x$quantity';
  }

  @override
  String characterInventoryItemCardWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get characterInventoryCapacityGaugeTitle => 'CHARGE';

  @override
  String characterInventoryCapacityGaugeValueLabel(
    String weight,
    String capacity,
  ) {
    return '$weight / $capacity kg';
  }

  @override
  String get characterInventoryCapacityGaugeOverloadedWarning =>
      'Surchargé — poids supérieur à la capacité de transport.';

  @override
  String characterInventoryCapacityGaugeSemanticsLabel(
    String weight,
    String capacity,
  ) {
    return 'Charge : $weight kilogrammes sur $capacity kilogrammes';
  }

  @override
  String characterInventoryCapacityGaugeSemanticsLabelOverloaded(
    String weight,
    String capacity,
  ) {
    return 'Charge : $weight kilogrammes sur $capacity kilogrammes, surchargé';
  }

  @override
  String get characterEquippedWeaponsCardTitle => 'ARMES ÉQUIPÉES';

  @override
  String get characterEquippedWeaponsCardViewBagLink => 'Voir le sac ›';

  @override
  String get characterEquippedWeaponsCardEquipmentLink => 'Équipement ›';

  @override
  String get characterEquippedWeaponsCardPrimarySetTitle => 'SET PRINCIPAL';

  @override
  String get characterEquippedWeaponsCardSecondarySetTitle => 'SET SECONDAIRE';

  @override
  String get characterEquippedWeaponsCardEmptySetMessage =>
      'Aucune arme dans ce set.';

  @override
  String get characterEquippedWeaponsCardEmptyTitle => 'Aucune arme équipée';

  @override
  String get characterEquippedWeaponsCardEmptyDescription =>
      'Équipez une arme depuis l\'onglet Sac pour qu\'elle apparaisse ici.';

  @override
  String characterEquippedWeaponsCardSemanticsLabel(String name) {
    return 'Arme équipée : $name';
  }

  @override
  String characterEquippedWeaponsCardSemanticsRangeSuffix(String range) {
    return ', Portée : $range';
  }

  @override
  String characterEquippedWeaponsCardRangeValue(String rangeNormal) {
    return '$rangeNormal m';
  }

  @override
  String characterEquippedWeaponsCardRangeValueWithMax(
    String rangeNormal,
    String rangeMax,
  ) {
    return '$rangeNormal m (max $rangeMax m)';
  }

  @override
  String get characterEquippedWeaponsCardMeleeSubtitle => 'Corps à corps';

  @override
  String get characterEquippedWeaponsCardRangedSubtitle => 'Distance';

  @override
  String characterEquippedWeaponsCardRangedSubtitleValue(String rangeNormal) {
    return 'Distance $rangeNormal m';
  }

  @override
  String characterEquippedWeaponsCardRangedSubtitleValueWithMax(
    String rangeNormal,
    String rangeMax,
  ) {
    return 'Distance $rangeNormal / $rangeMax m';
  }

  @override
  String get characterEquippedWeaponsCardUnknownWeaponSubtitle => 'Arme';

  @override
  String characterEquippedWeaponsCardShieldArmorClassBadge(String bonus) {
    return '$bonus CA';
  }

  @override
  String get characterItemInfusionBadge => 'Infusion';

  @override
  String get characterEquippedWeaponsCardActiveSlotBadge => 'EN MAIN';

  @override
  String get characterEquippedWeaponsCardTakeInHandLink => 'Prendre en main';

  @override
  String get characterReadySpellsCardTitle => 'SORTS PRÊTS';

  @override
  String get characterReadySpellsCardManageLink => 'Gérer ›';

  @override
  String get characterReadySpellsCardEmptyMessage =>
      'Aucun sort prêt à être lancé pour l\'instant.';

  @override
  String characterReadySpellsCardAttackBadge(String attackBonus) {
    return 'Attaque $attackBonus';
  }

  @override
  String characterReadySpellsCardSaveDcBadge(int saveDc) {
    return 'DD $saveDc';
  }

  @override
  String get characterReadySpellsCardCantripMarker => 'M';

  @override
  String characterReadySpellsCardLevelSemanticsLabel(int level) {
    String _temp0 = intl.Intl.pluralLogic(
      level,
      locale: localeName,
      other: 'niveau $level',
      zero: 'sort mineur',
    );
    return '$_temp0';
  }

  @override
  String characterReadySpellsCardCastSemanticsLabel(String name) {
    return 'Lancer $name';
  }

  @override
  String characterReadySpellsCardChooseCastSemanticsLabel(String name) {
    return 'Choisir comment lancer $name';
  }

  @override
  String get characterReadySpellsCardFiendishLegacyTitle => 'Legs fiélon';

  @override
  String get addItemFlowCatalogEntryLabel => 'Depuis le catalogue';

  @override
  String get addItemFlowCustomEntryLabel => 'Objet personnalisé';

  @override
  String get addItemFlowRewardEntryLabel => 'Récompense';

  @override
  String get addItemFlowCatalogTitleSingle => 'Ajouter un objet';

  @override
  String get addItemFlowCatalogTitleMulti => 'Ajouter des objets';

  @override
  String get addItemFlowSearchHint => 'Rechercher un objet...';

  @override
  String get addItemFlowCatalogLoadErrorMessage =>
      'Impossible de charger le catalogue d\'objets. Réessayez.';

  @override
  String get addItemFlowCatalogOfflineMessage =>
      'Le catalogue d\'objets n\'est pas encore disponible : il n\'a jamais été chargé sur cet appareil et la connexion est indisponible. Vous pouvez ajouter un objet personnalisé dès maintenant, ou réessayer une fois reconnecté.';

  @override
  String get addItemFlowCatalogOfflineCustomButton =>
      'Ajouter un objet personnalisé';

  @override
  String get addItemFlowCatalogOfflineRetryButton => 'Réessayer';

  @override
  String get addItemFlowAddButtonLabel => 'Ajouter';

  @override
  String addItemFlowAddButtonLabelWithCount(int count) {
    return 'Ajouter ($count)';
  }

  @override
  String get addItemFlowNoResultsMessage => 'Aucun objet trouvé.';

  @override
  String addItemFlowCatalogItemSubtitleWithWeight(String cost, String weight) {
    return '$cost po · $weight kg';
  }

  @override
  String addItemFlowCatalogItemSubtitleNoWeight(String cost) {
    return '$cost po';
  }

  @override
  String addItemFlowQuantitySheetTitle(String itemName) {
    return 'Ajouter $itemName';
  }

  @override
  String get addItemFlowQuantitySheetAddButton => 'Ajouter';

  @override
  String get addItemFlowCustomSheetTitle => 'Objet personnalisé';

  @override
  String get addItemFlowCustomNameSectionLabel => 'Nom de l\'objet';

  @override
  String get addItemFlowCustomNameHint => 'Ex. Amulette de famille';

  @override
  String get addItemFlowCustomDescriptionSectionLabel => 'Description';

  @override
  String get addItemFlowCustomDescriptionHint =>
      'Ex. Un médaillon gravé aux armes de votre famille.';

  @override
  String get addItemFlowCustomTypeSectionLabel => 'Type d\'objet';

  @override
  String get addItemFlowCustomTypeSimpleOption => 'Objet simple';

  @override
  String get addItemFlowCustomTypeWeaponOption => 'Arme';

  @override
  String get addItemFlowCustomDiceSectionLabel => 'Dé de dégâts';

  @override
  String get addItemFlowCustomDiceNotationSeparator => 'd';

  @override
  String get addItemFlowCustomDamageTypeSectionLabel => 'Type de dégâts';

  @override
  String get addItemFlowCustomDamageTypeHint => 'Sélectionner';

  @override
  String get addItemFlowDamageTypeSlashingLabel => 'Tranchant';

  @override
  String get addItemFlowDamageTypePiercingLabel => 'Perforant';

  @override
  String get addItemFlowDamageTypeBludgeoningLabel => 'Contondant';

  @override
  String get addItemFlowCustomPropertiesSectionLabel => 'Propriétés';

  @override
  String get addItemFlowCustomPropertiesHint => 'Ex. légère, finesse';

  @override
  String get addItemFlowCustomPropertiesCaption =>
      'Séparez plusieurs propriétés par une virgule.';

  @override
  String get addItemFlowCustomQuantitySectionLabel => 'Quantité';

  @override
  String get addItemFlowCustomCancelButton => 'Annuler';

  @override
  String get addItemFlowCustomAddButton => 'Ajouter';

  @override
  String get itemActionSheetInfoLabel => 'Infos';

  @override
  String get itemActionSheetUseLabel => 'Utiliser';

  @override
  String get itemActionSheetEquipLabel => 'Équiper';

  @override
  String get itemActionSheetChangeSetLabel => 'Changer de set';

  @override
  String get itemActionSheetUnequipLabel => 'Déséquiper';

  @override
  String itemActionSheetAttunementCapReachedLabel(int cap) {
    return 'Limite ($cap) atteinte';
  }

  @override
  String get itemActionSheetRemoveLabel => 'Retirer';

  @override
  String itemActionSheetSubtitle(String category, int quantity) {
    return '$category · x$quantity';
  }

  @override
  String itemActionSheetRemoveConfirmationTitle(String itemName) {
    return 'Retirer $itemName ?';
  }

  @override
  String get itemActionSheetRemoveConfirmationBody =>
      'Cette action est définitive.';

  @override
  String get itemActionSheetRemoveConfirmationCancelButton => 'Annuler';

  @override
  String get itemActionSheetRemoveConfirmationConfirmButton => 'Retirer';

  @override
  String get itemInfoPanelWeightLabel => 'Poids unitaire';

  @override
  String itemInfoPanelWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get itemPriceLabel => 'Prix';

  @override
  String itemPriceValue(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String get itemPriceNotEstimatedValue => 'Non estimé';

  @override
  String get itemPriceOverriddenBadge => 'Modifié';

  @override
  String get itemPriceSetLink => 'Fixer un prix';

  @override
  String itemPriceOverrideSheetTitle(String itemName) {
    return 'Prix de $itemName';
  }

  @override
  String itemPriceOverrideOfficialCaption(String officialPrice) {
    return 'Prix officiel : $officialPrice';
  }

  @override
  String get itemPriceOverrideRemoveLink => 'Retirer la surcharge';

  @override
  String get itemPriceOverrideRemovedSnack => 'Prix réinitialisé.';

  @override
  String get itemPriceOverrideSaveButton => 'Enregistrer';

  @override
  String get customItemPriceSectionLabel => 'Prix';

  @override
  String get customItemPriceCurrencySectionLabel => 'Devise';

  @override
  String get itemInfoPanelInfusionLabel => 'Infusion';

  @override
  String get itemInfoPanelSetLabel => 'Set';

  @override
  String get itemInfoPanelAttackLabel => 'Attaque';

  @override
  String get itemInfoPanelDamageLabel => 'Dégâts';

  @override
  String get itemInfoPanelPropertiesLabel => 'Propriétés';

  @override
  String get itemInfoPanelRangeLabel => 'Portée';

  @override
  String itemInfoPanelRangeValue(String rangeNormal) {
    return '$rangeNormal m';
  }

  @override
  String itemInfoPanelRangeValueWithMax(String rangeNormal, String rangeMax) {
    return '$rangeNormal m (max $rangeMax m)';
  }

  @override
  String get itemInfoPanelArmorClassLabel => 'CA de base';

  @override
  String get itemInfoPanelDexBonusLabel => 'Bonus Dex';

  @override
  String get itemInfoPanelStrengthRequirementLabel => 'Force requise';

  @override
  String get itemInfoPanelStealthDisadvantageLabel => 'Désavantage discrétion';

  @override
  String get itemInfoPanelYesLabel => 'Oui';

  @override
  String get itemInfoPanelNoLabel => 'Non';

  @override
  String get itemInfoPanelRarityLabel => 'Rareté';

  @override
  String get itemInfoPanelDescriptionSectionLabel => 'DESCRIPTION';

  @override
  String get itemInfoPanelDescriptionUnavailable =>
      'Aucune description disponible.';

  @override
  String get itemInfoPanelUseButton => 'Utiliser';

  @override
  String get itemInfoPanelEquipButton => 'Équiper';

  @override
  String get itemInfoPanelUnequipButton => 'Déséquiper';

  @override
  String currencyAdjustmentSheetTitle(String currencyLabel) {
    return 'Ajuster les $currencyLabel';
  }

  @override
  String get currencyAdjustmentSheetAddOption => 'Ajouter';

  @override
  String get currencyAdjustmentSheetRemoveOption => 'Retirer';

  @override
  String get currencyAdjustmentSheetCancelButton => 'Annuler';

  @override
  String get currencyAdjustmentSheetApplyButton => 'Appliquer';

  @override
  String get currencyAdjustmentSheetConvertButton => 'Changer';

  @override
  String get numericAmountDecreaseLabel => 'Diminuer';

  @override
  String get numericAmountIncreaseLabel => 'Augmenter';

  @override
  String get hpAdjustmentSheetAmountFieldLabel => 'Montant de PV';

  @override
  String get currencyAdjustmentSheetAmountFieldLabel => 'Montant';

  @override
  String numericAmountMaxHint(int max) {
    return 'Max $max';
  }

  @override
  String currencyAdjustmentSheetBalanceHint(int balance) {
    return 'Solde : $balance';
  }

  @override
  String get currencyConversionSheetTitle => 'Changer des pièces';

  @override
  String get currencyConversionSheetFromLabel => 'Pièce à changer';

  @override
  String get currencyConversionSheetToLabel => 'Contre';

  @override
  String get currencyConversionSheetAmountLabel => 'Montant à changer';

  @override
  String currencyConversionSheetPreview(
    int spent,
    String fromUnit,
    int obtained,
    String toUnit,
  ) {
    return '$spent $fromUnit contre $obtained $toUnit';
  }

  @override
  String currencyConversionSheetRemainder(int unconverted, String fromUnit) {
    return '$unconverted $fromUnit non converties restent dans votre bourse.';
  }

  @override
  String get currencyConversionSheetTooSmall =>
      'Ce montant ne suffit pas pour obtenir une pièce entière.';

  @override
  String get currencyConversionSheetNothingToConvert =>
      'Aucune pièce à changer.';

  @override
  String get currencyConversionSheetCancelButton => 'Annuler';

  @override
  String get currencyConversionSheetApplyButton => 'Changer';

  @override
  String characterSpellsSectionPactSlotsSemanticLabel(
    int remaining,
    int total,
    int level,
  ) {
    return 'Emplacements de pacte : $remaining restants sur $total (niveau $level)';
  }

  @override
  String characterSpellsSectionSlotsSemanticLabel(int remaining, int total) {
    return 'Emplacements de sorts : $remaining restants sur $total';
  }

  @override
  String characterSpellsSectionSlotLevelSemanticLabel(
    int level,
    int remaining,
    int total,
  ) {
    return 'Niveau $level : $remaining sur $total emplacements disponibles';
  }

  @override
  String get characterSpellsSectionInnateBadgeLabel => 'Inné';

  @override
  String get characterSpellsSectionInnateExhaustedLabel => 'Épuisé';

  @override
  String characterSpellsSectionInnateAvailableSemanticLabel(
    int remaining,
    int max,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining utilisations restantes',
      one: '1 utilisation restante',
    );
    return 'Sort inné, sans emplacement, $_temp0 sur $max, repos long';
  }

  @override
  String get characterSpellsSectionInnateExhaustedSemanticLabel =>
      'Sort inné, épuisé, disponible après un repos long';

  @override
  String get characterSpellsTabBodySearchHint => 'Rechercher un sort';

  @override
  String get characterSpellsTabBodySearchClearTooltip => 'Effacer';

  @override
  String get characterSpellsTabBodySearchCloseTooltip => 'Fermer la recherche';

  @override
  String get characterSpellsTabBodyNoMatchAllLabel => 'Aucun sort';

  @override
  String get characterSpellsTabBodyNoMatchPreparedLabel => 'Aucun sort préparé';

  @override
  String get characterSpellsTabBodyNoMatchUnpreparedLabel =>
      'Aucun sort non préparé';

  @override
  String characterSpellsTabBodyNoMatchMessageEmpty(String kind) {
    return '$kind.';
  }

  @override
  String characterSpellsTabBodyNoMatchMessageQuery(String kind, String query) {
    return '$kind pour « $query ».';
  }

  @override
  String get characterSpellsTabBodyEmptyStateTitle => 'Aucun sort';

  @override
  String get characterSpellsTabBodyEmptyStateBody =>
      'Aucun sort sur cette fiche pour l\'instant. Pour les classes qui lancent des sorts, ils se choisissent depuis l\'assistant de création ou à la montée de niveau.';

  @override
  String get characterSpellsTabBodyNonCasterMessage =>
      'Ce personnage ne lance pas de sorts.';

  @override
  String get characterSpellsTabBodySlotsCardTitle => 'EMPLACEMENTS';

  @override
  String characterSpellsTabBodySlotsLevelLabel(int level) {
    return 'Niveau $level';
  }

  @override
  String get characterSpellsStatAttackLabel => 'ATTAQUE';

  @override
  String characterSpellsStatAttackSemantics(String value) {
    return 'Attaque : $value';
  }

  @override
  String get characterSpellsStatSaveDcLabel => 'DD DE SAUVEGARDE';

  @override
  String characterSpellsStatSaveDcSemantics(int value) {
    return 'DD de sauvegarde : $value';
  }

  @override
  String get characterSpellsStatAbilityLabel => 'CARACTÉRISTIQUE';

  @override
  String characterSpellsStatAbilitySemantics(String ability) {
    return 'Caractéristique : $ability';
  }

  @override
  String characterSpellsSlotLevelShortLabel(int level) {
    return 'Niv. $level';
  }

  @override
  String characterSpellsSlotPactShortLabel(int level) {
    return 'Pacte niv. $level';
  }

  @override
  String get characterSpellsCantripsMeta => 'toujours prêts';

  @override
  String characterSpellsSlotTotalMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count emplacements',
      one: '1 emplacement',
    );
    return '$_temp0';
  }

  @override
  String get characterSpellsMarkerAlwaysReady => 'Toujours prêt';

  @override
  String get characterSpellsMarkerPrepared => 'Préparé';

  @override
  String get characterSpellsMarkerUnprepared => 'Non préparé';

  @override
  String characterSpellsPrepareAction(String spellName) {
    return 'Préparer $spellName';
  }

  @override
  String characterSpellsUnprepareAction(String spellName) {
    return 'Ne plus préparer $spellName';
  }

  @override
  String get characterSpellsRitualSubtitle => 'rituel';

  @override
  String spellActionSheetTitle(String spellName) {
    return 'Lancer $spellName';
  }

  @override
  String get spellActionSheetSubtitle =>
      'Choisissez le niveau d\'emplacement à utiliser.';

  @override
  String get spellActionSheetCancelButton => 'Annuler';

  @override
  String get spellActionSheetCastButton => 'Lancer';

  @override
  String get spellActionSheetSlotExhaustedLabel => 'Épuisé';

  @override
  String spellActionSheetSlotRemainingLabel(int remaining, int total) {
    return '$remaining/$total restants';
  }

  @override
  String spellActionSheetPactSlotLevelLabel(int level) {
    return 'Niveau $level (pacte)';
  }

  @override
  String spellActionSheetSlotLevelLabel(int level) {
    return 'Niveau $level';
  }

  @override
  String get spellInfoPanelSaveLabel => 'Sauvegarde';

  @override
  String spellInfoPanelSaveValue(String ability, int dc) {
    return '$ability · DD $dc';
  }

  @override
  String spellInfoPanelSaveValueWithClass(
    String ability,
    int dc,
    String className,
  ) {
    return '$ability · DD $dc ($className)';
  }

  @override
  String get spellInfoPanelUsagesLabel => 'Utilisations';

  @override
  String get spellInfoPanelCastingTimeLabel => 'Temps d\'incantation';

  @override
  String get spellInfoPanelRangeLabel => 'Portée';

  @override
  String get spellInfoPanelDurationLabel => 'Durée';

  @override
  String get spellInfoPanelConcentrationLabel => 'Concentration';

  @override
  String get spellInfoPanelConcentrationYes => 'Oui';

  @override
  String get spellInfoPanelConcentrationNo => 'Non';

  @override
  String spellInfoPanelGrantSourceNote(String sourceLabel) {
    return 'Toujours préparé — sort de $sourceLabel (ne compte pas dans la limite de sorts préparés)';
  }

  @override
  String spellInfoPanelInnateNote(int usesPerLongRest) {
    return 'Sort inné — se lance sans emplacement, $usesPerLongRest fois par repos long';
  }

  @override
  String get spellInfoPanelDescriptionTitle => 'DESCRIPTION';

  @override
  String get spellInfoPanelCastButton => 'Lancer';

  @override
  String get spellInfoPanelCastInnateButton => 'Lancer (sort inné)';

  @override
  String get spellInfoPanelUnprepareLink => 'Ne plus préparer';

  @override
  String get spellInfoPanelPrepareLink => 'Préparer ce sort';

  @override
  String get spellInfoPanelComponentsLabel => 'Composantes';

  @override
  String get spellPreparationCardTitle => 'Préparation des sorts';

  @override
  String get spellPreparationCardInfoTooltip =>
      'Comment fonctionne la préparation des sorts ?';

  @override
  String spellPreparationCardClassLabel(String className) {
    return 'SORTS PRÉPARÉS — $className';
  }

  @override
  String get spellPreparationCardDefaultLabel => 'SORTS PRÉPARÉS';

  @override
  String spellPreparationCardOverLimitStatus(int overBy) {
    return 'limite dépassée de $overBy';
  }

  @override
  String get spellPreparationCardLimitReachedStatus => 'limite atteinte';

  @override
  String spellPreparationCardRemainingToPrepareStatus(int remaining) {
    return 'encore $remaining à choisir';
  }

  @override
  String spellPreparationCardCounterSemanticLabel(
    String label,
    int count,
    int limit,
  ) {
    return '$label : $count sur $limit';
  }

  @override
  String get spellPreparationCardCounterOverLimitSuffix => ', limite dépassée';

  @override
  String get spellPreparationCardInfoEntryPrepareTitle =>
      'Préparer pour lancer';

  @override
  String get spellPreparationCardInfoEntryPrepareBody =>
      'Seuls les sorts préparés peuvent être lancés. Dans la liste, un rond doré marque un sort préparé, un rond pointillé un sort qui ne l\'est pas. Touchez ce rond pour préparer le sort ou annuler sa préparation.';

  @override
  String get spellPreparationCardInfoEntryHowManyTitle => 'Combien de sorts ?';

  @override
  String spellPreparationCardInfoEntryHowManyBody(String limitsSentence) {
    return 'Clerc, Druide et Magicien : modificateur de caractéristique d\'incantation + niveau de classe. Paladin et Artificier (demi-lanceurs) : modificateur + moitié du niveau. Minimum 1. Multiclassé avec plusieurs classes qui préparent : chaque classe a sa propre limite, jamais un total commun.$limitsSentence Une fois la limite atteinte, impossible de préparer un nouveau sort de cette classe sans en dé-préparer un autre d\'abord.';
  }

  @override
  String spellPreparationCardSingleLimitSentence(int limit) {
    return ' Votre limite actuelle : $limit.';
  }

  @override
  String spellPreparationCardMultipleLimitsSentence(String limitsList) {
    return ' Vos limites actuelles : $limitsList.';
  }

  @override
  String get spellPreparationCardInfoEntryNoPreparationTitle =>
      'Sans préparation';

  @override
  String get spellPreparationCardInfoEntryNoPreparationBody =>
      'Les sorts mineurs, les sorts innés et les sorts de domaine ou de serment n\'ont jamais à être préparés et ne comptent pas dans la limite. Un sort inné de niveau 1 ou plus se lance sans emplacement, une fois par repos long.';

  @override
  String get spellPreparationCardInfoEntryCastDoesNotUnprepareTitle =>
      'Lancer ne dé-prépare pas';

  @override
  String get spellPreparationCardInfoEntryCastDoesNotUnprepareBody =>
      'Lancer un sort consomme un emplacement, mais le sort reste préparé : vous pouvez le relancer tant qu\'il vous reste des emplacements.';

  @override
  String get spellPreparationCardInfoEntryChangeListTitle => 'Changer sa liste';

  @override
  String get spellPreparationCardInfoEntryChangeListBody =>
      'La liste de sorts préparés se change après un repos long : le repos long vous propose de garder votre liste ou de la modifier.';

  @override
  String get prepareSpellsSheetTitle => 'Préparer mes sorts';

  @override
  String get prepareSpellsSheetSearchHint => 'Rechercher un sort';

  @override
  String get prepareSpellsSheetSearchClearTooltip => 'Effacer';

  @override
  String get prepareSpellsSheetNoMatchEmptyMessage => 'Aucun sort disponible.';

  @override
  String prepareSpellsSheetNoMatchQueryMessage(String query) {
    return 'Aucun sort pour « $query ».';
  }

  @override
  String prepareSpellsSheetInfoTooltip(String spellName) {
    return 'Description de $spellName';
  }

  @override
  String castInnateSpellConfirmationDialogTitle(String spellName) {
    return 'Lancer $spellName ?';
  }

  @override
  String get castInnateSpellConfirmationDialogMessage =>
      'Cette action consomme un usage de ce sort inné, récupéré seulement au prochain repos long.';

  @override
  String get castInnateSpellConfirmationDialogCancelButton => 'Annuler';

  @override
  String get castInnateSpellConfirmationDialogCastButton => 'Lancer';

  @override
  String characterDetailCastSpellSuccessMessage(String spellName) {
    return '$spellName lancé.';
  }

  @override
  String get characterDetailCastSpellErrorMessage =>
      'Impossible de lancer ce sort. Réessayez.';

  @override
  String characterDetailNoSlotLeftMessage(int level) {
    return 'Plus d\'emplacement de niveau $level disponible.';
  }

  @override
  String characterDetailNoUsesLeftMessage(String name) {
    return 'Plus d\'utilisation disponible : $name.';
  }

  @override
  String get characterDetailNoPactSlotLeftMessage =>
      'Plus d\'emplacement de pacte disponible.';

  @override
  String characterDetailCastInnateSpellSuccessMessage(String spellName) {
    return '$spellName lancé (sort inné).';
  }

  @override
  String get characterDetailInnateSpellSyncErrorMessage =>
      'Impossible de synchroniser les sorts innés. Réessayez.';

  @override
  String get characterStoryTabBodyEmptyStateTitle =>
      'AUCUNE HISTOIRE RENSEIGNÉE';

  @override
  String get characterStoryTabBodyEmptyStateSubtitle =>
      'Apparence, traits, idéaux... raconte l\'histoire de ton personnage quand tu veux.';

  @override
  String get characterStoryTabBodyEmptyStateButtonLabel =>
      'Renseigner mon histoire';

  @override
  String get characterStoryEditSheetTitle => 'Modifier l\'histoire';

  @override
  String get characterStoryEditSheetCancelButton => 'Annuler';

  @override
  String get characterStoryEditSheetSaveButton => 'Enregistrer';

  @override
  String get characterStoryEditSheetAppearanceLabel => 'Apparence physique';

  @override
  String get characterStoryEditSheetAppearanceHint =>
      'Décris l\'apparence physique de ton personnage…';

  @override
  String get characterStoryEditSheetTraitsLabel => 'Traits de personnalité';

  @override
  String get characterStoryEditSheetTraitsHint =>
      'Décris les traits de personnalité de ton personnage…';

  @override
  String get characterStoryEditSheetIdealsLabel => 'Idéaux';

  @override
  String get characterStoryEditSheetIdealsHint =>
      'Quels idéaux guident ton personnage ?';

  @override
  String get characterStoryEditSheetBondsLabel => 'Liens';

  @override
  String get characterStoryEditSheetBondsHint =>
      'Quels liens unissent ton personnage à d\'autres ?';

  @override
  String get characterStoryEditSheetFlawsLabel => 'Défauts';

  @override
  String get characterStoryEditSheetFlawsHint =>
      'Quels défauts ou faiblesses a ton personnage ?';

  @override
  String get characterStoryEditSheetBackstoryLabel => 'Histoire personnelle';

  @override
  String get characterStoryEditSheetBackstoryHint =>
      'Raconte l\'histoire personnelle de ton personnage…';

  @override
  String get characterStoryEditSheetAlliesLabel => 'Alliés';

  @override
  String get characterStoryEditSheetAlliesHint =>
      'Quels alliés ou organisations soutiennent ton personnage ?';

  @override
  String get characterStoryEditSheetFeaturesLabel => 'Particularités';

  @override
  String get characterStoryEditSheetFeaturesHint =>
      'Décris les particularités de ton personnage…';

  @override
  String get characterStoryEditSheetTreasureLabel => 'Trésor';

  @override
  String get characterStoryEditSheetTreasureHint =>
      'Quels trésors ou objets précieux possède ton personnage ?';

  @override
  String get characterStoryEditSheetGenericErrorMessage =>
      'Impossible d\'enregistrer les modifications. Réessayez.';

  @override
  String get characterStoryEditSheetUpdatedMessage => 'Histoire mise à jour.';

  @override
  String get characterJournalCardTitle => 'JOURNAL DE CAMPAGNE';

  @override
  String get characterJournalCardAddButtonLabel => 'Ajouter une note';

  @override
  String get characterJournalEntryActionSheetTitle => 'Note du journal';

  @override
  String get characterJournalCardEditAction => 'Modifier';

  @override
  String get characterJournalCardRemoveAction => 'Supprimer';

  @override
  String get characterJournalCardRemoveConfirmationTitle =>
      'Supprimer cette note ?';

  @override
  String get characterJournalCardRemoveConfirmationMessage =>
      'Cette action est définitive.';

  @override
  String get characterJournalCardRemoveConfirmationCancelButton => 'Annuler';

  @override
  String get characterJournalCardRemoveConfirmationConfirmButton => 'Supprimer';

  @override
  String get characterJournalCardRemovedMessage => 'Note supprimée.';

  @override
  String get characterJournalCardRemoveGenericErrorMessage =>
      'Impossible de supprimer cette note. Réessayez.';

  @override
  String get characterJournalEntryEditSheetAddTitle => 'Ajouter une note';

  @override
  String get characterJournalEntryEditSheetEditTitle => 'Modifier la note';

  @override
  String get characterJournalEntryEditSheetHint =>
      'Note de séance, événement marquant…';

  @override
  String get characterJournalEntryEditSheetCancelButton => 'Annuler';

  @override
  String get characterJournalEntryEditSheetSaveButton => 'Enregistrer';

  @override
  String get characterJournalEntryEditSheetGenericErrorMessage =>
      'Impossible d\'enregistrer cette note. Réessayez.';

  @override
  String get characterJournalEntryEditSheetAddedMessage => 'Note ajoutée.';

  @override
  String get characterJournalEntryEditSheetUpdatedMessage => 'Note modifiée.';

  @override
  String get characterGalleryCardTitle => 'GALERIE';

  @override
  String get galleryPhotoUploadSheetTitle => 'Ajouter une photo';

  @override
  String get galleryPhotoUploadSheetCameraAction => 'Prendre une photo';

  @override
  String get galleryPhotoUploadSheetGalleryAction => 'Choisir dans la galerie';

  @override
  String get galleryPhotoUploadSheetUrlAction => 'Utiliser une URL';

  @override
  String get galleryPhotoUploadSheetAddedMessage => 'Photo ajoutée.';

  @override
  String get galleryPhotoUploadSheetGenericErrorMessage =>
      'Impossible d\'ajouter cette photo. Réessayez.';

  @override
  String get galleryPhotoUploadSheetUrlDialogTitle => 'URL de la photo';

  @override
  String get galleryPhotoUploadSheetUrlDialogHint => 'https://...';

  @override
  String get galleryPhotoUploadSheetUrlDialogGenericError =>
      'Impossible de charger cette image.';

  @override
  String get galleryPhotoUploadSheetUrlDialogCancelButton => 'Annuler';

  @override
  String get galleryPhotoUploadSheetUrlDialogNextButton => 'Suivant';

  @override
  String get galleryPhotoViewerScreenRemoveButtonLabel => 'Retirer cette photo';

  @override
  String get galleryPhotoViewerScreenRemovedMessage => 'Photo retirée.';

  @override
  String get galleryPhotoViewerScreenRemoveGenericErrorMessage =>
      'Impossible de retirer cette photo. Réessayez.';

  @override
  String get galleryPhotoViewerScreenRemoveConfirmationTitle =>
      'Retirer cette photo ?';

  @override
  String get galleryPhotoViewerScreenRemoveConfirmationCancelButton =>
      'Annuler';

  @override
  String get galleryPhotoViewerScreenRemoveConfirmationConfirmButton =>
      'Retirer';

  @override
  String get portraitUploadSheetTitle => 'Portrait';

  @override
  String get portraitUploadSheetCameraAction => 'Prendre une photo';

  @override
  String get portraitUploadSheetGalleryAction => 'Choisir dans la galerie';

  @override
  String get portraitUploadSheetUrlAction => 'Utiliser une URL';

  @override
  String get portraitUploadSheetRemoveAction => 'Retirer le portrait';

  @override
  String get portraitUploadSheetRemovedMessage => 'Portrait retiré.';

  @override
  String get portraitUploadSheetRemoveGenericErrorMessage =>
      'Impossible de retirer le portrait. Réessayez.';

  @override
  String get portraitUploadSheetUrlDialogTitle => 'URL du portrait';

  @override
  String get portraitUploadSheetUrlDialogHint => 'https://...';

  @override
  String get portraitUploadSheetUrlDialogGenericError =>
      'Impossible de charger cette image.';

  @override
  String get portraitUploadSheetUrlDialogCancelButton => 'Annuler';

  @override
  String get portraitUploadSheetUrlDialogNextButton => 'Suivant';

  @override
  String get portraitUploadSheetRemoveConfirmationTitle =>
      'Retirer le portrait ?';

  @override
  String get portraitUploadSheetRemoveConfirmationCancelButton => 'Annuler';

  @override
  String get portraitUploadSheetRemoveConfirmationConfirmButton => 'Retirer';

  @override
  String get portraitCropScreenTitle => 'RECADRAGE';

  @override
  String get portraitCropScreenInstructions =>
      'Pincez pour zoomer, glissez pour cadrer.';

  @override
  String get portraitCropScreenCancelButton => 'Annuler';

  @override
  String get portraitCropScreenSaveButton => 'Valider';

  @override
  String get portraitCropScreenPrepareImageErrorMessage =>
      'Impossible de préparer l\'image. Réessayez.';

  @override
  String get portraitCropScreenGenericErrorMessage =>
      'Impossible d\'envoyer le portrait. Réessayez.';

  @override
  String get characterAdventuresCardTitle => 'AVENTURES';

  @override
  String characterAdventuresCardGmLabel(String gmName) {
    return 'MJ : $gmName';
  }

  @override
  String get characterAdventuresCardLeaveTooltip => 'Quitter l\'histoire';

  @override
  String characterAdventuresCardLeftMessage(String storyTitle) {
    return 'Tu as quitté $storyTitle.';
  }

  @override
  String get characterAdventuresCardLeaveGenericErrorMessage =>
      'Impossible de quitter cette histoire. Réessayez.';

  @override
  String characterAdventuresCardLeaveConfirmationTitle(String storyTitle) {
    return 'Quitter « $storyTitle » ?';
  }

  @override
  String get characterAdventuresCardLeaveConfirmationMessage =>
      'Ton personnage garde toutes ses données. Seul le lien avec cette histoire disparaît.';

  @override
  String get characterAdventuresCardLeaveConfirmationCancelButton => 'Annuler';

  @override
  String get characterAdventuresCardLeaveConfirmationConfirmButton => 'Quitter';

  @override
  String get conditionBlindedLabel => 'Aveuglé';

  @override
  String get conditionBlindedRule =>
      'Ne voit pas ; ses attaques ont le désavantage, celles contre lui l\'avantage.';

  @override
  String get conditionCharmedLabel => 'Charmé';

  @override
  String get conditionCharmedRule =>
      'Ne peut cibler le charmeur de façon nuisible ; celui-ci a l\'avantage social.';

  @override
  String get conditionDeafenedLabel => 'Assourdi';

  @override
  String get conditionDeafenedRule =>
      'N\'entend rien et rate automatiquement les tests d\'ouïe.';

  @override
  String get conditionFrightenedLabel => 'Effrayé';

  @override
  String get conditionFrightenedRule =>
      'Désavantage aux tests et attaques tant que la source est en vue ; ne s\'en approche pas.';

  @override
  String get conditionGrappledLabel => 'Agrippé';

  @override
  String get conditionGrappledRule =>
      'Vitesse 0, sans bonus de vitesse ; fin si l\'agrippeur est neutralisé.';

  @override
  String get conditionIncapacitatedLabel => 'Neutralisé';

  @override
  String get conditionIncapacitatedRule =>
      'Ne peut effectuer ni action ni réaction.';

  @override
  String get conditionInvisibleLabel => 'Invisible';

  @override
  String get conditionInvisibleRule =>
      'Attaques avantagées, celles contre lui désavantagées (sauf magie ou sens spécial).';

  @override
  String get conditionParalyzedLabel => 'Paralysé';

  @override
  String get conditionParalyzedRule =>
      'Neutralisé, immobile ; rate For/Dex ; attaques contre lui avantagées, critique ≤ 1,50 m.';

  @override
  String get conditionPetrifiedLabel => 'Pétrifié';

  @override
  String get conditionPetrifiedRule =>
      'Pierre : neutralisé, avantage contre lui, rate For/Dex, résiste à tout, immunisé poison.';

  @override
  String get conditionPoisonedLabel => 'Empoisonné';

  @override
  String get conditionPoisonedRule =>
      'Désavantage aux jets d\'attaque et aux tests de caractéristique.';

  @override
  String get conditionProneLabel => 'À terre';

  @override
  String get conditionProneRule =>
      'Rampe ; désavantage à ses attaques ; contre lui : avantage ≤ 1,50 m, sinon désavantage.';

  @override
  String get conditionRestrainedLabel => 'Entravé';

  @override
  String get conditionRestrainedRule =>
      'Vitesse 0 ; attaques contre lui avantagées, les siennes et ses JS Dex désavantagés.';

  @override
  String get conditionStunnedLabel => 'Étourdi';

  @override
  String get conditionStunnedRule =>
      'Neutralisé, immobile, parle à peine ; rate For/Dex ; attaques contre lui avantagées.';

  @override
  String get conditionUnconsciousLabel => 'Inconscient';

  @override
  String get conditionUnconsciousRule =>
      'Neutralisé, lâche tout, à terre ; rate For/Dex ; contre lui : avantage, critique ≤ 1,50 m.';

  @override
  String get conditionsAddButtonLabel => 'État';

  @override
  String get conditionsAddSemanticsLabel => 'Ajouter un état';

  @override
  String get conditionsEditSemanticsLabel => 'Modifier les états';

  @override
  String conditionsZoneSemanticsLabel(String names) {
    return 'États actifs : $names';
  }

  @override
  String conditionsMoreChipLabel(int count) {
    return '+$count';
  }

  @override
  String conditionsMoreChipSemanticsLabel(int count, String names) {
    return '$count autres états : $names';
  }

  @override
  String conditionChipSemanticsLabel(String label, String rule) {
    return '$label : $rule';
  }

  @override
  String get conditionsSheetTitle => 'États';

  @override
  String get conditionsSheetSubtitle =>
      'Informatif : n\'a aucun effet sur les calculs.';

  @override
  String get conditionsSheetSaveButton => 'Enregistrer';

  @override
  String get conditionsSheetCancelButton => 'Annuler';

  @override
  String get conditionsSheetClearAllButton => 'Tout décocher';

  @override
  String get conditionsSheetGenericError =>
      'Impossible d\'enregistrer les états. Réessayez.';

  @override
  String conditionsUpdatedAnnouncement(String names) {
    return 'États mis à jour : $names';
  }

  @override
  String get conditionsNoneAnnouncement => 'Aucun état actif';

  @override
  String get conditionsAccessDeniedMessage =>
      'Vous n\'avez pas accès à ce personnage.';

  @override
  String get syncBannerSyncing => 'Synchronisation…';

  @override
  String get syncBannerOfflineEmpty =>
      'Hors ligne. Tes modifications seront envoyées au retour du réseau.';

  @override
  String syncBannerOfflinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hors ligne · $count modifications en attente',
      one: 'Hors ligne · 1 modification en attente',
    );
    return '$_temp0';
  }

  @override
  String syncBannerPendingOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications en attente d\'envoi',
      one: '1 modification en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String get syncBannerSynced => 'Synchronisé';

  @override
  String get syncBannerOfflineSemantics => 'Hors ligne';

  @override
  String get syncAlertUnknownCharacter => 'ce personnage';

  @override
  String syncAlertAbandonHp(String name, int value, int max) {
    return 'Modification non enregistrée : la dernière valeur connue des PV de $name est $value/$max.';
  }

  @override
  String syncAlertAbandonSlot(String name, int level, int value, int max) {
    return 'Modification non enregistrée : la dernière valeur connue des emplacements de niveau $level de $name est $value/$max.';
  }

  @override
  String syncAlertAbandonFallback(String name) {
    return 'Une modification de $name n\'a pas pu être enregistrée. La fiche affiche la valeur du serveur.';
  }

  @override
  String syncAlertConflictHp(String name, String server, String queued) {
    return '$name : les PV ont été modifiés sur un autre appareil (serveur : $server). Ta modification hors ligne ($queued) les a remplacés.';
  }

  @override
  String syncAlertConflictTempHp(String name, int server, int queued) {
    return '$name : les PV temporaires ont été modifiés sur un autre appareil (serveur : $server). Ta modification hors ligne ($queued) les a remplacés.';
  }

  @override
  String syncAlertTempHpSuffix(int temp) {
    return ' + $temp temp.';
  }

  @override
  String syncAlertConflictCurrency(String name, String server, String queued) {
    return '$name : tes pièces ont été modifiées sur un autre appareil (serveur : $server). Ta modification hors ligne ($queued) les a remplacées.';
  }

  @override
  String get syncAlertCurrencyUnitCp => 'PC';

  @override
  String get syncAlertCurrencyUnitSp => 'PA';

  @override
  String get syncAlertCurrencyUnitEp => 'PE';

  @override
  String get syncAlertCurrencyUnitGp => 'PO';

  @override
  String get syncAlertCurrencyUnitPp => 'PP';

  @override
  String syncAlertConflictItem(
    String name,
    String item,
    int server,
    int queued,
  ) {
    return '$name : la quantité de « $item » a été modifiée sur un autre appareil (serveur : $server). Ta modification hors ligne ($queued) l\'a remplacée.';
  }

  @override
  String syncAlertConflictItems(
    String name,
    String first,
    String second,
    int more,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      more,
      locale: localeName,
      other: ' (+$more autres)',
      one: ' (+1 autre)',
      zero: '',
    );
    return '$name : les quantités de « $first » et « $second » ont été modifiées sur un autre appareil$_temp0. Tes modifications hors ligne les ont remplacées.';
  }

  @override
  String syncAlertConflictFallback(String name) {
    return '$name a été modifié sur un autre appareil. Ta modification hors ligne a été appliquée par-dessus.';
  }

  @override
  String get syncExitDialogTitle => 'Quitter l\'app ?';

  @override
  String syncExitDialogBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modifications en attente d\'envoi. Elles restent enregistrées sur l\'appareil et partiront à la prochaine ouverture avec du réseau.',
      one: '1 modification en attente d\'envoi. Elle reste enregistrée sur l\'appareil et partira à la prochaine ouverture avec du réseau.',
    );
    return '$_temp0';
  }

  @override
  String get syncExitDialogStay => 'Rester';

  @override
  String get syncExitDialogLeave => 'Quitter quand même';

  @override
  String profileLastSync(String when) {
    return 'Dernière synchronisation : $when';
  }

  @override
  String get profileLastSyncNever => 'Dernière synchronisation : jamais';

  @override
  String get profileLastSyncJustNow => 'à l\'instant';

  @override
  String profileLastSyncMinutes(int count) {
    return 'il y a $count min';
  }

  @override
  String profileLastSyncHours(int count) {
    return 'il y a $count h';
  }

  @override
  String profileLastSyncAbsolute(String date, String time) {
    return '$date à $time';
  }

  @override
  String profileLastSyncPendingSuffix(int count) {
    return ' · $count en attente';
  }

  @override
  String spellSlotUsedSnackBarMessage(int level) {
    return 'Emplacement de niveau $level utilisé';
  }

  @override
  String get spellPactSlotUsedSnackBarMessage => 'Emplacement de pacte utilisé';

  @override
  String get spellSlotUsedSnackBarUndoLabel => 'Annuler';

  @override
  String spellSlotUsedSnackBarAnnouncement(String message) {
    return '$message. Bouton Annuler.';
  }

  @override
  String get spellConcentrationRequiredMessage => 'Concentration requise';

  @override
  String get spellInfoPanelConcentrationHint =>
      'Dégâts subis : jet de Constitution, DD 10 ou moitié des dégâts (le plus haut). Un jet par source.';

  @override
  String get characterSpellsSectionConcentrationBadgeLabel => 'C';

  @override
  String get characterSpellsSectionConcentrationSemanticLabel =>
      'Concentration';

  @override
  String get spellSlotCorrectionSheetTitle => 'Corriger les emplacements';

  @override
  String get spellSlotCorrectionHintRecover =>
      'Pour une Récupération arcanique, une Perle de pouvoir ou la magie de pacte.';

  @override
  String get spellSlotCorrectionHintNoUndo =>
      'Les règles n\'ont pas d\'annulation : ceci corrige le suivi de vos emplacements.';

  @override
  String get spellSlotCorrectionDoneButton => 'Terminer';

  @override
  String spellSlotCorrectionPactRowLabel(int level) {
    return 'Pacte (niveau $level)';
  }

  @override
  String spellSlotCorrectionRowSemanticLabel(
    int level,
    int remaining,
    int total,
  ) {
    return 'Niveau $level : $remaining restants sur $total';
  }

  @override
  String spellSlotCorrectionPactRowSemanticLabel(
    int level,
    int remaining,
    int total,
  ) {
    return 'Pacte, niveau $level : $remaining restants sur $total';
  }

  @override
  String get spellSlotCorrectionAddLabel => 'Ajouter un emplacement';

  @override
  String get spellSlotCorrectionRemoveLabel => 'Retirer un emplacement';

  @override
  String get spellSlotCorrectionErrorMessage =>
      'Impossible de corriger les emplacements. Réessayez.';

  @override
  String get spellFilterButtonLabel => 'Filtres';

  @override
  String spellFilterButtonActiveSemanticLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtres, $count actifs',
      one: 'Filtres, 1 actif',
    );
    return '$_temp0';
  }

  @override
  String get spellFilterSheetTitle => 'Filtrer les sorts';

  @override
  String get spellFilterLevelSection => 'Niveau';

  @override
  String get spellFilterSchoolSection => 'École';

  @override
  String get spellFilterConcentrationSection => 'Concentration';

  @override
  String get spellFilterCantripsLabel => 'Sorts mineurs';

  @override
  String get spellFilterSchoolAbjuration => 'Abjuration';

  @override
  String get spellFilterSchoolConjuration => 'Invocation';

  @override
  String get spellFilterSchoolDivination => 'Divination';

  @override
  String get spellFilterSchoolEnchantment => 'Enchantement';

  @override
  String get spellFilterSchoolEvocation => 'Évocation';

  @override
  String get spellFilterSchoolIllusion => 'Illusion';

  @override
  String get spellFilterSchoolNecromancy => 'Nécromancie';

  @override
  String get spellFilterSchoolTransmutation => 'Transmutation';

  @override
  String get spellFilterConcentrationAll => 'Tous';

  @override
  String get spellFilterConcentrationOnly => 'Concentration';

  @override
  String get spellFilterConcentrationNone => 'Sans concentration';

  @override
  String get spellFilterResetButton => 'Réinitialiser';

  @override
  String get spellFilterApplyButton => 'Appliquer';

  @override
  String spellFilterApplyCountButton(int count) {
    return 'Appliquer ($count)';
  }

  @override
  String get spellFilterClearAll => 'Tout effacer';

  @override
  String spellFilterRemoveSemanticLabel(String label) {
    return 'Retirer le filtre $label';
  }

  @override
  String spellFilterSelectedSemanticLabel(String label) {
    return '$label, sélectionné';
  }

  @override
  String spellFilterResultCountAnnouncement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sorts affichés',
      one: '1 sort affiché',
      zero: 'Aucun sort affiché',
    );
    return '$_temp0';
  }

  @override
  String get spellFilterNoMatchMessage =>
      'Aucun sort ne correspond à ces filtres.';

  @override
  String get spellFilterNoMatchResetButton => 'Réinitialiser les filtres';

  @override
  String get characterInventoryItemCardNotProficientBadge => 'Non maîtrisé';

  @override
  String get characterInventoryItemCardNotProficientSemantics =>
      'non maîtrisé : désavantage aux tests, sauvegardes et attaques de Force ou Dextérité, sorts impossibles';

  @override
  String characterInventoryItemCardInfusedLabel(String infusionName) {
    return 'Infusion : $infusionName';
  }

  @override
  String get inventoryNotProficientArmorBanner =>
      'Armure non maîtrisée : désavantage aux tests, sauvegardes et attaques de Force/Dextérité ; sorts impossibles.';

  @override
  String get inventoryNotProficientShieldBanner =>
      'Bouclier non maîtrisé : désavantage aux tests, sauvegardes et attaques de Force/Dextérité ; sorts impossibles.';

  @override
  String characterDetailItemEquippedMessage(String item) {
    return 'Équipé : $item.';
  }

  @override
  String characterDetailItemUnequippedMessage(String item) {
    return 'Déséquipé : $item.';
  }

  @override
  String get diceRollSheetNatural20 => '20 NATUREL';

  @override
  String get diceRollSheetNatural1 => '1 NATUREL';

  @override
  String get diceRollModeGroupLabel => 'Mode du jet';

  @override
  String get diceRollModeNormal => 'Normal';

  @override
  String get diceRollModeAdvantage => 'Avantage';

  @override
  String get diceRollModeDisadvantage => 'Désavantage';

  @override
  String diceRollResultMode(String mode) {
    return 'Jet en mode $mode';
  }

  @override
  String diceRollDetailLead(String mode) {
    return '$mode :';
  }

  @override
  String get diceRollDetailAnd => 'et';

  @override
  String get diceRollDiscarded => 'écarté';

  @override
  String diceRollDetailTail(int kept, String modifier, int total) {
    return '→ $kept $modifier = $total';
  }

  @override
  String diceRollSemanticsResult(int kept, String modifier, int total) {
    return 'Résultat : d20 $kept, $modifier, total $total';
  }

  @override
  String diceRollSemanticsModifierPlus(int value) {
    return 'plus $value';
  }

  @override
  String diceRollSemanticsModifierMinus(int value) {
    return 'moins $value';
  }

  @override
  String diceRollSemanticsDice(
    String mode,
    int first,
    int second,
    int discarded,
  ) {
    return '$mode, dés $first et $second, $discarded écarté';
  }

  @override
  String get characterSavingThrowLabelStr => 'Sauvegarde de Force';

  @override
  String get characterSavingThrowLabelDex => 'Sauvegarde de Dextérité';

  @override
  String get characterSavingThrowLabelCon => 'Sauvegarde de Constitution';

  @override
  String get characterSavingThrowLabelInt => 'Sauvegarde d\'Intelligence';

  @override
  String get characterSavingThrowLabelWis => 'Sauvegarde de Sagesse';

  @override
  String get characterSavingThrowLabelCha => 'Sauvegarde de Charisme';

  @override
  String get characterSavingThrowProficient => 'maîtrisé';

  @override
  String get characterSavingThrowNotProficient => 'non maîtrisé';

  @override
  String get diceRollKeptLabel => 'Retenu';

  @override
  String get diceRollDiscardedLabel => 'Écarté';

  @override
  String get diceRollTensLabel => 'Dizaines';

  @override
  String get diceRollUnitsLabel => 'Unités';

  @override
  String get rollDamageLinkLabel => 'Lancer les dégâts';

  @override
  String rollDamageActionLabel(String dice) {
    return 'Lancer $dice';
  }

  @override
  String damageRollSemanticsType(String type) {
    return 'dégâts $type';
  }

  @override
  String get damageRollSheetResultLead => 'Dégâts :';

  @override
  String damageRollSheetSemanticsDie(int sides, int value) {
    return 'd$sides $value';
  }

  @override
  String damageRollSheetSemanticsD100(int tens, int units) {
    return 'd100, dizaines $tens, unités $units';
  }

  @override
  String damageRollSheetSemanticsTotal(int total) {
    return 'total $total';
  }

  @override
  String damageRollSheetFormula(
    String notation,
    String values,
    String modifier,
    int total,
  ) {
    return '$notation ($values) $modifier = $total';
  }

  @override
  String damageRollSheetFormulaD100(
    int tens,
    int units,
    String modifier,
    int total,
  ) {
    return 'd100 ($tens + $units) $modifier = $total';
  }

  @override
  String damageRollSheetGroupedFormula(
    String notation,
    String modifier,
    int total,
  ) {
    return '$notation $modifier = $total';
  }

  @override
  String get characterDetailRestLongDoneMessage =>
      'Repos long effectué. PV restaurés au maximum.';

  @override
  String characterDetailRestLongDoneWithHitDiceMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count dés de vie récupérés',
      one: '+1 dé de vie récupéré',
    );
    return 'Repos long effectué. PV restaurés au maximum. $_temp0.';
  }

  @override
  String get characterDetailRestShortDoneMessage => 'Repos court effectué.';

  @override
  String characterDetailRestShortDoneWithHitDiceMessage(int gain, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dés de vie dépensés',
      one: '1 dé de vie dépensé',
    );
    return 'Repos court effectué. +$gain PV ($_temp0).';
  }

  @override
  String get characterDetailRestFailedMessage =>
      'Impossible d\'effectuer le repos. Réessayez.';

  @override
  String get characterShareScreenTitle => 'PARTAGER LE PERSONNAGE';

  @override
  String get characterShareIntro =>
      'Génère un lien pour montrer cette fiche en lecture seule à un ami ou à ton MJ, sans qu\'il ait besoin d\'un compte Nexus JDR.';

  @override
  String get characterShareActiveBanner => 'Partage actif';

  @override
  String get characterShareLinkLabel => 'LIEN DE PARTAGE';

  @override
  String get characterShareCopyTooltip => 'Copier le lien';

  @override
  String get characterShareLinkNotice =>
      'Quiconque possède ce lien peut consulter la fiche tant que le partage reste actif.';

  @override
  String get characterShareRegenerateLabel => 'Régénérer le lien';

  @override
  String get characterShareDangerZone => 'ZONE DANGEREUSE';

  @override
  String get characterShareDisableButton => 'Désactiver le partage';

  @override
  String get characterShareDisableWarning =>
      'Le lien actuel cessera immédiatement de fonctionner. Tu pourras en générer un nouveau plus tard.';

  @override
  String get characterShareEnableButton => 'Activer le partage';

  @override
  String get characterShareDisableDialogTitle => 'Désactiver le partage ?';

  @override
  String get characterShareDisableDialogCancel => 'Annuler';

  @override
  String get characterShareDisableDialogConfirm => 'Désactiver';

  @override
  String get characterShareEnabledMessage => 'Partage activé.';

  @override
  String get characterShareRegeneratedMessage => 'Lien de partage régénéré.';

  @override
  String get characterShareDisabledMessage => 'Partage désactivé.';

  @override
  String get characterShareLinkCopiedMessage => 'Lien copié.';

  @override
  String get characterShareGenericError =>
      'Une erreur est survenue. Réessayez.';

  @override
  String get characterShareLoadError =>
      'Impossible de charger ce personnage. Réessayez.';

  @override
  String get characterShareRetryButton => 'Réessayer';

  @override
  String get sharedCharacterViewReadOnlyBannerMessage =>
      'Lecture seule — les jets de dé restent disponibles';

  @override
  String characterListArchivedSnackBarMessage(String name) {
    return '$name archivé';
  }

  @override
  String characterListArchivedSnackBarAnnouncement(String name) {
    return '$name archivé. Bouton Annuler disponible.';
  }

  @override
  String characterCardHpValue(int current, int max) {
    return 'PV $current/$max';
  }

  @override
  String characterCardArmorClassValue(int value) {
    return 'CA $value';
  }

  @override
  String characterCardHpSemantics(int current, int max) {
    return 'Points de vie : $current sur $max';
  }

  @override
  String characterCardArmorClassSemantics(int value) {
    return 'Classe d\'armure : $value';
  }

  @override
  String characterCardZeroHpSemantics(int max) {
    return 'À 0 points de vie sur $max';
  }

  @override
  String get characterListFilterSheetSortSection => 'Trier par';

  @override
  String get characterListSortDefaultTitle => 'Par défaut';

  @override
  String get characterListSortDefaultSubtitle =>
      'En jeu, archivés, puis morts, par date de création';

  @override
  String get characterListSortNameTitle => 'Nom (A → Z)';

  @override
  String get characterListSortNameSubtitle => 'Au sein de chaque groupe';

  @override
  String get characterListSortLastOpenedTitle => 'Dernière ouverture';

  @override
  String get characterListSortLastOpenedSubtitle =>
      'Les plus récents d\'abord, au sein de chaque groupe';

  @override
  String get characterSpellsTabBodyUnsupportedCasterMessage =>
      'Les sorts de ce personnage ne sont pas gérés par l\'app.';

  @override
  String get updateBannerMessage => 'Nouvelle version disponible';

  @override
  String get updateBannerAction => 'Mettre à jour';

  @override
  String get updateBannerDismissTooltip => 'Fermer';

  @override
  String get forceUpdateTitleLine1 => 'MISE À JOUR';

  @override
  String get forceUpdateTitleLine2 => 'REQUISE';

  @override
  String get forceUpdateBody =>
      'Cette version de Nexus JDR n\'est plus prise en charge. Mets à jour l\'application pour continuer à gérer tes personnages en toute sécurité.';

  @override
  String get forceUpdateButton => '↓ Mettre à jour';

  @override
  String forceUpdateVersionLine(String installed, String minimum) {
    return 'Version installée : $installed · minimum requis : $minimum';
  }

  @override
  String get updateStoreOpenError =>
      'Impossible d\'ouvrir la fiche de l\'application. Réessayez.';

  @override
  String get characterLoadFailedErrorMessage =>
      'Impossible de charger vos personnages. Réessayez.';

  @override
  String get characterNotFoundErrorMessage => 'Personnage introuvable.';

  @override
  String get characterItemNotFoundErrorMessage => 'Objet introuvable.';

  @override
  String get characterInvalidQuantityErrorMessage =>
      'La quantité doit être au moins 1.';

  @override
  String get characterNoteAlreadyDeletedErrorMessage =>
      'Cette note a déjà été supprimée.';

  @override
  String get characterNotOwnedErrorMessage =>
      'Ce personnage est introuvable ou ne vous appartient plus.';

  @override
  String get characterSessionExpiredErrorMessage =>
      'Session expirée. Reconnectez-vous.';

  @override
  String get characterArmorAlreadyEquippedErrorMessage =>
      'Vous portez déjà une armure : déséquipez-la d\'abord pour en équiper une autre.';

  @override
  String get characterShieldAlreadyEquippedErrorMessage =>
      'Vous portez déjà un bouclier : déséquipez-le d\'abord pour en équiper un autre.';

  @override
  String get characterItemAlreadyInfusedErrorMessage =>
      'Cet objet porte déjà une autre infusion.';

  @override
  String get characterInfusedItemsLimitReachedErrorMessage =>
      'Plafond d\'objets infusés atteint : retirez une infusion avant d\'en poser une nouvelle.';

  @override
  String get groupAccessDeniedErrorMessage =>
      'Vous n\'avez pas accès à ce groupe.';

  @override
  String get groupNotFoundErrorMessage => 'Groupe introuvable.';

  @override
  String get groupSessionExpiredErrorMessage =>
      'Session expirée. Reconnectez-vous pour continuer.';

  @override
  String get groupInviteCodeGenerationFailedErrorMessage =>
      'Impossible de générer un nouveau code. Réessayez.';

  @override
  String get groupCombatActiveErrorMessage =>
      'Action impossible pendant un combat en cours. Termine d\'abord le combat.';

  @override
  String get groupMjAlreadyAssignedErrorMessage =>
      'Un autre membre est déjà MJ de ce groupe. Rien n\'a changé : il doit d\'abord quitter le groupe, ou tu peux l\'exclure depuis l\'onglet Membres.';

  @override
  String get groupNotGroupOwnerErrorMessage =>
      'Seul le créateur du groupe peut faire cela.';

  @override
  String get groupNotMemberErrorMessage =>
      'Tu ne fais plus partie de ce groupe.';

  @override
  String get groupTransientConflictErrorMessage =>
      'Le serveur était occupé : rien n\'a été modifié. Réessaie.';

  @override
  String get groupServerOutdatedErrorMessage =>
      'Cette action n\'est pas encore disponible sur le serveur. Réessaie plus tard.';

  @override
  String get groupBecomeGameMasterSectionTitle => 'MAÎTRE DU JEU';

  @override
  String groupBecomeGameMasterExplain(String characterName) {
    return 'Pour lancer les combats dans l\'app, deviens-en le MJ : $characterName quittera le groupe mais restera dans ta liste de personnages.';
  }

  @override
  String get groupBecomeGameMasterAction => 'Devenir MJ';

  @override
  String get groupBecomeGameMasterInProgress => 'Passage en MJ…';

  @override
  String get groupBecomeGameMasterOffline =>
      'Indisponible hors ligne : cette action a besoin du serveur.';

  @override
  String groupBecomeGameMasterConfirmTitle(String groupName) {
    return 'Devenir MJ de « $groupName » ?';
  }

  @override
  String groupBecomeGameMasterConfirmBody(String characterName) {
    return '$characterName quittera ce groupe mais restera dans ta liste de personnages, avec toutes ses données. Tu deviendras MJ sans personnage et tu pourras lancer les combats. Impossible de revenir en arrière pour l\'instant.';
  }

  @override
  String get groupBecomeGameMasterConfirmAction => 'Devenir MJ';

  @override
  String get groupBecomeGameMasterCancel => 'Annuler';

  @override
  String get groupBecomeGameMasterSuccess =>
      'Tu es maintenant MJ de ce groupe. Ton personnage reste dans ta liste.';

  @override
  String get groupBecomeGameMasterCombatActive =>
      'Impossible de devenir MJ pendant un combat en cours. Termine d\'abord le combat.';

  @override
  String get groupBecomeGameMasterGenericError =>
      'Impossible de devenir MJ. Réessaie.';

  @override
  String get groupSettingsDissolveAction => 'Dissoudre le groupe';

  @override
  String get groupSettingsDissolveCaption =>
      'Réservé au créateur du groupe. Retire tous les membres et supprime le butin commun, les carnets de notes des joueurs et l\'historique des combats ; les personnages et leurs données restent intacts.';

  @override
  String get groupDissolveSheetTitle => 'Dissoudre le groupe';

  @override
  String get groupDissolveWarningIntro =>
      'Cette action est irréversible. Elle supprimera définitivement, pour tous les membres :';

  @override
  String get groupDissolveWarningItemAccess =>
      'le groupe et l\'accès de tous ses membres ;';

  @override
  String get groupDissolveWarningItemTreasure => 'le butin commun ;';

  @override
  String get groupDissolveWarningItemNotes =>
      'les carnets de notes des joueurs pour ce groupe (onglet Notes, toutes les entrées du journal comprises) ;';

  @override
  String get groupDissolveWarningItemCombats =>
      'l\'historique des combats du groupe.';

  @override
  String get groupDissolveWarningCharactersKept =>
      'Les personnages des joueurs restent intacts : ils gardent toutes leurs données.';

  @override
  String get groupDissolveCancel => 'Annuler';

  @override
  String get groupDissolveContinue => 'Continuer';

  @override
  String get groupDissolveRetypeLabel =>
      'Retape le nom du groupe pour confirmer';

  @override
  String get groupDissolveRetypeHint => 'Nom du groupe';

  @override
  String get groupDissolveConfirm => 'Dissoudre définitivement';

  @override
  String get groupDissolveInProgress => 'Dissolution en cours…';

  @override
  String get groupDissolveSuccess => 'Groupe dissous.';

  @override
  String get groupDissolveGenericError =>
      'Impossible de dissoudre le groupe. Réessaie.';

  @override
  String get groupDissolveBlockedByCombat =>
      'Tu ne peux pas dissoudre le groupe pendant un combat en cours. Termine d\'abord le combat.';

  @override
  String get groupCampaignPrefix => 'Campagne : ';

  @override
  String get groupCampaignSummaryToggle => 'Résumé de la campagne';

  @override
  String get groupInvitePreviewLoading => 'Recherche du groupe…';

  @override
  String get groupJoinSeeGroupAction => 'Voir le groupe';

  @override
  String get groupJoinAction => 'Rejoindre';

  @override
  String groupInvitePreviewMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '$count membre',
    );
    return '$_temp0';
  }

  @override
  String groupListPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count joueurs',
      one: '$count joueur',
    );
    return '$_temp0';
  }

  @override
  String get groupJoinTitle => 'REJOINDRE UN GROUPE';

  @override
  String get groupJoinIntro =>
      'Demande le code d\'invitation à un membre du groupe, puis choisis le personnage qui rejoindra le groupe.';

  @override
  String get groupJoinCodeLabel => 'Code d\'invitation';

  @override
  String get groupJoinRoleLabel => 'Qui te représente dans ce groupe ?';

  @override
  String get groupJoinRoleHelp =>
      'Choisis ton personnage, ou sélectionne « MJ — sans personnage » si tu animes la partie sans fiche.';

  @override
  String get groupJoinRolePickerTitle => 'Choisir ton rôle';

  @override
  String get groupJoinGameMasterRoleTitle => 'MJ — sans personnage';

  @override
  String get groupJoinGameMasterRoleSubtitle =>
      'Suit le groupe sans fiche de personnage.';

  @override
  String get groupJoinNoCharacter =>
      'Tu n\'as pas encore de personnage à rattacher.';

  @override
  String get groupJoinChooseRolePlaceholder =>
      'Choisir un personnage ou un rôle';

  @override
  String get groupJoinCharactersRetryButton => 'Réessayer';

  @override
  String get groupJoinSuccess => 'Groupe rejoint !';

  @override
  String get groupJoinInProgress => 'Rattachement au groupe…';

  @override
  String get groupJoinInvalidCodeError =>
      'Ce code d\'invitation n\'est pas valide.';

  @override
  String get groupJoinGenericError =>
      'Impossible de rejoindre ce groupe. Réessaie.';

  @override
  String get groupJoinAlreadyInGroupError =>
      'Ce personnage est déjà membre de ce groupe.';

  @override
  String get groupJoinGameMasterAlreadyAssignedError =>
      'Ce groupe a déjà un MJ sans personnage.';

  @override
  String get groupMemberRemoveAction => 'Exclure';

  @override
  String groupMemberRemoveLabel(String name) {
    return 'Exclure $name';
  }

  @override
  String groupMemberRemoveInProgress(String name) {
    return '$name : exclusion en cours';
  }

  @override
  String groupMemberRemovedSuccess(String name) {
    return '$name a été exclu du groupe.';
  }

  @override
  String get groupMemberRemoveGenericError =>
      'Impossible d\'exclure ce membre. Réessaie.';

  @override
  String groupMemberRemoveConfirmTitle(String name) {
    return 'Exclure $name du groupe ?';
  }

  @override
  String get groupMemberRemoveConfirmBodyCharacter =>
      'Son personnage garde toutes ses données, mais quitte immédiatement le groupe.';

  @override
  String get groupMemberRemoveConfirmBodyGameMaster =>
      'Il/elle quitte immédiatement le groupe.';

  @override
  String get groupMemberRemoveConfirmBodyAwaitingCharacter =>
      'Son personnage a déjà été supprimé ; il/elle quitte immédiatement le groupe.';

  @override
  String get groupMemberRemoveConfirmAction => 'Exclure';

  @override
  String get groupMemberRemoveCancel => 'Annuler';

  @override
  String get creationAccessDeniedErrorMessage =>
      'Vous n\'avez pas accès à cette action.';

  @override
  String get creationSessionExpiredCreateErrorMessage =>
      'Session expirée. Reconnectez-vous pour créer un personnage.';

  @override
  String get creationSessionExpiredEditErrorMessage =>
      'Session expirée. Reconnectez-vous puis réessayez.';

  @override
  String get creationSessionExpiredImportErrorMessage =>
      'Session expirée. Reconnectez-vous pour importer un personnage.';

  @override
  String memberConditionsSheetTitle(String name) {
    return 'États de $name';
  }

  @override
  String get conditionsMoreChipHint => 'Ouvre la liste des états';

  @override
  String get memberConditionsSheetEmpty => 'Aucun état actif.';

  @override
  String get characterDetailNotCachedOfflineMessage =>
      'Cette fiche n\'a jamais été ouverte sur cet appareil. Elle sera disponible hors ligne après une première ouverture en ligne.';

  @override
  String get syncAlertsSheetTitle => 'Alertes de synchro';

  @override
  String get syncAlertsSheetIntro =>
      'Ces messages signalent des modifications faites hors ligne qui ont été écrasées ou abandonnées.';

  @override
  String get syncAlertsDismissAll => 'TOUT ÉCARTER';

  @override
  String get syncAlertsDismiss => 'Écarter';

  @override
  String syncAlertsDismissSemantics(String name) {
    return 'Écarter l\'alerte : $name';
  }

  @override
  String get syncAlertsDismissedSnack => 'Alerte écartée';

  @override
  String syncAlertsDismissedAllSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes écartées',
      one: '1 alerte écartée',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsDismissedAnnouncement =>
      'Alerte écartée. Annuler disponible.';

  @override
  String syncAlertsDismissedAllAnnouncement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes écartées. Annuler disponible.',
      one: '1 alerte écartée. Annuler disponible.',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsEmptyTitle => 'Aucune alerte de synchronisation.';

  @override
  String get syncAlertsEmptyBody =>
      'Les conflits et les modifications non envoyées apparaîtront ici.';

  @override
  String get syncAlertsLoadError => 'Impossible d\'afficher les alertes.';

  @override
  String get syncAlertsKindConflict => 'Modification concurrente';

  @override
  String get syncAlertsKindAbandon => 'Modification non envoyée';

  @override
  String get syncAlertsOrphan =>
      'Ce personnage n\'est plus dans ta liste (supprimé ou devenu inaccessible). Cette alerte n\'a plus d\'objet.';

  @override
  String syncAlertsBannerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes de synchronisation',
      one: '1 alerte de synchronisation',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsBannerAction => 'Voir les alertes';

  @override
  String syncAlertsBannerSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes de synchronisation. Ouvrir la liste.',
      one: '1 alerte de synchronisation. Ouvrir la liste.',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsProfileRowLabel => 'Alertes de synchronisation';

  @override
  String get syncAlertsProfileRowNone => 'Aucune';

  @override
  String syncAlertsProfileRowSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alertes de synchronisation : $count alertes. Ouvrir la liste.',
      one: 'Alertes de synchronisation : 1 alerte. Ouvrir la liste.',
    );
    return '$_temp0';
  }

  @override
  String characterDetailUnarchivedSnackBarMessage(String name) {
    return '$name désarchivé';
  }

  @override
  String get featTagEpic => 'Épopée';

  @override
  String get featTagCampaign => 'Campagne';

  @override
  String get customItemTypeWeaponTitle => 'Arme';

  @override
  String get customItemTypeWeaponSubtitle =>
      'Dégâts, type de dégâts, bonus magique';

  @override
  String get customItemTypeOtherTitle => 'Objet magique ou autre';

  @override
  String get customItemTypeOtherSubtitle => 'Nom, poids, harmonisation';

  @override
  String customItemTypeLine(String kind) {
    return 'Type : $kind';
  }

  @override
  String get customItemChangeTypeButton => 'Changer';

  @override
  String get customItemChangeTypeSemantics => 'Changer le type d\'objet';

  @override
  String get customItemDamageTypeAcid => 'Acide';

  @override
  String get customItemDamageTypeFire => 'Feu';

  @override
  String get customItemDamageTypeLightning => 'Foudre';

  @override
  String get customItemDamageTypeCold => 'Froid';

  @override
  String get customItemDamageTypeForce => 'Force';

  @override
  String get customItemDamageTypeNecrotic => 'Nécrotique';

  @override
  String get customItemDamageTypePoison => 'Poison';

  @override
  String get customItemDamageTypePsychic => 'Psychique';

  @override
  String get customItemDamageTypeRadiant => 'Radiant';

  @override
  String get customItemDamageTypeThunder => 'Tonnerre';

  @override
  String get customItemWeaponCategorySectionLabel => 'Catégorie d\'arme';

  @override
  String get customItemWeaponCategoryCommon => 'Courante';

  @override
  String get customItemWeaponCategoryMartial => 'De guerre';

  @override
  String get customItemWeaponCategoryHint =>
      'Non renseignée : la maîtrise de l\'arme ne sera pas évaluée.';

  @override
  String get customItemWeaponRangeSectionLabel => 'Portée';

  @override
  String get customItemWeaponRangeMelee => 'Corps à corps';

  @override
  String get customItemWeaponRangeRanged => 'Distance';

  @override
  String get customItemWeaponRangeHint =>
      'Non renseignée : traitée comme une arme de corps à corps (Force).';

  @override
  String get customItemAdvancedTitle => 'Options avancées';

  @override
  String get customItemMagicBonusSectionLabel => 'Bonus magique';

  @override
  String get customItemMagicBonusNone => 'Aucun';

  @override
  String get customItemWeightSectionLabel => 'Poids (kg par unité)';

  @override
  String get customItemWeightHint => 'Ex. 1,5';

  @override
  String get customItemWeightError => 'Entrez un poids entre 0 et 9 999,99 kg.';

  @override
  String customItemNameTooLongError(int max) {
    return '$max caractères au plus.';
  }

  @override
  String get customItemRequiresAttunementLabel => 'Nécessite une harmonisation';

  @override
  String get customItemAttuneNowLabel => 'Harmoniser maintenant';

  @override
  String customItemAttunementCapCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous avez déjà $count objets harmonisés. Cet objet sera créé non harmonisé ; vous pourrez l\'harmoniser plus tard.',
      one: 'Vous avez déjà 1 objet harmonisé. Cet objet sera créé non harmonisé ; vous pourrez l\'harmoniser plus tard.',
    );
    return '$_temp0';
  }

  @override
  String customItemMissingLine(String fields) {
    return 'Il manque : $fields';
  }

  @override
  String get customItemMissingName => 'nom';

  @override
  String get customItemMissingDamageType => 'type de dégâts';

  @override
  String magicBonusBadgeSemantics(int bonus) {
    return 'Bonus magique +$bonus';
  }

  @override
  String inventoryCardSubtitleWeaponWithType(String damageType, int quantity) {
    return 'Arme · $damageType · x$quantity';
  }

  @override
  String inventoryCardSubtitleWeapon(int quantity) {
    return 'Arme · x$quantity';
  }

  @override
  String get inventoryCardAttunementPendingSemantics =>
      'harmonisation requise, objet non harmonisé';

  @override
  String get itemInfoPanelTypeLabel => 'Type';

  @override
  String get itemInfoPanelMagicBonusLabel => 'Bonus magique';

  @override
  String get itemInfoPanelAttunementLabel => 'Harmonisation';

  @override
  String get itemInfoPanelAttunementRequiredValue => 'Requise';

  @override
  String get itemInfoPanelAttunementAttunedValue => 'Requise · harmonisé';

  @override
  String get itemInfoPanelAttunementPendingValue => 'Requise · non harmonisé';

  @override
  String get itemInfoPanelMagicBonusInactiveLegend =>
      'Bonus magique inactif tant que l\'objet n\'est pas harmonisé.';

  @override
  String get itemInfoPanelWeaponCategoryLabel => 'Catégorie d\'arme';

  @override
  String itemInfoPanelAttackValueWithMagic(String bonus, int magic) {
    return '$bonus (dont +$magic magique)';
  }

  @override
  String get itemInfoPanelProficiencyUnknownLegend =>
      'Maîtrise non évaluée : la catégorie de l\'arme n\'est pas renseignée, aucun bonus de maîtrise n\'est ajouté.';

  @override
  String get itemInfoPanelRangeUnspecifiedLegend =>
      'Portée non précisée : le modificateur de Force est utilisé.';

  @override
  String get characterEquippedWeaponsCardProficiencyUnknown =>
      'Maîtrise non évaluée';

  @override
  String get customItemTypeArmorTitle => 'Armure';

  @override
  String get customItemTypeArmorSubtitle =>
      'Catégorie, CA de base, bonus magique';

  @override
  String get customItemTypeShieldTitle => 'Bouclier';

  @override
  String get customItemTypeShieldSubtitle => 'Bonus de CA, bonus magique';

  @override
  String get customItemTypeConsumableTitle => 'Consommable';

  @override
  String get customItemTypeConsumableSubtitle => 'Nom, poids, quantité';

  @override
  String get customItemTypeTreasureTitle => 'Trésor';

  @override
  String get customItemTypeTreasureSubtitle => 'Nom, poids, prix';

  @override
  String get customItemArmorCategorySectionLabel => 'Catégorie d\'armure';

  @override
  String get customItemArmorCategoryLight => 'Légère';

  @override
  String get customItemArmorCategoryMedium => 'Intermédiaire';

  @override
  String get customItemArmorCategoryHeavy => 'Lourde';

  @override
  String get customItemArmorClassSectionLabel => 'CA de base';

  @override
  String get customItemArmorClassHint => 'Ex. 14';

  @override
  String get customItemArmorClassLegend =>
      'Légère 11-12, intermédiaire 12-15, lourde 14-18 (indicatif : vous pouvez saisir une autre valeur).';

  @override
  String get customItemArmorClassError => 'Entrez une CA entre 1 et 30.';

  @override
  String customItemArmorDexLine(String value) {
    return 'Bonus de Dextérité : $value';
  }

  @override
  String get customItemArmorDexUnlimited => 'illimité';

  @override
  String get customItemArmorDexCapped => 'plafonné à +2';

  @override
  String get customItemArmorDexNone => 'aucun';

  @override
  String get customItemShieldBonusSectionLabel => 'Bonus de CA';

  @override
  String get customItemShieldBonusHint => 'Ex. 2';

  @override
  String get customItemShieldBonusLegend =>
      'Un bouclier standard donne +2 à la CA.';

  @override
  String get customItemShieldBonusError => 'Entrez un bonus entre 1 et 5.';

  @override
  String get customItemMissingArmorClass => 'CA de base';

  @override
  String get customItemMissingShieldBonus => 'bonus de CA';

  @override
  String inventoryCardSubtitleArmor(
    String category,
    int armorClass,
    int quantity,
  ) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'legere': 'Armure légère',
      'intermediaire': 'Armure intermédiaire',
      'lourde': 'Armure lourde',
      'other': 'Armure',
    });
    return '$_temp0 · CA $armorClass · x$quantity';
  }

  @override
  String inventoryCardSubtitleShield(int bonus, int quantity) {
    return 'Bouclier · +$bonus CA · x$quantity';
  }

  @override
  String get itemInfoPanelShieldBonusLabel => 'Bonus de CA';

  @override
  String get itemInfoPanelArmorCategoryLabel => 'Catégorie d\'armure';

  @override
  String get customItemEditTitle => 'Modifier l\'objet';

  @override
  String get customItemEnrichTitle => 'Enrichir l\'objet';

  @override
  String get customItemSaveButton => 'Enregistrer';

  @override
  String get customItemUpdatedSnackbar => 'Objet mis à jour';

  @override
  String get itemActionSheetEditLabel => 'Modifier';

  @override
  String get itemActionSheetEnrichLabel => 'Enrichir';

  @override
  String get customItemKindChangeBlockedEquipped =>
      'Déséquipez l\'objet avant de changer son type';

  @override
  String get customItemKindCurrentSemantics => 'Type actuel';

  @override
  String get updateBannerCompactMessage => 'Nouvelle version';

  @override
  String get updateBannerCompactSemantics =>
      'Nouvelle version disponible. Ouvrir la page de mise à jour.';

  @override
  String get spellInfoPanelRitualLabel => 'Rituel';

  @override
  String get spellInfoPanelRitualValue => 'Oui · +10 min d\'incantation';

  @override
  String get spellInfoPanelReactionTriggerLabel => 'Déclencheur';

  @override
  String get spellOptionInfoSheetReactionTriggerLabel => 'Déclencheur';

  @override
  String get groupTreasureItemSourceLabel => 'Provenance';

  @override
  String get groupTreasureItemSourceCatalog => 'Catalogue';

  @override
  String get groupTreasureItemQuantityLabel => 'Quantité';

  @override
  String groupTreasureItemQuantityValue(int quantity) {
    return '×$quantity';
  }

  @override
  String get groupTreasureClaimButton => 'S\'attribuer';

  @override
  String groupTreasureClaimSheetTitle(String itemName) {
    return 'S\'attribuer $itemName';
  }

  @override
  String get groupTreasureClaimNoCharacterCaption =>
      'Il te faut un personnage dans ce groupe pour t\'attribuer un objet.';

  @override
  String get groupTreasureRemoveButton => 'Retirer du butin';

  @override
  String groupTreasureRemoveConfirmTitle(String itemName) {
    return 'Retirer $itemName du butin ?';
  }

  @override
  String groupTreasureRemoveConfirmBody(int quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other:
          'Les $quantity exemplaires disparaissent du butin pour tout le groupe.',
      one: 'L\'objet disparaît du butin pour tout le groupe.',
    );
    return '$_temp0 Cette action est définitive.';
  }

  @override
  String groupTreasureRemovedSnack(String itemName) {
    return '$itemName retiré du butin.';
  }

  @override
  String get groupTreasureUpdatedSnack => 'Objet modifié.';

  @override
  String groupTreasureQuantitySheetTitle(String itemName) {
    return 'Quantité de $itemName';
  }

  @override
  String get groupTreasureItemPriceSetLink => 'Fixe un prix';

  @override
  String get groupTreasureItemPriceOverrideRemoveLink => 'Retirer la surcharge';

  @override
  String get groupTreasureItemPriceOverrideRemovedSnack => 'Prix réinitialisé.';

  @override
  String get groupTreasureStaleError =>
      'Un autre membre vient de modifier ou d\'attribuer cet objet. Vérifie et recommence.';

  @override
  String get groupTreasureOfflineError =>
      'Pas de connexion : le butin n\'a pas été modifié. Réessaie une fois connecté.';

  @override
  String get groupTreasureOfflineBanner =>
      'Pas de connexion : le butin est en lecture seule jusqu\'au retour du réseau.';

  @override
  String get groupTreasureDetailsLoadError =>
      'Impossible de charger la description.';

  @override
  String get groupTreasureGameMasterBanner =>
      'En tant que MJ sans personnage, tu peux gérer le butin commun mais pas t\'attribuer une part — seuls les membres avec un personnage le peuvent.';

  @override
  String get groupTreasureCurrencySectionLabel => 'MONNAIE COMMUNE';

  @override
  String get groupTreasureSplitCurrencyButton => 'Répartir vers mon inventaire';

  @override
  String get groupTreasureItemsSectionLabel => 'OBJETS EN ATTENTE';

  @override
  String get groupTreasureEmptyItems => 'Aucun objet en attente.';

  @override
  String get groupTreasureLoadError =>
      'Impossible de charger le butin commun. Réessaie.';

  @override
  String get groupTreasureSavedSnack => 'Butin mis à jour.';

  @override
  String get groupTreasureWriteError =>
      'Impossible de mettre à jour le butin. Réessaie.';

  @override
  String get groupTreasureClaimedItemSnack => 'Objet ajouté à ton inventaire.';

  @override
  String get groupTreasureClaimItemError =>
      'Impossible de t\'attribuer cet objet. Réessaie.';

  @override
  String get groupTreasureCurrencyClaimedSnack => 'Monnaie récupérée.';

  @override
  String get groupTreasureCurrencyClaimFailed =>
      'Un autre membre vient de modifier le butin. Réessaie.';

  @override
  String groupTreasureCurrencyClaimPartial(String currencies) {
    return 'Butin modifié entretemps : $currencies non récupérées, le reste a été ajouté à ton inventaire.';
  }

  @override
  String get groupTreasureClaimCurrencySheetTitle =>
      'S\'attribuer de la monnaie';

  @override
  String get groupTreasureClaimCurrencyCancelButton => 'Annuler';

  @override
  String groupTreasureClaimCurrencyMaxHint(int max) {
    return '/ $max';
  }

  @override
  String get groupErrorStateRetryButton => 'Réessayer';

  @override
  String get groupListViewCharactersButtonLabel => 'Voir mes personnages';

  @override
  String get freeDiceRollButtonLabel => 'Lancer un dé';

  @override
  String get freeDiceRollSheetTitle => 'Lancer un dé';

  @override
  String get freeDiceRollSheetDiceTypeGroupLabel => 'Type de dé';

  @override
  String freeDiceRollSheetDieOptionLabel(int sides) {
    return 'dé à $sides faces';
  }

  @override
  String get freeDiceRollSheetCountGroupLabel => 'Nombre de dés';

  @override
  String get freeDiceRollSheetCountDecrementLabel =>
      'Diminuer le nombre de dés';

  @override
  String get freeDiceRollSheetCountIncrementLabel =>
      'Augmenter le nombre de dés';

  @override
  String get freeDiceRollSheetD100CountNote => '1 jet (d100 = 2d10)';

  @override
  String get freeDiceRollSheetModifierGroupLabel => 'Modificateur';

  @override
  String get freeDiceRollSheetModifierDecrementLabel =>
      'Diminuer le modificateur';

  @override
  String get freeDiceRollSheetModifierIncrementLabel =>
      'Augmenter le modificateur';

  @override
  String get freeDiceRollSheetRollButton => 'Lancer';

  @override
  String get damageRollSheetFloorNote =>
      'Les dégâts ne descendent jamais sous 0.';

  @override
  String get hpAdjustmentSheetQuickAmountsLabel => 'Montants rapides';

  @override
  String hpAdjustmentSheetQuickAmountLabel(int amount) {
    return 'Montant $amount';
  }

  @override
  String get hpAdjustmentSheetPreviewEmpty => 'Saisissez un montant';

  @override
  String hpAdjustmentSheetPreviewHpBefore(int hp) {
    return '$hp PV';
  }

  @override
  String hpAdjustmentSheetPreviewHpAfter(int hp) {
    return '→ $hp PV';
  }

  @override
  String hpAdjustmentSheetPreviewTempLostFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $count PV temporaires partent d\'abord',
      one: 'le PV temporaire part d\'abord',
    );
    return '$_temp0';
  }

  @override
  String hpAdjustmentSheetPreviewUnchanged(int hp) {
    return '$hp PV (inchangés)';
  }

  @override
  String hpAdjustmentSheetPreviewAlreadyMax(int hp) {
    return '$hp PV (déjà au maximum)';
  }

  @override
  String hpAdjustmentSheetPreviewTempAbsorbed(int absorbed, int from, int to) {
    String _temp0 = intl.Intl.pluralLogic(
      absorbed,
      locale: localeName,
      other: '$absorbed PV temporaires absorbés',
      one: '1 PV temporaire absorbé',
    );
    return '$_temp0 ($from → $to)';
  }

  @override
  String hpAdjustmentSheetPreviewMaxReached(int max) {
    return 'Maximum atteint ($max)';
  }

  @override
  String hpAdjustmentSheetPreviewTempBefore(int temp) {
    return 'PV temporaires : $temp';
  }

  @override
  String hpAdjustmentSheetPreviewTempAfter(int temp) {
    return '→ $temp';
  }

  @override
  String hpAdjustmentSheetPreviewTempUnchanged(int temp) {
    return 'PV temporaires : $temp (inchangés)';
  }

  @override
  String get hpAdjustmentSheetPreviewTempNoStack =>
      'Les PV temporaires ne se cumulent pas : vous gardez le total le plus élevé.';

  @override
  String hpAdjustmentSheetPreviewSemantics(int current, int next) {
    return 'Aperçu : $current points de vie, deviendront $next';
  }

  @override
  String hpAdjustmentSheetPreviewTempSemantics(int current, int next) {
    return 'Aperçu : $current points de vie temporaires, deviendront $next';
  }

  @override
  String hpAdjustmentSheetPreviewSemanticsGeneric(String text) {
    return 'Aperçu : $text';
  }

  @override
  String freeDiceRollSheetRangeSuffix(int min, int max) {
    return ' — résultat entre $min et $max';
  }

  @override
  String freeDiceRollSheetRangeSemantics(int min, int max) {
    return 'Résultat entre $min et $max';
  }

  @override
  String get restSheetShortHelpText =>
      'Recharge les aptitudes de classe, dons et traits raciaux qui se récupèrent au repos court. Vous pouvez dépenser des dés de vie pour regagner des PV.';

  @override
  String get restSheetShortHelpTextWithoutHitDice =>
      'Recharge les aptitudes de classe, dons et traits raciaux qui se récupèrent au repos court.';

  @override
  String get restSheetShortHelpPactSuffix =>
      'Vos emplacements de magie de pacte sont aussi rechargés.';

  @override
  String characterEquippedWeaponsCardAttackRollSemantics(
    String name,
    String attackBonus,
  ) {
    return 'Jet d\'attaque : $name, $attackBonus';
  }

  @override
  String characterEquippedWeaponsCardDetailsTooltip(String name) {
    return 'Détails : $name';
  }

  @override
  String get weaponAttackSheetAttackBonusLabel => 'Bonus d\'attaque';

  @override
  String weaponAttackSheetDetailStrength(String modifier) {
    return 'Force $modifier';
  }

  @override
  String weaponAttackSheetDetailDexterity(String modifier) {
    return 'Dextérité $modifier';
  }

  @override
  String weaponAttackSheetDetailDexterityFinesse(String modifier) {
    return 'Dextérité $modifier (finesse)';
  }

  @override
  String weaponAttackSheetDetailDexterityMartialArts(String modifier) {
    return 'Dextérité $modifier (arts martiaux)';
  }

  @override
  String weaponAttackSheetDetailProficiency(String modifier) {
    return 'maîtrise $modifier';
  }

  @override
  String weaponAttackSheetDetailMagic(String modifier) {
    return 'magique $modifier';
  }

  @override
  String weaponAttackSheetDetailInfusion(String name, String modifier) {
    return '$name $modifier';
  }

  @override
  String weaponAttackSheetDetailArchery(String modifier) {
    return 'Archerie $modifier';
  }

  @override
  String weaponAttackSheetMagicSuspended(String bonus) {
    return 'Bonus magique $bonus inactif : harmonisation requise';
  }

  @override
  String get weaponAttackSheetRemindersTitle => 'À prendre en compte';

  @override
  String get weaponAttackSheetReminderHeavy =>
      'Arme lourde : désavantage pour une créature de taille P.';

  @override
  String get weaponAttackSheetReminderHeavyLowStrength =>
      'Arme lourde et Force inférieure à 13 : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderHeavyLowDexterity =>
      'Arme lourde et Dextérité inférieure à 13 : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderNonProficientShield =>
      'Bouclier non maîtrisé : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderNonProficientArmor =>
      'Armure non maîtrisée : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderPoisoned =>
      'Empoisonné : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderProne =>
      'À terre : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderBlinded =>
      'Aveuglé : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderRestrained =>
      'Entravé : désavantage aux jets d\'attaque.';

  @override
  String get weaponAttackSheetReminderFrightened =>
      'Effrayé : désavantage tant que la source de votre peur est visible.';

  @override
  String get weaponAttackSheetReminderBeyondRange =>
      'Au-delà de la portée normale : désavantage.';

  @override
  String get weaponAttackSheetReminderEnemyNearby =>
      'Un ennemi à 1,5 m ou moins, qui vous voit et n\'est pas neutralisé : désavantage aux attaques à distance (y compris lancées).';

  @override
  String get weaponAttackSheetCompareAc => 'À comparer à la CA de la cible';

  @override
  String get weaponAttackSheetCriticalTitle => 'COUP CRITIQUE';

  @override
  String get weaponAttackSheetCriticalBody =>
      'Touche automatiquement, quelle que soit la CA.';

  @override
  String get weaponAttackSheetFumbleTitle => 'ÉCHEC AUTOMATIQUE';

  @override
  String get weaponAttackSheetFumbleBody =>
      'L\'attaque rate, quelle que soit la CA.';

  @override
  String weaponAttackSheetSemanticsResult(
    int kept,
    String modifier,
    int total,
  ) {
    return 'Attaque : d20 $kept, $modifier, total $total';
  }

  @override
  String get weaponAttackSheetSemanticsCompare =>
      'à comparer à la CA de la cible';

  @override
  String get weaponAttackSheetSemanticsCritical =>
      'coup critique, touche automatiquement';

  @override
  String get weaponAttackSheetSemanticsFumble => 'échec automatique';

  @override
  String get weaponAttackSheetDamageTitle => 'Dégâts';

  @override
  String get weaponAttackSheetTwoHandedTitle => 'À deux mains (corps à corps)';

  @override
  String weaponAttackSheetTwoHandedSubtitle(String versatile, String base) {
    return 'Dégâts $versatile au lieu de $base';
  }

  @override
  String get weaponAttackSheetTwoHandedShield =>
      'Impossible : un bouclier est équipé.';

  @override
  String get weaponAttackSheetOffHandTitle => 'Attaque bonus (main secondaire)';

  @override
  String get weaponAttackSheetOffHandSubtitle =>
      'Sans modificateur de caractéristique positif';

  @override
  String get weaponAttackSheetOffHandTwoWeaponSubtitle =>
      'Combat à deux armes : modificateur conservé';

  @override
  String get weaponAttackSheetCriticalToggleTitle =>
      'Critique : dés de dégâts doublés';

  @override
  String get weaponAttackSheetCriticalToggleAuto => 'Activé par le 20 naturel';

  @override
  String get weaponAttackSheetCriticalToggleManual =>
      'Pour un critique sur 19-20, une cible paralysée ou inconsciente à 1,5 m…';

  @override
  String weaponAttackSheetDiceDoubled(String formula) {
    return '$formula (dés doublés)';
  }

  @override
  String weaponAttackSheetFixedDamage(String formula) {
    return '$formula (fixes, aucun dé à lancer)';
  }

  @override
  String get weaponAttackSheetFixedNotDoubled =>
      'Dégâts fixes : non doublés au critique.';

  @override
  String get weaponAttackSheetExtraBonusNote =>
      'Bonus non inclus (Attaque sournoise, Châtiment divin, Rage…) : ajoutez-les vous-même.';

  @override
  String get weaponAttackSheetExtraBonusCriticalNote =>
      'Au critique, leurs dés sont aussi doublés.';

  @override
  String get weaponAttackSheetNetNote =>
      'Pas de jet de dégâts. Si l\'attaque touche, une créature de taille G ou inférieure est entravée.';

  @override
  String get weaponAttackSheetCriticalDamageButton => 'Dégâts critiques';

  @override
  String weaponAttackSheetDamageSheetTitle(String weapon) {
    return 'Dégâts — $weapon';
  }

  @override
  String weaponAttackSheetCriticalDamageSheetTitle(String weapon) {
    return 'Dégâts critiques — $weapon';
  }

  @override
  String attunementPrerequisiteLabel(String prerequisite) {
    return 'Harmonisation : $prerequisite';
  }

  @override
  String get attunementRequiredLabel => 'Harmonisation requise';

  @override
  String get attunementGmCheckSuffix => ' · à vérifier avec votre MJ';

  @override
  String attunementPrerequisiteJoin(String first, String second) {
    return '$first ou $second';
  }

  @override
  String get attunementPrerequisiteSpellcaster => 'lanceur de sorts';

  @override
  String attunementPrerequisiteAttunedToItem(String item) {
    return 'harmonisation à l\'objet $item';
  }

  @override
  String get attunementPrerequisiteSomeClass => 'une classe précise';

  @override
  String get attunementPrerequisiteSomeSpecies => 'une espèce précise';

  @override
  String get attunementPrerequisiteSomeItem => 'un objet précis';

  @override
  String get attunementPrerequisiteAlignment => 'un alignement précis';

  @override
  String get attunementPrerequisiteOther => 'une condition particulière';

  @override
  String get attunementBlockedDuplicateMessage =>
      'Vous êtes déjà harmonisé à un autre exemplaire de cet objet.';

  @override
  String attunementBlockedPrerequisiteMessage(String prerequisite) {
    return 'Prérequis non rempli : $prerequisite.';
  }

  @override
  String attunementBlockedCapMessage(int count, int cap) {
    return 'Vous êtes harmonisé à $count objets sur $cap. Rompez une harmonisation pour en libérer une.';
  }

  @override
  String attunementGmCheckWarning(String prerequisite) {
    return 'Prérequis à vérifier avec votre MJ : $prerequisite.';
  }

  @override
  String attunementSameNameWarning(String name) {
    return 'Vous êtes déjà harmonisé à un objet nommé « $name ». Vérifiez avec votre MJ qu\'il s\'agit d\'un objet différent.';
  }

  @override
  String get attunementDuringRestLabel => 'S\'harmoniser pendant un repos';

  @override
  String get attunementAlreadyAttunedTrailing => 'Déjà harmonisé';

  @override
  String get attunementRequirementNotMetTrailing => 'Prérequis non rempli';

  @override
  String get attunementEndLabel => 'Rompre l\'harmonisation';

  @override
  String attunementEndedMessage(String name) {
    return 'Harmonisation à $name rompue.';
  }

  @override
  String attunementEndedAnnouncement(String name) {
    return 'Harmonisation à $name rompue. Bouton Annuler disponible.';
  }

  @override
  String attunementInvalidBanner(String prerequisite) {
    return 'Harmonisation invalide : le prérequis « $prerequisite » n\'est plus rempli. Les bonus de l\'objet sont suspendus ; rompez l\'harmonisation pour libérer l\'emplacement.';
  }

  @override
  String get attunementRemoveEndsNotice =>
      'Votre harmonisation à cet objet sera rompue.';

  @override
  String attunementItemAttunedMessage(String name) {
    return 'Harmonisation à $name effectuée.';
  }

  @override
  String get attunementInvalidCardSemantics =>
      'harmonisation invalide, bonus suspendus';

  @override
  String get attunementInvalidCardLabel =>
      'Harmonisation invalide · bonus suspendus';

  @override
  String get attunementInvalidPill => 'INVALIDE';

  @override
  String attunementSummarySemantics(int count, int cap, int invalid) {
    String _temp0 = intl.Intl.pluralLogic(
      invalid,
      locale: localeName,
      other: 'Objets harmonisés : $count sur $cap, dont $invalid invalides',
      one: 'Objets harmonisés : $count sur $cap, dont 1 invalide',
      zero: 'Objets harmonisés : $count sur $cap',
    );
    return '$_temp0';
  }

  @override
  String attunementInvalidSummaryBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count harmonisations ne sont plus valides : leurs bonus sont suspendus.',
      one: 'Une harmonisation n\'est plus valide : ses bonus sont suspendus.',
    );
    return '$_temp0';
  }

  @override
  String get attunementInvalidViewItem => 'Voir l\'objet';

  @override
  String get restSheetAttunementTitle => 'HARMONISATION';

  @override
  String restSheetAttunementCount(int count, int cap) {
    return 'Objets harmonisés : $count / $cap';
  }

  @override
  String get restSheetAttunementHelp =>
      'Passez ce repos au contact d\'un objet pour vous y harmoniser. Un seul objet par repos.';

  @override
  String get restSheetAttunementNoItem => 'Aucun objet';

  @override
  String get restSheetAttunementUnavailableTitle =>
      'Non disponibles à ce repos :';

  @override
  String restSheetAttunementCapReached(int count, int cap) {
    return 'Limite atteinte ($count / $cap). Rompez une harmonisation depuis la fiche de l\'objet pour en libérer une.';
  }

  @override
  String characterDeathConfirmationTitle(String name) {
    return 'Marquer $name comme mort ?';
  }

  @override
  String characterDeathConfirmationBody(int count, String items) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ses harmonisations à $count objets ($items) seront rompues.',
      one: 'Son harmonisation à $items sera rompue.',
    );
    return '$_temp0';
  }

  @override
  String characterDeathConfirmationBodyWithoutNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ses $count harmonisations seront rompues.',
      one: 'Son harmonisation sera rompue.',
    );
    return '$_temp0';
  }

  @override
  String get infusionAttuneNowLabel => 'S\'harmoniser maintenant';

  @override
  String get infusionAttuneNowHelp =>
      'Cette infusion demande une harmonisation. Sinon, vous pourrez vous y harmoniser plus tard pendant un repos.';

  @override
  String infusionManagementSheetAttunedItem(String item) {
    return '$item · harmonisation active';
  }

  @override
  String get infusionReplicaRequiresAttunementLabel =>
      'Cette réplique requiert l\'harmonisation';

  @override
  String get characterInfusionAttunementNotConfigurableErrorMessage =>
      'Seule une réplique d\'objet magique peut requérir l\'harmonisation.';

  @override
  String innateSpellCastAtLevelNote(int level) {
    return 'Lancé comme un sort de niveau $level';
  }

  @override
  String innateSpellSlotRouteNote(int level) {
    return 'Peut aussi se lancer avec un emplacement de niveau $level ou plus';
  }

  @override
  String innateSpellSaveValueRacial(String ability, int dc) {
    return '$ability · DD $dc (sort inné)';
  }

  @override
  String get innateSpellAbilityPendingValue => 'Caractéristique à choisir';

  @override
  String get racialSpellcastingAbilityBannerMessage =>
      'Choisissez la caractéristique d\'incantation de vos sorts innés raciaux.';

  @override
  String get racialSpellcastingAbilityChooseButton => 'Choisir';

  @override
  String get racialSpellcastingAbilitySheetTitle =>
      'Caractéristique d\'incantation';

  @override
  String get racialSpellcastingAbilitySheetSubtitle =>
      'Utilisée pour le DD et l\'attaque de vos sorts innés raciaux.';

  @override
  String get racialSpellcastingAbilityConfirmButton => 'Valider';

  @override
  String get racialSpellcastingAbilityCancelButton => 'Annuler';

  @override
  String get racialSpellcastingAbilityInt => 'Intelligence';

  @override
  String get racialSpellcastingAbilityWis => 'Sagesse';

  @override
  String get racialSpellcastingAbilityCha => 'Charisme';

  @override
  String get racialSpellcastingAbilitySavedMessage =>
      'Caractéristique d\'incantation enregistrée.';

  @override
  String get racialSpellcastingAbilityErrorMessage =>
      'Impossible d\'enregistrer la caractéristique d\'incantation. Réessayez.';

  @override
  String get racialSpellcastingAbilityUnavailableMessage =>
      'Ce choix n\'est pas encore disponible sur le serveur. Réessayez plus tard.';

  @override
  String get lineageStepSpellcastingAbilityTitle =>
      'Caractéristique d\'incantation des sorts innés';

  @override
  String levelUpScreenRacialInnateSpellCastAtLevelSubtitle(
    String spell,
    int level,
  ) {
    return '$spell (lancé comme un sort de niveau $level)';
  }

  @override
  String get groupNoteEntryActionSheetTitle => 'Note';

  @override
  String get abandonCreationTitle => 'Abandonner la création ?';

  @override
  String get abandonCreationMessage =>
      'Les choix déjà faits dans ce brouillon seront perdus. Cette action est définitive.';

  @override
  String get abandonEditTitle => 'Annuler les modifications ?';

  @override
  String get abandonEditMessage =>
      'Le personnage reste tel qu\'il était : rien de ce qui a été changé dans cet assistant ne sera enregistré.';

  @override
  String get abandonCreationContinueButton => 'Continuer';

  @override
  String get abandonCreationDiscardButton => 'Abandonner';

  @override
  String combatBannerTitle(int round) {
    return 'Combat en cours · round $round';
  }

  @override
  String combatBannerTurn(String name) {
    return 'Tour de $name · Ouvrir le combat';
  }

  @override
  String get combatBannerNoTurn => 'Aucun tour actif · Ouvrir le combat';

  @override
  String get combatBannerAwaitingMaster => 'En attente du MJ';

  @override
  String combatBannerOffline(String time) {
    return 'Hors ligne · état de $time';
  }

  @override
  String get combatScreenTitle => 'Combat';

  @override
  String combatRound(int round) {
    return 'Round $round';
  }

  @override
  String combatTurnOf(String name) {
    return 'Tour de $name';
  }

  @override
  String get combatNoActiveTurn => 'Aucun tour actif';

  @override
  String combatInitiativeProgress(int done, int total) {
    return 'initiatives $done/$total';
  }

  @override
  String get combatCurrentTurnLabel => 'Tour en cours';

  @override
  String get combatInitiativeToEnter => 'Initiative à saisir';

  @override
  String get combatFillInitiative => 'Renseigner';

  @override
  String get combatBadgePc => 'PJ';

  @override
  String get combatBadgeNpc => 'PNJ';

  @override
  String get combatYouTag => 'Toi';

  @override
  String get combatStatusWaiting => 'En attente';

  @override
  String get combatStatusRemoved => 'Retiré';

  @override
  String combatRemovedSection(int count) {
    return 'Retirés ($count)';
  }

  @override
  String get combatMenuEditInitiative => 'Éditer l\'initiative';

  @override
  String get combatMenuEditMine => 'Modifier mon initiative';

  @override
  String get combatMenuRemove => 'Retirer du combat';

  @override
  String get combatMenuSetWaiting => 'Mettre en attente';

  @override
  String get combatMenuSetActive => 'Remettre actif';

  @override
  String get combatMenuWaitingLegend =>
      'Outil de table, pas une règle du Manuel des Joueurs.';

  @override
  String combatRemoveConfirmTitle(String name) {
    return 'Retirer $name du combat ?';
  }

  @override
  String get combatRemoveConfirmBody =>
      'Il ne pourra pas être réintégré dans ce combat.';

  @override
  String get combatRemoveConfirmAction => 'Retirer';

  @override
  String get combatReorderMode => 'Réordonner les égalités';

  @override
  String get combatReorderDone => 'Terminé';

  @override
  String combatMoveUp(String name) {
    return 'Monter $name';
  }

  @override
  String combatMoveDown(String name) {
    return 'Descendre $name';
  }

  @override
  String get combatReorderLimit => 'Limite de l\'égalité';

  @override
  String get combatJumpToTurn => 'Voir le tour en cours';

  @override
  String get combatNextTurn => 'Tour suivant';

  @override
  String get combatAddMonster => 'Ajouter un monstre';

  @override
  String get combatEnd => 'Terminer le combat';

  @override
  String get combatEndConfirmTitle => 'Terminer le combat ?';

  @override
  String combatEndConfirmBody(int round) {
    return 'Le combat disparaît pour tous les joueurs. Round atteint : $round.';
  }

  @override
  String get combatStart => 'Lancer un combat';

  @override
  String get combatStartUnavailableOffline => 'Indisponible hors ligne';

  @override
  String get combatStartAlreadyActive => 'Un combat est déjà en cours.';

  @override
  String get combatNoMasterExplain => 'Pas de combat sans MJ dans l\'app.';

  @override
  String get combatNoMasterSettings => 'Paramètres du groupe';

  @override
  String combatInitiativeSheetTitle(String name) {
    return 'Initiative de $name';
  }

  @override
  String get combatInitiativeField => 'Initiative';

  @override
  String get combatInitiativeRangeError => 'Entre -20 et 60';

  @override
  String get combatInitiativeDecrease => 'Diminuer l\'initiative';

  @override
  String get combatInitiativeIncrease => 'Augmenter l\'initiative';

  @override
  String combatDexHelp(String mod) {
    return 'Modificateur de Dextérité : $mod (hors bonus de dons et d\'aptitudes)';
  }

  @override
  String get combatRollD20 => 'Lancer un d20';

  @override
  String combatUseRoll(int total) {
    return 'Utiliser $total';
  }

  @override
  String combatRollUsedAnnounce(int total) {
    return 'Résultat repris : $total';
  }

  @override
  String get combatSave => 'Enregistrer';

  @override
  String get combatCancel => 'Annuler';

  @override
  String get combatMonsterName => 'Nom';

  @override
  String get combatMonsterQuantity => 'Quantité ×N';

  @override
  String get combatQuantityDecrease => 'Diminuer la quantité';

  @override
  String get combatQuantityIncrease => 'Augmenter la quantité';

  @override
  String combatMonsterPreview(String names) {
    return 'Sera ajouté : $names';
  }

  @override
  String combatMonsterPreviewMany(String first, String last, int count) {
    return '$first … $last ($count monstres)';
  }

  @override
  String get combatAdd => 'Ajouter';

  @override
  String get combatAddAndContinue => 'Ajouter et continuer';

  @override
  String combatAddedAnnounce(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ajoutés',
      one: '1 ajouté',
    );
    return '$_temp0';
  }

  @override
  String get combatEmptyMasterTitle => 'Le combat est lancé';

  @override
  String get combatEmptyMasterBody =>
      'Ajoute des monstres et attends les initiatives.';

  @override
  String get combatEmptyPlayer => 'Le MJ prépare le combat.';

  @override
  String get combatLoading => 'Chargement du combat';

  @override
  String get combatLoadError => 'Impossible de charger le combat.';

  @override
  String combatOfflineBanner(String time) {
    return 'Hors ligne · dernier état connu à $time. Lecture seule.';
  }

  @override
  String get combatAwaitingMasterBody =>
      'En attente du MJ. Seul le MJ peut terminer le combat.';

  @override
  String combatEndedSummary(int rounds, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds',
      one: '$rounds round',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '$count participant',
    );
    return 'Combat terminé · $_temp0 · $_temp1';
  }

  @override
  String get combatBackToGroup => 'Retour au groupe';

  @override
  String combatAnnounceTurn(int round, String name) {
    return 'Round $round. Tour de $name.';
  }

  @override
  String get combatAnnounceYourTurn => 'C\'est ton tour.';

  @override
  String get combatAnnounceEnded => 'Le combat est terminé.';

  @override
  String get combatInitLabel => 'Init.';

  @override
  String combatRowSemantics(
    int rank,
    String name,
    String kind,
    int initiative,
  ) {
    return '$rank. $name, $kind, initiative $initiative';
  }

  @override
  String combatRowSemanticsPending(String name, String kind) {
    return '$name, $kind, initiative à saisir';
  }

  @override
  String get combatKebabLabel => 'Actions du combat';

  @override
  String combatRowMenuLabel(String name) {
    return 'Actions pour $name';
  }

  @override
  String get combatPlayerRemoved =>
      'Le MJ t\'a retiré de ce combat. Tu ne peux pas le rejoindre à nouveau.';

  @override
  String get combatLeaveBlocked =>
      'Tu ne peux pas quitter le groupe pendant un combat en cours. Termine d\'abord le combat.';

  @override
  String get combatFailureGeneric => 'Action impossible. Réessaie.';

  @override
  String get combatFailureNoActive => 'Aucun combat actif.';

  @override
  String get combatFailureNotFound =>
      'Ce combat n\'existe plus ou n\'est plus accessible.';

  @override
  String get combatFailureNetwork => 'Connexion instable. Réessaie.';

  @override
  String get combatFailureNotOwner => 'Seul le MJ peut faire cela.';

  @override
  String get combatFailureGmAbsent =>
      'Le MJ n\'est plus dans le groupe : lecture seule.';

  @override
  String get combatFailureNpcLimitCall => '20 monstres au maximum à la fois.';

  @override
  String get combatFailureNpcLimitCombat =>
      '60 monstres au maximum par combat.';

  @override
  String get combatFailureInvalidName => 'Nom invalide (1 à 80 caractères).';

  @override
  String get combatFailureNotActive => 'Ce combat est déjà terminé.';

  @override
  String get combatFailureParticipantRemoved =>
      'Ce participant a été retiré du combat.';

  @override
  String get combatFillMine => 'Renseigner mon initiative';

  @override
  String get combatFailureNoCharacter =>
      'Choisis un personnage dans ce groupe pour renseigner ton initiative.';

  @override
  String combatSheetBannerOffline(int round, String time) {
    return 'Combat en cours · round $round · état de $time';
  }

  @override
  String combatSheetBannerSemantics(int round) {
    return 'Combat en cours, round $round. Ouvrir le combat.';
  }

  @override
  String combatSheetBannerSemanticsOffline(int round, String time) {
    return 'Combat en cours, round $round, état de $time. Ouvrir le combat.';
  }

  @override
  String get combatGrimoireSource => 'Mené depuis Grimoire';

  @override
  String get combatGrimoireLeaderInfo =>
      'Tu mènes ce combat depuis Grimoire. Ici, tu le suis comme les joueurs.';

  @override
  String get combatShout => 'Combat !';

  @override
  String get combatPreparingStatus => 'En préparation';

  @override
  String get combatPreparingHint =>
      'L\'ordre d\'initiative apparaîtra au premier tour.';

  @override
  String get combatBannerPreparing => 'Combat en préparation';

  @override
  String get combatBannerOpen => 'Ouvrir le combat';

  @override
  String get combatBannerSendInitiative =>
      'Envoie ton initiative · Ouvrir le combat';

  @override
  String get combatBannerInitiativeSent =>
      'Initiative envoyée · Ouvrir le combat';

  @override
  String get combatSheetBannerInitiativeRequested =>
      'Combat ! Envoie ton initiative';

  @override
  String get combatSheetBannerPreparingSemantics =>
      'Combat en préparation. Ouvrir le combat.';

  @override
  String get combatSheetBannerInitiativeRequestedSemantics =>
      'Combat ! Envoie ton initiative. Ouvrir le combat.';

  @override
  String get combatInitiativeRequestTitle => 'Le MJ demande ton initiative';

  @override
  String combatInitiativeRequestFor(String name) {
    return 'Pour $name';
  }

  @override
  String get combatSendInitiative => 'Envoyer mon initiative';

  @override
  String get combatSendToGm => 'Envoyer au MJ';

  @override
  String get combatSendHint => 'Une fois reçue, seul le MJ peut la modifier.';

  @override
  String combatInitiativeSent(int value) {
    return '$value · envoyée au MJ';
  }

  @override
  String get combatInitiativeAwaitingReceipt =>
      'En attente de confirmation du MJ…';

  @override
  String combatInitiativeReceived(int value) {
    return '$value · reçue par le MJ';
  }

  @override
  String get combatInitiativeKnownByGm => 'Le MJ a ton initiative';

  @override
  String get combatInitiativeMayAdjust =>
      'Le MJ peut l\'ajuster : la valeur retenue s\'affichera au premier tour.';

  @override
  String get combatInitiativeNotReceived =>
      'Le MJ n\'a pas reçu ton initiative. Renvoie-la.';

  @override
  String get combatInitiativeRequestedAgain =>
      'Le MJ te redemande ton initiative.';

  @override
  String get combatInitiativeSentLabel => 'Envoyée au MJ';

  @override
  String combatInitiativeCorrected(int sent) {
    return 'Corrigée par le MJ (envoyé : $sent)';
  }

  @override
  String get combatUnavailableGmOffline =>
      'Indisponible tant que le MJ est hors ligne.';

  @override
  String combatSendRateLimited(int seconds) {
    return 'Trop d\'envois. Réessaie dans $seconds s.';
  }

  @override
  String get combatSendFailed => 'Envoi impossible. Réessaie.';

  @override
  String get combatNotMemberAnymore => 'Tu ne fais plus partie de ce groupe.';

  @override
  String get combatBadgeDead => 'Mort';

  @override
  String get combatTurnSkipped => 'Tour sauté';

  @override
  String get combatRowDeadSemantics => 'mort, tour sauté';

  @override
  String get combatRemovedByGm => 'Le MJ t\'a retiré de ce combat.';

  @override
  String get combatYourTurn => 'À toi de jouer';

  @override
  String combatBannerYourTurn(int round) {
    return 'À toi de jouer · round $round';
  }

  @override
  String combatSheetBannerYourTurnSemantics(int round) {
    return 'À toi de jouer, round $round. Ouvrir le combat.';
  }

  @override
  String get combatCalloutInitiativeTitle => 'Initiative demandée';

  @override
  String combatCalloutSendInitiative(String group) {
    return '$group · Envoie ton initiative';
  }

  @override
  String combatCalloutOpen(String group) {
    return '$group · Ouvrir le combat';
  }

  @override
  String combatCalloutYourTurnBody(String group, int round) {
    return '$group · round $round · Ouvrir le combat';
  }

  @override
  String get combatCalloutClose => 'Fermer';

  @override
  String combatGmOfflineBanner(String time) {
    return 'Le MJ semble hors ligne. Dernier état reçu à $time ; le combat reprendra dès son retour.';
  }

  @override
  String combatBannerGmOffline(String time) {
    return 'MJ hors ligne · état de $time';
  }

  @override
  String combatSheetBannerGmOffline(String time) {
    return 'Combat · MJ hors ligne (état de $time)';
  }

  @override
  String combatSheetBannerGmOfflineSemantics(String time) {
    return 'Combat en cours, MJ hors ligne, état de $time. Ouvrir le combat.';
  }

  @override
  String get combatInterruptedTitle => 'Pas de nouvelles du MJ';

  @override
  String combatInterruptedBody(String time) {
    return 'Dernier état reçu à $time. Le combat réapparaîtra ici s\'il reprend.';
  }

  @override
  String get combatConnecting => 'Connexion au combat…';

  @override
  String get combatNoneTitle => 'Aucun combat en cours';

  @override
  String get combatNoneBody =>
      'Le combat est peut-être terminé, ou le MJ n\'est pas connecté. Il s\'affichera ici dès qu\'il reprend.';

  @override
  String get combatGroupNotAccessible => 'Ce groupe n\'est plus accessible.';

  @override
  String get combatEndedTitle => 'Combat terminé';

  @override
  String get combatEndedBeforeOrder =>
      'Le combat s\'est terminé avant que l\'ordre soit dévoilé.';

  @override
  String combatAnnounceStart(String group) {
    return 'Combat ! Le MJ lance un combat dans $group.';
  }

  @override
  String get combatAnnounceInitiativeRequested =>
      'Le MJ demande ton initiative.';

  @override
  String combatAnnounceInitiativeSent(int value) {
    return 'Initiative $value envoyée au MJ.';
  }

  @override
  String get combatAnnounceInitiativeReceived => 'Le MJ a reçu ton initiative.';

  @override
  String combatAnnounceInitiativeCorrected(int value) {
    return 'Le MJ a retenu $value.';
  }

  @override
  String get combatAnnounceOrderRevealed =>
      'L\'ordre d\'initiative est dévoilé.';

  @override
  String get combatAnnounceGmOffline =>
      'Le MJ semble hors ligne. La dernière vue reste affichée.';

  @override
  String get combatAnnounceGmBack => 'Le MJ est de retour.';

  @override
  String get combatStartBlockedByGrimoire =>
      'Un combat est mené depuis Grimoire.';

  @override
  String get combatBackHome => 'Retour à l\'accueil';
}
