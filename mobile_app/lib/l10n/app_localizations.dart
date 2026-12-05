import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
  ];

  /// Application brand name.
  ///
  /// In en, this message translates to:
  /// **'DARRA'**
  String get appTitle;

  /// No description provided for @monthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get monthJanuary;

  /// No description provided for @monthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get monthFebruary;

  /// No description provided for @monthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get monthMarch;

  /// No description provided for @monthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get monthApril;

  /// No description provided for @monthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMay;

  /// No description provided for @monthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get monthJune;

  /// No description provided for @monthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get monthJuly;

  /// No description provided for @monthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get monthAugust;

  /// No description provided for @monthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get monthSeptember;

  /// No description provided for @monthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get monthOctober;

  /// No description provided for @monthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get monthNovember;

  /// No description provided for @monthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get monthDecember;

  /// No description provided for @monthShortJan.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthShortJan;

  /// No description provided for @monthShortFeb.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthShortFeb;

  /// No description provided for @monthShortMar.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthShortMar;

  /// No description provided for @monthShortApr.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthShortApr;

  /// No description provided for @monthShortMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthShortMay;

  /// No description provided for @monthShortJun.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthShortJun;

  /// No description provided for @monthShortJul.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthShortJul;

  /// No description provided for @monthShortAug.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthShortAug;

  /// No description provided for @monthShortSep.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthShortSep;

  /// No description provided for @monthShortOct.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthShortOct;

  /// No description provided for @monthShortNov.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthShortNov;

  /// No description provided for @monthShortDec.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthShortDec;

  /// No description provided for @currencyJod.
  ///
  /// In en, this message translates to:
  /// **'JOD'**
  String get currencyJod;

  /// No description provided for @amountJod.
  ///
  /// In en, this message translates to:
  /// **'{amount} JOD'**
  String amountJod(Object amount);

  /// No description provided for @jodAmount.
  ///
  /// In en, this message translates to:
  /// **'JOD {amount}'**
  String jodAmount(Object amount);

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get settingsLanguageSheetTitle;

  /// No description provided for @settingsLanguageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Language updated.'**
  String get settingsLanguageUpdated;

  /// No description provided for @errorRequestNotCompletedRetry.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed. Please try again.'**
  String get errorRequestNotCompletedRetry;

  /// No description provided for @errorInvalidServerResponse.
  ///
  /// In en, this message translates to:
  /// **'DARRA received an invalid response from the server.'**
  String get errorInvalidServerResponse;

  /// No description provided for @errorRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'The request was cancelled.'**
  String get errorRequestCancelled;

  /// No description provided for @errorRequestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get errorRequestTimedOut;

  /// No description provided for @errorNetworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not reach DARRA. Check your connection and try again.'**
  String get errorNetworkUnavailable;

  /// No description provided for @errorSessionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Your session is no longer valid. Please sign in again.'**
  String get errorSessionInvalid;

  /// No description provided for @errorNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to perform this action.'**
  String get errorNotAuthorized;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested information could not be found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'The information changed before this request was completed.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'One or more submitted values are invalid.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests were sent. Please try again shortly.'**
  String get errorRateLimited;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'DARRA could not complete the request. Please try again.'**
  String get errorServer;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This service is temporarily unavailable. Please try again.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorRequestNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'The request could not be completed.'**
  String get errorRequestNotCompleted;

  /// No description provided for @contractTerminationTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract Termination'**
  String get contractTerminationTitle;

  /// No description provided for @contractTerminationChooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose a supported contract termination action from Contract Details.'**
  String get contractTerminationChooseAction;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested page could not be found.'**
  String get pageNotFoundMessage;

  /// No description provided for @trainingModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — all activity is simulated.'**
  String get trainingModeNotice;

  /// No description provided for @homeActiveCycles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Active Cycle} other{{count} Active Cycles}}'**
  String homeActiveCycles(int count);

  /// No description provided for @homePaymentsDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Payments Due} =1{1 Payment Due} other{{count} Payments Due}}'**
  String homePaymentsDue(int count);

  /// No description provided for @recoveryStepReady.
  ///
  /// In en, this message translates to:
  /// **'If the account exists, the recovery step is ready.'**
  String get recoveryStepReady;

  /// No description provided for @recoveryPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated. Sign in with your new password.'**
  String get recoveryPasswordUpdated;

  /// No description provided for @recoveryInvalidIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address or mobile number.'**
  String get recoveryInvalidIdentifier;

  /// No description provided for @recoveryInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a password that meets all password requirements.'**
  String get recoveryInvalidPassword;

  /// No description provided for @recoveryPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get recoveryPasswordsMismatch;

  /// No description provided for @recoveryStepExpired.
  ///
  /// In en, this message translates to:
  /// **'This recovery step is no longer valid. Start again.'**
  String get recoveryStepExpired;

  /// No description provided for @errorLoadInfoConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not load this information. Check your connection and try again.'**
  String get errorLoadInfoConnection;

  /// No description provided for @recoveryStartFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not start password recovery. Please try again.'**
  String get recoveryStartFailed;

  /// No description provided for @recoveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password recovery is temporarily unavailable. Please try again.'**
  String get recoveryUnavailable;

  /// No description provided for @recoveryResponseUnverified.
  ///
  /// In en, this message translates to:
  /// **'The password recovery response could not be verified.'**
  String get recoveryResponseUnverified;

  /// No description provided for @recoveryUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not update your password. Please try again.'**
  String get recoveryUpdateFailed;

  /// No description provided for @errorAuthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication is required.'**
  String get errorAuthenticationRequired;

  /// No description provided for @homeLoadingSummary.
  ///
  /// In en, this message translates to:
  /// **'Loading summary'**
  String get homeLoadingSummary;

  /// No description provided for @homeSummaryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Summary unavailable'**
  String get homeSummaryUnavailable;

  /// No description provided for @moduleJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete'**
  String get moduleJam3ete;

  /// No description provided for @moduleJam3eteDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage savings groups, contributions, members, and receiving cycles.'**
  String get moduleJam3eteDescription;

  /// No description provided for @moduleRentals.
  ///
  /// In en, this message translates to:
  /// **'Rentals'**
  String get moduleRentals;

  /// No description provided for @moduleRentalsDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage contracts, rental schedules, payments, and property commitments.'**
  String get moduleRentalsDescription;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @homeWhatToManage.
  ///
  /// In en, this message translates to:
  /// **'What would you like to manage today?'**
  String get homeWhatToManage;

  /// No description provided for @homeGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGoodMorning;

  /// No description provided for @homeGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGoodAfternoon;

  /// No description provided for @homeGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGoodEvening;

  /// No description provided for @homeSummaryUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Summary information is unavailable. You can still open either module.'**
  String get homeSummaryUnavailableMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @openItem.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String openItem(Object title);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @darraLogo.
  ///
  /// In en, this message translates to:
  /// **'DARRA logo'**
  String get darraLogo;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @publicJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Public Jam3ete'**
  String get publicJam3ete;

  /// No description provided for @joinByCode.
  ///
  /// In en, this message translates to:
  /// **'Join by Code'**
  String get joinByCode;

  /// No description provided for @createJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Create Jam3ete'**
  String get createJam3ete;

  /// No description provided for @invitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitations;

  /// No description provided for @reviewJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Review Join Request'**
  String get reviewJoinRequest;

  /// No description provided for @manageJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Manage Jam3ete'**
  String get manageJam3ete;

  /// No description provided for @jam3eteDetails.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Details'**
  String get jam3eteDetails;

  /// No description provided for @createContract.
  ///
  /// In en, this message translates to:
  /// **'Create Contract'**
  String get createContract;

  /// No description provided for @reviewContract.
  ///
  /// In en, this message translates to:
  /// **'Review Contract'**
  String get reviewContract;

  /// No description provided for @contractSaved.
  ///
  /// In en, this message translates to:
  /// **'Contract Saved'**
  String get contractSaved;

  /// No description provided for @tenantVerification.
  ///
  /// In en, this message translates to:
  /// **'Tenant Verification'**
  String get tenantVerification;

  /// No description provided for @requestTermination.
  ///
  /// In en, this message translates to:
  /// **'Request Termination'**
  String get requestTermination;

  /// No description provided for @reviewTermination.
  ///
  /// In en, this message translates to:
  /// **'Review Termination'**
  String get reviewTermination;

  /// No description provided for @contractDetails.
  ///
  /// In en, this message translates to:
  /// **'Contract Details'**
  String get contractDetails;

  /// No description provided for @unifiedWallet.
  ///
  /// In en, this message translates to:
  /// **'Unified Wallet'**
  String get unifiedWallet;

  /// No description provided for @allTransactions.
  ///
  /// In en, this message translates to:
  /// **'All Transactions'**
  String get allTransactions;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get transactionDetails;

  /// No description provided for @paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get paymentDetails;

  /// No description provided for @mockPaymentCard.
  ///
  /// In en, this message translates to:
  /// **'Mock Payment Card'**
  String get mockPaymentCard;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get backToLogin;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address or mobile number linked to your account to continue with password recovery.'**
  String get forgotPasswordIntro;

  /// No description provided for @emailOrMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or Mobile Number'**
  String get emailOrMobileLabel;

  /// No description provided for @emailOrMobileHint.
  ///
  /// In en, this message translates to:
  /// **'Email or mobile number'**
  String get emailOrMobileHint;

  /// No description provided for @forgotPasswordIdentifierHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter the email or mobile linked to your account.'**
  String get forgotPasswordIdentifierHelper;

  /// No description provided for @continuing.
  ///
  /// In en, this message translates to:
  /// **'Continuing...'**
  String get continuing;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @forgotPasswordPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'For privacy, DARRA does not confirm whether an email address or mobile number is registered.'**
  String get forgotPasswordPrivacyNote;

  /// No description provided for @rememberedIt.
  ///
  /// In en, this message translates to:
  /// **'Remembered it?'**
  String get rememberedIt;

  /// No description provided for @forgotPasswordTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — no real email or SMS is sent.'**
  String get forgotPasswordTrainingNotice;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email/mobile or password is incorrect.'**
  String get loginInvalidCredentials;

  /// No description provided for @loginInactiveAccount.
  ///
  /// In en, this message translates to:
  /// **'This account is inactive. Contact the training administrator.'**
  String get loginInactiveAccount;

  /// No description provided for @validationEnterEmailOrMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or mobile number.'**
  String get validationEnterEmailOrMobile;

  /// No description provided for @validationEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get validationEnterPassword;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters.'**
  String validationPasswordMinLength(Object minLength);

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginIdentifierHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or mobile number'**
  String get loginIdentifierHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPasswordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordQuestion;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// No description provided for @noAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountQuestion;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @loginTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: all data and activity are simulated.'**
  String get loginTrainingNotice;

  /// No description provided for @registerGeneralError.
  ///
  /// In en, this message translates to:
  /// **'We could not create your account. Check your connection and try again.'**
  String get registerGeneralError;

  /// No description provided for @cardHolderPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'CARD HOLDER'**
  String get cardHolderPlaceholder;

  /// No description provided for @validationEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get validationEnterFullName;

  /// No description provided for @validationFullNameLength.
  ///
  /// In en, this message translates to:
  /// **'Full name must be between 2 and 100 characters.'**
  String get validationFullNameLength;

  /// No description provided for @validationChooseUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose a username.'**
  String get validationChooseUsername;

  /// No description provided for @validationUsernameFormat.
  ///
  /// In en, this message translates to:
  /// **'Use 3-30 letters, numbers, dots, or underscores.'**
  String get validationUsernameFormat;

  /// No description provided for @validationEnterMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number.'**
  String get validationEnterMobile;

  /// No description provided for @validationInvalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number.'**
  String get validationInvalidMobile;

  /// No description provided for @validationEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get validationEnterEmail;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationInvalidEmail;

  /// No description provided for @validationPasswordMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Password must not exceed {maxLength} characters.'**
  String validationPasswordMaxLength(Object maxLength);

  /// No description provided for @validationPasswordLetterNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one letter and one number.'**
  String get validationPasswordLetterNumber;

  /// No description provided for @validationConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password.'**
  String get validationConfirmPassword;

  /// No description provided for @validationPasswordsMustMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords must match.'**
  String get validationPasswordsMustMatch;

  /// No description provided for @registerUsernameInUse.
  ///
  /// In en, this message translates to:
  /// **'This username is already in use.'**
  String get registerUsernameInUse;

  /// No description provided for @registerEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email address is already in use.'**
  String get registerEmailInUse;

  /// No description provided for @registerMobileInUse.
  ///
  /// In en, this message translates to:
  /// **'This mobile number is already in use.'**
  String get registerMobileInUse;

  /// No description provided for @registerAccountExists.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with one of the provided identifiers.'**
  String get registerAccountExists;

  /// No description provided for @registerTermsMustBeAccepted.
  ///
  /// In en, this message translates to:
  /// **'The current Terms and Conditions must be accepted.'**
  String get registerTermsMustBeAccepted;

  /// No description provided for @registerDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard registration?'**
  String get registerDiscardTitle;

  /// No description provided for @registerDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Discard the information you entered?'**
  String get registerDiscardMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @registerMustAcceptTerms.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms and Conditions.'**
  String get registerMustAcceptTerms;

  /// No description provided for @registerJoinCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join the DARRA community today'**
  String get registerJoinCommunity;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ahmad Al-Zoubi'**
  String get fullNameHint;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumberLabel;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddressLabel;

  /// No description provided for @registerPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Use 8-72 characters with at least one letter and one number.'**
  String get registerPasswordHelper;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get confirmPasswordHint;

  /// No description provided for @registerMockCardNotice.
  ///
  /// In en, this message translates to:
  /// **'A synthetic mock card is generated automatically after account creation. No real card data is collected here.'**
  String get registerMockCardNotice;

  /// No description provided for @registerAgreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get registerAgreePrefix;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// No description provided for @registerAgreeAnd.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get registerAgreeAnd;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @demoMockPaymentData.
  ///
  /// In en, this message translates to:
  /// **'DEMO / MOCK PAYMENT DATA'**
  String get demoMockPaymentData;

  /// No description provided for @cardNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumberLabel;

  /// No description provided for @expiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiryLabel;

  /// No description provided for @validationConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your new password.'**
  String get validationConfirmNewPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a New Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Create a new password for your DARRA training account.'**
  String get resetPasswordIntro;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get newPasswordHint;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @confirmNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your new password'**
  String get confirmNewPasswordHint;

  /// No description provided for @updating.
  ///
  /// In en, this message translates to:
  /// **'Updating...'**
  String get updating;

  /// No description provided for @updatePassword.
  ///
  /// In en, this message translates to:
  /// **'Update Password'**
  String get updatePassword;

  /// No description provided for @resetPasswordTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training recovery flow — password recovery applies to DARRA training accounts only.'**
  String get resetPasswordTrainingNotice;

  /// No description provided for @passwordRuleMinLength.
  ///
  /// In en, this message translates to:
  /// **'At least {minLength} characters'**
  String passwordRuleMinLength(Object minLength);

  /// No description provided for @passwordRuleLetter.
  ///
  /// In en, this message translates to:
  /// **'Contains at least one letter'**
  String get passwordRuleLetter;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In en, this message translates to:
  /// **'Contains at least one number'**
  String get passwordRuleNumber;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password requirements'**
  String get passwordRequirements;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @returnToLogin.
  ///
  /// In en, this message translates to:
  /// **'Return to Login'**
  String get returnToLogin;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging Out...'**
  String get loggingOut;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of DARRA?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will return to the Log In screen. No real account or financial data is affected in this training build.'**
  String get logoutConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @legalEffectiveDate.
  ///
  /// In en, this message translates to:
  /// **'August 4, 2026'**
  String get legalEffectiveDate;

  /// No description provided for @legalAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'1. About DARRA'**
  String get legalAboutTitle;

  /// No description provided for @legalAboutP1.
  ///
  /// In en, this message translates to:
  /// **'These Terms and Conditions govern the use of DARRA, a training application for simulated Jam3ete activities and rental payment tracking.'**
  String get legalAboutP1;

  /// No description provided for @legalAboutP2.
  ///
  /// In en, this message translates to:
  /// **'DARRA is a training ledger and workflow platform. It is not a bank, payment processor, licensed financial institution, or legal electronic-signature service.'**
  String get legalAboutP2;

  /// No description provided for @legalTrainingTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Training Scope and Simulated Activity'**
  String get legalTrainingTitle;

  /// No description provided for @legalTrainingP1.
  ///
  /// In en, this message translates to:
  /// **'All users, balances, cards, payments, deductions, credits, transfers, associations, properties, and contracts in this version are synthetic or simulated.'**
  String get legalTrainingP1;

  /// No description provided for @legalTrainingP2.
  ///
  /// In en, this message translates to:
  /// **'No real money is processed and no real financial transaction is completed through DARRA.'**
  String get legalTrainingP2;

  /// No description provided for @legalTrainingB1.
  ///
  /// In en, this message translates to:
  /// **'Do not enter real payment-card or banking information.'**
  String get legalTrainingB1;

  /// No description provided for @legalTrainingB2.
  ///
  /// In en, this message translates to:
  /// **'Do not enter a real PIN, CVV, CVC, or security code.'**
  String get legalTrainingB2;

  /// No description provided for @legalTrainingB3.
  ///
  /// In en, this message translates to:
  /// **'Do not treat simulated balances as real funds.'**
  String get legalTrainingB3;

  /// No description provided for @legalResponsibilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'3. User Responsibilities'**
  String get legalResponsibilitiesTitle;

  /// No description provided for @legalResponsibilitiesP1.
  ///
  /// In en, this message translates to:
  /// **'You are responsible for keeping your account credentials private and for using the training application only for its intended learning and demonstration purposes.'**
  String get legalResponsibilitiesP1;

  /// No description provided for @legalResponsibilitiesB1.
  ///
  /// In en, this message translates to:
  /// **'Provide appropriate training information.'**
  String get legalResponsibilitiesB1;

  /// No description provided for @legalResponsibilitiesB2.
  ///
  /// In en, this message translates to:
  /// **'Use only accounts and records you are authorized to access.'**
  String get legalResponsibilitiesB2;

  /// No description provided for @legalResponsibilitiesB3.
  ///
  /// In en, this message translates to:
  /// **'Communicate respectfully with other training users.'**
  String get legalResponsibilitiesB3;

  /// No description provided for @legalResponsibilitiesB4.
  ///
  /// In en, this message translates to:
  /// **'Report unexpected behavior to the training administrator.'**
  String get legalResponsibilitiesB4;

  /// No description provided for @legalJam3eteTitle.
  ///
  /// In en, this message translates to:
  /// **'4. Jam3ete'**
  String get legalJam3eteTitle;

  /// No description provided for @legalJam3eteP1.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete features simulate rotating savings associations. Memberships, shares, receiving turns, contributions, deductions, and transfers are training records only.'**
  String get legalJam3eteP1;

  /// No description provided for @legalJam3eteP2.
  ///
  /// In en, this message translates to:
  /// **'Joining, approval, withdrawal, and payment statuses follow the approved DARRA training workflows and do not create real financial obligations.'**
  String get legalJam3eteP2;

  /// No description provided for @legalRentalsTitle.
  ///
  /// In en, this message translates to:
  /// **'5. Rentals'**
  String get legalRentalsTitle;

  /// No description provided for @legalRentalsP1.
  ///
  /// In en, this message translates to:
  /// **'The Rentals module simulates contract creation, approval, payment schedules, and payment tracking.'**
  String get legalRentalsP1;

  /// No description provided for @legalRentalsP2.
  ///
  /// In en, this message translates to:
  /// **'A contract or approval recorded in this training application does not replace a legally signed lease and does not process real rent payments.'**
  String get legalRentalsP2;

  /// No description provided for @legalWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'6. Mock Wallet and Payment Card'**
  String get legalWalletTitle;

  /// No description provided for @legalWalletP1.
  ///
  /// In en, this message translates to:
  /// **'The DARRA wallet and payment card are simulated features. Displayed balances, card numbers, deductions, credits, and transfers have no real financial value.'**
  String get legalWalletP1;

  /// No description provided for @legalWalletP2.
  ///
  /// In en, this message translates to:
  /// **'DARRA must never request or store a real card security code, PIN, CVV, or CVC.'**
  String get legalWalletP2;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'7. Privacy and Data Use'**
  String get legalPrivacyTitle;

  /// No description provided for @legalPrivacyP1.
  ///
  /// In en, this message translates to:
  /// **'Training profile information may include your displayed name, username, mobile number, email address, and activity metadata required to demonstrate DARRA workflows.'**
  String get legalPrivacyP1;

  /// No description provided for @legalPrivacyP2.
  ///
  /// In en, this message translates to:
  /// **'This information is used to operate and test the training experience. The training build must not be used to store sensitive real-world banking or identity-security data.'**
  String get legalPrivacyP2;

  /// No description provided for @legalPrivacyP3.
  ///
  /// In en, this message translates to:
  /// **'Production privacy, retention, security, and compliance commitments require separate approval before any production deployment.'**
  String get legalPrivacyP3;

  /// No description provided for @legalAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'8. Account Access'**
  String get legalAccessTitle;

  /// No description provided for @legalAccessP1.
  ///
  /// In en, this message translates to:
  /// **'Access may be restricted when an account is inactive, a session expires, or the user does not have permission to open a specific record.'**
  String get legalAccessP1;

  /// No description provided for @legalAccessP2.
  ///
  /// In en, this message translates to:
  /// **'You must not attempt to access another user’s protected training information without authorization.'**
  String get legalAccessP2;

  /// No description provided for @legalAcceptanceTitle.
  ///
  /// In en, this message translates to:
  /// **'9. Acceptance and Future Changes'**
  String get legalAcceptanceTitle;

  /// No description provided for @legalAcceptanceP1.
  ///
  /// In en, this message translates to:
  /// **'By selecting I Accept and Continue, you confirm that you have read and accepted the current version of these training Terms and Conditions.'**
  String get legalAcceptanceP1;

  /// No description provided for @legalAcceptanceP2.
  ///
  /// In en, this message translates to:
  /// **'The accepted terms version and acceptance time are recorded by DARRA for authenticated account workflows.'**
  String get legalAcceptanceP2;

  /// No description provided for @legalAcceptanceP3.
  ///
  /// In en, this message translates to:
  /// **'A later material update may require you to review and accept a new version before continuing to use DARRA.'**
  String get legalAcceptanceP3;

  /// No description provided for @termsSaveAcceptanceFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not save your acceptance. Check your connection and try again.'**
  String get termsSaveAcceptanceFailed;

  /// No description provided for @termsAccepted.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions accepted.'**
  String get termsAccepted;

  /// No description provided for @termsCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'The current Terms and Conditions could not be verified. Please try again later.'**
  String get termsCouldNotVerify;

  /// No description provided for @termsDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline Terms and Conditions?'**
  String get termsDeclineTitle;

  /// No description provided for @termsDeclineRegisterMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot create an account without accepting the Terms and Conditions.'**
  String get termsDeclineRegisterMessage;

  /// No description provided for @termsDeclineContinueMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot continue without accepting the Terms and Conditions.'**
  String get termsDeclineContinueMessage;

  /// No description provided for @keepReading.
  ///
  /// In en, this message translates to:
  /// **'Keep Reading'**
  String get keepReading;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @termsVersionEffective.
  ///
  /// In en, this message translates to:
  /// **'Version {version} • Effective {date}'**
  String termsVersionEffective(Object version, Object date);

  /// No description provided for @termsTrainingScopeNote.
  ///
  /// In en, this message translates to:
  /// **'These are training-scope conditions and are not a substitute for production legal review.'**
  String get termsTrainingScopeNote;

  /// No description provided for @trainingEnvironment.
  ///
  /// In en, this message translates to:
  /// **'TRAINING ENVIRONMENT'**
  String get trainingEnvironment;

  /// No description provided for @termsSimulatedNotice.
  ///
  /// In en, this message translates to:
  /// **'All data and financial activity are simulated. No real money is processed.'**
  String get termsSimulatedNotice;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @acceptAndContinue.
  ///
  /// In en, this message translates to:
  /// **'I Accept and Continue'**
  String get acceptAndContinue;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorSessionExpired;

  /// No description provided for @editProfileNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to edit this profile.'**
  String get editProfileNotAllowed;

  /// No description provided for @usernameInUse.
  ///
  /// In en, this message translates to:
  /// **'That username is already in use.'**
  String get usernameInUse;

  /// No description provided for @editProfileCheckInfo.
  ///
  /// In en, this message translates to:
  /// **'Check the profile information and try again.'**
  String get editProfileCheckInfo;

  /// No description provided for @editProfileSaveConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not save your profile. Check your connection and try again.'**
  String get editProfileSaveConnection;

  /// No description provided for @editProfileSaveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'DARRA could not save your profile right now.'**
  String get editProfileSaveUnavailable;

  /// No description provided for @editProfileSaveUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while saving your profile.'**
  String get editProfileSaveUnknown;

  /// No description provided for @profileNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this profile.'**
  String get profileNoAccess;

  /// No description provided for @profileTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Profile information is temporarily unavailable.'**
  String get profileTemporarilyUnavailable;

  /// No description provided for @profileCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Profile information could not be verified.'**
  String get profileCouldNotVerify;

  /// No description provided for @profileLoadUnavailable.
  ///
  /// In en, this message translates to:
  /// **'DARRA could not load your profile right now.'**
  String get profileLoadUnavailable;

  /// No description provided for @profileLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your profile.'**
  String get profileLoadUnknown;

  /// No description provided for @settingsNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to open account settings.'**
  String get settingsNotAllowed;

  /// No description provided for @settingsLoadConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not load your settings. Check your connection and try again.'**
  String get settingsLoadConnection;

  /// No description provided for @settingsTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your account settings are temporarily unavailable.'**
  String get settingsTemporarilyUnavailable;

  /// No description provided for @settingsCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Your account settings could not be verified.'**
  String get settingsCouldNotVerify;

  /// No description provided for @settingsUpdateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'DARRA could not update your settings right now.'**
  String get settingsUpdateUnavailable;

  /// No description provided for @settingsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with your account settings.'**
  String get settingsUnknown;

  /// No description provided for @validationFullNameMin.
  ///
  /// In en, this message translates to:
  /// **'Full name must be at least 2 characters.'**
  String get validationFullNameMin;

  /// No description provided for @validationFullNameMax80.
  ///
  /// In en, this message translates to:
  /// **'Full name must be 80 characters or fewer.'**
  String get validationFullNameMax80;

  /// No description provided for @validationEnterUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter a username.'**
  String get validationEnterUsername;

  /// No description provided for @validationUsernameMin.
  ///
  /// In en, this message translates to:
  /// **'Username must be at least 3 characters.'**
  String get validationUsernameMin;

  /// No description provided for @validationUsernameMax.
  ///
  /// In en, this message translates to:
  /// **'Username must be 30 characters or fewer.'**
  String get validationUsernameMax;

  /// No description provided for @validationUsernameChars.
  ///
  /// In en, this message translates to:
  /// **'Use letters, numbers, periods, or underscores only.'**
  String get validationUsernameChars;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileUpdated;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @editProfileDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved profile changes will be lost.'**
  String get editProfileDiscardMessage;

  /// No description provided for @fullNameInputHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameInputHint;

  /// No description provided for @fullNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown across your DARRA account.'**
  String get fullNameHelper;

  /// No description provided for @usernameHelper.
  ///
  /// In en, this message translates to:
  /// **'3–30 characters. Letters, numbers, periods, and underscores.'**
  String get usernameHelper;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @editProfileTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — profile changes are simulated and do not update a real account.'**
  String get editProfileTrainingNotice;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @editProfileIdentifiersNote.
  ///
  /// In en, this message translates to:
  /// **'Email and mobile number are sign-in identifiers and are not editable in this training version.'**
  String get editProfileIdentifiersNote;

  /// No description provided for @sessionRequired.
  ///
  /// In en, this message translates to:
  /// **'Session Required'**
  String get sessionRequired;

  /// No description provided for @couldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Profile'**
  String get couldNotLoadProfile;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @backToProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to Profile'**
  String get backToProfile;

  /// No description provided for @profileEditingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Profile Editing Unavailable'**
  String get profileEditingUnavailable;

  /// No description provided for @profileTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — profile, wallet, and activity data are simulated.'**
  String get profileTrainingNotice;

  /// No description provided for @profileAvatarLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} profile avatar'**
  String profileAvatarLabel(Object name);

  /// No description provided for @contracts.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get contracts;

  /// No description provided for @manageMockPaymentCard.
  ///
  /// In en, this message translates to:
  /// **'Manage Mock Payment Card'**
  String get manageMockPaymentCard;

  /// No description provided for @profileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Profile Unavailable'**
  String get profileUnavailable;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegal;

  /// No description provided for @settingsReviewTerms.
  ///
  /// In en, this message translates to:
  /// **'Review DARRA training terms'**
  String get settingsReviewTerms;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @notificationPreferenceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Notification preference updated.'**
  String get notificationPreferenceUpdated;

  /// No description provided for @inAppNotifications.
  ///
  /// In en, this message translates to:
  /// **'In-app Notifications'**
  String get inAppNotifications;

  /// No description provided for @inAppNotificationsControl.
  ///
  /// In en, this message translates to:
  /// **'Control future in-app notifications from DARRA.'**
  String get inAppNotificationsControl;

  /// No description provided for @inAppNotificationsManaged.
  ///
  /// In en, this message translates to:
  /// **'This preference is managed by your account permissions.'**
  String get inAppNotificationsManaged;

  /// No description provided for @settingsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'DARRA Training Version — simulated data only. Notification settings affect the training experience only.'**
  String get settingsTrainingNotice;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @settingsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Settings Unavailable'**
  String get settingsUnavailable;

  /// No description provided for @notificationsUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread notification} other{{count} unread notifications}}'**
  String notificationsUnreadCount(int count);

  /// No description provided for @dateMonthDayYear.
  ///
  /// In en, this message translates to:
  /// **'{month} {day}, {year}'**
  String dateMonthDayYear(Object month, Object day, Object year);

  /// No description provided for @dateMonthDay.
  ///
  /// In en, this message translates to:
  /// **'{month} {day}'**
  String dateMonthDay(Object month, Object day);

  /// No description provided for @dateMonthYear.
  ///
  /// In en, this message translates to:
  /// **'{month} {year}'**
  String dateMonthYear(Object month, Object year);

  /// No description provided for @dateDayMonthYear.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year}'**
  String dateDayMonthYear(Object day, Object month, Object year);

  /// No description provided for @notificationModuleSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get notificationModuleSystem;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @notificationsNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to these notifications.'**
  String get notificationsNoAccess;

  /// No description provided for @notificationsTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications are temporarily unavailable.'**
  String get notificationsTemporarilyUnavailable;

  /// No description provided for @notificationsLoadConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not load notifications. Check your connection and try again.'**
  String get notificationsLoadConnection;

  /// No description provided for @notificationsCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Notification information could not be verified.'**
  String get notificationsCouldNotVerify;

  /// No description provided for @notificationsCouldNotLoadNow.
  ///
  /// In en, this message translates to:
  /// **'Notifications could not be loaded right now.'**
  String get notificationsCouldNotLoadNow;

  /// No description provided for @notificationsLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading notifications.'**
  String get notificationsLoadUnknown;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load More'**
  String get loadMore;

  /// No description provided for @notificationsAllMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get notificationsAllMarkedRead;

  /// No description provided for @notificationTargetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This notification target is no longer available.'**
  String get notificationTargetUnavailable;

  /// No description provided for @stayUpdated.
  ///
  /// In en, this message translates to:
  /// **'STAY UPDATED'**
  String get stayUpdated;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @targetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Target unavailable'**
  String get targetUnavailable;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You have no notifications.'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'Check back later for updates from Jam3ete, Rentals, and Wallet.'**
  String get notificationsEmptyAll;

  /// No description provided for @notificationsEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'There are no {module} notifications to show.'**
  String notificationsEmptyFilter(Object module);

  /// No description provided for @accessRestricted.
  ///
  /// In en, this message translates to:
  /// **'Access Restricted'**
  String get accessRestricted;

  /// No description provided for @connectionProblem.
  ///
  /// In en, this message translates to:
  /// **'Connection Problem'**
  String get connectionProblem;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Notifications Unavailable'**
  String get notificationsUnavailable;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String minutesAgo(Object minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String hoursAgo(Object hours);

  /// No description provided for @timeAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get timeAm;

  /// No description provided for @timePm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get timePm;

  /// No description provided for @areaSquareMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m²'**
  String areaSquareMeters(Object value);

  /// No description provided for @dateWithTime.
  ///
  /// In en, this message translates to:
  /// **'{date} • {time}'**
  String dateWithTime(Object date, Object time);

  /// No description provided for @mockCardNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to manage a mock payment card.'**
  String get mockCardNotAllowed;

  /// No description provided for @mockCardAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A mock card already exists.'**
  String get mockCardAlreadyExists;

  /// No description provided for @mockCardAlreadyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Mock card was already removed.'**
  String get mockCardAlreadyRemoved;

  /// No description provided for @mockCardLoadConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not load the mock card. Check your connection and try again.'**
  String get mockCardLoadConnection;

  /// No description provided for @mockCardTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mock payment card information is temporarily unavailable.'**
  String get mockCardTemporarilyUnavailable;

  /// No description provided for @mockCardCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Mock payment card information could not be verified.'**
  String get mockCardCouldNotVerify;

  /// No description provided for @mockCardUpdateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'DARRA could not update the mock card right now.'**
  String get mockCardUpdateUnavailable;

  /// No description provided for @mockCardUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the mock payment card.'**
  String get mockCardUnknown;

  /// No description provided for @walletDirectionAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get walletDirectionAdded;

  /// No description provided for @walletDirectionDeducted.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get walletDirectionDeducted;

  /// No description provided for @walletTypeRentalReceived.
  ///
  /// In en, this message translates to:
  /// **'Rental Received'**
  String get walletTypeRentalReceived;

  /// No description provided for @walletTypeRentalPaid.
  ///
  /// In en, this message translates to:
  /// **'Rental Paid'**
  String get walletTypeRentalPaid;

  /// No description provided for @walletTypeJam3etePayout.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Payout'**
  String get walletTypeJam3etePayout;

  /// No description provided for @walletTypeJam3eteContribution.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Contribution'**
  String get walletTypeJam3eteContribution;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @walletNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this wallet.'**
  String get walletNoPermission;

  /// No description provided for @walletTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Wallet information is temporarily unavailable.'**
  String get walletTemporarilyUnavailable;

  /// No description provided for @errorUnableToConnect.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your connection and try again.'**
  String get errorUnableToConnect;

  /// No description provided for @walletCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Wallet information could not be verified.'**
  String get walletCouldNotVerify;

  /// No description provided for @walletCouldNotLoadNow.
  ///
  /// In en, this message translates to:
  /// **'Wallet information could not be loaded right now.'**
  String get walletCouldNotLoadNow;

  /// No description provided for @walletLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading the wallet.'**
  String get walletLoadUnknown;

  /// No description provided for @paymentStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get paymentStatusScheduled;

  /// No description provided for @paymentStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get paymentStatusDue;

  /// No description provided for @paymentStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get paymentStatusProcessing;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentStatusPaid;

  /// No description provided for @paymentStatusRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying'**
  String get paymentStatusRetrying;

  /// No description provided for @paymentStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get paymentStatusOverdue;

  /// No description provided for @paymentNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this payment.'**
  String get paymentNoAccess;

  /// No description provided for @paymentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This payment could not be found.'**
  String get paymentNotFound;

  /// No description provided for @paymentTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This payment is temporarily unavailable.'**
  String get paymentTemporarilyUnavailable;

  /// No description provided for @paymentCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Payment information could not be verified.'**
  String get paymentCouldNotVerify;

  /// No description provided for @paymentCouldNotLoadNow.
  ///
  /// In en, this message translates to:
  /// **'Payment information could not be loaded right now.'**
  String get paymentCouldNotLoadNow;

  /// No description provided for @paymentLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading this payment.'**
  String get paymentLoadUnknown;

  /// No description provided for @transactionNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this transaction.'**
  String get transactionNoAccess;

  /// No description provided for @transactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This transaction could not be found.'**
  String get transactionNotFound;

  /// No description provided for @transactionTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This transaction is temporarily unavailable.'**
  String get transactionTemporarilyUnavailable;

  /// No description provided for @transactionCouldNotVerify.
  ///
  /// In en, this message translates to:
  /// **'Transaction information could not be verified.'**
  String get transactionCouldNotVerify;

  /// No description provided for @transactionCouldNotLoadNow.
  ///
  /// In en, this message translates to:
  /// **'Transaction information could not be loaded right now.'**
  String get transactionCouldNotLoadNow;

  /// No description provided for @transactionLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading this transaction.'**
  String get transactionLoadUnknown;

  /// No description provided for @filterAllModules.
  ///
  /// In en, this message translates to:
  /// **'All Modules'**
  String get filterAllModules;

  /// No description provided for @filterAllDirections.
  ///
  /// In en, this message translates to:
  /// **'All Directions'**
  String get filterAllDirections;

  /// No description provided for @filterAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get filterAllStatuses;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// No description provided for @mockCardCreated.
  ///
  /// In en, this message translates to:
  /// **'Mock card created.'**
  String get mockCardCreated;

  /// No description provided for @removeMockCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Mock Card?'**
  String get removeMockCardTitle;

  /// No description provided for @removeMockCardMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes the demo payment method from your account. Past simulated payments and transactions will not be affected.'**
  String get removeMockCardMessage;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @mockCardRemoved.
  ///
  /// In en, this message translates to:
  /// **'Mock card removed.'**
  String get mockCardRemoved;

  /// No description provided for @trainingPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Training Payment Method'**
  String get trainingPaymentMethod;

  /// No description provided for @mockCardUsageNote.
  ///
  /// In en, this message translates to:
  /// **'This card is used only for simulated DARRA payment flows.'**
  String get mockCardUsageNote;

  /// No description provided for @removing.
  ///
  /// In en, this message translates to:
  /// **'Removing...'**
  String get removing;

  /// No description provided for @removeMockCard.
  ///
  /// In en, this message translates to:
  /// **'Remove Mock Card'**
  String get removeMockCard;

  /// No description provided for @mockCardSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'DARRA training mock payment card ending in {last4}'**
  String mockCardSemanticLabel(Object last4);

  /// No description provided for @trainingDemoCard.
  ///
  /// In en, this message translates to:
  /// **'TRAINING / DEMO CARD'**
  String get trainingDemoCard;

  /// No description provided for @cardStatus.
  ///
  /// In en, this message translates to:
  /// **'Card Status'**
  String get cardStatus;

  /// No description provided for @cardStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get cardStatusActive;

  /// No description provided for @cardType.
  ///
  /// In en, this message translates to:
  /// **'Card Type'**
  String get cardType;

  /// No description provided for @cardTypeDarraDemo.
  ///
  /// In en, this message translates to:
  /// **'DARRA Demo'**
  String get cardTypeDarraDemo;

  /// No description provided for @cardHolder.
  ///
  /// In en, this message translates to:
  /// **'Card Holder'**
  String get cardHolder;

  /// No description provided for @endingIn.
  ///
  /// In en, this message translates to:
  /// **'Ending In'**
  String get endingIn;

  /// No description provided for @noMockCard.
  ///
  /// In en, this message translates to:
  /// **'No Mock Card'**
  String get noMockCard;

  /// No description provided for @noMockCardMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a demo payment card to use in simulated DARRA payment experiences.'**
  String get noMockCardMessage;

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating...'**
  String get creating;

  /// No description provided for @createMockCard.
  ///
  /// In en, this message translates to:
  /// **'Create Mock Card'**
  String get createMockCard;

  /// No description provided for @noRealBankingRequired.
  ///
  /// In en, this message translates to:
  /// **'No real banking or card information is required.'**
  String get noRealBankingRequired;

  /// No description provided for @mockCardDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a DARRA training card. It contains no real card number, CVV, bank account, or payment credentials.'**
  String get mockCardDisclaimer;

  /// No description provided for @mockCardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Mock Card Unavailable'**
  String get mockCardUnavailable;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'TOTAL BALANCE'**
  String get totalBalance;

  /// No description provided for @manageMockCard.
  ///
  /// In en, this message translates to:
  /// **'Manage Mock Card'**
  String get manageMockCard;

  /// No description provided for @simulatedWallet.
  ///
  /// In en, this message translates to:
  /// **'Simulated Wallet'**
  String get simulatedWallet;

  /// No description provided for @totalAdded.
  ///
  /// In en, this message translates to:
  /// **'Total Added'**
  String get totalAdded;

  /// No description provided for @totalDeducted.
  ///
  /// In en, this message translates to:
  /// **'Total Deducted'**
  String get totalDeducted;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @jam3etePayouts.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Payouts'**
  String get jam3etePayouts;

  /// No description provided for @jam3eteContributions.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Contributions'**
  String get jam3eteContributions;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'SEE ALL'**
  String get seeAll;

  /// No description provided for @noWalletActivity.
  ///
  /// In en, this message translates to:
  /// **'No wallet activity yet'**
  String get noWalletActivity;

  /// No description provided for @noWalletActivityMessage.
  ///
  /// In en, this message translates to:
  /// **'Simulated Jam3ete and Rentals transactions will appear here.'**
  String get noWalletActivityMessage;

  /// No description provided for @walletTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: wallet balances, payments, and transactions are simulated. No real money is stored or transferred.'**
  String get walletTrainingNotice;

  /// No description provided for @signInUpper.
  ///
  /// In en, this message translates to:
  /// **'SIGN IN'**
  String get signInUpper;

  /// No description provided for @tryAgainUpper.
  ///
  /// In en, this message translates to:
  /// **'TRY AGAIN'**
  String get tryAgainUpper;

  /// No description provided for @backToHomeUpper.
  ///
  /// In en, this message translates to:
  /// **'BACK TO HOME'**
  String get backToHomeUpper;

  /// No description provided for @walletUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Wallet Unavailable'**
  String get walletUnavailable;

  /// No description provided for @temporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Temporarily Unavailable'**
  String get temporarilyUnavailable;

  /// No description provided for @walletCouldNotBeVerified.
  ///
  /// In en, this message translates to:
  /// **'Wallet Could Not Be Verified'**
  String get walletCouldNotBeVerified;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something Went Wrong'**
  String get somethingWentWrong;

  /// No description provided for @viewJam3eteDetailsUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW JAM3ETE DETAILS'**
  String get viewJam3eteDetailsUpper;

  /// No description provided for @viewRentalContractUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW RENTAL CONTRACT'**
  String get viewRentalContractUpper;

  /// No description provided for @viewTransactionDetailsUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW TRANSACTION DETAILS'**
  String get viewTransactionDetailsUpper;

  /// No description provided for @backToWalletUpper.
  ///
  /// In en, this message translates to:
  /// **'BACK TO WALLET'**
  String get backToWalletUpper;

  /// No description provided for @paymentTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'No real money was processed. This payment record is for training only.'**
  String get paymentTrainingNotice;

  /// No description provided for @paymentNumber.
  ///
  /// In en, this message translates to:
  /// **'Payment Number'**
  String get paymentNumber;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @sourceModule.
  ///
  /// In en, this message translates to:
  /// **'Source Module'**
  String get sourceModule;

  /// No description provided for @paidAt.
  ///
  /// In en, this message translates to:
  /// **'Paid At'**
  String get paidAt;

  /// No description provided for @relatedTransaction.
  ///
  /// In en, this message translates to:
  /// **'Related Transaction'**
  String get relatedTransaction;

  /// No description provided for @coveredPeriod.
  ///
  /// In en, this message translates to:
  /// **'Covered Period'**
  String get coveredPeriod;

  /// No description provided for @jam3eteCycle.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Cycle'**
  String get jam3eteCycle;

  /// No description provided for @cycleAndShare.
  ///
  /// In en, this message translates to:
  /// **'Cycle {cycle} • Share {share}'**
  String cycleAndShare(Object cycle, Object share);

  /// No description provided for @relatedTo.
  ///
  /// In en, this message translates to:
  /// **'Related To'**
  String get relatedTo;

  /// No description provided for @sourceDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Source details are no longer available.'**
  String get sourceDetailsUnavailable;

  /// No description provided for @paymentId.
  ///
  /// In en, this message translates to:
  /// **'Payment ID'**
  String get paymentId;

  /// No description provided for @paymentIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Payment ID copied.'**
  String get paymentIdCopied;

  /// No description provided for @paymentStatusTimeline.
  ///
  /// In en, this message translates to:
  /// **'Payment Status Timeline'**
  String get paymentStatusTimeline;

  /// No description provided for @paymentNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Not Found'**
  String get paymentNotFoundTitle;

  /// No description provided for @paymentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payment Unavailable'**
  String get paymentUnavailable;

  /// No description provided for @unableToVerifyPayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to Verify Payment'**
  String get unableToVerifyPayment;

  /// No description provided for @unableToLoadPayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to Load Payment'**
  String get unableToLoadPayment;

  /// No description provided for @paymentNotCompletedNotice.
  ///
  /// In en, this message translates to:
  /// **'This simulated payment was not completed.'**
  String get paymentNotCompletedNotice;

  /// No description provided for @paymentOverdueNotice.
  ///
  /// In en, this message translates to:
  /// **'This simulated payment is overdue. No penalty has been added.'**
  String get paymentOverdueNotice;

  /// No description provided for @viewPaymentDetailsUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW PAYMENT DETAILS'**
  String get viewPaymentDetailsUpper;

  /// No description provided for @transactionTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'This is a simulated transaction and is not financial proof.'**
  String get transactionTrainingNotice;

  /// No description provided for @transactionType.
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get transactionType;

  /// No description provided for @dateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateAndTime;

  /// No description provided for @relatedPayment.
  ///
  /// In en, this message translates to:
  /// **'Related Payment'**
  String get relatedPayment;

  /// No description provided for @transactionId.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionId;

  /// No description provided for @transactionIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID copied.'**
  String get transactionIdCopied;

  /// No description provided for @transactionNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Not Found'**
  String get transactionNotFoundTitle;

  /// No description provided for @transactionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Transaction Unavailable'**
  String get transactionUnavailable;

  /// No description provided for @unableToVerifyTransaction.
  ///
  /// In en, this message translates to:
  /// **'Unable to Verify Transaction'**
  String get unableToVerifyTransaction;

  /// No description provided for @unableToLoadTransaction.
  ///
  /// In en, this message translates to:
  /// **'Unable to Load Transaction'**
  String get unableToLoadTransaction;

  /// No description provided for @filterTransactions.
  ///
  /// In en, this message translates to:
  /// **'Filter Transactions'**
  String get filterTransactions;

  /// No description provided for @clearAllWithCount.
  ///
  /// In en, this message translates to:
  /// **'CLEAR ALL ({count})'**
  String clearAllWithCount(Object count);

  /// No description provided for @clearAllUpper.
  ///
  /// In en, this message translates to:
  /// **'CLEAR ALL'**
  String get clearAllUpper;

  /// No description provided for @allJam3ete.
  ///
  /// In en, this message translates to:
  /// **'All Jam3ete'**
  String get allJam3ete;

  /// No description provided for @allContracts.
  ///
  /// In en, this message translates to:
  /// **'All Contracts'**
  String get allContracts;

  /// No description provided for @allSources.
  ///
  /// In en, this message translates to:
  /// **'All Sources'**
  String get allSources;

  /// No description provided for @filterByJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Filter by Jam3ete'**
  String get filterByJam3ete;

  /// No description provided for @filterByRentalContract.
  ///
  /// In en, this message translates to:
  /// **'Filter by Rental Contract'**
  String get filterByRentalContract;

  /// No description provided for @endOfTransactions.
  ///
  /// In en, this message translates to:
  /// **'You have reached the end of your transactions.'**
  String get endOfTransactions;

  /// No description provided for @loadMoreUpper.
  ///
  /// In en, this message translates to:
  /// **'LOAD MORE'**
  String get loadMoreUpper;

  /// No description provided for @noTransactionsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No transactions match these filters'**
  String get noTransactionsMatchFilters;

  /// No description provided for @noTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No transactions found'**
  String get noTransactionsFound;

  /// No description provided for @adjustFiltersMessage.
  ///
  /// In en, this message translates to:
  /// **'Adjust or clear your filters to view other simulated wallet activity.'**
  String get adjustFiltersMessage;

  /// No description provided for @transactionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your simulated Jam3ete and Rentals activity will appear here.'**
  String get transactionsEmptyMessage;

  /// No description provided for @clearFiltersUpper.
  ///
  /// In en, this message translates to:
  /// **'CLEAR FILTERS'**
  String get clearFiltersUpper;

  /// No description provided for @transactionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Transactions unavailable'**
  String get transactionsUnavailable;

  /// No description provided for @transactionsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: wallet transactions and amounts are simulated. No real money is stored or transferred.'**
  String get transactionsTrainingNotice;

  /// No description provided for @filterModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get filterModule;

  /// No description provided for @filterDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get filterDirection;

  /// No description provided for @filterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @filterByDateUpper.
  ///
  /// In en, this message translates to:
  /// **'FILTER BY DATE'**
  String get filterByDateUpper;

  /// No description provided for @fromDateAfterToDate.
  ///
  /// In en, this message translates to:
  /// **'The From date cannot be after the To date.'**
  String get fromDateAfterToDate;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String fromDate(Object date);

  /// No description provided for @untilDate.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String untilDate(Object date);

  /// No description provided for @todayWithDate.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String todayWithDate(Object date);

  /// No description provided for @yesterdayWithDate.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {date}'**
  String yesterdayWithDate(Object date);

  /// No description provided for @weekdayWithDate.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {date}'**
  String weekdayWithDate(Object weekday, Object date);

  /// No description provided for @sharesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Share} other{{count} Shares}}'**
  String sharesCount(int count);

  /// No description provided for @memberSharesUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Member shares updated to 1 share.} other{Member shares updated to {count} shares.}}'**
  String memberSharesUpdated(int count);

  /// No description provided for @pendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get pendingApproval;

  /// No description provided for @viewRequest.
  ///
  /// In en, this message translates to:
  /// **'View request'**
  String get viewRequest;

  /// No description provided for @viewGroup.
  ///
  /// In en, this message translates to:
  /// **'View group'**
  String get viewGroup;

  /// No description provided for @reviewSchedule.
  ///
  /// In en, this message translates to:
  /// **'Review schedule'**
  String get reviewSchedule;

  /// No description provided for @manageGroup.
  ///
  /// In en, this message translates to:
  /// **'Manage group'**
  String get manageGroup;

  /// No description provided for @viewSchedule.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get viewSchedule;

  /// No description provided for @visibilityPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get visibilityPublic;

  /// No description provided for @visibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get visibilityPrivate;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusOpenForJoining.
  ///
  /// In en, this message translates to:
  /// **'Open for Joining'**
  String get statusOpenForJoining;

  /// No description provided for @statusFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get statusFull;

  /// No description provided for @statusReadyToStart.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start'**
  String get statusReadyToStart;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusSuspended;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @relationshipNotJoined.
  ///
  /// In en, this message translates to:
  /// **'Not Joined'**
  String get relationshipNotJoined;

  /// No description provided for @relationshipRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Request Pending'**
  String get relationshipRequestPending;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @relationshipInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get relationshipInvited;

  /// No description provided for @associationDetailsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Association details could not be found.'**
  String get associationDetailsNotFound;

  /// No description provided for @roleRequester.
  ///
  /// In en, this message translates to:
  /// **'Requester'**
  String get roleRequester;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @tabCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get tabCreated;

  /// No description provided for @tabJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get tabJoined;

  /// No description provided for @pendingActionInvitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get pendingActionInvitation;

  /// No description provided for @pendingActionJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Join Request'**
  String get pendingActionJoinRequest;

  /// No description provided for @jam3eteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete could not be found.'**
  String get jam3eteNotFound;

  /// No description provided for @invitationsOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the Jam3ete owner can access member invitations.'**
  String get invitationsOwnerOnly;

  /// No description provided for @invitationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Member invitations are currently unavailable.'**
  String get invitationsUnavailable;

  /// No description provided for @invitationDataIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The returned invitation information is incomplete or inconsistent.'**
  String get invitationDataIncomplete;

  /// No description provided for @invitationTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Invitation information is temporarily unavailable.'**
  String get invitationTemporarilyUnavailable;

  /// No description provided for @invitationsLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading invitations.'**
  String get invitationsLoadUnknown;

  /// No description provided for @invalidUsernameTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Username'**
  String get invalidUsernameTitle;

  /// No description provided for @invalidUsernameMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid username.'**
  String get invalidUsernameMessage;

  /// No description provided for @invalidShareCountTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Share Count'**
  String get invalidShareCountTitle;

  /// No description provided for @invalidInvitationShareCount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of shares for this invitation.'**
  String get invalidInvitationShareCount;

  /// No description provided for @userNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'User Not Found'**
  String get userNotFoundTitle;

  /// No description provided for @userNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No DARRA user was found with this username.'**
  String get userNotFoundMessage;

  /// No description provided for @alreadyMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Already a Member'**
  String get alreadyMemberTitle;

  /// No description provided for @userAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'This user is already a member of this Jam3ete.'**
  String get userAlreadyMember;

  /// No description provided for @invitationAlreadyPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Already Pending'**
  String get invitationAlreadyPendingTitle;

  /// No description provided for @invitationAlreadyPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'This user already has a pending invitation.'**
  String get invitationAlreadyPendingMessage;

  /// No description provided for @notEnoughSharesTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Enough Available Shares'**
  String get notEnoughSharesTitle;

  /// No description provided for @invitationSharesExceed.
  ///
  /// In en, this message translates to:
  /// **'The requested share count exceeds the currently available shares.'**
  String get invitationSharesExceed;

  /// No description provided for @actionNotAllowedTitle.
  ///
  /// In en, this message translates to:
  /// **'Action Not Allowed'**
  String get actionNotAllowedTitle;

  /// No description provided for @noPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to perform this action.'**
  String get noPermissionAction;

  /// No description provided for @invitationNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Not Found'**
  String get invitationNotFoundTitle;

  /// No description provided for @invitationNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This invitation no longer exists.'**
  String get invitationNoLongerExists;

  /// No description provided for @invitationDataChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Data Changed'**
  String get invitationDataChangedTitle;

  /// No description provided for @invitationInfoChanged.
  ///
  /// In en, this message translates to:
  /// **'The invitation information changed. Refresh and try again.'**
  String get invitationInfoChanged;

  /// No description provided for @invitationsReadOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations Are Read-only'**
  String get invitationsReadOnlyTitle;

  /// No description provided for @invitationsNotAllowedStatus.
  ///
  /// In en, this message translates to:
  /// **'New invitations are not allowed in the current Jam3ete status.'**
  String get invitationsNotAllowedStatus;

  /// No description provided for @actionTemporarilyUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Action Temporarily Unavailable'**
  String get actionTemporarilyUnavailableTitle;

  /// No description provided for @invitationActionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The invitation action could not be completed right now.'**
  String get invitationActionUnavailable;

  /// No description provided for @unableToProcessInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to Process Invitation'**
  String get unableToProcessInvitationTitle;

  /// No description provided for @invitationUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while processing this invitation.'**
  String get invitationUnexpectedError;

  /// No description provided for @sourcePrivateCode.
  ///
  /// In en, this message translates to:
  /// **'PRIVATE CODE'**
  String get sourcePrivateCode;

  /// No description provided for @joinRequestsShareTotalsInconsistent.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete share totals are inconsistent.'**
  String get joinRequestsShareTotalsInconsistent;

  /// No description provided for @joinRequestsDuplicateIds.
  ///
  /// In en, this message translates to:
  /// **'Duplicate join-request identifiers were returned.'**
  String get joinRequestsDuplicateIds;

  /// No description provided for @joinRequestsInvalidData.
  ///
  /// In en, this message translates to:
  /// **'One or more join requests contain invalid data.'**
  String get joinRequestsInvalidData;

  /// No description provided for @joinRequestsPermissionsInconsistent.
  ///
  /// In en, this message translates to:
  /// **'Join-request permissions are inconsistent.'**
  String get joinRequestsPermissionsInconsistent;

  /// No description provided for @joinRequestsOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the Jam3ete owner can review join requests.'**
  String get joinRequestsOwnerOnly;

  /// No description provided for @joinRequestsManagementUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Join-request management is currently unavailable.'**
  String get joinRequestsManagementUnavailable;

  /// No description provided for @joinRequestsTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Join requests are temporarily unavailable.'**
  String get joinRequestsTemporarilyUnavailable;

  /// No description provided for @joinRequestsDataInconsistent.
  ///
  /// In en, this message translates to:
  /// **'Join-request data is currently inconsistent.'**
  String get joinRequestsDataInconsistent;

  /// No description provided for @joinRequestsLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading join requests.'**
  String get joinRequestsLoadUnknown;

  /// No description provided for @joinRequestInvalid.
  ///
  /// In en, this message translates to:
  /// **'The join request is not valid.'**
  String get joinRequestInvalid;

  /// No description provided for @joinRequestNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to process this join request.'**
  String get joinRequestNotAllowed;

  /// No description provided for @joinRequestNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This join request no longer exists.'**
  String get joinRequestNoLongerExists;

  /// No description provided for @joinRequestNotEnoughShares.
  ///
  /// In en, this message translates to:
  /// **'There are not enough available shares for this request.'**
  String get joinRequestNotEnoughShares;

  /// No description provided for @joinRequestJam3eteChanged.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete changed while this request was being processed. Refresh and try again.'**
  String get joinRequestJam3eteChanged;

  /// No description provided for @joinRequestChangesNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete no longer allows join-request changes.'**
  String get joinRequestChangesNotAllowed;

  /// No description provided for @requestCouldNotBeProcessed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be processed right now.'**
  String get requestCouldNotBeProcessed;

  /// No description provided for @requestProcessingUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while processing the request.'**
  String get requestProcessingUnknown;

  /// No description provided for @managementNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to access this Jam3ete management area.'**
  String get managementNotAuthorized;

  /// No description provided for @managementActionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Management actions are currently unavailable.'**
  String get managementActionsUnavailable;

  /// No description provided for @managementDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Management data is temporarily unavailable.'**
  String get managementDataUnavailable;

  /// No description provided for @managementLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading management data.'**
  String get managementLoadUnknown;

  /// No description provided for @contributionNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get contributionNotStarted;

  /// No description provided for @sortTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn'**
  String get sortTurn;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get sortShares;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @turnsAssignedOf.
  ///
  /// In en, this message translates to:
  /// **'{assigned} of {total} turns assigned'**
  String turnsAssignedOf(Object assigned, Object total);

  /// No description provided for @turnNumber.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn}'**
  String turnNumber(Object turn);

  /// No description provided for @turnsList.
  ///
  /// In en, this message translates to:
  /// **'Turns {turns}'**
  String turnsList(Object turns);

  /// No description provided for @membersOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the Jam3ete owner can manage members and shares.'**
  String get membersOwnerOnly;

  /// No description provided for @membersManagementUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Members and shares management is currently unavailable.'**
  String get membersManagementUnavailable;

  /// No description provided for @memberDataIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The returned member information is incomplete or inconsistent.'**
  String get memberDataIncomplete;

  /// No description provided for @memberTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Member information is temporarily unavailable.'**
  String get memberTemporarilyUnavailable;

  /// No description provided for @membersLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading members and shares.'**
  String get membersLoadUnknown;

  /// No description provided for @invalidMemberShareCount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of shares for this member.'**
  String get invalidMemberShareCount;

  /// No description provided for @ownerShareRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner Share Required'**
  String get ownerShareRequiredTitle;

  /// No description provided for @ownerShareRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete owner must keep at least one share.'**
  String get ownerShareRequiredMessage;

  /// No description provided for @memberSharesExceedCapacity.
  ///
  /// In en, this message translates to:
  /// **'The requested share count exceeds the available capacity.'**
  String get memberSharesExceedCapacity;

  /// No description provided for @memberDataChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Member Data Changed'**
  String get memberDataChangedTitle;

  /// No description provided for @memberInfoChanged.
  ///
  /// In en, this message translates to:
  /// **'The member information changed. Refresh the screen and try again.'**
  String get memberInfoChanged;

  /// No description provided for @actionCouldNotComplete.
  ///
  /// In en, this message translates to:
  /// **'The action could not be completed. Please try again.'**
  String get actionCouldNotComplete;

  /// No description provided for @unableToUpdateMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to Update Member'**
  String get unableToUpdateMemberTitle;

  /// No description provided for @memberUpdateUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while updating this member.'**
  String get memberUpdateUnexpectedError;

  /// No description provided for @ownerReserved.
  ///
  /// In en, this message translates to:
  /// **'Owner Reserved'**
  String get ownerReserved;

  /// No description provided for @assigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get assigned;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @assignedOf.
  ///
  /// In en, this message translates to:
  /// **'{assigned} of {total} assigned'**
  String assignedOf(Object assigned, Object total);

  /// No description provided for @scheduleInvalidTotalShares.
  ///
  /// In en, this message translates to:
  /// **'The schedule has an invalid total share count.'**
  String get scheduleInvalidTotalShares;

  /// No description provided for @scheduleTurnCountMismatch.
  ///
  /// In en, this message translates to:
  /// **'The number of receiving turns does not match the total shares.'**
  String get scheduleTurnCountMismatch;

  /// No description provided for @scheduleDuplicateTurn.
  ///
  /// In en, this message translates to:
  /// **'The schedule contains a duplicated receiving turn.'**
  String get scheduleDuplicateTurn;

  /// No description provided for @scheduleInvalidTurnNumber.
  ///
  /// In en, this message translates to:
  /// **'The schedule contains an invalid receiving turn number.'**
  String get scheduleInvalidTurnNumber;

  /// No description provided for @scheduleInvalidAssignments.
  ///
  /// In en, this message translates to:
  /// **'One or more receiving-turn assignments are invalid.'**
  String get scheduleInvalidAssignments;

  /// No description provided for @scheduleUnknownMember.
  ///
  /// In en, this message translates to:
  /// **'A receiving turn is assigned to an unknown member.'**
  String get scheduleUnknownMember;

  /// No description provided for @scheduleMemberBeyondShares.
  ///
  /// In en, this message translates to:
  /// **'A member has more receiving turns than owned shares.'**
  String get scheduleMemberBeyondShares;

  /// No description provided for @scheduleSharesExceedCapacity.
  ///
  /// In en, this message translates to:
  /// **'Member shares exceed the Jam3ete share capacity.'**
  String get scheduleSharesExceedCapacity;

  /// No description provided for @scheduleOwnerMissing.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete owner is missing from the schedule members.'**
  String get scheduleOwnerMissing;

  /// No description provided for @scheduleMultipleOwners.
  ///
  /// In en, this message translates to:
  /// **'The schedule contains more than one Jam3ete owner.'**
  String get scheduleMultipleOwners;

  /// No description provided for @scheduleOwnerTurnMissing.
  ///
  /// In en, this message translates to:
  /// **'The owner reserved receiving turn is missing.'**
  String get scheduleOwnerTurnMissing;

  /// No description provided for @scheduleMultipleOwnerTurns.
  ///
  /// In en, this message translates to:
  /// **'The schedule contains more than one owner reserved turn.'**
  String get scheduleMultipleOwnerTurns;

  /// No description provided for @scheduleOwnerTurnNonOwner.
  ///
  /// In en, this message translates to:
  /// **'The owner reserved turn is assigned to a non-owner member.'**
  String get scheduleOwnerTurnNonOwner;

  /// No description provided for @creationPublicDescription.
  ///
  /// In en, this message translates to:
  /// **'Appears in the Public Jam3ete directory. Joining still requires your approval.'**
  String get creationPublicDescription;

  /// No description provided for @creationPrivateDescription.
  ///
  /// In en, this message translates to:
  /// **'Hidden from the public directory. Members access it using a private code or invitation.'**
  String get creationPrivateDescription;

  /// No description provided for @validationEnterJam3eteName.
  ///
  /// In en, this message translates to:
  /// **'Enter a Jam3ete name.'**
  String get validationEnterJam3eteName;

  /// No description provided for @validationJam3eteNameMin.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete name must contain at least {min} characters.'**
  String validationJam3eteNameMin(Object min);

  /// No description provided for @validationJam3eteNameMax.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete name must not exceed {max} characters.'**
  String validationJam3eteNameMax(Object max);

  /// No description provided for @validationEnterMonthlyReceiving.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly receiving amount.'**
  String get validationEnterMonthlyReceiving;

  /// No description provided for @validationMonthlyReceivingPositive.
  ///
  /// In en, this message translates to:
  /// **'The monthly receiving amount must be greater than zero.'**
  String get validationMonthlyReceivingPositive;

  /// No description provided for @validationMonthlyReceivingTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The monthly receiving amount is too large.'**
  String get validationMonthlyReceivingTooLarge;

  /// No description provided for @validationTotalSharesRange.
  ///
  /// In en, this message translates to:
  /// **'Total shares must be between {min} and {max}.'**
  String validationTotalSharesRange(Object min, Object max);

  /// No description provided for @validationSelectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select a start date.'**
  String get validationSelectStartDate;

  /// No description provided for @validationStartDateFuture.
  ///
  /// In en, this message translates to:
  /// **'The start date must be in the future.'**
  String get validationStartDateFuture;

  /// No description provided for @validationOwnerTurnRange.
  ///
  /// In en, this message translates to:
  /// **'Select an owner receiving turn between 1 and {total}.'**
  String validationOwnerTurnRange(Object total);

  /// No description provided for @validationEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a short Jam3ete description.'**
  String get validationEnterDescription;

  /// No description provided for @validationDescriptionMin.
  ///
  /// In en, this message translates to:
  /// **'The description must contain at least {min} characters.'**
  String validationDescriptionMin(Object min);

  /// No description provided for @validationDescriptionMax.
  ///
  /// In en, this message translates to:
  /// **'The description must not exceed {max} characters.'**
  String validationDescriptionMax(Object max);

  /// No description provided for @validationEnterConditions.
  ///
  /// In en, this message translates to:
  /// **'Enter the Jam3ete conditions.'**
  String get validationEnterConditions;

  /// No description provided for @validationConditionsMin.
  ///
  /// In en, this message translates to:
  /// **'The conditions must contain at least {min} characters.'**
  String validationConditionsMin(Object min);

  /// No description provided for @validationConditionsMax.
  ///
  /// In en, this message translates to:
  /// **'The conditions must not exceed {max} characters.'**
  String validationConditionsMax(Object max);

  /// No description provided for @draftNeedsAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Draft Needs Attention'**
  String get draftNeedsAttentionTitle;

  /// No description provided for @draftNeedsAttentionMessage.
  ///
  /// In en, this message translates to:
  /// **'Some creation information is missing or no longer valid. Return to the form and review the highlighted fields.'**
  String get draftNeedsAttentionMessage;

  /// No description provided for @creationNotCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Creation Could Not Be Completed'**
  String get creationNotCompletedTitle;

  /// No description provided for @creationConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'The creation information conflicts with the latest Jam3ete rules. Review the draft and try again.'**
  String get creationConflictMessage;

  /// No description provided for @creationConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete could not be created because the service could not be reached. Your draft is still saved.'**
  String get creationConnectionMessage;

  /// No description provided for @unableToCreateJam3eteTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to Create Jam3ete'**
  String get unableToCreateJam3eteTitle;

  /// No description provided for @creationServiceMessage.
  ///
  /// In en, this message translates to:
  /// **'The creation service could not complete the request. Your draft is still saved. Please try again.'**
  String get creationServiceMessage;

  /// No description provided for @creationUnexpectedMessage.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Your draft is still saved. Please try again.'**
  String get creationUnexpectedMessage;

  /// No description provided for @codeVerified.
  ///
  /// In en, this message translates to:
  /// **'Code Verified'**
  String get codeVerified;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid Code'**
  String get invalidCode;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Code Expired'**
  String get codeExpired;

  /// No description provided for @codeAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'Code Already Used'**
  String get codeAlreadyUsed;

  /// No description provided for @codeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Code Unavailable'**
  String get codeUnavailable;

  /// No description provided for @codeVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Code verified. Review the Jam3ete details before continuing.'**
  String get codeVerifiedMessage;

  /// No description provided for @codeInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'This code is invalid. Check the code and try again.'**
  String get codeInvalidMessage;

  /// No description provided for @codeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Ask the Jam3ete owner for a new code.'**
  String get codeExpiredMessage;

  /// No description provided for @codeAlreadyUsedMessage.
  ///
  /// In en, this message translates to:
  /// **'This code has already been used and cannot be used again.'**
  String get codeAlreadyUsedMessage;

  /// No description provided for @codeUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete code cannot currently be used.'**
  String get codeUnavailableMessage;

  /// No description provided for @filterStartingSoon.
  ///
  /// In en, this message translates to:
  /// **'Starting Soon'**
  String get filterStartingSoon;

  /// No description provided for @filterFewSharesLeft.
  ///
  /// In en, this message translates to:
  /// **'Few Shares Left'**
  String get filterFewSharesLeft;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @signInToViewInvitations.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to view your Jam3ete invitations.'**
  String get signInToViewInvitations;

  /// No description provided for @receivedInvitationsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your Jam3ete invitations are temporarily unavailable.'**
  String get receivedInvitationsUnavailable;

  /// No description provided for @receivedInvitationsLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your invitations.'**
  String get receivedInvitationsLoadUnknown;

  /// No description provided for @invitationAlreadyProcessedTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Already Processed'**
  String get invitationAlreadyProcessedTitle;

  /// No description provided for @invitationAlreadyProcessedMessage.
  ///
  /// In en, this message translates to:
  /// **'This invitation has already been accepted, declined, cancelled, or expired.'**
  String get invitationAlreadyProcessedMessage;

  /// No description provided for @invitationExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Expired'**
  String get invitationExpiredTitle;

  /// No description provided for @invitationNoLongerActive.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer active.'**
  String get invitationNoLongerActive;

  /// No description provided for @youAreAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this Jam3ete.'**
  String get youAreAlreadyMember;

  /// No description provided for @sharesNoLongerAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Shares No Longer Available'**
  String get sharesNoLongerAvailableTitle;

  /// No description provided for @notEnoughSharesToAccept.
  ///
  /// In en, this message translates to:
  /// **'There are not enough available shares to accept this invitation.'**
  String get notEnoughSharesToAccept;

  /// No description provided for @notAllowedRespondInvitation.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to respond to this invitation.'**
  String get notAllowedRespondInvitation;

  /// No description provided for @invitationUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Unavailable'**
  String get invitationUnavailableTitle;

  /// No description provided for @invitationAcceptanceNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete no longer allows invitation acceptance.'**
  String get invitationAcceptanceNotAllowed;

  /// No description provided for @invitationChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Changed'**
  String get invitationChangedTitle;

  /// No description provided for @joinRequestCouldNotProcessNow.
  ///
  /// In en, this message translates to:
  /// **'The join request could not be processed right now.'**
  String get joinRequestCouldNotProcessNow;

  /// No description provided for @joinRequestIsInvalid.
  ///
  /// In en, this message translates to:
  /// **'The join request is invalid.'**
  String get joinRequestIsInvalid;

  /// No description provided for @pendingJoinRequestInvalid.
  ///
  /// In en, this message translates to:
  /// **'The pending join request is invalid.'**
  String get pendingJoinRequestInvalid;

  /// No description provided for @withdrawalNotAllowedAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal is not allowed after the association starts.'**
  String get withdrawalNotAllowedAfterStart;

  /// No description provided for @sharesNoLongerAvailableToWithdraw.
  ///
  /// In en, this message translates to:
  /// **'One or more selected shares are no longer available to withdraw.'**
  String get sharesNoLongerAvailableToWithdraw;

  /// No description provided for @associationCannotBeCancelled.
  ///
  /// In en, this message translates to:
  /// **'This association can no longer be cancelled.'**
  String get associationCannotBeCancelled;

  /// No description provided for @associationChanged.
  ///
  /// In en, this message translates to:
  /// **'The association changed. Refresh and try again.'**
  String get associationChanged;

  /// No description provided for @actionCouldNotCompleteConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this action. Check your connection and try again.'**
  String get actionCouldNotCompleteConnection;

  /// No description provided for @memberRemovedSharesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Member removed and their shares are available again.'**
  String get memberRemovedSharesAvailable;

  /// No description provided for @scheduleInconsistentData.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule contains inconsistent data.'**
  String get scheduleInconsistentData;

  /// No description provided for @scheduleNotAllowedManage.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to manage the receiving schedule.'**
  String get scheduleNotAllowedManage;

  /// No description provided for @scheduleCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule could not be loaded.'**
  String get scheduleCouldNotLoad;

  /// No description provided for @scheduleNotReadyToSave.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule is not ready to be saved.'**
  String get scheduleNotReadyToSave;

  /// No description provided for @scheduleReadOnlyStatus.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule is read-only for the current Jam3ete status.'**
  String get scheduleReadOnlyStatus;

  /// No description provided for @scheduleChangedReload.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule changed. Reload it before saving again.'**
  String get scheduleChangedReload;

  /// No description provided for @savedScheduleInconsistent.
  ///
  /// In en, this message translates to:
  /// **'The saved receiving schedule contains inconsistent data.'**
  String get savedScheduleInconsistent;

  /// No description provided for @scheduleCouldNotSave.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule could not be saved.'**
  String get scheduleCouldNotSave;

  /// No description provided for @jam3eteCouldNotBeFound.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete could not be found.'**
  String get jam3eteCouldNotBeFound;

  /// No description provided for @scheduleTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule is temporarily unavailable.'**
  String get scheduleTemporarilyUnavailable;

  /// No description provided for @scheduleInvalid.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule is invalid.'**
  String get scheduleInvalid;

  /// No description provided for @scheduleNotAllowedSave.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to save the receiving schedule.'**
  String get scheduleNotAllowedSave;

  /// No description provided for @scheduleCouldNotSaveNow.
  ///
  /// In en, this message translates to:
  /// **'The receiving schedule could not be saved right now.'**
  String get scheduleCouldNotSaveNow;

  /// No description provided for @scheduleManagementDisabled.
  ///
  /// In en, this message translates to:
  /// **'Receiving schedule management is currently disabled.'**
  String get scheduleManagementDisabled;

  /// No description provided for @scheduleNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete or receiving schedule no longer exists.'**
  String get scheduleNoLongerExists;

  /// No description provided for @joinCodeNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'The join code is not available.'**
  String get joinCodeNotAvailable;

  /// No description provided for @joinCodeCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'The join code could not be copied. Please try again.'**
  String get joinCodeCopyFailed;

  /// No description provided for @invitationInfoNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'The invitation information is not available.'**
  String get invitationInfoNotAvailable;

  /// No description provided for @invitationShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be shared. Please try again.'**
  String get invitationShareFailed;

  /// No description provided for @invitationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invitation} other{{count} invitations}}'**
  String invitationsCount(int count);

  /// No description provided for @requestsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request} other{{count} requests}}'**
  String requestsCount(int count);

  /// No description provided for @sharesCountLower.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share} other{{count} shares}}'**
  String sharesCountLower(int count);

  /// No description provided for @joinRequestApprovedTurnsNeeded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} approved successfully. 1 receiving turn still needs assignment.} other{{name} approved successfully. {count} receiving turns still need assignment.}}'**
  String joinRequestApprovedTurnsNeeded(Object name, int count);

  /// No description provided for @acceptInvitationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Accept Invitation?'**
  String get acceptInvitationQuestion;

  /// No description provided for @acceptInvitationJoinMessage.
  ///
  /// In en, this message translates to:
  /// **'You will join {association} with {shares}. Receiving turns will be assigned later by the Jam3ete owner.'**
  String acceptInvitationJoinMessage(Object association, Object shares);

  /// No description provided for @acceptInvitation.
  ///
  /// In en, this message translates to:
  /// **'Accept Invitation'**
  String get acceptInvitation;

  /// No description provided for @invitationAcceptedMember.
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted. You are now a member of {association}.'**
  String invitationAcceptedMember(Object association);

  /// No description provided for @declineInvitationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Decline Invitation?'**
  String get declineInvitationQuestion;

  /// No description provided for @declineInvitationJoinMessage.
  ///
  /// In en, this message translates to:
  /// **'You will not join {association}. This invitation will move to your history.'**
  String declineInvitationJoinMessage(Object association);

  /// No description provided for @declineInvitation.
  ///
  /// In en, this message translates to:
  /// **'Decline Invitation'**
  String get declineInvitation;

  /// No description provided for @invitationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined.'**
  String get invitationDeclined;

  /// No description provided for @invitationActionNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'The invitation action could not be completed.'**
  String get invitationActionNotCompleted;

  /// No description provided for @keepInvitation.
  ///
  /// In en, this message translates to:
  /// **'Keep Invitation'**
  String get keepInvitation;

  /// No description provided for @yourInvitations.
  ///
  /// In en, this message translates to:
  /// **'Your Invitations'**
  String get yourInvitations;

  /// No description provided for @yourInvitationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Review invitations sent to you and decide whether you want to join each Jam3ete.'**
  String get yourInvitationsIntro;

  /// No description provided for @selectJam3eteStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select Jam3ete start date'**
  String get selectJam3eteStartDate;

  /// No description provided for @discardCreationDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard creation draft?'**
  String get discardCreationDraftTitle;

  /// No description provided for @discardCreationDraftMessage.
  ///
  /// In en, this message translates to:
  /// **'Your entered Jam3ete information will be lost.'**
  String get discardCreationDraftMessage;

  /// No description provided for @discardDraft.
  ///
  /// In en, this message translates to:
  /// **'Discard Draft'**
  String get discardDraft;

  /// No description provided for @reviewHighlightedFields.
  ///
  /// In en, this message translates to:
  /// **'Review the highlighted fields before continuing.'**
  String get reviewHighlightedFields;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @basicInformationDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a clear name and decide how members can discover this Jam3ete.'**
  String get basicInformationDescription;

  /// No description provided for @jam3eteNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Name'**
  String get jam3eteNameLabel;

  /// No description provided for @jam3eteNameHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Future Builders'**
  String get jam3eteNameHint;

  /// No description provided for @financialConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Financial Configuration'**
  String get financialConfiguration;

  /// No description provided for @financialConfigurationDescription.
  ///
  /// In en, this message translates to:
  /// **'Set the amount received each month and the total number of shares.'**
  String get financialConfigurationDescription;

  /// No description provided for @monthlyReceivingAmount.
  ///
  /// In en, this message translates to:
  /// **'Monthly Receiving Amount'**
  String get monthlyReceivingAmount;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get enterAmount;

  /// No description provided for @scheduleConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Schedule Configuration'**
  String get scheduleConfiguration;

  /// No description provided for @scheduleConfigurationDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the planned start date and the owner receiving turn.'**
  String get scheduleConfigurationDescription;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @clearStartDate.
  ///
  /// In en, this message translates to:
  /// **'Clear start date'**
  String get clearStartDate;

  /// No description provided for @selectFutureDate.
  ///
  /// In en, this message translates to:
  /// **'Select a future date'**
  String get selectFutureDate;

  /// No description provided for @ownerReceivingTurn.
  ///
  /// In en, this message translates to:
  /// **'Owner Receiving Turn'**
  String get ownerReceivingTurn;

  /// No description provided for @selectAvailableOwnerTurn.
  ///
  /// In en, this message translates to:
  /// **'Select an available owner receiving turn.'**
  String get selectAvailableOwnerTurn;

  /// No description provided for @ownerTurnNote.
  ///
  /// In en, this message translates to:
  /// **'This turn belongs to the owner. Other members do not select their receiving turns.'**
  String get ownerTurnNote;

  /// No description provided for @descriptionAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Description and Conditions'**
  String get descriptionAndConditions;

  /// No description provided for @descriptionAndConditionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Explain the purpose separately from the membership rules.'**
  String get descriptionAndConditionsIntro;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the purpose of this Jam3ete.'**
  String get descriptionHint;

  /// No description provided for @conditionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get conditionsLabel;

  /// No description provided for @conditionsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the membership and commitment rules.'**
  String get conditionsHint;

  /// No description provided for @createTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: all financial activity and future deductions are simulated.'**
  String get createTrainingNotice;

  /// No description provided for @reviewJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Review Jam3ete'**
  String get reviewJam3ete;

  /// No description provided for @nothingCreatedUntilConfirm.
  ///
  /// In en, this message translates to:
  /// **'Nothing will be created until you confirm the information on the review screen.'**
  String get nothingCreatedUntilConfirm;

  /// No description provided for @newJam3eteUpper.
  ///
  /// In en, this message translates to:
  /// **'NEW JAM3ETE'**
  String get newJam3eteUpper;

  /// No description provided for @buildYourJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Build your Jam3ete'**
  String get buildYourJam3ete;

  /// No description provided for @buildYourJam3eteIntro.
  ///
  /// In en, this message translates to:
  /// **'Configure the group now and review everything before creation.'**
  String get buildYourJam3eteIntro;

  /// No description provided for @invitationAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Invitation Access Required'**
  String get invitationAccessRequired;

  /// No description provided for @invitationSentTo.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {name}.'**
  String invitationSentTo(Object name);

  /// No description provided for @cancelInvitationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel Invitation?'**
  String get cancelInvitationQuestion;

  /// No description provided for @cancelInvitationMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancel the pending invitation sent to {name}?'**
  String cancelInvitationMessage(Object name);

  /// No description provided for @cancelInvitation.
  ///
  /// In en, this message translates to:
  /// **'Cancel Invitation'**
  String get cancelInvitation;

  /// No description provided for @invitationCancelledFor.
  ///
  /// In en, this message translates to:
  /// **'{name} invitation cancelled.'**
  String invitationCancelledFor(Object name);

  /// No description provided for @privateJoinCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Private join code copied.'**
  String get privateJoinCodeCopied;

  /// No description provided for @joinPrivateCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Join {name} on DARRA using private code {code}.'**
  String joinPrivateCodeMessage(Object name, Object code);

  /// No description provided for @shareInvitation.
  ///
  /// In en, this message translates to:
  /// **'Share Invitation'**
  String get shareInvitation;

  /// No description provided for @shareInvitationIntro.
  ///
  /// In en, this message translates to:
  /// **'Copy this invitation message and share it using any app.'**
  String get shareInvitationIntro;

  /// No description provided for @invitationMessageCopied.
  ///
  /// In en, this message translates to:
  /// **'Invitation message copied.'**
  String get invitationMessageCopied;

  /// No description provided for @copyInvitationMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy Invitation Message'**
  String get copyInvitationMessage;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @jam3eteNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Not Found'**
  String get jam3eteNotFoundTitle;

  /// No description provided for @invitationsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations Unavailable'**
  String get invitationsUnavailableTitle;

  /// No description provided for @invitationDataNeedsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Invitation Data Needs Refresh'**
  String get invitationDataNeedsRefresh;

  /// No description provided for @couldNotLoadInvitations.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Invitations'**
  String get couldNotLoadInvitations;

  /// No description provided for @invitationsPrivateOnly.
  ///
  /// In en, this message translates to:
  /// **'Member invitations are available only for private Jam3ete groups.'**
  String get invitationsPrivateOnly;

  /// No description provided for @allSharesFilledInvitationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'All shares are currently filled. New invitations are disabled until capacity becomes available.'**
  String get allSharesFilledInvitationsDisabled;

  /// No description provided for @invitationsNotAllowedLifecycle.
  ///
  /// In en, this message translates to:
  /// **'New invitations and invitation cancellations are not allowed in the current Jam3ete status.'**
  String get invitationsNotAllowedLifecycle;

  /// No description provided for @sentInvitations.
  ///
  /// In en, this message translates to:
  /// **'Sent Invitations'**
  String get sentInvitations;

  /// No description provided for @inviteTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: invitations, memberships, shares, and private access codes are simulated.'**
  String get inviteTrainingNotice;

  /// No description provided for @goToManagement.
  ///
  /// In en, this message translates to:
  /// **'Go to Management'**
  String get goToManagement;

  /// No description provided for @backToJam3eteHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Jam3ete Home'**
  String get backToJam3eteHome;

  /// No description provided for @jam3eteCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete code copied.'**
  String get jam3eteCodeCopied;

  /// No description provided for @joinCodeCouldNotBeCopied.
  ///
  /// In en, this message translates to:
  /// **'The join code could not be copied.'**
  String get joinCodeCouldNotBeCopied;

  /// No description provided for @inviteTo.
  ///
  /// In en, this message translates to:
  /// **'Invite to {name}'**
  String inviteTo(Object name);

  /// No description provided for @joinOnDarraSubject.
  ///
  /// In en, this message translates to:
  /// **'Join {name} on DARRA'**
  String joinOnDarraSubject(Object name);

  /// No description provided for @invitationCouldNotBeShared.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be shared.'**
  String get invitationCouldNotBeShared;

  /// No description provided for @shareMessagePrivate.
  ///
  /// In en, this message translates to:
  /// **'Join \"{name}\" on DARRA using code {code}.\n\nOpen DARRA → Jam3ete → Join by Code.\n\nYour request will be sent to the owner for approval.'**
  String shareMessagePrivate(Object name, Object code);

  /// No description provided for @shareMessagePublic.
  ///
  /// In en, this message translates to:
  /// **'Join \"{name}\" on DARRA.\n\nOpen DARRA → Jam3ete → Public Jam3ete, then search for \"{name2}\".\n\nYour request will be sent to the owner for approval.'**
  String shareMessagePublic(Object name, Object name2);

  /// No description provided for @createdSummary.
  ///
  /// In en, this message translates to:
  /// **'Created Summary'**
  String get createdSummary;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @monthlyContribution.
  ///
  /// In en, this message translates to:
  /// **'Monthly Contribution'**
  String get monthlyContribution;

  /// No description provided for @availableShares.
  ///
  /// In en, this message translates to:
  /// **'Available Shares'**
  String get availableShares;

  /// No description provided for @ownerApprovalStillRequired.
  ///
  /// In en, this message translates to:
  /// **'Owner approval is still required'**
  String get ownerApprovalStillRequired;

  /// No description provided for @jam3eteNowDiscoverable.
  ///
  /// In en, this message translates to:
  /// **'Your Jam3ete is now discoverable'**
  String get jam3eteNowDiscoverable;

  /// No description provided for @shareCodeTrustedNote.
  ///
  /// In en, this message translates to:
  /// **'Share the join code only with people you trust. Every join request must still be approved by you.'**
  String get shareCodeTrustedNote;

  /// No description provided for @publicDirectoryNote.
  ///
  /// In en, this message translates to:
  /// **'Members can find your Jam3ete in the public directory. Every join request must still be approved by you.'**
  String get publicDirectoryNote;

  /// No description provided for @paymentsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: all payments and wallet activity are simulated.'**
  String get paymentsTrainingNotice;

  /// No description provided for @creationResultNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Creation Result Not Available'**
  String get creationResultNotAvailable;

  /// No description provided for @creationResultNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The creation result is no longer available on this device. Open Jam3ete Home to view your Jam3ete groups.'**
  String get creationResultNotAvailableMessage;

  /// No description provided for @goToJam3eteHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Jam3ete Home'**
  String get goToJam3eteHome;

  /// No description provided for @joinRequestSentToOwner.
  ///
  /// In en, this message translates to:
  /// **'Your join request was sent to the Jam3ete owner.'**
  String get joinRequestSentToOwner;

  /// No description provided for @joinRequestNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This join request is no longer available.'**
  String get joinRequestNoLongerAvailable;

  /// No description provided for @cancelJoinRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel Join Request?'**
  String get cancelJoinRequestQuestion;

  /// No description provided for @cancelJoinRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Your pending request will be cancelled. You may submit a new request later if shares remain available.'**
  String get cancelJoinRequestMessage;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get cancelRequest;

  /// No description provided for @joinRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Your join request was cancelled.'**
  String get joinRequestCancelled;

  /// No description provided for @invitationNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer available.'**
  String get invitationNoLongerAvailable;

  /// No description provided for @acceptInvitationDetailsMessage.
  ///
  /// In en, this message translates to:
  /// **'You will become a member of this Jam3ete. Your receiving turn will be assigned later by the Jam3ete owner.'**
  String get acceptInvitationDetailsMessage;

  /// No description provided for @declineInvitationDetailsMessage.
  ///
  /// In en, this message translates to:
  /// **'You will not become a member of this Jam3ete group. The invitation will move to your history.'**
  String get declineInvitationDetailsMessage;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @capacityAndParticipation.
  ///
  /// In en, this message translates to:
  /// **'Capacity & Participation'**
  String get capacityAndParticipation;

  /// No description provided for @totalSharesLower.
  ///
  /// In en, this message translates to:
  /// **'Total shares'**
  String get totalSharesLower;

  /// No description provided for @filledSharesLower.
  ///
  /// In en, this message translates to:
  /// **'Filled shares'**
  String get filledSharesLower;

  /// No description provided for @approvedMembersLower.
  ///
  /// In en, this message translates to:
  /// **'Approved members'**
  String get approvedMembersLower;

  /// No description provided for @availableSharesLower.
  ///
  /// In en, this message translates to:
  /// **'Available shares'**
  String get availableSharesLower;

  /// No description provided for @conditionsAndDescription.
  ///
  /// In en, this message translates to:
  /// **'Conditions & Description'**
  String get conditionsAndDescription;

  /// No description provided for @detailsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: all shares, contributions, balances, and transfers are simulated.'**
  String get detailsTrainingNotice;

  /// No description provided for @jam3eteGroupNotFound.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete group could not be found.'**
  String get jam3eteGroupNotFound;

  /// No description provided for @couldNotLoadInfo.
  ///
  /// In en, this message translates to:
  /// **'We could not load this information.'**
  String get couldNotLoadInfo;

  /// No description provided for @mayNoLongerBeAvailable.
  ///
  /// In en, this message translates to:
  /// **'It may no longer be available.'**
  String get mayNoLongerBeAvailable;

  /// No description provided for @checkConnectionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnectionTryAgain;

  /// No description provided for @myJam3eteGroups.
  ///
  /// In en, this message translates to:
  /// **'My Jam3ete Groups'**
  String get myJam3eteGroups;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs Attention'**
  String get needsAttention;

  /// No description provided for @socialSavingsUpper.
  ///
  /// In en, this message translates to:
  /// **'SOCIAL SAVINGS'**
  String get socialSavingsUpper;

  /// No description provided for @communityPools.
  ///
  /// In en, this message translates to:
  /// **'Community Pools'**
  String get communityPools;

  /// No description provided for @jam3eteHomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Manage your Jam3ete groups, contributions, members, and receiving cycles with clear simulated tracking.'**
  String get jam3eteHomeIntro;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @browsePublic.
  ///
  /// In en, this message translates to:
  /// **'Browse Public'**
  String get browsePublic;

  /// No description provided for @noCreatedJam3ete.
  ///
  /// In en, this message translates to:
  /// **'You have not created any Jam3ete groups yet.'**
  String get noCreatedJam3ete;

  /// No description provided for @noJoinedJam3ete.
  ///
  /// In en, this message translates to:
  /// **'You have not joined any Jam3ete groups yet.'**
  String get noJoinedJam3ete;

  /// No description provided for @noPendingJam3eteRequests.
  ///
  /// In en, this message translates to:
  /// **'You have no pending Jam3ete requests.'**
  String get noPendingJam3eteRequests;

  /// No description provided for @couldNotLoadJam3eteInfo.
  ///
  /// In en, this message translates to:
  /// **'We could not load your Jam3ete information.'**
  String get couldNotLoadJam3eteInfo;

  /// No description provided for @jam3eteTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — all Jam3ete activity is simulated.'**
  String get jam3eteTrainingNotice;

  /// No description provided for @managementAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Management Access Required'**
  String get managementAccessRequired;

  /// No description provided for @managementOwnerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the Jam3ete owner can access this management area.'**
  String get managementOwnerOnly;

  /// No description provided for @managementUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Management Unavailable'**
  String get managementUnavailable;

  /// No description provided for @couldNotLoadManagement.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Management'**
  String get couldNotLoadManagement;

  /// No description provided for @managementHub.
  ///
  /// In en, this message translates to:
  /// **'Management Hub'**
  String get managementHub;

  /// No description provided for @ownerViewUpper.
  ///
  /// In en, this message translates to:
  /// **'OWNER VIEW'**
  String get ownerViewUpper;

  /// No description provided for @memberViewUpper.
  ///
  /// In en, this message translates to:
  /// **'MEMBER VIEW'**
  String get memberViewUpper;

  /// No description provided for @awaitingReview.
  ///
  /// In en, this message translates to:
  /// **'{count} awaiting review'**
  String awaitingReview(Object count);

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get noPendingRequests;

  /// No description provided for @sharePrivateJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Share private join code'**
  String get sharePrivateJoinCode;

  /// No description provided for @invitationsUnavailableLower.
  ///
  /// In en, this message translates to:
  /// **'Invitations unavailable'**
  String get invitationsUnavailableLower;

  /// No description provided for @sharePublicJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Share public Jam3ete'**
  String get sharePublicJam3ete;

  /// No description provided for @membersAndShares.
  ///
  /// In en, this message translates to:
  /// **'Members & Shares'**
  String get membersAndShares;

  /// No description provided for @activeMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active members'**
  String activeMembersCount(Object count);

  /// No description provided for @receivingSchedule.
  ///
  /// In en, this message translates to:
  /// **'Receiving Schedule'**
  String get receivingSchedule;

  /// No description provided for @viewReceivingTurns.
  ///
  /// In en, this message translates to:
  /// **'View receiving turns'**
  String get viewReceivingTurns;

  /// No description provided for @joinRequests.
  ///
  /// In en, this message translates to:
  /// **'Join Requests'**
  String get joinRequests;

  /// No description provided for @inviteMembers.
  ///
  /// In en, this message translates to:
  /// **'Invite Members'**
  String get inviteMembers;

  /// No description provided for @managementTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: all members, shares, schedules, payments, and wallet activity are simulated.'**
  String get managementTrainingNotice;

  /// No description provided for @unableToValidateCode.
  ///
  /// In en, this message translates to:
  /// **'Unable to validate the code right now. Please try again.'**
  String get unableToValidateCode;

  /// No description provided for @enterValidJam3eteCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-character Jam3ete code.'**
  String get enterValidJam3eteCode;

  /// No description provided for @noAvailableSharesJam3ete.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete does not currently have any available shares.'**
  String get noAvailableSharesJam3ete;

  /// No description provided for @unableToSubmitJoinRequestNow.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit your join request right now. Please try again.'**
  String get unableToSubmitJoinRequestNow;

  /// No description provided for @alreadyPendingRequest.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending request for this Jam3ete.'**
  String get alreadyPendingRequest;

  /// No description provided for @requestedSharesNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'The requested shares are no longer available.'**
  String get requestedSharesNoLongerAvailable;

  /// No description provided for @notAcceptingJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete is not accepting join requests right now.'**
  String get notAcceptingJoinRequests;

  /// No description provided for @notPermittedRequestMembership.
  ///
  /// In en, this message translates to:
  /// **'You are not permitted to request membership in this Jam3ete.'**
  String get notPermittedRequestMembership;

  /// No description provided for @jam3eteNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete is no longer available.'**
  String get jam3eteNoLongerAvailable;

  /// No description provided for @joinCodeNoLongerValid.
  ///
  /// In en, this message translates to:
  /// **'This join code is no longer valid. Please validate the code again.'**
  String get joinCodeNoLongerValid;

  /// No description provided for @unableToSubmitJoinRequestConnection.
  ///
  /// In en, this message translates to:
  /// **'Unable to submit your join request. Check your connection and try again.'**
  String get unableToSubmitJoinRequestConnection;

  /// No description provided for @privateJam3eteCode.
  ///
  /// In en, this message translates to:
  /// **'Private Jam3ete Code'**
  String get privateJam3eteCode;

  /// No description provided for @enterSixCharCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-character code shared with you by the Jam3ete owner.'**
  String get enterSixCharCode;

  /// No description provided for @clearCode.
  ///
  /// In en, this message translates to:
  /// **'Clear code'**
  String get clearCode;

  /// No description provided for @validatingCode.
  ///
  /// In en, this message translates to:
  /// **'Validating Code...'**
  String get validatingCode;

  /// No description provided for @validateCode.
  ///
  /// In en, this message translates to:
  /// **'Validate Code'**
  String get validateCode;

  /// No description provided for @validationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Validation Unavailable'**
  String get validationUnavailable;

  /// No description provided for @editCode.
  ///
  /// In en, this message translates to:
  /// **'Edit Code'**
  String get editCode;

  /// No description provided for @jam3etePreview.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Preview'**
  String get jam3etePreview;

  /// No description provided for @codeVerifiedLower.
  ///
  /// In en, this message translates to:
  /// **'Code verified'**
  String get codeVerifiedLower;

  /// No description provided for @chooseSharesToRequest.
  ///
  /// In en, this message translates to:
  /// **'Choose the number of shares you want to request. The Jam3ete owner must approve the request before membership is created.'**
  String get chooseSharesToRequest;

  /// No description provided for @submittingRequest.
  ///
  /// In en, this message translates to:
  /// **'Submitting Request...'**
  String get submittingRequest;

  /// No description provided for @selectSharesAndRequest.
  ///
  /// In en, this message translates to:
  /// **'Select Shares & Request to Join'**
  String get selectSharesAndRequest;

  /// No description provided for @requestNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request Not Submitted'**
  String get requestNotSubmitted;

  /// No description provided for @joinPrivateJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Join a Private Jam3ete'**
  String get joinPrivateJam3ete;

  /// No description provided for @joinPrivateJam3eteIntro.
  ///
  /// In en, this message translates to:
  /// **'Validate your code, review the safe group summary, select your shares, and send a request to the owner.'**
  String get joinPrivateJam3eteIntro;

  /// No description provided for @codeFormatNote.
  ///
  /// In en, this message translates to:
  /// **'Codes contain 6 uppercase letters or numbers and are single-use.'**
  String get codeFormatNote;

  /// No description provided for @joinRequestsAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Join Requests Access Required'**
  String get joinRequestsAccessRequired;

  /// No description provided for @approveJoinRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Approve Join Request?'**
  String get approveJoinRequestQuestion;

  /// No description provided for @approveJoinRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Approve {name}? This will add {name2} as a member with {shares}.'**
  String approveJoinRequestMessage(Object name, Object name2, Object shares);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @rejectJoinRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject Join Request?'**
  String get rejectJoinRequestQuestion;

  /// No description provided for @rejectJoinRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'Reject {name}\'s join request?'**
  String rejectJoinRequestMessage(Object name);

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @applicantRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} was rejected.'**
  String applicantRejected(Object name);

  /// No description provided for @assignTurn.
  ///
  /// In en, this message translates to:
  /// **'Assign Turn'**
  String get assignTurn;

  /// No description provided for @joinRequestsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Requests Unavailable'**
  String get joinRequestsUnavailableTitle;

  /// No description provided for @couldNotLoadRequests.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Requests'**
  String get couldNotLoadRequests;

  /// No description provided for @requestDataNeedsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Request Data Needs Refresh'**
  String get requestDataNeedsRefresh;

  /// No description provided for @currentQueue.
  ///
  /// In en, this message translates to:
  /// **'Current Queue'**
  String get currentQueue;

  /// No description provided for @joinRequestsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: join requests, memberships, shares, and receiving turns are simulated.'**
  String get joinRequestsTrainingNotice;

  /// No description provided for @membersManagementAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Members Management Access Required'**
  String get membersManagementAccessRequired;

  /// No description provided for @membersManagementUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Members Management Unavailable'**
  String get membersManagementUnavailableTitle;

  /// No description provided for @memberDataUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Member Data Unavailable'**
  String get memberDataUnavailableTitle;

  /// No description provided for @couldNotLoadMembers.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Members'**
  String get couldNotLoadMembers;

  /// No description provided for @memberInformationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Member information updated.'**
  String get memberInformationUpdated;

  /// No description provided for @backToManagement.
  ///
  /// In en, this message translates to:
  /// **'Back to management'**
  String get backToManagement;

  /// No description provided for @ownerManagement.
  ///
  /// In en, this message translates to:
  /// **'Owner management'**
  String get ownerManagement;

  /// No description provided for @inviteMembersLower.
  ///
  /// In en, this message translates to:
  /// **'Invite members'**
  String get inviteMembersLower;

  /// No description provided for @invitationsCurrentlyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Invitations are currently unavailable'**
  String get invitationsCurrentlyUnavailable;

  /// No description provided for @searchPublicJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Search public Jam3ete groups'**
  String get searchPublicJam3ete;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @couldNotLoadPublicJam3ete.
  ///
  /// In en, this message translates to:
  /// **'We could not load public Jam3ete groups.'**
  String get couldNotLoadPublicJam3ete;

  /// No description provided for @noPublicJam3eteMatch.
  ///
  /// In en, this message translates to:
  /// **'No public Jam3ete groups match your search or filters.'**
  String get noPublicJam3eteMatch;

  /// No description provided for @noPublicJam3eteAvailable.
  ///
  /// In en, this message translates to:
  /// **'No public Jam3ete groups are available right now.'**
  String get noPublicJam3eteAvailable;

  /// No description provided for @clearFiltersTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Clear the filters and try again.'**
  String get clearFiltersTryAgain;

  /// No description provided for @createNewTrainingJam3ete.
  ///
  /// In en, this message translates to:
  /// **'You can create a new training Jam3ete group instead.'**
  String get createNewTrainingJam3ete;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @scheduleManagementAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Schedule Management Access Required'**
  String get scheduleManagementAccessRequired;

  /// No description provided for @scheduleManagementUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Schedule Management Unavailable'**
  String get scheduleManagementUnavailable;

  /// No description provided for @couldNotLoadSchedule.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Schedule'**
  String get couldNotLoadSchedule;

  /// No description provided for @scheduleDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Schedule Data Unavailable'**
  String get scheduleDataUnavailable;

  /// No description provided for @scheduleSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Receiving schedule saved successfully.'**
  String get scheduleSavedSuccessfully;

  /// No description provided for @memberCannotBeAssignedTurn.
  ///
  /// In en, this message translates to:
  /// **'This member cannot be assigned to the selected turn.'**
  String get memberCannotBeAssignedTurn;

  /// No description provided for @turnCannotBeCleared.
  ///
  /// In en, this message translates to:
  /// **'This receiving turn cannot be cleared.'**
  String get turnCannotBeCleared;

  /// No description provided for @discardScheduleChangesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Discard schedule changes?'**
  String get discardScheduleChangesQuestion;

  /// No description provided for @discardScheduleChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved receiving-turn assignments. Leaving now will discard those changes.'**
  String get discardScheduleChangesMessage;

  /// No description provided for @assignTurnForEveryShare.
  ///
  /// In en, this message translates to:
  /// **'Assign one receiving turn for every share'**
  String get assignTurnForEveryShare;

  /// No description provided for @scheduleInformation.
  ///
  /// In en, this message translates to:
  /// **'Schedule information'**
  String get scheduleInformation;

  /// No description provided for @scheduleInformationMessage.
  ///
  /// In en, this message translates to:
  /// **'Each share requires exactly one receiving turn. The owner turn selected during Jam3ete creation is reserved and cannot be changed.'**
  String get scheduleInformationMessage;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got It'**
  String get gotIt;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @creatingJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Creating Jam3ete...'**
  String get creatingJam3ete;

  /// No description provided for @confirmAndCreate.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Create'**
  String get confirmAndCreate;

  /// No description provided for @creationDraftNotFound.
  ///
  /// In en, this message translates to:
  /// **'Creation Draft Not Found'**
  String get creationDraftNotFound;

  /// No description provided for @draftNeedsAttentionRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Some creation information is missing or no longer valid. Return to the form and review the required fields.'**
  String get draftNeedsAttentionRequiredFields;

  /// No description provided for @returnToCreateMessage.
  ///
  /// In en, this message translates to:
  /// **'Return to Create Jam3ete and complete the creation form before opening the review screen.'**
  String get returnToCreateMessage;

  /// No description provided for @editDraft.
  ///
  /// In en, this message translates to:
  /// **'Edit Draft'**
  String get editDraft;

  /// No description provided for @startCreation.
  ///
  /// In en, this message translates to:
  /// **'Start Creation'**
  String get startCreation;

  /// No description provided for @turnsRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Turn remaining} other{Turns remaining}}'**
  String turnsRemainingLabel(int count);

  /// No description provided for @memberNeedsMoreTurns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name} needs 1 more receiving turn.} other{{name} needs {count} more receiving turns.}}'**
  String memberNeedsMoreTurns(Object name, int count);

  /// No description provided for @receivingTurnsStillNeeded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 receiving turn still needed} other{{count} receiving turns still needed}}'**
  String receivingTurnsStillNeeded(int count);

  /// No description provided for @sharesAvailablePlural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 share available} other{{count} shares available}}'**
  String sharesAvailablePlural(int count);

  /// No description provided for @availabilityText.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No shares available} =1{Only 1 share available} other{{count} shares available}}'**
  String availabilityText(int count);

  /// No description provided for @shareWord.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Share} other{Shares}}'**
  String shareWord(int count);

  /// No description provided for @assignedUpper.
  ///
  /// In en, this message translates to:
  /// **'ASSIGNED'**
  String get assignedUpper;

  /// No description provided for @remainingUpper.
  ///
  /// In en, this message translates to:
  /// **'REMAINING'**
  String get remainingUpper;

  /// No description provided for @availableSharesTitle.
  ///
  /// In en, this message translates to:
  /// **'Available Shares'**
  String get availableSharesTitle;

  /// No description provided for @filledFraction.
  ///
  /// In en, this message translates to:
  /// **'{filled}/{total} filled'**
  String filledFraction(Object filled, Object total);

  /// No description provided for @inviteByUsername.
  ///
  /// In en, this message translates to:
  /// **'Invite by Username'**
  String get inviteByUsername;

  /// No description provided for @inviteByUsernameIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the DARRA username and choose how many shares to offer.'**
  String get inviteByUsernameIntro;

  /// No description provided for @usernameExampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. maya.khalil'**
  String get usernameExampleHint;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get sending;

  /// No description provided for @sendInvitation.
  ///
  /// In en, this message translates to:
  /// **'Send Invitation'**
  String get sendInvitation;

  /// No description provided for @privateAccess.
  ///
  /// In en, this message translates to:
  /// **'Private Access'**
  String get privateAccess;

  /// No description provided for @privateAccessNote.
  ///
  /// In en, this message translates to:
  /// **'Members can also use this private join code to request access.'**
  String get privateAccessNote;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @sentOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String sentOn(Object date);

  /// No description provided for @cancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get cancelling;

  /// No description provided for @noInvitationsYet.
  ///
  /// In en, this message translates to:
  /// **'No Invitations Yet'**
  String get noInvitationsYet;

  /// No description provided for @invitationsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Invitations you send will appear here.'**
  String get invitationsWillAppearHere;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequests;

  /// No description provided for @pendingRequestsIntro.
  ///
  /// In en, this message translates to:
  /// **'Review people requesting to join your Jam3ete.'**
  String get pendingRequestsIntro;

  /// No description provided for @requestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested {date}'**
  String requestedOn(Object date);

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @readOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get readOnly;

  /// No description provided for @joinRequestsReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Join requests can be viewed, but they cannot be changed in the current Jam3ete status.'**
  String get joinRequestsReadOnlyNote;

  /// No description provided for @noPendingRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Pending Requests'**
  String get noPendingRequestsTitle;

  /// No description provided for @queueClear.
  ///
  /// In en, this message translates to:
  /// **'Your queue is clear. New join requests will appear here.'**
  String get queueClear;

  /// No description provided for @withdrawSharesLower.
  ///
  /// In en, this message translates to:
  /// **'Withdraw shares'**
  String get withdrawSharesLower;

  /// No description provided for @withdrawSharesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Withdraw the selected share(s) before the association starts?'**
  String get withdrawSharesQuestion;

  /// No description provided for @shareNumberHash.
  ///
  /// In en, this message translates to:
  /// **'Share #{number}'**
  String shareNumberHash(Object number);

  /// No description provided for @noReceivingTurnAssigned.
  ///
  /// In en, this message translates to:
  /// **'No receiving turn assigned'**
  String get noReceivingTurnAssigned;

  /// No description provided for @receivingTurnHash.
  ///
  /// In en, this message translates to:
  /// **'Receiving turn #{number}'**
  String receivingTurnHash(Object number);

  /// No description provided for @keepShares.
  ///
  /// In en, this message translates to:
  /// **'Keep Shares'**
  String get keepShares;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @sharesWithdrawnOwnerNotified.
  ///
  /// In en, this message translates to:
  /// **'Selected share(s) withdrawn. The owner has been notified.'**
  String get sharesWithdrawnOwnerNotified;

  /// No description provided for @cancelJam3eteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel Jam3ete?'**
  String get cancelJam3eteQuestion;

  /// No description provided for @cancelAssociationMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancel this association? This is allowed only before it starts.'**
  String get cancelAssociationMessage;

  /// No description provided for @keepAssociation.
  ///
  /// In en, this message translates to:
  /// **'Keep Association'**
  String get keepAssociation;

  /// No description provided for @cancelAssociation.
  ///
  /// In en, this message translates to:
  /// **'Cancel Association'**
  String get cancelAssociation;

  /// No description provided for @associationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Association cancelled.'**
  String get associationCancelled;

  /// No description provided for @startReadiness.
  ///
  /// In en, this message translates to:
  /// **'Start Readiness'**
  String get startReadiness;

  /// No description provided for @allSharesAssigned.
  ///
  /// In en, this message translates to:
  /// **'All shares assigned'**
  String get allSharesAssigned;

  /// No description provided for @membersApproved.
  ///
  /// In en, this message translates to:
  /// **'Members approved'**
  String get membersApproved;

  /// No description provided for @invitationsResolved.
  ///
  /// In en, this message translates to:
  /// **'Invitations resolved'**
  String get invitationsResolved;

  /// No description provided for @receivingTurnsAssigned.
  ///
  /// In en, this message translates to:
  /// **'Receiving turns assigned'**
  String get receivingTurnsAssigned;

  /// No description provided for @mockPaymentCardsReady.
  ///
  /// In en, this message translates to:
  /// **'Mock payment cards ready'**
  String get mockPaymentCardsReady;

  /// No description provided for @cannotStartUntilReady.
  ///
  /// In en, this message translates to:
  /// **'This association cannot start until all readiness items are complete.'**
  String get cannotStartUntilReady;

  /// No description provided for @withdrawShares.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Shares'**
  String get withdrawShares;

  /// No description provided for @jam3eteIdLabel.
  ///
  /// In en, this message translates to:
  /// **'JAM3ETE ID: {id}'**
  String jam3eteIdLabel(Object id);

  /// No description provided for @filledSharesUpper.
  ///
  /// In en, this message translates to:
  /// **'FILLED SHARES'**
  String get filledSharesUpper;

  /// No description provided for @activeMembersUpper.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE MEMBERS'**
  String get activeMembersUpper;

  /// No description provided for @sharesAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'{count} shares available'**
  String sharesAvailableCount(Object count);

  /// No description provided for @viewJam3eteDetails.
  ///
  /// In en, this message translates to:
  /// **'View Jam3ete Details'**
  String get viewJam3eteDetails;

  /// No description provided for @plannedStartUpper.
  ///
  /// In en, this message translates to:
  /// **'PLANNED START'**
  String get plannedStartUpper;

  /// No description provided for @receivingDayUpper.
  ///
  /// In en, this message translates to:
  /// **'RECEIVING DAY'**
  String get receivingDayUpper;

  /// No description provided for @dayMonthly.
  ///
  /// In en, this message translates to:
  /// **'Day {day} monthly'**
  String dayMonthly(Object day);

  /// No description provided for @totalMembersUpper.
  ///
  /// In en, this message translates to:
  /// **'TOTAL MEMBERS'**
  String get totalMembersUpper;

  /// No description provided for @sharesFilledUpper.
  ///
  /// In en, this message translates to:
  /// **'SHARES FILLED'**
  String get sharesFilledUpper;

  /// No description provided for @sortMembers.
  ///
  /// In en, this message translates to:
  /// **'Sort members'**
  String get sortMembers;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort: {sort}'**
  String sortLabel(Object sort);

  /// No description provided for @receivingTurn.
  ///
  /// In en, this message translates to:
  /// **'Receiving Turn'**
  String get receivingTurn;

  /// No description provided for @memberName.
  ///
  /// In en, this message translates to:
  /// **'Member Name'**
  String get memberName;

  /// No description provided for @shareCount.
  ///
  /// In en, this message translates to:
  /// **'Share Count'**
  String get shareCount;

  /// No description provided for @memberActions.
  ///
  /// In en, this message translates to:
  /// **'Member actions'**
  String get memberActions;

  /// No description provided for @activeJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Active Jam3ete'**
  String get activeJam3ete;

  /// No description provided for @memberSharesLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Member shares and receiving turns are locked after the Jam3ete starts.'**
  String get memberSharesLockedNote;

  /// No description provided for @jam3eteSuspended.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Suspended'**
  String get jam3eteSuspended;

  /// No description provided for @memberManagementSuspendedNote.
  ///
  /// In en, this message translates to:
  /// **'Member management is unavailable while this Jam3ete is suspended.'**
  String get memberManagementSuspendedNote;

  /// No description provided for @jam3eteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Cancelled'**
  String get jam3eteCancelled;

  /// No description provided for @memberDirectoryReferenceOnly.
  ///
  /// In en, this message translates to:
  /// **'This member directory is available for reference only.'**
  String get memberDirectoryReferenceOnly;

  /// No description provided for @jam3eteCompleted.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Completed'**
  String get jam3eteCompleted;

  /// No description provided for @completedRecordsCannotChange.
  ///
  /// In en, this message translates to:
  /// **'The completed member and share records cannot be changed.'**
  String get completedRecordsCannotChange;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @allocatedShares.
  ///
  /// In en, this message translates to:
  /// **'Allocated Shares'**
  String get allocatedShares;

  /// No description provided for @currentContribution.
  ///
  /// In en, this message translates to:
  /// **'Current Contribution'**
  String get currentContribution;

  /// No description provided for @memberStillNeedsTurns.
  ///
  /// In en, this message translates to:
  /// **'This member still needs receiving turns for all allocated shares.'**
  String get memberStillNeedsTurns;

  /// No description provided for @noReceivingTurnAssignedYet.
  ///
  /// In en, this message translates to:
  /// **'No receiving turn has been assigned to this member yet.'**
  String get noReceivingTurnAssignedYet;

  /// No description provided for @noManagementActionsMember.
  ///
  /// In en, this message translates to:
  /// **'No management actions are currently available for this member.'**
  String get noManagementActionsMember;

  /// No description provided for @adjustShares.
  ///
  /// In en, this message translates to:
  /// **'Adjust Shares'**
  String get adjustShares;

  /// No description provided for @adjustSharesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Change this member’s allocated shares.'**
  String get adjustSharesSubtitle;

  /// No description provided for @assignReceivingTurns.
  ///
  /// In en, this message translates to:
  /// **'Assign Receiving Turns'**
  String get assignReceivingTurns;

  /// No description provided for @editReceivingTurns.
  ///
  /// In en, this message translates to:
  /// **'Edit Receiving Turns'**
  String get editReceivingTurns;

  /// No description provided for @openScheduleForMember.
  ///
  /// In en, this message translates to:
  /// **'Open the receiving schedule for this member.'**
  String get openScheduleForMember;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get removeMember;

  /// No description provided for @removeMemberSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Release this member’s shares and receiving turns.'**
  String get removeMemberSubtitle;

  /// No description provided for @enterAtLeastOneShare.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 share.'**
  String get enterAtLeastOneShare;

  /// No description provided for @maximumSharesAvailable.
  ///
  /// In en, this message translates to:
  /// **'A maximum of {max} shares is available.'**
  String maximumSharesAvailable(Object max);

  /// No description provided for @updateSharesAllocatedTo.
  ///
  /// In en, this message translates to:
  /// **'Update the number of shares allocated to {name}.'**
  String updateSharesAllocatedTo(Object name);

  /// No description provided for @numberOfShares.
  ///
  /// In en, this message translates to:
  /// **'Number of shares'**
  String get numberOfShares;

  /// No description provided for @availableRange.
  ///
  /// In en, this message translates to:
  /// **'Available range: 1–{max}'**
  String availableRange(Object max);

  /// No description provided for @reducingSharesNote.
  ///
  /// In en, this message translates to:
  /// **'Reducing shares may remove receiving turns that are no longer needed.'**
  String get reducingSharesNote;

  /// No description provided for @removeMemberQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove Member?'**
  String get removeMemberQuestion;

  /// No description provided for @removeMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} and their {shares} will be removed. Available capacity and receiving turns will be updated.'**
  String removeMemberMessage(Object name, Object shares);

  /// No description provided for @membersTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: members, shares, receiving turns, contributions, and payments are simulated.'**
  String get membersTrainingNotice;

  /// No description provided for @scheduleComplete.
  ///
  /// In en, this message translates to:
  /// **'Schedule complete'**
  String get scheduleComplete;

  /// No description provided for @receivingTurnsLower.
  ///
  /// In en, this message translates to:
  /// **'Receiving turns'**
  String get receivingTurnsLower;

  /// No description provided for @memberHasAllTurns.
  ///
  /// In en, this message translates to:
  /// **'{name} already has all required receiving turns assigned.'**
  String memberHasAllTurns(Object name);

  /// No description provided for @focusedMember.
  ///
  /// In en, this message translates to:
  /// **'Focused member'**
  String get focusedMember;

  /// No description provided for @receivingTurnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Receiving Turns'**
  String get receivingTurnsTitle;

  /// No description provided for @oneTurnPerShare.
  ///
  /// In en, this message translates to:
  /// **'One receiving turn is required for every share.'**
  String get oneTurnPerShare;

  /// No description provided for @assignMember.
  ///
  /// In en, this message translates to:
  /// **'Assign Member'**
  String get assignMember;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @changeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Change Assignment'**
  String get changeAssignment;

  /// No description provided for @turnWithDate.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn} • {date}'**
  String turnWithDate(Object turn, Object date);

  /// No description provided for @noMembersNeedTurn.
  ///
  /// In en, this message translates to:
  /// **'No Members Need a Turn'**
  String get noMembersNeedTurn;

  /// No description provided for @everyMemberHasTurns.
  ///
  /// In en, this message translates to:
  /// **'Every approved member currently has the required number of receiving turns for their shares.'**
  String get everyMemberHasTurns;

  /// No description provided for @onlyMembersNeedingTurns.
  ///
  /// In en, this message translates to:
  /// **'Only members who still need receiving turns for their shares are available.'**
  String get onlyMembersNeedingTurns;

  /// No description provided for @scheduleTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: receiving schedules and related activity are simulated. No real payment or money transfer occurs.'**
  String get scheduleTrainingNotice;

  /// No description provided for @unsavedScheduleChanges.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved schedule changes.'**
  String get unsavedScheduleChanges;

  /// No description provided for @scheduleUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Schedule is up to date.'**
  String get scheduleUpToDate;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Save Schedule'**
  String get saveSchedule;

  /// No description provided for @assignedMember.
  ///
  /// In en, this message translates to:
  /// **'Assigned member'**
  String get assignedMember;

  /// No description provided for @reservedOwnerTurn.
  ///
  /// In en, this message translates to:
  /// **'Reserved owner receiving turn'**
  String get reservedOwnerTurn;

  /// No description provided for @assignedReceivingTurn.
  ///
  /// In en, this message translates to:
  /// **'Assigned receiving turn'**
  String get assignedReceivingTurn;

  /// No description provided for @noMemberAssigned.
  ///
  /// In en, this message translates to:
  /// **'No member assigned'**
  String get noMemberAssigned;

  /// No description provided for @assignEligibleMember.
  ///
  /// In en, this message translates to:
  /// **'Assign an eligible member when ready.'**
  String get assignEligibleMember;

  /// No description provided for @turnReservedDuringCreation.
  ///
  /// In en, this message translates to:
  /// **'This turn was reserved during Jam3ete creation and cannot be changed.'**
  String get turnReservedDuringCreation;

  /// No description provided for @startsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsOn(Object date);

  /// No description provided for @receivingDayNumber.
  ///
  /// In en, this message translates to:
  /// **'Receiving day {day}'**
  String receivingDayNumber(Object day);

  /// No description provided for @scheduleLocked.
  ///
  /// In en, this message translates to:
  /// **'Schedule Locked'**
  String get scheduleLocked;

  /// No description provided for @scheduleLockedActive.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete has started. Receiving-turn assignments are now read-only.'**
  String get scheduleLockedActive;

  /// No description provided for @scheduleLockedSuspended.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete is suspended. Receiving-turn assignments cannot be changed.'**
  String get scheduleLockedSuspended;

  /// No description provided for @scheduleLockedCancelled.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete was cancelled. The receiving schedule is preserved as read-only.'**
  String get scheduleLockedCancelled;

  /// No description provided for @scheduleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Schedule Completed'**
  String get scheduleCompleted;

  /// No description provided for @scheduleCompletedHistory.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete is complete. The receiving schedule is preserved as history.'**
  String get scheduleCompletedHistory;

  /// No description provided for @scheduleEditable.
  ///
  /// In en, this message translates to:
  /// **'Schedule Editable'**
  String get scheduleEditable;

  /// No description provided for @scheduleEditableNote.
  ///
  /// In en, this message translates to:
  /// **'Receiving-turn assignments may still be updated before the Jam3ete starts.'**
  String get scheduleEditableNote;

  /// No description provided for @monthlyContributionPerShareUpper.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY CONTRIBUTION PER SHARE'**
  String get monthlyContributionPerShareUpper;

  /// No description provided for @enterAmountToCalculate.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to calculate'**
  String get enterAmountToCalculate;

  /// No description provided for @amountDividedByShares.
  ///
  /// In en, this message translates to:
  /// **'{amount} JOD ÷ {shares} shares'**
  String amountDividedByShares(Object amount, Object shares);

  /// No description provided for @contributionCalculatedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'The contribution is calculated automatically from the receiving amount and total shares.'**
  String get contributionCalculatedAutomatically;

  /// No description provided for @receivingAmountUpper.
  ///
  /// In en, this message translates to:
  /// **'RECEIVING AMOUNT'**
  String get receivingAmountUpper;

  /// No description provided for @notEntered.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get notEntered;

  /// No description provided for @sharesCyclesUpper.
  ///
  /// In en, this message translates to:
  /// **'SHARES / CYCLES'**
  String get sharesCyclesUpper;

  /// No description provided for @previewCalculationNote.
  ///
  /// In en, this message translates to:
  /// **'This is a preview calculation. The backend will validate all amounts before creation.'**
  String get previewCalculationNote;

  /// No description provided for @ownerWithName.
  ///
  /// In en, this message translates to:
  /// **'Owner: {name}'**
  String ownerWithName(Object name);

  /// No description provided for @fillingProgressUpper.
  ///
  /// In en, this message translates to:
  /// **'FILLING PROGRESS'**
  String get fillingProgressUpper;

  /// No description provided for @sharesFilledOf.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} shares filled'**
  String sharesFilledOf(Object filled, Object total);

  /// No description provided for @monthlyContributionUpper.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY CONTRIBUTION'**
  String get monthlyContributionUpper;

  /// No description provided for @perShare.
  ///
  /// In en, this message translates to:
  /// **'Per share'**
  String get perShare;

  /// No description provided for @eachCycle.
  ///
  /// In en, this message translates to:
  /// **'Each cycle'**
  String get eachCycle;

  /// No description provided for @monthsCount.
  ///
  /// In en, this message translates to:
  /// **'{months} Months'**
  String monthsCount(Object months);

  /// No description provided for @approvedMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} approved members'**
  String approvedMembersCount(Object count);

  /// No description provided for @sharesFraction.
  ///
  /// In en, this message translates to:
  /// **'{filled}/{total} shares'**
  String sharesFraction(Object filled, Object total);

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @invitationDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Declined'**
  String get invitationDeclinedTitle;

  /// No description provided for @invitationDeclinedNote.
  ///
  /// In en, this message translates to:
  /// **'You declined this Jam3ete invitation. No membership was created.'**
  String get invitationDeclinedNote;

  /// No description provided for @youAreTheOwner.
  ///
  /// In en, this message translates to:
  /// **'You are the owner'**
  String get youAreTheOwner;

  /// No description provided for @activeMember.
  ///
  /// In en, this message translates to:
  /// **'Active Member'**
  String get activeMember;

  /// No description provided for @activeMemberNote.
  ///
  /// In en, this message translates to:
  /// **'You are an approved member of this Jam3ete. Management tools are available only to the owner.'**
  String get activeMemberNote;

  /// No description provided for @noSharesAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'No Shares Available'**
  String get noSharesAvailableTitle;

  /// No description provided for @jam3eteFullNote.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete group is currently full. No join request can be submitted.'**
  String get jam3eteFullNote;

  /// No description provided for @notAcceptingJoinRequestsGroup.
  ///
  /// In en, this message translates to:
  /// **'This Jam3ete group is not accepting join requests.'**
  String get notAcceptingJoinRequestsGroup;

  /// No description provided for @sharesCurrentlyAvailableApproval.
  ///
  /// In en, this message translates to:
  /// **'{count} share(s) currently available. Owner approval is required.'**
  String sharesCurrentlyAvailableApproval(Object count);

  /// No description provided for @joinRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Join Request Pending'**
  String get joinRequestPending;

  /// No description provided for @ownerReviewingRequest.
  ///
  /// In en, this message translates to:
  /// **'The Jam3ete owner is reviewing your request.'**
  String get ownerReviewingRequest;

  /// No description provided for @requestedSharesValue.
  ///
  /// In en, this message translates to:
  /// **'Requested shares: {count}'**
  String requestedSharesValue(Object count);

  /// No description provided for @openManagement.
  ///
  /// In en, this message translates to:
  /// **'Open Management'**
  String get openManagement;

  /// No description provided for @privateInvitation.
  ///
  /// In en, this message translates to:
  /// **'Private Invitation'**
  String get privateInvitation;

  /// No description provided for @privateInvitationNote.
  ///
  /// In en, this message translates to:
  /// **'Review the Jam3ete details before accepting or rejecting this invitation.'**
  String get privateInvitationNote;

  /// No description provided for @jam3eteDetailsUpper.
  ///
  /// In en, this message translates to:
  /// **'JAM3ETE DETAILS'**
  String get jam3eteDetailsUpper;

  /// No description provided for @receivingAmount.
  ///
  /// In en, this message translates to:
  /// **'Receiving Amount'**
  String get receivingAmount;

  /// No description provided for @totalShares.
  ///
  /// In en, this message translates to:
  /// **'Total Shares'**
  String get totalShares;

  /// No description provided for @monthlyCycles.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cycles'**
  String get monthlyCycles;

  /// No description provided for @notSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get notSelected;

  /// No description provided for @reviewTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — all financial activity is simulated. The backend will validate every value before final creation.'**
  String get reviewTrainingNotice;

  /// No description provided for @calculationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Calculation unavailable'**
  String get calculationUnavailable;

  /// No description provided for @returnToFormReviewFinancial.
  ///
  /// In en, this message translates to:
  /// **'Return to the creation form and review the financial information.'**
  String get returnToFormReviewFinancial;

  /// No description provided for @backendValidationRequired.
  ///
  /// In en, this message translates to:
  /// **'Backend validation required'**
  String get backendValidationRequired;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @readyForReviewUpper.
  ///
  /// In en, this message translates to:
  /// **'READY FOR REVIEW'**
  String get readyForReviewUpper;

  /// No description provided for @reviewBeforeCreation.
  ///
  /// In en, this message translates to:
  /// **'Review before creation'**
  String get reviewBeforeCreation;

  /// No description provided for @accessiblePrivateCode.
  ///
  /// In en, this message translates to:
  /// **'Accessible using a private code or invitation.'**
  String get accessiblePrivateCode;

  /// No description provided for @visibleInPublicDirectory.
  ///
  /// In en, this message translates to:
  /// **'Visible in the Public Jam3ete directory.'**
  String get visibleInPublicDirectory;

  /// No description provided for @reviewAllCarefully.
  ///
  /// In en, this message translates to:
  /// **'Review all information carefully. Nothing has been created yet.'**
  String get reviewAllCarefully;

  /// No description provided for @joinCode.
  ///
  /// In en, this message translates to:
  /// **'Join Code'**
  String get joinCode;

  /// No description provided for @shareCodeWithInvitees.
  ///
  /// In en, this message translates to:
  /// **'Share this code with the people you want to invite.'**
  String get shareCodeWithInvitees;

  /// No description provided for @jam3eteJoinCodeSemantic.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete join code {code}'**
  String jam3eteJoinCodeSemantic(Object code);

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @membersCanFindPublic.
  ///
  /// In en, this message translates to:
  /// **'Members can find this Jam3ete in the Public Jam3ete directory.'**
  String get membersCanFindPublic;

  /// No description provided for @shareJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Share Jam3ete'**
  String get shareJam3ete;

  /// No description provided for @joinCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The join code is currently unavailable.'**
  String get joinCodeUnavailable;

  /// No description provided for @jam3eteCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete created successfully'**
  String get jam3eteCreatedSuccessfully;

  /// No description provided for @jam3eteCreated.
  ///
  /// In en, this message translates to:
  /// **'Jam3ete Created'**
  String get jam3eteCreated;

  /// No description provided for @nameCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'{name} was created successfully.'**
  String nameCreatedSuccessfully(Object name);

  /// No description provided for @jam3eteTypeUpper.
  ///
  /// In en, this message translates to:
  /// **'JAM3ETE TYPE'**
  String get jam3eteTypeUpper;

  /// No description provided for @jam3eteTypeSemantic.
  ///
  /// In en, this message translates to:
  /// **'{type} Jam3ete type'**
  String jam3eteTypeSemantic(Object type);

  /// No description provided for @privateJam3eteUpper.
  ///
  /// In en, this message translates to:
  /// **'PRIVATE JAM3ETE'**
  String get privateJam3eteUpper;

  /// No description provided for @codeVerifiedUpper.
  ///
  /// In en, this message translates to:
  /// **'CODE VERIFIED'**
  String get codeVerifiedUpper;

  /// No description provided for @reviewConditionsBeforeJoin.
  ///
  /// In en, this message translates to:
  /// **'Review all conditions before requesting to join'**
  String get reviewConditionsBeforeJoin;

  /// No description provided for @validatingDoesNotConsume.
  ///
  /// In en, this message translates to:
  /// **'Validating this code does not create membership or consume the code.'**
  String get validatingDoesNotConsume;

  /// No description provided for @openNameDetails.
  ///
  /// In en, this message translates to:
  /// **'Open {name} details'**
  String openNameDetails(Object name);

  /// No description provided for @viewDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetailsTitle;

  /// No description provided for @ownerApprovalRequired.
  ///
  /// In en, this message translates to:
  /// **'Owner approval required'**
  String get ownerApprovalRequired;

  /// No description provided for @filterPublicJam3ete.
  ///
  /// In en, this message translates to:
  /// **'Filter Public Jam3ete'**
  String get filterPublicJam3ete;

  /// No description provided for @closeFilters.
  ///
  /// In en, this message translates to:
  /// **'Close filters'**
  String get closeFilters;

  /// No description provided for @any.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get any;

  /// No description provided for @clearDateRange.
  ///
  /// In en, this message translates to:
  /// **'Clear date range'**
  String get clearDateRange;

  /// No description provided for @minimumAvailableShares.
  ///
  /// In en, this message translates to:
  /// **'Minimum Available Shares'**
  String get minimumAvailableShares;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @anyFutureDate.
  ///
  /// In en, this message translates to:
  /// **'Any future date'**
  String get anyFutureDate;

  /// No description provided for @invitedBy.
  ///
  /// In en, this message translates to:
  /// **'Invited by'**
  String get invitedBy;

  /// No description provided for @requestedSharesLower.
  ///
  /// In en, this message translates to:
  /// **'Requested shares'**
  String get requestedSharesLower;

  /// No description provided for @monthlyContributionLower.
  ///
  /// In en, this message translates to:
  /// **'Monthly contribution'**
  String get monthlyContributionLower;

  /// No description provided for @amountPerShare.
  ///
  /// In en, this message translates to:
  /// **'{amount} JOD / share'**
  String amountPerShare(Object amount);

  /// No description provided for @plannedStart.
  ///
  /// In en, this message translates to:
  /// **'Planned start'**
  String get plannedStart;

  /// No description provided for @invitationSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get invitationSent;

  /// No description provided for @expires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expires;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @noPendingInvitations.
  ///
  /// In en, this message translates to:
  /// **'No Pending Invitations'**
  String get noPendingInvitations;

  /// No description provided for @noPendingInvitationsMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have any Jam3ete invitations waiting for your response.'**
  String get noPendingInvitationsMessage;

  /// No description provided for @noInvitationHistory.
  ///
  /// In en, this message translates to:
  /// **'No Invitation History'**
  String get noInvitationHistory;

  /// No description provided for @noInvitationHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Accepted, declined, cancelled, and expired invitations will appear here.'**
  String get noInvitationHistoryMessage;

  /// No description provided for @unableToLoadInvitations.
  ///
  /// In en, this message translates to:
  /// **'Unable to Load Invitations'**
  String get unableToLoadInvitations;

  /// No description provided for @receivedInvitationsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode — invitations, memberships, shares, and contributions shown here are simulated.'**
  String get receivedInvitationsTrainingNotice;

  /// No description provided for @selectShares.
  ///
  /// In en, this message translates to:
  /// **'Select Shares'**
  String get selectShares;

  /// No description provided for @chooseSharesOwnerApprove.
  ///
  /// In en, this message translates to:
  /// **'Choose how many shares you want to request. The Jam3ete owner must approve your request.'**
  String get chooseSharesOwnerApprove;

  /// No description provided for @requestedShares.
  ///
  /// In en, this message translates to:
  /// **'Requested Shares'**
  String get requestedShares;

  /// No description provided for @decreaseShares.
  ///
  /// In en, this message translates to:
  /// **'Decrease shares'**
  String get decreaseShares;

  /// No description provided for @increaseShares.
  ///
  /// In en, this message translates to:
  /// **'Increase shares'**
  String get increaseShares;

  /// No description provided for @contributionPerShare.
  ///
  /// In en, this message translates to:
  /// **'Contribution per share'**
  String get contributionPerShare;

  /// No description provided for @totalMonthlyContribution.
  ///
  /// In en, this message translates to:
  /// **'Total monthly contribution'**
  String get totalMonthlyContribution;

  /// No description provided for @receivingTurnsAssignedByOwner.
  ///
  /// In en, this message translates to:
  /// **'Receiving turns are assigned by the Jam3ete owner before the group starts.'**
  String get receivingTurnsAssignedByOwner;

  /// No description provided for @submitJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Join Request'**
  String get submitJoinRequest;

  /// No description provided for @totalSharesUpper.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SHARES'**
  String get totalSharesUpper;

  /// No description provided for @removeOneShare.
  ///
  /// In en, this message translates to:
  /// **'Remove one share'**
  String get removeOneShare;

  /// No description provided for @totalSharesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} total shares'**
  String totalSharesCount(Object count);

  /// No description provided for @addOneShare.
  ///
  /// In en, this message translates to:
  /// **'Add one share'**
  String get addOneShare;

  /// No description provided for @monthlyCyclesUpper.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY CYCLES'**
  String get monthlyCyclesUpper;

  /// No description provided for @eachShareOneTurn.
  ///
  /// In en, this message translates to:
  /// **'Each share represents one receiving turn, so the number of monthly cycles always matches the total shares.'**
  String get eachShareOneTurn;

  /// No description provided for @monthsDuration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Month} other{{count} Months}}'**
  String monthsDuration(int count);

  /// No description provided for @daysDuration.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Day} other{{count} Days}}'**
  String daysDuration(int count);

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @enterContractCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a Contract Code.'**
  String get enterContractCode;

  /// No description provided for @contractCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This Contract Code is invalid or unavailable.'**
  String get contractCodeInvalid;

  /// No description provided for @contractCodeNoLongerUsable.
  ///
  /// In en, this message translates to:
  /// **'This Contract Code can no longer be used.'**
  String get contractCodeNoLongerUsable;

  /// No description provided for @alreadyPendingContractRequest.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending request for this contract.'**
  String get alreadyPendingContractRequest;

  /// No description provided for @contractCodeRequestNotRepeatable.
  ///
  /// In en, this message translates to:
  /// **'This request can no longer be safely repeated. Please submit the Contract Code again.'**
  String get contractCodeRequestNotRepeatable;

  /// No description provided for @tooManyContractCodeAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many Contract Code attempts. Please try again later.'**
  String get tooManyContractCodeAttempts;

  /// No description provided for @couldNotSendRequestConnection.
  ///
  /// In en, this message translates to:
  /// **'We could not send your request. Check your connection and try again.'**
  String get couldNotSendRequestConnection;

  /// No description provided for @couldNotSendRequest.
  ///
  /// In en, this message translates to:
  /// **'We could not send your request. Please try again.'**
  String get couldNotSendRequest;

  /// No description provided for @somethingWentWrongTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrongTryAgain;

  /// No description provided for @requestSentToLandlord.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent to the landlord for username verification.'**
  String get requestSentToLandlord;

  /// No description provided for @historyContractCreated.
  ///
  /// In en, this message translates to:
  /// **'Contract Created'**
  String get historyContractCreated;

  /// No description provided for @historyTenantLink.
  ///
  /// In en, this message translates to:
  /// **'Tenant Link'**
  String get historyTenantLink;

  /// No description provided for @historyTenantReview.
  ///
  /// In en, this message translates to:
  /// **'Tenant Review'**
  String get historyTenantReview;

  /// No description provided for @historyContractRevision.
  ///
  /// In en, this message translates to:
  /// **'Contract Revision'**
  String get historyContractRevision;

  /// No description provided for @historyStatusChange.
  ///
  /// In en, this message translates to:
  /// **'Status Change'**
  String get historyStatusChange;

  /// No description provided for @historyTermination.
  ///
  /// In en, this message translates to:
  /// **'Termination'**
  String get historyTermination;

  /// No description provided for @historyPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get historyPaymentStatus;

  /// No description provided for @historyContractActivity.
  ///
  /// In en, this message translates to:
  /// **'Contract Activity'**
  String get historyContractActivity;

  /// No description provided for @contractNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this contract.'**
  String get contractNoAccess;

  /// No description provided for @rentalContractNotFound.
  ///
  /// In en, this message translates to:
  /// **'This rental contract could not be found.'**
  String get rentalContractNotFound;

  /// No description provided for @couldNotConnectDarra.
  ///
  /// In en, this message translates to:
  /// **'We could not connect to DARRA. Check your connection and try again.'**
  String get couldNotConnectDarra;

  /// No description provided for @couldNotLoadContractDetails.
  ///
  /// In en, this message translates to:
  /// **'We could not load the contract details.'**
  String get couldNotLoadContractDetails;

  /// No description provided for @contractDetailsInconsistent.
  ///
  /// In en, this message translates to:
  /// **'The contract details are inconsistent. Refresh the screen and try again.'**
  String get contractDetailsInconsistent;

  /// No description provided for @contractDetailsServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The contract details service is temporarily unavailable. Try again.'**
  String get contractDetailsServiceUnavailable;

  /// No description provided for @contractNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Contract name is required.'**
  String get contractNameRequired;

  /// No description provided for @startDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Start date is required.'**
  String get startDateRequired;

  /// No description provided for @endDateRequired.
  ///
  /// In en, this message translates to:
  /// **'End date is required.'**
  String get endDateRequired;

  /// No description provided for @endDateAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End date must be after the start date.'**
  String get endDateAfterStart;

  /// No description provided for @monthlyRentPositive.
  ///
  /// In en, this message translates to:
  /// **'Monthly rent must be greater than zero.'**
  String get monthlyRentPositive;

  /// No description provided for @paymentFrequencyRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment frequency is required.'**
  String get paymentFrequencyRequired;

  /// No description provided for @propertyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Property name is required.'**
  String get propertyNameRequired;

  /// No description provided for @propertyTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Property type is required.'**
  String get propertyTypeRequired;

  /// No description provided for @governorateRequired.
  ///
  /// In en, this message translates to:
  /// **'Governorate is required.'**
  String get governorateRequired;

  /// No description provided for @cityAreaRequired.
  ///
  /// In en, this message translates to:
  /// **'City or area is required.'**
  String get cityAreaRequired;

  /// No description provided for @detailedAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Detailed address is required.'**
  String get detailedAddressRequired;

  /// No description provided for @roomsPositive.
  ///
  /// In en, this message translates to:
  /// **'Rooms must be greater than zero.'**
  String get roomsPositive;

  /// No description provided for @bathroomsPositive.
  ///
  /// In en, this message translates to:
  /// **'Bathrooms must be greater than zero.'**
  String get bathroomsPositive;

  /// No description provided for @propertyAreaPositive.
  ///
  /// In en, this message translates to:
  /// **'Property area must be greater than zero.'**
  String get propertyAreaPositive;

  /// No description provided for @enterUpfrontAmountReceived.
  ///
  /// In en, this message translates to:
  /// **'Enter the upfront amount received.'**
  String get enterUpfrontAmountReceived;

  /// No description provided for @latestRevisionMustLoad.
  ///
  /// In en, this message translates to:
  /// **'The latest contract revision must be loaded before review.'**
  String get latestRevisionMustLoad;

  /// No description provided for @contractNoLongerEditable.
  ///
  /// In en, this message translates to:
  /// **'This contract is no longer available for landlord editing.'**
  String get contractNoLongerEditable;

  /// No description provided for @editContractIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Contract ID is missing.'**
  String get editContractIdMissing;

  /// No description provided for @editContractDisplayIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Contract display ID is missing.'**
  String get editContractDisplayIdMissing;

  /// No description provided for @editNotReturnedWithNotes.
  ///
  /// In en, this message translates to:
  /// **'The contract is not in RETURNED_WITH_NOTES state.'**
  String get editNotReturnedWithNotes;

  /// No description provided for @editRevisionPositive.
  ///
  /// In en, this message translates to:
  /// **'Revision number must be greater than zero.'**
  String get editRevisionPositive;

  /// No description provided for @editPermissionNotGranted.
  ///
  /// In en, this message translates to:
  /// **'The backend did not grant landlord edit permission.'**
  String get editPermissionNotGranted;

  /// No description provided for @editTenantReturnRevisionPositive.
  ///
  /// In en, this message translates to:
  /// **'Tenant return revision number must be greater than zero.'**
  String get editTenantReturnRevisionPositive;

  /// No description provided for @editTenantReturnRevisionMismatch.
  ///
  /// In en, this message translates to:
  /// **'Tenant return revision does not match the editable revision.'**
  String get editTenantReturnRevisionMismatch;

  /// No description provided for @editMustIncludeTenantNotes.
  ///
  /// In en, this message translates to:
  /// **'Returned contract must include the latest tenant notes.'**
  String get editMustIncludeTenantNotes;

  /// No description provided for @editPaymentPreviewInvalid.
  ///
  /// In en, this message translates to:
  /// **'Backend payment preview is invalid.'**
  String get editPaymentPreviewInvalid;

  /// No description provided for @editContractNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Contract name is missing.'**
  String get editContractNameMissing;

  /// No description provided for @editEndDateAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Contract end date must be after the start date.'**
  String get editEndDateAfterStart;

  /// No description provided for @editUpfrontPositive.
  ///
  /// In en, this message translates to:
  /// **'Upfront amount must be greater than zero when marked as received.'**
  String get editUpfrontPositive;

  /// No description provided for @editPropertyNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Property name is missing.'**
  String get editPropertyNameMissing;

  /// No description provided for @editGovernorateMissing.
  ///
  /// In en, this message translates to:
  /// **'Property governorate is missing.'**
  String get editGovernorateMissing;

  /// No description provided for @editCityMissing.
  ///
  /// In en, this message translates to:
  /// **'Property city or area is missing.'**
  String get editCityMissing;

  /// No description provided for @editAddressMissing.
  ///
  /// In en, this message translates to:
  /// **'Detailed property address is missing.'**
  String get editAddressMissing;

  /// No description provided for @editRoomsPositive.
  ///
  /// In en, this message translates to:
  /// **'Property rooms must be greater than zero.'**
  String get editRoomsPositive;

  /// No description provided for @editBathroomsPositive.
  ///
  /// In en, this message translates to:
  /// **'Property bathrooms must be greater than zero.'**
  String get editBathroomsPositive;

  /// No description provided for @reviewChanges.
  ///
  /// In en, this message translates to:
  /// **'Review Changes'**
  String get reviewChanges;

  /// No description provided for @saveAndGenerateCodeUpper.
  ///
  /// In en, this message translates to:
  /// **'SAVE & GENERATE CODE'**
  String get saveAndGenerateCodeUpper;

  /// No description provided for @resubmitToTenantUpper.
  ///
  /// In en, this message translates to:
  /// **'RESUBMIT TO TENANT'**
  String get resubmitToTenantUpper;

  /// No description provided for @reviewCompleteContract.
  ///
  /// In en, this message translates to:
  /// **'Review the complete contract before it is created.'**
  String get reviewCompleteContract;

  /// No description provided for @reviewCorrectedRevision.
  ///
  /// In en, this message translates to:
  /// **'Review the corrected revision before sending it back to the tenant.'**
  String get reviewCorrectedRevision;

  /// No description provided for @schedulePreviewLocal.
  ///
  /// In en, this message translates to:
  /// **'This schedule is a local preview. The backend will calculate the authoritative schedule when the contract is submitted.'**
  String get schedulePreviewLocal;

  /// No description provided for @schedulePreviewInvalidDraft.
  ///
  /// In en, this message translates to:
  /// **'The payment schedule cannot be previewed until the contract draft is valid.'**
  String get schedulePreviewInvalidDraft;

  /// No description provided for @upfrontRemainderNote.
  ///
  /// In en, this message translates to:
  /// **'The upfront amount contains a remainder. DARRA will not assume how that remainder changes the first deduction or later schedule.'**
  String get upfrontRemainderNote;

  /// No description provided for @upfrontCoversPeriodNote.
  ///
  /// In en, this message translates to:
  /// **'The upfront amount appears to cover the complete contract period. The backend will confirm the authoritative coverage when submitted.'**
  String get upfrontCoversPeriodNote;

  /// No description provided for @scheduleCannotDetermineNote.
  ///
  /// In en, this message translates to:
  /// **'The complete local schedule cannot be determined without assuming an unsupported calendar-boundary or partial-period rule. The backend will validate the authoritative schedule.'**
  String get scheduleCannotDetermineNote;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @subUpfrontNegative.
  ///
  /// In en, this message translates to:
  /// **'Authoritative upfront amount cannot be negative.'**
  String get subUpfrontNegative;

  /// No description provided for @subCoverageNegative.
  ///
  /// In en, this message translates to:
  /// **'Authoritative full-month coverage cannot be negative.'**
  String get subCoverageNegative;

  /// No description provided for @subRemainderNegative.
  ///
  /// In en, this message translates to:
  /// **'Authoritative upfront remainder cannot be negative.'**
  String get subRemainderNegative;

  /// No description provided for @subUpfrontWhileNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Backend returned an upfront amount while received is false.'**
  String get subUpfrontWhileNotReceived;

  /// No description provided for @subInvalidUpfront.
  ///
  /// In en, this message translates to:
  /// **'Backend returned an invalid received upfront amount.'**
  String get subInvalidUpfront;

  /// No description provided for @subScheduleSequencePositive.
  ///
  /// In en, this message translates to:
  /// **'Schedule sequence must be greater than zero.'**
  String get subScheduleSequencePositive;

  /// No description provided for @subScheduleAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Schedule amount must be greater than zero.'**
  String get subScheduleAmountPositive;

  /// No description provided for @subSchedulePeriodInvalid.
  ///
  /// In en, this message translates to:
  /// **'Schedule period end cannot be before period start.'**
  String get subSchedulePeriodInvalid;

  /// No description provided for @subScheduleStatusRequired.
  ///
  /// In en, this message translates to:
  /// **'Schedule status is required.'**
  String get subScheduleStatusRequired;

  /// No description provided for @subShareLinkMissing.
  ///
  /// In en, this message translates to:
  /// **'Backend share link is missing.'**
  String get subShareLinkMissing;

  /// No description provided for @subCodeMissing.
  ///
  /// In en, this message translates to:
  /// **'Backend marked the Contract Code as available but returned no code.'**
  String get subCodeMissing;

  /// No description provided for @subCreatedIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Created contract ID is missing.'**
  String get subCreatedIdMissing;

  /// No description provided for @subCreatedDisplayIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Created contract display ID is missing.'**
  String get subCreatedDisplayIdMissing;

  /// No description provided for @subCreatedNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Created contract name is missing.'**
  String get subCreatedNameMissing;

  /// No description provided for @subCreatedMustBeDraft.
  ///
  /// In en, this message translates to:
  /// **'Created contract must return DRAFT status.'**
  String get subCreatedMustBeDraft;

  /// No description provided for @subCreatedRevisionPositive.
  ///
  /// In en, this message translates to:
  /// **'Created contract revision must be greater than zero.'**
  String get subCreatedRevisionPositive;

  /// No description provided for @subCreatedRentPositive.
  ///
  /// In en, this message translates to:
  /// **'Created contract monthly rent must be greater than zero.'**
  String get subCreatedRentPositive;

  /// No description provided for @subCreatedFrequencyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Created contract returned an unsupported payment frequency.'**
  String get subCreatedFrequencyUnsupported;

  /// No description provided for @subCreatedScheduledAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Created contract scheduled payment amount must be greater than zero.'**
  String get subCreatedScheduledAmountPositive;

  /// No description provided for @subCreatedEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Created contract end date must be after the start date.'**
  String get subCreatedEndAfterStart;

  /// No description provided for @subScheduleSequenceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Authoritative schedule sequence is invalid.'**
  String get subScheduleSequenceInvalid;

  /// No description provided for @subResubmittedIdMissing.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted contract ID is missing.'**
  String get subResubmittedIdMissing;

  /// No description provided for @subResubmittedMustWait.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted contract must return WAITING_FOR_TENANT_REVIEW status.'**
  String get subResubmittedMustWait;

  /// No description provided for @subResubmittedRevisionPositive.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted contract revision must be greater than zero.'**
  String get subResubmittedRevisionPositive;

  /// No description provided for @subResubmittedAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted scheduled payment amount must be greater than zero.'**
  String get subResubmittedAmountPositive;

  /// No description provided for @reviewContractDetailsBeforeContinuing.
  ///
  /// In en, this message translates to:
  /// **'Review the contract details before continuing.'**
  String get reviewContractDetailsBeforeContinuing;

  /// No description provided for @subCreateRequiresCreateDraft.
  ///
  /// In en, this message translates to:
  /// **'A Create submission requires a Create-mode contract draft.'**
  String get subCreateRequiresCreateDraft;

  /// No description provided for @subResubmitRequiresEditDraft.
  ///
  /// In en, this message translates to:
  /// **'A Resubmit submission requires an Edit-mode contract draft.'**
  String get subResubmitRequiresEditDraft;

  /// No description provided for @subValidContractIdRequired.
  ///
  /// In en, this message translates to:
  /// **'A valid contract ID is required for resubmission.'**
  String get subValidContractIdRequired;

  /// No description provided for @subOnlyReturnedCanResubmit.
  ///
  /// In en, this message translates to:
  /// **'Only a contract returned with notes can be resubmitted from this flow.'**
  String get subOnlyReturnedCanResubmit;

  /// No description provided for @subValidRevisionRequired.
  ///
  /// In en, this message translates to:
  /// **'A valid backend revision is required for resubmission.'**
  String get subValidRevisionRequired;

  /// No description provided for @subSuccessExpected.
  ///
  /// In en, this message translates to:
  /// **'A successful API response was expected.'**
  String get subSuccessExpected;

  /// No description provided for @subUnexpectedCode.
  ///
  /// In en, this message translates to:
  /// **'Unexpected API response code: {code}.'**
  String subUnexpectedCode(Object code);

  /// No description provided for @subUnsupportedStatus.
  ///
  /// In en, this message translates to:
  /// **'Unsupported rental contract status: {value}.'**
  String subUnsupportedStatus(Object value);

  /// No description provided for @subExpectedObject.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be an object.'**
  String subExpectedObject(Object key);

  /// No description provided for @subExpectedList.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be a list.'**
  String subExpectedList(Object key);

  /// No description provided for @subExpectedObjectItems.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" items to be objects.'**
  String subExpectedObjectItems(Object key);

  /// No description provided for @subExpectedValue.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to contain a value.'**
  String subExpectedValue(Object key);

  /// No description provided for @subExpectedBoolean.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be a boolean.'**
  String subExpectedBoolean(Object key);

  /// No description provided for @subExpectedInteger.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be an integer.'**
  String subExpectedInteger(Object key);

  /// No description provided for @subExpectedNumber.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be a number.'**
  String subExpectedNumber(Object key);

  /// No description provided for @subExpectedDate.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be a valid date.'**
  String subExpectedDate(Object key);

  /// No description provided for @subExpectedNullOrDate.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be null or a valid date.'**
  String subExpectedNullOrDate(Object key);

  /// No description provided for @subExpectedTimestamp.
  ///
  /// In en, this message translates to:
  /// **'Expected \"{key}\" to be a valid timestamp.'**
  String subExpectedTimestamp(Object key);

  /// No description provided for @terminationReviewNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to review this termination request.'**
  String get terminationReviewNotAllowed;

  /// No description provided for @terminationRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'This termination request could not be found.'**
  String get terminationRequestNotFound;

  /// No description provided for @terminationAlreadyDecided.
  ///
  /// In en, this message translates to:
  /// **'This termination request has already been decided. The latest status will be loaded.'**
  String get terminationAlreadyDecided;

  /// No description provided for @contractStatusChangedBeforeDecision.
  ///
  /// In en, this message translates to:
  /// **'The contract status changed before this decision was completed. The latest status will be loaded.'**
  String get contractStatusChangedBeforeDecision;

  /// No description provided for @terminationInfoInconsistent.
  ///
  /// In en, this message translates to:
  /// **'The termination request information is inconsistent. Return to the contract and try again.'**
  String get terminationInfoInconsistent;

  /// No description provided for @terminationRequestTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The termination request is temporarily unavailable. Try again.'**
  String get terminationRequestTemporarilyUnavailable;

  /// No description provided for @terminationServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The termination service is temporarily unavailable. Try again.'**
  String get terminationServiceUnavailable;

  /// No description provided for @couldNotCompleteTerminationReview.
  ///
  /// In en, this message translates to:
  /// **'We could not complete the termination review. Try again.'**
  String get couldNotCompleteTerminationReview;

  /// No description provided for @propertyApartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get propertyApartment;

  /// No description provided for @propertyStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get propertyStudio;

  /// No description provided for @propertyHouse.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get propertyHouse;

  /// No description provided for @propertyVilla.
  ///
  /// In en, this message translates to:
  /// **'Villa'**
  String get propertyVilla;

  /// No description provided for @propertyOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get propertyOther;

  /// No description provided for @frequencyEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get frequencyEveryMonth;

  /// No description provided for @frequencyEvery3Months.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get frequencyEvery3Months;

  /// No description provided for @frequencyEvery6Months.
  ///
  /// In en, this message translates to:
  /// **'Every 6 months'**
  String get frequencyEvery6Months;

  /// No description provided for @frequency1Month.
  ///
  /// In en, this message translates to:
  /// **'1 Month'**
  String get frequency1Month;

  /// No description provided for @frequency3Months.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get frequency3Months;

  /// No description provided for @frequency6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get frequency6Months;

  /// No description provided for @roleLandlord.
  ///
  /// In en, this message translates to:
  /// **'Landlord'**
  String get roleLandlord;

  /// No description provided for @roleTenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get roleTenant;

  /// No description provided for @statusWaitingTenantVerification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Tenant Verification'**
  String get statusWaitingTenantVerification;

  /// No description provided for @statusTenantVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Tenant Verification Rejected'**
  String get statusTenantVerificationRejected;

  /// No description provided for @statusWaitingTenantReview.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Tenant Review'**
  String get statusWaitingTenantReview;

  /// No description provided for @statusReturnedWithNotes.
  ///
  /// In en, this message translates to:
  /// **'Returned with Notes'**
  String get statusReturnedWithNotes;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusTerminationRequested.
  ///
  /// In en, this message translates to:
  /// **'Termination Requested'**
  String get statusTerminationRequested;

  /// No description provided for @statusTerminationRejected.
  ///
  /// In en, this message translates to:
  /// **'Termination Rejected'**
  String get statusTerminationRejected;

  /// No description provided for @statusTerminated.
  ///
  /// In en, this message translates to:
  /// **'Terminated'**
  String get statusTerminated;

  /// No description provided for @contractReview.
  ///
  /// In en, this message translates to:
  /// **'Contract Review'**
  String get contractReview;

  /// No description provided for @paymentIssue.
  ///
  /// In en, this message translates to:
  /// **'Payment Issue'**
  String get paymentIssue;

  /// No description provided for @terminationRequest.
  ///
  /// In en, this message translates to:
  /// **'Termination Request'**
  String get terminationRequest;

  /// No description provided for @reviewInfoTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Review the information and try again.'**
  String get reviewInfoTryAgain;

  /// No description provided for @contractReviewNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this contract review.'**
  String get contractReviewNoAccess;

  /// No description provided for @couldNotLoadContractReview.
  ///
  /// In en, this message translates to:
  /// **'We could not load this contract review. Check your connection and try again.'**
  String get couldNotLoadContractReview;

  /// No description provided for @contractReviewAlreadyProcessed.
  ///
  /// In en, this message translates to:
  /// **'This contract review has already been processed.'**
  String get contractReviewAlreadyProcessed;

  /// No description provided for @newerRevisionAvailable.
  ///
  /// In en, this message translates to:
  /// **'A newer contract revision is available. Review the latest version.'**
  String get newerRevisionAvailable;

  /// No description provided for @contractStateChangedLatestLoaded.
  ///
  /// In en, this message translates to:
  /// **'The contract state has changed. The latest review information will be loaded.'**
  String get contractStateChangedLatestLoaded;

  /// No description provided for @contractReviewDataInconsistent.
  ///
  /// In en, this message translates to:
  /// **'The contract review data is inconsistent. Refresh the screen and try again.'**
  String get contractReviewDataInconsistent;

  /// No description provided for @contractReviewServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The contract review service is temporarily unavailable. Try again.'**
  String get contractReviewServiceUnavailable;

  /// No description provided for @somethingWentWrongTry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get somethingWentWrongTry;

  /// No description provided for @errorSessionNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'Your session is no longer available. Please sign in again.'**
  String get errorSessionNoLongerAvailable;

  /// No description provided for @verificationNoAccess.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this verification request.'**
  String get verificationNoAccess;

  /// No description provided for @verificationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This verification request could not be found.'**
  String get verificationNotFound;

  /// No description provided for @verificationAlreadyProcessed.
  ///
  /// In en, this message translates to:
  /// **'This verification request has already been processed.'**
  String get verificationAlreadyProcessed;

  /// No description provided for @verificationNoLongerAvailable.
  ///
  /// In en, this message translates to:
  /// **'This verification request is no longer available for a decision.'**
  String get verificationNoLongerAvailable;

  /// No description provided for @verificationResponseMismatch.
  ///
  /// In en, this message translates to:
  /// **'The verification response does not match the current request.'**
  String get verificationResponseMismatch;

  /// No description provided for @validContractIdRequired.
  ///
  /// In en, this message translates to:
  /// **'A valid contract ID is required.'**
  String get validContractIdRequired;

  /// No description provided for @backendDifferentContract.
  ///
  /// In en, this message translates to:
  /// **'The backend returned data for a different contract.'**
  String get backendDifferentContract;

  /// No description provided for @editableDataInconsistent.
  ///
  /// In en, this message translates to:
  /// **'The editable contract data is inconsistent: {errors}'**
  String editableDataInconsistent(Object errors);

  /// No description provided for @editableResponseInvalidDetail.
  ///
  /// In en, this message translates to:
  /// **'The editable contract response is invalid: {detail}'**
  String editableResponseInvalidDetail(Object detail);

  /// No description provided for @editableResponseInvalid.
  ///
  /// In en, this message translates to:
  /// **'The editable contract response is invalid.'**
  String get editableResponseInvalid;

  /// No description provided for @contractCouldNotLoadForEditing.
  ///
  /// In en, this message translates to:
  /// **'The contract could not be loaded for editing.'**
  String get contractCouldNotLoadForEditing;

  /// No description provided for @noPermissionEditContract.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to edit this contract.'**
  String get noPermissionEditContract;

  /// No description provided for @rentalContractCouldNotBeFound.
  ///
  /// In en, this message translates to:
  /// **'The rental contract could not be found.'**
  String get rentalContractCouldNotBeFound;

  /// No description provided for @contractNoLongerAvailableEditing.
  ///
  /// In en, this message translates to:
  /// **'This contract is no longer available for editing.'**
  String get contractNoLongerAvailableEditing;

  /// No description provided for @latestRevisionTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The latest contract revision is temporarily unavailable.'**
  String get latestRevisionTemporarilyUnavailable;

  /// No description provided for @checkConnectionLoadContract.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try loading the contract again.'**
  String get checkConnectionLoadContract;

  /// No description provided for @contractCouldNotLoadNow.
  ///
  /// In en, this message translates to:
  /// **'The contract could not be loaded right now. Please try again.'**
  String get contractCouldNotLoadNow;

  /// No description provided for @contractCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The Contract Code is unavailable.'**
  String get contractCodeUnavailable;

  /// No description provided for @contractCodeCouldNotCopy.
  ///
  /// In en, this message translates to:
  /// **'The Contract Code could not be copied.'**
  String get contractCodeCouldNotCopy;

  /// No description provided for @applicationLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The application link is unavailable.'**
  String get applicationLinkUnavailable;

  /// No description provided for @applicationLinkCouldNotCopy.
  ///
  /// In en, this message translates to:
  /// **'The application link could not be copied.'**
  String get applicationLinkCouldNotCopy;

  /// No description provided for @contractSharingInfoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The contract sharing information is unavailable.'**
  String get contractSharingInfoUnavailable;

  /// No description provided for @contractCouldNotBeShared.
  ///
  /// In en, this message translates to:
  /// **'The contract could not be shared.'**
  String get contractCouldNotBeShared;

  /// No description provided for @contractSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contract saved successfully.'**
  String get contractSavedSuccessfully;

  /// No description provided for @contractUpdatedSentToTenant.
  ///
  /// In en, this message translates to:
  /// **'Contract updated and sent to the tenant for review.'**
  String get contractUpdatedSentToTenant;

  /// No description provided for @invalidContractResponse.
  ///
  /// In en, this message translates to:
  /// **'DARRA received an invalid contract response from the server.'**
  String get invalidContractResponse;

  /// No description provided for @savedContractMismatch.
  ///
  /// In en, this message translates to:
  /// **'The saved contract response does not match the reviewed contract.'**
  String get savedContractMismatch;

  /// No description provided for @savedDatesMismatch.
  ///
  /// In en, this message translates to:
  /// **'The saved contract dates do not match the reviewed contract.'**
  String get savedDatesMismatch;

  /// No description provided for @savedRentMismatch.
  ///
  /// In en, this message translates to:
  /// **'The saved monthly rent does not match the reviewed contract.'**
  String get savedRentMismatch;

  /// No description provided for @savedFrequencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'The saved payment frequency does not match the reviewed contract.'**
  String get savedFrequencyMismatch;

  /// No description provided for @unexpectedScheduledAmount.
  ///
  /// In en, this message translates to:
  /// **'The backend returned an unexpected scheduled payment amount.'**
  String get unexpectedScheduledAmount;

  /// No description provided for @savedUpfrontStateMismatch.
  ///
  /// In en, this message translates to:
  /// **'The saved upfront-payment state does not match the reviewed contract.'**
  String get savedUpfrontStateMismatch;

  /// No description provided for @savedUpfrontAmountMismatch.
  ///
  /// In en, this message translates to:
  /// **'The saved upfront amount does not match the reviewed contract.'**
  String get savedUpfrontAmountMismatch;

  /// No description provided for @resubmissionDifferentContract.
  ///
  /// In en, this message translates to:
  /// **'The resubmission response belongs to a different contract.'**
  String get resubmissionDifferentContract;

  /// No description provided for @noNewerRevision.
  ///
  /// In en, this message translates to:
  /// **'The backend did not return a newer contract revision.'**
  String get noNewerRevision;

  /// No description provided for @submissionNotPreparedSafely.
  ///
  /// In en, this message translates to:
  /// **'The contract submission could not be prepared safely. Please submit the contract again.'**
  String get submissionNotPreparedSafely;

  /// No description provided for @contractCouldNotSaveNow.
  ///
  /// In en, this message translates to:
  /// **'The contract could not be saved right now. Please try again.'**
  String get contractCouldNotSaveNow;

  /// No description provided for @previousSubmissionProcessing.
  ///
  /// In en, this message translates to:
  /// **'The previous submission is still being processed. Please try again.'**
  String get previousSubmissionProcessing;

  /// No description provided for @submissionNotRepeatable.
  ///
  /// In en, this message translates to:
  /// **'This submission can no longer be safely repeated.'**
  String get submissionNotRepeatable;

  /// No description provided for @enterTerminationReason.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for the termination request.'**
  String get enterTerminationReason;

  /// No description provided for @terminationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to request termination for this contract.'**
  String get terminationNotAllowed;

  /// No description provided for @terminationAlreadyPending.
  ///
  /// In en, this message translates to:
  /// **'A termination request is already pending for this contract.'**
  String get terminationAlreadyPending;

  /// No description provided for @terminationNotRepeatable.
  ///
  /// In en, this message translates to:
  /// **'This request can no longer be safely repeated. Please submit the termination request again.'**
  String get terminationNotRepeatable;

  /// No description provided for @contractChangedTermination.
  ///
  /// In en, this message translates to:
  /// **'The contract changed and can no longer use this termination request.'**
  String get contractChangedTermination;

  /// No description provided for @terminationInfoNotDisplayed.
  ///
  /// In en, this message translates to:
  /// **'Termination information could not be displayed safely.'**
  String get terminationInfoNotDisplayed;

  /// No description provided for @terminationCouldNotSendConnection.
  ///
  /// In en, this message translates to:
  /// **'The termination request could not be sent. Check your connection.'**
  String get terminationCouldNotSendConnection;

  /// No description provided for @terminationTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contract termination is temporarily unavailable. Please try again.'**
  String get terminationTemporarilyUnavailable;

  /// No description provided for @terminationCouldNotComplete.
  ///
  /// In en, this message translates to:
  /// **'The termination request could not be completed. Please try again.'**
  String get terminationCouldNotComplete;

  /// No description provided for @terminationProcessingUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while processing the termination request.'**
  String get terminationProcessingUnknown;

  /// No description provided for @rentalsNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to access Rentals.'**
  String get rentalsNotAllowed;

  /// No description provided for @rentalInfoNotDisplayed.
  ///
  /// In en, this message translates to:
  /// **'Rental information could not be displayed safely.'**
  String get rentalInfoNotDisplayed;

  /// No description provided for @rentalsTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Rentals are temporarily unavailable. Please try again.'**
  String get rentalsTemporarilyUnavailable;

  /// No description provided for @rentalInfoCouldNotLoadConnection.
  ///
  /// In en, this message translates to:
  /// **'Rental information could not be loaded. Check your connection.'**
  String get rentalInfoCouldNotLoadConnection;

  /// No description provided for @rentalsLoadUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading your rentals.'**
  String get rentalsLoadUnknown;

  /// No description provided for @contractApprovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Contract approved successfully.'**
  String get contractApprovedSuccessfully;

  /// No description provided for @contractReturnedToLandlord.
  ///
  /// In en, this message translates to:
  /// **'Contract returned to the landlord with your notes.'**
  String get contractReturnedToLandlord;

  /// No description provided for @contractReviewRefreshed.
  ///
  /// In en, this message translates to:
  /// **'This contract review was refreshed to its latest status.'**
  String get contractReviewRefreshed;

  /// No description provided for @contractStateChangedReviewLoaded.
  ///
  /// In en, this message translates to:
  /// **'The contract state changed. The latest review has been loaded.'**
  String get contractStateChangedReviewLoaded;

  /// No description provided for @contractReviewResponseMismatch.
  ///
  /// In en, this message translates to:
  /// **'The contract review response does not match the requested contract.'**
  String get contractReviewResponseMismatch;

  /// No description provided for @tenantUsernameApproved.
  ///
  /// In en, this message translates to:
  /// **'Tenant username approved. The contract is ready for tenant review.'**
  String get tenantUsernameApproved;

  /// No description provided for @tenantUsernameRejected.
  ///
  /// In en, this message translates to:
  /// **'Tenant username request rejected.'**
  String get tenantUsernameRejected;

  /// No description provided for @verificationRefreshed.
  ///
  /// In en, this message translates to:
  /// **'This verification request was refreshed to its latest status.'**
  String get verificationRefreshed;

  /// No description provided for @verificationResponseRecordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The verification response does not match the requested record.'**
  String get verificationResponseRecordMismatch;

  /// No description provided for @minutesAgoLong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String minutesAgoLong(int count);

  /// No description provided for @hoursAgoLong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String hoursAgoLong(int count);

  /// No description provided for @daysAgoLong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String daysAgoLong(int count);

  /// No description provided for @tenantVerificationUpper.
  ///
  /// In en, this message translates to:
  /// **'TENANT VERIFICATION'**
  String get tenantVerificationUpper;

  /// No description provided for @contractReviewUpper.
  ///
  /// In en, this message translates to:
  /// **'CONTRACT REVIEW'**
  String get contractReviewUpper;

  /// No description provided for @changesRequestedUpper.
  ///
  /// In en, this message translates to:
  /// **'CHANGES REQUESTED'**
  String get changesRequestedUpper;

  /// No description provided for @paymentAttentionUpper.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT ATTENTION'**
  String get paymentAttentionUpper;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @terminationRequestUpper.
  ///
  /// In en, this message translates to:
  /// **'TERMINATION REQUEST'**
  String get terminationRequestUpper;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @otherParty.
  ///
  /// In en, this message translates to:
  /// **'Other party'**
  String get otherParty;

  /// No description provided for @notLinkedYet.
  ///
  /// In en, this message translates to:
  /// **'Not linked yet'**
  String get notLinkedYet;

  /// No description provided for @monthlyRent.
  ///
  /// In en, this message translates to:
  /// **'Monthly rent'**
  String get monthlyRent;

  /// No description provided for @paymentCycle.
  ///
  /// In en, this message translates to:
  /// **'Payment cycle'**
  String get paymentCycle;

  /// No description provided for @viewContract.
  ///
  /// In en, this message translates to:
  /// **'View Contract'**
  String get viewContract;

  /// No description provided for @frequencyEveryNMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {months} months'**
  String frequencyEveryNMonths(Object months);

  /// No description provided for @haveContractCodeUpper.
  ///
  /// In en, this message translates to:
  /// **'HAVE A CONTRACT CODE?'**
  String get haveContractCodeUpper;

  /// No description provided for @requestAccessSharedRental.
  ///
  /// In en, this message translates to:
  /// **'Request access to a rental shared with you.'**
  String get requestAccessSharedRental;

  /// No description provided for @enterContractCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Contract Code'**
  String get enterContractCodeHint;

  /// No description provided for @contractDetailsPrivateUntilVerified.
  ///
  /// In en, this message translates to:
  /// **'Contract details stay private until the landlord verifies your account.'**
  String get contractDetailsPrivateUntilVerified;

  /// No description provided for @contractCodeRequestsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contract Code requests are currently unavailable for your account.'**
  String get contractCodeRequestsUnavailable;

  /// No description provided for @requestSentSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your request was sent successfully.'**
  String get requestSentSuccessfully;

  /// No description provided for @couldNotSendYourRequest.
  ///
  /// In en, this message translates to:
  /// **'We could not send your request.'**
  String get couldNotSendYourRequest;

  /// No description provided for @myRentals.
  ///
  /// In en, this message translates to:
  /// **'My Rentals'**
  String get myRentals;

  /// No description provided for @rentalManagementUpper.
  ///
  /// In en, this message translates to:
  /// **'RENTAL MANAGEMENT'**
  String get rentalManagementUpper;

  /// No description provided for @manageYourRentals.
  ///
  /// In en, this message translates to:
  /// **'Manage Your Rentals'**
  String get manageYourRentals;

  /// No description provided for @rentalsHomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Create and manage your simulated rental agreements with clear roles, reviews, payments, and contract status tracking.'**
  String get rentalsHomeIntro;

  /// No description provided for @addNewContractUpper.
  ///
  /// In en, this message translates to:
  /// **'ADD NEW CONTRACT'**
  String get addNewContractUpper;

  /// No description provided for @noRentalContractsYet.
  ///
  /// In en, this message translates to:
  /// **'You do not have any rental contracts yet.'**
  String get noRentalContractsYet;

  /// No description provided for @noRentalsAsLandlord.
  ///
  /// In en, this message translates to:
  /// **'You do not have any rentals as a landlord.'**
  String get noRentalsAsLandlord;

  /// No description provided for @noRentalsAsTenant.
  ///
  /// In en, this message translates to:
  /// **'You do not have any rentals as a tenant.'**
  String get noRentalsAsTenant;

  /// No description provided for @couldNotLoadRentalInfo.
  ///
  /// In en, this message translates to:
  /// **'We could not load your rental information.'**
  String get couldNotLoadRentalInfo;

  /// No description provided for @rentalsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode - all rental activity is simulated.'**
  String get rentalsTrainingNotice;

  /// No description provided for @viewContractUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW CONTRACT'**
  String get viewContractUpper;

  /// No description provided for @goToRentalsHomeUpper.
  ///
  /// In en, this message translates to:
  /// **'GO TO RENTALS HOME'**
  String get goToRentalsHomeUpper;

  /// No description provided for @contractCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Contract Code copied.'**
  String get contractCodeCopied;

  /// No description provided for @applicationLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Application link copied.'**
  String get applicationLinkCopied;

  /// No description provided for @shareItem.
  ///
  /// In en, this message translates to:
  /// **'Share {name}'**
  String shareItem(Object name);

  /// No description provided for @darraRentalContractWithId.
  ///
  /// In en, this message translates to:
  /// **'DARRA Rental Contract {id}'**
  String darraRentalContractWithId(Object id);

  /// No description provided for @darraRentalContract.
  ///
  /// In en, this message translates to:
  /// **'DARRA Rental Contract'**
  String get darraRentalContract;

  /// No description provided for @contractCodeLine.
  ///
  /// In en, this message translates to:
  /// **'Contract Code: {code}'**
  String contractCodeLine(Object code);

  /// No description provided for @applicationLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Application Link:'**
  String get applicationLinkLabel;

  /// No description provided for @shareUseCodeOrLink.
  ///
  /// In en, this message translates to:
  /// **'Use the Contract Code or application link in DARRA to begin the tenant verification process.'**
  String get shareUseCodeOrLink;

  /// No description provided for @shareUseLink.
  ///
  /// In en, this message translates to:
  /// **'Use the application link in DARRA to begin the tenant verification process.'**
  String get shareUseLink;

  /// No description provided for @contractHiddenUntilApproved.
  ///
  /// In en, this message translates to:
  /// **'Contract details remain hidden until the landlord approves the tenant username.'**
  String get contractHiddenUntilApproved;

  /// No description provided for @shareCodeWithTenant.
  ///
  /// In en, this message translates to:
  /// **'Share the Contract Code or application link with the tenant to begin the verification process.'**
  String get shareCodeWithTenant;

  /// No description provided for @contractSummary.
  ///
  /// In en, this message translates to:
  /// **'Contract Summary'**
  String get contractSummary;

  /// No description provided for @contract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get contract;

  /// No description provided for @contractId.
  ///
  /// In en, this message translates to:
  /// **'Contract ID'**
  String get contractId;

  /// No description provided for @singleUseContractCodeUpper.
  ///
  /// In en, this message translates to:
  /// **'SINGLE-USE CONTRACT CODE'**
  String get singleUseContractCodeUpper;

  /// No description provided for @codeUnavailableUpper.
  ///
  /// In en, this message translates to:
  /// **'CODE UNAVAILABLE'**
  String get codeUnavailableUpper;

  /// No description provided for @copyContractCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Contract Code'**
  String get copyContractCode;

  /// No description provided for @contractCodeUnavailableReturn.
  ///
  /// In en, this message translates to:
  /// **'The Contract Code is unavailable. Return to the contract and try again later.'**
  String get contractCodeUnavailableReturn;

  /// No description provided for @shareWithTenant.
  ///
  /// In en, this message translates to:
  /// **'Share with Tenant'**
  String get shareWithTenant;

  /// No description provided for @copyLinkUpper.
  ///
  /// In en, this message translates to:
  /// **'COPY LINK'**
  String get copyLinkUpper;

  /// No description provided for @tenantVerificationNext.
  ///
  /// In en, this message translates to:
  /// **'Tenant verification comes next'**
  String get tenantVerificationNext;

  /// No description provided for @tenantNoDetailsUntilApproved.
  ///
  /// In en, this message translates to:
  /// **'The tenant will not see contract details until you approve the username that uses this code.'**
  String get tenantNoDetailsUntilApproved;

  /// No description provided for @tenantCannotVerifyWithoutCode.
  ///
  /// In en, this message translates to:
  /// **'The tenant cannot begin code-based verification until a valid Contract Code is available.'**
  String get tenantCannotVerifyWithoutCode;

  /// No description provided for @contractTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: this contract, its payment schedule, and all financial activity are simulated.'**
  String get contractTrainingNotice;

  /// No description provided for @contractResultNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Contract Result Not Available'**
  String get contractResultNotAvailable;

  /// No description provided for @contractResultNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The saved contract result is no longer available on this device. Return to Rentals Home to open your contracts.'**
  String get contractResultNotAvailableMessage;

  /// No description provided for @approveUsername.
  ///
  /// In en, this message translates to:
  /// **'Approve Username'**
  String get approveUsername;

  /// No description provided for @confirmIntendedTenant.
  ///
  /// In en, this message translates to:
  /// **'Confirm that {username} is the intended tenant?'**
  String confirmIntendedTenant(Object username);

  /// No description provided for @isIntendedTenantAccount.
  ///
  /// In en, this message translates to:
  /// **'Is this the intended tenant account?'**
  String get isIntendedTenantAccount;

  /// No description provided for @userEnteredContractCode.
  ///
  /// In en, this message translates to:
  /// **'A user entered the Contract Code for this rental. Confirm the username before the contract can be reviewed.'**
  String get userEnteredContractCode;

  /// No description provided for @usernameApprovedReady.
  ///
  /// In en, this message translates to:
  /// **'This username was approved and the contract is ready for tenant review.'**
  String get usernameApprovedReady;

  /// No description provided for @usernameRejectedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This username request was rejected and is now read-only.'**
  String get usernameRejectedReadOnly;

  /// No description provided for @requestStatusUpper.
  ///
  /// In en, this message translates to:
  /// **'REQUEST STATUS'**
  String get requestStatusUpper;

  /// No description provided for @property.
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get property;

  /// No description provided for @openContractUpper.
  ///
  /// In en, this message translates to:
  /// **'OPEN CONTRACT'**
  String get openContractUpper;

  /// No description provided for @usernameLinkedNote.
  ///
  /// In en, this message translates to:
  /// **'The username has been linked as the tenant account. The tenant may now open the full contract review. This does not approve the contract on the tenant\'s behalf.'**
  String get usernameLinkedNote;

  /// No description provided for @usernameRejectedNote.
  ///
  /// In en, this message translates to:
  /// **'This username request was rejected. The account was not linked as the tenant and does not receive contract access from this request.'**
  String get usernameRejectedNote;

  /// No description provided for @approvingUsernameNote.
  ///
  /// In en, this message translates to:
  /// **'Approving this username links the account as the tenant and allows them to open the full contract review. This does not approve the contract on the tenant\'s behalf.'**
  String get approvingUsernameNote;

  /// No description provided for @approvingUpper.
  ///
  /// In en, this message translates to:
  /// **'APPROVING...'**
  String get approvingUpper;

  /// No description provided for @approveUsernameUpper.
  ///
  /// In en, this message translates to:
  /// **'APPROVE USERNAME'**
  String get approveUsernameUpper;

  /// No description provided for @rejectingUpper.
  ///
  /// In en, this message translates to:
  /// **'REJECTING...'**
  String get rejectingUpper;

  /// No description provided for @rejectUsernameUpper.
  ///
  /// In en, this message translates to:
  /// **'REJECT USERNAME'**
  String get rejectUsernameUpper;

  /// No description provided for @approvedReadyForReview.
  ///
  /// In en, this message translates to:
  /// **'APPROVED — ready for tenant review'**
  String get approvedReadyForReview;

  /// No description provided for @rejectedNotLinked.
  ///
  /// In en, this message translates to:
  /// **'REJECTED — username not linked'**
  String get rejectedNotLinked;

  /// No description provided for @backToRentalsUpper.
  ///
  /// In en, this message translates to:
  /// **'BACK TO RENTALS'**
  String get backToRentalsUpper;

  /// No description provided for @rejectUsername.
  ///
  /// In en, this message translates to:
  /// **'Reject Username'**
  String get rejectUsername;

  /// No description provided for @rejectUsernameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject this username request?'**
  String get rejectUsernameQuestion;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @reasonHint.
  ///
  /// In en, this message translates to:
  /// **'Add a short reason for this decision.'**
  String get reasonHint;

  /// No description provided for @verificationTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: this verification request and rental activity use simulated data only.'**
  String get verificationTrainingNotice;

  /// No description provided for @accessNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Access Not Available'**
  String get accessNotAvailable;

  /// No description provided for @requestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Request Not Found'**
  String get requestNotFound;

  /// No description provided for @requestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Request Updated'**
  String get requestUpdated;

  /// No description provided for @unableToLoadRequest.
  ///
  /// In en, this message translates to:
  /// **'Unable to Load Request'**
  String get unableToLoadRequest;

  /// No description provided for @governorateAmman.
  ///
  /// In en, this message translates to:
  /// **'Amman'**
  String get governorateAmman;

  /// No description provided for @governorateBalqa.
  ///
  /// In en, this message translates to:
  /// **'Balqa'**
  String get governorateBalqa;

  /// No description provided for @governorateZarqa.
  ///
  /// In en, this message translates to:
  /// **'Zarqa'**
  String get governorateZarqa;

  /// No description provided for @governorateMadaba.
  ///
  /// In en, this message translates to:
  /// **'Madaba'**
  String get governorateMadaba;

  /// No description provided for @governorateIrbid.
  ///
  /// In en, this message translates to:
  /// **'Irbid'**
  String get governorateIrbid;

  /// No description provided for @governorateMafraq.
  ///
  /// In en, this message translates to:
  /// **'Mafraq'**
  String get governorateMafraq;

  /// No description provided for @governorateJerash.
  ///
  /// In en, this message translates to:
  /// **'Jerash'**
  String get governorateJerash;

  /// No description provided for @governorateAjloun.
  ///
  /// In en, this message translates to:
  /// **'Ajloun'**
  String get governorateAjloun;

  /// No description provided for @governorateKarak.
  ///
  /// In en, this message translates to:
  /// **'Karak'**
  String get governorateKarak;

  /// No description provided for @governorateTafilah.
  ///
  /// In en, this message translates to:
  /// **'Tafilah'**
  String get governorateTafilah;

  /// No description provided for @governorateMaan.
  ///
  /// In en, this message translates to:
  /// **'Ma\'an'**
  String get governorateMaan;

  /// No description provided for @governorateAqaba.
  ///
  /// In en, this message translates to:
  /// **'Aqaba'**
  String get governorateAqaba;

  /// No description provided for @upfrontCoverageRemainder.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{This amount covers 1 full month with {amount} JOD remaining. How that remainder is applied is intentionally not assumed in the mobile app.} other{This amount covers {months} full months with {amount} JOD remaining. How that remainder is applied is intentionally not assumed in the mobile app.}}'**
  String upfrontCoverageRemainder(int months, Object amount);

  /// No description provided for @upfrontCoverageExact.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{Covers 1 full month of rent.} other{Covers {months} full months of rent.}}'**
  String upfrontCoverageExact(int months);

  /// No description provided for @contractInformation.
  ///
  /// In en, this message translates to:
  /// **'Contract Information'**
  String get contractInformation;

  /// No description provided for @contractNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Contract Name'**
  String get contractNameLabel;

  /// No description provided for @contractNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Al Yasmeen Apartment Lease'**
  String get contractNameHint;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @monthlyRentTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Rent'**
  String get monthlyRentTitle;

  /// No description provided for @paymentFrequency.
  ///
  /// In en, this message translates to:
  /// **'Payment Frequency'**
  String get paymentFrequency;

  /// No description provided for @contractDescription.
  ///
  /// In en, this message translates to:
  /// **'Contract Description'**
  String get contractDescription;

  /// No description provided for @contractDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Short description of this rental agreement.'**
  String get contractDescriptionHint;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @termsHint.
  ///
  /// In en, this message translates to:
  /// **'Additional contract conditions.'**
  String get termsHint;

  /// No description provided for @landlordNotes.
  ///
  /// In en, this message translates to:
  /// **'Landlord Notes'**
  String get landlordNotes;

  /// No description provided for @landlordNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Optional notes about the contract.'**
  String get landlordNotesHint;

  /// No description provided for @propertyInformation.
  ///
  /// In en, this message translates to:
  /// **'Property Information'**
  String get propertyInformation;

  /// No description provided for @propertyName.
  ///
  /// In en, this message translates to:
  /// **'Property Name'**
  String get propertyName;

  /// No description provided for @propertyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Al Yasmeen Apartment'**
  String get propertyNameHint;

  /// No description provided for @propertyType.
  ///
  /// In en, this message translates to:
  /// **'Property Type'**
  String get propertyType;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @cityArea.
  ///
  /// In en, this message translates to:
  /// **'City / Area'**
  String get cityArea;

  /// No description provided for @cityAreaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Khalda'**
  String get cityAreaHint;

  /// No description provided for @detailedAddress.
  ///
  /// In en, this message translates to:
  /// **'Detailed Address'**
  String get detailedAddress;

  /// No description provided for @detailedAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Street, landmark, and location details.'**
  String get detailedAddressHint;

  /// No description provided for @building.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get building;

  /// No description provided for @numberHint.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get numberHint;

  /// No description provided for @floor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floor;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @propertyDetails.
  ///
  /// In en, this message translates to:
  /// **'Property Details'**
  String get propertyDetails;

  /// No description provided for @rooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get rooms;

  /// No description provided for @totalRoomCount.
  ///
  /// In en, this message translates to:
  /// **'Total room count'**
  String get totalRoomCount;

  /// No description provided for @bathrooms.
  ///
  /// In en, this message translates to:
  /// **'Bathrooms'**
  String get bathrooms;

  /// No description provided for @totalBathroomCount.
  ///
  /// In en, this message translates to:
  /// **'Total bathroom count'**
  String get totalBathroomCount;

  /// No description provided for @furnished.
  ///
  /// In en, this message translates to:
  /// **'Furnished'**
  String get furnished;

  /// No description provided for @propertyFurnished.
  ///
  /// In en, this message translates to:
  /// **'This property is furnished.'**
  String get propertyFurnished;

  /// No description provided for @propertyUnfurnished.
  ///
  /// In en, this message translates to:
  /// **'This property is unfurnished.'**
  String get propertyUnfurnished;

  /// No description provided for @approximateArea.
  ///
  /// In en, this message translates to:
  /// **'Approximate Area'**
  String get approximateArea;

  /// No description provided for @squareMeterUnit.
  ///
  /// In en, this message translates to:
  /// **'m²'**
  String get squareMeterUnit;

  /// No description provided for @propertyDescription.
  ///
  /// In en, this message translates to:
  /// **'Property Description'**
  String get propertyDescription;

  /// No description provided for @propertyDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Optional description of the property.'**
  String get propertyDescriptionHint;

  /// No description provided for @paymentConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Payment Configuration'**
  String get paymentConfiguration;

  /// No description provided for @upfrontPayment.
  ///
  /// In en, this message translates to:
  /// **'Upfront Payment'**
  String get upfrontPayment;

  /// No description provided for @upfrontReceivedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Was any amount received when the agreement was prepared?'**
  String get upfrontReceivedQuestion;

  /// No description provided for @upfrontAmount.
  ///
  /// In en, this message translates to:
  /// **'Upfront Amount'**
  String get upfrontAmount;

  /// No description provided for @discardChangesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes?'**
  String get discardChangesQuestion;

  /// No description provided for @discardContractChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved contract changes?'**
  String get discardContractChangesMessage;

  /// No description provided for @updateRentalContract.
  ///
  /// In en, this message translates to:
  /// **'Update Rental Contract'**
  String get updateRentalContract;

  /// No description provided for @createRentalContract.
  ///
  /// In en, this message translates to:
  /// **'Create Rental Contract'**
  String get createRentalContract;

  /// No description provided for @updateReturnedContractIntro.
  ///
  /// In en, this message translates to:
  /// **'Update the returned contract, review the tenant notes, then send the revised version for review again.'**
  String get updateReturnedContractIntro;

  /// No description provided for @createContractIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the agreement and property information. You will review everything before creating the contract.'**
  String get createContractIntro;

  /// No description provided for @landlordFromAccountNote.
  ///
  /// In en, this message translates to:
  /// **'The landlord is taken from your signed-in account. A tenant is not selected on this screen.'**
  String get landlordFromAccountNote;

  /// No description provided for @tenantReturnNotes.
  ///
  /// In en, this message translates to:
  /// **'Tenant Return Notes'**
  String get tenantReturnNotes;

  /// No description provided for @readOnlyRevision.
  ///
  /// In en, this message translates to:
  /// **'Read-only • Revision {revision}'**
  String readOnlyRevision(Object revision);

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @decreaseItem.
  ///
  /// In en, this message translates to:
  /// **'Decrease {title}'**
  String decreaseItem(Object title);

  /// No description provided for @increaseItem.
  ///
  /// In en, this message translates to:
  /// **'Increase {title}'**
  String increaseItem(Object title);

  /// No description provided for @enterRentToPreview.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly rent and upfront amount to preview coverage.'**
  String get enterRentToPreview;

  /// No description provided for @paymentPreview.
  ///
  /// In en, this message translates to:
  /// **'Payment Preview'**
  String get paymentPreview;

  /// No description provided for @scheduledPaymentLower.
  ///
  /// In en, this message translates to:
  /// **'Scheduled payment'**
  String get scheduledPaymentLower;

  /// No description provided for @upfrontReceivedLower.
  ///
  /// In en, this message translates to:
  /// **'Upfront received'**
  String get upfrontReceivedLower;

  /// No description provided for @fullMonthsCoveredLower.
  ///
  /// In en, this message translates to:
  /// **'Full months covered'**
  String get fullMonthsCoveredLower;

  /// No description provided for @unresolvedRemainder.
  ///
  /// In en, this message translates to:
  /// **'Unresolved remainder'**
  String get unresolvedRemainder;

  /// No description provided for @previewRemainderPolicyNote.
  ///
  /// In en, this message translates to:
  /// **'Preview only. The remainder policy is still an open business rule and is not applied by Flutter.'**
  String get previewRemainderPolicyNote;

  /// No description provided for @mobilePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'These values are a mobile preview. The backend will recalculate authoritative payment values.'**
  String get mobilePreviewNote;

  /// No description provided for @rentalFormTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: rental contracts and payment activity are simulated. No real payment or money transfer occurs.'**
  String get rentalFormTrainingNotice;

  /// No description provided for @unableToEditContract.
  ///
  /// In en, this message translates to:
  /// **'Unable to Edit Contract'**
  String get unableToEditContract;

  /// No description provided for @backToRentals.
  ///
  /// In en, this message translates to:
  /// **'Back to Rentals'**
  String get backToRentals;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @noAdditionalTerms.
  ///
  /// In en, this message translates to:
  /// **'No additional terms provided.'**
  String get noAdditionalTerms;

  /// No description provided for @noLandlordNotes.
  ///
  /// In en, this message translates to:
  /// **'No landlord notes.'**
  String get noLandlordNotes;

  /// No description provided for @finalChangeReviewUpper.
  ///
  /// In en, this message translates to:
  /// **'FINAL CHANGE REVIEW'**
  String get finalChangeReviewUpper;

  /// No description provided for @finalReviewUpper.
  ///
  /// In en, this message translates to:
  /// **'FINAL REVIEW'**
  String get finalReviewUpper;

  /// No description provided for @changesRequestedByTenant.
  ///
  /// In en, this message translates to:
  /// **'Changes Requested by Tenant'**
  String get changesRequestedByTenant;

  /// No description provided for @returnedOnRevision.
  ///
  /// In en, this message translates to:
  /// **'Returned on {date} • Revision {revision}'**
  String returnedOnRevision(Object date, Object revision);

  /// No description provided for @contractInfo.
  ///
  /// In en, this message translates to:
  /// **'Contract Info'**
  String get contractInfo;

  /// No description provided for @contractNameUpper.
  ///
  /// In en, this message translates to:
  /// **'CONTRACT NAME'**
  String get contractNameUpper;

  /// No description provided for @monthlyRentUpper.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY RENT'**
  String get monthlyRentUpper;

  /// No description provided for @validityPeriodUpper.
  ///
  /// In en, this message translates to:
  /// **'VALIDITY PERIOD'**
  String get validityPeriodUpper;

  /// No description provided for @propertyNameUpper.
  ///
  /// In en, this message translates to:
  /// **'PROPERTY NAME'**
  String get propertyNameUpper;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cityAreaUpper.
  ///
  /// In en, this message translates to:
  /// **'CITY / AREA'**
  String get cityAreaUpper;

  /// No description provided for @detailedAddressUpper.
  ///
  /// In en, this message translates to:
  /// **'DETAILED ADDRESS'**
  String get detailedAddressUpper;

  /// No description provided for @sqM.
  ///
  /// In en, this message translates to:
  /// **'Sq M'**
  String get sqM;

  /// No description provided for @propertyDescriptionUpper.
  ///
  /// In en, this message translates to:
  /// **'PROPERTY DESCRIPTION'**
  String get propertyDescriptionUpper;

  /// No description provided for @scheduledPayment.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Payment'**
  String get scheduledPayment;

  /// No description provided for @upfrontReceived.
  ///
  /// In en, this message translates to:
  /// **'Upfront Received'**
  String get upfrontReceived;

  /// No description provided for @fullMonthsCovered.
  ///
  /// In en, this message translates to:
  /// **'Full Months Covered'**
  String get fullMonthsCovered;

  /// No description provided for @remainder.
  ///
  /// In en, this message translates to:
  /// **'Remainder'**
  String get remainder;

  /// No description provided for @firstDeductionPreview.
  ///
  /// In en, this message translates to:
  /// **'First Deduction Preview'**
  String get firstDeductionPreview;

  /// No description provided for @backendConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Backend confirmation required'**
  String get backendConfirmationRequired;

  /// No description provided for @upfrontRemainderScheduleNote.
  ///
  /// In en, this message translates to:
  /// **'The upfront amount contains a remainder. DARRA does not assume how that remainder changes the payment schedule.'**
  String get upfrontRemainderScheduleNote;

  /// No description provided for @schedulePreview.
  ///
  /// In en, this message translates to:
  /// **'Schedule Preview'**
  String get schedulePreview;

  /// No description provided for @showFirst3PaymentsUpper.
  ///
  /// In en, this message translates to:
  /// **'SHOW FIRST 3 PAYMENTS'**
  String get showFirst3PaymentsUpper;

  /// No description provided for @viewFullScheduleUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW FULL SCHEDULE ({count} PAYMENTS)'**
  String viewFullScheduleUpper(Object count);

  /// No description provided for @noScheduledDeductionsPreview.
  ///
  /// In en, this message translates to:
  /// **'No scheduled deductions in the local preview.'**
  String get noScheduledDeductionsPreview;

  /// No description provided for @schedulePreviewRequiresBackend.
  ///
  /// In en, this message translates to:
  /// **'Schedule preview requires backend confirmation.'**
  String get schedulePreviewRequiresBackend;

  /// No description provided for @schedulePreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Schedule preview is unavailable.'**
  String get schedulePreviewUnavailable;

  /// No description provided for @completeScheduleRequiresBackend.
  ///
  /// In en, this message translates to:
  /// **'Complete schedule requires backend confirmation.'**
  String get completeScheduleRequiresBackend;

  /// No description provided for @noPaymentRowsPreview.
  ///
  /// In en, this message translates to:
  /// **'No payment rows to preview.'**
  String get noPaymentRowsPreview;

  /// No description provided for @contractDataChanged.
  ///
  /// In en, this message translates to:
  /// **'Contract Data Changed'**
  String get contractDataChanged;

  /// No description provided for @submissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Submission Failed'**
  String get submissionFailed;

  /// No description provided for @reloadContractUpper.
  ///
  /// In en, this message translates to:
  /// **'RELOAD CONTRACT'**
  String get reloadContractUpper;

  /// No description provided for @resubmissionTrainingNote.
  ///
  /// In en, this message translates to:
  /// **'This is a simulated training contract. Resubmission creates a new revision and sends it back to the tenant for review.'**
  String get resubmissionTrainingNote;

  /// No description provided for @submissionTrainingNote.
  ///
  /// In en, this message translates to:
  /// **'This is a simulated training contract. The Contract Code and authoritative payment schedule are generated by the backend after submission.'**
  String get submissionTrainingNote;

  /// No description provided for @editDetailsUpper.
  ///
  /// In en, this message translates to:
  /// **'EDIT DETAILS'**
  String get editDetailsUpper;

  /// No description provided for @submittingUpper.
  ///
  /// In en, this message translates to:
  /// **'SUBMITTING...'**
  String get submittingUpper;

  /// No description provided for @contractReviewNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Contract review is not available.'**
  String get contractReviewNotAvailable;

  /// No description provided for @reloadEditableContract.
  ///
  /// In en, this message translates to:
  /// **'Reload the editable contract before reviewing the revised version.'**
  String get reloadEditableContract;

  /// No description provided for @completeContractDetailsFirst.
  ///
  /// In en, this message translates to:
  /// **'Complete the contract details before opening the final review.'**
  String get completeContractDetailsFirst;

  /// No description provided for @returnToContractUpper.
  ///
  /// In en, this message translates to:
  /// **'RETURN TO CONTRACT'**
  String get returnToContractUpper;

  /// No description provided for @createContractUpper.
  ///
  /// In en, this message translates to:
  /// **'CREATE CONTRACT'**
  String get createContractUpper;

  /// No description provided for @reviewContextChanged.
  ///
  /// In en, this message translates to:
  /// **'Review context changed.'**
  String get reviewContextChanged;

  /// No description provided for @draftMismatchRoute.
  ///
  /// In en, this message translates to:
  /// **'The current contract draft does not match this review route. Return to the contract editor before continuing.'**
  String get draftMismatchRoute;

  /// No description provided for @returnToEditorUpper.
  ///
  /// In en, this message translates to:
  /// **'RETURN TO EDITOR'**
  String get returnToEditorUpper;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyEvery3MonthsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every 3 Months'**
  String get frequencyEvery3MonthsTitle;

  /// No description provided for @frequencyEvery6MonthsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every 6 Months'**
  String get frequencyEvery6MonthsTitle;

  /// No description provided for @governorateUpper.
  ///
  /// In en, this message translates to:
  /// **'GOVERNORATE'**
  String get governorateUpper;

  /// No description provided for @revisionNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Revision {revision}'**
  String revisionNumberLabel(Object revision);

  /// No description provided for @parties.
  ///
  /// In en, this message translates to:
  /// **'Parties'**
  String get parties;

  /// No description provided for @noTenantLinked.
  ///
  /// In en, this message translates to:
  /// **'No tenant is linked to this contract yet.'**
  String get noTenantLinked;

  /// No description provided for @yourRoleUpper.
  ///
  /// In en, this message translates to:
  /// **'YOUR ROLE'**
  String get yourRoleUpper;

  /// No description provided for @contractAndProperty.
  ///
  /// In en, this message translates to:
  /// **'Contract & Property'**
  String get contractAndProperty;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @buildingNumber.
  ///
  /// In en, this message translates to:
  /// **'Building Number'**
  String get buildingNumber;

  /// No description provided for @floorNumber.
  ///
  /// In en, this message translates to:
  /// **'Floor Number'**
  String get floorNumber;

  /// No description provided for @unitNumber.
  ///
  /// In en, this message translates to:
  /// **'Unit Number'**
  String get unitNumber;

  /// No description provided for @contractDescriptionUpper.
  ///
  /// In en, this message translates to:
  /// **'CONTRACT DESCRIPTION'**
  String get contractDescriptionUpper;

  /// No description provided for @paymentConfigNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Persisted payment configuration is not available for the current contract lifecycle state.'**
  String get paymentConfigNotAvailable;

  /// No description provided for @noLocalScheduleNote.
  ///
  /// In en, this message translates to:
  /// **'DARRA does not create an authoritative payment schedule locally before the backend returns one.'**
  String get noLocalScheduleNote;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @notReceived.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get notReceived;

  /// No description provided for @remainderAmount.
  ///
  /// In en, this message translates to:
  /// **'Remainder Amount'**
  String get remainderAmount;

  /// No description provided for @firstDeductionDate.
  ///
  /// In en, this message translates to:
  /// **'First Deduction Date'**
  String get firstDeductionDate;

  /// No description provided for @backendControlsRemainder.
  ///
  /// In en, this message translates to:
  /// **'The backend controls how an upfront remainder affects future deductions. DARRA does not invent a remainder rule.'**
  String get backendControlsRemainder;

  /// No description provided for @latest6Payments.
  ///
  /// In en, this message translates to:
  /// **'Latest 6 Payments'**
  String get latest6Payments;

  /// No description provided for @loadingPaymentRecords.
  ///
  /// In en, this message translates to:
  /// **'Loading latest payment records...'**
  String get loadingPaymentRecords;

  /// No description provided for @noPaymentRecords.
  ///
  /// In en, this message translates to:
  /// **'No payment records are available yet.'**
  String get noPaymentRecords;

  /// No description provided for @latestSixRecordsNote.
  ///
  /// In en, this message translates to:
  /// **'These are the latest six simulated payment records, not the latest six calendar months.'**
  String get latestSixRecordsNote;

  /// No description provided for @paymentNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment {number}'**
  String paymentNumberLabel(Object number);

  /// No description provided for @coveredPeriodRange.
  ///
  /// In en, this message translates to:
  /// **'Covered {start} – {end}'**
  String coveredPeriodRange(Object start, Object end);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(Object date);

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOn(Object date);

  /// No description provided for @fullPaymentSchedule.
  ///
  /// In en, this message translates to:
  /// **'Full Payment Schedule'**
  String get fullPaymentSchedule;

  /// No description provided for @noPersistedSchedule.
  ///
  /// In en, this message translates to:
  /// **'No authoritative persisted payment schedule is available for this contract.'**
  String get noPersistedSchedule;

  /// No description provided for @showLessUpper.
  ///
  /// In en, this message translates to:
  /// **'SHOW LESS'**
  String get showLessUpper;

  /// No description provided for @viewFullScheduleCountUpper.
  ///
  /// In en, this message translates to:
  /// **'VIEW FULL SCHEDULE ({count})'**
  String viewFullScheduleCountUpper(Object count);

  /// No description provided for @backendAuthoritativeScheduleNote.
  ///
  /// In en, this message translates to:
  /// **'The schedule shown here is backend-authoritative simulated data. DARRA does not recalculate persisted schedule rows.'**
  String get backendAuthoritativeScheduleNote;

  /// No description provided for @scheduledOn.
  ///
  /// In en, this message translates to:
  /// **'Scheduled {date}'**
  String scheduledOn(Object date);

  /// No description provided for @termsAndNotes.
  ///
  /// In en, this message translates to:
  /// **'Terms & Notes'**
  String get termsAndNotes;

  /// No description provided for @noContractTerms.
  ///
  /// In en, this message translates to:
  /// **'No contract terms were provided.'**
  String get noContractTerms;

  /// No description provided for @landlordNotesUpper.
  ///
  /// In en, this message translates to:
  /// **'LANDLORD NOTES'**
  String get landlordNotesUpper;

  /// No description provided for @noLandlordNotesProvided.
  ///
  /// In en, this message translates to:
  /// **'No landlord notes were provided.'**
  String get noLandlordNotesProvided;

  /// No description provided for @reviewAndContractHistory.
  ///
  /// In en, this message translates to:
  /// **'Review & Contract History'**
  String get reviewAndContractHistory;

  /// No description provided for @loadingContractHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading contract history...'**
  String get loadingContractHistory;

  /// No description provided for @noContractHistory.
  ///
  /// In en, this message translates to:
  /// **'No contract history is available yet.'**
  String get noContractHistory;

  /// No description provided for @contractActions.
  ///
  /// In en, this message translates to:
  /// **'Contract Actions'**
  String get contractActions;

  /// No description provided for @historicalReadOnlyRecord.
  ///
  /// In en, this message translates to:
  /// **'This contract is preserved as a historical read-only record. No contract-changing action is available.'**
  String get historicalReadOnlyRecord;

  /// No description provided for @actionsControlledByBackend.
  ///
  /// In en, this message translates to:
  /// **'Available actions are controlled by the backend for your current role and the current contract lifecycle state.'**
  String get actionsControlledByBackend;

  /// No description provided for @editContractUpper.
  ///
  /// In en, this message translates to:
  /// **'EDIT CONTRACT'**
  String get editContractUpper;

  /// No description provided for @reviewTerminationRequestUpper.
  ///
  /// In en, this message translates to:
  /// **'REVIEW TERMINATION REQUEST'**
  String get reviewTerminationRequestUpper;

  /// No description provided for @requestTerminationUpper.
  ///
  /// In en, this message translates to:
  /// **'REQUEST TERMINATION'**
  String get requestTerminationUpper;

  /// No description provided for @noContractActionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No contract action is currently available for your role and contract status.'**
  String get noContractActionAvailable;

  /// No description provided for @yourTerminationPending.
  ///
  /// In en, this message translates to:
  /// **'Your termination request is pending the other party’s decision. The contract is not terminated yet.'**
  String get yourTerminationPending;

  /// No description provided for @otherPartyTerminationPending.
  ///
  /// In en, this message translates to:
  /// **'A termination request from the other party is pending your decision. The contract is not terminated yet.'**
  String get otherPartyTerminationPending;

  /// No description provided for @requestStatus.
  ///
  /// In en, this message translates to:
  /// **'Request Status'**
  String get requestStatus;

  /// No description provided for @requestedAt.
  ///
  /// In en, this message translates to:
  /// **'Requested At'**
  String get requestedAt;

  /// No description provided for @contractDetailsTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: this contract, property, payment schedule, payments, balances, and financial activity use simulated data only. No real money is processed, and in-app acceptance is not represented as a legal electronic signature.'**
  String get contractDetailsTrainingNotice;

  /// No description provided for @contractNotFound.
  ///
  /// In en, this message translates to:
  /// **'Contract Not Found'**
  String get contractNotFound;

  /// No description provided for @unableToDisplayContract.
  ///
  /// In en, this message translates to:
  /// **'Unable to Display Contract'**
  String get unableToDisplayContract;

  /// No description provided for @unableToLoadContract.
  ///
  /// In en, this message translates to:
  /// **'Unable to Load Contract'**
  String get unableToLoadContract;

  /// No description provided for @lifecycleDraft.
  ///
  /// In en, this message translates to:
  /// **'This contract is still a draft. Available actions remain backend-authoritative.'**
  String get lifecycleDraft;

  /// No description provided for @lifecycleWaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'The contract is waiting for landlord verification of the intended tenant account.'**
  String get lifecycleWaitingVerification;

  /// No description provided for @lifecycleVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'The tenant-link verification request was rejected. The backend controls any next available action.'**
  String get lifecycleVerificationRejected;

  /// No description provided for @lifecycleWaitingReview.
  ///
  /// In en, this message translates to:
  /// **'The linked tenant can review the current authoritative revision.'**
  String get lifecycleWaitingReview;

  /// No description provided for @lifecycleReturnedWithNotes.
  ///
  /// In en, this message translates to:
  /// **'The tenant returned this revision with notes. The landlord may edit only when the backend grants edit permission.'**
  String get lifecycleReturnedWithNotes;

  /// No description provided for @lifecycleApproved.
  ///
  /// In en, this message translates to:
  /// **'The tenant approved this revision. APPROVED remains distinct from ACTIVE until the backend returns a newer lifecycle state.'**
  String get lifecycleApproved;

  /// No description provided for @lifecycleReadyToStart.
  ///
  /// In en, this message translates to:
  /// **'The backend currently reports this contract as ready to start. Flutter does not activate it locally.'**
  String get lifecycleReadyToStart;

  /// No description provided for @lifecycleActive.
  ///
  /// In en, this message translates to:
  /// **'The backend currently reports this contract as active. All payment and termination behavior remains backend-authoritative.'**
  String get lifecycleActive;

  /// No description provided for @lifecycleExpired.
  ///
  /// In en, this message translates to:
  /// **'This expired contract is preserved as a historical read-only record.'**
  String get lifecycleExpired;

  /// No description provided for @lifecycleTerminationRequested.
  ///
  /// In en, this message translates to:
  /// **'A mutual termination request is pending. The contract is not terminated merely because a request exists.'**
  String get lifecycleTerminationRequested;

  /// No description provided for @lifecycleTerminationRejected.
  ///
  /// In en, this message translates to:
  /// **'The previous termination request was rejected. The backend controls the current contract lifecycle and available actions.'**
  String get lifecycleTerminationRejected;

  /// No description provided for @lifecycleTerminated.
  ///
  /// In en, this message translates to:
  /// **'This contract was terminated through the mutual termination workflow and is preserved as a historical read-only record.'**
  String get lifecycleTerminated;

  /// No description provided for @lifecycleCancelled.
  ///
  /// In en, this message translates to:
  /// **'The backend reports this contract as cancelled. No cancellation behavior is inferred by Flutter.'**
  String get lifecycleCancelled;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @approveContract.
  ///
  /// In en, this message translates to:
  /// **'Approve Contract'**
  String get approveContract;

  /// No description provided for @approveContractQuestion.
  ///
  /// In en, this message translates to:
  /// **'Approve this contract and its simulated payment schedule?'**
  String get approveContractQuestion;

  /// No description provided for @tenantApprovedRevisionNote.
  ///
  /// In en, this message translates to:
  /// **'You approved this revision. The contract review is now read-only.'**
  String get tenantApprovedRevisionNote;

  /// No description provided for @tenantReturnedRevisionNote.
  ///
  /// In en, this message translates to:
  /// **'You returned this revision to the landlord. Wait for a newer revision before reviewing again.'**
  String get tenantReturnedRevisionNote;

  /// No description provided for @reviewCompleteContractDecision.
  ///
  /// In en, this message translates to:
  /// **'Review the complete contract and simulated payment schedule before making your decision.'**
  String get reviewCompleteContractDecision;

  /// No description provided for @pendingTenantReview.
  ///
  /// In en, this message translates to:
  /// **'Pending Tenant Review'**
  String get pendingTenantReview;

  /// No description provided for @revision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get revision;

  /// No description provided for @backendControlsRemainderScreen.
  ///
  /// In en, this message translates to:
  /// **'The backend controls how an upfront remainder affects the authoritative schedule. DARRA does not calculate a remainder rule on this screen.'**
  String get backendControlsRemainderScreen;

  /// No description provided for @paymentSchedule.
  ///
  /// In en, this message translates to:
  /// **'Payment Schedule'**
  String get paymentSchedule;

  /// No description provided for @noScheduledRowsRevision.
  ///
  /// In en, this message translates to:
  /// **'No scheduled payment rows were returned for this revision.'**
  String get noScheduledRowsRevision;

  /// No description provided for @backendScheduleForRevision.
  ///
  /// In en, this message translates to:
  /// **'This is the backend-authoritative simulated payment schedule for the revision you are reviewing.'**
  String get backendScheduleForRevision;

  /// No description provided for @revisionHistory.
  ///
  /// In en, this message translates to:
  /// **'Revision History'**
  String get revisionHistory;

  /// No description provided for @noPriorDecisions.
  ///
  /// In en, this message translates to:
  /// **'There are no prior tenant review decisions.'**
  String get noPriorDecisions;

  /// No description provided for @submittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted {date}'**
  String submittedOn(Object date);

  /// No description provided for @decidedOn.
  ///
  /// In en, this message translates to:
  /// **'Decided {date}'**
  String decidedOn(Object date);

  /// No description provided for @approveContractUpper.
  ///
  /// In en, this message translates to:
  /// **'APPROVE CONTRACT'**
  String get approveContractUpper;

  /// No description provided for @returningUpper.
  ///
  /// In en, this message translates to:
  /// **'RETURNING...'**
  String get returningUpper;

  /// No description provided for @returnWithNotesUpper.
  ///
  /// In en, this message translates to:
  /// **'RETURN WITH NOTES'**
  String get returnWithNotesUpper;

  /// No description provided for @approvedReviewCompleted.
  ///
  /// In en, this message translates to:
  /// **'APPROVED — contract review completed'**
  String get approvedReviewCompleted;

  /// No description provided for @returnedWaitingLandlord.
  ///
  /// In en, this message translates to:
  /// **'RETURNED WITH NOTES — waiting for landlord revision'**
  String get returnedWaitingLandlord;

  /// No description provided for @returnWithNotes.
  ///
  /// In en, this message translates to:
  /// **'Return with Notes'**
  String get returnWithNotes;

  /// No description provided for @returnWithNotesIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell the landlord what should be corrected before you review the next revision.'**
  String get returnWithNotesIntro;

  /// No description provided for @whatShouldLandlordChange.
  ///
  /// In en, this message translates to:
  /// **'What should the landlord change?'**
  String get whatShouldLandlordChange;

  /// No description provided for @describeCorrectionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Describe the correction needed for the next revision.'**
  String get describeCorrectionNeeded;

  /// No description provided for @returnContractUpper.
  ///
  /// In en, this message translates to:
  /// **'RETURN CONTRACT'**
  String get returnContractUpper;

  /// No description provided for @tenantReviewTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training mode: this contract, property, payment schedule, balances, and financial activity use simulated data only. In-app approval is not represented as a legal electronic signature.'**
  String get tenantReviewTrainingNotice;

  /// No description provided for @newerRevisionAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Newer Revision Available'**
  String get newerRevisionAvailableTitle;

  /// No description provided for @contractReviewUpdated.
  ///
  /// In en, this message translates to:
  /// **'Contract Review Updated'**
  String get contractReviewUpdated;

  /// No description provided for @requestContractTermination.
  ///
  /// In en, this message translates to:
  /// **'Request Contract Termination'**
  String get requestContractTermination;

  /// No description provided for @whyEndRental.
  ///
  /// In en, this message translates to:
  /// **'Why do you want to end this rental?'**
  String get whyEndRental;

  /// No description provided for @enterClearReason.
  ///
  /// In en, this message translates to:
  /// **'Enter a clear reason. The other party will review this request before the contract can be terminated.'**
  String get enterClearReason;

  /// No description provided for @terminationReason.
  ///
  /// In en, this message translates to:
  /// **'Termination Reason'**
  String get terminationReason;

  /// No description provided for @explainTerminationReason.
  ///
  /// In en, this message translates to:
  /// **'Explain why you are requesting to end this rental contract.'**
  String get explainTerminationReason;

  /// No description provided for @submittingSendsRequestOnly.
  ///
  /// In en, this message translates to:
  /// **'Submitting this form sends a termination request only. It does not end the contract immediately.'**
  String get submittingSendsRequestOnly;

  /// No description provided for @sendingRequest.
  ///
  /// In en, this message translates to:
  /// **'Sending Request...'**
  String get sendingRequest;

  /// No description provided for @sendTerminationRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Termination Request'**
  String get sendTerminationRequest;

  /// No description provided for @sendTerminationRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Send termination request?'**
  String get sendTerminationRequestQuestion;

  /// No description provided for @terminationRequestReviewMessage.
  ///
  /// In en, this message translates to:
  /// **'This request will be sent to {party} for review. The contract will not be terminated unless the other party approves the request.'**
  String terminationRequestReviewMessage(Object party);

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @terminationRequestSentNotTerminated.
  ///
  /// In en, this message translates to:
  /// **'Termination request sent. The contract is not terminated until the other party approves it.'**
  String get terminationRequestSentNotTerminated;

  /// No description provided for @terminationRequestSentAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Termination request sent. The contract is awaiting the other party\'s decision.'**
  String get terminationRequestSentAwaiting;

  /// No description provided for @discardRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Discard this request?'**
  String get discardRequestQuestion;

  /// No description provided for @terminationReasonNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your termination reason has not been submitted.'**
  String get terminationReasonNotSubmitted;

  /// No description provided for @continueEditing.
  ///
  /// In en, this message translates to:
  /// **'Continue Editing'**
  String get continueEditing;

  /// No description provided for @theOtherParty.
  ///
  /// In en, this message translates to:
  /// **'the other party'**
  String get theOtherParty;

  /// No description provided for @terminationRequestTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training environment: this is a simulated rental workflow. No legal termination or real-world transaction is performed.'**
  String get terminationRequestTrainingNotice;

  /// No description provided for @yourRole.
  ///
  /// In en, this message translates to:
  /// **'Your Role'**
  String get yourRole;

  /// No description provided for @otherPartyTitle.
  ///
  /// In en, this message translates to:
  /// **'Other Party'**
  String get otherPartyTitle;

  /// No description provided for @retryRequest.
  ///
  /// In en, this message translates to:
  /// **'Retry Request'**
  String get retryRequest;

  /// No description provided for @backToContract.
  ///
  /// In en, this message translates to:
  /// **'Back to Contract'**
  String get backToContract;

  /// No description provided for @terminationRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Termination Request Pending'**
  String get terminationRequestPending;

  /// No description provided for @terminationRequestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Termination Request Unavailable'**
  String get terminationRequestUnavailable;

  /// No description provided for @terminationAwaitingOtherParty.
  ///
  /// In en, this message translates to:
  /// **'A termination request is already awaiting the other party\'s decision.'**
  String get terminationAwaitingOtherParty;

  /// No description provided for @cannotRequestTerminationState.
  ///
  /// In en, this message translates to:
  /// **'You cannot request termination for this contract in its current state.'**
  String get cannotRequestTerminationState;

  /// No description provided for @contractUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contract Unavailable'**
  String get contractUnavailable;

  /// No description provided for @couldNotLoadContract.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Contract'**
  String get couldNotLoadContract;

  /// No description provided for @statusReturnedWithNotesAlt.
  ///
  /// In en, this message translates to:
  /// **'Returned With Notes'**
  String get statusReturnedWithNotesAlt;

  /// No description provided for @reviewContractTermination.
  ///
  /// In en, this message translates to:
  /// **'Review Contract Termination'**
  String get reviewContractTermination;

  /// No description provided for @backToContractDetails.
  ///
  /// In en, this message translates to:
  /// **'Back to Contract Details'**
  String get backToContractDetails;

  /// No description provided for @approveTerminationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Approve termination?'**
  String get approveTerminationQuestion;

  /// No description provided for @approveTerminationMessage.
  ///
  /// In en, this message translates to:
  /// **'Approving this request will end the simulated rental contract. Historical contract, payment, and activity records will remain available.'**
  String get approveTerminationMessage;

  /// No description provided for @approveTermination.
  ///
  /// In en, this message translates to:
  /// **'Approve Termination'**
  String get approveTermination;

  /// No description provided for @terminationApprovedMessage.
  ///
  /// In en, this message translates to:
  /// **'Termination approved. The simulated rental contract is now terminated.'**
  String get terminationApprovedMessage;

  /// No description provided for @rejectTerminationQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject termination request?'**
  String get rejectTerminationQuestion;

  /// No description provided for @rejectTerminationMessage.
  ///
  /// In en, this message translates to:
  /// **'The simulated rental contract will remain in effect. You may optionally add a note for the request history.'**
  String get rejectTerminationMessage;

  /// No description provided for @rejectionNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Rejection Note (Optional)'**
  String get rejectionNoteOptional;

  /// No description provided for @rejectionNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a short explanation if you want to.'**
  String get rejectionNoteHint;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject Request'**
  String get rejectRequest;

  /// No description provided for @terminationRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Termination request rejected. The simulated rental contract remains in effect.'**
  String get terminationRejectedMessage;

  /// No description provided for @approvingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Approving...'**
  String get approvingEllipsis;

  /// No description provided for @terminationReviewTrainingNotice.
  ///
  /// In en, this message translates to:
  /// **'Training environment: this termination workflow is simulated. No legal termination or real-world financial transaction is performed.'**
  String get terminationReviewTrainingNotice;

  /// No description provided for @terminationRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Termination Request'**
  String get terminationRequestTitle;

  /// No description provided for @requestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested By'**
  String get requestedBy;

  /// No description provided for @requesterRole.
  ///
  /// In en, this message translates to:
  /// **'Requester Role'**
  String get requesterRole;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @decision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get decision;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @decidedAt.
  ///
  /// In en, this message translates to:
  /// **'Decided At'**
  String get decidedAt;

  /// No description provided for @effectiveAt.
  ///
  /// In en, this message translates to:
  /// **'Effective At'**
  String get effectiveAt;

  /// No description provided for @decisionNote.
  ///
  /// In en, this message translates to:
  /// **'Decision Note'**
  String get decisionNote;

  /// No description provided for @terminationApprovedHistorical.
  ///
  /// In en, this message translates to:
  /// **'This termination request was approved. The simulated contract is preserved as a historical read-only record.'**
  String get terminationApprovedHistorical;

  /// No description provided for @terminationRejectedNotTerminated.
  ///
  /// In en, this message translates to:
  /// **'This termination request was rejected. The simulated rental relationship was not terminated by this request.'**
  String get terminationRejectedNotTerminated;

  /// No description provided for @youSubmittedRequestNote.
  ///
  /// In en, this message translates to:
  /// **'You submitted this request. Only the other contract party can approve or reject it.'**
  String get youSubmittedRequestNote;

  /// No description provided for @approveOrRejectNote.
  ///
  /// In en, this message translates to:
  /// **'Approve to end the simulated rental contract, or reject to keep the contract continuing. Historical records are preserved in either case.'**
  String get approveOrRejectNote;

  /// No description provided for @terminationCannotChange.
  ///
  /// In en, this message translates to:
  /// **'This termination request cannot be changed from the current account or contract state.'**
  String get terminationCannotChange;

  /// No description provided for @whatHappensNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next?'**
  String get whatHappensNext;

  /// No description provided for @terminationApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Termination Approved'**
  String get terminationApprovedTitle;

  /// No description provided for @alreadyApprovedNoDecision.
  ///
  /// In en, this message translates to:
  /// **'This request has already been approved. No further decision is available.'**
  String get alreadyApprovedNoDecision;

  /// No description provided for @terminationRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Termination Rejected'**
  String get terminationRejectedTitle;

  /// No description provided for @alreadyRejectedNoDecision.
  ///
  /// In en, this message translates to:
  /// **'This request has already been rejected. No further decision is available.'**
  String get alreadyRejectedNoDecision;

  /// No description provided for @awaitingOtherParty.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Other Party'**
  String get awaitingOtherParty;

  /// No description provided for @youRequestedTermination.
  ///
  /// In en, this message translates to:
  /// **'You requested this termination. The other contract party must review it before the request can be completed.'**
  String get youRequestedTermination;

  /// No description provided for @reviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Review Unavailable'**
  String get reviewUnavailable;

  /// No description provided for @cannotApproveRejectState.
  ///
  /// In en, this message translates to:
  /// **'You cannot approve or reject this request in its current state.'**
  String get cannotApproveRejectState;

  /// No description provided for @refreshBeforeDecision.
  ///
  /// In en, this message translates to:
  /// **'Refresh the latest status before attempting another decision.'**
  String get refreshBeforeDecision;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// No description provided for @couldNotLoadTerminationRequest.
  ///
  /// In en, this message translates to:
  /// **'Could Not Load Termination Request'**
  String get couldNotLoadTerminationRequest;

  /// No description provided for @directoryUpper.
  ///
  /// In en, this message translates to:
  /// **'DIRECTORY'**
  String get directoryUpper;

  /// No description provided for @ownerUpper.
  ///
  /// In en, this message translates to:
  /// **'OWNER'**
  String get ownerUpper;

  /// No description provided for @durationUpper.
  ///
  /// In en, this message translates to:
  /// **'DURATION'**
  String get durationUpper;

  /// No description provided for @startsUpper.
  ///
  /// In en, this message translates to:
  /// **'STARTS'**
  String get startsUpper;

  /// No description provided for @descriptionUpper.
  ///
  /// In en, this message translates to:
  /// **'DESCRIPTION'**
  String get descriptionUpper;

  /// No description provided for @conditionsUpper.
  ///
  /// In en, this message translates to:
  /// **'CONDITIONS'**
  String get conditionsUpper;

  /// No description provided for @monthlyUpper.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY'**
  String get monthlyUpper;

  /// No description provided for @capacityUpper.
  ///
  /// In en, this message translates to:
  /// **'CAPACITY'**
  String get capacityUpper;

  /// No description provided for @startingUpper.
  ///
  /// In en, this message translates to:
  /// **'STARTING'**
  String get startingUpper;

  /// No description provided for @publicUpper.
  ///
  /// In en, this message translates to:
  /// **'PUBLIC'**
  String get publicUpper;

  /// No description provided for @expiresUpper.
  ///
  /// In en, this message translates to:
  /// **'EXPIRES'**
  String get expiresUpper;

  /// No description provided for @landlordUpper.
  ///
  /// In en, this message translates to:
  /// **'LANDLORD'**
  String get landlordUpper;

  /// No description provided for @tenantUpper.
  ///
  /// In en, this message translates to:
  /// **'TENANT'**
  String get tenantUpper;

  /// No description provided for @roomsUpper.
  ///
  /// In en, this message translates to:
  /// **'ROOMS'**
  String get roomsUpper;

  /// No description provided for @bathroomsUpper.
  ///
  /// In en, this message translates to:
  /// **'BATHROOMS'**
  String get bathroomsUpper;

  /// No description provided for @areaUpper.
  ///
  /// In en, this message translates to:
  /// **'AREA'**
  String get areaUpper;

  /// No description provided for @periodUpper.
  ///
  /// In en, this message translates to:
  /// **'PERIOD'**
  String get periodUpper;

  /// No description provided for @amountUpper.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT'**
  String get amountUpper;

  /// No description provided for @termsUpper.
  ///
  /// In en, this message translates to:
  /// **'TERMS'**
  String get termsUpper;

  /// No description provided for @retryUpper.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get retryUpper;

  /// No description provided for @frequencyUpper.
  ///
  /// In en, this message translates to:
  /// **'FREQUENCY'**
  String get frequencyUpper;

  /// No description provided for @typeUpper.
  ///
  /// In en, this message translates to:
  /// **'TYPE'**
  String get typeUpper;

  /// No description provided for @furnishedUpper.
  ///
  /// In en, this message translates to:
  /// **'FURNISHED'**
  String get furnishedUpper;

  /// No description provided for @buildingUpper.
  ///
  /// In en, this message translates to:
  /// **'BUILDING'**
  String get buildingUpper;

  /// No description provided for @floorUpper.
  ///
  /// In en, this message translates to:
  /// **'FLOOR'**
  String get floorUpper;

  /// No description provided for @unitUpper.
  ///
  /// In en, this message translates to:
  /// **'UNIT'**
  String get unitUpper;

  /// No description provided for @dateUpper.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get dateUpper;

  /// No description provided for @statusUpper.
  ///
  /// In en, this message translates to:
  /// **'STATUS'**
  String get statusUpper;

  /// No description provided for @shareUpper.
  ///
  /// In en, this message translates to:
  /// **'SHARE'**
  String get shareUpper;

  /// No description provided for @cancelUpper.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancelUpper;

  /// No description provided for @approveUpper.
  ///
  /// In en, this message translates to:
  /// **'APPROVE'**
  String get approveUpper;

  /// No description provided for @requestedUpper.
  ///
  /// In en, this message translates to:
  /// **'REQUESTED'**
  String get requestedUpper;

  /// No description provided for @rejectUpper.
  ///
  /// In en, this message translates to:
  /// **'REJECT'**
  String get rejectUpper;

  /// No description provided for @startUpper.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get startUpper;

  /// No description provided for @endUpper.
  ///
  /// In en, this message translates to:
  /// **'END'**
  String get endUpper;

  /// No description provided for @continueUpper.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get continueUpper;

  /// No description provided for @paymentUpper.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT'**
  String get paymentUpper;

  /// No description provided for @copyUpper.
  ///
  /// In en, this message translates to:
  /// **'COPY'**
  String get copyUpper;

  /// No description provided for @applyUpper.
  ///
  /// In en, this message translates to:
  /// **'APPLY'**
  String get applyUpper;

  /// No description provided for @invitationStatusPendingUpper.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get invitationStatusPendingUpper;

  /// No description provided for @invitationStatusAcceptedUpper.
  ///
  /// In en, this message translates to:
  /// **'ACCEPTED'**
  String get invitationStatusAcceptedUpper;

  /// No description provided for @invitationStatusDeclinedUpper.
  ///
  /// In en, this message translates to:
  /// **'DECLINED'**
  String get invitationStatusDeclinedUpper;

  /// No description provided for @invitationStatusCancelledUpper.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get invitationStatusCancelledUpper;

  /// No description provided for @invitationStatusExpiredUpper.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get invitationStatusExpiredUpper;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @titleWithMessage.
  ///
  /// In en, this message translates to:
  /// **'{title}: {message}'**
  String titleWithMessage(Object title, Object message);

  /// No description provided for @contractAttachmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract Attachments'**
  String get contractAttachmentsTitle;

  /// No description provided for @contractAttachmentsAttachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Attached Contract Images'**
  String get contractAttachmentsAttachedTitle;

  /// No description provided for @contractAttachmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional photos of the paper rental contract. Up to {max} pages, 5 MB each (JPEG, PNG or WebP).'**
  String contractAttachmentsSubtitle(int max);

  /// No description provided for @contractAttachmentsPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} pages attached'**
  String contractAttachmentsPageCount(int count, int max);

  /// No description provided for @contractAttachmentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contract images attached.'**
  String get contractAttachmentsEmpty;

  /// No description provided for @contractAttachmentsGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get contractAttachmentsGallery;

  /// No description provided for @contractAttachmentsCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get contractAttachmentsCamera;

  /// No description provided for @contractAttachmentsPage.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String contractAttachmentsPage(int number);

  /// No description provided for @contractAttachmentsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get contractAttachmentsRemove;

  /// No description provided for @contractAttachmentsReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get contractAttachmentsReplace;

  /// No description provided for @contractAttachmentsMoveEarlier.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get contractAttachmentsMoveEarlier;

  /// No description provided for @contractAttachmentsMoveLater.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get contractAttachmentsMoveLater;

  /// No description provided for @contractAttachmentsUploadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Contract image uploaded successfully.'**
  String get contractAttachmentsUploadSuccess;

  /// No description provided for @contractAttachmentsTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The selected image is too large.'**
  String get contractAttachmentsTooLarge;

  /// No description provided for @contractAttachmentsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported image format.'**
  String get contractAttachmentsUnsupported;

  /// No description provided for @contractAttachmentsHeic.
  ///
  /// In en, this message translates to:
  /// **'HEIC photos are not supported. Choose a JPEG, PNG or WebP image.'**
  String get contractAttachmentsHeic;

  /// No description provided for @contractAttachmentsLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of contract images reached.'**
  String get contractAttachmentsLimitReached;

  /// No description provided for @contractAttachmentsUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. Please try again.'**
  String get contractAttachmentsUploadFailed;

  /// No description provided for @contractAttachmentsNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to view this attachment.'**
  String get contractAttachmentsNoPermission;

  /// No description provided for @contractAttachmentsNewerRevision.
  ///
  /// In en, this message translates to:
  /// **'A newer contract revision is available.'**
  String get contractAttachmentsNewerRevision;

  /// No description provided for @contractAttachmentsReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Contract attachments are read-only after approval.'**
  String get contractAttachmentsReadOnly;

  /// No description provided for @contractAttachmentsLockedForReview.
  ///
  /// In en, this message translates to:
  /// **'Contract images cannot be changed while the tenant is reviewing them.'**
  String get contractAttachmentsLockedForReview;

  /// No description provided for @contractAttachmentsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This image is already attached.'**
  String get contractAttachmentsDuplicate;

  /// No description provided for @contractAttachmentsUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading contract images… {done} of {total}'**
  String contractAttachmentsUploading(int done, int total);

  /// No description provided for @contractAttachmentsUploadComplete.
  ///
  /// In en, this message translates to:
  /// **'All contract images were uploaded.'**
  String get contractAttachmentsUploadComplete;

  /// No description provided for @contractAttachmentsUploadSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'Some contract images failed to upload. Your contract was saved — retry the failed images.'**
  String get contractAttachmentsUploadSomeFailed;

  /// No description provided for @contractAttachmentsRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed uploads'**
  String get contractAttachmentsRetryFailed;

  /// No description provided for @contractAttachmentsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get contractAttachmentsRetry;

  /// No description provided for @contractAttachmentsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be loaded.'**
  String get contractAttachmentsLoadFailed;

  /// No description provided for @contractAttachmentsViewerPosition.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String contractAttachmentsViewerPosition(int current, int total);

  /// No description provided for @contractAttachmentsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get contractAttachmentsClose;

  /// No description provided for @contractAttachmentsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get contractAttachmentsPrevious;

  /// No description provided for @contractAttachmentsNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get contractAttachmentsNext;

  /// No description provided for @contractAttachmentsTapToView.
  ///
  /// In en, this message translates to:
  /// **'Tap a page to view it full screen and zoom in.'**
  String get contractAttachmentsTapToView;

  /// No description provided for @contractAttachmentsViewingNotApproval.
  ///
  /// In en, this message translates to:
  /// **'Viewing the images does not approve the contract.'**
  String get contractAttachmentsViewingNotApproval;

  /// No description provided for @contractAttachmentsSupportingOnly.
  ///
  /// In en, this message translates to:
  /// **'Attachments are supporting images only, not proof of a legally executed agreement.'**
  String get contractAttachmentsSupportingOnly;

  /// No description provided for @contractAttachmentsPendingUpload.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get contractAttachmentsPendingUpload;

  /// No description provided for @contractAttachmentsUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get contractAttachmentsUploaded;

  /// No description provided for @contractAttachmentsUploadBeforeSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Some contract images could not be uploaded. Retry before sending the contract.'**
  String get contractAttachmentsUploadBeforeSendFailed;

  /// No description provided for @contractAttachmentsAddImages.
  ///
  /// In en, this message translates to:
  /// **'Add images'**
  String get contractAttachmentsAddImages;

  /// No description provided for @contractAttachmentsNewPage.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get contractAttachmentsNewPage;

  /// No description provided for @contractAttachmentsRevisionNotice.
  ///
  /// In en, this message translates to:
  /// **'These pages will be sent with the new revision for tenant review.'**
  String get contractAttachmentsRevisionNotice;

  /// No description provided for @rentalCategoryResidential.
  ///
  /// In en, this message translates to:
  /// **'Residential'**
  String get rentalCategoryResidential;

  /// No description provided for @rentalCategoryCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get rentalCategoryCommercial;

  /// No description provided for @rentalCategoryVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get rentalCategoryVehicle;

  /// No description provided for @rentalCategoryMachinery.
  ///
  /// In en, this message translates to:
  /// **'Machinery & equipment'**
  String get rentalCategoryMachinery;

  /// No description provided for @rentalCategoryResidentialHint.
  ///
  /// In en, this message translates to:
  /// **'Apartments, houses, villas and chalets'**
  String get rentalCategoryResidentialHint;

  /// No description provided for @rentalCategoryCommercialHint.
  ///
  /// In en, this message translates to:
  /// **'Shops, offices, warehouses and showrooms'**
  String get rentalCategoryCommercialHint;

  /// No description provided for @rentalCategoryVehicleHint.
  ///
  /// In en, this message translates to:
  /// **'Cars, pickups and vans'**
  String get rentalCategoryVehicleHint;

  /// No description provided for @rentalCategoryMachineryHint.
  ///
  /// In en, this message translates to:
  /// **'Excavators, loaders, cranes and generators'**
  String get rentalCategoryMachineryHint;

  /// No description provided for @rentalCategoryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you renting?'**
  String get rentalCategoryPickerTitle;

  /// No description provided for @rentalCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Rental category'**
  String get rentalCategoryLabel;

  /// No description provided for @changeRentalCategory.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeRentalCategory;

  /// No description provided for @subtypeChaletFarm.
  ///
  /// In en, this message translates to:
  /// **'Chalet or farm'**
  String get subtypeChaletFarm;

  /// No description provided for @subtypeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get subtypeShop;

  /// No description provided for @subtypeOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get subtypeOffice;

  /// No description provided for @subtypeWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get subtypeWarehouse;

  /// No description provided for @subtypeShowroom.
  ///
  /// In en, this message translates to:
  /// **'Showroom'**
  String get subtypeShowroom;

  /// No description provided for @subtypeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get subtypeCar;

  /// No description provided for @subtypePickupVan.
  ///
  /// In en, this message translates to:
  /// **'Pickup or van'**
  String get subtypePickupVan;

  /// No description provided for @subtypeExcavator.
  ///
  /// In en, this message translates to:
  /// **'Excavator'**
  String get subtypeExcavator;

  /// No description provided for @subtypeLoader.
  ///
  /// In en, this message translates to:
  /// **'Loader'**
  String get subtypeLoader;

  /// No description provided for @subtypeBulldozer.
  ///
  /// In en, this message translates to:
  /// **'Bulldozer'**
  String get subtypeBulldozer;

  /// No description provided for @subtypeCrane.
  ///
  /// In en, this message translates to:
  /// **'Crane'**
  String get subtypeCrane;

  /// No description provided for @subtypeForklift.
  ///
  /// In en, this message translates to:
  /// **'Forklift'**
  String get subtypeForklift;

  /// No description provided for @subtypeGenerator.
  ///
  /// In en, this message translates to:
  /// **'Generator'**
  String get subtypeGenerator;

  /// No description provided for @subtypeConcreteMixer.
  ///
  /// In en, this message translates to:
  /// **'Concrete mixer'**
  String get subtypeConcreteMixer;

  /// No description provided for @pricingUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Pricing unit'**
  String get pricingUnitLabel;

  /// No description provided for @pricingUnitDay.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get pricingUnitDay;

  /// No description provided for @pricingUnitWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get pricingUnitWeek;

  /// No description provided for @pricingUnitMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get pricingUnitMonth;

  /// No description provided for @dailyPrice.
  ///
  /// In en, this message translates to:
  /// **'Daily price'**
  String get dailyPrice;

  /// No description provided for @weeklyPrice.
  ///
  /// In en, this message translates to:
  /// **'Weekly price'**
  String get weeklyPrice;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get unitPrice;

  /// No description provided for @frequencyEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get frequencyEveryYear;

  /// No description provided for @frequency12Months.
  ///
  /// In en, this message translates to:
  /// **'12 Months'**
  String get frequency12Months;

  /// No description provided for @selectorUnitMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get selectorUnitMonth;

  /// No description provided for @selectorUnitMonths.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get selectorUnitMonths;

  /// No description provided for @selectorUnitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get selectorUnitDays;

  /// No description provided for @selectorUnitWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get selectorUnitWeek;

  /// No description provided for @selectorUnitWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get selectorUnitWeeks;

  /// No description provided for @billingSinglePayment.
  ///
  /// In en, this message translates to:
  /// **'One payment on the start date'**
  String get billingSinglePayment;

  /// No description provided for @billingEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'Every {days} days'**
  String billingEveryNDays(int days);

  /// No description provided for @billingEveryNWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{Every week} other{Every {weeks} weeks}}'**
  String billingEveryNWeeks(int weeks);

  /// No description provided for @singlePaymentNotice.
  ///
  /// In en, this message translates to:
  /// **'This contract is paid in one payment on the start date.'**
  String get singlePaymentNotice;

  /// No description provided for @periodMonthN.
  ///
  /// In en, this message translates to:
  /// **'Month {n}'**
  String periodMonthN(int n);

  /// No description provided for @periodWeekN.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String periodWeekN(int n);

  /// No description provided for @periodDayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String periodDayN(int n);

  /// No description provided for @periodDayRange.
  ///
  /// In en, this message translates to:
  /// **'Day {from}–{to}'**
  String periodDayRange(int from, int to);

  /// No description provided for @attributeRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get attributeRequired;

  /// No description provided for @attributeRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a value between {min} and {max}.'**
  String attributeRange(String min, String max);

  /// No description provided for @attributeMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Use {count} characters or fewer.'**
  String attributeMaxLength(int count);

  /// No description provided for @attributeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value.'**
  String get attributeInvalid;

  /// No description provided for @dailyLengthRange.
  ///
  /// In en, this message translates to:
  /// **'Daily contracts must be between {min} and {max} days.'**
  String dailyLengthRange(int min, int max);

  /// No description provided for @weeklyLengthRange.
  ///
  /// In en, this message translates to:
  /// **'Weekly contracts must be between {min} and {max} days.'**
  String weeklyLengthRange(int min, int max);

  /// No description provided for @unitPricePositive.
  ///
  /// In en, this message translates to:
  /// **'Enter a price greater than zero.'**
  String get unitPricePositive;

  /// No description provided for @pricingUnitNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This pricing unit is not available for the selected type.'**
  String get pricingUnitNotAvailable;

  /// No description provided for @securityDepositInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid deposit amount.'**
  String get securityDepositInvalid;

  /// No description provided for @assetTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a type.'**
  String get assetTypeRequired;

  /// No description provided for @upfrontWholePaymentsOnly.
  ///
  /// In en, this message translates to:
  /// **'The upfront amount must cover whole scheduled payments exactly.'**
  String get upfrontWholePaymentsOnly;

  /// No description provided for @securityDeposit.
  ///
  /// In en, this message translates to:
  /// **'Security deposit'**
  String get securityDeposit;

  /// No description provided for @securityDepositHint.
  ///
  /// In en, this message translates to:
  /// **'Optional refundable guarantee. It is shown on the contract and never charged.'**
  String get securityDepositHint;

  /// No description provided for @vehicleInformation.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Information'**
  String get vehicleInformation;

  /// No description provided for @equipmentInformation.
  ///
  /// In en, this message translates to:
  /// **'Equipment Information'**
  String get equipmentInformation;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get vehicleDetails;

  /// No description provided for @equipmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Equipment Details'**
  String get equipmentDetails;

  /// No description provided for @assetType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get assetType;

  /// No description provided for @vehicleName.
  ///
  /// In en, this message translates to:
  /// **'Vehicle name'**
  String get vehicleName;

  /// No description provided for @vehicleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Toyota Corolla 2022'**
  String get vehicleNameHint;

  /// No description provided for @equipmentName.
  ///
  /// In en, this message translates to:
  /// **'Equipment name'**
  String get equipmentName;

  /// No description provided for @equipmentNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hyundai R220 excavator'**
  String get equipmentNameHint;

  /// No description provided for @pickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get pickupLocation;

  /// No description provided for @workSite.
  ///
  /// In en, this message translates to:
  /// **'Work site'**
  String get workSite;

  /// No description provided for @rentalTerms.
  ///
  /// In en, this message translates to:
  /// **'Rental Terms'**
  String get rentalTerms;

  /// No description provided for @totalContractValue.
  ///
  /// In en, this message translates to:
  /// **'Total contract value'**
  String get totalContractValue;

  /// No description provided for @numberOfPayments.
  ///
  /// In en, this message translates to:
  /// **'Number of payments'**
  String get numberOfPayments;

  /// No description provided for @paymentsCoveredByUpfront.
  ///
  /// In en, this message translates to:
  /// **'Payments covered by upfront'**
  String get paymentsCoveredByUpfront;

  /// No description provided for @contractLength.
  ///
  /// In en, this message translates to:
  /// **'Contract length'**
  String get contractLength;

  /// No description provided for @valueDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String valueDays(int count);

  /// No description provided for @valueMeters.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String valueMeters(String value);

  /// No description provided for @valuePercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String valuePercent(String value);

  /// No description provided for @valueKm.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String valueKm(String value);

  /// No description provided for @valueHours.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String valueHours(String value);

  /// No description provided for @valueUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get valueUnlimited;

  /// No description provided for @valueNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get valueNotSpecified;

  /// No description provided for @drivingLicenseConfirmation.
  ///
  /// In en, this message translates to:
  /// **'I confirm that I hold a valid driving license.'**
  String get drivingLicenseConfirmation;

  /// No description provided for @drivingLicenseConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm your driving license to approve this contract.'**
  String get drivingLicenseConfirmationRequired;

  /// No description provided for @attrMaxGuests.
  ///
  /// In en, this message translates to:
  /// **'Max guests'**
  String get attrMaxGuests;

  /// No description provided for @attrHasPool.
  ///
  /// In en, this message translates to:
  /// **'Pool'**
  String get attrHasPool;

  /// No description provided for @attrFloorLevel.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get attrFloorLevel;

  /// No description provided for @attrFrontageWidth.
  ///
  /// In en, this message translates to:
  /// **'Frontage width'**
  String get attrFrontageWidth;

  /// No description provided for @attrStreetFacing.
  ///
  /// In en, this message translates to:
  /// **'Street-facing'**
  String get attrStreetFacing;

  /// No description provided for @attrPermittedActivity.
  ///
  /// In en, this message translates to:
  /// **'Permitted business activity'**
  String get attrPermittedActivity;

  /// No description provided for @attrKeyMoney.
  ///
  /// In en, this message translates to:
  /// **'Key money'**
  String get attrKeyMoney;

  /// No description provided for @attrAnnualIncrease.
  ///
  /// In en, this message translates to:
  /// **'Annual rent increase %'**
  String get attrAnnualIncrease;

  /// No description provided for @attrSeparateMeters.
  ///
  /// In en, this message translates to:
  /// **'Separate electricity and water meters'**
  String get attrSeparateMeters;

  /// No description provided for @attrSignageAllowed.
  ///
  /// In en, this message translates to:
  /// **'Signage allowed'**
  String get attrSignageAllowed;

  /// No description provided for @attrBusinessLicenseBy.
  ///
  /// In en, this message translates to:
  /// **'Business license handled by'**
  String get attrBusinessLicenseBy;

  /// No description provided for @attrMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get attrMake;

  /// No description provided for @attrModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get attrModel;

  /// No description provided for @attrYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get attrYear;

  /// No description provided for @attrPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get attrPlateNumber;

  /// No description provided for @attrColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get attrColor;

  /// No description provided for @attrTransmission.
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get attrTransmission;

  /// No description provided for @attrFuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel type'**
  String get attrFuelType;

  /// No description provided for @attrSeats.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get attrSeats;

  /// No description provided for @attrOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer at handover'**
  String get attrOdometer;

  /// No description provided for @attrIncludedKmPerDay.
  ///
  /// In en, this message translates to:
  /// **'Included km per day'**
  String get attrIncludedKmPerDay;

  /// No description provided for @attrExtraKmFee.
  ///
  /// In en, this message translates to:
  /// **'Extra km fee'**
  String get attrExtraKmFee;

  /// No description provided for @attrFuelPolicy.
  ///
  /// In en, this message translates to:
  /// **'Fuel policy'**
  String get attrFuelPolicy;

  /// No description provided for @attrInsuranceType.
  ///
  /// In en, this message translates to:
  /// **'Insurance type'**
  String get attrInsuranceType;

  /// No description provided for @attrTrafficFinesPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Traffic fines paid by'**
  String get attrTrafficFinesPaidBy;

  /// No description provided for @attrMinimumDriverAge.
  ///
  /// In en, this message translates to:
  /// **'Minimum driver age'**
  String get attrMinimumDriverAge;

  /// No description provided for @attrDeliveryIncluded.
  ///
  /// In en, this message translates to:
  /// **'Delivery included'**
  String get attrDeliveryIncluded;

  /// No description provided for @attrSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial or registration number'**
  String get attrSerialNumber;

  /// No description provided for @attrCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get attrCapacity;

  /// No description provided for @attrCapacityUnit.
  ///
  /// In en, this message translates to:
  /// **'Capacity unit'**
  String get attrCapacityUnit;

  /// No description provided for @attrHourMeter.
  ///
  /// In en, this message translates to:
  /// **'Hour meter at handover'**
  String get attrHourMeter;

  /// No description provided for @attrOperatorIncluded.
  ///
  /// In en, this message translates to:
  /// **'Operator included'**
  String get attrOperatorIncluded;

  /// No description provided for @attrOperatorCostIncluded.
  ///
  /// In en, this message translates to:
  /// **'Operator cost included in price'**
  String get attrOperatorCostIncluded;

  /// No description provided for @attrOperatorDailyCost.
  ///
  /// In en, this message translates to:
  /// **'Operator daily cost'**
  String get attrOperatorDailyCost;

  /// No description provided for @attrMaxHoursPerDay.
  ///
  /// In en, this message translates to:
  /// **'Max working hours per day'**
  String get attrMaxHoursPerDay;

  /// No description provided for @attrOvertimeRate.
  ///
  /// In en, this message translates to:
  /// **'Overtime rate per hour'**
  String get attrOvertimeRate;

  /// No description provided for @attrFuelPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Fuel on'**
  String get attrFuelPaidBy;

  /// No description provided for @attrTransportIncluded.
  ///
  /// In en, this message translates to:
  /// **'Transport to site included'**
  String get attrTransportIncluded;

  /// No description provided for @attrMaintenanceBy.
  ///
  /// In en, this message translates to:
  /// **'Maintenance responsibility'**
  String get attrMaintenanceBy;

  /// No description provided for @attrDamageResponsibility.
  ///
  /// In en, this message translates to:
  /// **'Damage responsibility'**
  String get attrDamageResponsibility;

  /// No description provided for @attrInsured.
  ///
  /// In en, this message translates to:
  /// **'Insurance included'**
  String get attrInsured;

  /// No description provided for @optFloorGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get optFloorGround;

  /// No description provided for @optFloorMezzanine.
  ///
  /// In en, this message translates to:
  /// **'Mezzanine'**
  String get optFloorMezzanine;

  /// No description provided for @optFloorBasement.
  ///
  /// In en, this message translates to:
  /// **'Basement'**
  String get optFloorBasement;

  /// No description provided for @optFloorUpper.
  ///
  /// In en, this message translates to:
  /// **'Upper'**
  String get optFloorUpper;

  /// No description provided for @optPartyRenter.
  ///
  /// In en, this message translates to:
  /// **'Renter'**
  String get optPartyRenter;

  /// No description provided for @optPartyOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get optPartyOwner;

  /// No description provided for @optTransmissionAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get optTransmissionAutomatic;

  /// No description provided for @optTransmissionManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get optTransmissionManual;

  /// No description provided for @optFuelPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get optFuelPetrol;

  /// No description provided for @optFuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get optFuelDiesel;

  /// No description provided for @optFuelHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get optFuelHybrid;

  /// No description provided for @optFuelElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get optFuelElectric;

  /// No description provided for @optFuelPolicySameLevel.
  ///
  /// In en, this message translates to:
  /// **'Return at the same level'**
  String get optFuelPolicySameLevel;

  /// No description provided for @optFuelPolicyFullToFull.
  ///
  /// In en, this message translates to:
  /// **'Full to full'**
  String get optFuelPolicyFullToFull;

  /// No description provided for @optInsuranceThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third-party'**
  String get optInsuranceThirdParty;

  /// No description provided for @optInsuranceComprehensive.
  ///
  /// In en, this message translates to:
  /// **'Comprehensive'**
  String get optInsuranceComprehensive;

  /// No description provided for @optCapacityTons.
  ///
  /// In en, this message translates to:
  /// **'Tons'**
  String get optCapacityTons;

  /// No description provided for @optCapacityCubicMeters.
  ///
  /// In en, this message translates to:
  /// **'m³'**
  String get optCapacityCubicMeters;

  /// No description provided for @optCapacityKva.
  ///
  /// In en, this message translates to:
  /// **'kVA'**
  String get optCapacityKva;

  /// No description provided for @optCapacityMetersReach.
  ///
  /// In en, this message translates to:
  /// **'Meters reach'**
  String get optCapacityMetersReach;

  /// No description provided for @upfrontCoversPayments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Covers the first scheduled payment.} other{Covers the first {count} scheduled payments.}}'**
  String upfrontCoversPayments(int count);

  /// No description provided for @enterPriceToPreview.
  ///
  /// In en, this message translates to:
  /// **'Enter the price and dates to preview the payments.'**
  String get enterPriceToPreview;

  /// No description provided for @selectOption.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectOption;

  /// No description provided for @optionalField.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalField;

  /// No description provided for @regularPayment.
  ///
  /// In en, this message translates to:
  /// **'Regular payment'**
  String get regularPayment;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
