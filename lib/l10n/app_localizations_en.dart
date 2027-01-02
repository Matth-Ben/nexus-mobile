// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get profileLanguageMenuEntry => 'Language';

  @override
  String get profileLanguageScreenTitle => 'LANGUAGE';

  @override
  String get profileLanguagePhoneOption => 'Phone language';

  @override
  String get profileLanguagePhoneOptionSubtitle => 'Langue du téléphone';

  @override
  String get profileLanguagePhoneOptionDetail =>
      'Suit la langue de l\'appareil (FR/EN) ; repli sur le français si l\'appareil utilise une autre langue. / Follows the device\'s language (FR/EN); falls back to French otherwise.';

  @override
  String get profileLanguageFrenchOption => 'Français';

  @override
  String get profileLanguageEnglishOption => 'English';

  @override
  String get profileLanguageSaveError =>
      'Couldn\'t save this setting. Please try again.';

  @override
  String get authLoginBrandTitle => 'NEXUS JDR';

  @override
  String get authLoginTagline => 'The adventurers\' registry';

  @override
  String get authLoginSharedAccountNotice =>
      'Same account as the Histoires app';

  @override
  String get authLoginCardTitleSignUp => 'CREATE AN ACCOUNT';

  @override
  String get authLoginCardTitleLogin => 'ENTER THE TAVERN';

  @override
  String get authLoginEmailLabel => 'Email address';

  @override
  String get authLoginEmailHint => 'name@example.com';

  @override
  String get authLoginPasswordLabel => 'Password';

  @override
  String get authLoginPasswordHint => '••••••••';

  @override
  String get authLoginForgotPasswordLink => 'Forgot password?';

  @override
  String get authLoginConfirmPasswordLabel => 'Confirm password';

  @override
  String get authLoginPseudoLabel => 'Display name';

  @override
  String get authLoginPseudoHint => 'What would you like to be called?';

  @override
  String get authLoginPseudoHelper =>
      'Optional — you can change this later in your profile.';

  @override
  String get authLoginSubmitSignUp => 'Create account';

  @override
  String get authLoginSubmitLogin => 'Enter';

  @override
  String get authLoginOrDivider => 'OR';

  @override
  String get authLoginContinueWithApple => 'Continue with Apple';

  @override
  String get authLoginContinueWithGoogle => 'Continue with Google';

  @override
  String get authLoginSwitchModePromptLogin => 'Already have an account? ';

  @override
  String get authLoginSwitchModePromptSignUp => 'Don\'t have an account? ';

  @override
  String get authLoginSwitchModeActionLogin => 'Log in';

  @override
  String get authLoginSwitchModeActionSignUp => 'Create an account';

  @override
  String get authLoginSignUpConfirmationTitle => 'CHECK YOUR EMAIL';

  @override
  String authLoginSignUpConfirmationBody(String email) {
    return 'A confirmation email has just been sent to $email. Click the link it contains to activate your account.';
  }

  @override
  String get authLoginBackToLogin => 'Back to login';

  @override
  String get authForgotPasswordTitle => 'Forgot your password?';

  @override
  String get authForgotPasswordDescription =>
      'Enter your email address: we\'ll send you a link to set a new password.';

  @override
  String get authForgotPasswordEmailHint => 'name@example.com';

  @override
  String get authForgotPasswordCancel => 'Cancel';

  @override
  String get authForgotPasswordSubmit => 'Send link';

  @override
  String get authForgotPasswordNeutralMessage =>
      'If an account exists with this email, a reset link has just been sent.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorEmailAlreadyExists =>
      'An account already exists with this email address.';

  @override
  String authErrorWeakPassword(int minLength) {
    return 'Password must be at least $minLength characters long.';
  }

  @override
  String get authErrorEmailNotConfirmed =>
      'Confirm your email address before signing in (check your inbox).';

  @override
  String get authErrorInvalidEmail => 'Invalid email address.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please try again in a few moments.';

  @override
  String get authErrorNetwork =>
      'Couldn\'t reach the server. Check your internet connection and try again.';

  @override
  String get authErrorBrowserLaunchFailed =>
      'Couldn\'t open the browser to continue with Google. Please try again.';

  @override
  String get authErrorUnexpected =>
      'An unexpected error occurred. Please try again.';

  @override
  String get authValidationEmailRequired => 'Enter your email address.';

  @override
  String get authValidationEmailInvalid => 'Invalid email address.';

  @override
  String get authValidationPasswordRequired => 'Enter your password.';

  @override
  String authValidationPasswordTooShort(int minLength) {
    return 'Password must be at least $minLength characters long.';
  }

  @override
  String get authValidationPasswordConfirmationRequired =>
      'Confirm your password.';

  @override
  String get authValidationPasswordConfirmationMismatch =>
      'Passwords don\'t match.';

  @override
  String get profileMenuTitle => 'PROFILE';

  @override
  String get profileMenuEditProfile => 'Edit profile';

  @override
  String get profileMenuNotifications => 'Notifications';

  @override
  String get profileMenuPrivacy => 'Privacy & data';

  @override
  String get profileMenuHelp => 'Help & support';

  @override
  String get profileMenuSignOut => 'Sign out';

  @override
  String get profileCreditsScreenTitle => 'CREDITS & LICENSES';

  @override
  String get profileCreditsGameContentTitle => 'Game content';

  @override
  String get profileCreditsGameContentPara1 =>
      'Part of the rules content used by Nexus JDR comes from the System Reference Document (SRD), published under the Creative Commons Attribution 4.0 International license (CC BY 4.0). The corresponding attribution statements and the changes made are listed below.';

  @override
  String get profileCreditsModifiedPrefix => 'Modified: ';

  @override
  String get profileCreditsSrd51Label => 'SRD 5.1 (2014 rules)';

  @override
  String get profileCreditsSrd51Attribution =>
      'This work includes material taken from the System Reference Document 5.1 (“SRD 5.1”) by Wizards of the Coast LLC and available at https://dnd.wizards.com/resources/systems-reference-document. The SRD 5.1 is licensed under the Creative Commons Attribution 4.0 International License available at https://creativecommons.org/licenses/by/4.0/legalcode.';

  @override
  String get profileCreditsSrd51Modified =>
      'text taken in whole or in part from the French SRD 5.1, or translated into French from the English SRD 5.1 (unofficial translation) and sometimes summarized; some names differ from the official French translation; weights and distances given in kilograms and meters; content split into fields and presentation adapted to the app.';

  @override
  String get profileCreditsSrd52Label => 'SRD 5.2 (2024 rules)';

  @override
  String get profileCreditsSrd52Attribution =>
      'This work includes material from the System Reference Document 5.2 (“SRD 5.2”) by Wizards of the Coast LLC, available at https://www.dndbeyond.com/srd. The SRD 5.2 is licensed under the Creative Commons Attribution 4.0 International License, available at https://creativecommons.org/licenses/by/4.0/legalcode.';

  @override
  String get profileCreditsSrd52Modified =>
      'translated from English into French (unofficial translation), sometimes summarized; distances and weights converted to meters and kilograms; content split into fields and presentation adapted to the app.';

  @override
  String get profileCreditsNonSrdContent =>
      'Some of the game content in Nexus JDR is not part of the SRD (including many spells, subclasses, feats, backgrounds, races and class options). This content is not covered by the Creative Commons Attribution 4.0 license cited above.';

  @override
  String get profileCreditsGameContentPara2 =>
      'Dungeons & Dragons and D&D are trademarks of Wizards of the Coast LLC. Nexus JDR is not affiliated with or endorsed by Wizards of the Coast.';

  @override
  String get profileCreditsFontsTitle => 'Fonts';

  @override
  String get profileCreditsFontsPara1 =>
      'Press Start 2P (The Press Start 2P Project Authors) and Work Sans (The Work Sans Project Authors) are distributed under the SIL Open Font License, version 1.1 (scripts.sil.org/OFL), and bundled as-is with the application from the official Google Fonts repository (github.com/google/fonts).';

  @override
  String get profileCreditsOpenSourceTitle => 'Open source libraries';

  @override
  String get profileCreditsOpenSourcePara1 =>
      'Flutter · Riverpod · Supabase Flutter · Drift · Freezed · go_router · image_picker · file_picker · connectivity_plus · package_info_plus · share_plus · app_settings · url_launcher · Firebase (Core, Messaging) · shared_preferences';

  @override
  String get profileCreditsOpenSourcePara2 =>
      'As well as the other libraries listed in the project\'s pubspec.yaml file, each under its own original open source license.';

  @override
  String get profileCreditsLastUpdated => 'Last updated: November 25, 2026';

  @override
  String get profileDeleteAccountScreenTitle => 'DELETE ACCOUNT';

  @override
  String get profileDeleteAccountOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileDeleteAccountGenericError =>
      'Couldn\'t delete the account. Please try again.';

  @override
  String get profileDeleteAccountWrongPassword => 'Incorrect password.';

  @override
  String get profileDeleteAccountWarningTitle => 'IRREVERSIBLE ACTION';

  @override
  String get profileDeleteAccountWarningMessage =>
      'This action is irreversible. It will permanently delete:\n• All your characters and their portraits\n• Your links to the stories you\'ve joined\n• All the stories you\'ve created as a GM on the Histoires app (and your players\' access to those stories)\n\nThis action cannot be undone.';

  @override
  String get profileDeleteAccountConfirmationCheckboxLabel =>
      'I understand that this action is final and that my data cannot be recovered.';

  @override
  String get profileDeleteAccountWhatWillBeDeletedTitle =>
      'WHAT WILL BE DELETED';

  @override
  String get profileDeleteAccountChecklistCharacters =>
      'All your characters and their sheets';

  @override
  String get profileDeleteAccountChecklistStories =>
      'Your access to shared stories';

  @override
  String get profileDeleteAccountChecklistProfile =>
      'Your profile and preferences';

  @override
  String get profileDeleteAccountPasswordSectionTitle =>
      'ENTER YOUR PASSWORD TO CONFIRM';

  @override
  String get profileDeleteAccountPasswordHint => '••••••••';

  @override
  String get profileDeleteAccountSubmitInProgress => 'Deleting…';

  @override
  String get profileDeleteAccountSubmitLabel => 'Delete permanently';

  @override
  String get profileDeleteAccountCancel => 'Cancel';

  @override
  String get profileEditScreenTitle => 'EDIT PROFILE';

  @override
  String get profileEditPseudoLabel => 'Nickname';

  @override
  String get profileEditPseudoHint => 'What should we call you?';

  @override
  String get profileEditEmailLabel => 'Email';

  @override
  String get profileEditEmailChangeNotice =>
      'Changing your email sends a confirmation link to the new address.';

  @override
  String get profileEditChangePassword => 'Change password';

  @override
  String get profileEditSaveButton => 'Save';

  @override
  String get profileEditSavedSnackbar => 'Nickname updated.';

  @override
  String get profileEditOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileEditGenericError =>
      'Couldn\'t save the changes. Please try again.';

  @override
  String get profileEditTakePhoto => 'Take a photo';

  @override
  String get profileEditChoosePhoto => 'Choose from gallery';

  @override
  String get profileFaqScreenTitle => 'FREQUENTLY ASKED QUESTIONS';

  @override
  String get profileFaqQuestion1 =>
      'How do I import a character from aidedd.org?';

  @override
  String get profileFaqAnswer1 =>
      'On aidedd.org, open your character sheet and use its XML export (the site\'s export button). In Nexus JDR, go to the Characters list and tap \"Import XML\" at the bottom of the screen, next to \"+ Create\", then select that .xml file. The app automatically pre-fills the sheet (stats, class, race, spells, inventory...) and shows you a review screen before saving it, with a badge on any fields it couldn\'t recognize so you can fill them in yourself.';

  @override
  String get profileFaqQuestion2 => 'How do I join my GM\'s story?';

  @override
  String get profileFaqAnswer2 =>
      'Your GM sends you an invitation link from the Histoires app. On Android, open that link on your phone: Nexus JDR opens on the invitation (sign in first if needed, you then land back on it). The app shows you the story\'s name and the GM\'s name; by joining, your character becomes visible to the GM in read-only mode, and you can leave the story at any time from its sheet. You then pick the character to attach, or create a new one. The app does not send an invitation notification and does not offer manual code entry for now; opening the link in the app is not yet available on iPhone/iPad.';

  @override
  String get profileFaqQuestion3 => 'Are my characters saved offline?';

  @override
  String get profileFaqAnswer3 =>
      'Mostly. Without a connection you can view your list and the sheets you have already opened, and edit hit points (and temporary HP), spell slots, innate spells, features, conditions, rest, prepared spells, equipped or attuned items, inspiration, AC bonus, currency, journal and inventory (custom item, removal, use, loot). These changes are held on your device, then sent automatically when the network is back. Only one rest is held at a time per character: until it is sent, a second rest is refused; wait until you\'re back online. To add a catalog item offline, open the catalog at least once while online; a custom item always works. The banner at the top of the screen shows the status: \"Offline\", \"N changes pending\" or \"Synced\". If the same sheet was edited on another device, an alert tells you; your offline change is applied on top. Still needing a connection: character creation, level-up, marking dead or reviving, archiving or deleting a character, character story, pact weapon, portrait, sharing, groups, XML import and export, account deletion and bug reports.';

  @override
  String get profileFaqQuestion4 => 'How does leveling up work?';

  @override
  String get profileFaqAnswer4 =>
      'From the character sheet, the \"Level up\" screen guides you step by step: new hit points, unlocked class features, new spell slots if your class casts spells, and an ability score increase if the level allows it. Nothing is applied until you confirm the summary screen.';

  @override
  String get profileFaqQuestion5 => 'How do I change my character\'s portrait?';

  @override
  String get profileFaqAnswer5 =>
      'Open the character sheet, tap its portrait, then choose \"Take a photo\" or \"Choose from gallery\". You can then crop the image before saving it — it\'s stored securely and linked only to that character.';

  @override
  String get profileFaqQuestion6 => 'How do I delete my account?';

  @override
  String get profileFaqAnswer6 =>
      'From Profile > Privacy & data > Delete my account, at the bottom of the screen (danger zone). This action is irreversible: it permanently deletes your characters, their portraits and all links to stories. You can export your data before confirming.';

  @override
  String get profileHelpScreenTitle => 'HELP & SUPPORT';

  @override
  String get profileHelpSectionFaq => 'FREQUENTLY ASKED QUESTIONS';

  @override
  String get profileHelpFaqQuestion1 =>
      'How do I import a character from aidedd.org?';

  @override
  String get profileHelpFaqQuestion2 => 'How do I join my GM\'s story?';

  @override
  String get profileHelpFaqQuestion3 => 'Are my characters saved offline?';

  @override
  String get profileHelpFaqSeeAll => 'See all questions';

  @override
  String get profileHelpSectionContact => 'CONTACT US';

  @override
  String get profileHelpContactSupport => 'Contact support';

  @override
  String get profileHelpReportBug => 'Report a bug';

  @override
  String get profileHelpContactFooterNote =>
      'Replies within 48h on weekdays. A snapshot of your device\'s technical info is attached automatically.';

  @override
  String get profileHelpSectionAbout => 'ABOUT';

  @override
  String get profileHelpReplayOnboarding => 'Replay the app introduction';

  @override
  String get profileHelpLegalMentions => 'Legal notice / Terms';

  @override
  String get profileHelpCredits => 'Credits & licenses';

  @override
  String get profileHelpAboutFooterNote =>
      'Part of the game content comes from the SRD (CC BY 4.0). Sources and attributions are detailed in \"Credits & licenses\".';

  @override
  String profileHelpFooterVersionWithNumber(String version) {
    return 'Nexus JDR — Personnages · v$version';
  }

  @override
  String get profileHelpFooterVersionWithoutNumber => 'Nexus JDR — Personnages';

  @override
  String get profileHelpNoMailApp =>
      'No email application is configured on this device.';

  @override
  String get profileHelpGenericMailError =>
      'Couldn\'t open the email application. Please try again.';

  @override
  String get profileLegalScreenTitle => 'LEGAL NOTICE / TERMS';

  @override
  String get profileLegalEditorTitle => 'Publisher';

  @override
  String get profileLegalEditorPara1 => 'Matthias Benoit';

  @override
  String get profileLegalEditorPara2 => 'Contact: support@nexus-jdr.app';

  @override
  String get profileLegalHostingTitle => 'Hosting';

  @override
  String get profileLegalHostingPara1 =>
      'The application and its data are hosted by Supabase (database, authentication, file storage).';

  @override
  String get profileLegalPurposeTitle => 'Purpose of the application';

  @override
  String get profileLegalPurposePara1 =>
      'Nexus JDR — Personnages lets you create, import and manage Dungeons & Dragons 5e characters, alone or synced with the \"Histoires\" app used by your Game Master.';

  @override
  String get profileLegalTermsTitle => 'Terms of use';

  @override
  String get profileLegalTermsPara1 =>
      'Using the application requires an account. You are responsible for the accuracy of the information you provide and for keeping your credentials confidential. The publisher reserves the right to suspend an account in case of abuse.';

  @override
  String get profileLegalIntellectualPropertyTitle => 'Intellectual property';

  @override
  String get profileLegalIntellectualPropertyPara1 =>
      'Part of the Dungeons & Dragons 5e rules content comes from the System Reference Document (SRD 5.1 and 5.2), under the Creative Commons Attribution 4.0 International license (CC BY 4.0); the rest of the game content is not from the SRD and is not covered by this license. Attribution statements and the changes made are listed in \"Credits & licenses\". The code, design and the \"Nexus JDR\" brand belong to the app\'s publisher.';

  @override
  String get profileLegalTerminationTitle => 'Termination';

  @override
  String get profileLegalTerminationPara1 =>
      'You can delete your account at any time from Profile > Privacy & data > Delete my account.';

  @override
  String get profileLegalGoverningLawTitle => 'Governing law';

  @override
  String get profileLegalGoverningLawPara1 =>
      'This notice is governed by French law.';

  @override
  String get profileLegalLastUpdated => 'Last updated: November 25, 2026';

  @override
  String get profileNotificationsScreenTitle => 'NOTIFICATIONS';

  @override
  String get profileNotificationsOsPermissionDenied =>
      'Notifications are disabled at the phone level. Enable them in your device settings to receive them.';

  @override
  String get profileNotificationsPushToggle => 'Push notifications';

  @override
  String get profileNotificationsSectionTriggers => 'TRIGGERS';

  @override
  String get profileNotificationsGmCombat => 'GM combat and reveals';

  @override
  String get profileNotificationsGmCombatSubtitle =>
      'Combat start, your turn and what the GM shows you.';

  @override
  String get profileNotificationsRestReminder =>
      'Long rest not taken in a while';

  @override
  String get profileNotificationsAccessRevoked =>
      'Access removed or changed by the GM';

  @override
  String get profileNotificationsNewVersion => 'New update available';

  @override
  String get profileNotificationsSectionEmail => 'EMAIL';

  @override
  String get profileNotificationsEmailDigest => 'Receive an email summary';

  @override
  String get profileNotificationsEmailDigestSubtitle =>
      'Weekly summary of characters who have progressed.';

  @override
  String get profileNotificationsSystemNote =>
      'System permissions (notifications) can also be managed from your phone\'s settings.';

  @override
  String get profileNotificationsGenericError =>
      'Couldn\'t save this setting. Please try again.';

  @override
  String get profileNotificationsLoadError =>
      'Couldn\'t load your notification preferences. Please try again.';

  @override
  String get profileNotificationsRetry => 'Retry';

  @override
  String get profilePrivacyPolicyScreenTitle => 'PRIVACY POLICY';

  @override
  String get profilePrivacyPolicyIntroductionTitle => 'Introduction';

  @override
  String get profilePrivacyPolicyIntroductionPara1 =>
      'This policy explains what data Nexus JDR collects, why, who it\'s shared with, and how you can access, export or delete it.';

  @override
  String get profilePrivacyPolicySection1Title =>
      '1. Who is responsible for your data';

  @override
  String get profilePrivacyPolicySection1Para1 =>
      'This policy applies to the Nexus JDR — Personnages mobile app (Android) and to the Nexus JDR \"Histoires\" web app (nexus-jdr.app), which share the same account.';

  @override
  String get profilePrivacyPolicySection1Para2 =>
      'Data controller: Matthias Benoit, publisher of Nexus JDR. Contact: support@nexus-jdr.app.';

  @override
  String get profilePrivacyPolicySection2Title => '2. Data we collect';

  @override
  String get profilePrivacyPolicySection2Para1 =>
      '• Account: email address and password (the password is stored encrypted by our authentication service, we never see it), displayed nickname and optional avatar.';

  @override
  String get profilePrivacyPolicySection2Para2 =>
      '• Game content: everything you create — characters (stats, skills, spells, inventory, appearance, backstory), journal, group notes, groups and stories you\'ve joined, character files you import.';

  @override
  String get profilePrivacyPolicySection2Para3 =>
      '• Photos: character portrait, gallery and avatar — only images you choose to take with the camera, import from your gallery, or from a web address.';

  @override
  String get profilePrivacyPolicySection2Para4 =>
      '• Voice dictation (group notes, optional): the microphone is only used while you\'re dictating. Speech recognition is handled by your phone\'s own service (for example Google on Android); we only receive the resulting text, never the audio recording.';

  @override
  String get profilePrivacyPolicySection2Para5 =>
      '• Notifications: a technical identifier for your device (notification token) and your notification preferences, to send you reminders and news about your groups.';

  @override
  String get profilePrivacyPolicySection2Para6 =>
      '• Usage statistics: screens viewed and actions taken in the app, along with technical information (device model, system, app version) and a pseudonymous identifier generated by the measurement tool. These statistics are not linked to your account or your email address.';

  @override
  String get profilePrivacyPolicySection2Para7 =>
      '• Bug reports: title, description and severity you enter, app version, platform and, if you choose, the character involved.';

  @override
  String get profilePrivacyPolicySection3Title => '3. What we don\'t collect';

  @override
  String get profilePrivacyPolicySection3Para1 =>
      'No location data, no contacts, no payment data. No ads are shown and no data is sold.';

  @override
  String get profilePrivacyPolicySection4Title => '4. Why we use this data';

  @override
  String get profilePrivacyPolicySection4Para1 =>
      '• To provide the service (account, sheets, groups, syncing with your GM, photos, notifications you enable): this is necessary to perform the service you use.';

  @override
  String get profilePrivacyPolicySection4Para2 =>
      '• To improve the app (usage statistics): legitimate interest in understanding which features are used. You can opt out at any time from Profile > Privacy & data > Share my usage data.';

  @override
  String get profilePrivacyPolicySection4Para3 =>
      '• To fix the bugs you report to us.';

  @override
  String get profilePrivacyPolicySection5Title =>
      '5. Who your data is shared with';

  @override
  String get profilePrivacyPolicySection5Para1 =>
      'With other users, only at your own initiative: the GM and members of the stories or groups you join see the characters you attach to them; if you create a sheet-sharing link, anyone with that link can view the sheet read-only, until you disable it.';

  @override
  String get profilePrivacyPolicySection5Para2 =>
      'With our technical service providers, who process data on our behalf:';

  @override
  String get profilePrivacyPolicySection5Para3 =>
      '• Supabase — hosting of the database, authentication and photos.';

  @override
  String get profilePrivacyPolicySection5Para4 =>
      '• Google Firebase — sending notifications (Firebase Cloud Messaging) and usage statistics (Firebase Analytics).';

  @override
  String get profilePrivacyPolicySection5Para5 =>
      '• Google Firebase Crashlytics — crash reports (technical error traces and information about your device), collected systematically to keep the app stable. Unlike usage statistics (Firebase Analytics/PostHog, see above), this collection cannot be disabled from the app: our legitimate interest in diagnosing and fixing app crashes prevails here.';

  @override
  String get profilePrivacyPolicySection5Para6 =>
      '• PostHog (hosted in the European Union) — usage statistics.';

  @override
  String get profilePrivacyPolicySection5Para7 =>
      '• GitHub — tracking of reported bugs: the content of a report (title, description, severity, version, platform) is published as a ticket in a public repository, without your email address or name. Please don\'t include any personal information in it.';

  @override
  String get profilePrivacyPolicySection5Para8 =>
      '• Resend — sending transactional emails (account confirmation, password reset).';

  @override
  String get profilePrivacyPolicySection5Para9 =>
      '• Vercel — hosting of the nexus-jdr.app website.';

  @override
  String get profilePrivacyPolicySection5Para10 =>
      'Some of these providers may process data outside the European Union; these transfers are governed by the safeguards required by the GDPR (European Commission standard contractual clauses or the EU–US Data Privacy Framework).';

  @override
  String get profilePrivacyPolicySection6Title => '6. Retention period';

  @override
  String get profilePrivacyPolicySection6Para1 =>
      '• Account, game content and photos: for as long as your account exists. They are permanently deleted as soon as you delete your account.';

  @override
  String get profilePrivacyPolicySection6Para2 =>
      '• Usage statistics: kept in pseudonymous form, unlinked from your account, for the retention period set in the measurement tools.';

  @override
  String get profilePrivacyPolicySection6Para3 =>
      '• Bug reports: for as long as needed to process them.';

  @override
  String get profilePrivacyPolicySection7Title => '7. Your rights';

  @override
  String get profilePrivacyPolicySection7Para1 =>
      'Under the GDPR, you have the right to access, rectify, erase, port, object to and restrict the processing of your data. Directly from the app:';

  @override
  String get profilePrivacyPolicySection7Para2 =>
      '• Export your data: Profile > Privacy & data > Export my data.';

  @override
  String get profilePrivacyPolicySection7Para3 =>
      '• Delete your account and all your data: Profile > Privacy & data > Delete my account.';

  @override
  String get profilePrivacyPolicySection7Para4 =>
      '• Disable usage statistics: Profile > Privacy & data.';

  @override
  String get profilePrivacyPolicySection7Para5 =>
      '• Disable notifications: in the app\'s or your phone\'s notification settings.';

  @override
  String get profilePrivacyPolicySection7Para6 =>
      'For any other request, write to support@nexus-jdr.app. You can also file a complaint with the CNIL (www.cnil.fr).';

  @override
  String get profilePrivacyPolicySection8Title => '8. Security';

  @override
  String get profilePrivacyPolicySection8Para1 =>
      'Exchanges with our servers are encrypted (HTTPS). Access to your data is protected by your account\'s authentication and by access rules that prevent any other user from reading or modifying what you don\'t share.';

  @override
  String get profilePrivacyPolicySection9Title => '9. Changes to this policy';

  @override
  String get profilePrivacyPolicySection9Para1 =>
      'This policy may evolve along with the application. The last update date appears at the bottom of this screen; in case of a significant change, you will be notified in the app.';

  @override
  String get profilePrivacyPolicyLastUpdated =>
      'Last updated: November 1, 2026';

  @override
  String get profilePrivacyScreenTitle => 'PRIVACY';

  @override
  String get profilePrivacyDataSectionTitle => 'MY DATA';

  @override
  String get profilePrivacyExportData => 'Export my data';

  @override
  String get profilePrivacyPolicyLink => 'Privacy policy';

  @override
  String get profilePrivacyDevicePermissions => 'Device permissions';

  @override
  String get profilePrivacyExportNote =>
      'The export contains your profile, your characters (their inventory, spells and history), your groups and your group notes (JSON, offered for sharing from your device).';

  @override
  String get profilePrivacyShareUsageData => 'Share my usage data';

  @override
  String get profilePrivacyShareUsageDataSubtitle =>
      'Anonymous usage statistics (Firebase Analytics, PostHog), to improve the app. Can be disabled at any time — crash reports always stay active for the app\'s stability (see Privacy policy).';

  @override
  String get profilePrivacyDangerZoneTitle => 'DANGER ZONE';

  @override
  String get profilePrivacyDeleteAccount => 'Delete my account';

  @override
  String get profileAvatarCropScreenTitle => 'CROP';

  @override
  String get profileAvatarCropInstructions => 'Pinch to zoom, drag to crop.';

  @override
  String get profileAvatarCropCancel => 'Cancel';

  @override
  String get profileAvatarCropConfirm => 'Confirm';

  @override
  String get profileAvatarCropOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileAvatarCropGenericError =>
      'Couldn\'t update the avatar. Please try again.';

  @override
  String get profileAvatarCropPrepareImageError =>
      'Couldn\'t prepare the image. Please try again.';

  @override
  String get profileAvatarEditSheetTitle => 'Avatar';

  @override
  String get profileAvatarEditTakePhoto => 'Take a photo';

  @override
  String get profileAvatarEditChooseGallery => 'Choose from gallery';

  @override
  String get profileAvatarEditRemovePhoto => 'Remove photo';

  @override
  String get profileAvatarEditRemovedSnackbar => 'Photo removed.';

  @override
  String get profileAvatarEditGenericError =>
      'Couldn\'t update the avatar. Please try again.';

  @override
  String get profileAvatarEditRemoveConfirmTitle => 'Remove the photo?';

  @override
  String get profileAvatarEditRemoveConfirmCancel => 'Cancel';

  @override
  String get profileAvatarEditRemoveConfirmAction => 'Remove';

  @override
  String get profileChangeEmailTitle => 'Email address';

  @override
  String get profileChangeEmailInfoBanner =>
      'A confirmation email will be sent to this address. The change won\'t take effect until it\'s confirmed.';

  @override
  String get profileChangeEmailFieldLabel => 'New email address';

  @override
  String get profileChangeEmailHint => 'name@example.com';

  @override
  String profileChangeEmailCurrentAddress(String email) {
    return 'Current address: $email';
  }

  @override
  String get profileChangeEmailCancel => 'Cancel';

  @override
  String get profileChangeEmailSave => 'Save';

  @override
  String get profileChangeEmailConfirmationSnackbar =>
      'Confirmation email sent. Check your inbox to finish the change.';

  @override
  String get profileChangeEmailOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileChangeEmailGenericError =>
      'Couldn\'t send the new email. Please try again.';

  @override
  String get profileChangePasswordTitle => 'Password';

  @override
  String get profileChangePasswordNewLabel => 'New password';

  @override
  String get profileChangePasswordHint => '••••••••';

  @override
  String get profileChangePasswordConfirmLabel => 'Confirm password';

  @override
  String get profileChangePasswordCancel => 'Cancel';

  @override
  String get profileChangePasswordSave => 'Save';

  @override
  String get profileChangePasswordUpdatedSnackbar => 'Password updated.';

  @override
  String get profileChangePasswordOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileChangePasswordGenericError =>
      'Couldn\'t update the password. Please try again.';

  @override
  String get profileDevicePermissionsTitle => 'Device permissions management';

  @override
  String get profileDevicePermissionsBody =>
      'Nexus JDR only uses the camera and gallery to set your character\'s portrait or your avatar. To change these permissions, open your phone\'s settings.';

  @override
  String get profileDevicePermissionsOpenSettings => 'Open settings';

  @override
  String get profileEditDisplayNameTitle => 'Nickname';

  @override
  String get profileEditDisplayNameFieldLabel => 'Display name';

  @override
  String get profileEditDisplayNameHint => 'What should we call you?';

  @override
  String get profileEditDisplayNameCancel => 'Cancel';

  @override
  String get profileEditDisplayNameSave => 'Save';

  @override
  String get profileEditDisplayNameUpdatedSnackbar => 'Nickname updated.';

  @override
  String get profileEditDisplayNameOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileEditDisplayNameGenericError =>
      'Couldn\'t save the changes. Please try again.';

  @override
  String get profileExportDataTitle => 'Export my data';

  @override
  String get profileExportDataDescription =>
      'Generates a JSON file containing your profile, all your characters and their related data (inventory, spells, history), as well as your groups and group notes. The file will be offered for sharing/saving from your device.';

  @override
  String get profileExportDataCancel => 'Cancel';

  @override
  String get profileExportDataGenerate => 'Generate export';

  @override
  String get profileExportDataGeneratedSnackbar => 'Export generated.';

  @override
  String get profileExportDataOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileExportDataGenericError =>
      'Couldn\'t generate the export. Please try again.';

  @override
  String get profileReportBugSentSnackbar =>
      'Thanks, your report has been sent!';

  @override
  String get profileReportBugSeverityMinorTitle => 'Annoying';

  @override
  String get profileReportBugSeverityMinorSubtitle =>
      'A nuisance, but you can keep playing';

  @override
  String get profileReportBugSeverityMajorTitle => 'Problematic';

  @override
  String get profileReportBugSeverityMajorSubtitle =>
      'It complicates things, but there\'s a way around it';

  @override
  String get profileReportBugSeverityBlockingTitle => 'It blocks everything';

  @override
  String get profileReportBugSeverityBlockingSubtitle =>
      'Impossible to continue without this';

  @override
  String get profileReportBugSeverityContentTitle => 'Content to fix';

  @override
  String get profileReportBugSeverityContentSubtitle =>
      'Mistake or omission in a spell, item, rule or translation';

  @override
  String get profileReportBugOfflineMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get profileReportBugGenericError =>
      'Couldn\'t send the report. Please try again.';

  @override
  String get profileReportBugScreenshotUploadError =>
      'Couldn\'t send the screenshot. Please try again, or remove it to send the report without it.';

  @override
  String get profileReportBugCaptureTooLarge =>
      'This image is too large (over 5 MB), even compressed. Please choose another one.';

  @override
  String get profileReportBugCaptureUnsupportedFormat =>
      'This image format isn\'t supported. Please choose another image.';

  @override
  String get profileReportBugCaptureAccessDenied =>
      'Access to your photos or camera is denied. Allow it in your phone\'s settings.';

  @override
  String get profileReportBugCapturePrivacyNotice =>
      'Optional, a single image. It stays private: only the development team sees it, it\'s never published with your report, and it\'s deleted with your account. Still, avoid leaving any personal information in it.';

  @override
  String get profileReportBugAddCaptureSemanticLabel =>
      'Add a screenshot (optional)';

  @override
  String get profileReportBugAddCapture => 'Add a screenshot';

  @override
  String get profileReportBugCaptureSectionTitle => 'Screenshot';

  @override
  String get profileReportBugTitle => 'Report a bug';

  @override
  String get profileReportBugFieldTitleLabel => 'Title';

  @override
  String get profileReportBugFieldTitleHint =>
      'One-sentence summary (e.g. \"The HP button doesn\'t respond\")';

  @override
  String get profileReportBugFieldDescriptionLabel => 'Description';

  @override
  String get profileReportBugFieldDescriptionHint =>
      'What happened? What were you doing when the bug occurred?';

  @override
  String get profileReportBugSeveritySectionTitle => 'What kind of issue?';

  @override
  String get profileReportBugCancel => 'Cancel';

  @override
  String get profileReportBugSend => 'Send';

  @override
  String get profileReportBugCaptureSheetTitle => 'Screenshot';

  @override
  String get profileReportBugChooseGallery => 'Choose from gallery';

  @override
  String get profileReportBugTakePhoto => 'Take a photo';

  @override
  String get profileReportBugPreparingImage => 'Preparing image…';

  @override
  String get profileReportBugPreparingImageSemanticLabel => 'Preparing image';

  @override
  String get profileReportBugAttachedLabel => 'Attached screenshot';

  @override
  String get profileReportBugReplace => 'Replace';

  @override
  String get profileReportBugRemove => 'Remove';

  @override
  String get profileReportBugReplaceSemanticLabel => 'Replace the screenshot';

  @override
  String get profileReportBugRemoveSemanticLabel => 'Remove the screenshot';

  @override
  String get profileReportBugAttachedImageSemanticLabel =>
      'Attached screenshot';

  @override
  String characterLevelAbbreviation(int level) {
    return 'Lvl. $level';
  }

  @override
  String get characterOfflineNotPersistedMessage =>
      'Offline: this action couldn\'t be saved. Try again once you\'re back online.';

  @override
  String get characterAccessDeniedErrorMessage =>
      'You don\'t have access to these characters.';

  @override
  String get characterNetworkErrorMessage =>
      'Couldn\'t reach the server. Check your internet connection and try again.';

  @override
  String get characterListHeaderTitle => 'YOUR ADVENTURERS';

  @override
  String get characterListSearchHint => 'Search for a character';

  @override
  String get characterListSearchClearTooltip => 'Clear';

  @override
  String get characterListFilterButtonLabel => 'Filter and sort characters';

  @override
  String get characterListFilterButtonActiveValue => 'Filter or sort active';

  @override
  String get characterListSelectionModeButtonLabel =>
      'Select multiple characters';

  @override
  String get characterListCreateButton => '+ Create';

  @override
  String get characterListImportXmlButton => 'Import XML';

  @override
  String get characterListImportErrorMessage =>
      'Couldn\'t read this file. Make sure it\'s really an aidedd.org XML export.';

  @override
  String get characterListSearchEmptyTitleNoQuery => 'NO RESULTS';

  @override
  String characterListSearchEmptyTitleWithQuery(String query) {
    return 'NO RESULTS FOR “$query”';
  }

  @override
  String get characterListSearchEmptyBodyNoQuery =>
      'No character matches this filter. Reset it to see all your characters again.';

  @override
  String get characterListSearchEmptyBodyWithQuery =>
      'Check the spelling, or reset the search to see all your characters again.';

  @override
  String get characterListSearchEmptyResetButton => 'Reset';

  @override
  String get characterListEmptyTitle => 'NO ADVENTURERS YET';

  @override
  String get characterListEmptyBody =>
      'Create your first character, or import one from aidedd.org, to start the adventure.';

  @override
  String get characterListDeleteSelectionGenericError =>
      'Couldn\'t delete the selected characters. Try again.';

  @override
  String characterListDeleteSelectionSucceededLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters deleted',
      one: '1 character deleted',
    );
    return '$_temp0';
  }

  @override
  String characterListDeleteSelectionFailedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters couldn\'t be deleted',
      one: '1 character couldn\'t be deleted',
    );
    return '$_temp0';
  }

  @override
  String get characterListFilterSheetTitle => 'Filter and sort';

  @override
  String get characterListFilterSheetStatusSection => 'Status';

  @override
  String get characterListFilterSheetClassSection => 'Class';

  @override
  String get characterListFilterSheetResetButton => 'Reset';

  @override
  String get characterListFilterSheetApplyButton => 'Apply';

  @override
  String get characterListFilterSheetStatusAlive => 'Alive';

  @override
  String get characterListFilterSheetStatusArchived => 'Archived';

  @override
  String get characterListFilterSheetStatusDead => 'Dead';

  @override
  String get characterCardArchivedBadge => 'ARCHIVED';

  @override
  String get characterCardDeadBadge => 'DEAD';

  @override
  String get characterCardActionSheetEdit => 'Edit';

  @override
  String get characterCardActionSheetShare => 'Share';

  @override
  String get characterCardActionSheetArchive => 'Archive this character';

  @override
  String get characterCardActionSheetUnarchive => 'Unarchive';

  @override
  String get characterCardActionSheetMarkDead => 'Mark as dead';

  @override
  String get characterCardActionSheetRevive => 'Revive';

  @override
  String get characterCardActionSheetDelete => 'Delete character';

  @override
  String get characterCardActionSheetUpdateStatusGenericError =>
      'Couldn\'t update the status. Try again.';

  @override
  String get characterCardActionSheetDeleteGenericError =>
      'Couldn\'t delete the character. Try again.';

  @override
  String characterDeleteConfirmationSingleTitle(String characterName) {
    return 'Delete $characterName?';
  }

  @override
  String get characterDeleteConfirmationBody =>
      'This action is permanent: the character and all their data (spells, inventory, history...) will be permanently deleted.';

  @override
  String characterDeleteConfirmationMultipleTitle(int count) {
    return 'Delete these $count characters?';
  }

  @override
  String get characterDeleteConfirmationMultipleBody =>
      'This action is permanent: the characters and all their data (spells, inventory, history...) will be permanently deleted.';

  @override
  String get characterDeleteConfirmationCancelButton => 'Cancel';

  @override
  String get characterDeleteConfirmationConfirmButton => 'Delete';

  @override
  String characterDeleteConfirmationMultipleConfirmButton(int count) {
    return 'Delete ($count)';
  }

  @override
  String characterSelectionActionBarSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters selected',
      one: '1 character selected',
      zero: 'No character selected',
    );
    return '$_temp0';
  }

  @override
  String get characterSelectionActionBarCancelButton => 'Cancel';

  @override
  String get characterSelectionActionBarDeleteButton => 'Delete';

  @override
  String characterNameTagChipSemanticLabel(String name) {
    return '$name, view details';
  }

  @override
  String get characterDetailTabCharacterLabel => 'CHAR.';

  @override
  String get characterDetailTabCharacterTitle => 'SHEET';

  @override
  String get characterDetailTabSkillsLabel => 'SKILLS';

  @override
  String get characterDetailTabSkillsTitle => 'SKILLS';

  @override
  String get characterDetailTabSpellsLabel => 'SPELLS';

  @override
  String get characterDetailTabSpellsTitle => 'SPELLS';

  @override
  String get characterDetailTabEquipmentLabel => 'GEAR';

  @override
  String get characterDetailTabEquipmentTitle => 'EQUIPMENT';

  @override
  String get characterDetailTabInventoryLabel => 'BAG';

  @override
  String get characterDetailTabInventoryTitle => 'BAG';

  @override
  String get characterDetailTabStoryTitle => 'STORY';

  @override
  String get characterDetailHistoryButtonLabel => 'Story';

  @override
  String get characterEquipmentSummaryRowStealthLabel => 'STEALTH';

  @override
  String get characterEquipmentSummaryRowStealthNormalValue => 'Normal';

  @override
  String get characterEquipmentSummaryRowStealthDisadvantageValue =>
      'Disadvantage';

  @override
  String get characterEquipmentSummaryRowLoadLabel => 'LOAD';

  @override
  String characterEquipmentSummaryRowLoadValue(String weight) {
    return '$weight kg';
  }

  @override
  String get characterEquipmentSummaryRowAttunedLabel => 'ATTUNED';

  @override
  String characterEquipmentSummaryRowAttunedValue(int count, int cap) {
    return '$count / $cap';
  }

  @override
  String get characterEquipmentRadialCirclePrincipalWeaponLabel =>
      'MAIN WEAPON';

  @override
  String get characterEquipmentRadialCircleArmorLabel => 'ARMOR';

  @override
  String get characterEquipmentRadialCircleShieldLabel => 'SHIELD';

  @override
  String get characterEquipmentRadialCircleAccessoryLabel => 'ACCESSORY';

  @override
  String get characterEquipmentRadialCircleAttunedLabel => 'ATTUNED';

  @override
  String get characterEquipmentRadialCircleEmptyPillValue => 'Free';

  @override
  String characterEquipmentRadialCircleArmorPillValue(int acBase) {
    return 'AC $acBase';
  }

  @override
  String characterEquipmentRadialCircleShieldPillValue(int acBase) {
    return '+$acBase AC';
  }

  @override
  String characterEquipmentRadialCircleOverflowSemantics(int total) {
    return '$total accessories worn in total';
  }

  @override
  String get characterInactiveWeaponSetRowPrincipalLabel => 'MAIN WEAPON';

  @override
  String get characterInactiveWeaponSetRowSecondaryLabel => 'SECONDARY WEAPON';

  @override
  String get characterInactiveWeaponSetRowEmptyValue => 'No weapon equipped';

  @override
  String characterInactiveWeaponSetRowMultipleValue(int count) {
    return '$count weapons equipped';
  }

  @override
  String get characterInactiveWeaponSetRowSwapAction => 'Swap';

  @override
  String characterInactiveWeaponSetRowSwapSemantics(String setLabel) {
    return 'Swap active weapon set for $setLabel';
  }

  @override
  String get characterWornEquipmentCardTitle => 'WORN EQUIPMENT';

  @override
  String get characterWornEquipmentCardEmptyMessage => 'No equipment worn yet.';

  @override
  String get characterWornEquipmentCardWeaponSetPrincipalLabel => 'Main weapon';

  @override
  String get characterWornEquipmentCardWeaponSetSecondaryLabel =>
      'Secondary weapon';

  @override
  String characterWornEquipmentCardArmorSubtitle(
    String categoryLabel,
    int acBase,
  ) {
    return '$categoryLabel · AC $acBase + Dex';
  }

  @override
  String get characterWornEquipmentCardShieldDescriptor => 'Off hand';

  @override
  String characterWornEquipmentCardShieldSubtitle(int acBase) {
    return 'Off hand · +$acBase AC';
  }

  @override
  String characterWornEquipmentCardWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get characterDetailHelpTooltip => 'Help';

  @override
  String get characterDetailMoreOptionsTooltip => 'More options';

  @override
  String get characterDetailSearchTooltip => 'Search';

  @override
  String get characterDetailMenuExportXml => 'Export as XML';

  @override
  String get characterDetailLoadErrorMessage =>
      'Unable to load this character. Please try again.';

  @override
  String get characterDetailInitiativeLabel => 'Initiative';

  @override
  String get characterDetailHpUpdateErrorMessage =>
      'Unable to update HP. Please try again.';

  @override
  String get characterDetailHpSyncErrorMessage =>
      'Unable to sync HP. Please try again.';

  @override
  String characterDetailFeatureUseSuccessMessage(String featureName) {
    return '$featureName used.';
  }

  @override
  String get characterDetailFeatureUseErrorMessage =>
      'Unable to use this feature. Please try again.';

  @override
  String get characterDetailFeatureSyncErrorMessage =>
      'Unable to sync class features. Please try again.';

  @override
  String characterDetailFeatUseSuccessMessage(String featName) {
    return '$featName used.';
  }

  @override
  String get characterDetailFeatUseErrorMessage =>
      'Unable to use this feat. Please try again.';

  @override
  String get characterDetailFeatSyncErrorMessage =>
      'Unable to sync feats. Please try again.';

  @override
  String characterDetailRaceTraitUseSuccessMessage(String traitName) {
    return '$traitName used.';
  }

  @override
  String get characterDetailRaceTraitUseErrorMessage =>
      'Unable to use this trait. Please try again.';

  @override
  String get characterDetailRaceTraitSyncErrorMessage =>
      'Unable to sync racial traits. Please try again.';

  @override
  String get characterDetailOfflineQueuedMessage =>
      'Offline: will sync once you\'re back online.';

  @override
  String get characterDetailRestAlreadyPendingMessage =>
      'A rest is already waiting to sync for this character. Wait until you\'re back online before taking another one.';

  @override
  String get characterDetailArmorClassAdjustErrorMessage =>
      'Unable to adjust Armor Class. Please try again.';

  @override
  String get characterVitalsCardRestButton => 'Rest';

  @override
  String get characterVitalsCardHpLabel => 'HIT POINTS';

  @override
  String characterRadialHubHpPillValue(int current, int max) {
    return '$current / $max HP';
  }

  @override
  String characterVitalsCardTemporaryHpChip(int amount) {
    return '+$amount temp. HP';
  }

  @override
  String get characterVitalsCardZeroHpLabel => 'At 0 HP';

  @override
  String get characterVitalsCardLevelUpLink => 'Level up';

  @override
  String get characterClassesSheetTitle => 'Classes & levels';

  @override
  String characterClassesSheetTotalLevel(int level) {
    return 'Total level $level';
  }

  @override
  String get characterClassesSheetPrimaryBadge => 'PRIMARY';

  @override
  String characterClassesSheetHitDieLabel(int hitDie) {
    return 'Hit die: d$hitDie';
  }

  @override
  String characterClassesSheetLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String get characterLevelBubbleAbbreviation => 'LVL';

  @override
  String get characterStatPillsSpeedLabel => 'SPEED';

  @override
  String get characterStatPillsArmorClassLabel => 'AC';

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
  String get characterAbilityAbbreviationStr => 'Str';

  @override
  String get characterAbilityAbbreviationDex => 'Dex';

  @override
  String get characterAbilityAbbreviationCon => 'Con';

  @override
  String get characterAbilityAbbreviationInt => 'Int';

  @override
  String get characterAbilityAbbreviationWis => 'Wis';

  @override
  String get characterAbilityAbbreviationCha => 'Cha';

  @override
  String get characterSavingThrowsCardTitle => 'SAVING THROWS';

  @override
  String get characterSkillsCardTitle => 'ALL 18 SKILLS';

  @override
  String get characterSkillsCardMasteredLegend => 'proficient';

  @override
  String get characterAppearanceCardTitle => 'PHYSICAL APPEARANCE';

  @override
  String get characterAppearanceCardSexeLabel => 'Sex';

  @override
  String get characterAppearanceCardAgeLabel => 'Age';

  @override
  String get characterAppearanceCardHeightLabel => 'Height';

  @override
  String get characterAppearanceCardWeightLabel => 'Weight';

  @override
  String get characterAppearanceCardEyesLabel => 'Eyes';

  @override
  String get characterAppearanceCardSkinLabel => 'Skin';

  @override
  String get characterAppearanceCardHairLabel => 'Hair';

  @override
  String get characterSkillsTabBodySegmentSkills => 'Skills';

  @override
  String get characterSkillsTabBodySegmentAbilities => 'Abilities';

  @override
  String get characterSkillsTabBodySearchHint => 'Search for a skill';

  @override
  String characterSkillsTabBodyNoMatchMessage(String query) {
    return 'No skill matches “$query”.';
  }

  @override
  String get connectionErrorStateBannerTitle => 'CONNECTION';

  @override
  String get connectionErrorStateTitle => 'Connection failed';

  @override
  String get connectionErrorStateBody =>
      'Check your internet connection and try again. Your characters remain available offline — changes will sync automatically once you\'re back online.';

  @override
  String get connectionErrorStateRetryButton => 'Retry';

  @override
  String get connectionErrorStateContinueOfflineLabel => 'Continue offline';

  @override
  String get connectionErrorStateContinueOfflineTooltip =>
      'Coming soon: offline reading of your characters is coming in an upcoming update. For now, a connection is required to load your characters.';

  @override
  String get hpAdjustmentSheetTitle => 'Adjust HP';

  @override
  String get hpAdjustmentSheetDamageOption => 'Damage';

  @override
  String get hpAdjustmentSheetHealOption => 'Healing';

  @override
  String get hpAdjustmentSheetTemporaryOption => 'Temp. HP';

  @override
  String get hpAdjustmentSheetCancelButton => 'Cancel';

  @override
  String get hpAdjustmentSheetDamageApplyButton => 'Inflict';

  @override
  String get hpAdjustmentSheetHealApplyButton => 'Heal';

  @override
  String get hpAdjustmentSheetTemporaryApplyButton => 'Add';

  @override
  String get addRewardSheetTitle => 'Add a reward';

  @override
  String get addRewardSheetCurrencyLabel => 'Currency';

  @override
  String get addRewardSheetItemsLabel => 'Items';

  @override
  String get addRewardSheetAddItemLabel => 'Add an item';

  @override
  String get addRewardSheetCancelButton => 'Cancel';

  @override
  String get addRewardSheetApplyButton => 'Add the reward';

  @override
  String addRewardSheetItemQuantityLabel(String name, int quantity) {
    return '$name × $quantity';
  }

  @override
  String get restSheetTitle => 'Rest';

  @override
  String restSheetCurrentHpLabel(int currentHp, int maxHp) {
    return 'Current HP: $currentHp / $maxHp';
  }

  @override
  String get restSheetShortOption => 'Short rest';

  @override
  String get restSheetLongOption => 'Long rest';

  @override
  String get restSheetCancelButton => 'Cancel';

  @override
  String get restSheetApplyButton => 'Apply';

  @override
  String get restSheetPreparedSpellsTitle => 'PREPARED SPELLS';

  @override
  String get restSheetKeepListOption => 'Keep my list';

  @override
  String get restSheetChangeSpellsOption => 'Change my spells';

  @override
  String get restSheetChangeSpellsHelper =>
      'After the rest, your spell list opens so you can choose which ones to prepare.';

  @override
  String get restSheetKeepListHelper =>
      'Your prepared spells stay the same after the rest.';

  @override
  String get restSheetLongHelpText =>
      'Restores HP to maximum, resets spell slots and recharges all features.';

  @override
  String get restSheetLongHelpTextWithoutSpellSlots =>
      'Restores HP to maximum and recharges all features.';

  @override
  String get restSheetAfterRestHpTileLabel => 'HP after rest';

  @override
  String get restSheetSpellSlotsTileLabel => 'Spell slots';

  @override
  String get restSheetSpellSlotsTileValue => 'All recovered';

  @override
  String get restSheetHitDiceSectionTitle => 'Hit dice';

  @override
  String restSheetHitDiceTileValue(int count) {
    return '$count recovered';
  }

  @override
  String get restSheetTemporaryHpTileLabel => 'Temporary HP';

  @override
  String get restSheetTemporaryHpTileValue => 'Removed';

  @override
  String restSheetHitDiceAvailableLabel(int remaining, int total, int hitDie) {
    return 'Hit dice available: $remaining/$total (d$hitDie)';
  }

  @override
  String get restSheetDiceToSpendLabel => 'Dice to spend';

  @override
  String get restSheetNoHitDiceAvailable =>
      'No hit dice available. The short rest remains free — no further action required.';

  @override
  String get restSheetRollMethodOption => 'Roll the dice';

  @override
  String get restSheetAverageMethodOption => 'Average value';

  @override
  String get restSheetRerollLink => 'Reroll the dice';

  @override
  String get restSheetAverageFormulaHint =>
      '(half the die rounded up, +1, per die)';

  @override
  String get restSheetAlreadyMaxHpMessage =>
      'HP already at maximum: this rest won\'t restore any additional HP.';

  @override
  String get restSheetHpRestoredTileLabel => 'HP restored';

  @override
  String restSheetHpRestoredTileValue(int gain) {
    String _temp0 = intl.Intl.pluralLogic(
      gain,
      locale: localeName,
      other: '+$gain',
      zero: 'None',
    );
    return '$_temp0';
  }

  @override
  String restSheetPoolRolledLabel(String className, int hitDie) {
    return '$className (d$hitDie)';
  }

  @override
  String restSheetRecoveredAllocationTitle(int count) {
    return 'Hit dice recovered: $count — distribute them among your classes';
  }

  @override
  String restSheetSpentDiceLabel(int spent) {
    return '$spent spent';
  }

  @override
  String restSheetRemainingToAllocateLabel(int remaining) {
    return 'Remaining to distribute: $remaining';
  }

  @override
  String diceRollSheetFormula(int roll, String modifier, int total) {
    return 'd20 ($roll) $modifier = $total';
  }

  @override
  String get diceRollSheetRerollButton => 'Reroll';

  @override
  String get armorClassBonusSheetTitle => 'AC Adjustment';

  @override
  String get armorClassBonusSheetBonusOption => 'Bonus';

  @override
  String get armorClassBonusSheetMalusOption => 'Penalty';

  @override
  String get armorClassBonusSheetClearButton => 'Clear';

  @override
  String get armorClassBonusSheetValidateButton => 'Confirm';

  @override
  String get levelUpScreenEyebrow => 'LEVEL UP';

  @override
  String get levelUpScreenLevelReachedEyebrow => 'LEVEL REACHED';

  @override
  String levelUpScreenLevelLabel(int level) {
    return 'LEVEL $level';
  }

  @override
  String get levelUpScreenComingSoonSnackBar => 'Coming soon';

  @override
  String get levelUpScreenGenericApplyError =>
      'Couldn\'t save this level up. Please try again.';

  @override
  String get levelUpScreenGenericLoadError =>
      'Couldn\'t load level up data. Please try again.';

  @override
  String get levelUpScreenClassDecisionInstruction =>
      'Choose how this level applies.';

  @override
  String levelUpScreenContinueClassOptionTitle(String className) {
    return 'Continue as $className';
  }

  @override
  String get levelUpScreenContinueClassBlockedSubtitle =>
      'This level requires a choice not yet available in the app.';

  @override
  String levelUpScreenContinueClassSubtitle(int currentLevel, int nextLevel) {
    return 'You progress along your current path (level $currentLevel → $nextLevel).';
  }

  @override
  String levelUpScreenMulticlassOptionTitle(String className) {
    return 'Multiclass into $className';
  }

  @override
  String levelUpScreenMulticlassOptionSubtitle(String abilities) {
    return 'You start at level 1 in this class. Requirement met: $abilities.';
  }

  @override
  String levelUpScreenMulticlassInfoBanner(String className) {
    return 'New class: $className (level 1)';
  }

  @override
  String get levelUpScreenUpcomingStepsTitle => 'Coming up in the next steps';

  @override
  String levelUpScreenUpcomingChoiceStep(String choiceLabel) {
    return 'A $choiceLabel choice awaits you';
  }

  @override
  String get levelUpScreenUpcomingSpellsStep => 'Your spell slots will change';

  @override
  String get levelUpScreenUpcomingInvocationsStep =>
      'New invocations await you';

  @override
  String get levelUpScreenUpcomingElementalDisciplinesStep =>
      'New elemental disciplines await you';

  @override
  String get levelUpScreenUpcomingManeuversStep => 'New maneuvers await you';

  @override
  String get levelUpScreenUpcomingArcaneShotsStep =>
      'New arcane shots await you';

  @override
  String get levelUpScreenUpcomingRunesStep => 'New runes await you';

  @override
  String get levelUpScreenUpcomingInfusionsStep => 'Your infusions will evolve';

  @override
  String get levelUpScreenContinueButton => 'Continue';

  @override
  String get levelUpScreenBackButton => 'Back';

  @override
  String get levelUpScreenNewFeatureTitle => 'New feature';

  @override
  String get levelUpScreenNewProficiencyTitle => 'New proficiency';

  @override
  String levelUpScreenHpStepLabel(int totalSteps) {
    return 'Step 1 of $totalSteps · Hit points';
  }

  @override
  String get levelUpScreenMaxHpTitle => 'Maximum hit points';

  @override
  String levelUpScreenMaxHpDelta(int oldHp, int newHp, int gain) {
    return '$oldHp → $newHp (+$gain)';
  }

  @override
  String levelUpScreenHitDieMulticlassLabel(String className, int hitDie) {
    return 'Hit die of $className (level 1): d$hitDie';
  }

  @override
  String levelUpScreenHitDieClassLabel(int hitDie) {
    return 'Hit die of the class: d$hitDie';
  }

  @override
  String levelUpScreenRollHitDieOption(int hitDie) {
    return 'Roll the die (d$hitDie)';
  }

  @override
  String levelUpScreenAverageHitDieOption(int average) {
    return 'Average value ($average)';
  }

  @override
  String levelUpScreenConstitutionModifierLabel(String modifier) {
    return '$modifier Constitution modifier';
  }

  @override
  String get levelUpScreenRerollDieLink => 'Reroll the die';

  @override
  String get levelUpScreenAverageDieFormulaHint =>
      '(half the die rounded up, +1)';

  @override
  String get levelUpScreenLevelHistoryLink => 'View level history';

  @override
  String levelUpScreenAbilitiesStepLabel(int totalSteps) {
    return 'Step 2 of $totalSteps · Class features';
  }

  @override
  String levelUpScreenAbilitiesStepLabelWithProficiencies(int totalSteps) {
    return 'Step 2 of $totalSteps · Features & proficiencies';
  }

  @override
  String get levelUpScreenAutomaticFeaturesLabel => 'You automatically gain:';

  @override
  String get levelUpScreenMulticlassProficienciesLabel =>
      'Multiclass proficiencies:';

  @override
  String levelUpScreenChoiceStepLabel(int totalSteps, String choiceLabel) {
    return 'Step 3 of $totalSteps · $choiceLabel';
  }

  @override
  String get levelUpScreenChoiceKindAbilityScoreImprovement =>
      'Improvement or feat';

  @override
  String get levelUpScreenChoiceKindSubclass => 'Subclass';

  @override
  String get levelUpScreenChoiceKindFightingStyle => 'Fighting style';

  @override
  String get levelUpScreenChoiceKindFavoredEnemy => 'Favored enemy';

  @override
  String get levelUpScreenChoiceKindPact => 'Pact boon';

  @override
  String get levelUpScreenChooseSubclassInstruction => 'Choose a subclass.';

  @override
  String get levelUpScreenChooseFightingStyleInstruction =>
      'Choose a fighting style.';

  @override
  String get levelUpScreenChooseFavoredEnemyInstruction =>
      'Choose a favored enemy.';

  @override
  String get levelUpScreenChoosePactInstruction => 'Choose your Pact Boon.';

  @override
  String get levelUpScreenChooseProgressionInstruction =>
      'Choose how to progress.';

  @override
  String get levelUpScreenAllocateAbilityOption => 'Allocate +2';

  @override
  String get levelUpScreenChooseFeatOption => 'Choose a feat';

  @override
  String get levelUpScreenChooseFeatInstruction => 'Choose a feat.';

  @override
  String levelUpScreenFeatAbilityIncreaseLabel(String featName) {
    return 'Ability increased by $featName (+1):';
  }

  @override
  String levelUpScreenAllocateBudgetInstruction(int budget) {
    return 'Allocate $budget points among your abilities.';
  }

  @override
  String levelUpScreenPointsRemainingLabel(int remaining, int budget) {
    return 'Points remaining: $remaining/$budget';
  }

  @override
  String get levelUpScreenAllPointsAllocatedLabel =>
      'All points have been allocated.';

  @override
  String levelUpScreenAbilityScoreDelta(int oldScore, int newScore, int alloc) {
    return '$oldScore → $newScore (+$alloc)';
  }

  @override
  String levelUpScreenSpellSlotsStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Spell slots';
  }

  @override
  String get levelUpScreenSpellSlotsRecalculatedLabel =>
      'Your spell slots are recalculated:';

  @override
  String get levelUpScreenNoSpellSlotsAtThisLevel =>
      'No spell slots at this level.';

  @override
  String levelUpScreenSpellsStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Spells';
  }

  @override
  String get levelUpScreenCantripTab => 'Cantrips';

  @override
  String get levelUpScreenSpellsTab => 'Spells';

  @override
  String get levelUpScreenPactTab => 'Grimoire';

  @override
  String get levelUpScreenKnownCantripsTitle => 'KNOWN CANTRIPS';

  @override
  String get levelUpScreenShadowBookTitle => 'BOOK OF SHADOWS';

  @override
  String get levelUpScreenKnownSpellsTitle => 'NEW KNOWN SPELLS';

  @override
  String levelUpScreenQuotaBadge(int selected, int quota) {
    return '$selected / $quota';
  }

  @override
  String levelUpScreenSpellMetaLineWithLevel(String metaLine, int level) {
    return '$metaLine (level $level)';
  }

  @override
  String levelUpScreenPatronSpellSubtitle(String baseSubtitle) {
    return '$baseSubtitle · Patron';
  }

  @override
  String levelUpScreenInvocationsStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Invocations';
  }

  @override
  String get levelUpScreenKnownInvocationsTitle => 'KNOWN INVOCATIONS';

  @override
  String get levelUpScreenNoMoreInvocationsMessage =>
      'You already know all the available eldritch invocations.';

  @override
  String levelUpScreenElementalDisciplinesStepLabel(
    int stepNumber,
    int totalSteps,
  ) {
    return 'Step $stepNumber of $totalSteps · Elemental disciplines';
  }

  @override
  String get levelUpScreenKnownElementalDisciplinesTitle =>
      'KNOWN ELEMENTAL DISCIPLINES';

  @override
  String get levelUpScreenNoMoreElementalDisciplinesMessage =>
      'You already know all the elemental disciplines available at this level.';

  @override
  String levelUpScreenManeuversStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Maneuvers';
  }

  @override
  String get levelUpScreenKnownManeuversTitle => 'KNOWN MANEUVERS';

  @override
  String get levelUpScreenNoMoreManeuversMessage =>
      'You already know all the available maneuvers.';

  @override
  String levelUpScreenArcaneShotsStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Arcane shots';
  }

  @override
  String get levelUpScreenKnownArcaneShotsTitle => 'KNOWN ARCANE SHOTS';

  @override
  String get levelUpScreenNoMoreArcaneShotsMessage =>
      'You already know all the available arcane shots.';

  @override
  String levelUpScreenRunesStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Runes';
  }

  @override
  String get levelUpScreenKnownRunesTitle => 'KNOWN RUNES';

  @override
  String get levelUpScreenNoMoreRunesMessage =>
      'You already know all the available runes.';

  @override
  String levelUpScreenInfusionsStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Infusions';
  }

  @override
  String get levelUpScreenNewInfusionsTitle => 'NEW INFUSIONS';

  @override
  String get levelUpScreenNoMoreInfusionsMessage =>
      'You already know all the available infusions.';

  @override
  String get levelUpScreenReplaceInfusionOptionalTitle =>
      'REPLACE AN INFUSION (OPTIONAL)';

  @override
  String get levelUpScreenReplacedByLabel => 'REPLACED BY';

  @override
  String levelUpScreenMetamagicStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Metamagic';
  }

  @override
  String get levelUpScreenNewMetamagicOptionsTitle => 'NEW METAMAGIC OPTIONS';

  @override
  String get levelUpScreenNoMoreMetamagicMessage =>
      'You already know all the available Metamagic options.';

  @override
  String get levelUpScreenReplaceMetamagicOptionalTitle =>
      'REPLACE AN OPTION (OPTIONAL)';

  @override
  String levelUpScreenExpertiseStepLabel(int stepNumber, int totalSteps) {
    return 'Step $stepNumber of $totalSteps · Expertise';
  }

  @override
  String get levelUpScreenExpertiseSkillsTitle => 'EXPERTISE SKILLS';

  @override
  String get levelUpScreenThievesToolsLabel => 'Thieves\' tools';

  @override
  String get levelUpScreenThievesToolsSubstitutionHint =>
      'Substitutes one of your Expertise slots for proficiency with thieves\' tools.';

  @override
  String get levelUpScreenNoExpertiseCandidatesMessage =>
      'No already-proficient skill to upgrade to Expertise.';

  @override
  String levelUpScreenDraconicAncestryStepLabel(
    int stepNumber,
    int totalSteps,
  ) {
    return 'Step $stepNumber of $totalSteps · Draconic ancestry';
  }

  @override
  String get levelUpScreenDamageTypeTitle => 'DAMAGE TYPE';

  @override
  String get levelUpScreenNewSpellSlotsTitle => 'New spell slots';

  @override
  String get levelUpScreenReinforcedSpellSlotsTitle => 'Reinforced spell slots';

  @override
  String levelUpScreenSpellSlotUnlockedSubtitle(int spellLevel) {
    return 'Level $spellLevel unlocked';
  }

  @override
  String levelUpScreenSpellSlotReinforcedSubtitle(
    int spellLevel,
    int oldTotal,
    int newTotal,
    int delta,
  ) {
    return 'Level $spellLevel: $oldTotal → $newTotal (+$delta)';
  }

  @override
  String get levelUpScreenPactMagicUnlockedTitle => 'Pact magic unlocked';

  @override
  String levelUpScreenPactMagicUnlockedSubtitle(int slotLevel, int charges) {
    return 'Level $slotLevel · $charges charge(s)';
  }

  @override
  String get levelUpScreenPactChargesReinforcedTitle =>
      'Pact charges reinforced';

  @override
  String levelUpScreenPactChargesReinforcedSubtitle(
    int oldCharges,
    int newCharges,
    int slotLevel,
  ) {
    return '$oldCharges → $newCharges charges (level $slotLevel)';
  }

  @override
  String get levelUpScreenPactChargesImprovedTitle => 'Pact charges improved';

  @override
  String levelUpScreenPactChargesImprovedSubtitle(
    int oldSlotLevel,
    int newSlotLevel,
    int newCharges,
  ) {
    return 'Level $oldSlotLevel → $newSlotLevel ($newCharges charges)';
  }

  @override
  String levelUpScreenPactChargesBothSubtitle(
    int oldCharges,
    int newCharges,
    int oldSlotLevel,
    int newSlotLevel,
  ) {
    return '$oldCharges → $newCharges charges, level $oldSlotLevel → $newSlotLevel';
  }

  @override
  String get levelUpScreenFeatSummaryTitle => 'Feat';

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
      'Ability score improvement';

  @override
  String get levelUpScreenNewCantripsTitle => 'New cantrips';

  @override
  String get levelUpScreenNewSpellsLearnedTitle => 'New spells learned';

  @override
  String get levelUpScreenShadowBookGainTitle => 'Book of Shadows';

  @override
  String get levelUpScreenFamiliarAddedTitle => 'Find Familiar added';

  @override
  String get levelUpScreenChainPactSubtitle => 'Pact of the Chain';

  @override
  String get levelUpScreenRacialInnateSpellTitle => 'Racial innate spell';

  @override
  String levelUpScreenNewInvocationsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New eldritch invocations',
      one: 'New eldritch invocation',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewElementalDisciplinesSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New elemental disciplines',
      one: 'New elemental discipline',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewManeuversSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New maneuvers',
      one: 'New maneuver',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewArcaneShotsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New arcane shots',
      one: 'New arcane shot',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewRunesSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New runes',
      one: 'New rune',
    );
    return '$_temp0';
  }

  @override
  String levelUpScreenNewInfusionsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New infusions',
      one: 'New infusion',
    );
    return '$_temp0';
  }

  @override
  String get levelUpScreenInfusionSwapTitle => 'Infusion replaced';

  @override
  String levelUpScreenSwapSubtitle(String removedName, String addedName) {
    return '$removedName → $addedName';
  }

  @override
  String levelUpScreenNewMetamagicOptionsSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'New Metamagic options',
      one: 'New Metamagic option',
    );
    return '$_temp0';
  }

  @override
  String get levelUpScreenMetamagicSwapTitle => 'Metamagic replaced';

  @override
  String levelUpScreenExpertiseSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expertise',
      one: 'Expertise',
    );
    return '$_temp0';
  }

  @override
  String get levelUpScreenDraconicAncestryTitle => 'Draconic ancestry';

  @override
  String get levelUpScreenNoNewFeaturesMessage =>
      'No new class feature at this level.';

  @override
  String get levelUpScreenNoOptionAvailableMessage =>
      'No option available for this choice.';

  @override
  String levelUpScreenBlockedLevelTitle(int level) {
    return 'Level $level: choice required';
  }

  @override
  String get levelUpScreenBackToSheetButton => 'Back to the sheet';

  @override
  String get levelUpScreenRetryButton => 'Retry';

  @override
  String get characterClassChoicesCardTitle => 'CLASS CHOICES';

  @override
  String get characterClassChoicesCardSubclassLabel => 'Subclass';

  @override
  String characterClassChoicesCardSubclassLabelWithClass(String className) {
    return 'Subclass ($className)';
  }

  @override
  String get characterClassFeaturesCardTitle => 'CLASS FEATURES';

  @override
  String get characterClassFeaturesCardPassiveLabel => 'Passive';

  @override
  String characterClassFeaturesCardLevelBadge(int level) {
    return 'Lvl. $level';
  }

  @override
  String characterClassFeaturesCardSpellBadgeSingular(String name) {
    return 'Spell: $name';
  }

  @override
  String get characterClassFeaturesCardExhaustedBadge => 'Exhausted';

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
    return 'Magical Tinkering: $activeCount active item(s) out of $cap';
  }

  @override
  String get characterClassFeaturesCardMagicalTinkeringUseLabel => 'Use';

  @override
  String get characterClassFeaturesCardInfusionManagementManageLabel =>
      'Manage';

  @override
  String get characterFeatsCardTitle => 'FEATS';

  @override
  String get characterFeatsCardExhaustedBadge => 'Exhausted';

  @override
  String get characterRacialTraitsCardTitle => 'RACIAL TRAITS';

  @override
  String get characterRacialTraitsCardPassiveLabel => 'Passive';

  @override
  String get characterRacialTraitsCardExhaustedBadge => 'Exhausted';

  @override
  String characterRacialTraitsCardSpellBadgeSingular(String name) {
    return 'Spell: $name';
  }

  @override
  String characterRacialTraitsCardSpellBadgePlural(String names) {
    return 'Spells: $names';
  }

  @override
  String get characterRaceChoicesCardTitle => 'RACE CHOICES';

  @override
  String get characterRaceChoicesCardSkillLabel => 'Skill';

  @override
  String get characterRaceChoicesCardToolLabel => 'Tool';

  @override
  String get characterProficienciesCardTitle => 'PROFICIENCIES';

  @override
  String get characterProficienciesCardArmorLabel => 'Armor';

  @override
  String get characterProficienciesCardWeaponsLabel => 'Weapons';

  @override
  String get characterProficienciesCardToolsLabel => 'Tools';

  @override
  String get characterLanguagesCardTitle => 'KNOWN LANGUAGES';

  @override
  String get characterLanguagesCardSpokenLabel => 'Spoken';

  @override
  String get characterInvocationsCardTitle => 'KNOWN INVOCATIONS';

  @override
  String get characterPactWeaponCardTitle => 'PACT WEAPON';

  @override
  String get characterPactWeaponCardCursedBladeText =>
      'Hexblade: you can use your Charisma instead of Strength or Dexterity for the attack and damage rolls.';

  @override
  String get characterPactWeaponCardReminderText =>
      'Summoned as an action. Disappears if it is more than 5 feet away from you for 1 minute, or if you summon it again.';

  @override
  String get characterPactWeaponCardMagicWeaponChip => 'Magic weapon';

  @override
  String get characterPactWeaponCardProficientChip => 'Proficient';

  @override
  String get characterPactWeaponCardEmptyTitle => 'No form chosen';

  @override
  String get characterPactWeaponCardEmptyDescription =>
      'Choose the form your weapon takes when you summon it.';

  @override
  String get characterPactWeaponCardChooseFormButton => 'Choose a form';

  @override
  String get characterPactWeaponCardChangeFormButton => 'Change form';

  @override
  String characterPactWeaponCardSemanticLabel(String name) {
    return 'Pact weapon: $name';
  }

  @override
  String characterPactWeaponCardSemanticLabelWithDamage(
    String name,
    String damage,
  ) {
    return 'Pact weapon: $name, $damage';
  }

  @override
  String get classFeatureActionSheetInfoLabel => 'Info';

  @override
  String get classFeatureActionSheetUseLabel => 'Use';

  @override
  String get classFeatureActionSheetExhaustedLabel => 'Exhausted';

  @override
  String classFeatureInfoPanelObtainedAtLevel(int level) {
    return 'Obtained at level $level.';
  }

  @override
  String get classFeatureInfoPanelUsesLabel => 'Uses';

  @override
  String get classFeatureInfoPanelPassiveLabel => 'Passive';

  @override
  String get classFeatureUnlimitedLabel => 'Unlimited';

  @override
  String get classFeatureInfoPanelDescriptionLabel => 'DESCRIPTION';

  @override
  String get classFeatureInfoPanelDescriptionUnavailable =>
      'Description unavailable.';

  @override
  String get classFeatureInfoPanelUseButton => 'Use';

  @override
  String get classFeatureInfoPanelActivationLabel => 'Activation';

  @override
  String get classFeatureInfoPanelReactionTriggerLabel => 'Trigger';

  @override
  String get classFeatureInfoPanelRangeLabel => 'Range';

  @override
  String get featureActivationActionLabel => 'Action';

  @override
  String get featureActivationActionBonusLabel => 'Bonus action';

  @override
  String get featureActivationReactionLabel => 'Reaction';

  @override
  String get featureActivationPassiveLabel => 'Passive';

  @override
  String featInfoPanelPrerequisiteLabel(String prerequisite) {
    return 'Prerequisite: $prerequisite';
  }

  @override
  String get featInfoPanelActivationLabel => 'Activation';

  @override
  String get featInfoPanelReactionTriggerLabel => 'Trigger';

  @override
  String get featInfoPanelRangeLabel => 'Range';

  @override
  String get featInfoPanelDescriptionLabel => 'DESCRIPTION';

  @override
  String get featInfoPanelUsesLabel => 'Uses';

  @override
  String get featInfoPanelUseButton => 'Use';

  @override
  String get racialTraitInfoPanelDescriptionLabel => 'DESCRIPTION';

  @override
  String get racialTraitInfoPanelDescriptionUnavailable =>
      'Description unavailable.';

  @override
  String get racialTraitInfoPanelUsesLabel => 'Uses';

  @override
  String get racialTraitInfoPanelUseButton => 'Use';

  @override
  String get proficiencyDetailPanelLoadErrorMessage =>
      'Unable to load the catalog. Please try again.';

  @override
  String get proficiencyDetailPanelNoNonMetallicShieldMessage =>
      'No non-metal shield available in the current catalog.';

  @override
  String get proficiencyDetailPanelNoMatchingItemMessage =>
      'No matching item available in the current catalog.';

  @override
  String get proficiencyDetailPanelPropertiesLabel => 'Properties: ';

  @override
  String get proficiencyDetailPanelAcLabel => 'AC';

  @override
  String get proficiencyDetailPanelAcBaseLabel => 'Base AC';

  @override
  String get proficiencyDetailPanelDexBonusLabel => 'Dex bonus';

  @override
  String get proficiencyDetailPanelStrengthRequirementLabel =>
      'Strength requirement';

  @override
  String get proficiencyDetailPanelStealthDisadvantageLabel =>
      'Stealth disadvantage';

  @override
  String get proficiencyDetailPanelYesLabel => 'Yes';

  @override
  String get pactWeaponPickerSheetTitle => 'Weapon form';

  @override
  String get pactWeaponPickerSheetSearchHint => 'Search for a weapon...';

  @override
  String get pactWeaponPickerSheetLoadErrorMessage =>
      'Unable to load the weapons. Please try again.';

  @override
  String get pactWeaponPickerSheetEmptyMessage => 'No weapon available.';

  @override
  String get pactWeaponPickerSheetNoResultsMessage => 'No weapon found.';

  @override
  String get weaponSlotPickerSheetTitle => 'Choose a set';

  @override
  String get weaponSlotPickerSheetEmptyLabel => 'Empty';

  @override
  String get magicalTinkeringItemPickerSheetTitle => 'Choose an item';

  @override
  String get infusionManagementSheetTitle => 'Manage my infusions';

  @override
  String infusionManagementSheetCapLabel(int activeCount, int cap) {
    return '$activeCount/$cap infused items';
  }

  @override
  String infusionManagementSheetCapSemanticLabel(int activeCount, int cap) {
    return '$activeCount infused items out of $cap';
  }

  @override
  String get infusionManagementSheetRawReminder =>
      'RAW reminder: an infusion can only be placed or moved at the end of a long rest.';

  @override
  String get infusionManagementSheetUnassignedLabel => 'Unassigned';

  @override
  String get infusionItemPickerSheetTitle => 'Choose an item';

  @override
  String get infusionItemPickerSheetEmptyMessage =>
      'No nonmagical item in the inventory.';

  @override
  String get magicalTinkeringItemPickerSheetEmptyMessage =>
      'No nonmagical item in the inventory.';

  @override
  String characterDetailMagicalTinkeringUseSuccessMessage(String itemName) {
    return '$itemName imbued.';
  }

  @override
  String get characterDetailMagicalTinkeringUseErrorMessage =>
      'Unable to imbue this item. Please try again.';

  @override
  String get characterInventoryTabBodyAddItemButtonLabel => 'Item';

  @override
  String get characterInventoryTabBodyRewardButtonLabel => 'REWARD';

  @override
  String get characterInventoryTabBodyNoFilterMatchMessage =>
      'No item in this category.';

  @override
  String get characterInventoryTabBodyShowAllButton => 'Show all';

  @override
  String get characterInventoryTabBodyEquippedSectionTitle => 'EQUIPPED';

  @override
  String get characterInventoryTabBodyBagSectionTitle => 'IN THE BAG';

  @override
  String get characterInventoryTabBodyEmptyTitle => 'Empty inventory';

  @override
  String get characterInventoryTabBodyEmptyMessage =>
      'No item in this inventory yet.';

  @override
  String characterInventoryTabBodySectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String characterInventoryCurrencyTileLabel(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'pp': 'PLATINUM PIECES',
      'gp': 'GOLD PIECES',
      'ep': 'ELECTRUM PIECES',
      'sp': 'SILVER PIECES',
      'other': 'COPPER PIECES',
    });
    return '$_temp0';
  }

  @override
  String get characterInventoryHeaderAddTooltip => 'Add an item or a reward';

  @override
  String get characterInventorySearchHint => 'Search for an item';

  @override
  String get characterInventorySearchClear => 'Clear search';

  @override
  String get characterInventorySearchClose => 'Close search';

  @override
  String characterInventorySearchNoMatch(String query) {
    return 'No item for “$query”.';
  }

  @override
  String characterInventoryRowCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'arme': 'Weapon',
      'armure': 'Armor',
      'armure_legere': 'Light armor',
      'armure_intermediaire': 'Medium armor',
      'armure_lourde': 'Heavy armor',
      'consommable': 'Consumable',
      'tresor': 'Treasure',
      'outil': 'Tool',
      'equipement_general': 'Misc',
      'objet_magique': 'Magic item',
      'monture_vehicule': 'Mount/Vehicle',
      'personnalise': 'Custom item',
      'other': 'Equipment',
    });
    return '$_temp0';
  }

  @override
  String characterInventoryRowQuantity(int quantity) {
    return '×$quantity';
  }

  @override
  String characterInventoryRowArmorClass(int armorClass) {
    return 'AC $armorClass';
  }

  @override
  String characterInventoryRowShieldBonus(int bonus) {
    return '+$bonus AC';
  }

  @override
  String get characterInventoryRowToAttune => 'to attune';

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
  String get characterInventoryCapacityGaugeTitle => 'LOAD';

  @override
  String characterInventoryCapacityGaugeValueLabel(
    String weight,
    String capacity,
  ) {
    return '$weight / $capacity kg';
  }

  @override
  String get characterInventoryCapacityGaugeOverloadedWarning =>
      'Overloaded — weight exceeds carrying capacity.';

  @override
  String characterInventoryCapacityGaugeSemanticsLabel(
    String weight,
    String capacity,
  ) {
    return 'Load: $weight kilograms out of $capacity kilograms';
  }

  @override
  String characterInventoryCapacityGaugeSemanticsLabelOverloaded(
    String weight,
    String capacity,
  ) {
    return 'Load: $weight kilograms out of $capacity kilograms, overloaded';
  }

  @override
  String get characterEquippedWeaponsCardTitle => 'EQUIPPED WEAPONS';

  @override
  String get characterEquippedWeaponsCardViewBagLink => 'View bag ›';

  @override
  String get characterEquippedWeaponsCardEquipmentLink => 'Equipment ›';

  @override
  String get characterEquippedWeaponsCardPrimarySetTitle => 'PRIMARY SET';

  @override
  String get characterEquippedWeaponsCardSecondarySetTitle => 'SECONDARY SET';

  @override
  String get characterEquippedWeaponsCardEmptySetMessage =>
      'No weapon in this set.';

  @override
  String get characterEquippedWeaponsCardEmptyTitle => 'No weapon equipped';

  @override
  String get characterEquippedWeaponsCardEmptyDescription =>
      'Equip a weapon from the Bag tab for it to appear here.';

  @override
  String characterEquippedWeaponsCardSemanticsLabel(String name) {
    return 'Equipped weapon: $name';
  }

  @override
  String characterEquippedWeaponsCardSemanticsRangeSuffix(String range) {
    return ', Range: $range';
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
  String get characterEquippedWeaponsCardMeleeSubtitle => 'Melee';

  @override
  String get characterEquippedWeaponsCardRangedSubtitle => 'Ranged';

  @override
  String characterEquippedWeaponsCardRangedSubtitleValue(String rangeNormal) {
    return 'Ranged $rangeNormal m';
  }

  @override
  String characterEquippedWeaponsCardRangedSubtitleValueWithMax(
    String rangeNormal,
    String rangeMax,
  ) {
    return 'Ranged $rangeNormal / $rangeMax m';
  }

  @override
  String get characterEquippedWeaponsCardUnknownWeaponSubtitle => 'Weapon';

  @override
  String characterEquippedWeaponsCardShieldArmorClassBadge(String bonus) {
    return '$bonus AC';
  }

  @override
  String get characterItemInfusionBadge => 'Infusion';

  @override
  String get characterEquippedWeaponsCardActiveSlotBadge => 'IN HAND';

  @override
  String get characterEquippedWeaponsCardTakeInHandLink => 'Take in hand';

  @override
  String get characterReadySpellsCardTitle => 'READY SPELLS';

  @override
  String get characterReadySpellsCardManageLink => 'Manage ›';

  @override
  String get characterReadySpellsCardEmptyMessage =>
      'No spell is ready to cast right now.';

  @override
  String characterReadySpellsCardAttackBadge(String attackBonus) {
    return 'Attack $attackBonus';
  }

  @override
  String characterReadySpellsCardSaveDcBadge(int saveDc) {
    return 'DC $saveDc';
  }

  @override
  String get characterReadySpellsCardCantripMarker => '0';

  @override
  String characterReadySpellsCardLevelSemanticsLabel(int level) {
    String _temp0 = intl.Intl.pluralLogic(
      level,
      locale: localeName,
      other: 'level $level',
      zero: 'cantrip',
    );
    return '$_temp0';
  }

  @override
  String characterReadySpellsCardCastSemanticsLabel(String name) {
    return 'Cast $name';
  }

  @override
  String characterReadySpellsCardChooseCastSemanticsLabel(String name) {
    return 'Choose how to cast $name';
  }

  @override
  String get characterReadySpellsCardFiendishLegacyTitle => 'Fiendish Legacy';

  @override
  String get addItemFlowCatalogEntryLabel => 'From the catalog';

  @override
  String get addItemFlowCustomEntryLabel => 'Custom item';

  @override
  String get addItemFlowRewardEntryLabel => 'Reward';

  @override
  String get addItemFlowCatalogTitleSingle => 'Add an item';

  @override
  String get addItemFlowCatalogTitleMulti => 'Add items';

  @override
  String get addItemFlowSearchHint => 'Search for an item...';

  @override
  String get addItemFlowCatalogLoadErrorMessage =>
      'Unable to load the item catalog. Please try again.';

  @override
  String get addItemFlowCatalogOfflineMessage =>
      'The item catalog is not available yet: it has never been loaded on this device and there is no connection. You can add a custom item right now, or try again once you are back online.';

  @override
  String get addItemFlowCatalogOfflineCustomButton => 'Add a custom item';

  @override
  String get addItemFlowCatalogOfflineRetryButton => 'Try again';

  @override
  String get addItemFlowAddButtonLabel => 'Add';

  @override
  String addItemFlowAddButtonLabelWithCount(int count) {
    return 'Add ($count)';
  }

  @override
  String get addItemFlowNoResultsMessage => 'No item found.';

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
    return 'Add $itemName';
  }

  @override
  String get addItemFlowQuantitySheetAddButton => 'Add';

  @override
  String get addItemFlowCustomSheetTitle => 'Custom item';

  @override
  String get addItemFlowCustomNameSectionLabel => 'Item name';

  @override
  String get addItemFlowCustomNameHint => 'E.g. Family amulet';

  @override
  String get addItemFlowCustomDescriptionSectionLabel => 'Description';

  @override
  String get addItemFlowCustomDescriptionHint =>
      'E.g. A medallion engraved with your family\'s arms.';

  @override
  String get addItemFlowCustomTypeSectionLabel => 'Item type';

  @override
  String get addItemFlowCustomTypeSimpleOption => 'Simple item';

  @override
  String get addItemFlowCustomTypeWeaponOption => 'Weapon';

  @override
  String get addItemFlowCustomDiceSectionLabel => 'Damage die';

  @override
  String get addItemFlowCustomDiceNotationSeparator => 'd';

  @override
  String get addItemFlowCustomDamageTypeSectionLabel => 'Damage type';

  @override
  String get addItemFlowCustomDamageTypeHint => 'Select';

  @override
  String get addItemFlowDamageTypeSlashingLabel => 'Slashing';

  @override
  String get addItemFlowDamageTypePiercingLabel => 'Piercing';

  @override
  String get addItemFlowDamageTypeBludgeoningLabel => 'Bludgeoning';

  @override
  String get addItemFlowCustomPropertiesSectionLabel => 'Properties';

  @override
  String get addItemFlowCustomPropertiesHint => 'E.g. light, finesse';

  @override
  String get addItemFlowCustomPropertiesCaption =>
      'Separate multiple properties with a comma.';

  @override
  String get addItemFlowCustomQuantitySectionLabel => 'Quantity';

  @override
  String get addItemFlowCustomCancelButton => 'Cancel';

  @override
  String get addItemFlowCustomAddButton => 'Add';

  @override
  String get itemActionSheetInfoLabel => 'Info';

  @override
  String get itemActionSheetUseLabel => 'Use';

  @override
  String get itemActionSheetEquipLabel => 'Equip';

  @override
  String get itemActionSheetChangeSetLabel => 'Change set';

  @override
  String get itemActionSheetUnequipLabel => 'Unequip';

  @override
  String itemActionSheetAttunementCapReachedLabel(int cap) {
    return 'Limit ($cap) reached';
  }

  @override
  String get itemActionSheetRemoveLabel => 'Remove';

  @override
  String itemActionSheetSubtitle(String category, int quantity) {
    return '$category · x$quantity';
  }

  @override
  String itemActionSheetRemoveConfirmationTitle(String itemName) {
    return 'Remove $itemName?';
  }

  @override
  String get itemActionSheetRemoveConfirmationBody =>
      'This action is permanent.';

  @override
  String get itemActionSheetRemoveConfirmationCancelButton => 'Cancel';

  @override
  String get itemActionSheetRemoveConfirmationConfirmButton => 'Remove';

  @override
  String get itemInfoPanelWeightLabel => 'Unit weight';

  @override
  String itemInfoPanelWeightValue(String weight) {
    return '$weight kg';
  }

  @override
  String get itemPriceLabel => 'Price';

  @override
  String itemPriceValue(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String get itemPriceNotEstimatedValue => 'Not estimated';

  @override
  String get itemPriceOverriddenBadge => 'Modified';

  @override
  String get itemPriceSetLink => 'Set a price';

  @override
  String itemPriceOverrideSheetTitle(String itemName) {
    return 'Price of $itemName';
  }

  @override
  String itemPriceOverrideOfficialCaption(String officialPrice) {
    return 'Official price: $officialPrice';
  }

  @override
  String get itemPriceOverrideRemoveLink => 'Remove override';

  @override
  String get itemPriceOverrideRemovedSnack => 'Price reset.';

  @override
  String get itemPriceOverrideSaveButton => 'Save';

  @override
  String get customItemPriceSectionLabel => 'Price';

  @override
  String get customItemPriceCurrencySectionLabel => 'Currency';

  @override
  String get itemInfoPanelInfusionLabel => 'Infusion';

  @override
  String get itemInfoPanelSetLabel => 'Set';

  @override
  String get itemInfoPanelAttackLabel => 'Attack';

  @override
  String get itemInfoPanelDamageLabel => 'Damage';

  @override
  String get itemInfoPanelPropertiesLabel => 'Properties';

  @override
  String get itemInfoPanelRangeLabel => 'Range';

  @override
  String itemInfoPanelRangeValue(String rangeNormal) {
    return '$rangeNormal m';
  }

  @override
  String itemInfoPanelRangeValueWithMax(String rangeNormal, String rangeMax) {
    return '$rangeNormal m (max $rangeMax m)';
  }

  @override
  String get itemInfoPanelArmorClassLabel => 'Base AC';

  @override
  String get itemInfoPanelDexBonusLabel => 'Dex bonus';

  @override
  String get itemInfoPanelStrengthRequirementLabel => 'Strength requirement';

  @override
  String get itemInfoPanelStealthDisadvantageLabel => 'Stealth disadvantage';

  @override
  String get itemInfoPanelYesLabel => 'Yes';

  @override
  String get itemInfoPanelNoLabel => 'No';

  @override
  String get itemInfoPanelRarityLabel => 'Rarity';

  @override
  String get itemInfoPanelDescriptionSectionLabel => 'DESCRIPTION';

  @override
  String get itemInfoPanelDescriptionUnavailable => 'No description available.';

  @override
  String get itemInfoPanelUseButton => 'Use';

  @override
  String get itemInfoPanelEquipButton => 'Equip';

  @override
  String get itemInfoPanelUnequipButton => 'Unequip';

  @override
  String currencyAdjustmentSheetTitle(String currencyLabel) {
    return 'Adjust $currencyLabel';
  }

  @override
  String get currencyAdjustmentSheetAddOption => 'Add';

  @override
  String get currencyAdjustmentSheetRemoveOption => 'Remove';

  @override
  String get currencyAdjustmentSheetCancelButton => 'Cancel';

  @override
  String get currencyAdjustmentSheetApplyButton => 'Apply';

  @override
  String get currencyAdjustmentSheetConvertButton => 'Exchange';

  @override
  String get numericAmountDecreaseLabel => 'Decrease';

  @override
  String get numericAmountIncreaseLabel => 'Increase';

  @override
  String get hpAdjustmentSheetAmountFieldLabel => 'HP amount';

  @override
  String get currencyAdjustmentSheetAmountFieldLabel => 'Amount';

  @override
  String numericAmountMaxHint(int max) {
    return 'Max $max';
  }

  @override
  String currencyAdjustmentSheetBalanceHint(int balance) {
    return 'Balance: $balance';
  }

  @override
  String get currencyConversionSheetTitle => 'Exchange coins';

  @override
  String get currencyConversionSheetFromLabel => 'Coin to exchange';

  @override
  String get currencyConversionSheetToLabel => 'For';

  @override
  String get currencyConversionSheetAmountLabel => 'Amount to exchange';

  @override
  String currencyConversionSheetPreview(
    int spent,
    String fromUnit,
    int obtained,
    String toUnit,
  ) {
    return '$spent $fromUnit for $obtained $toUnit';
  }

  @override
  String currencyConversionSheetRemainder(int unconverted, String fromUnit) {
    return '$unconverted unconverted $fromUnit stay in your purse.';
  }

  @override
  String get currencyConversionSheetTooSmall =>
      'This amount is not enough to get a whole coin.';

  @override
  String get currencyConversionSheetNothingToConvert => 'No coins to exchange.';

  @override
  String get currencyConversionSheetCancelButton => 'Cancel';

  @override
  String get currencyConversionSheetApplyButton => 'Exchange';

  @override
  String characterSpellsSectionPactSlotsSemanticLabel(
    int remaining,
    int total,
    int level,
  ) {
    return 'Pact slots: $remaining remaining out of $total (level $level)';
  }

  @override
  String characterSpellsSectionSlotsSemanticLabel(int remaining, int total) {
    return 'Spell slots: $remaining remaining out of $total';
  }

  @override
  String characterSpellsSectionSlotLevelSemanticLabel(
    int level,
    int remaining,
    int total,
  ) {
    return 'Level $level: $remaining of $total slots available';
  }

  @override
  String get characterSpellsSectionInnateBadgeLabel => 'Innate';

  @override
  String get characterSpellsSectionInnateExhaustedLabel => 'Spent';

  @override
  String characterSpellsSectionInnateAvailableSemanticLabel(
    int remaining,
    int max,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining uses remaining',
      one: '1 use remaining',
    );
    return 'Innate spell, no slot required, $_temp0 out of $max, long rest';
  }

  @override
  String get characterSpellsSectionInnateExhaustedSemanticLabel =>
      'Innate spell, spent, available after a long rest';

  @override
  String get characterSpellsTabBodySearchHint => 'Search for a spell';

  @override
  String get characterSpellsTabBodySearchClearTooltip => 'Clear';

  @override
  String get characterSpellsTabBodySearchCloseTooltip => 'Close search';

  @override
  String get characterSpellsTabBodyNoMatchAllLabel => 'No spell';

  @override
  String get characterSpellsTabBodyNoMatchPreparedLabel => 'No prepared spell';

  @override
  String get characterSpellsTabBodyNoMatchUnpreparedLabel =>
      'No unprepared spell';

  @override
  String characterSpellsTabBodyNoMatchMessageEmpty(String kind) {
    return '$kind.';
  }

  @override
  String characterSpellsTabBodyNoMatchMessageQuery(String kind, String query) {
    return '$kind for “$query”.';
  }

  @override
  String get characterSpellsTabBodyEmptyStateTitle => 'No spells';

  @override
  String get characterSpellsTabBodyEmptyStateBody =>
      'No spell on this sheet yet. For classes that cast spells, they\'re chosen from the creation wizard or when leveling up.';

  @override
  String get characterSpellsTabBodyNonCasterMessage =>
      'This character doesn\'t cast spells.';

  @override
  String get characterSpellsTabBodySlotsCardTitle => 'SLOTS';

  @override
  String characterSpellsTabBodySlotsLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String get characterSpellsStatAttackLabel => 'ATTACK';

  @override
  String characterSpellsStatAttackSemantics(String value) {
    return 'Attack: $value';
  }

  @override
  String get characterSpellsStatSaveDcLabel => 'SAVE DC';

  @override
  String characterSpellsStatSaveDcSemantics(int value) {
    return 'Save DC: $value';
  }

  @override
  String get characterSpellsStatAbilityLabel => 'ABILITY';

  @override
  String characterSpellsStatAbilitySemantics(String ability) {
    return 'Ability: $ability';
  }

  @override
  String characterSpellsSlotLevelShortLabel(int level) {
    return 'Lvl. $level';
  }

  @override
  String characterSpellsSlotPactShortLabel(int level) {
    return 'Pact lvl. $level';
  }

  @override
  String get characterSpellsCantripsMeta => 'always ready';

  @override
  String characterSpellsSlotTotalMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots',
      one: '1 slot',
    );
    return '$_temp0';
  }

  @override
  String get characterSpellsMarkerAlwaysReady => 'Always ready';

  @override
  String get characterSpellsMarkerPrepared => 'Prepared';

  @override
  String get characterSpellsMarkerUnprepared => 'Not prepared';

  @override
  String characterSpellsPrepareAction(String spellName) {
    return 'Prepare $spellName';
  }

  @override
  String characterSpellsUnprepareAction(String spellName) {
    return 'Stop preparing $spellName';
  }

  @override
  String get characterSpellsRitualSubtitle => 'ritual';

  @override
  String spellActionSheetTitle(String spellName) {
    return 'Cast $spellName';
  }

  @override
  String get spellActionSheetSubtitle => 'Choose the slot level to use.';

  @override
  String get spellActionSheetCancelButton => 'Cancel';

  @override
  String get spellActionSheetCastButton => 'Cast';

  @override
  String get spellActionSheetSlotExhaustedLabel => 'Spent';

  @override
  String spellActionSheetSlotRemainingLabel(int remaining, int total) {
    return '$remaining/$total remaining';
  }

  @override
  String spellActionSheetPactSlotLevelLabel(int level) {
    return 'Level $level (pact)';
  }

  @override
  String spellActionSheetSlotLevelLabel(int level) {
    return 'Level $level';
  }

  @override
  String get spellInfoPanelSaveLabel => 'Save';

  @override
  String spellInfoPanelSaveValue(String ability, int dc) {
    return '$ability · DC $dc';
  }

  @override
  String spellInfoPanelSaveValueWithClass(
    String ability,
    int dc,
    String className,
  ) {
    return '$ability · DC $dc ($className)';
  }

  @override
  String get spellInfoPanelUsagesLabel => 'Uses';

  @override
  String get spellInfoPanelCastingTimeLabel => 'Casting time';

  @override
  String get spellInfoPanelRangeLabel => 'Range';

  @override
  String get spellInfoPanelDurationLabel => 'Duration';

  @override
  String get spellInfoPanelConcentrationLabel => 'Concentration';

  @override
  String get spellInfoPanelConcentrationYes => 'Yes';

  @override
  String get spellInfoPanelConcentrationNo => 'No';

  @override
  String spellInfoPanelGrantSourceNote(String sourceLabel) {
    return 'Always prepared — $sourceLabel spell (doesn\'t count toward the prepared spells limit)';
  }

  @override
  String spellInfoPanelInnateNote(int usesPerLongRest) {
    return 'Innate spell — cast without a slot, $usesPerLongRest time(s) per long rest';
  }

  @override
  String get spellInfoPanelDescriptionTitle => 'DESCRIPTION';

  @override
  String get spellInfoPanelCastButton => 'Cast';

  @override
  String get spellInfoPanelCastInnateButton => 'Cast (innate spell)';

  @override
  String get spellInfoPanelUnprepareLink => 'Stop preparing';

  @override
  String get spellInfoPanelPrepareLink => 'Prepare this spell';

  @override
  String get spellInfoPanelComponentsLabel => 'Components';

  @override
  String get spellPreparationCardTitle => 'Spell preparation';

  @override
  String get spellPreparationCardInfoTooltip =>
      'How does spell preparation work?';

  @override
  String spellPreparationCardClassLabel(String className) {
    return 'PREPARED SPELLS — $className';
  }

  @override
  String get spellPreparationCardDefaultLabel => 'PREPARED SPELLS';

  @override
  String spellPreparationCardOverLimitStatus(int overBy) {
    return 'over the limit by $overBy';
  }

  @override
  String get spellPreparationCardLimitReachedStatus => 'limit reached';

  @override
  String spellPreparationCardRemainingToPrepareStatus(int remaining) {
    return '$remaining left to choose';
  }

  @override
  String spellPreparationCardCounterSemanticLabel(
    String label,
    int count,
    int limit,
  ) {
    return '$label: $count out of $limit';
  }

  @override
  String get spellPreparationCardCounterOverLimitSuffix => ', limit exceeded';

  @override
  String get spellPreparationCardInfoEntryPrepareTitle => 'Prepare to cast';

  @override
  String get spellPreparationCardInfoEntryPrepareBody =>
      'Only prepared spells can be cast. In the list, a gold circle marks a prepared spell, a dashed circle one that isn\'t. Tap this circle to prepare the spell or stop preparing it.';

  @override
  String get spellPreparationCardInfoEntryHowManyTitle => 'How many spells?';

  @override
  String spellPreparationCardInfoEntryHowManyBody(String limitsSentence) {
    return 'Cleric, Druid and Wizard: spellcasting ability modifier + class level. Paladin and Artificer (half-casters): modifier + half the level. Minimum 1. Multiclassed with several classes that prepare: each class has its own limit, never a shared total.$limitsSentence Once the limit is reached, you can\'t prepare a new spell of that class without unpreparing another one first.';
  }

  @override
  String spellPreparationCardSingleLimitSentence(int limit) {
    return ' Your current limit: $limit.';
  }

  @override
  String spellPreparationCardMultipleLimitsSentence(String limitsList) {
    return ' Your current limits: $limitsList.';
  }

  @override
  String get spellPreparationCardInfoEntryNoPreparationTitle =>
      'No preparation needed';

  @override
  String get spellPreparationCardInfoEntryNoPreparationBody =>
      'Cantrips, innate spells, and domain or oath spells never need to be prepared and don\'t count toward the limit. An innate spell of level 1 or higher is cast without a slot, once per long rest.';

  @override
  String get spellPreparationCardInfoEntryCastDoesNotUnprepareTitle =>
      'Casting doesn\'t unprepare';

  @override
  String get spellPreparationCardInfoEntryCastDoesNotUnprepareBody =>
      'Casting a spell uses up a slot, but the spell stays prepared: you can cast it again as long as you have slots left.';

  @override
  String get spellPreparationCardInfoEntryChangeListTitle =>
      'Changing your list';

  @override
  String get spellPreparationCardInfoEntryChangeListBody =>
      'The list of prepared spells changes after a long rest: the long rest offers to keep your list or change it.';

  @override
  String get prepareSpellsSheetTitle => 'Prepare my spells';

  @override
  String get prepareSpellsSheetSearchHint => 'Search for a spell';

  @override
  String get prepareSpellsSheetSearchClearTooltip => 'Clear';

  @override
  String get prepareSpellsSheetNoMatchEmptyMessage => 'No spell available.';

  @override
  String prepareSpellsSheetNoMatchQueryMessage(String query) {
    return 'No spell for “$query”.';
  }

  @override
  String prepareSpellsSheetInfoTooltip(String spellName) {
    return 'Description of $spellName';
  }

  @override
  String castInnateSpellConfirmationDialogTitle(String spellName) {
    return 'Cast $spellName?';
  }

  @override
  String get castInnateSpellConfirmationDialogMessage =>
      'This uses up one use of this innate spell, recovered only on your next long rest.';

  @override
  String get castInnateSpellConfirmationDialogCancelButton => 'Cancel';

  @override
  String get castInnateSpellConfirmationDialogCastButton => 'Cast';

  @override
  String characterDetailCastSpellSuccessMessage(String spellName) {
    return '$spellName cast.';
  }

  @override
  String get characterDetailCastSpellErrorMessage =>
      'Couldn\'t cast this spell. Try again.';

  @override
  String characterDetailNoSlotLeftMessage(int level) {
    return 'No level $level slot left.';
  }

  @override
  String characterDetailNoUsesLeftMessage(String name) {
    return 'No uses left: $name.';
  }

  @override
  String get characterDetailNoPactSlotLeftMessage => 'No pact slot left.';

  @override
  String characterDetailCastInnateSpellSuccessMessage(String spellName) {
    return '$spellName cast (innate spell).';
  }

  @override
  String get characterDetailInnateSpellSyncErrorMessage =>
      'Couldn\'t sync innate spells. Try again.';

  @override
  String get characterStoryTabBodyEmptyStateTitle => 'NO STORY YET';

  @override
  String get characterStoryTabBodyEmptyStateSubtitle =>
      'Appearance, traits, ideals... tell your character\'s story whenever you want.';

  @override
  String get characterStoryTabBodyEmptyStateButtonLabel => 'Tell my story';

  @override
  String get characterStoryEditSheetTitle => 'Edit story';

  @override
  String get characterStoryEditSheetCancelButton => 'Cancel';

  @override
  String get characterStoryEditSheetSaveButton => 'Save';

  @override
  String get characterStoryEditSheetAppearanceLabel => 'Physical appearance';

  @override
  String get characterStoryEditSheetAppearanceHint =>
      'Describe your character\'s physical appearance…';

  @override
  String get characterStoryEditSheetTraitsLabel => 'Personality traits';

  @override
  String get characterStoryEditSheetTraitsHint =>
      'Describe your character\'s personality traits…';

  @override
  String get characterStoryEditSheetIdealsLabel => 'Ideals';

  @override
  String get characterStoryEditSheetIdealsHint =>
      'What ideals guide your character?';

  @override
  String get characterStoryEditSheetBondsLabel => 'Bonds';

  @override
  String get characterStoryEditSheetBondsHint =>
      'What bonds tie your character to others?';

  @override
  String get characterStoryEditSheetFlawsLabel => 'Flaws';

  @override
  String get characterStoryEditSheetFlawsHint =>
      'What flaws or weaknesses does your character have?';

  @override
  String get characterStoryEditSheetBackstoryLabel => 'Backstory';

  @override
  String get characterStoryEditSheetBackstoryHint =>
      'Tell your character\'s backstory…';

  @override
  String get characterStoryEditSheetAlliesLabel => 'Allies';

  @override
  String get characterStoryEditSheetAlliesHint =>
      'What allies or organizations support your character?';

  @override
  String get characterStoryEditSheetFeaturesLabel => 'Features';

  @override
  String get characterStoryEditSheetFeaturesHint =>
      'Describe your character\'s distinguishing features…';

  @override
  String get characterStoryEditSheetTreasureLabel => 'Treasure';

  @override
  String get characterStoryEditSheetTreasureHint =>
      'What treasures or valuable items does your character own?';

  @override
  String get characterStoryEditSheetGenericErrorMessage =>
      'Couldn\'t save the changes. Try again.';

  @override
  String get characterStoryEditSheetUpdatedMessage => 'Story updated.';

  @override
  String get characterJournalCardTitle => 'CAMPAIGN JOURNAL';

  @override
  String get characterJournalCardAddButtonLabel => 'Add a note';

  @override
  String get characterJournalEntryActionSheetTitle => 'Journal note';

  @override
  String get characterJournalCardEditAction => 'Edit';

  @override
  String get characterJournalCardRemoveAction => 'Delete';

  @override
  String get characterJournalCardRemoveConfirmationTitle => 'Delete this note?';

  @override
  String get characterJournalCardRemoveConfirmationMessage =>
      'This action is permanent.';

  @override
  String get characterJournalCardRemoveConfirmationCancelButton => 'Cancel';

  @override
  String get characterJournalCardRemoveConfirmationConfirmButton => 'Delete';

  @override
  String get characterJournalCardRemovedMessage => 'Note deleted.';

  @override
  String get characterJournalCardRemoveGenericErrorMessage =>
      'Couldn\'t delete this note. Try again.';

  @override
  String get characterJournalEntryEditSheetAddTitle => 'Add a note';

  @override
  String get characterJournalEntryEditSheetEditTitle => 'Edit note';

  @override
  String get characterJournalEntryEditSheetHint =>
      'Session note, notable event…';

  @override
  String get characterJournalEntryEditSheetCancelButton => 'Cancel';

  @override
  String get characterJournalEntryEditSheetSaveButton => 'Save';

  @override
  String get characterJournalEntryEditSheetGenericErrorMessage =>
      'Couldn\'t save this note. Try again.';

  @override
  String get characterJournalEntryEditSheetAddedMessage => 'Note added.';

  @override
  String get characterJournalEntryEditSheetUpdatedMessage => 'Note updated.';

  @override
  String get characterGalleryCardTitle => 'GALLERY';

  @override
  String get galleryPhotoUploadSheetTitle => 'Add a photo';

  @override
  String get galleryPhotoUploadSheetCameraAction => 'Take a photo';

  @override
  String get galleryPhotoUploadSheetGalleryAction => 'Choose from gallery';

  @override
  String get galleryPhotoUploadSheetUrlAction => 'Use a URL';

  @override
  String get galleryPhotoUploadSheetAddedMessage => 'Photo added.';

  @override
  String get galleryPhotoUploadSheetGenericErrorMessage =>
      'Couldn\'t add this photo. Try again.';

  @override
  String get galleryPhotoUploadSheetUrlDialogTitle => 'Photo URL';

  @override
  String get galleryPhotoUploadSheetUrlDialogHint => 'https://...';

  @override
  String get galleryPhotoUploadSheetUrlDialogGenericError =>
      'Couldn\'t load this image.';

  @override
  String get galleryPhotoUploadSheetUrlDialogCancelButton => 'Cancel';

  @override
  String get galleryPhotoUploadSheetUrlDialogNextButton => 'Next';

  @override
  String get galleryPhotoViewerScreenRemoveButtonLabel => 'Remove this photo';

  @override
  String get galleryPhotoViewerScreenRemovedMessage => 'Photo removed.';

  @override
  String get galleryPhotoViewerScreenRemoveGenericErrorMessage =>
      'Couldn\'t remove this photo. Try again.';

  @override
  String get galleryPhotoViewerScreenRemoveConfirmationTitle =>
      'Remove this photo?';

  @override
  String get galleryPhotoViewerScreenRemoveConfirmationCancelButton => 'Cancel';

  @override
  String get galleryPhotoViewerScreenRemoveConfirmationConfirmButton =>
      'Remove';

  @override
  String get portraitUploadSheetTitle => 'Portrait';

  @override
  String get portraitUploadSheetCameraAction => 'Take a photo';

  @override
  String get portraitUploadSheetGalleryAction => 'Choose from gallery';

  @override
  String get portraitUploadSheetUrlAction => 'Use a URL';

  @override
  String get portraitUploadSheetRemoveAction => 'Remove portrait';

  @override
  String get portraitUploadSheetRemovedMessage => 'Portrait removed.';

  @override
  String get portraitUploadSheetRemoveGenericErrorMessage =>
      'Couldn\'t remove the portrait. Try again.';

  @override
  String get portraitUploadSheetUrlDialogTitle => 'Portrait URL';

  @override
  String get portraitUploadSheetUrlDialogHint => 'https://...';

  @override
  String get portraitUploadSheetUrlDialogGenericError =>
      'Couldn\'t load this image.';

  @override
  String get portraitUploadSheetUrlDialogCancelButton => 'Cancel';

  @override
  String get portraitUploadSheetUrlDialogNextButton => 'Next';

  @override
  String get portraitUploadSheetRemoveConfirmationTitle =>
      'Remove the portrait?';

  @override
  String get portraitUploadSheetRemoveConfirmationCancelButton => 'Cancel';

  @override
  String get portraitUploadSheetRemoveConfirmationConfirmButton => 'Remove';

  @override
  String get portraitCropScreenTitle => 'CROP';

  @override
  String get portraitCropScreenInstructions => 'Pinch to zoom, drag to frame.';

  @override
  String get portraitCropScreenCancelButton => 'Cancel';

  @override
  String get portraitCropScreenSaveButton => 'Save';

  @override
  String get portraitCropScreenPrepareImageErrorMessage =>
      'Couldn\'t prepare the image. Try again.';

  @override
  String get portraitCropScreenGenericErrorMessage =>
      'Couldn\'t upload the portrait. Try again.';

  @override
  String get characterAdventuresCardTitle => 'ADVENTURES';

  @override
  String characterAdventuresCardGmLabel(String gmName) {
    return 'GM: $gmName';
  }

  @override
  String get characterAdventuresCardLeaveTooltip => 'Leave the story';

  @override
  String characterAdventuresCardLeftMessage(String storyTitle) {
    return 'You left $storyTitle.';
  }

  @override
  String get characterAdventuresCardLeaveGenericErrorMessage =>
      'Couldn\'t leave this story. Try again.';

  @override
  String characterAdventuresCardLeaveConfirmationTitle(String storyTitle) {
    return 'Leave “$storyTitle”?';
  }

  @override
  String get characterAdventuresCardLeaveConfirmationMessage =>
      'Your character keeps all its data. Only the link with this story disappears.';

  @override
  String get characterAdventuresCardLeaveConfirmationCancelButton => 'Cancel';

  @override
  String get characterAdventuresCardLeaveConfirmationConfirmButton => 'Leave';

  @override
  String get conditionBlindedLabel => 'Blinded';

  @override
  String get conditionBlindedRule =>
      'Cannot see; its attacks have disadvantage, attacks against it have advantage.';

  @override
  String get conditionCharmedLabel => 'Charmed';

  @override
  String get conditionCharmedRule =>
      'Cannot harm the charmer; the charmer has advantage on social checks against it.';

  @override
  String get conditionDeafenedLabel => 'Deafened';

  @override
  String get conditionDeafenedRule =>
      'Cannot hear and automatically fails any hearing-based check.';

  @override
  String get conditionFrightenedLabel => 'Frightened';

  @override
  String get conditionFrightenedRule =>
      'Disadvantage on checks and attacks while the source is in sight; cannot approach it.';

  @override
  String get conditionGrappledLabel => 'Grappled';

  @override
  String get conditionGrappledRule =>
      'Speed 0, no speed bonus; ends if the grappler is incapacitated.';

  @override
  String get conditionIncapacitatedLabel => 'Incapacitated';

  @override
  String get conditionIncapacitatedRule => 'Cannot take actions or reactions.';

  @override
  String get conditionInvisibleLabel => 'Invisible';

  @override
  String get conditionInvisibleRule =>
      'Its attacks have advantage, attacks against it disadvantage (barring magic or special sense).';

  @override
  String get conditionParalyzedLabel => 'Paralyzed';

  @override
  String get conditionParalyzedRule =>
      'Incapacitated, immobile; fails Str/Dex saves; attacks against it have advantage, crit within 5 ft.';

  @override
  String get conditionPetrifiedLabel => 'Petrified';

  @override
  String get conditionPetrifiedRule =>
      'Stone: incapacitated, advantage against it, fails Str/Dex saves, resists all damage, poison-immune.';

  @override
  String get conditionPoisonedLabel => 'Poisoned';

  @override
  String get conditionPoisonedRule =>
      'Disadvantage on attack rolls and ability checks.';

  @override
  String get conditionProneLabel => 'Prone';

  @override
  String get conditionProneRule =>
      'Crawls; disadvantage on its attacks; against it: advantage within 5 ft, otherwise disadvantage.';

  @override
  String get conditionRestrainedLabel => 'Restrained';

  @override
  String get conditionRestrainedRule =>
      'Speed 0; attacks against it have advantage; its attacks and Dex saves have disadvantage.';

  @override
  String get conditionStunnedLabel => 'Stunned';

  @override
  String get conditionStunnedRule =>
      'Incapacitated, immobile, barely speaks; fails Str/Dex saves; attacks against it have advantage.';

  @override
  String get conditionUnconsciousLabel => 'Unconscious';

  @override
  String get conditionUnconsciousRule =>
      'Incapacitated, drops items, prone; fails Str/Dex saves; against it: advantage, crit within 5 ft.';

  @override
  String get conditionsAddButtonLabel => 'Condition';

  @override
  String get conditionsAddSemanticsLabel => 'Add a condition';

  @override
  String get conditionsEditSemanticsLabel => 'Edit conditions';

  @override
  String conditionsZoneSemanticsLabel(String names) {
    return 'Active conditions: $names';
  }

  @override
  String conditionsMoreChipLabel(int count) {
    return '+$count';
  }

  @override
  String conditionsMoreChipSemanticsLabel(int count, String names) {
    return '$count more conditions: $names';
  }

  @override
  String conditionChipSemanticsLabel(String label, String rule) {
    return '$label: $rule';
  }

  @override
  String get conditionsSheetTitle => 'Conditions';

  @override
  String get conditionsSheetSubtitle =>
      'For information only: has no effect on any calculation.';

  @override
  String get conditionsSheetSaveButton => 'Save';

  @override
  String get conditionsSheetCancelButton => 'Cancel';

  @override
  String get conditionsSheetClearAllButton => 'Clear all';

  @override
  String get conditionsSheetGenericError =>
      'Couldn\'t save the conditions. Please try again.';

  @override
  String conditionsUpdatedAnnouncement(String names) {
    return 'Conditions updated: $names';
  }

  @override
  String get conditionsNoneAnnouncement => 'No active condition';

  @override
  String get conditionsAccessDeniedMessage =>
      'You don\'t have access to this character.';

  @override
  String get syncBannerSyncing => 'Syncing…';

  @override
  String get syncBannerOfflineEmpty =>
      'Offline. Your changes will be sent when you\'re back online.';

  @override
  String syncBannerOfflinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline · $count changes pending',
      one: 'Offline · 1 change pending',
    );
    return '$_temp0';
  }

  @override
  String syncBannerPendingOnline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to be sent',
      one: '1 change waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String get syncBannerSynced => 'Synced';

  @override
  String get syncBannerOfflineSemantics => 'Offline';

  @override
  String get syncAlertUnknownCharacter => 'this character';

  @override
  String syncAlertAbandonHp(String name, int value, int max) {
    return 'Change not saved: the last known HP of $name are $value/$max.';
  }

  @override
  String syncAlertAbandonSlot(String name, int level, int value, int max) {
    return 'Change not saved: the last known level $level spell slots of $name are $value/$max.';
  }

  @override
  String syncAlertAbandonFallback(String name) {
    return 'A change to $name could not be saved. The sheet shows the server value.';
  }

  @override
  String syncAlertConflictHp(String name, String server, String queued) {
    return '$name: HP were changed on another device (server: $server). Your offline change ($queued) replaced them.';
  }

  @override
  String syncAlertConflictTempHp(String name, int server, int queued) {
    return '$name: temporary HP were changed on another device (server: $server). Your offline change ($queued) replaced them.';
  }

  @override
  String syncAlertTempHpSuffix(int temp) {
    return ' + $temp temp.';
  }

  @override
  String syncAlertConflictCurrency(String name, String server, String queued) {
    return '$name: your coins were changed on another device (server: $server). Your offline change ($queued) replaced them.';
  }

  @override
  String get syncAlertCurrencyUnitCp => 'CP';

  @override
  String get syncAlertCurrencyUnitSp => 'SP';

  @override
  String get syncAlertCurrencyUnitEp => 'EP';

  @override
  String get syncAlertCurrencyUnitGp => 'GP';

  @override
  String get syncAlertCurrencyUnitPp => 'PP';

  @override
  String syncAlertConflictItem(
    String name,
    String item,
    int server,
    int queued,
  ) {
    return '$name: the quantity of “$item” was changed on another device (server: $server). Your offline change ($queued) replaced it.';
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
      other: ' (+$more more)',
      one: ' (+1 more)',
      zero: '',
    );
    return '$name: the quantities of “$first” and “$second” were changed on another device$_temp0. Your offline changes replaced them.';
  }

  @override
  String syncAlertConflictFallback(String name) {
    return '$name was changed on another device. Your offline change was applied on top.';
  }

  @override
  String get syncExitDialogTitle => 'Leave the app?';

  @override
  String syncExitDialogBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes waiting to be sent. They stay saved on this device and will be sent the next time you open the app with a connection.',
      one: '1 change waiting to be sent. It stays saved on this device and will be sent the next time you open the app with a connection.',
    );
    return '$_temp0';
  }

  @override
  String get syncExitDialogStay => 'Stay';

  @override
  String get syncExitDialogLeave => 'Leave anyway';

  @override
  String profileLastSync(String when) {
    return 'Last sync: $when';
  }

  @override
  String get profileLastSyncNever => 'Last sync: never';

  @override
  String get profileLastSyncJustNow => 'just now';

  @override
  String profileLastSyncMinutes(int count) {
    return '$count min ago';
  }

  @override
  String profileLastSyncHours(int count) {
    return '$count h ago';
  }

  @override
  String profileLastSyncAbsolute(String date, String time) {
    return '$date at $time';
  }

  @override
  String profileLastSyncPendingSuffix(int count) {
    return ' · $count pending';
  }

  @override
  String spellSlotUsedSnackBarMessage(int level) {
    return 'Level $level slot used';
  }

  @override
  String get spellPactSlotUsedSnackBarMessage => 'Pact slot used';

  @override
  String get spellSlotUsedSnackBarUndoLabel => 'Undo';

  @override
  String spellSlotUsedSnackBarAnnouncement(String message) {
    return '$message. Undo button.';
  }

  @override
  String get spellConcentrationRequiredMessage => 'Concentration required';

  @override
  String get spellInfoPanelConcentrationHint =>
      'When damaged: Constitution save, DC 10 or half the damage (higher). One save per source.';

  @override
  String get characterSpellsSectionConcentrationBadgeLabel => 'C';

  @override
  String get characterSpellsSectionConcentrationSemanticLabel =>
      'Concentration';

  @override
  String get spellSlotCorrectionSheetTitle => 'Correct spell slots';

  @override
  String get spellSlotCorrectionHintRecover =>
      'For an Arcane Recovery, a Power Surge or Pact Magic.';

  @override
  String get spellSlotCorrectionHintNoUndo =>
      'The rules have no undo: this corrects how your slots are tracked.';

  @override
  String get spellSlotCorrectionDoneButton => 'Done';

  @override
  String spellSlotCorrectionPactRowLabel(int level) {
    return 'Pact (level $level)';
  }

  @override
  String spellSlotCorrectionRowSemanticLabel(
    int level,
    int remaining,
    int total,
  ) {
    return 'Level $level: $remaining remaining of $total';
  }

  @override
  String spellSlotCorrectionPactRowSemanticLabel(
    int level,
    int remaining,
    int total,
  ) {
    return 'Pact, level $level: $remaining remaining of $total';
  }

  @override
  String get spellSlotCorrectionAddLabel => 'Add a slot';

  @override
  String get spellSlotCorrectionRemoveLabel => 'Remove a slot';

  @override
  String get spellSlotCorrectionErrorMessage =>
      'Could not correct the slots. Try again.';

  @override
  String get spellFilterButtonLabel => 'Filters';

  @override
  String spellFilterButtonActiveSemanticLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters, $count active',
      one: 'Filters, 1 active',
    );
    return '$_temp0';
  }

  @override
  String get spellFilterSheetTitle => 'Filter spells';

  @override
  String get spellFilterLevelSection => 'Level';

  @override
  String get spellFilterSchoolSection => 'School';

  @override
  String get spellFilterConcentrationSection => 'Concentration';

  @override
  String get spellFilterCantripsLabel => 'Cantrips';

  @override
  String get spellFilterSchoolAbjuration => 'Abjuration';

  @override
  String get spellFilterSchoolConjuration => 'Conjuration';

  @override
  String get spellFilterSchoolDivination => 'Divination';

  @override
  String get spellFilterSchoolEnchantment => 'Enchantment';

  @override
  String get spellFilterSchoolEvocation => 'Evocation';

  @override
  String get spellFilterSchoolIllusion => 'Illusion';

  @override
  String get spellFilterSchoolNecromancy => 'Necromancy';

  @override
  String get spellFilterSchoolTransmutation => 'Transmutation';

  @override
  String get spellFilterConcentrationAll => 'All';

  @override
  String get spellFilterConcentrationOnly => 'Concentration';

  @override
  String get spellFilterConcentrationNone => 'No concentration';

  @override
  String get spellFilterResetButton => 'Reset';

  @override
  String get spellFilterApplyButton => 'Apply';

  @override
  String spellFilterApplyCountButton(int count) {
    return 'Apply ($count)';
  }

  @override
  String get spellFilterClearAll => 'Clear all';

  @override
  String spellFilterRemoveSemanticLabel(String label) {
    return 'Remove filter $label';
  }

  @override
  String spellFilterSelectedSemanticLabel(String label) {
    return '$label, selected';
  }

  @override
  String spellFilterResultCountAnnouncement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spells shown',
      one: '1 spell shown',
      zero: 'No spells shown',
    );
    return '$_temp0';
  }

  @override
  String get spellFilterNoMatchMessage => 'No spell matches these filters.';

  @override
  String get spellFilterNoMatchResetButton => 'Reset filters';

  @override
  String get characterInventoryItemCardNotProficientBadge => 'Not proficient';

  @override
  String get characterInventoryItemCardNotProficientSemantics =>
      'not proficient: disadvantage on Strength or Dexterity checks, saves and attacks, can\'t cast spells';

  @override
  String characterInventoryItemCardInfusedLabel(String infusionName) {
    return 'Infusion: $infusionName';
  }

  @override
  String get inventoryNotProficientArmorBanner =>
      'Not proficient with this armor: disadvantage on Strength/Dexterity checks, saves and attacks; can\'t cast spells.';

  @override
  String get inventoryNotProficientShieldBanner =>
      'Not proficient with this shield: disadvantage on Strength/Dexterity checks, saves and attacks; can\'t cast spells.';

  @override
  String characterDetailItemEquippedMessage(String item) {
    return 'Equipped: $item.';
  }

  @override
  String characterDetailItemUnequippedMessage(String item) {
    return 'Unequipped: $item.';
  }

  @override
  String get diceRollSheetNatural20 => 'NATURAL 20';

  @override
  String get diceRollSheetNatural1 => 'NATURAL 1';

  @override
  String get diceRollModeGroupLabel => 'Roll mode';

  @override
  String get diceRollModeNormal => 'Normal';

  @override
  String get diceRollModeAdvantage => 'Advantage';

  @override
  String get diceRollModeDisadvantage => 'Disadvantage';

  @override
  String diceRollResultMode(String mode) {
    return 'Roll mode: $mode';
  }

  @override
  String diceRollDetailLead(String mode) {
    return '$mode:';
  }

  @override
  String get diceRollDetailAnd => 'and';

  @override
  String get diceRollDiscarded => 'discarded';

  @override
  String diceRollDetailTail(int kept, String modifier, int total) {
    return '→ $kept $modifier = $total';
  }

  @override
  String diceRollSemanticsResult(int kept, String modifier, int total) {
    return 'Result: d20 $kept, $modifier, total $total';
  }

  @override
  String diceRollSemanticsModifierPlus(int value) {
    return 'plus $value';
  }

  @override
  String diceRollSemanticsModifierMinus(int value) {
    return 'minus $value';
  }

  @override
  String diceRollSemanticsDice(
    String mode,
    int first,
    int second,
    int discarded,
  ) {
    return '$mode, dice $first and $second, $discarded discarded';
  }

  @override
  String get characterSavingThrowLabelStr => 'Strength saving throw';

  @override
  String get characterSavingThrowLabelDex => 'Dexterity saving throw';

  @override
  String get characterSavingThrowLabelCon => 'Constitution saving throw';

  @override
  String get characterSavingThrowLabelInt => 'Intelligence saving throw';

  @override
  String get characterSavingThrowLabelWis => 'Wisdom saving throw';

  @override
  String get characterSavingThrowLabelCha => 'Charisma saving throw';

  @override
  String get characterSavingThrowProficient => 'proficient';

  @override
  String get characterSavingThrowNotProficient => 'not proficient';

  @override
  String get diceRollKeptLabel => 'Kept';

  @override
  String get diceRollDiscardedLabel => 'Discarded';

  @override
  String get diceRollTensLabel => 'Tens';

  @override
  String get diceRollUnitsLabel => 'Units';

  @override
  String get rollDamageLinkLabel => 'Roll damage';

  @override
  String rollDamageActionLabel(String dice) {
    return 'Roll $dice';
  }

  @override
  String damageRollSemanticsType(String type) {
    return '$type damage';
  }

  @override
  String get damageRollSheetResultLead => 'Damage:';

  @override
  String damageRollSheetSemanticsDie(int sides, int value) {
    return 'd$sides $value';
  }

  @override
  String damageRollSheetSemanticsD100(int tens, int units) {
    return 'd100, tens $tens, units $units';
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
      'Long rest complete. HP restored to maximum.';

  @override
  String characterDetailRestLongDoneWithHitDiceMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count hit dice recovered',
      one: '+1 hit die recovered',
    );
    return 'Long rest complete. HP restored to maximum. $_temp0.';
  }

  @override
  String get characterDetailRestShortDoneMessage => 'Short rest complete.';

  @override
  String characterDetailRestShortDoneWithHitDiceMessage(int gain, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hit dice spent',
      one: '1 hit die spent',
    );
    return 'Short rest complete. +$gain HP ($_temp0).';
  }

  @override
  String get characterDetailRestFailedMessage =>
      'Unable to complete the rest. Please try again.';

  @override
  String get characterShareScreenTitle => 'SHARE CHARACTER';

  @override
  String get characterShareIntro =>
      'Generate a link to show this sheet read-only to a friend or your GM, without them needing a Nexus JDR account.';

  @override
  String get characterShareActiveBanner => 'Sharing is on';

  @override
  String get characterShareLinkLabel => 'SHARE LINK';

  @override
  String get characterShareCopyTooltip => 'Copy link';

  @override
  String get characterShareLinkNotice =>
      'Anyone with this link can view the sheet as long as sharing stays on.';

  @override
  String get characterShareRegenerateLabel => 'Regenerate link';

  @override
  String get characterShareDangerZone => 'DANGER ZONE';

  @override
  String get characterShareDisableButton => 'Turn off sharing';

  @override
  String get characterShareDisableWarning =>
      'The current link will stop working immediately. You can generate a new one later.';

  @override
  String get characterShareEnableButton => 'Turn on sharing';

  @override
  String get characterShareDisableDialogTitle => 'Turn off sharing?';

  @override
  String get characterShareDisableDialogCancel => 'Cancel';

  @override
  String get characterShareDisableDialogConfirm => 'Turn off';

  @override
  String get characterShareEnabledMessage => 'Sharing turned on.';

  @override
  String get characterShareRegeneratedMessage => 'Share link regenerated.';

  @override
  String get characterShareDisabledMessage => 'Sharing turned off.';

  @override
  String get characterShareLinkCopiedMessage => 'Link copied.';

  @override
  String get characterShareGenericError =>
      'Something went wrong. Please try again.';

  @override
  String get characterShareLoadError =>
      'Unable to load this character. Please try again.';

  @override
  String get characterShareRetryButton => 'Try again';

  @override
  String get sharedCharacterViewReadOnlyBannerMessage =>
      'Read-only — dice rolls remain available';

  @override
  String characterListArchivedSnackBarMessage(String name) {
    return '$name archived';
  }

  @override
  String characterListArchivedSnackBarAnnouncement(String name) {
    return '$name archived. Undo button available.';
  }

  @override
  String characterCardHpValue(int current, int max) {
    return 'HP $current/$max';
  }

  @override
  String characterCardArmorClassValue(int value) {
    return 'AC $value';
  }

  @override
  String characterCardHpSemantics(int current, int max) {
    return 'Hit points: $current of $max';
  }

  @override
  String characterCardArmorClassSemantics(int value) {
    return 'Armor class: $value';
  }

  @override
  String characterCardZeroHpSemantics(int max) {
    return 'At 0 hit points out of $max';
  }

  @override
  String get characterListFilterSheetSortSection => 'Sort by';

  @override
  String get characterListSortDefaultTitle => 'Default';

  @override
  String get characterListSortDefaultSubtitle =>
      'Active, archived, then dead, by creation date';

  @override
  String get characterListSortNameTitle => 'Name (A → Z)';

  @override
  String get characterListSortNameSubtitle => 'Within each group';

  @override
  String get characterListSortLastOpenedTitle => 'Last opened';

  @override
  String get characterListSortLastOpenedSubtitle =>
      'Most recent first, within each group';

  @override
  String get characterSpellsTabBodyUnsupportedCasterMessage =>
      'This character\'s spells aren\'t supported in the app.';

  @override
  String get updateBannerMessage => 'A new version is available';

  @override
  String get updateBannerAction => 'Update';

  @override
  String get updateBannerDismissTooltip => 'Dismiss';

  @override
  String get forceUpdateTitleLine1 => 'UPDATE';

  @override
  String get forceUpdateTitleLine2 => 'REQUIRED';

  @override
  String get forceUpdateBody =>
      'This version of Nexus JDR is no longer supported. Update the app to keep managing your characters safely.';

  @override
  String get forceUpdateButton => '↓ Update';

  @override
  String forceUpdateVersionLine(String installed, String minimum) {
    return 'Installed version: $installed · minimum required: $minimum';
  }

  @override
  String get updateStoreOpenError =>
      'Couldn\'t open the app\'s store page. Try again.';

  @override
  String get characterLoadFailedErrorMessage =>
      'Couldn\'t load your characters. Try again.';

  @override
  String get characterNotFoundErrorMessage => 'Character not found.';

  @override
  String get characterItemNotFoundErrorMessage => 'Item not found.';

  @override
  String get characterInvalidQuantityErrorMessage =>
      'Quantity must be at least 1.';

  @override
  String get characterNoteAlreadyDeletedErrorMessage =>
      'This note was already deleted.';

  @override
  String get characterNotOwnedErrorMessage =>
      'This character can\'t be found or no longer belongs to you.';

  @override
  String get characterSessionExpiredErrorMessage =>
      'Session expired. Please sign in again.';

  @override
  String get characterArmorAlreadyEquippedErrorMessage =>
      'You\'re already wearing armor: unequip it first to equip another.';

  @override
  String get characterShieldAlreadyEquippedErrorMessage =>
      'You\'re already using a shield: unequip it first to equip another.';

  @override
  String get characterItemAlreadyInfusedErrorMessage =>
      'This item already carries another infusion.';

  @override
  String get characterInfusedItemsLimitReachedErrorMessage =>
      'Infused items limit reached: remove an infusion before adding a new one.';

  @override
  String get groupAccessDeniedErrorMessage =>
      'You don\'t have access to this group.';

  @override
  String get groupNotFoundErrorMessage => 'Group not found.';

  @override
  String get groupSessionExpiredErrorMessage =>
      'Session expired. Sign in again to continue.';

  @override
  String get groupInviteCodeGenerationFailedErrorMessage =>
      'Couldn\'t generate a new code. Try again.';

  @override
  String get groupCombatActiveErrorMessage =>
      'Not possible during a combat. End the combat first.';

  @override
  String get groupMjAlreadyAssignedErrorMessage =>
      'Another member is already the GM of this group. Nothing changed: they must leave the group first, or you can remove them from the Members tab.';

  @override
  String get groupNotGroupOwnerErrorMessage =>
      'Only the group\'s creator can do this.';

  @override
  String get groupNotMemberErrorMessage =>
      'You\'re no longer a member of this group.';

  @override
  String get groupTransientConflictErrorMessage =>
      'The server was busy: nothing was changed. Try again.';

  @override
  String get groupServerOutdatedErrorMessage =>
      'This action isn\'t available on the server yet. Try again later.';

  @override
  String get groupBecomeGameMasterSectionTitle => 'GAME MASTER';

  @override
  String groupBecomeGameMasterExplain(String characterName) {
    return 'To start combats in the app, become its GM: $characterName will leave the group but stay in your character list.';
  }

  @override
  String get groupBecomeGameMasterAction => 'Become GM';

  @override
  String get groupBecomeGameMasterInProgress => 'Becoming GM…';

  @override
  String get groupBecomeGameMasterOffline =>
      'Unavailable offline: this action needs the server.';

  @override
  String groupBecomeGameMasterConfirmTitle(String groupName) {
    return 'Become GM of “$groupName”?';
  }

  @override
  String groupBecomeGameMasterConfirmBody(String characterName) {
    return '$characterName will leave this group but stay in your character list, with all their data. You\'ll become a GM without a character and will be able to start combats. You can\'t undo this for now.';
  }

  @override
  String get groupBecomeGameMasterConfirmAction => 'Become GM';

  @override
  String get groupBecomeGameMasterCancel => 'Cancel';

  @override
  String get groupBecomeGameMasterSuccess =>
      'You\'re now the GM of this group. Your character stays in your list.';

  @override
  String get groupBecomeGameMasterCombatActive =>
      'You can\'t become GM during a combat. End the combat first.';

  @override
  String get groupBecomeGameMasterGenericError =>
      'Couldn\'t become GM. Try again.';

  @override
  String get groupSettingsDissolveAction => 'Dissolve group';

  @override
  String get groupSettingsDissolveCaption =>
      'Group creator only. Removes every member and deletes the shared loot, the players\' notebooks and the combat history; characters and their data stay intact.';

  @override
  String get groupDissolveSheetTitle => 'Dissolve group';

  @override
  String get groupDissolveWarningIntro =>
      'This action is irreversible. It will permanently delete, for every member:';

  @override
  String get groupDissolveWarningItemAccess =>
      'the group and every member\'s access to it;';

  @override
  String get groupDissolveWarningItemTreasure => 'the shared loot;';

  @override
  String get groupDissolveWarningItemNotes =>
      'the players\' notebooks for this group (Notes tab, including every journal entry);';

  @override
  String get groupDissolveWarningItemCombats => 'the group\'s combat history.';

  @override
  String get groupDissolveWarningCharactersKept =>
      'The players\' characters stay intact and keep all their data.';

  @override
  String get groupDissolveCancel => 'Cancel';

  @override
  String get groupDissolveContinue => 'Continue';

  @override
  String get groupDissolveRetypeLabel => 'Retype the group name to confirm';

  @override
  String get groupDissolveRetypeHint => 'Group name';

  @override
  String get groupDissolveConfirm => 'Dissolve permanently';

  @override
  String get groupDissolveInProgress => 'Dissolving…';

  @override
  String get groupDissolveSuccess => 'Group dissolved.';

  @override
  String get groupDissolveGenericError =>
      'Couldn\'t dissolve the group. Try again.';

  @override
  String get groupDissolveBlockedByCombat =>
      'You can\'t dissolve the group during a combat. End the combat first.';

  @override
  String get groupCampaignPrefix => 'Campaign: ';

  @override
  String get groupCampaignSummaryToggle => 'Campaign summary';

  @override
  String get groupInvitePreviewLoading => 'Looking for the group…';

  @override
  String get groupJoinSeeGroupAction => 'See the group';

  @override
  String get groupJoinAction => 'Join';

  @override
  String groupInvitePreviewMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String groupListPlayersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players',
      one: '1 player',
    );
    return '$_temp0';
  }

  @override
  String get groupJoinTitle => 'JOIN A GROUP';

  @override
  String get groupJoinIntro =>
      'Ask a group member for the invitation code, then choose the character who will join the group.';

  @override
  String get groupJoinCodeLabel => 'Invitation code';

  @override
  String get groupJoinRoleLabel => 'Who represents you in this group?';

  @override
  String get groupJoinRoleHelp =>
      'Choose your character, or select “GM — no character” if you run the game without a sheet.';

  @override
  String get groupJoinRolePickerTitle => 'Choose your role';

  @override
  String get groupJoinGameMasterRoleTitle => 'GM — no character';

  @override
  String get groupJoinGameMasterRoleSubtitle =>
      'Follows the group without a character sheet.';

  @override
  String get groupJoinNoCharacter => 'You don\'t have a character to link yet.';

  @override
  String get groupJoinChooseRolePlaceholder => 'Choose a character or a role';

  @override
  String get groupJoinCharactersRetryButton => 'Try again';

  @override
  String get groupJoinSuccess => 'Group joined!';

  @override
  String get groupJoinInProgress => 'Joining the group…';

  @override
  String get groupJoinInvalidCodeError => 'This invitation code isn\'t valid.';

  @override
  String get groupJoinGenericError => 'Couldn\'t join this group. Try again.';

  @override
  String get groupJoinAlreadyInGroupError =>
      'This character is already a member of this group.';

  @override
  String get groupJoinGameMasterAlreadyAssignedError =>
      'This group already has a GM without a character.';

  @override
  String get groupMemberRemoveAction => 'Remove';

  @override
  String groupMemberRemoveLabel(String name) {
    return 'Remove $name';
  }

  @override
  String groupMemberRemoveInProgress(String name) {
    return 'Removing $name';
  }

  @override
  String groupMemberRemovedSuccess(String name) {
    return '$name was removed from the group.';
  }

  @override
  String get groupMemberRemoveGenericError =>
      'Couldn\'t remove this member. Try again.';

  @override
  String groupMemberRemoveConfirmTitle(String name) {
    return 'Remove $name from the group?';
  }

  @override
  String get groupMemberRemoveConfirmBodyCharacter =>
      'Their character keeps all its data, but leaves the group immediately.';

  @override
  String get groupMemberRemoveConfirmBodyGameMaster =>
      'They leave the group immediately.';

  @override
  String get groupMemberRemoveConfirmBodyAwaitingCharacter =>
      'Their character was already deleted; they leave the group immediately.';

  @override
  String get groupMemberRemoveConfirmAction => 'Remove';

  @override
  String get groupMemberRemoveCancel => 'Cancel';

  @override
  String get creationAccessDeniedErrorMessage =>
      'You don\'t have access to this action.';

  @override
  String get creationSessionExpiredCreateErrorMessage =>
      'Session expired. Sign in again to create a character.';

  @override
  String get creationSessionExpiredEditErrorMessage =>
      'Session expired. Sign in again and try again.';

  @override
  String get creationSessionExpiredImportErrorMessage =>
      'Session expired. Sign in again to import a character.';

  @override
  String memberConditionsSheetTitle(String name) {
    return '$name\'s conditions';
  }

  @override
  String get conditionsMoreChipHint => 'Opens the list of conditions';

  @override
  String get memberConditionsSheetEmpty => 'No active condition.';

  @override
  String get characterDetailNotCachedOfflineMessage =>
      'This sheet has never been opened on this device. It will be available offline after you open it once while online.';

  @override
  String get syncAlertsSheetTitle => 'Sync alerts';

  @override
  String get syncAlertsSheetIntro =>
      'These messages report changes made offline that were overwritten or abandoned.';

  @override
  String get syncAlertsDismissAll => 'DISMISS ALL';

  @override
  String get syncAlertsDismiss => 'Dismiss';

  @override
  String syncAlertsDismissSemantics(String name) {
    return 'Dismiss alert: $name';
  }

  @override
  String get syncAlertsDismissedSnack => 'Alert dismissed';

  @override
  String syncAlertsDismissedAllSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts dismissed',
      one: '1 alert dismissed',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsDismissedAnnouncement =>
      'Alert dismissed. Undo available.';

  @override
  String syncAlertsDismissedAllAnnouncement(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts dismissed. Undo available.',
      one: '1 alert dismissed. Undo available.',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsEmptyTitle => 'No sync alerts.';

  @override
  String get syncAlertsEmptyBody =>
      'Conflicts and unsent changes will appear here.';

  @override
  String get syncAlertsLoadError => 'Couldn\'t display the alerts.';

  @override
  String get syncAlertsKindConflict => 'Concurrent change';

  @override
  String get syncAlertsKindAbandon => 'Change not sent';

  @override
  String get syncAlertsOrphan =>
      'This character is no longer in your list (deleted or no longer accessible). This alert no longer applies.';

  @override
  String syncAlertsBannerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sync alerts',
      one: '1 sync alert',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsBannerAction => 'View alerts';

  @override
  String syncAlertsBannerSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sync alerts. Open the list.',
      one: '1 sync alert. Open the list.',
    );
    return '$_temp0';
  }

  @override
  String get syncAlertsProfileRowLabel => 'Sync alerts';

  @override
  String get syncAlertsProfileRowNone => 'None';

  @override
  String syncAlertsProfileRowSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sync alerts: $count alerts. Open the list.',
      one: 'Sync alerts: 1 alert. Open the list.',
    );
    return '$_temp0';
  }

  @override
  String characterDetailUnarchivedSnackBarMessage(String name) {
    return '$name unarchived';
  }

  @override
  String get featTagEpic => 'Epic';

  @override
  String get featTagCampaign => 'Campaign';

  @override
  String get customItemTypeWeaponTitle => 'Weapon';

  @override
  String get customItemTypeWeaponSubtitle => 'Damage, damage type, magic bonus';

  @override
  String get customItemTypeOtherTitle => 'Magic or other item';

  @override
  String get customItemTypeOtherSubtitle => 'Name, weight, attunement';

  @override
  String customItemTypeLine(String kind) {
    return 'Type: $kind';
  }

  @override
  String get customItemChangeTypeButton => 'Change';

  @override
  String get customItemChangeTypeSemantics => 'Change item type';

  @override
  String get customItemDamageTypeAcid => 'Acid';

  @override
  String get customItemDamageTypeFire => 'Fire';

  @override
  String get customItemDamageTypeLightning => 'Lightning';

  @override
  String get customItemDamageTypeCold => 'Cold';

  @override
  String get customItemDamageTypeForce => 'Force';

  @override
  String get customItemDamageTypeNecrotic => 'Necrotic';

  @override
  String get customItemDamageTypePoison => 'Poison';

  @override
  String get customItemDamageTypePsychic => 'Psychic';

  @override
  String get customItemDamageTypeRadiant => 'Radiant';

  @override
  String get customItemDamageTypeThunder => 'Thunder';

  @override
  String get customItemWeaponCategorySectionLabel => 'Weapon category';

  @override
  String get customItemWeaponCategoryCommon => 'Simple';

  @override
  String get customItemWeaponCategoryMartial => 'Martial';

  @override
  String get customItemWeaponCategoryHint =>
      'Not set: weapon proficiency will not be evaluated.';

  @override
  String get customItemWeaponRangeSectionLabel => 'Range';

  @override
  String get customItemWeaponRangeMelee => 'Melee';

  @override
  String get customItemWeaponRangeRanged => 'Ranged';

  @override
  String get customItemWeaponRangeHint =>
      'Not set: treated as a melee weapon (Strength).';

  @override
  String get customItemAdvancedTitle => 'Advanced options';

  @override
  String get customItemMagicBonusSectionLabel => 'Magic bonus';

  @override
  String get customItemMagicBonusNone => 'None';

  @override
  String get customItemWeightSectionLabel => 'Weight (kg per unit)';

  @override
  String get customItemWeightHint => 'E.g. 1.5';

  @override
  String get customItemWeightError =>
      'Enter a weight between 0 and 9,999.99 kg.';

  @override
  String customItemNameTooLongError(int max) {
    return '$max characters at most.';
  }

  @override
  String get customItemRequiresAttunementLabel => 'Requires attunement';

  @override
  String get customItemAttuneNowLabel => 'Attune now';

  @override
  String customItemAttunementCapCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You already have $count attuned items. This item will be created unattuned; you can attune it later.',
      one: 'You already have 1 attuned item. This item will be created unattuned; you can attune it later.',
    );
    return '$_temp0';
  }

  @override
  String customItemMissingLine(String fields) {
    return 'Missing: $fields';
  }

  @override
  String get customItemMissingName => 'name';

  @override
  String get customItemMissingDamageType => 'damage type';

  @override
  String magicBonusBadgeSemantics(int bonus) {
    return 'Magic bonus +$bonus';
  }

  @override
  String inventoryCardSubtitleWeaponWithType(String damageType, int quantity) {
    return 'Weapon · $damageType · x$quantity';
  }

  @override
  String inventoryCardSubtitleWeapon(int quantity) {
    return 'Weapon · x$quantity';
  }

  @override
  String get inventoryCardAttunementPendingSemantics =>
      'attunement required, item not attuned';

  @override
  String get itemInfoPanelTypeLabel => 'Type';

  @override
  String get itemInfoPanelMagicBonusLabel => 'Magic bonus';

  @override
  String get itemInfoPanelAttunementLabel => 'Attunement';

  @override
  String get itemInfoPanelAttunementRequiredValue => 'Required';

  @override
  String get itemInfoPanelAttunementAttunedValue => 'Required · attuned';

  @override
  String get itemInfoPanelAttunementPendingValue => 'Required · not attuned';

  @override
  String get itemInfoPanelMagicBonusInactiveLegend =>
      'Magic bonus inactive until the item is attuned.';

  @override
  String get itemInfoPanelWeaponCategoryLabel => 'Weapon category';

  @override
  String itemInfoPanelAttackValueWithMagic(String bonus, int magic) {
    return '$bonus (incl. +$magic magic)';
  }

  @override
  String get itemInfoPanelProficiencyUnknownLegend =>
      'Proficiency not evaluated: the weapon category is not set, so no proficiency bonus is added.';

  @override
  String get itemInfoPanelRangeUnspecifiedLegend =>
      'Range not specified: the Strength modifier is used.';

  @override
  String get characterEquippedWeaponsCardProficiencyUnknown =>
      'Proficiency not evaluated';

  @override
  String get customItemTypeArmorTitle => 'Armor';

  @override
  String get customItemTypeArmorSubtitle => 'Category, base AC, magic bonus';

  @override
  String get customItemTypeShieldTitle => 'Shield';

  @override
  String get customItemTypeShieldSubtitle => 'AC bonus, magic bonus';

  @override
  String get customItemTypeConsumableTitle => 'Consumable';

  @override
  String get customItemTypeConsumableSubtitle => 'Name, weight, quantity';

  @override
  String get customItemTypeTreasureTitle => 'Treasure';

  @override
  String get customItemTypeTreasureSubtitle => 'Name, weight, price';

  @override
  String get customItemArmorCategorySectionLabel => 'Armor category';

  @override
  String get customItemArmorCategoryLight => 'Light';

  @override
  String get customItemArmorCategoryMedium => 'Medium';

  @override
  String get customItemArmorCategoryHeavy => 'Heavy';

  @override
  String get customItemArmorClassSectionLabel => 'Base AC';

  @override
  String get customItemArmorClassHint => 'E.g. 14';

  @override
  String get customItemArmorClassLegend =>
      'Light 11-12, medium 12-15, heavy 14-18 (a guide only: you can enter another value).';

  @override
  String get customItemArmorClassError => 'Enter an AC between 1 and 30.';

  @override
  String customItemArmorDexLine(String value) {
    return 'Dexterity bonus: $value';
  }

  @override
  String get customItemArmorDexUnlimited => 'unlimited';

  @override
  String get customItemArmorDexCapped => 'capped at +2';

  @override
  String get customItemArmorDexNone => 'none';

  @override
  String get customItemShieldBonusSectionLabel => 'AC bonus';

  @override
  String get customItemShieldBonusHint => 'E.g. 2';

  @override
  String get customItemShieldBonusLegend => 'A standard shield gives +2 AC.';

  @override
  String get customItemShieldBonusError => 'Enter a bonus between 1 and 5.';

  @override
  String get customItemMissingArmorClass => 'base AC';

  @override
  String get customItemMissingShieldBonus => 'AC bonus';

  @override
  String inventoryCardSubtitleArmor(
    String category,
    int armorClass,
    int quantity,
  ) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'legere': 'Light armor',
      'intermediaire': 'Medium armor',
      'lourde': 'Heavy armor',
      'other': 'Armor',
    });
    return '$_temp0 · AC $armorClass · x$quantity';
  }

  @override
  String inventoryCardSubtitleShield(int bonus, int quantity) {
    return 'Shield · +$bonus AC · x$quantity';
  }

  @override
  String get itemInfoPanelShieldBonusLabel => 'AC bonus';

  @override
  String get itemInfoPanelArmorCategoryLabel => 'Armor category';

  @override
  String get customItemEditTitle => 'Edit item';

  @override
  String get customItemEnrichTitle => 'Enrich item';

  @override
  String get customItemSaveButton => 'Save';

  @override
  String get customItemUpdatedSnackbar => 'Item updated';

  @override
  String get itemActionSheetEditLabel => 'Edit';

  @override
  String get itemActionSheetEnrichLabel => 'Enrich';

  @override
  String get customItemKindChangeBlockedEquipped =>
      'Unequip the item before changing its type';

  @override
  String get customItemKindCurrentSemantics => 'Current type';

  @override
  String get updateBannerCompactMessage => 'New version';

  @override
  String get updateBannerCompactSemantics =>
      'New version available. Open the update page.';

  @override
  String get spellInfoPanelRitualLabel => 'Ritual';

  @override
  String get spellInfoPanelRitualValue => 'Yes · +10 min casting time';

  @override
  String get spellInfoPanelReactionTriggerLabel => 'Trigger';

  @override
  String get spellOptionInfoSheetReactionTriggerLabel => 'Trigger';

  @override
  String get groupTreasureItemSourceLabel => 'Source';

  @override
  String get groupTreasureItemSourceCatalog => 'Catalog';

  @override
  String get groupTreasureItemQuantityLabel => 'Quantity';

  @override
  String groupTreasureItemQuantityValue(int quantity) {
    return '×$quantity';
  }

  @override
  String get groupTreasureClaimButton => 'Claim';

  @override
  String groupTreasureClaimSheetTitle(String itemName) {
    return 'Claim $itemName';
  }

  @override
  String get groupTreasureClaimNoCharacterCaption =>
      'You need a character in this group to claim an item.';

  @override
  String get groupTreasureRemoveButton => 'Remove from loot';

  @override
  String groupTreasureRemoveConfirmTitle(String itemName) {
    return 'Remove $itemName from the loot?';
  }

  @override
  String groupTreasureRemoveConfirmBody(int quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other:
          'All $quantity copies disappear from the loot for the whole group.',
      one: 'The item disappears from the loot for the whole group.',
    );
    return '$_temp0 This can\'t be undone.';
  }

  @override
  String groupTreasureRemovedSnack(String itemName) {
    return '$itemName removed from the loot.';
  }

  @override
  String get groupTreasureUpdatedSnack => 'Item updated.';

  @override
  String groupTreasureQuantitySheetTitle(String itemName) {
    return 'Quantity of $itemName';
  }

  @override
  String get groupTreasureItemPriceSetLink => 'Set a price';

  @override
  String get groupTreasureItemPriceOverrideRemoveLink => 'Remove override';

  @override
  String get groupTreasureItemPriceOverrideRemovedSnack => 'Price reset.';

  @override
  String get groupTreasureStaleError =>
      'Another member just changed or claimed this item. Check and try again.';

  @override
  String get groupTreasureOfflineError =>
      'No connection: the loot wasn\'t changed. Try again once you\'re online.';

  @override
  String get groupTreasureOfflineBanner =>
      'No connection: the loot is read-only until you\'re back online.';

  @override
  String get groupTreasureDetailsLoadError => 'Couldn\'t load the description.';

  @override
  String get groupTreasureGameMasterBanner =>
      'As a GM without a character, you can manage the shared loot but not claim a share — only members with a character can.';

  @override
  String get groupTreasureCurrencySectionLabel => 'SHARED CURRENCY';

  @override
  String get groupTreasureSplitCurrencyButton => 'Move to my inventory';

  @override
  String get groupTreasureItemsSectionLabel => 'PENDING ITEMS';

  @override
  String get groupTreasureEmptyItems => 'No pending items.';

  @override
  String get groupTreasureLoadError =>
      'Couldn\'t load the shared loot. Try again.';

  @override
  String get groupTreasureSavedSnack => 'Loot updated.';

  @override
  String get groupTreasureWriteError => 'Couldn\'t update the loot. Try again.';

  @override
  String get groupTreasureClaimedItemSnack => 'Item added to your inventory.';

  @override
  String get groupTreasureClaimItemError =>
      'Couldn\'t claim this item. Try again.';

  @override
  String get groupTreasureCurrencyClaimedSnack => 'Currency collected.';

  @override
  String get groupTreasureCurrencyClaimFailed =>
      'Another member just changed the loot. Try again.';

  @override
  String groupTreasureCurrencyClaimPartial(String currencies) {
    return 'Loot changed in the meantime: $currencies not collected, the rest was added to your inventory.';
  }

  @override
  String get groupTreasureClaimCurrencySheetTitle => 'Claim currency';

  @override
  String get groupTreasureClaimCurrencyCancelButton => 'Cancel';

  @override
  String groupTreasureClaimCurrencyMaxHint(int max) {
    return '/ $max';
  }

  @override
  String get groupErrorStateRetryButton => 'Try again';

  @override
  String get groupListViewCharactersButtonLabel => 'View my characters';

  @override
  String get freeDiceRollButtonLabel => 'Roll a die';

  @override
  String get freeDiceRollSheetTitle => 'Roll a die';

  @override
  String get freeDiceRollSheetDiceTypeGroupLabel => 'Die type';

  @override
  String freeDiceRollSheetDieOptionLabel(int sides) {
    return '$sides-sided die';
  }

  @override
  String get freeDiceRollSheetCountGroupLabel => 'Number of dice';

  @override
  String get freeDiceRollSheetCountDecrementLabel => 'Decrease number of dice';

  @override
  String get freeDiceRollSheetCountIncrementLabel => 'Increase number of dice';

  @override
  String get freeDiceRollSheetD100CountNote => '1 roll (d100 = 2d10)';

  @override
  String get freeDiceRollSheetModifierGroupLabel => 'Modifier';

  @override
  String get freeDiceRollSheetModifierDecrementLabel => 'Decrease modifier';

  @override
  String get freeDiceRollSheetModifierIncrementLabel => 'Increase modifier';

  @override
  String get freeDiceRollSheetRollButton => 'Roll';

  @override
  String get damageRollSheetFloorNote => 'Damage never goes below 0.';

  @override
  String get hpAdjustmentSheetQuickAmountsLabel => 'Quick amounts';

  @override
  String hpAdjustmentSheetQuickAmountLabel(int amount) {
    return 'Amount $amount';
  }

  @override
  String get hpAdjustmentSheetPreviewEmpty => 'Enter an amount';

  @override
  String hpAdjustmentSheetPreviewHpBefore(int hp) {
    return '$hp HP';
  }

  @override
  String hpAdjustmentSheetPreviewHpAfter(int hp) {
    return '→ $hp HP';
  }

  @override
  String hpAdjustmentSheetPreviewTempLostFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the $count temporary HP go first',
      one: 'the temporary HP goes first',
    );
    return '$_temp0';
  }

  @override
  String hpAdjustmentSheetPreviewUnchanged(int hp) {
    return '$hp HP (unchanged)';
  }

  @override
  String hpAdjustmentSheetPreviewAlreadyMax(int hp) {
    return '$hp HP (already at maximum)';
  }

  @override
  String hpAdjustmentSheetPreviewTempAbsorbed(int absorbed, int from, int to) {
    String _temp0 = intl.Intl.pluralLogic(
      absorbed,
      locale: localeName,
      other: '$absorbed temporary HP absorbed',
      one: '1 temporary HP absorbed',
    );
    return '$_temp0 ($from → $to)';
  }

  @override
  String hpAdjustmentSheetPreviewMaxReached(int max) {
    return 'Maximum reached ($max)';
  }

  @override
  String hpAdjustmentSheetPreviewTempBefore(int temp) {
    return 'Temporary HP: $temp';
  }

  @override
  String hpAdjustmentSheetPreviewTempAfter(int temp) {
    return '→ $temp';
  }

  @override
  String hpAdjustmentSheetPreviewTempUnchanged(int temp) {
    return 'Temporary HP: $temp (unchanged)';
  }

  @override
  String get hpAdjustmentSheetPreviewTempNoStack =>
      'Temporary HP don\'t stack: you keep the higher total.';

  @override
  String hpAdjustmentSheetPreviewSemantics(int current, int next) {
    return 'Preview: $current hit points, will become $next';
  }

  @override
  String hpAdjustmentSheetPreviewTempSemantics(int current, int next) {
    return 'Preview: $current temporary hit points, will become $next';
  }

  @override
  String hpAdjustmentSheetPreviewSemanticsGeneric(String text) {
    return 'Preview: $text';
  }

  @override
  String freeDiceRollSheetRangeSuffix(int min, int max) {
    return ' — result between $min and $max';
  }

  @override
  String freeDiceRollSheetRangeSemantics(int min, int max) {
    return 'Result between $min and $max';
  }

  @override
  String get restSheetShortHelpText =>
      'Recharges the class features, feats and racial traits that recover on a short rest. You can spend hit dice to regain HP.';

  @override
  String get restSheetShortHelpTextWithoutHitDice =>
      'Recharges the class features, feats and racial traits that recover on a short rest.';

  @override
  String get restSheetShortHelpPactSuffix =>
      'Your pact magic slots are also recharged.';

  @override
  String characterEquippedWeaponsCardAttackRollSemantics(
    String name,
    String attackBonus,
  ) {
    return 'Attack roll: $name, $attackBonus';
  }

  @override
  String characterEquippedWeaponsCardDetailsTooltip(String name) {
    return 'Details: $name';
  }

  @override
  String get weaponAttackSheetAttackBonusLabel => 'Attack bonus';

  @override
  String weaponAttackSheetDetailStrength(String modifier) {
    return 'Strength $modifier';
  }

  @override
  String weaponAttackSheetDetailDexterity(String modifier) {
    return 'Dexterity $modifier';
  }

  @override
  String weaponAttackSheetDetailDexterityFinesse(String modifier) {
    return 'Dexterity $modifier (finesse)';
  }

  @override
  String weaponAttackSheetDetailDexterityMartialArts(String modifier) {
    return 'Dexterity $modifier (martial arts)';
  }

  @override
  String weaponAttackSheetDetailProficiency(String modifier) {
    return 'proficiency $modifier';
  }

  @override
  String weaponAttackSheetDetailMagic(String modifier) {
    return 'magic $modifier';
  }

  @override
  String weaponAttackSheetDetailInfusion(String name, String modifier) {
    return '$name $modifier';
  }

  @override
  String weaponAttackSheetDetailArchery(String modifier) {
    return 'Archery $modifier';
  }

  @override
  String weaponAttackSheetMagicSuspended(String bonus) {
    return 'Magic bonus $bonus inactive: attunement required';
  }

  @override
  String get weaponAttackSheetRemindersTitle => 'Keep in mind';

  @override
  String get weaponAttackSheetReminderHeavy =>
      'Heavy weapon: disadvantage for a Small creature.';

  @override
  String get weaponAttackSheetReminderHeavyLowStrength =>
      'Heavy weapon and Strength below 13: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderHeavyLowDexterity =>
      'Heavy weapon and Dexterity below 13: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderNonProficientShield =>
      'Shield without proficiency: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderNonProficientArmor =>
      'Armor without proficiency: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderPoisoned =>
      'Poisoned: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderProne =>
      'Prone: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderBlinded =>
      'Blinded: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderRestrained =>
      'Restrained: disadvantage on attack rolls.';

  @override
  String get weaponAttackSheetReminderFrightened =>
      'Frightened: disadvantage while the source of your fear is in sight.';

  @override
  String get weaponAttackSheetReminderBeyondRange =>
      'Beyond normal range: disadvantage.';

  @override
  String get weaponAttackSheetReminderEnemyNearby =>
      'An enemy within 5 feet who can see you and isn\'t incapacitated: disadvantage on ranged attacks (thrown included).';

  @override
  String get weaponAttackSheetCompareAc => 'Compare with the target\'s AC';

  @override
  String get weaponAttackSheetCriticalTitle => 'CRITICAL HIT';

  @override
  String get weaponAttackSheetCriticalBody =>
      'Hits automatically, whatever the AC.';

  @override
  String get weaponAttackSheetFumbleTitle => 'AUTOMATIC MISS';

  @override
  String get weaponAttackSheetFumbleBody =>
      'The attack misses, whatever the AC.';

  @override
  String weaponAttackSheetSemanticsResult(
    int kept,
    String modifier,
    int total,
  ) {
    return 'Attack: d20 $kept, $modifier, total $total';
  }

  @override
  String get weaponAttackSheetSemanticsCompare =>
      'compare with the target\'s AC';

  @override
  String get weaponAttackSheetSemanticsCritical =>
      'critical hit, hits automatically';

  @override
  String get weaponAttackSheetSemanticsFumble => 'automatic miss';

  @override
  String get weaponAttackSheetDamageTitle => 'Damage';

  @override
  String get weaponAttackSheetTwoHandedTitle => 'Two-handed (melee)';

  @override
  String weaponAttackSheetTwoHandedSubtitle(String versatile, String base) {
    return '$versatile damage instead of $base';
  }

  @override
  String get weaponAttackSheetTwoHandedShield =>
      'Not possible: a shield is equipped.';

  @override
  String get weaponAttackSheetOffHandTitle => 'Bonus attack (off hand)';

  @override
  String get weaponAttackSheetOffHandSubtitle => 'No positive ability modifier';

  @override
  String get weaponAttackSheetOffHandTwoWeaponSubtitle =>
      'Two-Weapon Fighting: modifier kept';

  @override
  String get weaponAttackSheetCriticalToggleTitle =>
      'Critical: damage dice doubled';

  @override
  String get weaponAttackSheetCriticalToggleAuto =>
      'Turned on by the natural 20';

  @override
  String get weaponAttackSheetCriticalToggleManual =>
      'For a critical on 19-20, a paralyzed or unconscious target within 5 feet…';

  @override
  String weaponAttackSheetDiceDoubled(String formula) {
    return '$formula (dice doubled)';
  }

  @override
  String weaponAttackSheetFixedDamage(String formula) {
    return '$formula (fixed, no dice to roll)';
  }

  @override
  String get weaponAttackSheetFixedNotDoubled =>
      'Fixed damage: not doubled on a critical.';

  @override
  String get weaponAttackSheetExtraBonusNote =>
      'Bonuses not included (Sneak Attack, Divine Smite, Rage…): add them yourself.';

  @override
  String get weaponAttackSheetExtraBonusCriticalNote =>
      'On a critical, their dice are doubled too.';

  @override
  String get weaponAttackSheetNetNote =>
      'No damage roll. On a hit, a Large or smaller creature is restrained.';

  @override
  String get weaponAttackSheetCriticalDamageButton => 'Critical damage';

  @override
  String weaponAttackSheetDamageSheetTitle(String weapon) {
    return 'Damage — $weapon';
  }

  @override
  String weaponAttackSheetCriticalDamageSheetTitle(String weapon) {
    return 'Critical damage — $weapon';
  }

  @override
  String attunementPrerequisiteLabel(String prerequisite) {
    return 'Attunement: $prerequisite';
  }

  @override
  String get attunementRequiredLabel => 'Requires attunement';

  @override
  String get attunementGmCheckSuffix => ' · check with your GM';

  @override
  String attunementPrerequisiteJoin(String first, String second) {
    return '$first or $second';
  }

  @override
  String get attunementPrerequisiteSpellcaster => 'spellcaster';

  @override
  String attunementPrerequisiteAttunedToItem(String item) {
    return 'attunement to the item $item';
  }

  @override
  String get attunementPrerequisiteSomeClass => 'a specific class';

  @override
  String get attunementPrerequisiteSomeSpecies => 'a specific species';

  @override
  String get attunementPrerequisiteSomeItem => 'a specific item';

  @override
  String get attunementPrerequisiteAlignment => 'a specific alignment';

  @override
  String get attunementPrerequisiteOther => 'a special condition';

  @override
  String get attunementBlockedDuplicateMessage =>
      'You are already attuned to another copy of this item.';

  @override
  String attunementBlockedPrerequisiteMessage(String prerequisite) {
    return 'Requirement not met: $prerequisite.';
  }

  @override
  String attunementBlockedCapMessage(int count, int cap) {
    return 'You are attuned to $count of $cap items. End an attunement to free a slot.';
  }

  @override
  String attunementGmCheckWarning(String prerequisite) {
    return 'Check this requirement with your GM: $prerequisite.';
  }

  @override
  String attunementSameNameWarning(String name) {
    return 'You are already attuned to an item named \"$name\". Check with your GM that it is a different item.';
  }

  @override
  String get attunementDuringRestLabel => 'Attune during a rest';

  @override
  String get attunementAlreadyAttunedTrailing => 'Already attuned';

  @override
  String get attunementRequirementNotMetTrailing => 'Requirement not met';

  @override
  String get attunementEndLabel => 'End attunement';

  @override
  String attunementEndedMessage(String name) {
    return 'Attunement to $name ended.';
  }

  @override
  String attunementEndedAnnouncement(String name) {
    return 'Attunement to $name ended. Undo button available.';
  }

  @override
  String attunementInvalidBanner(String prerequisite) {
    return 'Invalid attunement: the requirement \"$prerequisite\" is no longer met. The item\'s bonuses are suspended; end the attunement to free the slot.';
  }

  @override
  String get attunementRemoveEndsNotice =>
      'Your attunement to this item will end.';

  @override
  String attunementItemAttunedMessage(String name) {
    return 'Attuned to $name.';
  }

  @override
  String get attunementInvalidCardSemantics =>
      'invalid attunement, bonuses suspended';

  @override
  String get attunementInvalidCardLabel =>
      'Invalid attunement · bonuses suspended';

  @override
  String get attunementInvalidPill => 'INVALID';

  @override
  String attunementSummarySemantics(int count, int cap, int invalid) {
    String _temp0 = intl.Intl.pluralLogic(
      invalid,
      locale: localeName,
      other: 'Attuned items: $count of $cap, $invalid invalid',
      one: 'Attuned items: $count of $cap, 1 invalid',
      zero: 'Attuned items: $count of $cap',
    );
    return '$_temp0';
  }

  @override
  String attunementInvalidSummaryBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count attunements are no longer valid: their bonuses are suspended.',
      one: 'One attunement is no longer valid: its bonuses are suspended.',
    );
    return '$_temp0';
  }

  @override
  String get attunementInvalidViewItem => 'View item';

  @override
  String get restSheetAttunementTitle => 'ATTUNEMENT';

  @override
  String restSheetAttunementCount(int count, int cap) {
    return 'Attuned items: $count / $cap';
  }

  @override
  String get restSheetAttunementHelp =>
      'Spend this rest in contact with an item to attune to it. One item per rest.';

  @override
  String get restSheetAttunementNoItem => 'No item';

  @override
  String get restSheetAttunementUnavailableTitle =>
      'Unavailable during this rest:';

  @override
  String restSheetAttunementCapReached(int count, int cap) {
    return 'Limit reached ($count / $cap). End an attunement from the item\'s actions to free a slot.';
  }

  @override
  String characterDeathConfirmationTitle(String name) {
    return 'Mark $name as dead?';
  }

  @override
  String characterDeathConfirmationBody(int count, String items) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Their attunements to $count items ($items) will end.',
      one: 'Their attunement to $items will end.',
    );
    return '$_temp0';
  }

  @override
  String characterDeathConfirmationBodyWithoutNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Their $count attunements will end.',
      one: 'Their attunement will end.',
    );
    return '$_temp0';
  }

  @override
  String get infusionAttuneNowLabel => 'Attune now';

  @override
  String get infusionAttuneNowHelp =>
      'This infusion requires attunement. Otherwise, you can attune to it later during a rest.';

  @override
  String infusionManagementSheetAttunedItem(String item) {
    return '$item · attunement active';
  }

  @override
  String get infusionReplicaRequiresAttunementLabel =>
      'This replica requires attunement';

  @override
  String get characterInfusionAttunementNotConfigurableErrorMessage =>
      'Only a replicated magic item can require attunement.';

  @override
  String innateSpellCastAtLevelNote(int level) {
    return 'Cast as a level $level spell';
  }

  @override
  String innateSpellSlotRouteNote(int level) {
    return 'Can also be cast with a spell slot of level $level or higher';
  }

  @override
  String innateSpellSaveValueRacial(String ability, int dc) {
    return '$ability · DC $dc (innate spell)';
  }

  @override
  String get innateSpellAbilityPendingValue => 'Ability to choose';

  @override
  String get racialSpellcastingAbilityBannerMessage =>
      'Choose the spellcasting ability of your racial innate spells.';

  @override
  String get racialSpellcastingAbilityChooseButton => 'Choose';

  @override
  String get racialSpellcastingAbilitySheetTitle => 'Spellcasting ability';

  @override
  String get racialSpellcastingAbilitySheetSubtitle =>
      'Used for the save DC and attack of your racial innate spells.';

  @override
  String get racialSpellcastingAbilityConfirmButton => 'Confirm';

  @override
  String get racialSpellcastingAbilityCancelButton => 'Cancel';

  @override
  String get racialSpellcastingAbilityInt => 'Intelligence';

  @override
  String get racialSpellcastingAbilityWis => 'Wisdom';

  @override
  String get racialSpellcastingAbilityCha => 'Charisma';

  @override
  String get racialSpellcastingAbilitySavedMessage =>
      'Spellcasting ability saved.';

  @override
  String get racialSpellcastingAbilityErrorMessage =>
      'Couldn\'t save the spellcasting ability. Try again.';

  @override
  String get racialSpellcastingAbilityUnavailableMessage =>
      'This choice isn\'t available on the server yet. Try again later.';

  @override
  String get lineageStepSpellcastingAbilityTitle =>
      'Spellcasting ability for innate spells';

  @override
  String levelUpScreenRacialInnateSpellCastAtLevelSubtitle(
    String spell,
    int level,
  ) {
    return '$spell (cast as a level $level spell)';
  }

  @override
  String get groupNoteEntryActionSheetTitle => 'Note';

  @override
  String get abandonCreationTitle => 'Discard this draft?';

  @override
  String get abandonCreationMessage =>
      'The choices already made in this draft will be lost. This cannot be undone.';

  @override
  String get abandonEditTitle => 'Discard changes?';

  @override
  String get abandonEditMessage =>
      'The character stays as it was: nothing you changed in this wizard will be saved.';

  @override
  String get abandonCreationContinueButton => 'Continue';

  @override
  String get abandonCreationDiscardButton => 'Discard';

  @override
  String combatBannerTitle(int round) {
    return 'Combat in progress · round $round';
  }

  @override
  String combatBannerTurn(String name) {
    return '$name\'s turn · Open combat';
  }

  @override
  String get combatBannerNoTurn => 'No active turn · Open combat';

  @override
  String get combatBannerAwaitingMaster => 'Waiting for the GM';

  @override
  String combatBannerOffline(String time) {
    return 'Offline · state as of $time';
  }

  @override
  String get combatScreenTitle => 'Combat';

  @override
  String combatRound(int round) {
    return 'Round $round';
  }

  @override
  String combatTurnOf(String name) {
    return '$name\'s turn';
  }

  @override
  String get combatNoActiveTurn => 'No active turn';

  @override
  String combatInitiativeProgress(int done, int total) {
    return 'initiatives $done/$total';
  }

  @override
  String get combatCurrentTurnLabel => 'Current turn';

  @override
  String get combatInitiativeToEnter => 'Initiative to enter';

  @override
  String get combatFillInitiative => 'Enter';

  @override
  String get combatBadgePc => 'PC';

  @override
  String get combatBadgeNpc => 'NPC';

  @override
  String get combatYouTag => 'You';

  @override
  String get combatStatusWaiting => 'On hold';

  @override
  String get combatStatusRemoved => 'Removed';

  @override
  String combatRemovedSection(int count) {
    return 'Removed ($count)';
  }

  @override
  String get combatMenuEditInitiative => 'Edit initiative';

  @override
  String get combatMenuEditMine => 'Change my initiative';

  @override
  String get combatMenuRemove => 'Remove from combat';

  @override
  String get combatMenuSetWaiting => 'Put on hold';

  @override
  String get combatMenuSetActive => 'Make active again';

  @override
  String get combatMenuWaitingLegend =>
      'A house rule, not a Player\'s Handbook rule.';

  @override
  String combatRemoveConfirmTitle(String name) {
    return 'Remove $name from combat?';
  }

  @override
  String get combatRemoveConfirmBody =>
      'It cannot be added back to this combat.';

  @override
  String get combatRemoveConfirmAction => 'Remove';

  @override
  String get combatReorderMode => 'Reorder ties';

  @override
  String get combatReorderDone => 'Done';

  @override
  String combatMoveUp(String name) {
    return 'Move $name up';
  }

  @override
  String combatMoveDown(String name) {
    return 'Move $name down';
  }

  @override
  String get combatReorderLimit => 'Tie limit';

  @override
  String get combatJumpToTurn => 'Show current turn';

  @override
  String get combatNextTurn => 'Next turn';

  @override
  String get combatAddMonster => 'Add a monster';

  @override
  String get combatEnd => 'End combat';

  @override
  String get combatEndConfirmTitle => 'End combat?';

  @override
  String combatEndConfirmBody(int round) {
    return 'The combat disappears for all players. Round reached: $round.';
  }

  @override
  String get combatStart => 'Start a combat';

  @override
  String get combatStartUnavailableOffline => 'Unavailable offline';

  @override
  String get combatStartAlreadyActive => 'A combat is already in progress.';

  @override
  String get combatNoMasterExplain => 'No combat without a GM in the app.';

  @override
  String get combatNoMasterSettings => 'Group settings';

  @override
  String combatInitiativeSheetTitle(String name) {
    return '$name\'s initiative';
  }

  @override
  String get combatInitiativeField => 'Initiative';

  @override
  String get combatInitiativeRangeError => 'Enter -20 to 60';

  @override
  String get combatInitiativeDecrease => 'Decrease initiative';

  @override
  String get combatInitiativeIncrease => 'Increase initiative';

  @override
  String combatDexHelp(String mod) {
    return 'Dexterity modifier: $mod (excluding feat and feature bonuses)';
  }

  @override
  String get combatRollD20 => 'Roll a d20';

  @override
  String combatUseRoll(int total) {
    return 'Use $total';
  }

  @override
  String combatRollUsedAnnounce(int total) {
    return 'Result used: $total';
  }

  @override
  String get combatSave => 'Save';

  @override
  String get combatCancel => 'Cancel';

  @override
  String get combatMonsterName => 'Name';

  @override
  String get combatMonsterQuantity => 'Quantity ×N';

  @override
  String get combatQuantityDecrease => 'Decrease quantity';

  @override
  String get combatQuantityIncrease => 'Increase quantity';

  @override
  String combatMonsterPreview(String names) {
    return 'Will be added: $names';
  }

  @override
  String combatMonsterPreviewMany(String first, String last, int count) {
    return '$first … $last ($count monsters)';
  }

  @override
  String get combatAdd => 'Add';

  @override
  String get combatAddAndContinue => 'Add and continue';

  @override
  String combatAddedAnnounce(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count added',
      one: '1 added',
    );
    return '$_temp0';
  }

  @override
  String get combatEmptyMasterTitle => 'The combat has started';

  @override
  String get combatEmptyMasterBody =>
      'Add monsters and wait for the initiatives.';

  @override
  String get combatEmptyPlayer => 'The GM is setting up the combat.';

  @override
  String get combatLoading => 'Loading combat';

  @override
  String get combatLoadError => 'Could not load the combat.';

  @override
  String combatOfflineBanner(String time) {
    return 'Offline · last known state at $time. Read-only.';
  }

  @override
  String get combatAwaitingMasterBody =>
      'Waiting for the GM. Only the GM can end the combat.';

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
    return 'Combat ended · $_temp0 · $_temp1';
  }

  @override
  String get combatBackToGroup => 'Back to the group';

  @override
  String combatAnnounceTurn(int round, String name) {
    return 'Round $round. $name\'s turn.';
  }

  @override
  String get combatAnnounceYourTurn => 'It\'s your turn.';

  @override
  String get combatAnnounceEnded => 'The combat has ended.';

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
    return '$name, $kind, initiative to enter';
  }

  @override
  String get combatKebabLabel => 'Combat actions';

  @override
  String combatRowMenuLabel(String name) {
    return 'Actions for $name';
  }

  @override
  String get combatPlayerRemoved =>
      'The GM removed you from this combat. You cannot rejoin it.';

  @override
  String get combatLeaveBlocked =>
      'You cannot leave the group during a combat. End the combat first.';

  @override
  String get combatFailureGeneric => 'Action failed. Try again.';

  @override
  String get combatFailureNoActive => 'No active combat.';

  @override
  String get combatFailureNotFound =>
      'This combat no longer exists or is no longer accessible.';

  @override
  String get combatFailureNetwork => 'Unstable connection. Try again.';

  @override
  String get combatFailureNotOwner => 'Only the GM can do that.';

  @override
  String get combatFailureGmAbsent =>
      'The GM is no longer in the group: read-only.';

  @override
  String get combatFailureNpcLimitCall => '20 monsters at most at a time.';

  @override
  String get combatFailureNpcLimitCombat => '60 monsters at most per combat.';

  @override
  String get combatFailureInvalidName => 'Invalid name (1 to 80 characters).';

  @override
  String get combatFailureNotActive => 'This combat has already ended.';

  @override
  String get combatFailureParticipantRemoved =>
      'This participant was removed from the combat.';

  @override
  String get combatFillMine => 'Enter my initiative';

  @override
  String get combatFailureNoCharacter =>
      'Pick a character in this group to enter your initiative.';

  @override
  String combatSheetBannerOffline(int round, String time) {
    return 'Combat in progress · round $round · state as of $time';
  }

  @override
  String combatSheetBannerSemantics(int round) {
    return 'Combat in progress, round $round. Open the combat.';
  }

  @override
  String combatSheetBannerSemanticsOffline(int round, String time) {
    return 'Combat in progress, round $round, state as of $time. Open the combat.';
  }

  @override
  String get combatGrimoireSource => 'Run from Grimoire';

  @override
  String get combatGrimoireLeaderInfo =>
      'You\'re running this combat from Grimoire. Here, you follow it like the players.';

  @override
  String get combatShout => 'Combat!';

  @override
  String get combatPreparingStatus => 'Getting ready';

  @override
  String get combatPreparingHint =>
      'The initiative order will appear on the first turn.';

  @override
  String get combatBannerPreparing => 'Combat getting ready';

  @override
  String get combatBannerOpen => 'Open combat';

  @override
  String get combatBannerSendInitiative => 'Send your initiative · Open combat';

  @override
  String get combatBannerInitiativeSent => 'Initiative sent · Open combat';

  @override
  String get combatSheetBannerInitiativeRequested =>
      'Combat! Send your initiative';

  @override
  String get combatSheetBannerPreparingSemantics =>
      'Combat getting ready. Open combat.';

  @override
  String get combatSheetBannerInitiativeRequestedSemantics =>
      'Combat! Send your initiative. Open combat.';

  @override
  String get combatInitiativeRequestTitle =>
      'The GM is asking for your initiative';

  @override
  String combatInitiativeRequestFor(String name) {
    return 'For $name';
  }

  @override
  String get combatSendInitiative => 'Send my initiative';

  @override
  String get combatSendToGm => 'Send to GM';

  @override
  String get combatSendHint => 'Once received, only the GM can change it.';

  @override
  String combatInitiativeSent(int value) {
    return '$value · sent to the GM';
  }

  @override
  String get combatInitiativeAwaitingReceipt =>
      'Waiting for the GM to confirm…';

  @override
  String combatInitiativeReceived(int value) {
    return '$value · received by the GM';
  }

  @override
  String get combatInitiativeKnownByGm => 'The GM has your initiative';

  @override
  String get combatInitiativeMayAdjust =>
      'The GM may adjust it: the final value will show on the first turn.';

  @override
  String get combatInitiativeNotReceived =>
      'The GM didn\'t get your initiative. Send it again.';

  @override
  String get combatInitiativeRequestedAgain =>
      'The GM is asking for your initiative again.';

  @override
  String get combatInitiativeSentLabel => 'Sent to the GM';

  @override
  String combatInitiativeCorrected(int sent) {
    return 'Adjusted by the GM (you sent $sent)';
  }

  @override
  String get combatUnavailableGmOffline =>
      'Unavailable while the GM is offline.';

  @override
  String combatSendRateLimited(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String get combatSendFailed => 'Couldn\'t send. Try again.';

  @override
  String get combatNotMemberAnymore => 'You\'re no longer in this group.';

  @override
  String get combatBadgeDead => 'Dead';

  @override
  String get combatTurnSkipped => 'Turn skipped';

  @override
  String get combatRowDeadSemantics => 'dead, turn skipped';

  @override
  String get combatRemovedByGm => 'The GM removed you from this combat.';

  @override
  String get combatYourTurn => 'Your turn';

  @override
  String combatBannerYourTurn(int round) {
    return 'Your turn · round $round';
  }

  @override
  String combatSheetBannerYourTurnSemantics(int round) {
    return 'Your turn, round $round. Open combat.';
  }

  @override
  String get combatCalloutInitiativeTitle => 'Initiative requested';

  @override
  String combatCalloutSendInitiative(String group) {
    return '$group · Send your initiative';
  }

  @override
  String combatCalloutOpen(String group) {
    return '$group · Open combat';
  }

  @override
  String combatCalloutYourTurnBody(String group, int round) {
    return '$group · round $round · Open combat';
  }

  @override
  String get combatCalloutClose => 'Close';

  @override
  String combatGmOfflineBanner(String time) {
    return 'The GM seems to be offline. Last update at $time; the combat will resume when they\'re back.';
  }

  @override
  String combatBannerGmOffline(String time) {
    return 'GM offline · as of $time';
  }

  @override
  String combatSheetBannerGmOffline(String time) {
    return 'Combat · GM offline (as of $time)';
  }

  @override
  String combatSheetBannerGmOfflineSemantics(String time) {
    return 'Combat in progress, GM offline, as of $time. Open combat.';
  }

  @override
  String get combatInterruptedTitle => 'No news from the GM';

  @override
  String combatInterruptedBody(String time) {
    return 'Last update at $time. The combat will show up here again if it resumes.';
  }

  @override
  String get combatConnecting => 'Connecting to the combat…';

  @override
  String get combatNoneTitle => 'No combat in progress';

  @override
  String get combatNoneBody =>
      'The combat may be over, or the GM isn\'t connected. It will show up here as soon as it resumes.';

  @override
  String get combatGroupNotAccessible => 'This group is no longer available.';

  @override
  String get combatEndedTitle => 'Combat over';

  @override
  String get combatEndedBeforeOrder =>
      'The combat ended before the order was revealed.';

  @override
  String combatAnnounceStart(String group) {
    return 'Combat! The GM starts a combat in $group.';
  }

  @override
  String get combatAnnounceInitiativeRequested =>
      'The GM is asking for your initiative.';

  @override
  String combatAnnounceInitiativeSent(int value) {
    return 'Initiative $value sent to the GM.';
  }

  @override
  String get combatAnnounceInitiativeReceived =>
      'The GM received your initiative.';

  @override
  String combatAnnounceInitiativeCorrected(int value) {
    return 'The GM set it to $value.';
  }

  @override
  String get combatAnnounceOrderRevealed => 'The initiative order is revealed.';

  @override
  String get combatAnnounceGmOffline =>
      'The GM seems to be offline. The last view stays on screen.';

  @override
  String get combatAnnounceGmBack => 'The GM is back.';

  @override
  String get combatStartBlockedByGrimoire =>
      'A combat is being run from Grimoire.';

  @override
  String get combatBackHome => 'Back to home';
}
