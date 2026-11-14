import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ko.dart';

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
    Locale('id'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Gauge R&R'**
  String get appTitle;

  /// No description provided for @brandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Attribute Gauge R&R inspection system'**
  String get brandSubtitle;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get actionOk;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your employee code and password.'**
  String get loginSubtitle;

  /// No description provided for @employeeCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee code'**
  String get employeeCodeLabel;

  /// No description provided for @employeeCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Example: EMP-0001'**
  String get employeeCodePlaceholder;

  /// No description provided for @employeeCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Employee code is required.'**
  String get employeeCodeRequired;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordPlaceholder;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @signInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInAction;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @registerAction.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerAction;

  /// No description provided for @viewComponentsAction.
  ///
  /// In en, this message translates to:
  /// **'View UI components'**
  String get viewComponentsAction;

  /// No description provided for @settingsAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsAction;

  /// No description provided for @registerPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerPageTitle;

  /// No description provided for @registerHeadline.
  ///
  /// In en, this message translates to:
  /// **'Create an inspector account'**
  String get registerHeadline;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Registration always creates a pending inspector account.'**
  String get registerSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Name as recorded by the company'**
  String get fullNamePlaceholder;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required.'**
  String get fullNameRequired;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get confirmPasswordPlaceholder;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Password confirmation does not match.'**
  String get passwordMismatch;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the current password, then set a new one.'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordForcedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password change required'**
  String get changePasswordForcedTitle;

  /// No description provided for @changePasswordForcedMessage.
  ///
  /// In en, this message translates to:
  /// **'This account still uses a temporary password. Set a new password to continue.'**
  String get changePasswordForcedMessage;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @currentPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter the current password'**
  String get currentPasswordPlaceholder;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Current password is required.'**
  String get currentPasswordRequired;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get newPasswordPlaceholder;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordMinLength;

  /// No description provided for @passwordSameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'The new password must differ from the current password.'**
  String get passwordSameAsCurrent;

  /// No description provided for @changePasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordAction;

  /// No description provided for @passwordChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChangedTitle;

  /// No description provided for @passwordChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed.'**
  String get passwordChangedMessage;

  /// No description provided for @submitRegistrationAction.
  ///
  /// In en, this message translates to:
  /// **'Submit registration'**
  String get submitRegistrationAction;

  /// No description provided for @registrationSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Request received'**
  String get registrationSuccessTitle;

  /// No description provided for @registrationSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Thank you. If the submitted details are eligible, an administrator will review them. Please contact your administrator for further information.'**
  String get registrationSuccessMessage;

  /// No description provided for @dashboardWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get dashboardWelcome;

  /// No description provided for @dashboardLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get dashboardLogout;

  /// No description provided for @dashboardSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection summary'**
  String get dashboardSummaryTitle;

  /// No description provided for @dashboardSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'Evaluation metrics, inspection sessions, and reports will appear here once their API contracts are available. All calculations remain on the Laravel backend.'**
  String get dashboardSummaryBody;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get unknownUser;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get unknownValue;

  /// No description provided for @roleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized role'**
  String get roleUnknown;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleInspector.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get roleInspector;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @verdictGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get verdictGood;

  /// No description provided for @verdictDefect.
  ///
  /// In en, this message translates to:
  /// **'Defect'**
  String get verdictDefect;

  /// No description provided for @settingsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsPageTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the application interface language.'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecuritySection;

  /// No description provided for @settingsChangePasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Confirm the current password, then set a new one.'**
  String get settingsChangePasswordDescription;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English (US)'**
  String get languageEnglish;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @componentsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'UI components'**
  String get componentsPageTitle;

  /// No description provided for @componentsButtonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get componentsButtonsTitle;

  /// No description provided for @componentsButtonsDescription.
  ///
  /// In en, this message translates to:
  /// **'Base usage, variants, loading state, and disabled state.'**
  String get componentsButtonsDescription;

  /// No description provided for @componentsPrimaryAction.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get componentsPrimaryAction;

  /// No description provided for @componentsTonalVariant.
  ///
  /// In en, this message translates to:
  /// **'Tonal variant'**
  String get componentsTonalVariant;

  /// No description provided for @componentsOutlineVariant.
  ///
  /// In en, this message translates to:
  /// **'Outline variant'**
  String get componentsOutlineVariant;

  /// No description provided for @componentsTextVariant.
  ///
  /// In en, this message translates to:
  /// **'Text variant'**
  String get componentsTextVariant;

  /// No description provided for @componentsLoadingIdle.
  ///
  /// In en, this message translates to:
  /// **'Try the loading state'**
  String get componentsLoadingIdle;

  /// No description provided for @componentsLoadingBusy.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get componentsLoadingBusy;

  /// No description provided for @componentsDisabledAction.
  ///
  /// In en, this message translates to:
  /// **'Disabled without handler'**
  String get componentsDisabledAction;

  /// No description provided for @componentsInputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Text inputs'**
  String get componentsInputsTitle;

  /// No description provided for @componentsInputsDescription.
  ///
  /// In en, this message translates to:
  /// **'Label, helper, error, password, and disabled states.'**
  String get componentsInputsDescription;

  /// No description provided for @componentsHelperText.
  ///
  /// In en, this message translates to:
  /// **'Demo only, nothing is sent to the API.'**
  String get componentsHelperText;

  /// No description provided for @componentsErrorFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Input with error'**
  String get componentsErrorFieldLabel;

  /// No description provided for @componentsErrorFieldPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Try typing something'**
  String get componentsErrorFieldPlaceholder;

  /// No description provided for @componentsErrorFieldMessage.
  ///
  /// In en, this message translates to:
  /// **'Example backend validation message.'**
  String get componentsErrorFieldMessage;

  /// No description provided for @componentsPasswordFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get componentsPasswordFieldLabel;

  /// No description provided for @componentsDisabledFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Disabled input'**
  String get componentsDisabledFieldLabel;

  /// No description provided for @componentsDisabledFieldValue.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get componentsDisabledFieldValue;

  /// No description provided for @componentsInteractionTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop and mobile interaction'**
  String get componentsInteractionTitle;

  /// No description provided for @componentsInteractionDescription.
  ///
  /// In en, this message translates to:
  /// **'Collapsible area to verify tap, click, and keyboard behavior.'**
  String get componentsInteractionDescription;

  /// No description provided for @componentsShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get componentsShowDetails;

  /// No description provided for @componentsHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get componentsHideDetails;

  /// No description provided for @componentsInteractionBody.
  ///
  /// In en, this message translates to:
  /// **'This content comes from real state, not a static animation. Use Tab to move focus and Enter to activate buttons.'**
  String get componentsInteractionBody;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this action.'**
  String get errorForbidden;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'The submitted data is not valid. Please review your input.'**
  String get errorValidation;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested data was not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'The request conflicts with the current data.'**
  String get errorConflict;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server response was not recognized. Contact an administrator if the problem continues.'**
  String get errorInvalidResponse;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorSessionRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The stored session could not be read. Please sign in again.'**
  String get errorSessionRestoreFailed;

  /// No description provided for @errorSessionStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'The session could not be saved on this device. Please try again.'**
  String get errorSessionStorageFailed;

  /// No description provided for @errorSessionClearFailed.
  ///
  /// In en, this message translates to:
  /// **'The local session could not be fully cleared. Close the app and sign in again.'**
  String get errorSessionClearFailed;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorUnauthenticated;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Employee code or password is incorrect.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountPending.
  ///
  /// In en, this message translates to:
  /// **'Your account is still waiting for administrator approval.'**
  String get errorAccountPending;

  /// No description provided for @errorAccountInactive.
  ///
  /// In en, this message translates to:
  /// **'Your account is inactive. Contact your administrator.'**
  String get errorAccountInactive;

  /// No description provided for @errorPasswordChangeRequired.
  ///
  /// In en, this message translates to:
  /// **'You must change your password before continuing.'**
  String get errorPasswordChangeRequired;

  /// No description provided for @errorMethodNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This request is not supported.'**
  String get errorMethodNotAllowed;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorHttpError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get errorHttpError;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'PT TKG TAEKWANG INDONESIA'**
  String get companyName;

  /// No description provided for @digitalGrrSystem.
  ///
  /// In en, this message translates to:
  /// **'Digital Gauge R&R System'**
  String get digitalGrrSystem;

  /// No description provided for @qualityControlPlatform.
  ///
  /// In en, this message translates to:
  /// **'QUALITY CONTROL PLATFORM'**
  String get qualityControlPlatform;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement you can trust.'**
  String get heroTitle;

  /// No description provided for @heroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Consistent, accurate, and audit-ready measurement system evaluation.'**
  String get heroSubtitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in using your company account.'**
  String get welcomeSubtitle;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Please contact your company\'s system administrator to reset your account password.'**
  String get forgotPasswordMessage;

  /// No description provided for @securityBadge.
  ///
  /// In en, this message translates to:
  /// **'Encrypted & protected internal access'**
  String get securityBadge;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @registerHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join the company quality inspection system.'**
  String get registerHeroSubtitle;

  /// No description provided for @evaluationPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Session evaluation'**
  String get evaluationPageTitle;

  /// No description provided for @evaluationAgreementTitle.
  ///
  /// In en, this message translates to:
  /// **'Session agreement'**
  String get evaluationAgreementTitle;

  /// No description provided for @evaluationBetweenAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement between participants'**
  String get evaluationBetweenAgreement;

  /// No description provided for @evaluationAllVsStandard.
  ///
  /// In en, this message translates to:
  /// **'Agreement with standard'**
  String get evaluationAllVsStandard;

  /// No description provided for @evaluationComparedSamples.
  ///
  /// In en, this message translates to:
  /// **'Compared samples'**
  String get evaluationComparedSamples;

  /// No description provided for @evaluationExcludedSamples.
  ///
  /// In en, this message translates to:
  /// **'Excluded samples'**
  String get evaluationExcludedSamples;

  /// No description provided for @evaluationParticipantsCompared.
  ///
  /// In en, this message translates to:
  /// **'Participants compared'**
  String get evaluationParticipantsCompared;

  /// No description provided for @evaluationNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get evaluationNotAvailable;

  /// No description provided for @evaluationAgreementUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Agreement requires at least two participants who completed the session and at least one comparable sample.'**
  String get evaluationAgreementUnavailableHint;

  /// No description provided for @evaluationSessionToken.
  ///
  /// In en, this message translates to:
  /// **'Session token'**
  String get evaluationSessionToken;

  /// No description provided for @evaluationSessionDate.
  ///
  /// In en, this message translates to:
  /// **'Session date'**
  String get evaluationSessionDate;

  /// No description provided for @evaluationSessionStatus.
  ///
  /// In en, this message translates to:
  /// **'Session status'**
  String get evaluationSessionStatus;

  /// No description provided for @evaluationSamplesCount.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get evaluationSamplesCount;

  /// No description provided for @evaluationParticipantsCount.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get evaluationParticipantsCount;

  /// No description provided for @evaluationParticipantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Participant evaluation metrics'**
  String get evaluationParticipantsTitle;

  /// No description provided for @evaluationParticipantName.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get evaluationParticipantName;

  /// No description provided for @evaluationEffectiveness.
  ///
  /// In en, this message translates to:
  /// **'Effectiveness'**
  String get evaluationEffectiveness;

  /// No description provided for @evaluationMissRate.
  ///
  /// In en, this message translates to:
  /// **'Miss rate'**
  String get evaluationMissRate;

  /// No description provided for @evaluationFalseAlarmRate.
  ///
  /// In en, this message translates to:
  /// **'False alarm rate'**
  String get evaluationFalseAlarmRate;

  /// No description provided for @evaluationStatusHint.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get evaluationStatusHint;

  /// No description provided for @statusIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get statusIncomplete;

  /// No description provided for @sessionStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get sessionStatusDraft;

  /// No description provided for @sessionStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get sessionStatusInProgress;

  /// No description provided for @sessionStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sessionStatusCompleted;

  /// No description provided for @sessionStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unrecognized status'**
  String get sessionStatusUnknown;

  /// No description provided for @dashboardActiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get dashboardActiveSessions;

  /// No description provided for @dashboardInspectionProgress.
  ///
  /// In en, this message translates to:
  /// **'Inspection progress'**
  String get dashboardInspectionProgress;

  /// No description provided for @dashboardLastEffectiveness.
  ///
  /// In en, this message translates to:
  /// **'Last effectiveness'**
  String get dashboardLastEffectiveness;

  /// No description provided for @dashboardQuickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start session'**
  String get dashboardQuickStart;

  /// No description provided for @dashboardSystemEffectiveness.
  ///
  /// In en, this message translates to:
  /// **'System effectiveness (All vs Standard)'**
  String get dashboardSystemEffectiveness;

  /// No description provided for @dashboardJudgementDistribution.
  ///
  /// In en, this message translates to:
  /// **'Judgement distribution'**
  String get dashboardJudgementDistribution;

  /// No description provided for @dashboardAgreementTrend.
  ///
  /// In en, this message translates to:
  /// **'Agreement trend'**
  String get dashboardAgreementTrend;

  /// No description provided for @dashboardAuditAttention.
  ///
  /// In en, this message translates to:
  /// **'Attention required'**
  String get dashboardAuditAttention;

  /// No description provided for @dashboardSystemHealth.
  ///
  /// In en, this message translates to:
  /// **'System health'**
  String get dashboardSystemHealth;

  /// No description provided for @dashboardPendingUsers.
  ///
  /// In en, this message translates to:
  /// **'Pending users'**
  String get dashboardPendingUsers;

  /// No description provided for @dashboardForceClose.
  ///
  /// In en, this message translates to:
  /// **'Force-close'**
  String get dashboardForceClose;

  /// No description provided for @judgementAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Acceptable'**
  String get judgementAcceptable;

  /// No description provided for @judgementMarginal.
  ///
  /// In en, this message translates to:
  /// **'Marginal'**
  String get judgementMarginal;

  /// No description provided for @judgementUnacceptable.
  ///
  /// In en, this message translates to:
  /// **'Unacceptable'**
  String get judgementUnacceptable;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @forceCloseConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to force-close this session? Unfinished participants will keep their stored answers but will not be evaluated.'**
  String get forceCloseConfirmMessage;

  /// No description provided for @dashboardCompletedSessions.
  ///
  /// In en, this message translates to:
  /// **'Completed sessions'**
  String get dashboardCompletedSessions;

  /// No description provided for @dashboardTotalSessions.
  ///
  /// In en, this message translates to:
  /// **'Total sessions'**
  String get dashboardTotalSessions;

  /// No description provided for @dashboardSamplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} samples'**
  String dashboardSamplesCount(int count);

  /// No description provided for @dashboardParticipantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} participants'**
  String dashboardParticipantsCount(int count);

  /// No description provided for @dashboardNoActiveSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No active sessions'**
  String get dashboardNoActiveSessionsTitle;

  /// No description provided for @dashboardNoActiveSessionsMessage.
  ///
  /// In en, this message translates to:
  /// **'There is no inspection session in progress right now.'**
  String get dashboardNoActiveSessionsMessage;

  /// No description provided for @dashboardNoCompletedSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed sessions'**
  String get dashboardNoCompletedSessionsTitle;

  /// No description provided for @dashboardNoCompletedSessionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Finished sessions will be listed here.'**
  String get dashboardNoCompletedSessionsMessage;

  /// No description provided for @dashboardNoSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get dashboardNoSessionsTitle;

  /// No description provided for @dashboardNoSessionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Inspection sessions assigned to you will appear here.'**
  String get dashboardNoSessionsMessage;

  /// No description provided for @dashboardRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get dashboardRefresh;

  /// No description provided for @dashboardLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load sessions'**
  String get dashboardLoadFailed;

  /// No description provided for @dashboardLoadingSessions.
  ///
  /// In en, this message translates to:
  /// **'Loading sessions…'**
  String get dashboardLoadingSessions;

  /// No description provided for @dashboardLoadingSessionsHint.
  ///
  /// In en, this message translates to:
  /// **'Fetching the latest inspection sessions from the server.'**
  String get dashboardLoadingSessionsHint;

  /// No description provided for @dashboardLoadingEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Loading evaluation…'**
  String get dashboardLoadingEvaluation;

  /// No description provided for @dashboardLoadingEvaluationHint.
  ///
  /// In en, this message translates to:
  /// **'The backend is computing the latest session agreement.'**
  String get dashboardLoadingEvaluationHint;

  /// No description provided for @dashboardLatestEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Latest evaluation'**
  String get dashboardLatestEvaluation;

  /// No description provided for @dashboardLatestEvaluationHint.
  ///
  /// In en, this message translates to:
  /// **'Values come from the backend for the most recent completed session.'**
  String get dashboardLatestEvaluationHint;

  /// No description provided for @dashboardOpenEvaluation.
  ///
  /// In en, this message translates to:
  /// **'Open evaluation'**
  String get dashboardOpenEvaluation;

  /// No description provided for @dashboardForceCloseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Session closed.'**
  String get dashboardForceCloseSuccess;

  /// No description provided for @featureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This feature is not available yet.'**
  String get featureComingSoon;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get navSessions;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @dashboardEyebrow.
  ///
  /// In en, this message translates to:
  /// **'OPERATIONAL OVERVIEW'**
  String get dashboardEyebrow;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track inspection sessions and measurement system agreement in one place.'**
  String get dashboardHeroSubtitle;

  /// No description provided for @dashboardMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get dashboardMoreActions;

  /// No description provided for @sessionsTabEyebrow.
  ///
  /// In en, this message translates to:
  /// **'INSPECTION SESSIONS'**
  String get sessionsTabEyebrow;

  /// No description provided for @sessionsTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection sessions'**
  String get sessionsTabTitle;

  /// No description provided for @sessionsTabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse sessions according to your role and status.'**
  String get sessionsTabSubtitle;

  /// No description provided for @sessionsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sessionsFilterAll;

  /// No description provided for @sessionsEmptyFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions with this status'**
  String get sessionsEmptyFilterTitle;

  /// No description provided for @sessionsEmptyFilterMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose another status or show every session.'**
  String get sessionsEmptyFilterMessage;

  /// No description provided for @settingsHeroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get settingsHeroEyebrow;

  /// No description provided for @settingsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the application interface language.'**
  String get settingsHeroSubtitle;

  /// No description provided for @chartAgreementStandardAxis.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get chartAgreementStandardAxis;

  /// No description provided for @chartAgreementBetweenAxis.
  ///
  /// In en, this message translates to:
  /// **'Between'**
  String get chartAgreementBetweenAxis;

  /// No description provided for @dashboardSessionComposition.
  ///
  /// In en, this message translates to:
  /// **'Session composition'**
  String get dashboardSessionComposition;

  /// No description provided for @dashboardSessionCompositionHint.
  ///
  /// In en, this message translates to:
  /// **'Counted from the session list returned by the backend.'**
  String get dashboardSessionCompositionHint;

  /// No description provided for @dashboardSessionTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get dashboardSessionTotal;

  /// No description provided for @navMasterData.
  ///
  /// In en, this message translates to:
  /// **'Master Data'**
  String get navMasterData;

  /// No description provided for @dashboardOpenMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get dashboardOpenMenu;

  /// No description provided for @sidebarMasterData.
  ///
  /// In en, this message translates to:
  /// **'Master data'**
  String get sidebarMasterData;

  /// No description provided for @sidebarGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get sidebarGeneral;

  /// No description provided for @masterDataEyebrow.
  ///
  /// In en, this message translates to:
  /// **'MASTER DATA'**
  String get masterDataEyebrow;

  /// No description provided for @masterDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Master data'**
  String get masterDataTitle;

  /// No description provided for @masterDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage plants, part types, teams and inspection samples.'**
  String get masterDataSubtitle;

  /// No description provided for @masterDataPlants.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get masterDataPlants;

  /// No description provided for @masterDataPartTypes.
  ///
  /// In en, this message translates to:
  /// **'Part types'**
  String get masterDataPartTypes;

  /// No description provided for @masterDataTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get masterDataTeams;

  /// No description provided for @masterDataSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get masterDataSamples;

  /// No description provided for @masterDataAddPlant.
  ///
  /// In en, this message translates to:
  /// **'Add plant'**
  String get masterDataAddPlant;

  /// No description provided for @masterDataAddPartType.
  ///
  /// In en, this message translates to:
  /// **'Add part type'**
  String get masterDataAddPartType;

  /// No description provided for @masterDataAddTeam.
  ///
  /// In en, this message translates to:
  /// **'Add team'**
  String get masterDataAddTeam;

  /// No description provided for @masterDataAddSample.
  ///
  /// In en, this message translates to:
  /// **'Add sample'**
  String get masterDataAddSample;

  /// No description provided for @masterDataEditPlant.
  ///
  /// In en, this message translates to:
  /// **'Edit plant'**
  String get masterDataEditPlant;

  /// No description provided for @masterDataEditPartType.
  ///
  /// In en, this message translates to:
  /// **'Edit part type'**
  String get masterDataEditPartType;

  /// No description provided for @masterDataEditTeam.
  ///
  /// In en, this message translates to:
  /// **'Edit team'**
  String get masterDataEditTeam;

  /// No description provided for @masterDataEditSample.
  ///
  /// In en, this message translates to:
  /// **'Edit sample'**
  String get masterDataEditSample;

  /// No description provided for @masterDataMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get masterDataMoreActions;

  /// No description provided for @masterDataEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get masterDataEditAction;

  /// No description provided for @masterDataHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'Answer key history'**
  String get masterDataHistoryAction;

  /// No description provided for @masterDataDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get masterDataDeleteAction;

  /// No description provided for @masterDataSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get masterDataSaveAction;

  /// No description provided for @masterDataSelectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get masterDataSelectAction;

  /// No description provided for @masterDataCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get masterDataCloseAction;

  /// No description provided for @masterDataClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get masterDataClearSearch;

  /// No description provided for @masterDataCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get masterDataCodeLabel;

  /// No description provided for @masterDataCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Example: PLT-01'**
  String get masterDataCodePlaceholder;

  /// No description provided for @masterDataNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get masterDataNameLabel;

  /// No description provided for @masterDataNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Master data name'**
  String get masterDataNamePlaceholder;

  /// No description provided for @masterDataActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get masterDataActiveLabel;

  /// No description provided for @masterDataActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Inactive records stay stored but are not offered for new data.'**
  String get masterDataActiveHint;

  /// No description provided for @masterDataPlantLabel.
  ///
  /// In en, this message translates to:
  /// **'Plant'**
  String get masterDataPlantLabel;

  /// No description provided for @masterDataPartTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Part type'**
  String get masterDataPartTypeLabel;

  /// No description provided for @masterDataAnswerKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer key'**
  String get masterDataAnswerKeyLabel;

  /// No description provided for @masterDataPlantFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Plant filter'**
  String get masterDataPlantFilterLabel;

  /// No description provided for @masterDataPartTypeFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Part type filter'**
  String get masterDataPartTypeFilterLabel;

  /// No description provided for @masterDataAllPlants.
  ///
  /// In en, this message translates to:
  /// **'All plants'**
  String get masterDataAllPlants;

  /// No description provided for @masterDataAllPartTypes.
  ///
  /// In en, this message translates to:
  /// **'All part types'**
  String get masterDataAllPartTypes;

  /// No description provided for @masterDataSelectPlant.
  ///
  /// In en, this message translates to:
  /// **'Select plant'**
  String get masterDataSelectPlant;

  /// No description provided for @masterDataSelectPartType.
  ///
  /// In en, this message translates to:
  /// **'Select part type'**
  String get masterDataSelectPartType;

  /// No description provided for @masterDataCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Code is required.'**
  String get masterDataCodeRequired;

  /// No description provided for @masterDataCodeTooLong.
  ///
  /// In en, this message translates to:
  /// **'Code must be {max} characters or fewer.'**
  String masterDataCodeTooLong(int max);

  /// No description provided for @masterDataNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get masterDataNameRequired;

  /// No description provided for @masterDataNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be {max} characters or fewer.'**
  String masterDataNameTooLong(int max);

  /// No description provided for @masterDataPlantRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a plant.'**
  String get masterDataPlantRequired;

  /// No description provided for @masterDataPartTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a part type.'**
  String get masterDataPartTypeRequired;

  /// No description provided for @masterDataAnswerKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Select an answer key.'**
  String get masterDataAnswerKeyRequired;

  /// No description provided for @masterDataNoPlantsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No plants yet. Add a plant first.'**
  String get masterDataNoPlantsAvailable;

  /// No description provided for @masterDataNoPartTypesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No part types yet. Add a part type first.'**
  String get masterDataNoPartTypesAvailable;

  /// No description provided for @masterDataLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading master data…'**
  String get masterDataLoading;

  /// No description provided for @masterDataLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Fetching the latest data from the server.'**
  String get masterDataLoadingHint;

  /// No description provided for @masterDataLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load master data'**
  String get masterDataLoadFailed;

  /// No description provided for @masterDataEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get masterDataEmptyTitle;

  /// No description provided for @masterDataEmptyPlants.
  ///
  /// In en, this message translates to:
  /// **'Add a plant to start managing master data.'**
  String get masterDataEmptyPlants;

  /// No description provided for @masterDataEmptyPartTypes.
  ///
  /// In en, this message translates to:
  /// **'Add a part type to group samples.'**
  String get masterDataEmptyPartTypes;

  /// No description provided for @masterDataEmptyTeams.
  ///
  /// In en, this message translates to:
  /// **'Add a team and link it to a plant.'**
  String get masterDataEmptyTeams;

  /// No description provided for @masterDataEmptySamples.
  ///
  /// In en, this message translates to:
  /// **'Add a sample together with its answer key.'**
  String get masterDataEmptySamples;

  /// No description provided for @masterDataSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search master data'**
  String get masterDataSearchHint;

  /// No description provided for @masterDataRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String masterDataRecordCount(int count);

  /// No description provided for @masterDataLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get masterDataLoadMore;

  /// No description provided for @masterDataSamplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} samples'**
  String masterDataSamplesCount(int count);

  /// No description provided for @masterDataTeamPlant.
  ///
  /// In en, this message translates to:
  /// **'Plant: {plant}'**
  String masterDataTeamPlant(String plant);

  /// No description provided for @masterDataSamplePartType.
  ///
  /// In en, this message translates to:
  /// **'Part type: {partType}'**
  String masterDataSamplePartType(String partType);

  /// No description provided for @masterDataSaved.
  ///
  /// In en, this message translates to:
  /// **'Master data saved.'**
  String get masterDataSaved;

  /// No description provided for @masterDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'Master data deleted.'**
  String get masterDataDeleted;

  /// No description provided for @masterDataDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete master data?'**
  String get masterDataDeleteTitle;

  /// No description provided for @masterDataDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. This action cannot be undone.'**
  String masterDataDeleteMessage(String name);

  /// No description provided for @masterDataKeyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer key history'**
  String get masterDataKeyHistoryTitle;

  /// No description provided for @masterDataLoadingHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading history…'**
  String get masterDataLoadingHistory;

  /// No description provided for @masterDataLoadingHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Fetching answer-key changes from the server.'**
  String get masterDataLoadingHistoryHint;

  /// No description provided for @masterDataKeyHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get masterDataKeyHistoryEmptyTitle;

  /// No description provided for @masterDataKeyHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Answer-key changes for this sample will appear here.'**
  String get masterDataKeyHistoryEmpty;

  /// No description provided for @masterDataKeyHistoryChangedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed by {name}'**
  String masterDataKeyHistoryChangedBy(String name);

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get actionSelect;

  /// No description provided for @sidebarAdministration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get sidebarAdministration;

  /// No description provided for @sidebarUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get sidebarUsers;

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get usersTitle;

  /// No description provided for @usersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage accounts, roles, statuses and teams.'**
  String get usersSubtitle;

  /// No description provided for @usersAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get usersAddAction;

  /// No description provided for @usersCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create user'**
  String get usersCreateTitle;

  /// No description provided for @usersEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit user'**
  String get usersEditTitle;

  /// No description provided for @usersEmployeeCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Employee code'**
  String get usersEmployeeCodeLabel;

  /// No description provided for @usersEmployeeCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Example: EMP-0001'**
  String get usersEmployeeCodePlaceholder;

  /// No description provided for @usersEmployeeCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Employee code is required.'**
  String get usersEmployeeCodeRequired;

  /// No description provided for @usersEmployeeCodeTooLong.
  ///
  /// In en, this message translates to:
  /// **'Employee code must be {max} characters or fewer.'**
  String usersEmployeeCodeTooLong(int max);

  /// No description provided for @usersNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get usersNameLabel;

  /// No description provided for @usersNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get usersNamePlaceholder;

  /// No description provided for @usersNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get usersNameRequired;

  /// No description provided for @usersNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be {max} characters or fewer.'**
  String usersNameTooLong(int max);

  /// No description provided for @usersRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get usersRoleLabel;

  /// No description provided for @usersRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'A role is required.'**
  String get usersRoleRequired;

  /// No description provided for @usersTeamLabel.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get usersTeamLabel;

  /// No description provided for @usersTeamRequired.
  ///
  /// In en, this message translates to:
  /// **'A team is required.'**
  String get usersTeamRequired;

  /// No description provided for @usersNoTeam.
  ///
  /// In en, this message translates to:
  /// **'No team'**
  String get usersNoTeam;

  /// No description provided for @usersNoTeamsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No teams yet. Add a team in Master Data first.'**
  String get usersNoTeamsAvailable;

  /// No description provided for @usersSelectTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Select team'**
  String get usersSelectTeamTitle;

  /// No description provided for @usersAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get usersAllStatuses;

  /// No description provided for @usersAllRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get usersAllRoles;

  /// No description provided for @usersFilterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get usersFilterStatus;

  /// No description provided for @usersFilterRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get usersFilterRole;

  /// No description provided for @usersLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading users...'**
  String get usersLoading;

  /// No description provided for @usersLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Fetching users from the server.'**
  String get usersLoadingHint;

  /// No description provided for @usersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load users.'**
  String get usersLoadFailed;

  /// No description provided for @usersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No users yet.'**
  String get usersEmptyTitle;

  /// No description provided for @usersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a user to start managing accounts.'**
  String get usersEmptyMessage;

  /// No description provided for @usersRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} users'**
  String usersRecordCount(int count);

  /// No description provided for @usersLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get usersLoadMore;

  /// No description provided for @usersMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get usersMoreActions;

  /// No description provided for @usersEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get usersEditAction;

  /// No description provided for @usersApproveAction.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get usersApproveAction;

  /// No description provided for @usersApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve user'**
  String get usersApproveTitle;

  /// No description provided for @usersApproveMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a team for \"{name}\" before approving the account.'**
  String usersApproveMessage(String name);

  /// No description provided for @usersResetPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get usersResetPasswordAction;

  /// No description provided for @usersResetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password?'**
  String get usersResetPasswordTitle;

  /// No description provided for @usersResetPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'A new temporary password will be created for \"{name}\". This session will be ended.'**
  String usersResetPasswordMessage(String name);

  /// No description provided for @usersTemporaryPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get usersTemporaryPasswordTitle;

  /// No description provided for @usersTemporaryPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\", provide this temporary password now. The password is shown only once.'**
  String usersTemporaryPasswordMessage(String name);

  /// No description provided for @usersPasswordCopied.
  ///
  /// In en, this message translates to:
  /// **'Password copied.'**
  String get usersPasswordCopied;

  /// No description provided for @usersApproved.
  ///
  /// In en, this message translates to:
  /// **'User approved.'**
  String get usersApproved;

  /// No description provided for @usersUpdated.
  ///
  /// In en, this message translates to:
  /// **'User saved.'**
  String get usersUpdated;

  /// No description provided for @usersReactivated.
  ///
  /// In en, this message translates to:
  /// **'User reactivated.'**
  String get usersReactivated;

  /// No description provided for @usersDeactivated.
  ///
  /// In en, this message translates to:
  /// **'User deactivated.'**
  String get usersDeactivated;

  /// No description provided for @usersDeleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted.'**
  String get usersDeleted;

  /// No description provided for @usersDeactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate user?'**
  String get usersDeactivateTitle;

  /// No description provided for @usersDeactivateMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will not be able to sign in until reactivated.'**
  String usersDeactivateMessage(String name);

  /// No description provided for @usersDeactivateAction.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get usersDeactivateAction;

  /// No description provided for @usersDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete user?'**
  String get usersDeleteTitle;

  /// No description provided for @usersDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. This action cannot be undone.'**
  String usersDeleteMessage(String name);

  /// No description provided for @usersDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get usersDeleteAction;

  /// No description provided for @usersReactivateAction.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get usersReactivateAction;

  /// No description provided for @usersMustChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Password change required'**
  String get usersMustChangePassword;

  /// No description provided for @usersSelfBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get usersSelfBadge;

  /// No description provided for @usersTeamValue.
  ///
  /// In en, this message translates to:
  /// **'Team: {team}'**
  String usersTeamValue(String team);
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
      <String>['en', 'id', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
