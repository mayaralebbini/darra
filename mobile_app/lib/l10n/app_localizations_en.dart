// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DARRA';

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String get monthShortJan => 'Jan';

  @override
  String get monthShortFeb => 'Feb';

  @override
  String get monthShortMar => 'Mar';

  @override
  String get monthShortApr => 'Apr';

  @override
  String get monthShortMay => 'May';

  @override
  String get monthShortJun => 'Jun';

  @override
  String get monthShortJul => 'Jul';

  @override
  String get monthShortAug => 'Aug';

  @override
  String get monthShortSep => 'Sep';

  @override
  String get monthShortOct => 'Oct';

  @override
  String get monthShortNov => 'Nov';

  @override
  String get monthShortDec => 'Dec';

  @override
  String get currencyJod => 'JOD';

  @override
  String amountJod(Object amount) {
    return '$amount JOD';
  }

  @override
  String jodAmount(Object amount) {
    return 'JOD $amount';
  }

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSheetTitle => 'Choose Language';

  @override
  String get settingsLanguageUpdated => 'Language updated.';

  @override
  String get errorRequestNotCompletedRetry =>
      'The request could not be completed. Please try again.';

  @override
  String get errorInvalidServerResponse =>
      'DARRA received an invalid response from the server.';

  @override
  String get errorRequestCancelled => 'The request was cancelled.';

  @override
  String get errorRequestTimedOut => 'The request timed out. Please try again.';

  @override
  String get errorNetworkUnavailable =>
      'We could not reach DARRA. Check your connection and try again.';

  @override
  String get errorSessionInvalid =>
      'Your session is no longer valid. Please sign in again.';

  @override
  String get errorNotAuthorized =>
      'You are not authorized to perform this action.';

  @override
  String get errorNotFound => 'The requested information could not be found.';

  @override
  String get errorConflict =>
      'The information changed before this request was completed.';

  @override
  String get errorValidation => 'One or more submitted values are invalid.';

  @override
  String get errorRateLimited =>
      'Too many requests were sent. Please try again shortly.';

  @override
  String get errorServer =>
      'DARRA could not complete the request. Please try again.';

  @override
  String get errorServiceUnavailable =>
      'This service is temporarily unavailable. Please try again.';

  @override
  String get errorRequestNotCompleted => 'The request could not be completed.';

  @override
  String get contractTerminationTitle => 'Contract Termination';

  @override
  String get contractTerminationChooseAction =>
      'Choose a supported contract termination action from Contract Details.';

  @override
  String get pageNotFoundTitle => 'Page Not Found';

  @override
  String get pageNotFoundMessage => 'The requested page could not be found.';

  @override
  String get trainingModeNotice => 'Training mode — all activity is simulated.';

  @override
  String homeActiveCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Active Cycles',
      one: '1 Active Cycle',
    );
    return '$_temp0';
  }

  @override
  String homePaymentsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Payments Due',
      one: '1 Payment Due',
      zero: 'No Payments Due',
    );
    return '$_temp0';
  }

  @override
  String get recoveryStepReady =>
      'If the account exists, the recovery step is ready.';

  @override
  String get recoveryPasswordUpdated =>
      'Your password has been updated. Sign in with your new password.';

  @override
  String get recoveryInvalidIdentifier =>
      'Enter a valid email address or mobile number.';

  @override
  String get recoveryInvalidPassword =>
      'Enter a password that meets all password requirements.';

  @override
  String get recoveryPasswordsMismatch => 'The passwords do not match.';

  @override
  String get recoveryStepExpired =>
      'This recovery step is no longer valid. Start again.';

  @override
  String get errorLoadInfoConnection =>
      'We could not load this information. Check your connection and try again.';

  @override
  String get recoveryStartFailed =>
      'We could not start password recovery. Please try again.';

  @override
  String get recoveryUnavailable =>
      'Password recovery is temporarily unavailable. Please try again.';

  @override
  String get recoveryResponseUnverified =>
      'The password recovery response could not be verified.';

  @override
  String get recoveryUpdateFailed =>
      'We could not update your password. Please try again.';

  @override
  String get errorAuthenticationRequired => 'Authentication is required.';

  @override
  String get homeLoadingSummary => 'Loading summary';

  @override
  String get homeSummaryUnavailable => 'Summary unavailable';

  @override
  String get moduleJam3ete => 'Jam3ete';

  @override
  String get moduleJam3eteDescription =>
      'Manage savings groups, contributions, members, and receiving cycles.';

  @override
  String get moduleRentals => 'Rentals';

  @override
  String get moduleRentalsDescription =>
      'Manage contracts, rental schedules, payments, and property commitments.';

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get homeWhatToManage => 'What would you like to manage today?';

  @override
  String get homeGoodMorning => 'Good morning';

  @override
  String get homeGoodAfternoon => 'Good afternoon';

  @override
  String get homeGoodEvening => 'Good evening';

  @override
  String get homeSummaryUnavailableMessage =>
      'Summary information is unavailable. You can still open either module.';

  @override
  String get retry => 'Retry';

  @override
  String openItem(Object title) {
    return 'Open $title';
  }

  @override
  String get back => 'Back';

  @override
  String get darraLogo => 'DARRA logo';

  @override
  String get notifications => 'Notifications';

  @override
  String get openProfile => 'Open profile';

  @override
  String get home => 'Home';

  @override
  String get publicJam3ete => 'Public Jam3ete';

  @override
  String get joinByCode => 'Join by Code';

  @override
  String get createJam3ete => 'Create Jam3ete';

  @override
  String get invitations => 'Invitations';

  @override
  String get reviewJoinRequest => 'Review Join Request';

  @override
  String get manageJam3ete => 'Manage Jam3ete';

  @override
  String get jam3eteDetails => 'Jam3ete Details';

  @override
  String get createContract => 'Create Contract';

  @override
  String get reviewContract => 'Review Contract';

  @override
  String get contractSaved => 'Contract Saved';

  @override
  String get tenantVerification => 'Tenant Verification';

  @override
  String get requestTermination => 'Request Termination';

  @override
  String get reviewTermination => 'Review Termination';

  @override
  String get contractDetails => 'Contract Details';

  @override
  String get unifiedWallet => 'Unified Wallet';

  @override
  String get allTransactions => 'All Transactions';

  @override
  String get transactionDetails => 'Transaction Details';

  @override
  String get paymentDetails => 'Payment Details';

  @override
  String get mockPaymentCard => 'Mock Payment Card';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get settings => 'Settings';

  @override
  String get wallet => 'Wallet';

  @override
  String get backToLogin => 'Back to Login';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordIntro =>
      'Enter the email address or mobile number linked to your account to continue with password recovery.';

  @override
  String get emailOrMobileLabel => 'Email or Mobile Number';

  @override
  String get emailOrMobileHint => 'Email or mobile number';

  @override
  String get forgotPasswordIdentifierHelper =>
      'Enter the email or mobile linked to your account.';

  @override
  String get continuing => 'Continuing...';

  @override
  String get continueAction => 'Continue';

  @override
  String get forgotPasswordPrivacyNote =>
      'For privacy, DARRA does not confirm whether an email address or mobile number is registered.';

  @override
  String get rememberedIt => 'Remembered it?';

  @override
  String get forgotPasswordTrainingNotice =>
      'Training mode — no real email or SMS is sent.';

  @override
  String get loginInvalidCredentials =>
      'The email/mobile or password is incorrect.';

  @override
  String get loginInactiveAccount =>
      'This account is inactive. Contact the training administrator.';

  @override
  String get validationEnterEmailOrMobile =>
      'Enter your email or mobile number.';

  @override
  String get validationEnterPassword => 'Enter your password.';

  @override
  String validationPasswordMinLength(Object minLength) {
    return 'Password must be at least $minLength characters.';
  }

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String get loginIdentifierHint => 'Enter your email or mobile number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPasswordQuestion => 'Forgot Password?';

  @override
  String get login => 'Log In';

  @override
  String get noAccountQuestion => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create Account';

  @override
  String get loginTrainingNotice =>
      'Training mode: all data and activity are simulated.';

  @override
  String get registerGeneralError =>
      'We could not create your account. Check your connection and try again.';

  @override
  String get cardHolderPlaceholder => 'CARD HOLDER';

  @override
  String get validationEnterFullName => 'Enter your full name.';

  @override
  String get validationFullNameLength =>
      'Full name must be between 2 and 100 characters.';

  @override
  String get validationChooseUsername => 'Choose a username.';

  @override
  String get validationUsernameFormat =>
      'Use 3-30 letters, numbers, dots, or underscores.';

  @override
  String get validationEnterMobile => 'Enter your mobile number.';

  @override
  String get validationInvalidMobile => 'Enter a valid mobile number.';

  @override
  String get validationEnterEmail => 'Enter your email address.';

  @override
  String get validationInvalidEmail => 'Enter a valid email address.';

  @override
  String validationPasswordMaxLength(Object maxLength) {
    return 'Password must not exceed $maxLength characters.';
  }

  @override
  String get validationPasswordLetterNumber =>
      'Password must contain at least one letter and one number.';

  @override
  String get validationConfirmPassword => 'Confirm your password.';

  @override
  String get validationPasswordsMustMatch => 'Passwords must match.';

  @override
  String get registerUsernameInUse => 'This username is already in use.';

  @override
  String get registerEmailInUse => 'This email address is already in use.';

  @override
  String get registerMobileInUse => 'This mobile number is already in use.';

  @override
  String get registerAccountExists =>
      'An account already exists with one of the provided identifiers.';

  @override
  String get registerTermsMustBeAccepted =>
      'The current Terms and Conditions must be accepted.';

  @override
  String get registerDiscardTitle => 'Discard registration?';

  @override
  String get registerDiscardMessage => 'Discard the information you entered?';

  @override
  String get keepEditing => 'Keep Editing';

  @override
  String get discard => 'Discard';

  @override
  String get registerMustAcceptTerms =>
      'You must accept the Terms and Conditions.';

  @override
  String get registerJoinCommunity => 'Join the DARRA community today';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'e.g. Ahmad Al-Zoubi';

  @override
  String get usernameLabel => 'Username';

  @override
  String get mobileNumberLabel => 'Mobile Number';

  @override
  String get emailAddressLabel => 'Email Address';

  @override
  String get registerPasswordHelper =>
      'Use 8-72 characters with at least one letter and one number.';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get confirmPasswordHint => 'Confirm your password';

  @override
  String get registerMockCardNotice =>
      'A synthetic mock card is generated automatically after account creation. No real card data is collected here.';

  @override
  String get registerAgreePrefix => 'I agree to the ';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get registerAgreeAnd => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get demoMockPaymentData => 'DEMO / MOCK PAYMENT DATA';

  @override
  String get cardNumberLabel => 'Card Number';

  @override
  String get expiryLabel => 'Expiry';

  @override
  String get validationConfirmNewPassword => 'Confirm your new password.';

  @override
  String get resetPasswordTitle => 'Set a New Password';

  @override
  String get resetPasswordIntro =>
      'Create a new password for your DARRA training account.';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get newPasswordHint => 'Enter a new password';

  @override
  String get confirmNewPasswordLabel => 'Confirm New Password';

  @override
  String get confirmNewPasswordHint => 'Re-enter your new password';

  @override
  String get updating => 'Updating...';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get resetPasswordTrainingNotice =>
      'Training recovery flow — password recovery applies to DARRA training accounts only.';

  @override
  String passwordRuleMinLength(Object minLength) {
    return 'At least $minLength characters';
  }

  @override
  String get passwordRuleLetter => 'Contains at least one letter';

  @override
  String get passwordRuleNumber => 'Contains at least one number';

  @override
  String get passwordRequirements => 'Password requirements';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get returnToLogin => 'Return to Login';

  @override
  String get loggingOut => 'Logging Out...';

  @override
  String get logoutConfirmTitle => 'Log out of DARRA?';

  @override
  String get logoutConfirmMessage =>
      'You will return to the Log In screen. No real account or financial data is affected in this training build.';

  @override
  String get cancel => 'Cancel';

  @override
  String get logout => 'Log Out';

  @override
  String get legalEffectiveDate => 'August 4, 2026';

  @override
  String get legalAboutTitle => '1. About DARRA';

  @override
  String get legalAboutP1 =>
      'These Terms and Conditions govern the use of DARRA, a training application for simulated Jam3ete activities and rental payment tracking.';

  @override
  String get legalAboutP2 =>
      'DARRA is a training ledger and workflow platform. It is not a bank, payment processor, licensed financial institution, or legal electronic-signature service.';

  @override
  String get legalTrainingTitle => '2. Training Scope and Simulated Activity';

  @override
  String get legalTrainingP1 =>
      'All users, balances, cards, payments, deductions, credits, transfers, associations, properties, and contracts in this version are synthetic or simulated.';

  @override
  String get legalTrainingP2 =>
      'No real money is processed and no real financial transaction is completed through DARRA.';

  @override
  String get legalTrainingB1 =>
      'Do not enter real payment-card or banking information.';

  @override
  String get legalTrainingB2 =>
      'Do not enter a real PIN, CVV, CVC, or security code.';

  @override
  String get legalTrainingB3 =>
      'Do not treat simulated balances as real funds.';

  @override
  String get legalResponsibilitiesTitle => '3. User Responsibilities';

  @override
  String get legalResponsibilitiesP1 =>
      'You are responsible for keeping your account credentials private and for using the training application only for its intended learning and demonstration purposes.';

  @override
  String get legalResponsibilitiesB1 =>
      'Provide appropriate training information.';

  @override
  String get legalResponsibilitiesB2 =>
      'Use only accounts and records you are authorized to access.';

  @override
  String get legalResponsibilitiesB3 =>
      'Communicate respectfully with other training users.';

  @override
  String get legalResponsibilitiesB4 =>
      'Report unexpected behavior to the training administrator.';

  @override
  String get legalJam3eteTitle => '4. Jam3ete';

  @override
  String get legalJam3eteP1 =>
      'Jam3ete features simulate rotating savings associations. Memberships, shares, receiving turns, contributions, deductions, and transfers are training records only.';

  @override
  String get legalJam3eteP2 =>
      'Joining, approval, withdrawal, and payment statuses follow the approved DARRA training workflows and do not create real financial obligations.';

  @override
  String get legalRentalsTitle => '5. Rentals';

  @override
  String get legalRentalsP1 =>
      'The Rentals module simulates contract creation, approval, payment schedules, and payment tracking.';

  @override
  String get legalRentalsP2 =>
      'A contract or approval recorded in this training application does not replace a legally signed lease and does not process real rent payments.';

  @override
  String get legalWalletTitle => '6. Mock Wallet and Payment Card';

  @override
  String get legalWalletP1 =>
      'The DARRA wallet and payment card are simulated features. Displayed balances, card numbers, deductions, credits, and transfers have no real financial value.';

  @override
  String get legalWalletP2 =>
      'DARRA must never request or store a real card security code, PIN, CVV, or CVC.';

  @override
  String get legalPrivacyTitle => '7. Privacy and Data Use';

  @override
  String get legalPrivacyP1 =>
      'Training profile information may include your displayed name, username, mobile number, email address, and activity metadata required to demonstrate DARRA workflows.';

  @override
  String get legalPrivacyP2 =>
      'This information is used to operate and test the training experience. The training build must not be used to store sensitive real-world banking or identity-security data.';

  @override
  String get legalPrivacyP3 =>
      'Production privacy, retention, security, and compliance commitments require separate approval before any production deployment.';

  @override
  String get legalAccessTitle => '8. Account Access';

  @override
  String get legalAccessP1 =>
      'Access may be restricted when an account is inactive, a session expires, or the user does not have permission to open a specific record.';

  @override
  String get legalAccessP2 =>
      'You must not attempt to access another user’s protected training information without authorization.';

  @override
  String get legalAcceptanceTitle => '9. Acceptance and Future Changes';

  @override
  String get legalAcceptanceP1 =>
      'By selecting I Accept and Continue, you confirm that you have read and accepted the current version of these training Terms and Conditions.';

  @override
  String get legalAcceptanceP2 =>
      'The accepted terms version and acceptance time are recorded by DARRA for authenticated account workflows.';

  @override
  String get legalAcceptanceP3 =>
      'A later material update may require you to review and accept a new version before continuing to use DARRA.';

  @override
  String get termsSaveAcceptanceFailed =>
      'We could not save your acceptance. Check your connection and try again.';

  @override
  String get termsAccepted => 'Terms and Conditions accepted.';

  @override
  String get termsCouldNotVerify =>
      'The current Terms and Conditions could not be verified. Please try again later.';

  @override
  String get termsDeclineTitle => 'Decline Terms and Conditions?';

  @override
  String get termsDeclineRegisterMessage =>
      'You cannot create an account without accepting the Terms and Conditions.';

  @override
  String get termsDeclineContinueMessage =>
      'You cannot continue without accepting the Terms and Conditions.';

  @override
  String get keepReading => 'Keep Reading';

  @override
  String get decline => 'Decline';

  @override
  String termsVersionEffective(Object version, Object date) {
    return 'Version $version • Effective $date';
  }

  @override
  String get termsTrainingScopeNote =>
      'These are training-scope conditions and are not a substitute for production legal review.';

  @override
  String get trainingEnvironment => 'TRAINING ENVIRONMENT';

  @override
  String get termsSimulatedNotice =>
      'All data and financial activity are simulated. No real money is processed.';

  @override
  String get done => 'Done';

  @override
  String get acceptAndContinue => 'I Accept and Continue';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get editProfileNotAllowed =>
      'You are not allowed to edit this profile.';

  @override
  String get usernameInUse => 'That username is already in use.';

  @override
  String get editProfileCheckInfo =>
      'Check the profile information and try again.';

  @override
  String get editProfileSaveConnection =>
      'We could not save your profile. Check your connection and try again.';

  @override
  String get editProfileSaveUnavailable =>
      'DARRA could not save your profile right now.';

  @override
  String get editProfileSaveUnknown =>
      'Something went wrong while saving your profile.';

  @override
  String get profileNoAccess => 'You do not have access to this profile.';

  @override
  String get profileTemporarilyUnavailable =>
      'Profile information is temporarily unavailable.';

  @override
  String get profileCouldNotVerify =>
      'Profile information could not be verified.';

  @override
  String get profileLoadUnavailable =>
      'DARRA could not load your profile right now.';

  @override
  String get profileLoadUnknown =>
      'Something went wrong while loading your profile.';

  @override
  String get settingsNotAllowed =>
      'You are not allowed to open account settings.';

  @override
  String get settingsLoadConnection =>
      'We could not load your settings. Check your connection and try again.';

  @override
  String get settingsTemporarilyUnavailable =>
      'Your account settings are temporarily unavailable.';

  @override
  String get settingsCouldNotVerify =>
      'Your account settings could not be verified.';

  @override
  String get settingsUpdateUnavailable =>
      'DARRA could not update your settings right now.';

  @override
  String get settingsUnknown =>
      'Something went wrong with your account settings.';

  @override
  String get validationFullNameMin =>
      'Full name must be at least 2 characters.';

  @override
  String get validationFullNameMax80 =>
      'Full name must be 80 characters or fewer.';

  @override
  String get validationEnterUsername => 'Enter a username.';

  @override
  String get validationUsernameMin => 'Username must be at least 3 characters.';

  @override
  String get validationUsernameMax =>
      'Username must be 30 characters or fewer.';

  @override
  String get validationUsernameChars =>
      'Use letters, numbers, periods, or underscores only.';

  @override
  String get profileUpdated => 'Profile updated successfully.';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get editProfileDiscardMessage =>
      'Your unsaved profile changes will be lost.';

  @override
  String get fullNameInputHint => 'Enter your full name';

  @override
  String get fullNameHelper => 'Shown across your DARRA account.';

  @override
  String get usernameHelper =>
      '3–30 characters. Letters, numbers, periods, and underscores.';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get editProfileTrainingNotice =>
      'Training mode — profile changes are simulated and do not update a real account.';

  @override
  String get yourName => 'Your Name';

  @override
  String get editProfileIdentifiersNote =>
      'Email and mobile number are sign-in identifiers and are not editable in this training version.';

  @override
  String get sessionRequired => 'Session Required';

  @override
  String get couldNotLoadProfile => 'Could Not Load Profile';

  @override
  String get signIn => 'Sign In';

  @override
  String get backToProfile => 'Back to Profile';

  @override
  String get profileEditingUnavailable => 'Profile Editing Unavailable';

  @override
  String get profileTrainingNotice =>
      'Training mode — profile, wallet, and activity data are simulated.';

  @override
  String profileAvatarLabel(Object name) {
    return '$name profile avatar';
  }

  @override
  String get contracts => 'Contracts';

  @override
  String get manageMockPaymentCard => 'Manage Mock Payment Card';

  @override
  String get profileUnavailable => 'Profile Unavailable';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsLegal => 'Legal';

  @override
  String get settingsReviewTerms => 'Review DARRA training terms';

  @override
  String get settingsAccount => 'Account';

  @override
  String get notificationPreferenceUpdated =>
      'Notification preference updated.';

  @override
  String get inAppNotifications => 'In-app Notifications';

  @override
  String get inAppNotificationsControl =>
      'Control future in-app notifications from DARRA.';

  @override
  String get inAppNotificationsManaged =>
      'This preference is managed by your account permissions.';

  @override
  String get settingsTrainingNotice =>
      'DARRA Training Version — simulated data only. Notification settings affect the training experience only.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get settingsUnavailable => 'Settings Unavailable';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String dateMonthDayYear(Object month, Object day, Object year) {
    return '$month $day, $year';
  }

  @override
  String dateMonthDay(Object month, Object day) {
    return '$month $day';
  }

  @override
  String dateMonthYear(Object month, Object year) {
    return '$month $year';
  }

  @override
  String dateDayMonthYear(Object day, Object month, Object year) {
    return '$day $month $year';
  }

  @override
  String get notificationModuleSystem => 'System';

  @override
  String get filterAll => 'All';

  @override
  String get notificationsNoAccess =>
      'You do not have access to these notifications.';

  @override
  String get notificationsTemporarilyUnavailable =>
      'Notifications are temporarily unavailable.';

  @override
  String get notificationsLoadConnection =>
      'We could not load notifications. Check your connection and try again.';

  @override
  String get notificationsCouldNotVerify =>
      'Notification information could not be verified.';

  @override
  String get notificationsCouldNotLoadNow =>
      'Notifications could not be loaded right now.';

  @override
  String get notificationsLoadUnknown =>
      'Something went wrong while loading notifications.';

  @override
  String get loading => 'Loading...';

  @override
  String get loadMore => 'Load More';

  @override
  String get notificationsAllMarkedRead => 'All notifications marked as read.';

  @override
  String get notificationTargetUnavailable =>
      'This notification target is no longer available.';

  @override
  String get stayUpdated => 'STAY UPDATED';

  @override
  String get inbox => 'Inbox';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get viewDetails => 'View details';

  @override
  String get targetUnavailable => 'Target unavailable';

  @override
  String get notificationsEmptyTitle => 'You have no notifications.';

  @override
  String get notificationsEmptyAll =>
      'Check back later for updates from Jam3ete, Rentals, and Wallet.';

  @override
  String notificationsEmptyFilter(Object module) {
    return 'There are no $module notifications to show.';
  }

  @override
  String get accessRestricted => 'Access Restricted';

  @override
  String get connectionProblem => 'Connection Problem';

  @override
  String get notificationsUnavailable => 'Notifications Unavailable';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get now => 'Now';

  @override
  String minutesAgo(Object minutes) {
    return '${minutes}m ago';
  }

  @override
  String hoursAgo(Object hours) {
    return '${hours}h ago';
  }

  @override
  String get timeAm => 'AM';

  @override
  String get timePm => 'PM';

  @override
  String areaSquareMeters(Object value) {
    return '$value m²';
  }

  @override
  String dateWithTime(Object date, Object time) {
    return '$date • $time';
  }

  @override
  String get mockCardNotAllowed =>
      'You are not allowed to manage a mock payment card.';

  @override
  String get mockCardAlreadyExists => 'A mock card already exists.';

  @override
  String get mockCardAlreadyRemoved => 'Mock card was already removed.';

  @override
  String get mockCardLoadConnection =>
      'We could not load the mock card. Check your connection and try again.';

  @override
  String get mockCardTemporarilyUnavailable =>
      'Mock payment card information is temporarily unavailable.';

  @override
  String get mockCardCouldNotVerify =>
      'Mock payment card information could not be verified.';

  @override
  String get mockCardUpdateUnavailable =>
      'DARRA could not update the mock card right now.';

  @override
  String get mockCardUnknown =>
      'Something went wrong with the mock payment card.';

  @override
  String get walletDirectionAdded => 'Added';

  @override
  String get walletDirectionDeducted => 'Deducted';

  @override
  String get walletTypeRentalReceived => 'Rental Received';

  @override
  String get walletTypeRentalPaid => 'Rental Paid';

  @override
  String get walletTypeJam3etePayout => 'Jam3ete Payout';

  @override
  String get walletTypeJam3eteContribution => 'Jam3ete Contribution';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusFailed => 'Failed';

  @override
  String get walletNoPermission =>
      'You do not have permission to view this wallet.';

  @override
  String get walletTemporarilyUnavailable =>
      'Wallet information is temporarily unavailable.';

  @override
  String get errorUnableToConnect =>
      'Unable to connect. Check your connection and try again.';

  @override
  String get walletCouldNotVerify =>
      'Wallet information could not be verified.';

  @override
  String get walletCouldNotLoadNow =>
      'Wallet information could not be loaded right now.';

  @override
  String get walletLoadUnknown =>
      'Something went wrong while loading the wallet.';

  @override
  String get paymentStatusScheduled => 'Scheduled';

  @override
  String get paymentStatusDue => 'Due';

  @override
  String get paymentStatusProcessing => 'Processing';

  @override
  String get paymentStatusPaid => 'Paid';

  @override
  String get paymentStatusRetrying => 'Retrying';

  @override
  String get paymentStatusOverdue => 'Overdue';

  @override
  String get paymentNoAccess => 'You do not have access to this payment.';

  @override
  String get paymentNotFound => 'This payment could not be found.';

  @override
  String get paymentTemporarilyUnavailable =>
      'This payment is temporarily unavailable.';

  @override
  String get paymentCouldNotVerify =>
      'Payment information could not be verified.';

  @override
  String get paymentCouldNotLoadNow =>
      'Payment information could not be loaded right now.';

  @override
  String get paymentLoadUnknown =>
      'Something went wrong while loading this payment.';

  @override
  String get transactionNoAccess =>
      'You do not have access to this transaction.';

  @override
  String get transactionNotFound => 'This transaction could not be found.';

  @override
  String get transactionTemporarilyUnavailable =>
      'This transaction is temporarily unavailable.';

  @override
  String get transactionCouldNotVerify =>
      'Transaction information could not be verified.';

  @override
  String get transactionCouldNotLoadNow =>
      'Transaction information could not be loaded right now.';

  @override
  String get transactionLoadUnknown =>
      'Something went wrong while loading this transaction.';

  @override
  String get filterAllModules => 'All Modules';

  @override
  String get filterAllDirections => 'All Directions';

  @override
  String get filterAllStatuses => 'All Statuses';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get mockCardCreated => 'Mock card created.';

  @override
  String get removeMockCardTitle => 'Remove Mock Card?';

  @override
  String get removeMockCardMessage =>
      'This removes the demo payment method from your account. Past simulated payments and transactions will not be affected.';

  @override
  String get remove => 'Remove';

  @override
  String get mockCardRemoved => 'Mock card removed.';

  @override
  String get trainingPaymentMethod => 'Training Payment Method';

  @override
  String get mockCardUsageNote =>
      'This card is used only for simulated DARRA payment flows.';

  @override
  String get removing => 'Removing...';

  @override
  String get removeMockCard => 'Remove Mock Card';

  @override
  String mockCardSemanticLabel(Object last4) {
    return 'DARRA training mock payment card ending in $last4';
  }

  @override
  String get trainingDemoCard => 'TRAINING / DEMO CARD';

  @override
  String get cardStatus => 'Card Status';

  @override
  String get cardStatusActive => 'Active';

  @override
  String get cardType => 'Card Type';

  @override
  String get cardTypeDarraDemo => 'DARRA Demo';

  @override
  String get cardHolder => 'Card Holder';

  @override
  String get endingIn => 'Ending In';

  @override
  String get noMockCard => 'No Mock Card';

  @override
  String get noMockCardMessage =>
      'Create a demo payment card to use in simulated DARRA payment experiences.';

  @override
  String get creating => 'Creating...';

  @override
  String get createMockCard => 'Create Mock Card';

  @override
  String get noRealBankingRequired =>
      'No real banking or card information is required.';

  @override
  String get mockCardDisclaimer =>
      'This is a DARRA training card. It contains no real card number, CVV, bank account, or payment credentials.';

  @override
  String get mockCardUnavailable => 'Mock Card Unavailable';

  @override
  String get totalBalance => 'TOTAL BALANCE';

  @override
  String get manageMockCard => 'Manage Mock Card';

  @override
  String get simulatedWallet => 'Simulated Wallet';

  @override
  String get totalAdded => 'Total Added';

  @override
  String get totalDeducted => 'Total Deducted';

  @override
  String get thisMonth => 'This Month';

  @override
  String get jam3etePayouts => 'Jam3ete Payouts';

  @override
  String get jam3eteContributions => 'Jam3ete Contributions';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get seeAll => 'SEE ALL';

  @override
  String get noWalletActivity => 'No wallet activity yet';

  @override
  String get noWalletActivityMessage =>
      'Simulated Jam3ete and Rentals transactions will appear here.';

  @override
  String get walletTrainingNotice =>
      'Training mode: wallet balances, payments, and transactions are simulated. No real money is stored or transferred.';

  @override
  String get signInUpper => 'SIGN IN';

  @override
  String get tryAgainUpper => 'TRY AGAIN';

  @override
  String get backToHomeUpper => 'BACK TO HOME';

  @override
  String get walletUnavailable => 'Wallet Unavailable';

  @override
  String get temporarilyUnavailable => 'Temporarily Unavailable';

  @override
  String get walletCouldNotBeVerified => 'Wallet Could Not Be Verified';

  @override
  String get somethingWentWrong => 'Something Went Wrong';

  @override
  String get viewJam3eteDetailsUpper => 'VIEW JAM3ETE DETAILS';

  @override
  String get viewRentalContractUpper => 'VIEW RENTAL CONTRACT';

  @override
  String get viewTransactionDetailsUpper => 'VIEW TRANSACTION DETAILS';

  @override
  String get backToWalletUpper => 'BACK TO WALLET';

  @override
  String get paymentTrainingNotice =>
      'No real money was processed. This payment record is for training only.';

  @override
  String get paymentNumber => 'Payment Number';

  @override
  String get dueDate => 'Due Date';

  @override
  String get sourceModule => 'Source Module';

  @override
  String get paidAt => 'Paid At';

  @override
  String get relatedTransaction => 'Related Transaction';

  @override
  String get coveredPeriod => 'Covered Period';

  @override
  String get jam3eteCycle => 'Jam3ete Cycle';

  @override
  String cycleAndShare(Object cycle, Object share) {
    return 'Cycle $cycle • Share $share';
  }

  @override
  String get relatedTo => 'Related To';

  @override
  String get sourceDetailsUnavailable =>
      'Source details are no longer available.';

  @override
  String get paymentId => 'Payment ID';

  @override
  String get paymentIdCopied => 'Payment ID copied.';

  @override
  String get paymentStatusTimeline => 'Payment Status Timeline';

  @override
  String get paymentNotFoundTitle => 'Payment Not Found';

  @override
  String get paymentUnavailable => 'Payment Unavailable';

  @override
  String get unableToVerifyPayment => 'Unable to Verify Payment';

  @override
  String get unableToLoadPayment => 'Unable to Load Payment';

  @override
  String get paymentNotCompletedNotice =>
      'This simulated payment was not completed.';

  @override
  String get paymentOverdueNotice =>
      'This simulated payment is overdue. No penalty has been added.';

  @override
  String get viewPaymentDetailsUpper => 'VIEW PAYMENT DETAILS';

  @override
  String get transactionTrainingNotice =>
      'This is a simulated transaction and is not financial proof.';

  @override
  String get transactionType => 'Transaction Type';

  @override
  String get dateAndTime => 'Date & Time';

  @override
  String get relatedPayment => 'Related Payment';

  @override
  String get transactionId => 'Transaction ID';

  @override
  String get transactionIdCopied => 'Transaction ID copied.';

  @override
  String get transactionNotFoundTitle => 'Transaction Not Found';

  @override
  String get transactionUnavailable => 'Transaction Unavailable';

  @override
  String get unableToVerifyTransaction => 'Unable to Verify Transaction';

  @override
  String get unableToLoadTransaction => 'Unable to Load Transaction';

  @override
  String get filterTransactions => 'Filter Transactions';

  @override
  String clearAllWithCount(Object count) {
    return 'CLEAR ALL ($count)';
  }

  @override
  String get clearAllUpper => 'CLEAR ALL';

  @override
  String get allJam3ete => 'All Jam3ete';

  @override
  String get allContracts => 'All Contracts';

  @override
  String get allSources => 'All Sources';

  @override
  String get filterByJam3ete => 'Filter by Jam3ete';

  @override
  String get filterByRentalContract => 'Filter by Rental Contract';

  @override
  String get endOfTransactions =>
      'You have reached the end of your transactions.';

  @override
  String get loadMoreUpper => 'LOAD MORE';

  @override
  String get noTransactionsMatchFilters =>
      'No transactions match these filters';

  @override
  String get noTransactionsFound => 'No transactions found';

  @override
  String get adjustFiltersMessage =>
      'Adjust or clear your filters to view other simulated wallet activity.';

  @override
  String get transactionsEmptyMessage =>
      'Your simulated Jam3ete and Rentals activity will appear here.';

  @override
  String get clearFiltersUpper => 'CLEAR FILTERS';

  @override
  String get transactionsUnavailable => 'Transactions unavailable';

  @override
  String get transactionsTrainingNotice =>
      'Training mode: wallet transactions and amounts are simulated. No real money is stored or transferred.';

  @override
  String get filterModule => 'Module';

  @override
  String get filterDirection => 'Direction';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterByDateUpper => 'FILTER BY DATE';

  @override
  String get fromDateAfterToDate =>
      'The From date cannot be after the To date.';

  @override
  String get dateRange => 'Date Range';

  @override
  String fromDate(Object date) {
    return 'From $date';
  }

  @override
  String untilDate(Object date) {
    return 'Until $date';
  }

  @override
  String todayWithDate(Object date) {
    return 'Today, $date';
  }

  @override
  String yesterdayWithDate(Object date) {
    return 'Yesterday, $date';
  }

  @override
  String weekdayWithDate(Object weekday, Object date) {
    return '$weekday, $date';
  }

  @override
  String sharesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Shares',
      one: '1 Share',
    );
    return '$_temp0';
  }

  @override
  String memberSharesUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Member shares updated to $count shares.',
      one: 'Member shares updated to 1 share.',
    );
    return '$_temp0';
  }

  @override
  String get pendingApproval => 'Pending approval';

  @override
  String get viewRequest => 'View request';

  @override
  String get viewGroup => 'View group';

  @override
  String get reviewSchedule => 'Review schedule';

  @override
  String get manageGroup => 'Manage group';

  @override
  String get viewSchedule => 'View schedule';

  @override
  String get visibilityPublic => 'Public';

  @override
  String get visibilityPrivate => 'Private';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusOpenForJoining => 'Open for Joining';

  @override
  String get statusFull => 'Full';

  @override
  String get statusReadyToStart => 'Ready to Start';

  @override
  String get statusActive => 'Active';

  @override
  String get statusSuspended => 'Suspended';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get relationshipNotJoined => 'Not Joined';

  @override
  String get relationshipRequestPending => 'Request Pending';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleMember => 'Member';

  @override
  String get relationshipInvited => 'Invited';

  @override
  String get associationDetailsNotFound =>
      'Association details could not be found.';

  @override
  String get roleRequester => 'Requester';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusReady => 'Ready';

  @override
  String get tabCreated => 'Created';

  @override
  String get tabJoined => 'Joined';

  @override
  String get pendingActionInvitation => 'Invitation';

  @override
  String get pendingActionJoinRequest => 'Join Request';

  @override
  String get jam3eteNotFound => 'This Jam3ete could not be found.';

  @override
  String get invitationsOwnerOnly =>
      'Only the Jam3ete owner can access member invitations.';

  @override
  String get invitationsUnavailable =>
      'Member invitations are currently unavailable.';

  @override
  String get invitationDataIncomplete =>
      'The returned invitation information is incomplete or inconsistent.';

  @override
  String get invitationTemporarilyUnavailable =>
      'Invitation information is temporarily unavailable.';

  @override
  String get invitationsLoadUnknown =>
      'Something went wrong while loading invitations.';

  @override
  String get invalidUsernameTitle => 'Invalid Username';

  @override
  String get invalidUsernameMessage => 'Enter a valid username.';

  @override
  String get invalidShareCountTitle => 'Invalid Share Count';

  @override
  String get invalidInvitationShareCount =>
      'Enter a valid number of shares for this invitation.';

  @override
  String get userNotFoundTitle => 'User Not Found';

  @override
  String get userNotFoundMessage =>
      'No DARRA user was found with this username.';

  @override
  String get alreadyMemberTitle => 'Already a Member';

  @override
  String get userAlreadyMember =>
      'This user is already a member of this Jam3ete.';

  @override
  String get invitationAlreadyPendingTitle => 'Invitation Already Pending';

  @override
  String get invitationAlreadyPendingMessage =>
      'This user already has a pending invitation.';

  @override
  String get notEnoughSharesTitle => 'Not Enough Available Shares';

  @override
  String get invitationSharesExceed =>
      'The requested share count exceeds the currently available shares.';

  @override
  String get actionNotAllowedTitle => 'Action Not Allowed';

  @override
  String get noPermissionAction =>
      'You do not have permission to perform this action.';

  @override
  String get invitationNotFoundTitle => 'Invitation Not Found';

  @override
  String get invitationNoLongerExists => 'This invitation no longer exists.';

  @override
  String get invitationDataChangedTitle => 'Invitation Data Changed';

  @override
  String get invitationInfoChanged =>
      'The invitation information changed. Refresh and try again.';

  @override
  String get invitationsReadOnlyTitle => 'Invitations Are Read-only';

  @override
  String get invitationsNotAllowedStatus =>
      'New invitations are not allowed in the current Jam3ete status.';

  @override
  String get actionTemporarilyUnavailableTitle =>
      'Action Temporarily Unavailable';

  @override
  String get invitationActionUnavailable =>
      'The invitation action could not be completed right now.';

  @override
  String get unableToProcessInvitationTitle => 'Unable to Process Invitation';

  @override
  String get invitationUnexpectedError =>
      'An unexpected error occurred while processing this invitation.';

  @override
  String get sourcePrivateCode => 'PRIVATE CODE';

  @override
  String get joinRequestsShareTotalsInconsistent =>
      'The Jam3ete share totals are inconsistent.';

  @override
  String get joinRequestsDuplicateIds =>
      'Duplicate join-request identifiers were returned.';

  @override
  String get joinRequestsInvalidData =>
      'One or more join requests contain invalid data.';

  @override
  String get joinRequestsPermissionsInconsistent =>
      'Join-request permissions are inconsistent.';

  @override
  String get joinRequestsOwnerOnly =>
      'Only the Jam3ete owner can review join requests.';

  @override
  String get joinRequestsManagementUnavailable =>
      'Join-request management is currently unavailable.';

  @override
  String get joinRequestsTemporarilyUnavailable =>
      'Join requests are temporarily unavailable.';

  @override
  String get joinRequestsDataInconsistent =>
      'Join-request data is currently inconsistent.';

  @override
  String get joinRequestsLoadUnknown =>
      'Something went wrong while loading join requests.';

  @override
  String get joinRequestInvalid => 'The join request is not valid.';

  @override
  String get joinRequestNotAllowed =>
      'You are not allowed to process this join request.';

  @override
  String get joinRequestNoLongerExists => 'This join request no longer exists.';

  @override
  String get joinRequestNotEnoughShares =>
      'There are not enough available shares for this request.';

  @override
  String get joinRequestJam3eteChanged =>
      'The Jam3ete changed while this request was being processed. Refresh and try again.';

  @override
  String get joinRequestChangesNotAllowed =>
      'This Jam3ete no longer allows join-request changes.';

  @override
  String get requestCouldNotBeProcessed =>
      'The request could not be processed right now.';

  @override
  String get requestProcessingUnknown =>
      'Something went wrong while processing the request.';

  @override
  String get managementNotAuthorized =>
      'You are not authorized to access this Jam3ete management area.';

  @override
  String get managementActionsUnavailable =>
      'Management actions are currently unavailable.';

  @override
  String get managementDataUnavailable =>
      'Management data is temporarily unavailable.';

  @override
  String get managementLoadUnknown =>
      'Something went wrong while loading management data.';

  @override
  String get contributionNotStarted => 'Not Started';

  @override
  String get sortTurn => 'Turn';

  @override
  String get sortName => 'Name';

  @override
  String get sortShares => 'Shares';

  @override
  String get unassigned => 'Unassigned';

  @override
  String turnsAssignedOf(Object assigned, Object total) {
    return '$assigned of $total turns assigned';
  }

  @override
  String turnNumber(Object turn) {
    return 'Turn $turn';
  }

  @override
  String turnsList(Object turns) {
    return 'Turns $turns';
  }

  @override
  String get membersOwnerOnly =>
      'Only the Jam3ete owner can manage members and shares.';

  @override
  String get membersManagementUnavailable =>
      'Members and shares management is currently unavailable.';

  @override
  String get memberDataIncomplete =>
      'The returned member information is incomplete or inconsistent.';

  @override
  String get memberTemporarilyUnavailable =>
      'Member information is temporarily unavailable.';

  @override
  String get membersLoadUnknown =>
      'Something went wrong while loading members and shares.';

  @override
  String get invalidMemberShareCount =>
      'Enter a valid number of shares for this member.';

  @override
  String get ownerShareRequiredTitle => 'Owner Share Required';

  @override
  String get ownerShareRequiredMessage =>
      'The Jam3ete owner must keep at least one share.';

  @override
  String get memberSharesExceedCapacity =>
      'The requested share count exceeds the available capacity.';

  @override
  String get memberDataChangedTitle => 'Member Data Changed';

  @override
  String get memberInfoChanged =>
      'The member information changed. Refresh the screen and try again.';

  @override
  String get actionCouldNotComplete =>
      'The action could not be completed. Please try again.';

  @override
  String get unableToUpdateMemberTitle => 'Unable to Update Member';

  @override
  String get memberUpdateUnexpectedError =>
      'An unexpected error occurred while updating this member.';

  @override
  String get ownerReserved => 'Owner Reserved';

  @override
  String get assigned => 'Assigned';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get current => 'Current';

  @override
  String assignedOf(Object assigned, Object total) {
    return '$assigned of $total assigned';
  }

  @override
  String get scheduleInvalidTotalShares =>
      'The schedule has an invalid total share count.';

  @override
  String get scheduleTurnCountMismatch =>
      'The number of receiving turns does not match the total shares.';

  @override
  String get scheduleDuplicateTurn =>
      'The schedule contains a duplicated receiving turn.';

  @override
  String get scheduleInvalidTurnNumber =>
      'The schedule contains an invalid receiving turn number.';

  @override
  String get scheduleInvalidAssignments =>
      'One or more receiving-turn assignments are invalid.';

  @override
  String get scheduleUnknownMember =>
      'A receiving turn is assigned to an unknown member.';

  @override
  String get scheduleMemberBeyondShares =>
      'A member has more receiving turns than owned shares.';

  @override
  String get scheduleSharesExceedCapacity =>
      'Member shares exceed the Jam3ete share capacity.';

  @override
  String get scheduleOwnerMissing =>
      'The Jam3ete owner is missing from the schedule members.';

  @override
  String get scheduleMultipleOwners =>
      'The schedule contains more than one Jam3ete owner.';

  @override
  String get scheduleOwnerTurnMissing =>
      'The owner reserved receiving turn is missing.';

  @override
  String get scheduleMultipleOwnerTurns =>
      'The schedule contains more than one owner reserved turn.';

  @override
  String get scheduleOwnerTurnNonOwner =>
      'The owner reserved turn is assigned to a non-owner member.';

  @override
  String get creationPublicDescription =>
      'Appears in the Public Jam3ete directory. Joining still requires your approval.';

  @override
  String get creationPrivateDescription =>
      'Hidden from the public directory. Members access it using a private code or invitation.';

  @override
  String get validationEnterJam3eteName => 'Enter a Jam3ete name.';

  @override
  String validationJam3eteNameMin(Object min) {
    return 'The Jam3ete name must contain at least $min characters.';
  }

  @override
  String validationJam3eteNameMax(Object max) {
    return 'The Jam3ete name must not exceed $max characters.';
  }

  @override
  String get validationEnterMonthlyReceiving =>
      'Enter the monthly receiving amount.';

  @override
  String get validationMonthlyReceivingPositive =>
      'The monthly receiving amount must be greater than zero.';

  @override
  String get validationMonthlyReceivingTooLarge =>
      'The monthly receiving amount is too large.';

  @override
  String validationTotalSharesRange(Object min, Object max) {
    return 'Total shares must be between $min and $max.';
  }

  @override
  String get validationSelectStartDate => 'Select a start date.';

  @override
  String get validationStartDateFuture =>
      'The start date must be in the future.';

  @override
  String validationOwnerTurnRange(Object total) {
    return 'Select an owner receiving turn between 1 and $total.';
  }

  @override
  String get validationEnterDescription => 'Enter a short Jam3ete description.';

  @override
  String validationDescriptionMin(Object min) {
    return 'The description must contain at least $min characters.';
  }

  @override
  String validationDescriptionMax(Object max) {
    return 'The description must not exceed $max characters.';
  }

  @override
  String get validationEnterConditions => 'Enter the Jam3ete conditions.';

  @override
  String validationConditionsMin(Object min) {
    return 'The conditions must contain at least $min characters.';
  }

  @override
  String validationConditionsMax(Object max) {
    return 'The conditions must not exceed $max characters.';
  }

  @override
  String get draftNeedsAttentionTitle => 'Draft Needs Attention';

  @override
  String get draftNeedsAttentionMessage =>
      'Some creation information is missing or no longer valid. Return to the form and review the highlighted fields.';

  @override
  String get creationNotCompletedTitle => 'Creation Could Not Be Completed';

  @override
  String get creationConflictMessage =>
      'The creation information conflicts with the latest Jam3ete rules. Review the draft and try again.';

  @override
  String get creationConnectionMessage =>
      'The Jam3ete could not be created because the service could not be reached. Your draft is still saved.';

  @override
  String get unableToCreateJam3eteTitle => 'Unable to Create Jam3ete';

  @override
  String get creationServiceMessage =>
      'The creation service could not complete the request. Your draft is still saved. Please try again.';

  @override
  String get creationUnexpectedMessage =>
      'An unexpected error occurred. Your draft is still saved. Please try again.';

  @override
  String get codeVerified => 'Code Verified';

  @override
  String get invalidCode => 'Invalid Code';

  @override
  String get codeExpired => 'Code Expired';

  @override
  String get codeAlreadyUsed => 'Code Already Used';

  @override
  String get codeUnavailable => 'Code Unavailable';

  @override
  String get codeVerifiedMessage =>
      'Code verified. Review the Jam3ete details before continuing.';

  @override
  String get codeInvalidMessage =>
      'This code is invalid. Check the code and try again.';

  @override
  String get codeExpiredMessage =>
      'This code has expired. Ask the Jam3ete owner for a new code.';

  @override
  String get codeAlreadyUsedMessage =>
      'This code has already been used and cannot be used again.';

  @override
  String get codeUnavailableMessage =>
      'This Jam3ete code cannot currently be used.';

  @override
  String get filterStartingSoon => 'Starting Soon';

  @override
  String get filterFewSharesLeft => 'Few Shares Left';

  @override
  String get tabHistory => 'History';

  @override
  String get signInToViewInvitations =>
      'Please sign in to view your Jam3ete invitations.';

  @override
  String get receivedInvitationsUnavailable =>
      'Your Jam3ete invitations are temporarily unavailable.';

  @override
  String get receivedInvitationsLoadUnknown =>
      'Something went wrong while loading your invitations.';

  @override
  String get invitationAlreadyProcessedTitle => 'Invitation Already Processed';

  @override
  String get invitationAlreadyProcessedMessage =>
      'This invitation has already been accepted, declined, cancelled, or expired.';

  @override
  String get invitationExpiredTitle => 'Invitation Expired';

  @override
  String get invitationNoLongerActive => 'This invitation is no longer active.';

  @override
  String get youAreAlreadyMember => 'You are already a member of this Jam3ete.';

  @override
  String get sharesNoLongerAvailableTitle => 'Shares No Longer Available';

  @override
  String get notEnoughSharesToAccept =>
      'There are not enough available shares to accept this invitation.';

  @override
  String get notAllowedRespondInvitation =>
      'You are not allowed to respond to this invitation.';

  @override
  String get invitationUnavailableTitle => 'Invitation Unavailable';

  @override
  String get invitationAcceptanceNotAllowed =>
      'This Jam3ete no longer allows invitation acceptance.';

  @override
  String get invitationChangedTitle => 'Invitation Changed';

  @override
  String get joinRequestCouldNotProcessNow =>
      'The join request could not be processed right now.';

  @override
  String get joinRequestIsInvalid => 'The join request is invalid.';

  @override
  String get pendingJoinRequestInvalid =>
      'The pending join request is invalid.';

  @override
  String get withdrawalNotAllowedAfterStart =>
      'Withdrawal is not allowed after the association starts.';

  @override
  String get sharesNoLongerAvailableToWithdraw =>
      'One or more selected shares are no longer available to withdraw.';

  @override
  String get associationCannotBeCancelled =>
      'This association can no longer be cancelled.';

  @override
  String get associationChanged =>
      'The association changed. Refresh and try again.';

  @override
  String get actionCouldNotCompleteConnection =>
      'We could not complete this action. Check your connection and try again.';

  @override
  String get memberRemovedSharesAvailable =>
      'Member removed and their shares are available again.';

  @override
  String get scheduleInconsistentData =>
      'The receiving schedule contains inconsistent data.';

  @override
  String get scheduleNotAllowedManage =>
      'You are not allowed to manage the receiving schedule.';

  @override
  String get scheduleCouldNotLoad =>
      'The receiving schedule could not be loaded.';

  @override
  String get scheduleNotReadyToSave =>
      'The receiving schedule is not ready to be saved.';

  @override
  String get scheduleReadOnlyStatus =>
      'The receiving schedule is read-only for the current Jam3ete status.';

  @override
  String get scheduleChangedReload =>
      'The receiving schedule changed. Reload it before saving again.';

  @override
  String get savedScheduleInconsistent =>
      'The saved receiving schedule contains inconsistent data.';

  @override
  String get scheduleCouldNotSave =>
      'The receiving schedule could not be saved.';

  @override
  String get jam3eteCouldNotBeFound => 'The Jam3ete could not be found.';

  @override
  String get scheduleTemporarilyUnavailable =>
      'The receiving schedule is temporarily unavailable.';

  @override
  String get scheduleInvalid => 'The receiving schedule is invalid.';

  @override
  String get scheduleNotAllowedSave =>
      'You are not allowed to save the receiving schedule.';

  @override
  String get scheduleCouldNotSaveNow =>
      'The receiving schedule could not be saved right now.';

  @override
  String get scheduleManagementDisabled =>
      'Receiving schedule management is currently disabled.';

  @override
  String get scheduleNoLongerExists =>
      'The Jam3ete or receiving schedule no longer exists.';

  @override
  String get joinCodeNotAvailable => 'The join code is not available.';

  @override
  String get joinCodeCopyFailed =>
      'The join code could not be copied. Please try again.';

  @override
  String get invitationInfoNotAvailable =>
      'The invitation information is not available.';

  @override
  String get invitationShareFailed =>
      'The invitation could not be shared. Please try again.';

  @override
  String invitationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations',
      one: '1 invitation',
    );
    return '$_temp0';
  }

  @override
  String requestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests',
      one: '1 request',
    );
    return '$_temp0';
  }

  @override
  String sharesCountLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$_temp0';
  }

  @override
  String joinRequestApprovedTurnsNeeded(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$name approved successfully. $count receiving turns still need assignment.',
      one:
          '$name approved successfully. 1 receiving turn still needs assignment.',
    );
    return '$_temp0';
  }

  @override
  String get acceptInvitationQuestion => 'Accept Invitation?';

  @override
  String acceptInvitationJoinMessage(Object association, Object shares) {
    return 'You will join $association with $shares. Receiving turns will be assigned later by the Jam3ete owner.';
  }

  @override
  String get acceptInvitation => 'Accept Invitation';

  @override
  String invitationAcceptedMember(Object association) {
    return 'Invitation accepted. You are now a member of $association.';
  }

  @override
  String get declineInvitationQuestion => 'Decline Invitation?';

  @override
  String declineInvitationJoinMessage(Object association) {
    return 'You will not join $association. This invitation will move to your history.';
  }

  @override
  String get declineInvitation => 'Decline Invitation';

  @override
  String get invitationDeclined => 'Invitation declined.';

  @override
  String get invitationActionNotCompleted =>
      'The invitation action could not be completed.';

  @override
  String get keepInvitation => 'Keep Invitation';

  @override
  String get yourInvitations => 'Your Invitations';

  @override
  String get yourInvitationsIntro =>
      'Review invitations sent to you and decide whether you want to join each Jam3ete.';

  @override
  String get selectJam3eteStartDate => 'Select Jam3ete start date';

  @override
  String get discardCreationDraftTitle => 'Discard creation draft?';

  @override
  String get discardCreationDraftMessage =>
      'Your entered Jam3ete information will be lost.';

  @override
  String get discardDraft => 'Discard Draft';

  @override
  String get reviewHighlightedFields =>
      'Review the highlighted fields before continuing.';

  @override
  String get basicInformation => 'Basic Information';

  @override
  String get basicInformationDescription =>
      'Choose a clear name and decide how members can discover this Jam3ete.';

  @override
  String get jam3eteNameLabel => 'Jam3ete Name';

  @override
  String get jam3eteNameHint => 'Example: Future Builders';

  @override
  String get financialConfiguration => 'Financial Configuration';

  @override
  String get financialConfigurationDescription =>
      'Set the amount received each month and the total number of shares.';

  @override
  String get monthlyReceivingAmount => 'Monthly Receiving Amount';

  @override
  String get enterAmount => 'Enter amount';

  @override
  String get scheduleConfiguration => 'Schedule Configuration';

  @override
  String get scheduleConfigurationDescription =>
      'Choose the planned start date and the owner receiving turn.';

  @override
  String get startDate => 'Start Date';

  @override
  String get clearStartDate => 'Clear start date';

  @override
  String get selectFutureDate => 'Select a future date';

  @override
  String get ownerReceivingTurn => 'Owner Receiving Turn';

  @override
  String get selectAvailableOwnerTurn =>
      'Select an available owner receiving turn.';

  @override
  String get ownerTurnNote =>
      'This turn belongs to the owner. Other members do not select their receiving turns.';

  @override
  String get descriptionAndConditions => 'Description and Conditions';

  @override
  String get descriptionAndConditionsIntro =>
      'Explain the purpose separately from the membership rules.';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get descriptionHint => 'Describe the purpose of this Jam3ete.';

  @override
  String get conditionsLabel => 'Conditions';

  @override
  String get conditionsHint => 'Enter the membership and commitment rules.';

  @override
  String get createTrainingNotice =>
      'Training mode: all financial activity and future deductions are simulated.';

  @override
  String get reviewJam3ete => 'Review Jam3ete';

  @override
  String get nothingCreatedUntilConfirm =>
      'Nothing will be created until you confirm the information on the review screen.';

  @override
  String get newJam3eteUpper => 'NEW JAM3ETE';

  @override
  String get buildYourJam3ete => 'Build your Jam3ete';

  @override
  String get buildYourJam3eteIntro =>
      'Configure the group now and review everything before creation.';

  @override
  String get invitationAccessRequired => 'Invitation Access Required';

  @override
  String invitationSentTo(Object name) {
    return 'Invitation sent to $name.';
  }

  @override
  String get cancelInvitationQuestion => 'Cancel Invitation?';

  @override
  String cancelInvitationMessage(Object name) {
    return 'Cancel the pending invitation sent to $name?';
  }

  @override
  String get cancelInvitation => 'Cancel Invitation';

  @override
  String invitationCancelledFor(Object name) {
    return '$name invitation cancelled.';
  }

  @override
  String get privateJoinCodeCopied => 'Private join code copied.';

  @override
  String joinPrivateCodeMessage(Object name, Object code) {
    return 'Join $name on DARRA using private code $code.';
  }

  @override
  String get shareInvitation => 'Share Invitation';

  @override
  String get shareInvitationIntro =>
      'Copy this invitation message and share it using any app.';

  @override
  String get invitationMessageCopied => 'Invitation message copied.';

  @override
  String get copyInvitationMessage => 'Copy Invitation Message';

  @override
  String get refresh => 'Refresh';

  @override
  String get jam3eteNotFoundTitle => 'Jam3ete Not Found';

  @override
  String get invitationsUnavailableTitle => 'Invitations Unavailable';

  @override
  String get invitationDataNeedsRefresh => 'Invitation Data Needs Refresh';

  @override
  String get couldNotLoadInvitations => 'Could Not Load Invitations';

  @override
  String get invitationsPrivateOnly =>
      'Member invitations are available only for private Jam3ete groups.';

  @override
  String get allSharesFilledInvitationsDisabled =>
      'All shares are currently filled. New invitations are disabled until capacity becomes available.';

  @override
  String get invitationsNotAllowedLifecycle =>
      'New invitations and invitation cancellations are not allowed in the current Jam3ete status.';

  @override
  String get sentInvitations => 'Sent Invitations';

  @override
  String get inviteTrainingNotice =>
      'Training mode: invitations, memberships, shares, and private access codes are simulated.';

  @override
  String get goToManagement => 'Go to Management';

  @override
  String get backToJam3eteHome => 'Back to Jam3ete Home';

  @override
  String get jam3eteCodeCopied => 'Jam3ete code copied.';

  @override
  String get joinCodeCouldNotBeCopied => 'The join code could not be copied.';

  @override
  String inviteTo(Object name) {
    return 'Invite to $name';
  }

  @override
  String joinOnDarraSubject(Object name) {
    return 'Join $name on DARRA';
  }

  @override
  String get invitationCouldNotBeShared =>
      'The invitation could not be shared.';

  @override
  String shareMessagePrivate(Object name, Object code) {
    return 'Join \"$name\" on DARRA using code $code.\n\nOpen DARRA → Jam3ete → Join by Code.\n\nYour request will be sent to the owner for approval.';
  }

  @override
  String shareMessagePublic(Object name, Object name2) {
    return 'Join \"$name\" on DARRA.\n\nOpen DARRA → Jam3ete → Public Jam3ete, then search for \"$name2\".\n\nYour request will be sent to the owner for approval.';
  }

  @override
  String get createdSummary => 'Created Summary';

  @override
  String get status => 'Status';

  @override
  String get monthlyContribution => 'Monthly Contribution';

  @override
  String get availableShares => 'Available Shares';

  @override
  String get ownerApprovalStillRequired => 'Owner approval is still required';

  @override
  String get jam3eteNowDiscoverable => 'Your Jam3ete is now discoverable';

  @override
  String get shareCodeTrustedNote =>
      'Share the join code only with people you trust. Every join request must still be approved by you.';

  @override
  String get publicDirectoryNote =>
      'Members can find your Jam3ete in the public directory. Every join request must still be approved by you.';

  @override
  String get paymentsTrainingNotice =>
      'Training mode: all payments and wallet activity are simulated.';

  @override
  String get creationResultNotAvailable => 'Creation Result Not Available';

  @override
  String get creationResultNotAvailableMessage =>
      'The creation result is no longer available on this device. Open Jam3ete Home to view your Jam3ete groups.';

  @override
  String get goToJam3eteHome => 'Go to Jam3ete Home';

  @override
  String get joinRequestSentToOwner =>
      'Your join request was sent to the Jam3ete owner.';

  @override
  String get joinRequestNoLongerAvailable =>
      'This join request is no longer available.';

  @override
  String get cancelJoinRequestQuestion => 'Cancel Join Request?';

  @override
  String get cancelJoinRequestMessage =>
      'Your pending request will be cancelled. You may submit a new request later if shares remain available.';

  @override
  String get cancelRequest => 'Cancel Request';

  @override
  String get joinRequestCancelled => 'Your join request was cancelled.';

  @override
  String get invitationNoLongerAvailable =>
      'This invitation is no longer available.';

  @override
  String get acceptInvitationDetailsMessage =>
      'You will become a member of this Jam3ete. Your receiving turn will be assigned later by the Jam3ete owner.';

  @override
  String get declineInvitationDetailsMessage =>
      'You will not become a member of this Jam3ete group. The invitation will move to your history.';

  @override
  String get keep => 'Keep';

  @override
  String get capacityAndParticipation => 'Capacity & Participation';

  @override
  String get totalSharesLower => 'Total shares';

  @override
  String get filledSharesLower => 'Filled shares';

  @override
  String get approvedMembersLower => 'Approved members';

  @override
  String get availableSharesLower => 'Available shares';

  @override
  String get conditionsAndDescription => 'Conditions & Description';

  @override
  String get detailsTrainingNotice =>
      'Training mode: all shares, contributions, balances, and transfers are simulated.';

  @override
  String get jam3eteGroupNotFound => 'This Jam3ete group could not be found.';

  @override
  String get couldNotLoadInfo => 'We could not load this information.';

  @override
  String get mayNoLongerBeAvailable => 'It may no longer be available.';

  @override
  String get checkConnectionTryAgain => 'Check your connection and try again.';

  @override
  String get myJam3eteGroups => 'My Jam3ete Groups';

  @override
  String get needsAttention => 'Needs Attention';

  @override
  String get socialSavingsUpper => 'SOCIAL SAVINGS';

  @override
  String get communityPools => 'Community Pools';

  @override
  String get jam3eteHomeIntro =>
      'Manage your Jam3ete groups, contributions, members, and receiving cycles with clear simulated tracking.';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get browsePublic => 'Browse Public';

  @override
  String get noCreatedJam3ete => 'You have not created any Jam3ete groups yet.';

  @override
  String get noJoinedJam3ete => 'You have not joined any Jam3ete groups yet.';

  @override
  String get noPendingJam3eteRequests =>
      'You have no pending Jam3ete requests.';

  @override
  String get couldNotLoadJam3eteInfo =>
      'We could not load your Jam3ete information.';

  @override
  String get jam3eteTrainingNotice =>
      'Training mode — all Jam3ete activity is simulated.';

  @override
  String get managementAccessRequired => 'Management Access Required';

  @override
  String get managementOwnerOnly =>
      'Only the Jam3ete owner can access this management area.';

  @override
  String get managementUnavailable => 'Management Unavailable';

  @override
  String get couldNotLoadManagement => 'Could Not Load Management';

  @override
  String get managementHub => 'Management Hub';

  @override
  String get ownerViewUpper => 'OWNER VIEW';

  @override
  String get memberViewUpper => 'MEMBER VIEW';

  @override
  String awaitingReview(Object count) {
    return '$count awaiting review';
  }

  @override
  String get noPendingRequests => 'No pending requests';

  @override
  String get sharePrivateJoinCode => 'Share private join code';

  @override
  String get invitationsUnavailableLower => 'Invitations unavailable';

  @override
  String get sharePublicJam3ete => 'Share public Jam3ete';

  @override
  String get membersAndShares => 'Members & Shares';

  @override
  String activeMembersCount(Object count) {
    return '$count active members';
  }

  @override
  String get receivingSchedule => 'Receiving Schedule';

  @override
  String get viewReceivingTurns => 'View receiving turns';

  @override
  String get joinRequests => 'Join Requests';

  @override
  String get inviteMembers => 'Invite Members';

  @override
  String get managementTrainingNotice =>
      'Training mode: all members, shares, schedules, payments, and wallet activity are simulated.';

  @override
  String get unableToValidateCode =>
      'Unable to validate the code right now. Please try again.';

  @override
  String get enterValidJam3eteCode => 'Enter a valid 6-character Jam3ete code.';

  @override
  String get noAvailableSharesJam3ete =>
      'This Jam3ete does not currently have any available shares.';

  @override
  String get unableToSubmitJoinRequestNow =>
      'Unable to submit your join request right now. Please try again.';

  @override
  String get alreadyPendingRequest =>
      'You already have a pending request for this Jam3ete.';

  @override
  String get requestedSharesNoLongerAvailable =>
      'The requested shares are no longer available.';

  @override
  String get notAcceptingJoinRequests =>
      'This Jam3ete is not accepting join requests right now.';

  @override
  String get notPermittedRequestMembership =>
      'You are not permitted to request membership in this Jam3ete.';

  @override
  String get jam3eteNoLongerAvailable => 'This Jam3ete is no longer available.';

  @override
  String get joinCodeNoLongerValid =>
      'This join code is no longer valid. Please validate the code again.';

  @override
  String get unableToSubmitJoinRequestConnection =>
      'Unable to submit your join request. Check your connection and try again.';

  @override
  String get privateJam3eteCode => 'Private Jam3ete Code';

  @override
  String get enterSixCharCode =>
      'Enter the 6-character code shared with you by the Jam3ete owner.';

  @override
  String get clearCode => 'Clear code';

  @override
  String get validatingCode => 'Validating Code...';

  @override
  String get validateCode => 'Validate Code';

  @override
  String get validationUnavailable => 'Validation Unavailable';

  @override
  String get editCode => 'Edit Code';

  @override
  String get jam3etePreview => 'Jam3ete Preview';

  @override
  String get codeVerifiedLower => 'Code verified';

  @override
  String get chooseSharesToRequest =>
      'Choose the number of shares you want to request. The Jam3ete owner must approve the request before membership is created.';

  @override
  String get submittingRequest => 'Submitting Request...';

  @override
  String get selectSharesAndRequest => 'Select Shares & Request to Join';

  @override
  String get requestNotSubmitted => 'Request Not Submitted';

  @override
  String get joinPrivateJam3ete => 'Join a Private Jam3ete';

  @override
  String get joinPrivateJam3eteIntro =>
      'Validate your code, review the safe group summary, select your shares, and send a request to the owner.';

  @override
  String get codeFormatNote =>
      'Codes contain 6 uppercase letters or numbers and are single-use.';

  @override
  String get joinRequestsAccessRequired => 'Join Requests Access Required';

  @override
  String get approveJoinRequestQuestion => 'Approve Join Request?';

  @override
  String approveJoinRequestMessage(Object name, Object name2, Object shares) {
    return 'Approve $name? This will add $name2 as a member with $shares.';
  }

  @override
  String get approve => 'Approve';

  @override
  String get rejectJoinRequestQuestion => 'Reject Join Request?';

  @override
  String rejectJoinRequestMessage(Object name) {
    return 'Reject $name\'s join request?';
  }

  @override
  String get reject => 'Reject';

  @override
  String applicantRejected(Object name) {
    return '$name was rejected.';
  }

  @override
  String get assignTurn => 'Assign Turn';

  @override
  String get joinRequestsUnavailableTitle => 'Join Requests Unavailable';

  @override
  String get couldNotLoadRequests => 'Could Not Load Requests';

  @override
  String get requestDataNeedsRefresh => 'Request Data Needs Refresh';

  @override
  String get currentQueue => 'Current Queue';

  @override
  String get joinRequestsTrainingNotice =>
      'Training mode: join requests, memberships, shares, and receiving turns are simulated.';

  @override
  String get membersManagementAccessRequired =>
      'Members Management Access Required';

  @override
  String get membersManagementUnavailableTitle =>
      'Members Management Unavailable';

  @override
  String get memberDataUnavailableTitle => 'Member Data Unavailable';

  @override
  String get couldNotLoadMembers => 'Could Not Load Members';

  @override
  String get memberInformationUpdated => 'Member information updated.';

  @override
  String get backToManagement => 'Back to management';

  @override
  String get ownerManagement => 'Owner management';

  @override
  String get inviteMembersLower => 'Invite members';

  @override
  String get invitationsCurrentlyUnavailable =>
      'Invitations are currently unavailable';

  @override
  String get searchPublicJam3ete => 'Search public Jam3ete groups';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get couldNotLoadPublicJam3ete =>
      'We could not load public Jam3ete groups.';

  @override
  String get noPublicJam3eteMatch =>
      'No public Jam3ete groups match your search or filters.';

  @override
  String get noPublicJam3eteAvailable =>
      'No public Jam3ete groups are available right now.';

  @override
  String get clearFiltersTryAgain => 'Clear the filters and try again.';

  @override
  String get createNewTrainingJam3ete =>
      'You can create a new training Jam3ete group instead.';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get scheduleManagementAccessRequired =>
      'Schedule Management Access Required';

  @override
  String get scheduleManagementUnavailable => 'Schedule Management Unavailable';

  @override
  String get couldNotLoadSchedule => 'Could Not Load Schedule';

  @override
  String get scheduleDataUnavailable => 'Schedule Data Unavailable';

  @override
  String get scheduleSavedSuccessfully =>
      'Receiving schedule saved successfully.';

  @override
  String get memberCannotBeAssignedTurn =>
      'This member cannot be assigned to the selected turn.';

  @override
  String get turnCannotBeCleared => 'This receiving turn cannot be cleared.';

  @override
  String get discardScheduleChangesQuestion => 'Discard schedule changes?';

  @override
  String get discardScheduleChangesMessage =>
      'You have unsaved receiving-turn assignments. Leaving now will discard those changes.';

  @override
  String get assignTurnForEveryShare =>
      'Assign one receiving turn for every share';

  @override
  String get scheduleInformation => 'Schedule information';

  @override
  String get scheduleInformationMessage =>
      'Each share requires exactly one receiving turn. The owner turn selected during Jam3ete creation is reserved and cannot be changed.';

  @override
  String get gotIt => 'Got It';

  @override
  String get edit => 'Edit';

  @override
  String get creatingJam3ete => 'Creating Jam3ete...';

  @override
  String get confirmAndCreate => 'Confirm & Create';

  @override
  String get creationDraftNotFound => 'Creation Draft Not Found';

  @override
  String get draftNeedsAttentionRequiredFields =>
      'Some creation information is missing or no longer valid. Return to the form and review the required fields.';

  @override
  String get returnToCreateMessage =>
      'Return to Create Jam3ete and complete the creation form before opening the review screen.';

  @override
  String get editDraft => 'Edit Draft';

  @override
  String get startCreation => 'Start Creation';

  @override
  String turnsRemainingLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Turns remaining',
      one: 'Turn remaining',
    );
    return '$_temp0';
  }

  @override
  String memberNeedsMoreTurns(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name needs $count more receiving turns.',
      one: '$name needs 1 more receiving turn.',
    );
    return '$_temp0';
  }

  @override
  String receivingTurnsStillNeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receiving turns still needed',
      one: '1 receiving turn still needed',
    );
    return '$_temp0';
  }

  @override
  String sharesAvailablePlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares available',
      one: '1 share available',
    );
    return '$_temp0';
  }

  @override
  String availabilityText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares available',
      one: 'Only 1 share available',
      zero: 'No shares available',
    );
    return '$_temp0';
  }

  @override
  String shareWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Shares',
      one: 'Share',
    );
    return '$_temp0';
  }

  @override
  String get assignedUpper => 'ASSIGNED';

  @override
  String get remainingUpper => 'REMAINING';

  @override
  String get availableSharesTitle => 'Available Shares';

  @override
  String filledFraction(Object filled, Object total) {
    return '$filled/$total filled';
  }

  @override
  String get inviteByUsername => 'Invite by Username';

  @override
  String get inviteByUsernameIntro =>
      'Enter the DARRA username and choose how many shares to offer.';

  @override
  String get usernameExampleHint => 'e.g. maya.khalil';

  @override
  String get sending => 'Sending...';

  @override
  String get sendInvitation => 'Send Invitation';

  @override
  String get privateAccess => 'Private Access';

  @override
  String get privateAccessNote =>
      'Members can also use this private join code to request access.';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get share => 'Share';

  @override
  String sentOn(Object date) {
    return 'Sent $date';
  }

  @override
  String get cancelling => 'Cancelling...';

  @override
  String get noInvitationsYet => 'No Invitations Yet';

  @override
  String get invitationsWillAppearHere =>
      'Invitations you send will appear here.';

  @override
  String get pendingRequests => 'Pending Requests';

  @override
  String get pendingRequestsIntro =>
      'Review people requesting to join your Jam3ete.';

  @override
  String requestedOn(Object date) {
    return 'Requested $date';
  }

  @override
  String get processing => 'Processing...';

  @override
  String get readOnly => 'Read-only';

  @override
  String get joinRequestsReadOnlyNote =>
      'Join requests can be viewed, but they cannot be changed in the current Jam3ete status.';

  @override
  String get noPendingRequestsTitle => 'No Pending Requests';

  @override
  String get queueClear =>
      'Your queue is clear. New join requests will appear here.';

  @override
  String get withdrawSharesLower => 'Withdraw shares';

  @override
  String get withdrawSharesQuestion =>
      'Withdraw the selected share(s) before the association starts?';

  @override
  String shareNumberHash(Object number) {
    return 'Share #$number';
  }

  @override
  String get noReceivingTurnAssigned => 'No receiving turn assigned';

  @override
  String receivingTurnHash(Object number) {
    return 'Receiving turn #$number';
  }

  @override
  String get keepShares => 'Keep Shares';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get sharesWithdrawnOwnerNotified =>
      'Selected share(s) withdrawn. The owner has been notified.';

  @override
  String get cancelJam3eteQuestion => 'Cancel Jam3ete?';

  @override
  String get cancelAssociationMessage =>
      'Cancel this association? This is allowed only before it starts.';

  @override
  String get keepAssociation => 'Keep Association';

  @override
  String get cancelAssociation => 'Cancel Association';

  @override
  String get associationCancelled => 'Association cancelled.';

  @override
  String get startReadiness => 'Start Readiness';

  @override
  String get allSharesAssigned => 'All shares assigned';

  @override
  String get membersApproved => 'Members approved';

  @override
  String get invitationsResolved => 'Invitations resolved';

  @override
  String get receivingTurnsAssigned => 'Receiving turns assigned';

  @override
  String get mockPaymentCardsReady => 'Mock payment cards ready';

  @override
  String get cannotStartUntilReady =>
      'This association cannot start until all readiness items are complete.';

  @override
  String get withdrawShares => 'Withdraw Shares';

  @override
  String jam3eteIdLabel(Object id) {
    return 'JAM3ETE ID: $id';
  }

  @override
  String get filledSharesUpper => 'FILLED SHARES';

  @override
  String get activeMembersUpper => 'ACTIVE MEMBERS';

  @override
  String sharesAvailableCount(Object count) {
    return '$count shares available';
  }

  @override
  String get viewJam3eteDetails => 'View Jam3ete Details';

  @override
  String get plannedStartUpper => 'PLANNED START';

  @override
  String get receivingDayUpper => 'RECEIVING DAY';

  @override
  String dayMonthly(Object day) {
    return 'Day $day monthly';
  }

  @override
  String get totalMembersUpper => 'TOTAL MEMBERS';

  @override
  String get sharesFilledUpper => 'SHARES FILLED';

  @override
  String get sortMembers => 'Sort members';

  @override
  String sortLabel(Object sort) {
    return 'Sort: $sort';
  }

  @override
  String get receivingTurn => 'Receiving Turn';

  @override
  String get memberName => 'Member Name';

  @override
  String get shareCount => 'Share Count';

  @override
  String get memberActions => 'Member actions';

  @override
  String get activeJam3ete => 'Active Jam3ete';

  @override
  String get memberSharesLockedNote =>
      'Member shares and receiving turns are locked after the Jam3ete starts.';

  @override
  String get jam3eteSuspended => 'Jam3ete Suspended';

  @override
  String get memberManagementSuspendedNote =>
      'Member management is unavailable while this Jam3ete is suspended.';

  @override
  String get jam3eteCancelled => 'Jam3ete Cancelled';

  @override
  String get memberDirectoryReferenceOnly =>
      'This member directory is available for reference only.';

  @override
  String get jam3eteCompleted => 'Jam3ete Completed';

  @override
  String get completedRecordsCannotChange =>
      'The completed member and share records cannot be changed.';

  @override
  String get close => 'Close';

  @override
  String get allocatedShares => 'Allocated Shares';

  @override
  String get currentContribution => 'Current Contribution';

  @override
  String get memberStillNeedsTurns =>
      'This member still needs receiving turns for all allocated shares.';

  @override
  String get noReceivingTurnAssignedYet =>
      'No receiving turn has been assigned to this member yet.';

  @override
  String get noManagementActionsMember =>
      'No management actions are currently available for this member.';

  @override
  String get adjustShares => 'Adjust Shares';

  @override
  String get adjustSharesSubtitle => 'Change this member’s allocated shares.';

  @override
  String get assignReceivingTurns => 'Assign Receiving Turns';

  @override
  String get editReceivingTurns => 'Edit Receiving Turns';

  @override
  String get openScheduleForMember =>
      'Open the receiving schedule for this member.';

  @override
  String get removeMember => 'Remove Member';

  @override
  String get removeMemberSubtitle =>
      'Release this member’s shares and receiving turns.';

  @override
  String get enterAtLeastOneShare => 'Enter at least 1 share.';

  @override
  String maximumSharesAvailable(Object max) {
    return 'A maximum of $max shares is available.';
  }

  @override
  String updateSharesAllocatedTo(Object name) {
    return 'Update the number of shares allocated to $name.';
  }

  @override
  String get numberOfShares => 'Number of shares';

  @override
  String availableRange(Object max) {
    return 'Available range: 1–$max';
  }

  @override
  String get reducingSharesNote =>
      'Reducing shares may remove receiving turns that are no longer needed.';

  @override
  String get removeMemberQuestion => 'Remove Member?';

  @override
  String removeMemberMessage(Object name, Object shares) {
    return '$name and their $shares will be removed. Available capacity and receiving turns will be updated.';
  }

  @override
  String get membersTrainingNotice =>
      'Training mode: members, shares, receiving turns, contributions, and payments are simulated.';

  @override
  String get scheduleComplete => 'Schedule complete';

  @override
  String get receivingTurnsLower => 'Receiving turns';

  @override
  String memberHasAllTurns(Object name) {
    return '$name already has all required receiving turns assigned.';
  }

  @override
  String get focusedMember => 'Focused member';

  @override
  String get receivingTurnsTitle => 'Receiving Turns';

  @override
  String get oneTurnPerShare =>
      'One receiving turn is required for every share.';

  @override
  String get assignMember => 'Assign Member';

  @override
  String get change => 'Change';

  @override
  String get clear => 'Clear';

  @override
  String get changeAssignment => 'Change Assignment';

  @override
  String turnWithDate(Object turn, Object date) {
    return 'Turn $turn • $date';
  }

  @override
  String get noMembersNeedTurn => 'No Members Need a Turn';

  @override
  String get everyMemberHasTurns =>
      'Every approved member currently has the required number of receiving turns for their shares.';

  @override
  String get onlyMembersNeedingTurns =>
      'Only members who still need receiving turns for their shares are available.';

  @override
  String get scheduleTrainingNotice =>
      'Training mode: receiving schedules and related activity are simulated. No real payment or money transfer occurs.';

  @override
  String get unsavedScheduleChanges => 'You have unsaved schedule changes.';

  @override
  String get scheduleUpToDate => 'Schedule is up to date.';

  @override
  String get saving => 'Saving...';

  @override
  String get saveSchedule => 'Save Schedule';

  @override
  String get assignedMember => 'Assigned member';

  @override
  String get reservedOwnerTurn => 'Reserved owner receiving turn';

  @override
  String get assignedReceivingTurn => 'Assigned receiving turn';

  @override
  String get noMemberAssigned => 'No member assigned';

  @override
  String get assignEligibleMember => 'Assign an eligible member when ready.';

  @override
  String get turnReservedDuringCreation =>
      'This turn was reserved during Jam3ete creation and cannot be changed.';

  @override
  String startsOn(Object date) {
    return 'Starts $date';
  }

  @override
  String receivingDayNumber(Object day) {
    return 'Receiving day $day';
  }

  @override
  String get scheduleLocked => 'Schedule Locked';

  @override
  String get scheduleLockedActive =>
      'This Jam3ete has started. Receiving-turn assignments are now read-only.';

  @override
  String get scheduleLockedSuspended =>
      'This Jam3ete is suspended. Receiving-turn assignments cannot be changed.';

  @override
  String get scheduleLockedCancelled =>
      'This Jam3ete was cancelled. The receiving schedule is preserved as read-only.';

  @override
  String get scheduleCompleted => 'Schedule Completed';

  @override
  String get scheduleCompletedHistory =>
      'This Jam3ete is complete. The receiving schedule is preserved as history.';

  @override
  String get scheduleEditable => 'Schedule Editable';

  @override
  String get scheduleEditableNote =>
      'Receiving-turn assignments may still be updated before the Jam3ete starts.';

  @override
  String get monthlyContributionPerShareUpper =>
      'MONTHLY CONTRIBUTION PER SHARE';

  @override
  String get enterAmountToCalculate => 'Enter an amount to calculate';

  @override
  String amountDividedByShares(Object amount, Object shares) {
    return '$amount JOD ÷ $shares shares';
  }

  @override
  String get contributionCalculatedAutomatically =>
      'The contribution is calculated automatically from the receiving amount and total shares.';

  @override
  String get receivingAmountUpper => 'RECEIVING AMOUNT';

  @override
  String get notEntered => 'Not entered';

  @override
  String get sharesCyclesUpper => 'SHARES / CYCLES';

  @override
  String get previewCalculationNote =>
      'This is a preview calculation. The backend will validate all amounts before creation.';

  @override
  String ownerWithName(Object name) {
    return 'Owner: $name';
  }

  @override
  String get fillingProgressUpper => 'FILLING PROGRESS';

  @override
  String sharesFilledOf(Object filled, Object total) {
    return '$filled of $total shares filled';
  }

  @override
  String get monthlyContributionUpper => 'MONTHLY CONTRIBUTION';

  @override
  String get perShare => 'Per share';

  @override
  String get eachCycle => 'Each cycle';

  @override
  String monthsCount(Object months) {
    return '$months Months';
  }

  @override
  String approvedMembersCount(Object count) {
    return '$count approved members';
  }

  @override
  String sharesFraction(Object filled, Object total) {
    return '$filled/$total shares';
  }

  @override
  String get review => 'Review';

  @override
  String get invitationDeclinedTitle => 'Invitation Declined';

  @override
  String get invitationDeclinedNote =>
      'You declined this Jam3ete invitation. No membership was created.';

  @override
  String get youAreTheOwner => 'You are the owner';

  @override
  String get activeMember => 'Active Member';

  @override
  String get activeMemberNote =>
      'You are an approved member of this Jam3ete. Management tools are available only to the owner.';

  @override
  String get noSharesAvailableTitle => 'No Shares Available';

  @override
  String get jam3eteFullNote =>
      'This Jam3ete group is currently full. No join request can be submitted.';

  @override
  String get notAcceptingJoinRequestsGroup =>
      'This Jam3ete group is not accepting join requests.';

  @override
  String sharesCurrentlyAvailableApproval(Object count) {
    return '$count share(s) currently available. Owner approval is required.';
  }

  @override
  String get joinRequestPending => 'Join Request Pending';

  @override
  String get ownerReviewingRequest =>
      'The Jam3ete owner is reviewing your request.';

  @override
  String requestedSharesValue(Object count) {
    return 'Requested shares: $count';
  }

  @override
  String get openManagement => 'Open Management';

  @override
  String get privateInvitation => 'Private Invitation';

  @override
  String get privateInvitationNote =>
      'Review the Jam3ete details before accepting or rejecting this invitation.';

  @override
  String get jam3eteDetailsUpper => 'JAM3ETE DETAILS';

  @override
  String get receivingAmount => 'Receiving Amount';

  @override
  String get totalShares => 'Total Shares';

  @override
  String get monthlyCycles => 'Monthly Cycles';

  @override
  String get notSelected => 'Not selected';

  @override
  String get reviewTrainingNotice =>
      'Training mode — all financial activity is simulated. The backend will validate every value before final creation.';

  @override
  String get calculationUnavailable => 'Calculation unavailable';

  @override
  String get returnToFormReviewFinancial =>
      'Return to the creation form and review the financial information.';

  @override
  String get backendValidationRequired => 'Backend validation required';

  @override
  String get notProvided => 'Not provided';

  @override
  String get readyForReviewUpper => 'READY FOR REVIEW';

  @override
  String get reviewBeforeCreation => 'Review before creation';

  @override
  String get accessiblePrivateCode =>
      'Accessible using a private code or invitation.';

  @override
  String get visibleInPublicDirectory =>
      'Visible in the Public Jam3ete directory.';

  @override
  String get reviewAllCarefully =>
      'Review all information carefully. Nothing has been created yet.';

  @override
  String get joinCode => 'Join Code';

  @override
  String get shareCodeWithInvitees =>
      'Share this code with the people you want to invite.';

  @override
  String jam3eteJoinCodeSemantic(Object code) {
    return 'Jam3ete join code $code';
  }

  @override
  String get copied => 'Copied';

  @override
  String get membersCanFindPublic =>
      'Members can find this Jam3ete in the Public Jam3ete directory.';

  @override
  String get shareJam3ete => 'Share Jam3ete';

  @override
  String get joinCodeUnavailable => 'The join code is currently unavailable.';

  @override
  String get jam3eteCreatedSuccessfully => 'Jam3ete created successfully';

  @override
  String get jam3eteCreated => 'Jam3ete Created';

  @override
  String nameCreatedSuccessfully(Object name) {
    return '$name was created successfully.';
  }

  @override
  String get jam3eteTypeUpper => 'JAM3ETE TYPE';

  @override
  String jam3eteTypeSemantic(Object type) {
    return '$type Jam3ete type';
  }

  @override
  String get privateJam3eteUpper => 'PRIVATE JAM3ETE';

  @override
  String get codeVerifiedUpper => 'CODE VERIFIED';

  @override
  String get reviewConditionsBeforeJoin =>
      'Review all conditions before requesting to join';

  @override
  String get validatingDoesNotConsume =>
      'Validating this code does not create membership or consume the code.';

  @override
  String openNameDetails(Object name) {
    return 'Open $name details';
  }

  @override
  String get viewDetailsTitle => 'View Details';

  @override
  String get ownerApprovalRequired => 'Owner approval required';

  @override
  String get filterPublicJam3ete => 'Filter Public Jam3ete';

  @override
  String get closeFilters => 'Close filters';

  @override
  String get any => 'Any';

  @override
  String get clearDateRange => 'Clear date range';

  @override
  String get minimumAvailableShares => 'Minimum Available Shares';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get anyFutureDate => 'Any future date';

  @override
  String get invitedBy => 'Invited by';

  @override
  String get requestedSharesLower => 'Requested shares';

  @override
  String get monthlyContributionLower => 'Monthly contribution';

  @override
  String amountPerShare(Object amount) {
    return '$amount JOD / share';
  }

  @override
  String get plannedStart => 'Planned start';

  @override
  String get invitationSent => 'Invitation sent';

  @override
  String get expires => 'Expires';

  @override
  String get accept => 'Accept';

  @override
  String get noPendingInvitations => 'No Pending Invitations';

  @override
  String get noPendingInvitationsMessage =>
      'You do not have any Jam3ete invitations waiting for your response.';

  @override
  String get noInvitationHistory => 'No Invitation History';

  @override
  String get noInvitationHistoryMessage =>
      'Accepted, declined, cancelled, and expired invitations will appear here.';

  @override
  String get unableToLoadInvitations => 'Unable to Load Invitations';

  @override
  String get receivedInvitationsTrainingNotice =>
      'Training mode — invitations, memberships, shares, and contributions shown here are simulated.';

  @override
  String get selectShares => 'Select Shares';

  @override
  String get chooseSharesOwnerApprove =>
      'Choose how many shares you want to request. The Jam3ete owner must approve your request.';

  @override
  String get requestedShares => 'Requested Shares';

  @override
  String get decreaseShares => 'Decrease shares';

  @override
  String get increaseShares => 'Increase shares';

  @override
  String get contributionPerShare => 'Contribution per share';

  @override
  String get totalMonthlyContribution => 'Total monthly contribution';

  @override
  String get receivingTurnsAssignedByOwner =>
      'Receiving turns are assigned by the Jam3ete owner before the group starts.';

  @override
  String get submitJoinRequest => 'Submit Join Request';

  @override
  String get totalSharesUpper => 'TOTAL SHARES';

  @override
  String get removeOneShare => 'Remove one share';

  @override
  String totalSharesCount(Object count) {
    return '$count total shares';
  }

  @override
  String get addOneShare => 'Add one share';

  @override
  String get monthlyCyclesUpper => 'MONTHLY CYCLES';

  @override
  String get eachShareOneTurn =>
      'Each share represents one receiving turn, so the number of monthly cycles always matches the total shares.';

  @override
  String monthsDuration(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Months',
      one: '1 Month',
    );
    return '$_temp0';
  }

  @override
  String daysDuration(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Days',
      one: '1 Day',
    );
    return '$_temp0';
  }

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get enterContractCode => 'Enter a Contract Code.';

  @override
  String get contractCodeInvalid =>
      'This Contract Code is invalid or unavailable.';

  @override
  String get contractCodeNoLongerUsable =>
      'This Contract Code can no longer be used.';

  @override
  String get alreadyPendingContractRequest =>
      'You already have a pending request for this contract.';

  @override
  String get contractCodeRequestNotRepeatable =>
      'This request can no longer be safely repeated. Please submit the Contract Code again.';

  @override
  String get tooManyContractCodeAttempts =>
      'Too many Contract Code attempts. Please try again later.';

  @override
  String get couldNotSendRequestConnection =>
      'We could not send your request. Check your connection and try again.';

  @override
  String get couldNotSendRequest =>
      'We could not send your request. Please try again.';

  @override
  String get somethingWentWrongTryAgain =>
      'Something went wrong. Please try again.';

  @override
  String get requestSentToLandlord =>
      'Your request was sent to the landlord for username verification.';

  @override
  String get historyContractCreated => 'Contract Created';

  @override
  String get historyTenantLink => 'Tenant Link';

  @override
  String get historyTenantReview => 'Tenant Review';

  @override
  String get historyContractRevision => 'Contract Revision';

  @override
  String get historyStatusChange => 'Status Change';

  @override
  String get historyTermination => 'Termination';

  @override
  String get historyPaymentStatus => 'Payment Status';

  @override
  String get historyContractActivity => 'Contract Activity';

  @override
  String get contractNoAccess => 'You do not have access to this contract.';

  @override
  String get rentalContractNotFound =>
      'This rental contract could not be found.';

  @override
  String get couldNotConnectDarra =>
      'We could not connect to DARRA. Check your connection and try again.';

  @override
  String get couldNotLoadContractDetails =>
      'We could not load the contract details.';

  @override
  String get contractDetailsInconsistent =>
      'The contract details are inconsistent. Refresh the screen and try again.';

  @override
  String get contractDetailsServiceUnavailable =>
      'The contract details service is temporarily unavailable. Try again.';

  @override
  String get contractNameRequired => 'Contract name is required.';

  @override
  String get startDateRequired => 'Start date is required.';

  @override
  String get endDateRequired => 'End date is required.';

  @override
  String get endDateAfterStart => 'End date must be after the start date.';

  @override
  String get monthlyRentPositive => 'Monthly rent must be greater than zero.';

  @override
  String get paymentFrequencyRequired => 'Payment frequency is required.';

  @override
  String get propertyNameRequired => 'Property name is required.';

  @override
  String get propertyTypeRequired => 'Property type is required.';

  @override
  String get governorateRequired => 'Governorate is required.';

  @override
  String get cityAreaRequired => 'City or area is required.';

  @override
  String get detailedAddressRequired => 'Detailed address is required.';

  @override
  String get roomsPositive => 'Rooms must be greater than zero.';

  @override
  String get bathroomsPositive => 'Bathrooms must be greater than zero.';

  @override
  String get propertyAreaPositive => 'Property area must be greater than zero.';

  @override
  String get enterUpfrontAmountReceived => 'Enter the upfront amount received.';

  @override
  String get latestRevisionMustLoad =>
      'The latest contract revision must be loaded before review.';

  @override
  String get contractNoLongerEditable =>
      'This contract is no longer available for landlord editing.';

  @override
  String get editContractIdMissing => 'Contract ID is missing.';

  @override
  String get editContractDisplayIdMissing => 'Contract display ID is missing.';

  @override
  String get editNotReturnedWithNotes =>
      'The contract is not in RETURNED_WITH_NOTES state.';

  @override
  String get editRevisionPositive =>
      'Revision number must be greater than zero.';

  @override
  String get editPermissionNotGranted =>
      'The backend did not grant landlord edit permission.';

  @override
  String get editTenantReturnRevisionPositive =>
      'Tenant return revision number must be greater than zero.';

  @override
  String get editTenantReturnRevisionMismatch =>
      'Tenant return revision does not match the editable revision.';

  @override
  String get editMustIncludeTenantNotes =>
      'Returned contract must include the latest tenant notes.';

  @override
  String get editPaymentPreviewInvalid => 'Backend payment preview is invalid.';

  @override
  String get editContractNameMissing => 'Contract name is missing.';

  @override
  String get editEndDateAfterStart =>
      'Contract end date must be after the start date.';

  @override
  String get editUpfrontPositive =>
      'Upfront amount must be greater than zero when marked as received.';

  @override
  String get editPropertyNameMissing => 'Property name is missing.';

  @override
  String get editGovernorateMissing => 'Property governorate is missing.';

  @override
  String get editCityMissing => 'Property city or area is missing.';

  @override
  String get editAddressMissing => 'Detailed property address is missing.';

  @override
  String get editRoomsPositive => 'Property rooms must be greater than zero.';

  @override
  String get editBathroomsPositive =>
      'Property bathrooms must be greater than zero.';

  @override
  String get reviewChanges => 'Review Changes';

  @override
  String get saveAndGenerateCodeUpper => 'SAVE & GENERATE CODE';

  @override
  String get resubmitToTenantUpper => 'RESUBMIT TO TENANT';

  @override
  String get reviewCompleteContract =>
      'Review the complete contract before it is created.';

  @override
  String get reviewCorrectedRevision =>
      'Review the corrected revision before sending it back to the tenant.';

  @override
  String get schedulePreviewLocal =>
      'This schedule is a local preview. The backend will calculate the authoritative schedule when the contract is submitted.';

  @override
  String get schedulePreviewInvalidDraft =>
      'The payment schedule cannot be previewed until the contract draft is valid.';

  @override
  String get upfrontRemainderNote =>
      'The upfront amount contains a remainder. DARRA will not assume how that remainder changes the first deduction or later schedule.';

  @override
  String get upfrontCoversPeriodNote =>
      'The upfront amount appears to cover the complete contract period. The backend will confirm the authoritative coverage when submitted.';

  @override
  String get scheduleCannotDetermineNote =>
      'The complete local schedule cannot be determined without assuming an unsupported calendar-boundary or partial-period rule. The backend will validate the authoritative schedule.';

  @override
  String get notAvailable => 'Not available';

  @override
  String get subUpfrontNegative =>
      'Authoritative upfront amount cannot be negative.';

  @override
  String get subCoverageNegative =>
      'Authoritative full-month coverage cannot be negative.';

  @override
  String get subRemainderNegative =>
      'Authoritative upfront remainder cannot be negative.';

  @override
  String get subUpfrontWhileNotReceived =>
      'Backend returned an upfront amount while received is false.';

  @override
  String get subInvalidUpfront =>
      'Backend returned an invalid received upfront amount.';

  @override
  String get subScheduleSequencePositive =>
      'Schedule sequence must be greater than zero.';

  @override
  String get subScheduleAmountPositive =>
      'Schedule amount must be greater than zero.';

  @override
  String get subSchedulePeriodInvalid =>
      'Schedule period end cannot be before period start.';

  @override
  String get subScheduleStatusRequired => 'Schedule status is required.';

  @override
  String get subShareLinkMissing => 'Backend share link is missing.';

  @override
  String get subCodeMissing =>
      'Backend marked the Contract Code as available but returned no code.';

  @override
  String get subCreatedIdMissing => 'Created contract ID is missing.';

  @override
  String get subCreatedDisplayIdMissing =>
      'Created contract display ID is missing.';

  @override
  String get subCreatedNameMissing => 'Created contract name is missing.';

  @override
  String get subCreatedMustBeDraft =>
      'Created contract must return DRAFT status.';

  @override
  String get subCreatedRevisionPositive =>
      'Created contract revision must be greater than zero.';

  @override
  String get subCreatedRentPositive =>
      'Created contract monthly rent must be greater than zero.';

  @override
  String get subCreatedFrequencyUnsupported =>
      'Created contract returned an unsupported payment frequency.';

  @override
  String get subCreatedScheduledAmountPositive =>
      'Created contract scheduled payment amount must be greater than zero.';

  @override
  String get subCreatedEndAfterStart =>
      'Created contract end date must be after the start date.';

  @override
  String get subScheduleSequenceInvalid =>
      'Authoritative schedule sequence is invalid.';

  @override
  String get subResubmittedIdMissing => 'Resubmitted contract ID is missing.';

  @override
  String get subResubmittedMustWait =>
      'Resubmitted contract must return WAITING_FOR_TENANT_REVIEW status.';

  @override
  String get subResubmittedRevisionPositive =>
      'Resubmitted contract revision must be greater than zero.';

  @override
  String get subResubmittedAmountPositive =>
      'Resubmitted scheduled payment amount must be greater than zero.';

  @override
  String get reviewContractDetailsBeforeContinuing =>
      'Review the contract details before continuing.';

  @override
  String get subCreateRequiresCreateDraft =>
      'A Create submission requires a Create-mode contract draft.';

  @override
  String get subResubmitRequiresEditDraft =>
      'A Resubmit submission requires an Edit-mode contract draft.';

  @override
  String get subValidContractIdRequired =>
      'A valid contract ID is required for resubmission.';

  @override
  String get subOnlyReturnedCanResubmit =>
      'Only a contract returned with notes can be resubmitted from this flow.';

  @override
  String get subValidRevisionRequired =>
      'A valid backend revision is required for resubmission.';

  @override
  String get subSuccessExpected => 'A successful API response was expected.';

  @override
  String subUnexpectedCode(Object code) {
    return 'Unexpected API response code: $code.';
  }

  @override
  String subUnsupportedStatus(Object value) {
    return 'Unsupported rental contract status: $value.';
  }

  @override
  String subExpectedObject(Object key) {
    return 'Expected \"$key\" to be an object.';
  }

  @override
  String subExpectedList(Object key) {
    return 'Expected \"$key\" to be a list.';
  }

  @override
  String subExpectedObjectItems(Object key) {
    return 'Expected \"$key\" items to be objects.';
  }

  @override
  String subExpectedValue(Object key) {
    return 'Expected \"$key\" to contain a value.';
  }

  @override
  String subExpectedBoolean(Object key) {
    return 'Expected \"$key\" to be a boolean.';
  }

  @override
  String subExpectedInteger(Object key) {
    return 'Expected \"$key\" to be an integer.';
  }

  @override
  String subExpectedNumber(Object key) {
    return 'Expected \"$key\" to be a number.';
  }

  @override
  String subExpectedDate(Object key) {
    return 'Expected \"$key\" to be a valid date.';
  }

  @override
  String subExpectedNullOrDate(Object key) {
    return 'Expected \"$key\" to be null or a valid date.';
  }

  @override
  String subExpectedTimestamp(Object key) {
    return 'Expected \"$key\" to be a valid timestamp.';
  }

  @override
  String get terminationReviewNotAllowed =>
      'You are not allowed to review this termination request.';

  @override
  String get terminationRequestNotFound =>
      'This termination request could not be found.';

  @override
  String get terminationAlreadyDecided =>
      'This termination request has already been decided. The latest status will be loaded.';

  @override
  String get contractStatusChangedBeforeDecision =>
      'The contract status changed before this decision was completed. The latest status will be loaded.';

  @override
  String get terminationInfoInconsistent =>
      'The termination request information is inconsistent. Return to the contract and try again.';

  @override
  String get terminationRequestTemporarilyUnavailable =>
      'The termination request is temporarily unavailable. Try again.';

  @override
  String get terminationServiceUnavailable =>
      'The termination service is temporarily unavailable. Try again.';

  @override
  String get couldNotCompleteTerminationReview =>
      'We could not complete the termination review. Try again.';

  @override
  String get propertyApartment => 'Apartment';

  @override
  String get propertyStudio => 'Studio';

  @override
  String get propertyHouse => 'House';

  @override
  String get propertyVilla => 'Villa';

  @override
  String get propertyOther => 'Other';

  @override
  String get frequencyEveryMonth => 'Every month';

  @override
  String get frequencyEvery3Months => 'Every 3 months';

  @override
  String get frequencyEvery6Months => 'Every 6 months';

  @override
  String get frequency1Month => '1 Month';

  @override
  String get frequency3Months => '3 Months';

  @override
  String get frequency6Months => '6 Months';

  @override
  String get roleLandlord => 'Landlord';

  @override
  String get roleTenant => 'Tenant';

  @override
  String get statusWaitingTenantVerification =>
      'Waiting for Tenant Verification';

  @override
  String get statusTenantVerificationRejected => 'Tenant Verification Rejected';

  @override
  String get statusWaitingTenantReview => 'Waiting for Tenant Review';

  @override
  String get statusReturnedWithNotes => 'Returned with Notes';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusTerminationRequested => 'Termination Requested';

  @override
  String get statusTerminationRejected => 'Termination Rejected';

  @override
  String get statusTerminated => 'Terminated';

  @override
  String get contractReview => 'Contract Review';

  @override
  String get paymentIssue => 'Payment Issue';

  @override
  String get terminationRequest => 'Termination Request';

  @override
  String get reviewInfoTryAgain => 'Review the information and try again.';

  @override
  String get contractReviewNoAccess =>
      'You do not have access to this contract review.';

  @override
  String get couldNotLoadContractReview =>
      'We could not load this contract review. Check your connection and try again.';

  @override
  String get contractReviewAlreadyProcessed =>
      'This contract review has already been processed.';

  @override
  String get newerRevisionAvailable =>
      'A newer contract revision is available. Review the latest version.';

  @override
  String get contractStateChangedLatestLoaded =>
      'The contract state has changed. The latest review information will be loaded.';

  @override
  String get contractReviewDataInconsistent =>
      'The contract review data is inconsistent. Refresh the screen and try again.';

  @override
  String get contractReviewServiceUnavailable =>
      'The contract review service is temporarily unavailable. Try again.';

  @override
  String get somethingWentWrongTry => 'Something went wrong. Try again.';

  @override
  String get errorSessionNoLongerAvailable =>
      'Your session is no longer available. Please sign in again.';

  @override
  String get verificationNoAccess =>
      'You do not have access to this verification request.';

  @override
  String get verificationNotFound =>
      'This verification request could not be found.';

  @override
  String get verificationAlreadyProcessed =>
      'This verification request has already been processed.';

  @override
  String get verificationNoLongerAvailable =>
      'This verification request is no longer available for a decision.';

  @override
  String get verificationResponseMismatch =>
      'The verification response does not match the current request.';

  @override
  String get validContractIdRequired => 'A valid contract ID is required.';

  @override
  String get backendDifferentContract =>
      'The backend returned data for a different contract.';

  @override
  String editableDataInconsistent(Object errors) {
    return 'The editable contract data is inconsistent: $errors';
  }

  @override
  String editableResponseInvalidDetail(Object detail) {
    return 'The editable contract response is invalid: $detail';
  }

  @override
  String get editableResponseInvalid =>
      'The editable contract response is invalid.';

  @override
  String get contractCouldNotLoadForEditing =>
      'The contract could not be loaded for editing.';

  @override
  String get noPermissionEditContract =>
      'You do not have permission to edit this contract.';

  @override
  String get rentalContractCouldNotBeFound =>
      'The rental contract could not be found.';

  @override
  String get contractNoLongerAvailableEditing =>
      'This contract is no longer available for editing.';

  @override
  String get latestRevisionTemporarilyUnavailable =>
      'The latest contract revision is temporarily unavailable.';

  @override
  String get checkConnectionLoadContract =>
      'Check your connection and try loading the contract again.';

  @override
  String get contractCouldNotLoadNow =>
      'The contract could not be loaded right now. Please try again.';

  @override
  String get contractCodeUnavailable => 'The Contract Code is unavailable.';

  @override
  String get contractCodeCouldNotCopy =>
      'The Contract Code could not be copied.';

  @override
  String get applicationLinkUnavailable =>
      'The application link is unavailable.';

  @override
  String get applicationLinkCouldNotCopy =>
      'The application link could not be copied.';

  @override
  String get contractSharingInfoUnavailable =>
      'The contract sharing information is unavailable.';

  @override
  String get contractCouldNotBeShared => 'The contract could not be shared.';

  @override
  String get contractSavedSuccessfully => 'Contract saved successfully.';

  @override
  String get contractUpdatedSentToTenant =>
      'Contract updated and sent to the tenant for review.';

  @override
  String get invalidContractResponse =>
      'DARRA received an invalid contract response from the server.';

  @override
  String get savedContractMismatch =>
      'The saved contract response does not match the reviewed contract.';

  @override
  String get savedDatesMismatch =>
      'The saved contract dates do not match the reviewed contract.';

  @override
  String get savedRentMismatch =>
      'The saved monthly rent does not match the reviewed contract.';

  @override
  String get savedFrequencyMismatch =>
      'The saved payment frequency does not match the reviewed contract.';

  @override
  String get unexpectedScheduledAmount =>
      'The backend returned an unexpected scheduled payment amount.';

  @override
  String get savedUpfrontStateMismatch =>
      'The saved upfront-payment state does not match the reviewed contract.';

  @override
  String get savedUpfrontAmountMismatch =>
      'The saved upfront amount does not match the reviewed contract.';

  @override
  String get resubmissionDifferentContract =>
      'The resubmission response belongs to a different contract.';

  @override
  String get noNewerRevision =>
      'The backend did not return a newer contract revision.';

  @override
  String get submissionNotPreparedSafely =>
      'The contract submission could not be prepared safely. Please submit the contract again.';

  @override
  String get contractCouldNotSaveNow =>
      'The contract could not be saved right now. Please try again.';

  @override
  String get previousSubmissionProcessing =>
      'The previous submission is still being processed. Please try again.';

  @override
  String get submissionNotRepeatable =>
      'This submission can no longer be safely repeated.';

  @override
  String get enterTerminationReason =>
      'Enter a reason for the termination request.';

  @override
  String get terminationNotAllowed =>
      'You are not allowed to request termination for this contract.';

  @override
  String get terminationAlreadyPending =>
      'A termination request is already pending for this contract.';

  @override
  String get terminationNotRepeatable =>
      'This request can no longer be safely repeated. Please submit the termination request again.';

  @override
  String get contractChangedTermination =>
      'The contract changed and can no longer use this termination request.';

  @override
  String get terminationInfoNotDisplayed =>
      'Termination information could not be displayed safely.';

  @override
  String get terminationCouldNotSendConnection =>
      'The termination request could not be sent. Check your connection.';

  @override
  String get terminationTemporarilyUnavailable =>
      'Contract termination is temporarily unavailable. Please try again.';

  @override
  String get terminationCouldNotComplete =>
      'The termination request could not be completed. Please try again.';

  @override
  String get terminationProcessingUnknown =>
      'Something went wrong while processing the termination request.';

  @override
  String get rentalsNotAllowed => 'You are not allowed to access Rentals.';

  @override
  String get rentalInfoNotDisplayed =>
      'Rental information could not be displayed safely.';

  @override
  String get rentalsTemporarilyUnavailable =>
      'Rentals are temporarily unavailable. Please try again.';

  @override
  String get rentalInfoCouldNotLoadConnection =>
      'Rental information could not be loaded. Check your connection.';

  @override
  String get rentalsLoadUnknown =>
      'Something went wrong while loading your rentals.';

  @override
  String get contractApprovedSuccessfully => 'Contract approved successfully.';

  @override
  String get contractReturnedToLandlord =>
      'Contract returned to the landlord with your notes.';

  @override
  String get contractReviewRefreshed =>
      'This contract review was refreshed to its latest status.';

  @override
  String get contractStateChangedReviewLoaded =>
      'The contract state changed. The latest review has been loaded.';

  @override
  String get contractReviewResponseMismatch =>
      'The contract review response does not match the requested contract.';

  @override
  String get tenantUsernameApproved =>
      'Tenant username approved. The contract is ready for tenant review.';

  @override
  String get tenantUsernameRejected => 'Tenant username request rejected.';

  @override
  String get verificationRefreshed =>
      'This verification request was refreshed to its latest status.';

  @override
  String get verificationResponseRecordMismatch =>
      'The verification response does not match the requested record.';

  @override
  String minutesAgoLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgoLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgoLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get tenantVerificationUpper => 'TENANT VERIFICATION';

  @override
  String get contractReviewUpper => 'CONTRACT REVIEW';

  @override
  String get changesRequestedUpper => 'CHANGES REQUESTED';

  @override
  String get paymentAttentionUpper => 'PAYMENT ATTENTION';

  @override
  String get view => 'View';

  @override
  String get terminationRequestUpper => 'TERMINATION REQUEST';

  @override
  String get justNow => 'Just now';

  @override
  String get otherParty => 'Other party';

  @override
  String get notLinkedYet => 'Not linked yet';

  @override
  String get monthlyRent => 'Monthly rent';

  @override
  String get paymentCycle => 'Payment cycle';

  @override
  String get viewContract => 'View Contract';

  @override
  String frequencyEveryNMonths(Object months) {
    return 'Every $months months';
  }

  @override
  String get haveContractCodeUpper => 'HAVE A CONTRACT CODE?';

  @override
  String get requestAccessSharedRental =>
      'Request access to a rental shared with you.';

  @override
  String get enterContractCodeHint => 'Enter Contract Code';

  @override
  String get contractDetailsPrivateUntilVerified =>
      'Contract details stay private until the landlord verifies your account.';

  @override
  String get contractCodeRequestsUnavailable =>
      'Contract Code requests are currently unavailable for your account.';

  @override
  String get requestSentSuccessfully => 'Your request was sent successfully.';

  @override
  String get couldNotSendYourRequest => 'We could not send your request.';

  @override
  String get myRentals => 'My Rentals';

  @override
  String get rentalManagementUpper => 'RENTAL MANAGEMENT';

  @override
  String get manageYourRentals => 'Manage Your Rentals';

  @override
  String get rentalsHomeIntro =>
      'Create and manage your simulated rental agreements with clear roles, reviews, payments, and contract status tracking.';

  @override
  String get addNewContractUpper => 'ADD NEW CONTRACT';

  @override
  String get noRentalContractsYet =>
      'You do not have any rental contracts yet.';

  @override
  String get noRentalsAsLandlord =>
      'You do not have any rentals as a landlord.';

  @override
  String get noRentalsAsTenant => 'You do not have any rentals as a tenant.';

  @override
  String get couldNotLoadRentalInfo =>
      'We could not load your rental information.';

  @override
  String get rentalsTrainingNotice =>
      'Training mode - all rental activity is simulated.';

  @override
  String get viewContractUpper => 'VIEW CONTRACT';

  @override
  String get goToRentalsHomeUpper => 'GO TO RENTALS HOME';

  @override
  String get contractCodeCopied => 'Contract Code copied.';

  @override
  String get applicationLinkCopied => 'Application link copied.';

  @override
  String shareItem(Object name) {
    return 'Share $name';
  }

  @override
  String darraRentalContractWithId(Object id) {
    return 'DARRA Rental Contract $id';
  }

  @override
  String get darraRentalContract => 'DARRA Rental Contract';

  @override
  String contractCodeLine(Object code) {
    return 'Contract Code: $code';
  }

  @override
  String get applicationLinkLabel => 'Application Link:';

  @override
  String get shareUseCodeOrLink =>
      'Use the Contract Code or application link in DARRA to begin the tenant verification process.';

  @override
  String get shareUseLink =>
      'Use the application link in DARRA to begin the tenant verification process.';

  @override
  String get contractHiddenUntilApproved =>
      'Contract details remain hidden until the landlord approves the tenant username.';

  @override
  String get shareCodeWithTenant =>
      'Share the Contract Code or application link with the tenant to begin the verification process.';

  @override
  String get contractSummary => 'Contract Summary';

  @override
  String get contract => 'Contract';

  @override
  String get contractId => 'Contract ID';

  @override
  String get singleUseContractCodeUpper => 'SINGLE-USE CONTRACT CODE';

  @override
  String get codeUnavailableUpper => 'CODE UNAVAILABLE';

  @override
  String get copyContractCode => 'Copy Contract Code';

  @override
  String get contractCodeUnavailableReturn =>
      'The Contract Code is unavailable. Return to the contract and try again later.';

  @override
  String get shareWithTenant => 'Share with Tenant';

  @override
  String get copyLinkUpper => 'COPY LINK';

  @override
  String get tenantVerificationNext => 'Tenant verification comes next';

  @override
  String get tenantNoDetailsUntilApproved =>
      'The tenant will not see contract details until you approve the username that uses this code.';

  @override
  String get tenantCannotVerifyWithoutCode =>
      'The tenant cannot begin code-based verification until a valid Contract Code is available.';

  @override
  String get contractTrainingNotice =>
      'Training mode: this contract, its payment schedule, and all financial activity are simulated.';

  @override
  String get contractResultNotAvailable => 'Contract Result Not Available';

  @override
  String get contractResultNotAvailableMessage =>
      'The saved contract result is no longer available on this device. Return to Rentals Home to open your contracts.';

  @override
  String get approveUsername => 'Approve Username';

  @override
  String confirmIntendedTenant(Object username) {
    return 'Confirm that $username is the intended tenant?';
  }

  @override
  String get isIntendedTenantAccount => 'Is this the intended tenant account?';

  @override
  String get userEnteredContractCode =>
      'A user entered the Contract Code for this rental. Confirm the username before the contract can be reviewed.';

  @override
  String get usernameApprovedReady =>
      'This username was approved and the contract is ready for tenant review.';

  @override
  String get usernameRejectedReadOnly =>
      'This username request was rejected and is now read-only.';

  @override
  String get requestStatusUpper => 'REQUEST STATUS';

  @override
  String get property => 'Property';

  @override
  String get openContractUpper => 'OPEN CONTRACT';

  @override
  String get usernameLinkedNote =>
      'The username has been linked as the tenant account. The tenant may now open the full contract review. This does not approve the contract on the tenant\'s behalf.';

  @override
  String get usernameRejectedNote =>
      'This username request was rejected. The account was not linked as the tenant and does not receive contract access from this request.';

  @override
  String get approvingUsernameNote =>
      'Approving this username links the account as the tenant and allows them to open the full contract review. This does not approve the contract on the tenant\'s behalf.';

  @override
  String get approvingUpper => 'APPROVING...';

  @override
  String get approveUsernameUpper => 'APPROVE USERNAME';

  @override
  String get rejectingUpper => 'REJECTING...';

  @override
  String get rejectUsernameUpper => 'REJECT USERNAME';

  @override
  String get approvedReadyForReview => 'APPROVED — ready for tenant review';

  @override
  String get rejectedNotLinked => 'REJECTED — username not linked';

  @override
  String get backToRentalsUpper => 'BACK TO RENTALS';

  @override
  String get rejectUsername => 'Reject Username';

  @override
  String get rejectUsernameQuestion => 'Reject this username request?';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get reasonHint => 'Add a short reason for this decision.';

  @override
  String get verificationTrainingNotice =>
      'Training mode: this verification request and rental activity use simulated data only.';

  @override
  String get accessNotAvailable => 'Access Not Available';

  @override
  String get requestNotFound => 'Request Not Found';

  @override
  String get requestUpdated => 'Request Updated';

  @override
  String get unableToLoadRequest => 'Unable to Load Request';

  @override
  String get governorateAmman => 'Amman';

  @override
  String get governorateBalqa => 'Balqa';

  @override
  String get governorateZarqa => 'Zarqa';

  @override
  String get governorateMadaba => 'Madaba';

  @override
  String get governorateIrbid => 'Irbid';

  @override
  String get governorateMafraq => 'Mafraq';

  @override
  String get governorateJerash => 'Jerash';

  @override
  String get governorateAjloun => 'Ajloun';

  @override
  String get governorateKarak => 'Karak';

  @override
  String get governorateTafilah => 'Tafilah';

  @override
  String get governorateMaan => 'Ma\'an';

  @override
  String get governorateAqaba => 'Aqaba';

  @override
  String upfrontCoverageRemainder(int months, Object amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other:
          'This amount covers $months full months with $amount JOD remaining. How that remainder is applied is intentionally not assumed in the mobile app.',
      one:
          'This amount covers 1 full month with $amount JOD remaining. How that remainder is applied is intentionally not assumed in the mobile app.',
    );
    return '$_temp0';
  }

  @override
  String upfrontCoverageExact(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Covers $months full months of rent.',
      one: 'Covers 1 full month of rent.',
    );
    return '$_temp0';
  }

  @override
  String get contractInformation => 'Contract Information';

  @override
  String get contractNameLabel => 'Contract Name';

  @override
  String get contractNameHint => 'e.g. Al Yasmeen Apartment Lease';

  @override
  String get endDate => 'End Date';

  @override
  String get monthlyRentTitle => 'Monthly Rent';

  @override
  String get paymentFrequency => 'Payment Frequency';

  @override
  String get contractDescription => 'Contract Description';

  @override
  String get contractDescriptionHint =>
      'Short description of this rental agreement.';

  @override
  String get terms => 'Terms';

  @override
  String get termsHint => 'Additional contract conditions.';

  @override
  String get landlordNotes => 'Landlord Notes';

  @override
  String get landlordNotesHint => 'Optional notes about the contract.';

  @override
  String get propertyInformation => 'Property Information';

  @override
  String get propertyName => 'Property Name';

  @override
  String get propertyNameHint => 'e.g. Al Yasmeen Apartment';

  @override
  String get propertyType => 'Property Type';

  @override
  String get governorate => 'Governorate';

  @override
  String get cityArea => 'City / Area';

  @override
  String get cityAreaHint => 'e.g. Khalda';

  @override
  String get detailedAddress => 'Detailed Address';

  @override
  String get detailedAddressHint => 'Street, landmark, and location details.';

  @override
  String get building => 'Building';

  @override
  String get numberHint => 'No.';

  @override
  String get floor => 'Floor';

  @override
  String get unit => 'Unit';

  @override
  String get propertyDetails => 'Property Details';

  @override
  String get rooms => 'Rooms';

  @override
  String get totalRoomCount => 'Total room count';

  @override
  String get bathrooms => 'Bathrooms';

  @override
  String get totalBathroomCount => 'Total bathroom count';

  @override
  String get furnished => 'Furnished';

  @override
  String get propertyFurnished => 'This property is furnished.';

  @override
  String get propertyUnfurnished => 'This property is unfurnished.';

  @override
  String get approximateArea => 'Approximate Area';

  @override
  String get squareMeterUnit => 'm²';

  @override
  String get propertyDescription => 'Property Description';

  @override
  String get propertyDescriptionHint => 'Optional description of the property.';

  @override
  String get paymentConfiguration => 'Payment Configuration';

  @override
  String get upfrontPayment => 'Upfront Payment';

  @override
  String get upfrontReceivedQuestion =>
      'Was any amount received when the agreement was prepared?';

  @override
  String get upfrontAmount => 'Upfront Amount';

  @override
  String get discardChangesQuestion => 'Discard Changes?';

  @override
  String get discardContractChangesMessage =>
      'Discard unsaved contract changes?';

  @override
  String get updateRentalContract => 'Update Rental Contract';

  @override
  String get createRentalContract => 'Create Rental Contract';

  @override
  String get updateReturnedContractIntro =>
      'Update the returned contract, review the tenant notes, then send the revised version for review again.';

  @override
  String get createContractIntro =>
      'Enter the agreement and property information. You will review everything before creating the contract.';

  @override
  String get landlordFromAccountNote =>
      'The landlord is taken from your signed-in account. A tenant is not selected on this screen.';

  @override
  String get tenantReturnNotes => 'Tenant Return Notes';

  @override
  String readOnlyRevision(Object revision) {
    return 'Read-only • Revision $revision';
  }

  @override
  String get selectDate => 'Select date';

  @override
  String decreaseItem(Object title) {
    return 'Decrease $title';
  }

  @override
  String increaseItem(Object title) {
    return 'Increase $title';
  }

  @override
  String get enterRentToPreview =>
      'Enter the monthly rent and upfront amount to preview coverage.';

  @override
  String get paymentPreview => 'Payment Preview';

  @override
  String get scheduledPaymentLower => 'Scheduled payment';

  @override
  String get upfrontReceivedLower => 'Upfront received';

  @override
  String get fullMonthsCoveredLower => 'Full months covered';

  @override
  String get unresolvedRemainder => 'Unresolved remainder';

  @override
  String get previewRemainderPolicyNote =>
      'Preview only. The remainder policy is still an open business rule and is not applied by Flutter.';

  @override
  String get mobilePreviewNote =>
      'These values are a mobile preview. The backend will recalculate authoritative payment values.';

  @override
  String get rentalFormTrainingNotice =>
      'Training mode: rental contracts and payment activity are simulated. No real payment or money transfer occurs.';

  @override
  String get unableToEditContract => 'Unable to Edit Contract';

  @override
  String get backToRentals => 'Back to Rentals';

  @override
  String get noDescriptionProvided => 'No description provided.';

  @override
  String get noAdditionalTerms => 'No additional terms provided.';

  @override
  String get noLandlordNotes => 'No landlord notes.';

  @override
  String get finalChangeReviewUpper => 'FINAL CHANGE REVIEW';

  @override
  String get finalReviewUpper => 'FINAL REVIEW';

  @override
  String get changesRequestedByTenant => 'Changes Requested by Tenant';

  @override
  String returnedOnRevision(Object date, Object revision) {
    return 'Returned on $date • Revision $revision';
  }

  @override
  String get contractInfo => 'Contract Info';

  @override
  String get contractNameUpper => 'CONTRACT NAME';

  @override
  String get monthlyRentUpper => 'MONTHLY RENT';

  @override
  String get validityPeriodUpper => 'VALIDITY PERIOD';

  @override
  String get propertyNameUpper => 'PROPERTY NAME';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get cityAreaUpper => 'CITY / AREA';

  @override
  String get detailedAddressUpper => 'DETAILED ADDRESS';

  @override
  String get sqM => 'Sq M';

  @override
  String get propertyDescriptionUpper => 'PROPERTY DESCRIPTION';

  @override
  String get scheduledPayment => 'Scheduled Payment';

  @override
  String get upfrontReceived => 'Upfront Received';

  @override
  String get fullMonthsCovered => 'Full Months Covered';

  @override
  String get remainder => 'Remainder';

  @override
  String get firstDeductionPreview => 'First Deduction Preview';

  @override
  String get backendConfirmationRequired => 'Backend confirmation required';

  @override
  String get upfrontRemainderScheduleNote =>
      'The upfront amount contains a remainder. DARRA does not assume how that remainder changes the payment schedule.';

  @override
  String get schedulePreview => 'Schedule Preview';

  @override
  String get showFirst3PaymentsUpper => 'SHOW FIRST 3 PAYMENTS';

  @override
  String viewFullScheduleUpper(Object count) {
    return 'VIEW FULL SCHEDULE ($count PAYMENTS)';
  }

  @override
  String get noScheduledDeductionsPreview =>
      'No scheduled deductions in the local preview.';

  @override
  String get schedulePreviewRequiresBackend =>
      'Schedule preview requires backend confirmation.';

  @override
  String get schedulePreviewUnavailable => 'Schedule preview is unavailable.';

  @override
  String get completeScheduleRequiresBackend =>
      'Complete schedule requires backend confirmation.';

  @override
  String get noPaymentRowsPreview => 'No payment rows to preview.';

  @override
  String get contractDataChanged => 'Contract Data Changed';

  @override
  String get submissionFailed => 'Submission Failed';

  @override
  String get reloadContractUpper => 'RELOAD CONTRACT';

  @override
  String get resubmissionTrainingNote =>
      'This is a simulated training contract. Resubmission creates a new revision and sends it back to the tenant for review.';

  @override
  String get submissionTrainingNote =>
      'This is a simulated training contract. The Contract Code and authoritative payment schedule are generated by the backend after submission.';

  @override
  String get editDetailsUpper => 'EDIT DETAILS';

  @override
  String get submittingUpper => 'SUBMITTING...';

  @override
  String get contractReviewNotAvailable => 'Contract review is not available.';

  @override
  String get reloadEditableContract =>
      'Reload the editable contract before reviewing the revised version.';

  @override
  String get completeContractDetailsFirst =>
      'Complete the contract details before opening the final review.';

  @override
  String get returnToContractUpper => 'RETURN TO CONTRACT';

  @override
  String get createContractUpper => 'CREATE CONTRACT';

  @override
  String get reviewContextChanged => 'Review context changed.';

  @override
  String get draftMismatchRoute =>
      'The current contract draft does not match this review route. Return to the contract editor before continuing.';

  @override
  String get returnToEditorUpper => 'RETURN TO EDITOR';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyEvery3MonthsTitle => 'Every 3 Months';

  @override
  String get frequencyEvery6MonthsTitle => 'Every 6 Months';

  @override
  String get governorateUpper => 'GOVERNORATE';

  @override
  String revisionNumberLabel(Object revision) {
    return 'Revision $revision';
  }

  @override
  String get parties => 'Parties';

  @override
  String get noTenantLinked => 'No tenant is linked to this contract yet.';

  @override
  String get yourRoleUpper => 'YOUR ROLE';

  @override
  String get contractAndProperty => 'Contract & Property';

  @override
  String get location => 'Location';

  @override
  String get buildingNumber => 'Building Number';

  @override
  String get floorNumber => 'Floor Number';

  @override
  String get unitNumber => 'Unit Number';

  @override
  String get contractDescriptionUpper => 'CONTRACT DESCRIPTION';

  @override
  String get paymentConfigNotAvailable =>
      'Persisted payment configuration is not available for the current contract lifecycle state.';

  @override
  String get noLocalScheduleNote =>
      'DARRA does not create an authoritative payment schedule locally before the backend returns one.';

  @override
  String get received => 'Received';

  @override
  String get notReceived => 'Not received';

  @override
  String get remainderAmount => 'Remainder Amount';

  @override
  String get firstDeductionDate => 'First Deduction Date';

  @override
  String get backendControlsRemainder =>
      'The backend controls how an upfront remainder affects future deductions. DARRA does not invent a remainder rule.';

  @override
  String get latest6Payments => 'Latest 6 Payments';

  @override
  String get loadingPaymentRecords => 'Loading latest payment records...';

  @override
  String get noPaymentRecords => 'No payment records are available yet.';

  @override
  String get latestSixRecordsNote =>
      'These are the latest six simulated payment records, not the latest six calendar months.';

  @override
  String paymentNumberLabel(Object number) {
    return 'Payment $number';
  }

  @override
  String coveredPeriodRange(Object start, Object end) {
    return 'Covered $start – $end';
  }

  @override
  String dueOn(Object date) {
    return 'Due $date';
  }

  @override
  String paidOn(Object date) {
    return 'Paid $date';
  }

  @override
  String get fullPaymentSchedule => 'Full Payment Schedule';

  @override
  String get noPersistedSchedule =>
      'No authoritative persisted payment schedule is available for this contract.';

  @override
  String get showLessUpper => 'SHOW LESS';

  @override
  String viewFullScheduleCountUpper(Object count) {
    return 'VIEW FULL SCHEDULE ($count)';
  }

  @override
  String get backendAuthoritativeScheduleNote =>
      'The schedule shown here is backend-authoritative simulated data. DARRA does not recalculate persisted schedule rows.';

  @override
  String scheduledOn(Object date) {
    return 'Scheduled $date';
  }

  @override
  String get termsAndNotes => 'Terms & Notes';

  @override
  String get noContractTerms => 'No contract terms were provided.';

  @override
  String get landlordNotesUpper => 'LANDLORD NOTES';

  @override
  String get noLandlordNotesProvided => 'No landlord notes were provided.';

  @override
  String get reviewAndContractHistory => 'Review & Contract History';

  @override
  String get loadingContractHistory => 'Loading contract history...';

  @override
  String get noContractHistory => 'No contract history is available yet.';

  @override
  String get contractActions => 'Contract Actions';

  @override
  String get historicalReadOnlyRecord =>
      'This contract is preserved as a historical read-only record. No contract-changing action is available.';

  @override
  String get actionsControlledByBackend =>
      'Available actions are controlled by the backend for your current role and the current contract lifecycle state.';

  @override
  String get editContractUpper => 'EDIT CONTRACT';

  @override
  String get reviewTerminationRequestUpper => 'REVIEW TERMINATION REQUEST';

  @override
  String get requestTerminationUpper => 'REQUEST TERMINATION';

  @override
  String get noContractActionAvailable =>
      'No contract action is currently available for your role and contract status.';

  @override
  String get yourTerminationPending =>
      'Your termination request is pending the other party’s decision. The contract is not terminated yet.';

  @override
  String get otherPartyTerminationPending =>
      'A termination request from the other party is pending your decision. The contract is not terminated yet.';

  @override
  String get requestStatus => 'Request Status';

  @override
  String get requestedAt => 'Requested At';

  @override
  String get contractDetailsTrainingNotice =>
      'Training mode: this contract, property, payment schedule, payments, balances, and financial activity use simulated data only. No real money is processed, and in-app acceptance is not represented as a legal electronic signature.';

  @override
  String get contractNotFound => 'Contract Not Found';

  @override
  String get unableToDisplayContract => 'Unable to Display Contract';

  @override
  String get unableToLoadContract => 'Unable to Load Contract';

  @override
  String get lifecycleDraft =>
      'This contract is still a draft. Available actions remain backend-authoritative.';

  @override
  String get lifecycleWaitingVerification =>
      'The contract is waiting for landlord verification of the intended tenant account.';

  @override
  String get lifecycleVerificationRejected =>
      'The tenant-link verification request was rejected. The backend controls any next available action.';

  @override
  String get lifecycleWaitingReview =>
      'The linked tenant can review the current authoritative revision.';

  @override
  String get lifecycleReturnedWithNotes =>
      'The tenant returned this revision with notes. The landlord may edit only when the backend grants edit permission.';

  @override
  String get lifecycleApproved =>
      'The tenant approved this revision. APPROVED remains distinct from ACTIVE until the backend returns a newer lifecycle state.';

  @override
  String get lifecycleReadyToStart =>
      'The backend currently reports this contract as ready to start. Flutter does not activate it locally.';

  @override
  String get lifecycleActive =>
      'The backend currently reports this contract as active. All payment and termination behavior remains backend-authoritative.';

  @override
  String get lifecycleExpired =>
      'This expired contract is preserved as a historical read-only record.';

  @override
  String get lifecycleTerminationRequested =>
      'A mutual termination request is pending. The contract is not terminated merely because a request exists.';

  @override
  String get lifecycleTerminationRejected =>
      'The previous termination request was rejected. The backend controls the current contract lifecycle and available actions.';

  @override
  String get lifecycleTerminated =>
      'This contract was terminated through the mutual termination workflow and is preserved as a historical read-only record.';

  @override
  String get lifecycleCancelled =>
      'The backend reports this contract as cancelled. No cancellation behavior is inferred by Flutter.';

  @override
  String get unknown => 'Unknown';

  @override
  String get approveContract => 'Approve Contract';

  @override
  String get approveContractQuestion =>
      'Approve this contract and its simulated payment schedule?';

  @override
  String get tenantApprovedRevisionNote =>
      'You approved this revision. The contract review is now read-only.';

  @override
  String get tenantReturnedRevisionNote =>
      'You returned this revision to the landlord. Wait for a newer revision before reviewing again.';

  @override
  String get reviewCompleteContractDecision =>
      'Review the complete contract and simulated payment schedule before making your decision.';

  @override
  String get pendingTenantReview => 'Pending Tenant Review';

  @override
  String get revision => 'Revision';

  @override
  String get backendControlsRemainderScreen =>
      'The backend controls how an upfront remainder affects the authoritative schedule. DARRA does not calculate a remainder rule on this screen.';

  @override
  String get paymentSchedule => 'Payment Schedule';

  @override
  String get noScheduledRowsRevision =>
      'No scheduled payment rows were returned for this revision.';

  @override
  String get backendScheduleForRevision =>
      'This is the backend-authoritative simulated payment schedule for the revision you are reviewing.';

  @override
  String get revisionHistory => 'Revision History';

  @override
  String get noPriorDecisions => 'There are no prior tenant review decisions.';

  @override
  String submittedOn(Object date) {
    return 'Submitted $date';
  }

  @override
  String decidedOn(Object date) {
    return 'Decided $date';
  }

  @override
  String get approveContractUpper => 'APPROVE CONTRACT';

  @override
  String get returningUpper => 'RETURNING...';

  @override
  String get returnWithNotesUpper => 'RETURN WITH NOTES';

  @override
  String get approvedReviewCompleted => 'APPROVED — contract review completed';

  @override
  String get returnedWaitingLandlord =>
      'RETURNED WITH NOTES — waiting for landlord revision';

  @override
  String get returnWithNotes => 'Return with Notes';

  @override
  String get returnWithNotesIntro =>
      'Tell the landlord what should be corrected before you review the next revision.';

  @override
  String get whatShouldLandlordChange => 'What should the landlord change?';

  @override
  String get describeCorrectionNeeded =>
      'Describe the correction needed for the next revision.';

  @override
  String get returnContractUpper => 'RETURN CONTRACT';

  @override
  String get tenantReviewTrainingNotice =>
      'Training mode: this contract, property, payment schedule, balances, and financial activity use simulated data only. In-app approval is not represented as a legal electronic signature.';

  @override
  String get newerRevisionAvailableTitle => 'Newer Revision Available';

  @override
  String get contractReviewUpdated => 'Contract Review Updated';

  @override
  String get requestContractTermination => 'Request Contract Termination';

  @override
  String get whyEndRental => 'Why do you want to end this rental?';

  @override
  String get enterClearReason =>
      'Enter a clear reason. The other party will review this request before the contract can be terminated.';

  @override
  String get terminationReason => 'Termination Reason';

  @override
  String get explainTerminationReason =>
      'Explain why you are requesting to end this rental contract.';

  @override
  String get submittingSendsRequestOnly =>
      'Submitting this form sends a termination request only. It does not end the contract immediately.';

  @override
  String get sendingRequest => 'Sending Request...';

  @override
  String get sendTerminationRequest => 'Send Termination Request';

  @override
  String get sendTerminationRequestQuestion => 'Send termination request?';

  @override
  String terminationRequestReviewMessage(Object party) {
    return 'This request will be sent to $party for review. The contract will not be terminated unless the other party approves the request.';
  }

  @override
  String get sendRequest => 'Send Request';

  @override
  String get terminationRequestSentNotTerminated =>
      'Termination request sent. The contract is not terminated until the other party approves it.';

  @override
  String get terminationRequestSentAwaiting =>
      'Termination request sent. The contract is awaiting the other party\'s decision.';

  @override
  String get discardRequestQuestion => 'Discard this request?';

  @override
  String get terminationReasonNotSubmitted =>
      'Your termination reason has not been submitted.';

  @override
  String get continueEditing => 'Continue Editing';

  @override
  String get theOtherParty => 'the other party';

  @override
  String get terminationRequestTrainingNotice =>
      'Training environment: this is a simulated rental workflow. No legal termination or real-world transaction is performed.';

  @override
  String get yourRole => 'Your Role';

  @override
  String get otherPartyTitle => 'Other Party';

  @override
  String get retryRequest => 'Retry Request';

  @override
  String get backToContract => 'Back to Contract';

  @override
  String get terminationRequestPending => 'Termination Request Pending';

  @override
  String get terminationRequestUnavailable => 'Termination Request Unavailable';

  @override
  String get terminationAwaitingOtherParty =>
      'A termination request is already awaiting the other party\'s decision.';

  @override
  String get cannotRequestTerminationState =>
      'You cannot request termination for this contract in its current state.';

  @override
  String get contractUnavailable => 'Contract Unavailable';

  @override
  String get couldNotLoadContract => 'Could Not Load Contract';

  @override
  String get statusReturnedWithNotesAlt => 'Returned With Notes';

  @override
  String get reviewContractTermination => 'Review Contract Termination';

  @override
  String get backToContractDetails => 'Back to Contract Details';

  @override
  String get approveTerminationQuestion => 'Approve termination?';

  @override
  String get approveTerminationMessage =>
      'Approving this request will end the simulated rental contract. Historical contract, payment, and activity records will remain available.';

  @override
  String get approveTermination => 'Approve Termination';

  @override
  String get terminationApprovedMessage =>
      'Termination approved. The simulated rental contract is now terminated.';

  @override
  String get rejectTerminationQuestion => 'Reject termination request?';

  @override
  String get rejectTerminationMessage =>
      'The simulated rental contract will remain in effect. You may optionally add a note for the request history.';

  @override
  String get rejectionNoteOptional => 'Rejection Note (Optional)';

  @override
  String get rejectionNoteHint => 'Add a short explanation if you want to.';

  @override
  String get rejectRequest => 'Reject Request';

  @override
  String get terminationRejectedMessage =>
      'Termination request rejected. The simulated rental contract remains in effect.';

  @override
  String get approvingEllipsis => 'Approving...';

  @override
  String get terminationReviewTrainingNotice =>
      'Training environment: this termination workflow is simulated. No legal termination or real-world financial transaction is performed.';

  @override
  String get terminationRequestTitle => 'Termination Request';

  @override
  String get requestedBy => 'Requested By';

  @override
  String get requesterRole => 'Requester Role';

  @override
  String get reason => 'Reason';

  @override
  String get decision => 'Decision';

  @override
  String get result => 'Result';

  @override
  String get decidedAt => 'Decided At';

  @override
  String get effectiveAt => 'Effective At';

  @override
  String get decisionNote => 'Decision Note';

  @override
  String get terminationApprovedHistorical =>
      'This termination request was approved. The simulated contract is preserved as a historical read-only record.';

  @override
  String get terminationRejectedNotTerminated =>
      'This termination request was rejected. The simulated rental relationship was not terminated by this request.';

  @override
  String get youSubmittedRequestNote =>
      'You submitted this request. Only the other contract party can approve or reject it.';

  @override
  String get approveOrRejectNote =>
      'Approve to end the simulated rental contract, or reject to keep the contract continuing. Historical records are preserved in either case.';

  @override
  String get terminationCannotChange =>
      'This termination request cannot be changed from the current account or contract state.';

  @override
  String get whatHappensNext => 'What happens next?';

  @override
  String get terminationApprovedTitle => 'Termination Approved';

  @override
  String get alreadyApprovedNoDecision =>
      'This request has already been approved. No further decision is available.';

  @override
  String get terminationRejectedTitle => 'Termination Rejected';

  @override
  String get alreadyRejectedNoDecision =>
      'This request has already been rejected. No further decision is available.';

  @override
  String get awaitingOtherParty => 'Awaiting Other Party';

  @override
  String get youRequestedTermination =>
      'You requested this termination. The other contract party must review it before the request can be completed.';

  @override
  String get reviewUnavailable => 'Review Unavailable';

  @override
  String get cannotApproveRejectState =>
      'You cannot approve or reject this request in its current state.';

  @override
  String get refreshBeforeDecision =>
      'Refresh the latest status before attempting another decision.';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get couldNotLoadTerminationRequest =>
      'Could Not Load Termination Request';

  @override
  String get directoryUpper => 'DIRECTORY';

  @override
  String get ownerUpper => 'OWNER';

  @override
  String get durationUpper => 'DURATION';

  @override
  String get startsUpper => 'STARTS';

  @override
  String get descriptionUpper => 'DESCRIPTION';

  @override
  String get conditionsUpper => 'CONDITIONS';

  @override
  String get monthlyUpper => 'MONTHLY';

  @override
  String get capacityUpper => 'CAPACITY';

  @override
  String get startingUpper => 'STARTING';

  @override
  String get publicUpper => 'PUBLIC';

  @override
  String get expiresUpper => 'EXPIRES';

  @override
  String get landlordUpper => 'LANDLORD';

  @override
  String get tenantUpper => 'TENANT';

  @override
  String get roomsUpper => 'ROOMS';

  @override
  String get bathroomsUpper => 'BATHROOMS';

  @override
  String get areaUpper => 'AREA';

  @override
  String get periodUpper => 'PERIOD';

  @override
  String get amountUpper => 'AMOUNT';

  @override
  String get termsUpper => 'TERMS';

  @override
  String get retryUpper => 'RETRY';

  @override
  String get frequencyUpper => 'FREQUENCY';

  @override
  String get typeUpper => 'TYPE';

  @override
  String get furnishedUpper => 'FURNISHED';

  @override
  String get buildingUpper => 'BUILDING';

  @override
  String get floorUpper => 'FLOOR';

  @override
  String get unitUpper => 'UNIT';

  @override
  String get dateUpper => 'DATE';

  @override
  String get statusUpper => 'STATUS';

  @override
  String get shareUpper => 'SHARE';

  @override
  String get cancelUpper => 'CANCEL';

  @override
  String get approveUpper => 'APPROVE';

  @override
  String get requestedUpper => 'REQUESTED';

  @override
  String get rejectUpper => 'REJECT';

  @override
  String get startUpper => 'START';

  @override
  String get endUpper => 'END';

  @override
  String get continueUpper => 'CONTINUE';

  @override
  String get paymentUpper => 'PAYMENT';

  @override
  String get copyUpper => 'COPY';

  @override
  String get applyUpper => 'APPLY';

  @override
  String get invitationStatusPendingUpper => 'PENDING';

  @override
  String get invitationStatusAcceptedUpper => 'ACCEPTED';

  @override
  String get invitationStatusDeclinedUpper => 'DECLINED';

  @override
  String get invitationStatusCancelledUpper => 'CANCELLED';

  @override
  String get invitationStatusExpiredUpper => 'EXPIRED';

  @override
  String get ok => 'OK';

  @override
  String titleWithMessage(Object title, Object message) {
    return '$title: $message';
  }

  @override
  String get contractAttachmentsTitle => 'Contract Attachments';

  @override
  String get contractAttachmentsAttachedTitle => 'Attached Contract Images';

  @override
  String contractAttachmentsSubtitle(int max) {
    return 'Optional photos of the paper rental contract. Up to $max pages, 5 MB each (JPEG, PNG or WebP).';
  }

  @override
  String contractAttachmentsPageCount(int count, int max) {
    return '$count of $max pages attached';
  }

  @override
  String get contractAttachmentsEmpty => 'No contract images attached.';

  @override
  String get contractAttachmentsGallery => 'Gallery';

  @override
  String get contractAttachmentsCamera => 'Camera';

  @override
  String contractAttachmentsPage(int number) {
    return 'Page $number';
  }

  @override
  String get contractAttachmentsRemove => 'Remove';

  @override
  String get contractAttachmentsReplace => 'Replace';

  @override
  String get contractAttachmentsMoveEarlier => 'Move earlier';

  @override
  String get contractAttachmentsMoveLater => 'Move later';

  @override
  String get contractAttachmentsUploadSuccess =>
      'Contract image uploaded successfully.';

  @override
  String get contractAttachmentsTooLarge => 'The selected image is too large.';

  @override
  String get contractAttachmentsUnsupported => 'Unsupported image format.';

  @override
  String get contractAttachmentsHeic =>
      'HEIC photos are not supported. Choose a JPEG, PNG or WebP image.';

  @override
  String get contractAttachmentsLimitReached =>
      'Maximum number of contract images reached.';

  @override
  String get contractAttachmentsUploadFailed =>
      'Upload failed. Please try again.';

  @override
  String get contractAttachmentsNoPermission =>
      'You do not have permission to view this attachment.';

  @override
  String get contractAttachmentsNewerRevision =>
      'A newer contract revision is available.';

  @override
  String get contractAttachmentsReadOnly =>
      'Contract attachments are read-only after approval.';

  @override
  String get contractAttachmentsLockedForReview =>
      'Contract images cannot be changed while the tenant is reviewing them.';

  @override
  String get contractAttachmentsDuplicate => 'This image is already attached.';

  @override
  String contractAttachmentsUploading(int done, int total) {
    return 'Uploading contract images… $done of $total';
  }

  @override
  String get contractAttachmentsUploadComplete =>
      'All contract images were uploaded.';

  @override
  String get contractAttachmentsUploadSomeFailed =>
      'Some contract images failed to upload. Your contract was saved — retry the failed images.';

  @override
  String get contractAttachmentsRetryFailed => 'Retry failed uploads';

  @override
  String get contractAttachmentsRetry => 'Retry';

  @override
  String get contractAttachmentsLoadFailed => 'The image could not be loaded.';

  @override
  String contractAttachmentsViewerPosition(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get contractAttachmentsClose => 'Close';

  @override
  String get contractAttachmentsPrevious => 'Previous page';

  @override
  String get contractAttachmentsNext => 'Next page';

  @override
  String get contractAttachmentsTapToView =>
      'Tap a page to view it full screen and zoom in.';

  @override
  String get contractAttachmentsViewingNotApproval =>
      'Viewing the images does not approve the contract.';

  @override
  String get contractAttachmentsSupportingOnly =>
      'Attachments are supporting images only, not proof of a legally executed agreement.';

  @override
  String get contractAttachmentsPendingUpload => 'Waiting to upload';

  @override
  String get contractAttachmentsUploaded => 'Uploaded';

  @override
  String get contractAttachmentsUploadBeforeSendFailed =>
      'Some contract images could not be uploaded. Retry before sending the contract.';

  @override
  String get contractAttachmentsAddImages => 'Add images';

  @override
  String get contractAttachmentsNewPage => 'New';

  @override
  String get contractAttachmentsRevisionNotice =>
      'These pages will be sent with the new revision for tenant review.';

  @override
  String get rentalCategoryResidential => 'Residential';

  @override
  String get rentalCategoryCommercial => 'Commercial';

  @override
  String get rentalCategoryVehicle => 'Vehicles';

  @override
  String get rentalCategoryMachinery => 'Machinery & equipment';

  @override
  String get rentalCategoryResidentialHint =>
      'Apartments, houses, villas and chalets';

  @override
  String get rentalCategoryCommercialHint =>
      'Shops, offices, warehouses and showrooms';

  @override
  String get rentalCategoryVehicleHint => 'Cars, pickups and vans';

  @override
  String get rentalCategoryMachineryHint =>
      'Excavators, loaders, cranes and generators';

  @override
  String get rentalCategoryPickerTitle => 'What are you renting?';

  @override
  String get rentalCategoryLabel => 'Rental category';

  @override
  String get changeRentalCategory => 'Change';

  @override
  String get subtypeChaletFarm => 'Chalet or farm';

  @override
  String get subtypeShop => 'Shop';

  @override
  String get subtypeOffice => 'Office';

  @override
  String get subtypeWarehouse => 'Warehouse';

  @override
  String get subtypeShowroom => 'Showroom';

  @override
  String get subtypeCar => 'Car';

  @override
  String get subtypePickupVan => 'Pickup or van';

  @override
  String get subtypeExcavator => 'Excavator';

  @override
  String get subtypeLoader => 'Loader';

  @override
  String get subtypeBulldozer => 'Bulldozer';

  @override
  String get subtypeCrane => 'Crane';

  @override
  String get subtypeForklift => 'Forklift';

  @override
  String get subtypeGenerator => 'Generator';

  @override
  String get subtypeConcreteMixer => 'Concrete mixer';

  @override
  String get pricingUnitLabel => 'Pricing unit';

  @override
  String get pricingUnitDay => 'Daily';

  @override
  String get pricingUnitWeek => 'Weekly';

  @override
  String get pricingUnitMonth => 'Monthly';

  @override
  String get dailyPrice => 'Daily price';

  @override
  String get weeklyPrice => 'Weekly price';

  @override
  String get unitPrice => 'Price';

  @override
  String get frequencyEveryYear => 'Every year';

  @override
  String get frequency12Months => '12 Months';

  @override
  String get selectorUnitMonth => 'month';

  @override
  String get selectorUnitMonths => 'months';

  @override
  String get selectorUnitDays => 'days';

  @override
  String get selectorUnitWeek => 'week';

  @override
  String get selectorUnitWeeks => 'weeks';

  @override
  String get billingSinglePayment => 'One payment on the start date';

  @override
  String billingEveryNDays(int days) {
    return 'Every $days days';
  }

  @override
  String billingEveryNWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Every $weeks weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String get singlePaymentNotice =>
      'This contract is paid in one payment on the start date.';

  @override
  String periodMonthN(int n) {
    return 'Month $n';
  }

  @override
  String periodWeekN(int n) {
    return 'Week $n';
  }

  @override
  String periodDayN(int n) {
    return 'Day $n';
  }

  @override
  String periodDayRange(int from, int to) {
    return 'Day $from–$to';
  }

  @override
  String get attributeRequired => 'This field is required.';

  @override
  String attributeRange(String min, String max) {
    return 'Enter a value between $min and $max.';
  }

  @override
  String attributeMaxLength(int count) {
    return 'Use $count characters or fewer.';
  }

  @override
  String get attributeInvalid => 'Enter a valid value.';

  @override
  String dailyLengthRange(int min, int max) {
    return 'Daily contracts must be between $min and $max days.';
  }

  @override
  String weeklyLengthRange(int min, int max) {
    return 'Weekly contracts must be between $min and $max days.';
  }

  @override
  String get unitPricePositive => 'Enter a price greater than zero.';

  @override
  String get pricingUnitNotAvailable =>
      'This pricing unit is not available for the selected type.';

  @override
  String get securityDepositInvalid => 'Enter a valid deposit amount.';

  @override
  String get assetTypeRequired => 'Select a type.';

  @override
  String get upfrontWholePaymentsOnly =>
      'The upfront amount must cover whole scheduled payments exactly.';

  @override
  String get securityDeposit => 'Security deposit';

  @override
  String get securityDepositHint =>
      'Optional refundable guarantee. It is shown on the contract and never charged.';

  @override
  String get vehicleInformation => 'Vehicle Information';

  @override
  String get equipmentInformation => 'Equipment Information';

  @override
  String get vehicleDetails => 'Vehicle Details';

  @override
  String get equipmentDetails => 'Equipment Details';

  @override
  String get assetType => 'Type';

  @override
  String get vehicleName => 'Vehicle name';

  @override
  String get vehicleNameHint => 'e.g. Toyota Corolla 2022';

  @override
  String get equipmentName => 'Equipment name';

  @override
  String get equipmentNameHint => 'e.g. Hyundai R220 excavator';

  @override
  String get pickupLocation => 'Pickup location';

  @override
  String get workSite => 'Work site';

  @override
  String get rentalTerms => 'Rental Terms';

  @override
  String get totalContractValue => 'Total contract value';

  @override
  String get numberOfPayments => 'Number of payments';

  @override
  String get paymentsCoveredByUpfront => 'Payments covered by upfront';

  @override
  String get contractLength => 'Contract length';

  @override
  String valueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String valueMeters(String value) {
    return '$value m';
  }

  @override
  String valuePercent(String value) {
    return '$value%';
  }

  @override
  String valueKm(String value) {
    return '$value km';
  }

  @override
  String valueHours(String value) {
    return '$value h';
  }

  @override
  String get valueUnlimited => 'Unlimited';

  @override
  String get valueNotSpecified => 'Not specified';

  @override
  String get drivingLicenseConfirmation =>
      'I confirm that I hold a valid driving license.';

  @override
  String get drivingLicenseConfirmationRequired =>
      'Confirm your driving license to approve this contract.';

  @override
  String get attrMaxGuests => 'Max guests';

  @override
  String get attrHasPool => 'Pool';

  @override
  String get attrFloorLevel => 'Floor';

  @override
  String get attrFrontageWidth => 'Frontage width';

  @override
  String get attrStreetFacing => 'Street-facing';

  @override
  String get attrPermittedActivity => 'Permitted business activity';

  @override
  String get attrKeyMoney => 'Key money';

  @override
  String get attrAnnualIncrease => 'Annual rent increase %';

  @override
  String get attrSeparateMeters => 'Separate electricity and water meters';

  @override
  String get attrSignageAllowed => 'Signage allowed';

  @override
  String get attrBusinessLicenseBy => 'Business license handled by';

  @override
  String get attrMake => 'Make';

  @override
  String get attrModel => 'Model';

  @override
  String get attrYear => 'Year';

  @override
  String get attrPlateNumber => 'Plate number';

  @override
  String get attrColor => 'Color';

  @override
  String get attrTransmission => 'Transmission';

  @override
  String get attrFuelType => 'Fuel type';

  @override
  String get attrSeats => 'Seats';

  @override
  String get attrOdometer => 'Odometer at handover';

  @override
  String get attrIncludedKmPerDay => 'Included km per day';

  @override
  String get attrExtraKmFee => 'Extra km fee';

  @override
  String get attrFuelPolicy => 'Fuel policy';

  @override
  String get attrInsuranceType => 'Insurance type';

  @override
  String get attrTrafficFinesPaidBy => 'Traffic fines paid by';

  @override
  String get attrMinimumDriverAge => 'Minimum driver age';

  @override
  String get attrDeliveryIncluded => 'Delivery included';

  @override
  String get attrSerialNumber => 'Serial or registration number';

  @override
  String get attrCapacity => 'Capacity';

  @override
  String get attrCapacityUnit => 'Capacity unit';

  @override
  String get attrHourMeter => 'Hour meter at handover';

  @override
  String get attrOperatorIncluded => 'Operator included';

  @override
  String get attrOperatorCostIncluded => 'Operator cost included in price';

  @override
  String get attrOperatorDailyCost => 'Operator daily cost';

  @override
  String get attrMaxHoursPerDay => 'Max working hours per day';

  @override
  String get attrOvertimeRate => 'Overtime rate per hour';

  @override
  String get attrFuelPaidBy => 'Fuel on';

  @override
  String get attrTransportIncluded => 'Transport to site included';

  @override
  String get attrMaintenanceBy => 'Maintenance responsibility';

  @override
  String get attrDamageResponsibility => 'Damage responsibility';

  @override
  String get attrInsured => 'Insurance included';

  @override
  String get optFloorGround => 'Ground';

  @override
  String get optFloorMezzanine => 'Mezzanine';

  @override
  String get optFloorBasement => 'Basement';

  @override
  String get optFloorUpper => 'Upper';

  @override
  String get optPartyRenter => 'Renter';

  @override
  String get optPartyOwner => 'Owner';

  @override
  String get optTransmissionAutomatic => 'Automatic';

  @override
  String get optTransmissionManual => 'Manual';

  @override
  String get optFuelPetrol => 'Petrol';

  @override
  String get optFuelDiesel => 'Diesel';

  @override
  String get optFuelHybrid => 'Hybrid';

  @override
  String get optFuelElectric => 'Electric';

  @override
  String get optFuelPolicySameLevel => 'Return at the same level';

  @override
  String get optFuelPolicyFullToFull => 'Full to full';

  @override
  String get optInsuranceThirdParty => 'Third-party';

  @override
  String get optInsuranceComprehensive => 'Comprehensive';

  @override
  String get optCapacityTons => 'Tons';

  @override
  String get optCapacityCubicMeters => 'm³';

  @override
  String get optCapacityKva => 'kVA';

  @override
  String get optCapacityMetersReach => 'Meters reach';

  @override
  String upfrontCoversPayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Covers the first $count scheduled payments.',
      one: 'Covers the first scheduled payment.',
    );
    return '$_temp0';
  }

  @override
  String get enterPriceToPreview =>
      'Enter the price and dates to preview the payments.';

  @override
  String get selectOption => 'Select';

  @override
  String get optionalField => 'Optional';

  @override
  String get regularPayment => 'Regular payment';
}
