// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'DARRA';

  @override
  String get monthJanuary => 'كانون الثاني';

  @override
  String get monthFebruary => 'شباط';

  @override
  String get monthMarch => 'آذار';

  @override
  String get monthApril => 'نيسان';

  @override
  String get monthMay => 'أيار';

  @override
  String get monthJune => 'حزيران';

  @override
  String get monthJuly => 'تموز';

  @override
  String get monthAugust => 'آب';

  @override
  String get monthSeptember => 'أيلول';

  @override
  String get monthOctober => 'تشرين الأول';

  @override
  String get monthNovember => 'تشرين الثاني';

  @override
  String get monthDecember => 'كانون الأول';

  @override
  String get monthShortJan => 'كانون الثاني';

  @override
  String get monthShortFeb => 'شباط';

  @override
  String get monthShortMar => 'آذار';

  @override
  String get monthShortApr => 'نيسان';

  @override
  String get monthShortMay => 'أيار';

  @override
  String get monthShortJun => 'حزيران';

  @override
  String get monthShortJul => 'تموز';

  @override
  String get monthShortAug => 'آب';

  @override
  String get monthShortSep => 'أيلول';

  @override
  String get monthShortOct => 'تشرين الأول';

  @override
  String get monthShortNov => 'تشرين الثاني';

  @override
  String get monthShortDec => 'كانون الأول';

  @override
  String get currencyJod => 'د.أ';

  @override
  String amountJod(Object amount) {
    return '⁦$amount⁩ د.أ';
  }

  @override
  String jodAmount(Object amount) {
    return '⁦$amount⁩ د.أ';
  }

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageSheetTitle => 'اختر اللغة';

  @override
  String get settingsLanguageUpdated => 'تم تحديث اللغة.';

  @override
  String get errorRequestNotCompletedRetry =>
      'تعذّر إكمال الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get errorInvalidServerResponse =>
      'تلقّى DARRA استجابة غير صالحة من الخادم.';

  @override
  String get errorRequestCancelled => 'تم إلغاء الطلب.';

  @override
  String get errorRequestTimedOut =>
      'انتهت مهلة الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get errorNetworkUnavailable =>
      'تعذّر الاتصال بـ DARRA. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get errorSessionInvalid =>
      'لم تعد جلستك صالحة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get errorNotAuthorized => 'غير مصرّح لك بتنفيذ هذا الإجراء.';

  @override
  String get errorNotFound => 'تعذّر العثور على المعلومات المطلوبة.';

  @override
  String get errorConflict => 'تغيّرت المعلومات قبل إكمال هذا الطلب.';

  @override
  String get errorValidation =>
      'قيمة واحدة أو أكثر من القيم المُرسلة غير صالحة.';

  @override
  String get errorRateLimited =>
      'تم إرسال عدد كبير من الطلبات. يرجى المحاولة بعد قليل.';

  @override
  String get errorServer =>
      'تعذّر على DARRA إكمال الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get errorServiceUnavailable =>
      'هذه الخدمة غير متاحة مؤقتًا. يرجى المحاولة مرة أخرى.';

  @override
  String get errorRequestNotCompleted => 'تعذّر إكمال الطلب.';

  @override
  String get contractTerminationTitle => 'إنهاء العقد';

  @override
  String get contractTerminationChooseAction =>
      'اختر إجراء إنهاء مدعومًا من صفحة تفاصيل العقد.';

  @override
  String get pageNotFoundTitle => 'الصفحة غير موجودة';

  @override
  String get pageNotFoundMessage => 'تعذّر العثور على الصفحة المطلوبة.';

  @override
  String get trainingModeNotice => 'وضع التدريب — جميع الأنشطة محاكاة.';

  @override
  String homeActiveCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ دورة نشطة',
      many: '⁨$count⁩ دورة نشطة',
      few: '⁨$count⁩ دورات نشطة',
      two: 'دورتان نشطتان',
      one: 'دورة نشطة واحدة',
      zero: 'لا توجد دورات نشطة',
    );
    return '$_temp0';
  }

  @override
  String homePaymentsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ دفعة مستحقة',
      many: '⁨$count⁩ دفعة مستحقة',
      few: '⁨$count⁩ دفعات مستحقة',
      two: 'دفعتان مستحقتان',
      one: 'دفعة مستحقة واحدة',
      zero: 'لا توجد دفعات مستحقة',
    );
    return '$_temp0';
  }

  @override
  String get recoveryStepReady =>
      'إذا كان الحساب موجودًا، فإن خطوة الاستعادة جاهزة.';

  @override
  String get recoveryPasswordUpdated =>
      'تم تحديث كلمة المرور. سجّل الدخول باستخدام كلمة المرور الجديدة.';

  @override
  String get recoveryInvalidIdentifier =>
      'أدخل بريدًا إلكترونيًا أو رقم هاتف صالحًا.';

  @override
  String get recoveryInvalidPassword =>
      'أدخل كلمة مرور تستوفي جميع متطلبات كلمة المرور.';

  @override
  String get recoveryPasswordsMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get recoveryStepExpired =>
      'لم تعد خطوة الاستعادة هذه صالحة. ابدأ من جديد.';

  @override
  String get errorLoadInfoConnection =>
      'تعذّر تحميل هذه المعلومات. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get recoveryStartFailed =>
      'تعذّر بدء استعادة كلمة المرور. يرجى المحاولة مرة أخرى.';

  @override
  String get recoveryUnavailable =>
      'استعادة كلمة المرور غير متاحة مؤقتًا. يرجى المحاولة مرة أخرى.';

  @override
  String get recoveryResponseUnverified =>
      'تعذّر التحقق من استجابة استعادة كلمة المرور.';

  @override
  String get recoveryUpdateFailed =>
      'تعذّر تحديث كلمة المرور. يرجى المحاولة مرة أخرى.';

  @override
  String get errorAuthenticationRequired => 'المصادقة مطلوبة.';

  @override
  String get homeLoadingSummary => 'جارٍ تحميل الملخص';

  @override
  String get homeSummaryUnavailable => 'الملخص غير متاح';

  @override
  String get moduleJam3ete => 'جمعيتي';

  @override
  String get moduleJam3eteDescription =>
      'أدِر مجموعات الادخار والمساهمات والأعضاء ودورات الاستلام.';

  @override
  String get moduleRentals => 'الإيجارات';

  @override
  String get moduleRentalsDescription =>
      'أدِر العقود وجداول الإيجار والدفعات والالتزامات العقارية.';

  @override
  String get homeWelcome => 'مرحبًا';

  @override
  String get homeWhatToManage => 'ماذا تودّ أن تدير اليوم؟';

  @override
  String get homeGoodMorning => 'صباح الخير';

  @override
  String get homeGoodAfternoon => 'مساء الخير';

  @override
  String get homeGoodEvening => 'مساء الخير';

  @override
  String get homeSummaryUnavailableMessage =>
      'معلومات الملخص غير متاحة. لا يزال بإمكانك فتح أيٍّ من الوحدتين.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String openItem(Object title) {
    return 'فتح ⁨$title⁩';
  }

  @override
  String get back => 'رجوع';

  @override
  String get darraLogo => 'شعار DARRA';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get openProfile => 'فتح الملف الشخصي';

  @override
  String get home => 'الرئيسية';

  @override
  String get publicJam3ete => 'الجمعيات العامة';

  @override
  String get joinByCode => 'الانضمام برمز';

  @override
  String get createJam3ete => 'إنشاء جمعية';

  @override
  String get invitations => 'الدعوات';

  @override
  String get reviewJoinRequest => 'مراجعة طلب الانضمام';

  @override
  String get manageJam3ete => 'إدارة الجمعية';

  @override
  String get jam3eteDetails => 'تفاصيل الجمعية';

  @override
  String get createContract => 'إنشاء عقد';

  @override
  String get reviewContract => 'مراجعة العقد';

  @override
  String get contractSaved => 'تم حفظ العقد';

  @override
  String get tenantVerification => 'التحقق من المستأجر';

  @override
  String get requestTermination => 'طلب الإنهاء';

  @override
  String get reviewTermination => 'مراجعة الإنهاء';

  @override
  String get contractDetails => 'تفاصيل العقد';

  @override
  String get unifiedWallet => 'المحفظة الموحّدة';

  @override
  String get allTransactions => 'جميع المعاملات';

  @override
  String get transactionDetails => 'تفاصيل المعاملة';

  @override
  String get paymentDetails => 'تفاصيل الدفعة';

  @override
  String get mockPaymentCard => 'بطاقة الدفع التجريبية';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get wallet => 'المحفظة';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get forgotPasswordIntro =>
      'أدخل البريد الإلكتروني أو رقم الهاتف المرتبط بحسابك لمتابعة استعادة كلمة المرور.';

  @override
  String get emailOrMobileLabel => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get emailOrMobileHint => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get forgotPasswordIdentifierHelper =>
      'أدخل البريد الإلكتروني أو رقم الهاتف المرتبط بحسابك.';

  @override
  String get continuing => 'جارٍ المتابعة...';

  @override
  String get continueAction => 'متابعة';

  @override
  String get forgotPasswordPrivacyNote =>
      'حفاظًا على الخصوصية، لا يؤكد DARRA ما إذا كان البريد الإلكتروني أو رقم الهاتف مسجّلًا.';

  @override
  String get rememberedIt => 'تذكّرتها؟';

  @override
  String get forgotPasswordTrainingNotice =>
      'وضع التدريب — لا يتم إرسال بريد إلكتروني أو رسائل نصية حقيقية.';

  @override
  String get loginInvalidCredentials =>
      'البريد الإلكتروني/رقم الهاتف أو كلمة المرور غير صحيحة.';

  @override
  String get loginInactiveAccount =>
      'هذا الحساب غير نشط. تواصل مع مسؤول التدريب.';

  @override
  String get validationEnterEmailOrMobile =>
      'أدخل بريدك الإلكتروني أو رقم هاتفك.';

  @override
  String get validationEnterPassword => 'أدخل كلمة المرور.';

  @override
  String validationPasswordMinLength(Object minLength) {
    return 'يجب ألا تقل كلمة المرور عن ⁨$minLength⁩ أحرف.';
  }

  @override
  String get loginWelcomeBack => 'مرحبًا بعودتك';

  @override
  String get loginIdentifierHint => 'أدخل بريدك الإلكتروني أو رقم هاتفك';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get rememberMe => 'تذكّرني';

  @override
  String get forgotPasswordQuestion => 'نسيت كلمة المرور؟';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get noAccountQuestion => 'ليس لديك حساب؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get loginTrainingNotice =>
      'وضع التدريب: جميع البيانات والأنشطة محاكاة.';

  @override
  String get registerGeneralError =>
      'تعذّر إنشاء حسابك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get cardHolderPlaceholder => 'حامل البطاقة';

  @override
  String get validationEnterFullName => 'أدخل اسمك الكامل.';

  @override
  String get validationFullNameLength =>
      'يجب أن يتراوح الاسم الكامل بين 2 و100 حرف.';

  @override
  String get validationChooseUsername => 'اختر اسم مستخدم.';

  @override
  String get validationUsernameFormat =>
      'استخدم من 3 إلى 30 حرفًا أو رقمًا أو نقطة أو شرطة سفلية.';

  @override
  String get validationEnterMobile => 'أدخل رقم هاتفك.';

  @override
  String get validationInvalidMobile => 'أدخل رقم هاتف صالحًا.';

  @override
  String get validationEnterEmail => 'أدخل بريدك الإلكتروني.';

  @override
  String get validationInvalidEmail => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String validationPasswordMaxLength(Object maxLength) {
    return 'يجب ألا تتجاوز كلمة المرور ⁨$maxLength⁩ حرفًا.';
  }

  @override
  String get validationPasswordLetterNumber =>
      'يجب أن تحتوي كلمة المرور على حرف واحد ورقم واحد على الأقل.';

  @override
  String get validationConfirmPassword => 'أكّد كلمة المرور.';

  @override
  String get validationPasswordsMustMatch => 'يجب أن تتطابق كلمتا المرور.';

  @override
  String get registerUsernameInUse => 'اسم المستخدم هذا مستخدم بالفعل.';

  @override
  String get registerEmailInUse => 'البريد الإلكتروني هذا مستخدم بالفعل.';

  @override
  String get registerMobileInUse => 'رقم الهاتف هذا مستخدم بالفعل.';

  @override
  String get registerAccountExists =>
      'يوجد حساب بالفعل يستخدم أحد المعرّفات المُدخلة.';

  @override
  String get registerTermsMustBeAccepted =>
      'يجب الموافقة على الشروط والأحكام الحالية.';

  @override
  String get registerDiscardTitle => 'تجاهل التسجيل؟';

  @override
  String get registerDiscardMessage => 'هل تريد تجاهل المعلومات التي أدخلتها؟';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get discard => 'تجاهل';

  @override
  String get registerMustAcceptTerms => 'يجب الموافقة على الشروط والأحكام.';

  @override
  String get registerJoinCommunity => 'انضم إلى مجتمع DARRA اليوم';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get fullNameHint => 'مثال: أحمد الزعبي';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get mobileNumberLabel => 'رقم الهاتف';

  @override
  String get emailAddressLabel => 'البريد الإلكتروني';

  @override
  String get registerPasswordHelper =>
      'استخدم من 8 إلى 72 حرفًا، على أن تتضمن حرفًا واحدًا ورقمًا واحدًا على الأقل.';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get confirmPasswordHint => 'أكّد كلمة المرور';

  @override
  String get registerMockCardNotice =>
      'يتم إنشاء بطاقة تجريبية اصطناعية تلقائيًا بعد إنشاء الحساب. لا يتم جمع أي بيانات بطاقة حقيقية هنا.';

  @override
  String get registerAgreePrefix => 'أوافق على ';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get registerAgreeAnd => 'و';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get demoMockPaymentData => 'بيانات دفع تجريبية / وهمية';

  @override
  String get cardNumberLabel => 'رقم البطاقة';

  @override
  String get expiryLabel => 'تاريخ الانتهاء';

  @override
  String get validationConfirmNewPassword => 'أكّد كلمة المرور الجديدة.';

  @override
  String get resetPasswordTitle => 'تعيين كلمة مرور جديدة';

  @override
  String get resetPasswordIntro =>
      'أنشئ كلمة مرور جديدة لحسابك التدريبي في DARRA.';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get newPasswordHint => 'أدخل كلمة مرور جديدة';

  @override
  String get confirmNewPasswordLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get confirmNewPasswordHint => 'أعد إدخال كلمة المرور الجديدة';

  @override
  String get updating => 'جارٍ التحديث...';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get resetPasswordTrainingNotice =>
      'مسار استعادة تدريبي — تنطبق استعادة كلمة المرور على حسابات DARRA التدريبية فقط.';

  @override
  String passwordRuleMinLength(Object minLength) {
    return '$minLength أحرف على الأقل';
  }

  @override
  String get passwordRuleLetter => 'تحتوي على حرف واحد على الأقل';

  @override
  String get passwordRuleNumber => 'تحتوي على رقم واحد على الأقل';

  @override
  String get passwordRequirements => 'متطلبات كلمة المرور';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get returnToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get loggingOut => 'جارٍ تسجيل الخروج...';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج من DARRA؟';

  @override
  String get logoutConfirmMessage =>
      'ستعود إلى شاشة تسجيل الدخول. لن تتأثر أي بيانات حساب أو بيانات مالية حقيقية في هذا الإصدار التدريبي.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get legalEffectiveDate => '4 آب 2026';

  @override
  String get legalAboutTitle => '1. حول DARRA';

  @override
  String get legalAboutP1 =>
      'تحكم هذه الشروط والأحكام استخدام DARRA، وهو تطبيق تدريبي لمحاكاة أنشطة الجمعيات وتتبّع دفعات الإيجار.';

  @override
  String get legalAboutP2 =>
      'DARRA منصة تدريبية لتسجيل القيود وإدارة سير العمل. وهو ليس بنكًا أو معالج مدفوعات أو مؤسسة مالية مرخّصة أو خدمة توقيع إلكتروني قانونية.';

  @override
  String get legalTrainingTitle => '2. نطاق التدريب والأنشطة المحاكاة';

  @override
  String get legalTrainingP1 =>
      'جميع المستخدمين والأرصدة والبطاقات والدفعات والاقتطاعات والإيداعات والتحويلات والجمعيات والعقارات والعقود في هذا الإصدار اصطناعية أو محاكاة.';

  @override
  String get legalTrainingP2 =>
      'لا تتم معالجة أي أموال حقيقية، ولا تُنجز أي معاملة مالية حقيقية عبر DARRA.';

  @override
  String get legalTrainingB1 =>
      'لا تُدخل معلومات بطاقة دفع أو معلومات مصرفية حقيقية.';

  @override
  String get legalTrainingB2 =>
      'لا تُدخل رقم PIN أو CVV أو CVC أو رمز أمان حقيقيًا.';

  @override
  String get legalTrainingB3 =>
      'لا تتعامل مع الأرصدة المحاكاة على أنها أموال حقيقية.';

  @override
  String get legalResponsibilitiesTitle => '3. مسؤوليات المستخدم';

  @override
  String get legalResponsibilitiesP1 =>
      'أنت مسؤول عن الحفاظ على سرية بيانات اعتماد حسابك، وعن استخدام التطبيق التدريبي فقط لأغراض التعلّم والعرض المقصودة.';

  @override
  String get legalResponsibilitiesB1 => 'قدّم معلومات تدريبية مناسبة.';

  @override
  String get legalResponsibilitiesB2 =>
      'استخدم فقط الحسابات والسجلات المصرّح لك بالوصول إليها.';

  @override
  String get legalResponsibilitiesB3 =>
      'تواصل باحترام مع مستخدمي التدريب الآخرين.';

  @override
  String get legalResponsibilitiesB4 =>
      'أبلغ مسؤول التدريب عن أي سلوك غير متوقع.';

  @override
  String get legalJam3eteTitle => '4. جمعيتي';

  @override
  String get legalJam3eteP1 =>
      'تحاكي ميزات جمعيتي جمعيات الادخار الدوّارة. العضويات والحصص ودورات الاستلام والمساهمات والاقتطاعات والتحويلات هي سجلات تدريبية فقط.';

  @override
  String get legalJam3eteP2 =>
      'تتبع حالات الانضمام والموافقة والانسحاب والدفع مسارات العمل التدريبية المعتمدة في DARRA، ولا تُنشئ أي التزامات مالية حقيقية.';

  @override
  String get legalRentalsTitle => '5. الإيجارات';

  @override
  String get legalRentalsP1 =>
      'تحاكي وحدة الإيجارات إنشاء العقود والموافقة عليها وجداول الدفع وتتبّع الدفعات.';

  @override
  String get legalRentalsP2 =>
      'لا يحلّ العقد أو الموافقة المسجّلة في هذا التطبيق التدريبي محلّ عقد إيجار موقّع قانونيًا، ولا تتم معالجة دفعات إيجار حقيقية.';

  @override
  String get legalWalletTitle => '6. المحفظة وبطاقة الدفع التجريبيتان';

  @override
  String get legalWalletP1 =>
      'محفظة DARRA وبطاقة الدفع ميزات محاكاة. الأرصدة وأرقام البطاقات والاقتطاعات والإيداعات والتحويلات المعروضة ليس لها أي قيمة مالية حقيقية.';

  @override
  String get legalWalletP2 =>
      'يجب ألا يطلب DARRA أو يخزّن أبدًا رمز أمان بطاقة حقيقيًا أو رقم PIN أو CVV أو CVC.';

  @override
  String get legalPrivacyTitle => '7. الخصوصية واستخدام البيانات';

  @override
  String get legalPrivacyP1 =>
      'قد تتضمن معلومات الملف الشخصي التدريبي اسمك المعروض واسم المستخدم ورقم الهاتف والبريد الإلكتروني وبيانات النشاط الوصفية اللازمة لعرض مسارات عمل DARRA.';

  @override
  String get legalPrivacyP2 =>
      'تُستخدم هذه المعلومات لتشغيل التجربة التدريبية واختبارها. ويجب ألا يُستخدم الإصدار التدريبي لتخزين بيانات مصرفية حقيقية حساسة أو بيانات أمان الهوية.';

  @override
  String get legalPrivacyP3 =>
      'تتطلب التزامات الخصوصية والاحتفاظ بالبيانات والأمان والامتثال في بيئة الإنتاج موافقة منفصلة قبل أي نشر للإنتاج.';

  @override
  String get legalAccessTitle => '8. الوصول إلى الحساب';

  @override
  String get legalAccessP1 =>
      'قد يُقيَّد الوصول عندما يكون الحساب غير نشط، أو تنتهي صلاحية الجلسة، أو لا يملك المستخدم إذنًا بفتح سجل معيّن.';

  @override
  String get legalAccessP2 =>
      'يجب ألا تحاول الوصول إلى المعلومات التدريبية المحمية لمستخدم آخر دون تصريح.';

  @override
  String get legalAcceptanceTitle => '9. الموافقة والتغييرات المستقبلية';

  @override
  String get legalAcceptanceP1 =>
      'باختيارك «أوافق وأتابع»، فإنك تؤكد أنك قرأت الإصدار الحالي من هذه الشروط والأحكام التدريبية ووافقت عليه.';

  @override
  String get legalAcceptanceP2 =>
      'يسجّل DARRA إصدار الشروط المقبولة ووقت الموافقة لمسارات عمل الحسابات المصادق عليها.';

  @override
  String get legalAcceptanceP3 =>
      'قد يتطلب تحديث جوهري لاحق أن تراجع إصدارًا جديدًا وتوافق عليه قبل متابعة استخدام DARRA.';

  @override
  String get termsSaveAcceptanceFailed =>
      'تعذّر حفظ موافقتك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get termsAccepted => 'تمت الموافقة على الشروط والأحكام.';

  @override
  String get termsCouldNotVerify =>
      'تعذّر التحقق من الشروط والأحكام الحالية. يرجى المحاولة لاحقًا.';

  @override
  String get termsDeclineTitle => 'رفض الشروط والأحكام؟';

  @override
  String get termsDeclineRegisterMessage =>
      'لا يمكنك إنشاء حساب دون الموافقة على الشروط والأحكام.';

  @override
  String get termsDeclineContinueMessage =>
      'لا يمكنك المتابعة دون الموافقة على الشروط والأحكام.';

  @override
  String get keepReading => 'متابعة القراءة';

  @override
  String get decline => 'رفض';

  @override
  String termsVersionEffective(Object version, Object date) {
    return 'الإصدار ⁨$version⁩ • ساري المفعول من ⁨$date⁩';
  }

  @override
  String get termsTrainingScopeNote =>
      'هذه شروط ضمن نطاق التدريب، ولا تُغني عن المراجعة القانونية للإنتاج.';

  @override
  String get trainingEnvironment => 'بيئة تدريبية';

  @override
  String get termsSimulatedNotice =>
      'جميع البيانات والأنشطة المالية محاكاة. لا تتم معالجة أي أموال حقيقية.';

  @override
  String get done => 'تم';

  @override
  String get acceptAndContinue => 'أوافق وأتابع';

  @override
  String get errorSessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get editProfileNotAllowed => 'غير مسموح لك بتعديل هذا الملف الشخصي.';

  @override
  String get usernameInUse => 'اسم المستخدم هذا مستخدم بالفعل.';

  @override
  String get editProfileCheckInfo =>
      'تحقّق من معلومات الملف الشخصي وحاول مرة أخرى.';

  @override
  String get editProfileSaveConnection =>
      'تعذّر حفظ ملفك الشخصي. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get editProfileSaveUnavailable =>
      'تعذّر على DARRA حفظ ملفك الشخصي الآن.';

  @override
  String get editProfileSaveUnknown => 'حدث خطأ أثناء حفظ ملفك الشخصي.';

  @override
  String get profileNoAccess => 'ليس لديك صلاحية الوصول إلى هذا الملف الشخصي.';

  @override
  String get profileTemporarilyUnavailable =>
      'معلومات الملف الشخصي غير متاحة مؤقتًا.';

  @override
  String get profileCouldNotVerify => 'تعذّر التحقق من معلومات الملف الشخصي.';

  @override
  String get profileLoadUnavailable =>
      'تعذّر على DARRA تحميل ملفك الشخصي الآن.';

  @override
  String get profileLoadUnknown => 'حدث خطأ أثناء تحميل ملفك الشخصي.';

  @override
  String get settingsNotAllowed => 'غير مسموح لك بفتح إعدادات الحساب.';

  @override
  String get settingsLoadConnection =>
      'تعذّر تحميل إعداداتك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get settingsTemporarilyUnavailable =>
      'إعدادات حسابك غير متاحة مؤقتًا.';

  @override
  String get settingsCouldNotVerify => 'تعذّر التحقق من إعدادات حسابك.';

  @override
  String get settingsUpdateUnavailable =>
      'تعذّر على DARRA تحديث إعداداتك الآن.';

  @override
  String get settingsUnknown => 'حدث خطأ في إعدادات حسابك.';

  @override
  String get validationFullNameMin => 'يجب ألا يقل الاسم الكامل عن حرفين.';

  @override
  String get validationFullNameMax80 => 'يجب ألا يتجاوز الاسم الكامل 80 حرفًا.';

  @override
  String get validationEnterUsername => 'أدخل اسم مستخدم.';

  @override
  String get validationUsernameMin => 'يجب ألا يقل اسم المستخدم عن 3 أحرف.';

  @override
  String get validationUsernameMax => 'يجب ألا يتجاوز اسم المستخدم 30 حرفًا.';

  @override
  String get validationUsernameChars =>
      'استخدم الأحرف والأرقام والنقاط والشرطات السفلية فقط.';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح.';

  @override
  String get discardChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get editProfileDiscardMessage =>
      'ستفقد التغييرات غير المحفوظة على ملفك الشخصي.';

  @override
  String get fullNameInputHint => 'أدخل اسمك الكامل';

  @override
  String get fullNameHelper => 'يظهر في جميع أنحاء حسابك في DARRA.';

  @override
  String get usernameHelper =>
      'من 3 إلى 30 حرفًا. أحرف وأرقام ونقاط وشرطات سفلية.';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get editProfileTrainingNotice =>
      'وضع التدريب — تغييرات الملف الشخصي محاكاة ولا تُحدّث حسابًا حقيقيًا.';

  @override
  String get yourName => 'اسمك';

  @override
  String get editProfileIdentifiersNote =>
      'البريد الإلكتروني ورقم الهاتف معرّفات لتسجيل الدخول ولا يمكن تعديلها في هذا الإصدار التدريبي.';

  @override
  String get sessionRequired => 'الجلسة مطلوبة';

  @override
  String get couldNotLoadProfile => 'تعذّر تحميل الملف الشخصي';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get backToProfile => 'العودة إلى الملف الشخصي';

  @override
  String get profileEditingUnavailable => 'تعديل الملف الشخصي غير متاح';

  @override
  String get profileTrainingNotice =>
      'وضع التدريب — بيانات الملف الشخصي والمحفظة والأنشطة محاكاة.';

  @override
  String profileAvatarLabel(Object name) {
    return 'الصورة الرمزية للملف الشخصي لـ ⁨$name⁩';
  }

  @override
  String get contracts => 'العقود';

  @override
  String get manageMockPaymentCard => 'إدارة بطاقة الدفع التجريبية';

  @override
  String get profileUnavailable => 'الملف الشخصي غير متاح';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get settingsPreferences => 'التفضيلات';

  @override
  String get settingsLegal => 'الشؤون القانونية';

  @override
  String get settingsReviewTerms => 'راجع شروط DARRA التدريبية';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get notificationPreferenceUpdated => 'تم تحديث تفضيل الإشعارات.';

  @override
  String get inAppNotifications => 'الإشعارات داخل التطبيق';

  @override
  String get inAppNotificationsControl =>
      'تحكّم في الإشعارات المستقبلية داخل التطبيق من DARRA.';

  @override
  String get inAppNotificationsManaged =>
      'يُدار هذا التفضيل وفق صلاحيات حسابك.';

  @override
  String get settingsTrainingNotice =>
      'إصدار DARRA التدريبي — بيانات محاكاة فقط. تؤثر إعدادات الإشعارات على التجربة التدريبية فقط.';

  @override
  String get dismiss => 'إغلاق';

  @override
  String get settingsUnavailable => 'الإعدادات غير متاحة';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ إشعار غير مقروء',
      many: '⁨$count⁩ إشعارًا غير مقروء',
      few: '⁨$count⁩ إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار واحد غير مقروء',
      zero: 'لا توجد إشعارات غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String dateMonthDayYear(Object month, Object day, Object year) {
    return '$day ⁨$month⁩ ⁨$year⁩';
  }

  @override
  String dateMonthDay(Object month, Object day) {
    return '$day ⁨$month⁩';
  }

  @override
  String dateMonthYear(Object month, Object year) {
    return '$month ⁨$year⁩';
  }

  @override
  String dateDayMonthYear(Object day, Object month, Object year) {
    return '$day ⁨$month⁩ ⁨$year⁩';
  }

  @override
  String get notificationModuleSystem => 'النظام';

  @override
  String get filterAll => 'الكل';

  @override
  String get notificationsNoAccess =>
      'ليس لديك صلاحية الوصول إلى هذه الإشعارات.';

  @override
  String get notificationsTemporarilyUnavailable =>
      'الإشعارات غير متاحة مؤقتًا.';

  @override
  String get notificationsLoadConnection =>
      'تعذّر تحميل الإشعارات. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get notificationsCouldNotVerify =>
      'تعذّر التحقق من معلومات الإشعارات.';

  @override
  String get notificationsCouldNotLoadNow => 'تعذّر تحميل الإشعارات الآن.';

  @override
  String get notificationsLoadUnknown => 'حدث خطأ أثناء تحميل الإشعارات.';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get loadMore => 'تحميل المزيد';

  @override
  String get notificationsAllMarkedRead => 'تم تعليم جميع الإشعارات كمقروءة.';

  @override
  String get notificationTargetUnavailable => 'لم تعد وجهة هذا الإشعار متاحة.';

  @override
  String get stayUpdated => 'ابقَ على اطّلاع';

  @override
  String get inbox => 'صندوق الوارد';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get targetUnavailable => 'الوجهة غير متاحة';

  @override
  String get notificationsEmptyTitle => 'ليس لديك إشعارات.';

  @override
  String get notificationsEmptyAll =>
      'عُد لاحقًا للاطلاع على التحديثات من جمعيتي والإيجارات والمحفظة.';

  @override
  String notificationsEmptyFilter(Object module) {
    return 'لا توجد إشعارات ⁨$module⁩ لعرضها.';
  }

  @override
  String get accessRestricted => 'الوصول مقيّد';

  @override
  String get connectionProblem => 'مشكلة في الاتصال';

  @override
  String get notificationsUnavailable => 'الإشعارات غير متاحة';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get now => 'الآن';

  @override
  String minutesAgo(Object minutes) {
    return 'قبل ⁨$minutes⁩ د';
  }

  @override
  String hoursAgo(Object hours) {
    return 'قبل ⁨$hours⁩ س';
  }

  @override
  String get timeAm => 'ص';

  @override
  String get timePm => 'م';

  @override
  String areaSquareMeters(Object value) {
    return '$value م²';
  }

  @override
  String dateWithTime(Object date, Object time) {
    return '$date • ⁨$time⁩';
  }

  @override
  String get mockCardNotAllowed => 'غير مسموح لك بإدارة بطاقة دفع تجريبية.';

  @override
  String get mockCardAlreadyExists => 'توجد بطاقة تجريبية بالفعل.';

  @override
  String get mockCardAlreadyRemoved => 'تمت إزالة البطاقة التجريبية بالفعل.';

  @override
  String get mockCardLoadConnection =>
      'تعذّر تحميل البطاقة التجريبية. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get mockCardTemporarilyUnavailable =>
      'معلومات بطاقة الدفع التجريبية غير متاحة مؤقتًا.';

  @override
  String get mockCardCouldNotVerify =>
      'تعذّر التحقق من معلومات بطاقة الدفع التجريبية.';

  @override
  String get mockCardUpdateUnavailable =>
      'تعذّر على DARRA تحديث البطاقة التجريبية الآن.';

  @override
  String get mockCardUnknown => 'حدث خطأ في بطاقة الدفع التجريبية.';

  @override
  String get walletDirectionAdded => 'مُضاف';

  @override
  String get walletDirectionDeducted => 'مُقتطع';

  @override
  String get walletTypeRentalReceived => 'إيجار مُستلم';

  @override
  String get walletTypeRentalPaid => 'إيجار مدفوع';

  @override
  String get walletTypeJam3etePayout => 'صرف من الجمعية';

  @override
  String get walletTypeJam3eteContribution => 'مساهمة في الجمعية';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusFailed => 'فشلت';

  @override
  String get walletNoPermission => 'ليس لديك إذن لعرض هذه المحفظة.';

  @override
  String get walletTemporarilyUnavailable =>
      'معلومات المحفظة غير متاحة مؤقتًا.';

  @override
  String get errorUnableToConnect =>
      'تعذّر الاتصال. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get walletCouldNotVerify => 'تعذّر التحقق من معلومات المحفظة.';

  @override
  String get walletCouldNotLoadNow => 'تعذّر تحميل معلومات المحفظة الآن.';

  @override
  String get walletLoadUnknown => 'حدث خطأ أثناء تحميل المحفظة.';

  @override
  String get paymentStatusScheduled => 'مجدولة';

  @override
  String get paymentStatusDue => 'مستحقة';

  @override
  String get paymentStatusProcessing => 'قيد المعالجة';

  @override
  String get paymentStatusPaid => 'مدفوعة';

  @override
  String get paymentStatusRetrying => 'قيد إعادة المحاولة';

  @override
  String get paymentStatusOverdue => 'متأخرة';

  @override
  String get paymentNoAccess => 'ليس لديك صلاحية الوصول إلى هذه الدفعة.';

  @override
  String get paymentNotFound => 'تعذّر العثور على هذه الدفعة.';

  @override
  String get paymentTemporarilyUnavailable => 'هذه الدفعة غير متاحة مؤقتًا.';

  @override
  String get paymentCouldNotVerify => 'تعذّر التحقق من معلومات الدفعة.';

  @override
  String get paymentCouldNotLoadNow => 'تعذّر تحميل معلومات الدفعة الآن.';

  @override
  String get paymentLoadUnknown => 'حدث خطأ أثناء تحميل هذه الدفعة.';

  @override
  String get transactionNoAccess => 'ليس لديك صلاحية الوصول إلى هذه المعاملة.';

  @override
  String get transactionNotFound => 'تعذّر العثور على هذه المعاملة.';

  @override
  String get transactionTemporarilyUnavailable =>
      'هذه المعاملة غير متاحة مؤقتًا.';

  @override
  String get transactionCouldNotVerify => 'تعذّر التحقق من معلومات المعاملة.';

  @override
  String get transactionCouldNotLoadNow => 'تعذّر تحميل معلومات المعاملة الآن.';

  @override
  String get transactionLoadUnknown => 'حدث خطأ أثناء تحميل هذه المعاملة.';

  @override
  String get filterAllModules => 'جميع الوحدات';

  @override
  String get filterAllDirections => 'جميع الاتجاهات';

  @override
  String get filterAllStatuses => 'جميع الحالات';

  @override
  String get weekdayMonday => 'الاثنين';

  @override
  String get weekdayTuesday => 'الثلاثاء';

  @override
  String get weekdayWednesday => 'الأربعاء';

  @override
  String get weekdayThursday => 'الخميس';

  @override
  String get weekdayFriday => 'الجمعة';

  @override
  String get weekdaySaturday => 'السبت';

  @override
  String get weekdaySunday => 'الأحد';

  @override
  String get mockCardCreated => 'تم إنشاء البطاقة التجريبية.';

  @override
  String get removeMockCardTitle => 'إزالة البطاقة التجريبية؟';

  @override
  String get removeMockCardMessage =>
      'يؤدي هذا إلى إزالة وسيلة الدفع التجريبية من حسابك. لن تتأثر الدفعات والمعاملات المحاكاة السابقة.';

  @override
  String get remove => 'إزالة';

  @override
  String get mockCardRemoved => 'تمت إزالة البطاقة التجريبية.';

  @override
  String get trainingPaymentMethod => 'وسيلة دفع تدريبية';

  @override
  String get mockCardUsageNote =>
      'تُستخدم هذه البطاقة فقط في مسارات الدفع المحاكاة في DARRA.';

  @override
  String get removing => 'جارٍ الإزالة...';

  @override
  String get removeMockCard => 'إزالة البطاقة التجريبية';

  @override
  String mockCardSemanticLabel(Object last4) {
    return 'بطاقة دفع تجريبية تدريبية من DARRA تنتهي بـ ⁨$last4⁩';
  }

  @override
  String get trainingDemoCard => 'بطاقة تدريبية / تجريبية';

  @override
  String get cardStatus => 'حالة البطاقة';

  @override
  String get cardStatusActive => 'نشطة';

  @override
  String get cardType => 'نوع البطاقة';

  @override
  String get cardTypeDarraDemo => 'DARRA تجريبية';

  @override
  String get cardHolder => 'حامل البطاقة';

  @override
  String get endingIn => 'تنتهي بـ';

  @override
  String get noMockCard => 'لا توجد بطاقة تجريبية';

  @override
  String get noMockCardMessage =>
      'أنشئ بطاقة دفع تجريبية لاستخدامها في تجارب الدفع المحاكاة في DARRA.';

  @override
  String get creating => 'جارٍ الإنشاء...';

  @override
  String get createMockCard => 'إنشاء بطاقة تجريبية';

  @override
  String get noRealBankingRequired =>
      'لا يلزم إدخال أي معلومات مصرفية أو معلومات بطاقة حقيقية.';

  @override
  String get mockCardDisclaimer =>
      'هذه بطاقة تدريبية من DARRA. لا تحتوي على رقم بطاقة حقيقي أو CVV أو حساب مصرفي أو بيانات اعتماد دفع.';

  @override
  String get mockCardUnavailable => 'البطاقة التجريبية غير متاحة';

  @override
  String get totalBalance => 'الرصيد الإجمالي';

  @override
  String get manageMockCard => 'إدارة البطاقة التجريبية';

  @override
  String get simulatedWallet => 'محفظة محاكاة';

  @override
  String get totalAdded => 'إجمالي المُضاف';

  @override
  String get totalDeducted => 'إجمالي المُقتطع';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get jam3etePayouts => 'مبالغ الصرف من الجمعيات';

  @override
  String get jam3eteContributions => 'المساهمات في الجمعيات';

  @override
  String get recentActivity => 'النشاط الأخير';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get noWalletActivity => 'لا يوجد نشاط في المحفظة بعد';

  @override
  String get noWalletActivityMessage =>
      'ستظهر هنا معاملات الجمعيات والإيجارات المحاكاة.';

  @override
  String get walletTrainingNotice =>
      'وضع التدريب: أرصدة المحفظة والدفعات والمعاملات محاكاة. لا يتم تخزين أو تحويل أي أموال حقيقية.';

  @override
  String get signInUpper => 'تسجيل الدخول';

  @override
  String get tryAgainUpper => 'حاول مرة أخرى';

  @override
  String get backToHomeUpper => 'العودة إلى الرئيسية';

  @override
  String get walletUnavailable => 'المحفظة غير متاحة';

  @override
  String get temporarilyUnavailable => 'غير متاح مؤقتًا';

  @override
  String get walletCouldNotBeVerified => 'تعذّر التحقق من المحفظة';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get viewJam3eteDetailsUpper => 'عرض تفاصيل الجمعية';

  @override
  String get viewRentalContractUpper => 'عرض عقد الإيجار';

  @override
  String get viewTransactionDetailsUpper => 'عرض تفاصيل المعاملة';

  @override
  String get backToWalletUpper => 'العودة إلى المحفظة';

  @override
  String get paymentTrainingNotice =>
      'لم تتم معالجة أي أموال حقيقية. سجل الدفعة هذا لأغراض التدريب فقط.';

  @override
  String get paymentNumber => 'رقم الدفعة';

  @override
  String get dueDate => 'تاريخ الاستحقاق';

  @override
  String get sourceModule => 'الوحدة المصدر';

  @override
  String get paidAt => 'تاريخ الدفع';

  @override
  String get relatedTransaction => 'المعاملة المرتبطة';

  @override
  String get coveredPeriod => 'الفترة المشمولة';

  @override
  String get jam3eteCycle => 'دورة الجمعية';

  @override
  String cycleAndShare(Object cycle, Object share) {
    return 'الدورة ⁨$cycle⁩ • الحصة ⁨$share⁩';
  }

  @override
  String get relatedTo => 'مرتبط بـ';

  @override
  String get sourceDetailsUnavailable => 'لم تعد تفاصيل المصدر متاحة.';

  @override
  String get paymentId => 'معرّف الدفعة';

  @override
  String get paymentIdCopied => 'تم نسخ معرّف الدفعة.';

  @override
  String get paymentStatusTimeline => 'المخطط الزمني لحالة الدفعة';

  @override
  String get paymentNotFoundTitle => 'الدفعة غير موجودة';

  @override
  String get paymentUnavailable => 'الدفعة غير متاحة';

  @override
  String get unableToVerifyPayment => 'تعذّر التحقق من الدفعة';

  @override
  String get unableToLoadPayment => 'تعذّر تحميل الدفعة';

  @override
  String get paymentNotCompletedNotice => 'لم تكتمل هذه الدفعة المحاكاة.';

  @override
  String get paymentOverdueNotice =>
      'هذه الدفعة المحاكاة متأخرة. لم تتم إضافة أي غرامة.';

  @override
  String get viewPaymentDetailsUpper => 'عرض تفاصيل الدفعة';

  @override
  String get transactionTrainingNotice =>
      'هذه معاملة محاكاة وليست إثباتًا ماليًا.';

  @override
  String get transactionType => 'نوع المعاملة';

  @override
  String get dateAndTime => 'التاريخ والوقت';

  @override
  String get relatedPayment => 'الدفعة المرتبطة';

  @override
  String get transactionId => 'معرّف المعاملة';

  @override
  String get transactionIdCopied => 'تم نسخ معرّف المعاملة.';

  @override
  String get transactionNotFoundTitle => 'المعاملة غير موجودة';

  @override
  String get transactionUnavailable => 'المعاملة غير متاحة';

  @override
  String get unableToVerifyTransaction => 'تعذّر التحقق من المعاملة';

  @override
  String get unableToLoadTransaction => 'تعذّر تحميل المعاملة';

  @override
  String get filterTransactions => 'تصفية المعاملات';

  @override
  String clearAllWithCount(Object count) {
    return 'مسح الكل (⁨$count⁩)';
  }

  @override
  String get clearAllUpper => 'مسح الكل';

  @override
  String get allJam3ete => 'جميع الجمعيات';

  @override
  String get allContracts => 'جميع العقود';

  @override
  String get allSources => 'جميع المصادر';

  @override
  String get filterByJam3ete => 'التصفية حسب الجمعية';

  @override
  String get filterByRentalContract => 'التصفية حسب عقد الإيجار';

  @override
  String get endOfTransactions => 'لقد وصلت إلى نهاية معاملاتك.';

  @override
  String get loadMoreUpper => 'تحميل المزيد';

  @override
  String get noTransactionsMatchFilters =>
      'لا توجد معاملات مطابقة لعوامل التصفية هذه';

  @override
  String get noTransactionsFound => 'لم يتم العثور على معاملات';

  @override
  String get adjustFiltersMessage =>
      'عدّل عوامل التصفية أو امسحها لعرض نشاط آخر في المحفظة المحاكاة.';

  @override
  String get transactionsEmptyMessage =>
      'سيظهر هنا نشاطك المحاكى في الجمعيات والإيجارات.';

  @override
  String get clearFiltersUpper => 'مسح عوامل التصفية';

  @override
  String get transactionsUnavailable => 'المعاملات غير متاحة';

  @override
  String get transactionsTrainingNotice =>
      'وضع التدريب: معاملات المحفظة ومبالغها محاكاة. لا يتم تخزين أو تحويل أي أموال حقيقية.';

  @override
  String get filterModule => 'الوحدة';

  @override
  String get filterDirection => 'الاتجاه';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterByDateUpper => 'التصفية حسب التاريخ';

  @override
  String get fromDateAfterToDate =>
      'لا يمكن أن يكون تاريخ «من» بعد تاريخ «إلى».';

  @override
  String get dateRange => 'نطاق التاريخ';

  @override
  String fromDate(Object date) {
    return 'من ⁨$date⁩';
  }

  @override
  String untilDate(Object date) {
    return 'حتى ⁨$date⁩';
  }

  @override
  String todayWithDate(Object date) {
    return 'اليوم، ⁨$date⁩';
  }

  @override
  String yesterdayWithDate(Object date) {
    return 'أمس، ⁨$date⁩';
  }

  @override
  String weekdayWithDate(Object weekday, Object date) {
    return '$weekday، ⁨$date⁩';
  }

  @override
  String sharesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ حصة',
      many: '⁨$count⁩ حصة',
      few: '⁨$count⁩ حصص',
      two: 'حصتان',
      one: 'حصة واحدة',
      zero: 'لا توجد حصص',
    );
    return '$_temp0';
  }

  @override
  String memberSharesUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديث حصص العضو إلى ⁨$count⁩ حصة.',
      few: 'تم تحديث حصص العضو إلى ⁨$count⁩ حصص.',
      two: 'تم تحديث حصص العضو إلى حصتين.',
      one: 'تم تحديث حصص العضو إلى حصة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get pendingApproval => 'بانتظار الموافقة';

  @override
  String get viewRequest => 'عرض الطلب';

  @override
  String get viewGroup => 'عرض المجموعة';

  @override
  String get reviewSchedule => 'مراجعة الجدول';

  @override
  String get manageGroup => 'إدارة المجموعة';

  @override
  String get viewSchedule => 'عرض الجدول';

  @override
  String get visibilityPublic => 'عامة';

  @override
  String get visibilityPrivate => 'خاصة';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusOpenForJoining => 'متاحة للانضمام';

  @override
  String get statusFull => 'مكتملة العدد';

  @override
  String get statusReadyToStart => 'جاهزة للبدء';

  @override
  String get statusActive => 'نشطة';

  @override
  String get statusSuspended => 'معلّقة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get relationshipNotJoined => 'غير منضم';

  @override
  String get relationshipRequestPending => 'الطلب قيد الانتظار';

  @override
  String get roleOwner => 'المالك';

  @override
  String get roleMember => 'عضو';

  @override
  String get relationshipInvited => 'مدعو';

  @override
  String get associationDetailsNotFound => 'تعذّر العثور على تفاصيل الجمعية.';

  @override
  String get roleRequester => 'مقدّم طلب';

  @override
  String get statusOpen => 'مفتوحة';

  @override
  String get statusReady => 'جاهزة';

  @override
  String get tabCreated => 'أنشأتها';

  @override
  String get tabJoined => 'انضممت إليها';

  @override
  String get pendingActionInvitation => 'دعوة';

  @override
  String get pendingActionJoinRequest => 'طلب انضمام';

  @override
  String get jam3eteNotFound => 'تعذّر العثور على هذه الجمعية.';

  @override
  String get invitationsOwnerOnly =>
      'يمكن لمالك الجمعية فقط الوصول إلى دعوات الأعضاء.';

  @override
  String get invitationsUnavailable => 'دعوات الأعضاء غير متاحة حاليًا.';

  @override
  String get invitationDataIncomplete =>
      'معلومات الدعوة المُرجعة غير مكتملة أو غير متسقة.';

  @override
  String get invitationTemporarilyUnavailable =>
      'معلومات الدعوات غير متاحة مؤقتًا.';

  @override
  String get invitationsLoadUnknown => 'حدث خطأ أثناء تحميل الدعوات.';

  @override
  String get invalidUsernameTitle => 'اسم مستخدم غير صالح';

  @override
  String get invalidUsernameMessage => 'أدخل اسم مستخدم صالحًا.';

  @override
  String get invalidShareCountTitle => 'عدد حصص غير صالح';

  @override
  String get invalidInvitationShareCount =>
      'أدخل عددًا صالحًا من الحصص لهذه الدعوة.';

  @override
  String get userNotFoundTitle => 'المستخدم غير موجود';

  @override
  String get userNotFoundMessage =>
      'لم يتم العثور على مستخدم في DARRA بهذا الاسم.';

  @override
  String get alreadyMemberTitle => 'عضو بالفعل';

  @override
  String get userAlreadyMember => 'هذا المستخدم عضو بالفعل في هذه الجمعية.';

  @override
  String get invitationAlreadyPendingTitle => 'الدعوة قيد الانتظار بالفعل';

  @override
  String get invitationAlreadyPendingMessage =>
      'لدى هذا المستخدم دعوة قيد الانتظار بالفعل.';

  @override
  String get notEnoughSharesTitle => 'لا توجد حصص متاحة كافية';

  @override
  String get invitationSharesExceed =>
      'عدد الحصص المطلوب يتجاوز الحصص المتاحة حاليًا.';

  @override
  String get actionNotAllowedTitle => 'الإجراء غير مسموح';

  @override
  String get noPermissionAction => 'ليس لديك إذن بتنفيذ هذا الإجراء.';

  @override
  String get invitationNotFoundTitle => 'الدعوة غير موجودة';

  @override
  String get invitationNoLongerExists => 'لم تعد هذه الدعوة موجودة.';

  @override
  String get invitationDataChangedTitle => 'تغيّرت بيانات الدعوة';

  @override
  String get invitationInfoChanged =>
      'تغيّرت معلومات الدعوة. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get invitationsReadOnlyTitle => 'الدعوات للقراءة فقط';

  @override
  String get invitationsNotAllowedStatus =>
      'لا يُسمح بدعوات جديدة في حالة الجمعية الحالية.';

  @override
  String get actionTemporarilyUnavailableTitle => 'الإجراء غير متاح مؤقتًا';

  @override
  String get invitationActionUnavailable => 'تعذّر إكمال إجراء الدعوة الآن.';

  @override
  String get unableToProcessInvitationTitle => 'تعذّرت معالجة الدعوة';

  @override
  String get invitationUnexpectedError =>
      'حدث خطأ غير متوقع أثناء معالجة هذه الدعوة.';

  @override
  String get sourcePrivateCode => 'رمز خاص';

  @override
  String get joinRequestsShareTotalsInconsistent =>
      'إجماليات حصص الجمعية غير متسقة.';

  @override
  String get joinRequestsDuplicateIds => 'تم إرجاع معرّفات طلبات انضمام مكررة.';

  @override
  String get joinRequestsInvalidData =>
      'يحتوي طلب انضمام واحد أو أكثر على بيانات غير صالحة.';

  @override
  String get joinRequestsPermissionsInconsistent =>
      'صلاحيات طلبات الانضمام غير متسقة.';

  @override
  String get joinRequestsOwnerOnly =>
      'يمكن لمالك الجمعية فقط مراجعة طلبات الانضمام.';

  @override
  String get joinRequestsManagementUnavailable =>
      'إدارة طلبات الانضمام غير متاحة حاليًا.';

  @override
  String get joinRequestsTemporarilyUnavailable =>
      'طلبات الانضمام غير متاحة مؤقتًا.';

  @override
  String get joinRequestsDataInconsistent =>
      'بيانات طلبات الانضمام غير متسقة حاليًا.';

  @override
  String get joinRequestsLoadUnknown => 'حدث خطأ أثناء تحميل طلبات الانضمام.';

  @override
  String get joinRequestInvalid => 'طلب الانضمام غير صالح.';

  @override
  String get joinRequestNotAllowed => 'غير مسموح لك بمعالجة طلب الانضمام هذا.';

  @override
  String get joinRequestNoLongerExists => 'لم يعد طلب الانضمام هذا موجودًا.';

  @override
  String get joinRequestNotEnoughShares =>
      'لا توجد حصص متاحة كافية لهذا الطلب.';

  @override
  String get joinRequestJam3eteChanged =>
      'تغيّرت الجمعية أثناء معالجة هذا الطلب. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get joinRequestChangesNotAllowed =>
      'لم تعد هذه الجمعية تسمح بتغييرات طلبات الانضمام.';

  @override
  String get requestCouldNotBeProcessed => 'تعذّرت معالجة الطلب الآن.';

  @override
  String get requestProcessingUnknown => 'حدث خطأ أثناء معالجة الطلب.';

  @override
  String get managementNotAuthorized =>
      'غير مصرّح لك بالوصول إلى منطقة إدارة هذه الجمعية.';

  @override
  String get managementActionsUnavailable =>
      'إجراءات الإدارة غير متاحة حاليًا.';

  @override
  String get managementDataUnavailable => 'بيانات الإدارة غير متاحة مؤقتًا.';

  @override
  String get managementLoadUnknown => 'حدث خطأ أثناء تحميل بيانات الإدارة.';

  @override
  String get contributionNotStarted => 'لم تبدأ';

  @override
  String get sortTurn => 'الدور';

  @override
  String get sortName => 'الاسم';

  @override
  String get sortShares => 'الحصص';

  @override
  String get unassigned => 'غير مُعيّن';

  @override
  String turnsAssignedOf(Object assigned, Object total) {
    return 'تم تعيين ⁨$assigned⁩ من ⁨$total⁩ أدوار';
  }

  @override
  String turnNumber(Object turn) {
    return 'الدور ⁨$turn⁩';
  }

  @override
  String turnsList(Object turns) {
    return 'الأدوار ⁨$turns⁩';
  }

  @override
  String get membersOwnerOnly => 'يمكن لمالك الجمعية فقط إدارة الأعضاء والحصص.';

  @override
  String get membersManagementUnavailable =>
      'إدارة الأعضاء والحصص غير متاحة حاليًا.';

  @override
  String get memberDataIncomplete =>
      'معلومات الأعضاء المُرجعة غير مكتملة أو غير متسقة.';

  @override
  String get memberTemporarilyUnavailable =>
      'معلومات الأعضاء غير متاحة مؤقتًا.';

  @override
  String get membersLoadUnknown => 'حدث خطأ أثناء تحميل الأعضاء والحصص.';

  @override
  String get invalidMemberShareCount =>
      'أدخل عددًا صالحًا من الحصص لهذا العضو.';

  @override
  String get ownerShareRequiredTitle => 'حصة المالك مطلوبة';

  @override
  String get ownerShareRequiredMessage =>
      'يجب أن يحتفظ مالك الجمعية بحصة واحدة على الأقل.';

  @override
  String get memberSharesExceedCapacity =>
      'عدد الحصص المطلوب يتجاوز السعة المتاحة.';

  @override
  String get memberDataChangedTitle => 'تغيّرت بيانات العضو';

  @override
  String get memberInfoChanged =>
      'تغيّرت معلومات العضو. حدّث الشاشة وحاول مرة أخرى.';

  @override
  String get actionCouldNotComplete =>
      'تعذّر إكمال الإجراء. يرجى المحاولة مرة أخرى.';

  @override
  String get unableToUpdateMemberTitle => 'تعذّر تحديث العضو';

  @override
  String get memberUpdateUnexpectedError =>
      'حدث خطأ غير متوقع أثناء تحديث هذا العضو.';

  @override
  String get ownerReserved => 'محجوز للمالك';

  @override
  String get assigned => 'مُعيّن';

  @override
  String get upcoming => 'قادم';

  @override
  String get current => 'الحالي';

  @override
  String assignedOf(Object assigned, Object total) {
    return 'تم تعيين ⁨$assigned⁩ من ⁨$total⁩';
  }

  @override
  String get scheduleInvalidTotalShares =>
      'يحتوي الجدول على عدد إجمالي غير صالح للحصص.';

  @override
  String get scheduleTurnCountMismatch =>
      'لا يتطابق عدد أدوار الاستلام مع إجمالي الحصص.';

  @override
  String get scheduleDuplicateTurn => 'يحتوي الجدول على دور استلام مكرر.';

  @override
  String get scheduleInvalidTurnNumber =>
      'يحتوي الجدول على رقم دور استلام غير صالح.';

  @override
  String get scheduleInvalidAssignments =>
      'تعيين واحد أو أكثر من أدوار الاستلام غير صالح.';

  @override
  String get scheduleUnknownMember => 'دور استلام معيّن لعضو غير معروف.';

  @override
  String get scheduleMemberBeyondShares =>
      'لدى أحد الأعضاء أدوار استلام أكثر من الحصص التي يملكها.';

  @override
  String get scheduleSharesExceedCapacity =>
      'حصص الأعضاء تتجاوز سعة حصص الجمعية.';

  @override
  String get scheduleOwnerMissing => 'مالك الجمعية غير موجود ضمن أعضاء الجدول.';

  @override
  String get scheduleMultipleOwners => 'يحتوي الجدول على أكثر من مالك للجمعية.';

  @override
  String get scheduleOwnerTurnMissing =>
      'دور الاستلام المحجوز للمالك غير موجود.';

  @override
  String get scheduleMultipleOwnerTurns =>
      'يحتوي الجدول على أكثر من دور محجوز للمالك.';

  @override
  String get scheduleOwnerTurnNonOwner =>
      'الدور المحجوز للمالك معيّن لعضو ليس المالك.';

  @override
  String get creationPublicDescription =>
      'تظهر في دليل الجمعيات العامة. ويظل الانضمام بحاجة إلى موافقتك.';

  @override
  String get creationPrivateDescription =>
      'مخفية عن الدليل العام. يصل إليها الأعضاء باستخدام رمز خاص أو دعوة.';

  @override
  String get validationEnterJam3eteName => 'أدخل اسم الجمعية.';

  @override
  String validationJam3eteNameMin(Object min) {
    return 'يجب أن يحتوي اسم الجمعية على ⁨$min⁩ أحرف على الأقل.';
  }

  @override
  String validationJam3eteNameMax(Object max) {
    return 'يجب ألا يتجاوز اسم الجمعية ⁨$max⁩ حرفًا.';
  }

  @override
  String get validationEnterMonthlyReceiving => 'أدخل مبلغ الاستلام الشهري.';

  @override
  String get validationMonthlyReceivingPositive =>
      'يجب أن يكون مبلغ الاستلام الشهري أكبر من صفر.';

  @override
  String get validationMonthlyReceivingTooLarge =>
      'مبلغ الاستلام الشهري كبير جدًا.';

  @override
  String validationTotalSharesRange(Object min, Object max) {
    return 'يجب أن يتراوح إجمالي الحصص بين ⁨$min⁩ و⁨$max⁩.';
  }

  @override
  String get validationSelectStartDate => 'اختر تاريخ البدء.';

  @override
  String get validationStartDateFuture =>
      'يجب أن يكون تاريخ البدء في المستقبل.';

  @override
  String validationOwnerTurnRange(Object total) {
    return 'اختر دور استلام للمالك بين 1 و⁨$total⁩.';
  }

  @override
  String get validationEnterDescription => 'أدخل وصفًا قصيرًا للجمعية.';

  @override
  String validationDescriptionMin(Object min) {
    return 'يجب أن يحتوي الوصف على ⁨$min⁩ أحرف على الأقل.';
  }

  @override
  String validationDescriptionMax(Object max) {
    return 'يجب ألا يتجاوز الوصف ⁨$max⁩ حرفًا.';
  }

  @override
  String get validationEnterConditions => 'أدخل شروط الجمعية.';

  @override
  String validationConditionsMin(Object min) {
    return 'يجب أن تحتوي الشروط على ⁨$min⁩ أحرف على الأقل.';
  }

  @override
  String validationConditionsMax(Object max) {
    return 'يجب ألا تتجاوز الشروط ⁨$max⁩ حرفًا.';
  }

  @override
  String get draftNeedsAttentionTitle => 'المسودة بحاجة إلى مراجعة';

  @override
  String get draftNeedsAttentionMessage =>
      'بعض معلومات الإنشاء مفقودة أو لم تعد صالحة. عُد إلى النموذج وراجع الحقول المميّزة.';

  @override
  String get creationNotCompletedTitle => 'تعذّر إكمال الإنشاء';

  @override
  String get creationConflictMessage =>
      'تتعارض معلومات الإنشاء مع أحدث قواعد الجمعيات. راجع المسودة وحاول مرة أخرى.';

  @override
  String get creationConnectionMessage =>
      'تعذّر إنشاء الجمعية لأنه تعذّر الوصول إلى الخدمة. لا تزال مسودتك محفوظة.';

  @override
  String get unableToCreateJam3eteTitle => 'تعذّر إنشاء الجمعية';

  @override
  String get creationServiceMessage =>
      'تعذّر على خدمة الإنشاء إكمال الطلب. لا تزال مسودتك محفوظة. يرجى المحاولة مرة أخرى.';

  @override
  String get creationUnexpectedMessage =>
      'حدث خطأ غير متوقع. لا تزال مسودتك محفوظة. يرجى المحاولة مرة أخرى.';

  @override
  String get codeVerified => 'تم التحقق من الرمز';

  @override
  String get invalidCode => 'رمز غير صالح';

  @override
  String get codeExpired => 'انتهت صلاحية الرمز';

  @override
  String get codeAlreadyUsed => 'الرمز مستخدم مسبقًا';

  @override
  String get codeUnavailable => 'الرمز غير متاح';

  @override
  String get codeVerifiedMessage =>
      'تم التحقق من الرمز. راجع تفاصيل الجمعية قبل المتابعة.';

  @override
  String get codeInvalidMessage =>
      'هذا الرمز غير صالح. تحقّق من الرمز وحاول مرة أخرى.';

  @override
  String get codeExpiredMessage =>
      'انتهت صلاحية هذا الرمز. اطلب رمزًا جديدًا من مالك الجمعية.';

  @override
  String get codeAlreadyUsedMessage =>
      'تم استخدام هذا الرمز مسبقًا ولا يمكن استخدامه مرة أخرى.';

  @override
  String get codeUnavailableMessage =>
      'لا يمكن استخدام رمز الجمعية هذا حاليًا.';

  @override
  String get filterStartingSoon => 'تبدأ قريبًا';

  @override
  String get filterFewSharesLeft => 'حصص قليلة متبقية';

  @override
  String get tabHistory => 'السجل';

  @override
  String get signInToViewInvitations =>
      'يرجى تسجيل الدخول لعرض دعوات الجمعيات الخاصة بك.';

  @override
  String get receivedInvitationsUnavailable =>
      'دعوات الجمعيات الخاصة بك غير متاحة مؤقتًا.';

  @override
  String get receivedInvitationsLoadUnknown => 'حدث خطأ أثناء تحميل دعواتك.';

  @override
  String get invitationAlreadyProcessedTitle => 'تمت معالجة الدعوة مسبقًا';

  @override
  String get invitationAlreadyProcessedMessage =>
      'تم قبول هذه الدعوة أو رفضها أو إلغاؤها أو انتهت صلاحيتها.';

  @override
  String get invitationExpiredTitle => 'انتهت صلاحية الدعوة';

  @override
  String get invitationNoLongerActive => 'لم تعد هذه الدعوة نشطة.';

  @override
  String get youAreAlreadyMember => 'أنت عضو بالفعل في هذه الجمعية.';

  @override
  String get sharesNoLongerAvailableTitle => 'لم تعد الحصص متاحة';

  @override
  String get notEnoughSharesToAccept =>
      'لا توجد حصص متاحة كافية لقبول هذه الدعوة.';

  @override
  String get notAllowedRespondInvitation =>
      'غير مسموح لك بالرد على هذه الدعوة.';

  @override
  String get invitationUnavailableTitle => 'الدعوة غير متاحة';

  @override
  String get invitationAcceptanceNotAllowed =>
      'لم تعد هذه الجمعية تسمح بقبول الدعوات.';

  @override
  String get invitationChangedTitle => 'تغيّرت الدعوة';

  @override
  String get joinRequestCouldNotProcessNow =>
      'تعذّرت معالجة طلب الانضمام الآن.';

  @override
  String get joinRequestIsInvalid => 'طلب الانضمام غير صالح.';

  @override
  String get pendingJoinRequestInvalid => 'طلب الانضمام قيد الانتظار غير صالح.';

  @override
  String get withdrawalNotAllowedAfterStart =>
      'لا يُسمح بالانسحاب بعد بدء الجمعية.';

  @override
  String get sharesNoLongerAvailableToWithdraw =>
      'لم تعد حصة واحدة أو أكثر من الحصص المحددة متاحة للانسحاب.';

  @override
  String get associationCannotBeCancelled =>
      'لم يعد بالإمكان إلغاء هذه الجمعية.';

  @override
  String get associationChanged =>
      'تغيّرت الجمعية. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get actionCouldNotCompleteConnection =>
      'تعذّر إكمال هذا الإجراء. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get memberRemovedSharesAvailable =>
      'تمت إزالة العضو وأصبحت حصصه متاحة مرة أخرى.';

  @override
  String get scheduleInconsistentData =>
      'يحتوي جدول الاستلام على بيانات غير متسقة.';

  @override
  String get scheduleNotAllowedManage => 'غير مسموح لك بإدارة جدول الاستلام.';

  @override
  String get scheduleCouldNotLoad => 'تعذّر تحميل جدول الاستلام.';

  @override
  String get scheduleNotReadyToSave => 'جدول الاستلام غير جاهز للحفظ.';

  @override
  String get scheduleReadOnlyStatus =>
      'جدول الاستلام للقراءة فقط في حالة الجمعية الحالية.';

  @override
  String get scheduleChangedReload =>
      'تغيّر جدول الاستلام. أعد تحميله قبل الحفظ مرة أخرى.';

  @override
  String get savedScheduleInconsistent =>
      'يحتوي جدول الاستلام المحفوظ على بيانات غير متسقة.';

  @override
  String get scheduleCouldNotSave => 'تعذّر حفظ جدول الاستلام.';

  @override
  String get jam3eteCouldNotBeFound => 'تعذّر العثور على الجمعية.';

  @override
  String get scheduleTemporarilyUnavailable => 'جدول الاستلام غير متاح مؤقتًا.';

  @override
  String get scheduleInvalid => 'جدول الاستلام غير صالح.';

  @override
  String get scheduleNotAllowedSave => 'غير مسموح لك بحفظ جدول الاستلام.';

  @override
  String get scheduleCouldNotSaveNow => 'تعذّر حفظ جدول الاستلام الآن.';

  @override
  String get scheduleManagementDisabled => 'إدارة جدول الاستلام معطّلة حاليًا.';

  @override
  String get scheduleNoLongerExists =>
      'لم تعد الجمعية أو جدول الاستلام موجودين.';

  @override
  String get joinCodeNotAvailable => 'رمز الانضمام غير متاح.';

  @override
  String get joinCodeCopyFailed =>
      'تعذّر نسخ رمز الانضمام. يرجى المحاولة مرة أخرى.';

  @override
  String get invitationInfoNotAvailable => 'معلومات الدعوة غير متاحة.';

  @override
  String get invitationShareFailed =>
      'تعذّرت مشاركة الدعوة. يرجى المحاولة مرة أخرى.';

  @override
  String invitationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ دعوة',
      many: '⁨$count⁩ دعوة',
      few: '⁨$count⁩ دعوات',
      two: 'دعوتان',
      one: 'دعوة واحدة',
      zero: 'لا توجد دعوات',
    );
    return '$_temp0';
  }

  @override
  String requestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ طلب',
      many: '⁨$count⁩ طلبًا',
      few: '⁨$count⁩ طلبات',
      two: 'طلبان',
      one: 'طلب واحد',
      zero: 'لا توجد طلبات',
    );
    return '$_temp0';
  }

  @override
  String sharesCountLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ حصة',
      many: '⁨$count⁩ حصة',
      few: '⁨$count⁩ حصص',
      two: 'حصتان',
      one: 'حصة واحدة',
      zero: 'لا توجد حصص',
    );
    return '$_temp0';
  }

  @override
  String joinRequestApprovedTurnsNeeded(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تمت الموافقة على ⁨$name⁩ بنجاح. لا يزال ⁨$count⁩ دور استلام بحاجة إلى تعيين.',
      few:
          'تمت الموافقة على ⁨$name⁩ بنجاح. لا تزال ⁨$count⁩ أدوار استلام بحاجة إلى تعيين.',
      two:
          'تمت الموافقة على ⁨$name⁩ بنجاح. لا يزال دورا استلام بحاجة إلى تعيين.',
      one:
          'تمت الموافقة على ⁨$name⁩ بنجاح. لا يزال دور استلام واحد بحاجة إلى تعيين.',
    );
    return '$_temp0';
  }

  @override
  String get acceptInvitationQuestion => 'قبول الدعوة؟';

  @override
  String acceptInvitationJoinMessage(Object association, Object shares) {
    return 'ستنضم إلى ⁨$association⁩ بـ ⁨$shares⁩. سيتم تعيين أدوار الاستلام لاحقًا من قبل مالك الجمعية.';
  }

  @override
  String get acceptInvitation => 'قبول الدعوة';

  @override
  String invitationAcceptedMember(Object association) {
    return 'تم قبول الدعوة. أنت الآن عضو في ⁨$association⁩.';
  }

  @override
  String get declineInvitationQuestion => 'رفض الدعوة؟';

  @override
  String declineInvitationJoinMessage(Object association) {
    return 'لن تنضم إلى ⁨$association⁩. ستنتقل هذه الدعوة إلى السجل.';
  }

  @override
  String get declineInvitation => 'رفض الدعوة';

  @override
  String get invitationDeclined => 'تم رفض الدعوة.';

  @override
  String get invitationActionNotCompleted => 'تعذّر إكمال إجراء الدعوة.';

  @override
  String get keepInvitation => 'الإبقاء على الدعوة';

  @override
  String get yourInvitations => 'دعواتك';

  @override
  String get yourInvitationsIntro =>
      'راجع الدعوات المرسلة إليك وقرّر ما إذا كنت تريد الانضمام إلى كل جمعية.';

  @override
  String get selectJam3eteStartDate => 'اختر تاريخ بدء الجمعية';

  @override
  String get discardCreationDraftTitle => 'تجاهل مسودة الإنشاء؟';

  @override
  String get discardCreationDraftMessage =>
      'ستفقد معلومات الجمعية التي أدخلتها.';

  @override
  String get discardDraft => 'تجاهل المسودة';

  @override
  String get reviewHighlightedFields => 'راجع الحقول المميّزة قبل المتابعة.';

  @override
  String get basicInformation => 'المعلومات الأساسية';

  @override
  String get basicInformationDescription =>
      'اختر اسمًا واضحًا وحدّد كيف يمكن للأعضاء اكتشاف هذه الجمعية.';

  @override
  String get jam3eteNameLabel => 'اسم الجمعية';

  @override
  String get jam3eteNameHint => 'مثال: بُناة المستقبل';

  @override
  String get financialConfiguration => 'الإعدادات المالية';

  @override
  String get financialConfigurationDescription =>
      'حدّد المبلغ المُستلم كل شهر وإجمالي عدد الحصص.';

  @override
  String get monthlyReceivingAmount => 'مبلغ الاستلام الشهري';

  @override
  String get enterAmount => 'أدخل المبلغ';

  @override
  String get scheduleConfiguration => 'إعدادات الجدول';

  @override
  String get scheduleConfigurationDescription =>
      'اختر تاريخ البدء المخطط ودور استلام المالك.';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get clearStartDate => 'مسح تاريخ البدء';

  @override
  String get selectFutureDate => 'اختر تاريخًا مستقبليًا';

  @override
  String get ownerReceivingTurn => 'دور استلام المالك';

  @override
  String get selectAvailableOwnerTurn => 'اختر دور استلام متاحًا للمالك.';

  @override
  String get ownerTurnNote =>
      'هذا الدور خاص بالمالك. لا يختار الأعضاء الآخرون أدوار استلامهم.';

  @override
  String get descriptionAndConditions => 'الوصف والشروط';

  @override
  String get descriptionAndConditionsIntro =>
      'اشرح الغرض بشكل منفصل عن قواعد العضوية.';

  @override
  String get descriptionLabel => 'الوصف';

  @override
  String get descriptionHint => 'صِف الغرض من هذه الجمعية.';

  @override
  String get conditionsLabel => 'الشروط';

  @override
  String get conditionsHint => 'أدخل قواعد العضوية والالتزام.';

  @override
  String get createTrainingNotice =>
      'وضع التدريب: جميع الأنشطة المالية والاقتطاعات المستقبلية محاكاة.';

  @override
  String get reviewJam3ete => 'مراجعة الجمعية';

  @override
  String get nothingCreatedUntilConfirm =>
      'لن يتم إنشاء أي شيء حتى تؤكد المعلومات في شاشة المراجعة.';

  @override
  String get newJam3eteUpper => 'جمعية جديدة';

  @override
  String get buildYourJam3ete => 'أنشئ جمعيتك';

  @override
  String get buildYourJam3eteIntro =>
      'اضبط إعدادات المجموعة الآن وراجع كل شيء قبل الإنشاء.';

  @override
  String get invitationAccessRequired => 'يلزم إذن الوصول إلى الدعوات';

  @override
  String invitationSentTo(Object name) {
    return 'تم إرسال الدعوة إلى ⁨$name⁩.';
  }

  @override
  String get cancelInvitationQuestion => 'إلغاء الدعوة؟';

  @override
  String cancelInvitationMessage(Object name) {
    return 'هل تريد إلغاء الدعوة قيد الانتظار المرسلة إلى ⁨$name⁩؟';
  }

  @override
  String get cancelInvitation => 'إلغاء الدعوة';

  @override
  String invitationCancelledFor(Object name) {
    return 'تم إلغاء دعوة ⁨$name⁩.';
  }

  @override
  String get privateJoinCodeCopied => 'تم نسخ رمز الانضمام الخاص.';

  @override
  String joinPrivateCodeMessage(Object name, Object code) {
    return 'انضم إلى ⁨$name⁩ على DARRA باستخدام الرمز الخاص ⁨$code⁩.';
  }

  @override
  String get shareInvitation => 'مشاركة الدعوة';

  @override
  String get shareInvitationIntro =>
      'انسخ رسالة الدعوة هذه وشاركها باستخدام أي تطبيق.';

  @override
  String get invitationMessageCopied => 'تم نسخ رسالة الدعوة.';

  @override
  String get copyInvitationMessage => 'نسخ رسالة الدعوة';

  @override
  String get refresh => 'تحديث';

  @override
  String get jam3eteNotFoundTitle => 'الجمعية غير موجودة';

  @override
  String get invitationsUnavailableTitle => 'الدعوات غير متاحة';

  @override
  String get invitationDataNeedsRefresh => 'بيانات الدعوات بحاجة إلى تحديث';

  @override
  String get couldNotLoadInvitations => 'تعذّر تحميل الدعوات';

  @override
  String get invitationsPrivateOnly =>
      'دعوات الأعضاء متاحة فقط للجمعيات الخاصة.';

  @override
  String get allSharesFilledInvitationsDisabled =>
      'جميع الحصص مشغولة حاليًا. الدعوات الجديدة معطّلة حتى تتوفر سعة.';

  @override
  String get invitationsNotAllowedLifecycle =>
      'لا يُسمح بالدعوات الجديدة أو بإلغاء الدعوات في حالة الجمعية الحالية.';

  @override
  String get sentInvitations => 'الدعوات المرسلة';

  @override
  String get inviteTrainingNotice =>
      'وضع التدريب: الدعوات والعضويات والحصص ورموز الوصول الخاصة محاكاة.';

  @override
  String get goToManagement => 'الانتقال إلى الإدارة';

  @override
  String get backToJam3eteHome => 'العودة إلى الجمعيات';

  @override
  String get jam3eteCodeCopied => 'تم نسخ رمز الجمعية.';

  @override
  String get joinCodeCouldNotBeCopied => 'تعذّر نسخ رمز الانضمام.';

  @override
  String inviteTo(Object name) {
    return 'دعوة إلى ⁨$name⁩';
  }

  @override
  String joinOnDarraSubject(Object name) {
    return 'انضم إلى ⁨$name⁩ على DARRA';
  }

  @override
  String get invitationCouldNotBeShared => 'تعذّرت مشاركة الدعوة.';

  @override
  String shareMessagePrivate(Object name, Object code) {
    return 'انضم إلى «⁨$name⁩» على DARRA باستخدام الرمز ⁨$code⁩.\n\nافتح DARRA ← جمعيتي ← الانضمام برمز.\n\nسيتم إرسال طلبك إلى المالك للموافقة عليه.';
  }

  @override
  String shareMessagePublic(Object name, Object name2) {
    return 'انضم إلى «⁨$name⁩» على DARRA.\n\nافتح DARRA ← جمعيتي ← الجمعيات العامة، ثم ابحث عن «⁨$name2⁩».\n\nسيتم إرسال طلبك إلى المالك للموافقة عليه.';
  }

  @override
  String get createdSummary => 'ملخص الإنشاء';

  @override
  String get status => 'الحالة';

  @override
  String get monthlyContribution => 'المساهمة الشهرية';

  @override
  String get availableShares => 'الحصص المتاحة';

  @override
  String get ownerApprovalStillRequired => 'لا تزال موافقة المالك مطلوبة';

  @override
  String get jam3eteNowDiscoverable => 'أصبح بالإمكان العثور على جمعيتك الآن';

  @override
  String get shareCodeTrustedNote =>
      'شارك رمز الانضمام فقط مع أشخاص تثق بهم. يجب أن توافق أنت على كل طلب انضمام.';

  @override
  String get publicDirectoryNote =>
      'يمكن للأعضاء العثور على جمعيتك في الدليل العام. يجب أن توافق أنت على كل طلب انضمام.';

  @override
  String get paymentsTrainingNotice =>
      'وضع التدريب: جميع الدفعات وأنشطة المحفظة محاكاة.';

  @override
  String get creationResultNotAvailable => 'نتيجة الإنشاء غير متاحة';

  @override
  String get creationResultNotAvailableMessage =>
      'لم تعد نتيجة الإنشاء متاحة على هذا الجهاز. افتح صفحة الجمعيات لعرض جمعياتك.';

  @override
  String get goToJam3eteHome => 'الانتقال إلى الجمعيات';

  @override
  String get joinRequestSentToOwner => 'تم إرسال طلب انضمامك إلى مالك الجمعية.';

  @override
  String get joinRequestNoLongerAvailable => 'لم يعد طلب الانضمام هذا متاحًا.';

  @override
  String get cancelJoinRequestQuestion => 'إلغاء طلب الانضمام؟';

  @override
  String get cancelJoinRequestMessage =>
      'سيتم إلغاء طلبك قيد الانتظار. يمكنك تقديم طلب جديد لاحقًا إذا بقيت حصص متاحة.';

  @override
  String get cancelRequest => 'إلغاء الطلب';

  @override
  String get joinRequestCancelled => 'تم إلغاء طلب انضمامك.';

  @override
  String get invitationNoLongerAvailable => 'لم تعد هذه الدعوة متاحة.';

  @override
  String get acceptInvitationDetailsMessage =>
      'ستصبح عضوًا في هذه الجمعية. سيتم تعيين دور استلامك لاحقًا من قبل مالك الجمعية.';

  @override
  String get declineInvitationDetailsMessage =>
      'لن تصبح عضوًا في هذه الجمعية. ستنتقل الدعوة إلى السجل.';

  @override
  String get keep => 'إبقاء';

  @override
  String get capacityAndParticipation => 'السعة والمشاركة';

  @override
  String get totalSharesLower => 'إجمالي الحصص';

  @override
  String get filledSharesLower => 'الحصص المشغولة';

  @override
  String get approvedMembersLower => 'الأعضاء المعتمدون';

  @override
  String get availableSharesLower => 'الحصص المتاحة';

  @override
  String get conditionsAndDescription => 'الشروط والوصف';

  @override
  String get detailsTrainingNotice =>
      'وضع التدريب: جميع الحصص والمساهمات والأرصدة والتحويلات محاكاة.';

  @override
  String get jam3eteGroupNotFound => 'تعذّر العثور على هذه الجمعية.';

  @override
  String get couldNotLoadInfo => 'تعذّر تحميل هذه المعلومات.';

  @override
  String get mayNoLongerBeAvailable => 'ربما لم تعد متاحة.';

  @override
  String get checkConnectionTryAgain => 'تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get myJam3eteGroups => 'جمعياتي';

  @override
  String get needsAttention => 'بحاجة إلى انتباه';

  @override
  String get socialSavingsUpper => 'الادخار الاجتماعي';

  @override
  String get communityPools => 'صناديق مجتمعية';

  @override
  String get jam3eteHomeIntro =>
      'أدِر جمعياتك ومساهماتك وأعضاءك ودورات الاستلام مع تتبّع محاكى واضح.';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get browsePublic => 'تصفّح العامة';

  @override
  String get noCreatedJam3ete => 'لم تُنشئ أي جمعية بعد.';

  @override
  String get noJoinedJam3ete => 'لم تنضم إلى أي جمعية بعد.';

  @override
  String get noPendingJam3eteRequests => 'ليس لديك طلبات جمعيات قيد الانتظار.';

  @override
  String get couldNotLoadJam3eteInfo => 'تعذّر تحميل معلومات جمعياتك.';

  @override
  String get jam3eteTrainingNotice =>
      'وضع التدريب — جميع أنشطة الجمعيات محاكاة.';

  @override
  String get managementAccessRequired => 'يلزم إذن الوصول إلى الإدارة';

  @override
  String get managementOwnerOnly =>
      'يمكن لمالك الجمعية فقط الوصول إلى منطقة الإدارة هذه.';

  @override
  String get managementUnavailable => 'الإدارة غير متاحة';

  @override
  String get couldNotLoadManagement => 'تعذّر تحميل الإدارة';

  @override
  String get managementHub => 'مركز الإدارة';

  @override
  String get ownerViewUpper => 'عرض المالك';

  @override
  String get memberViewUpper => 'عرض العضو';

  @override
  String awaitingReview(Object count) {
    return '$count بانتظار المراجعة';
  }

  @override
  String get noPendingRequests => 'لا توجد طلبات قيد الانتظار';

  @override
  String get sharePrivateJoinCode => 'مشاركة رمز الانضمام الخاص';

  @override
  String get invitationsUnavailableLower => 'الدعوات غير متاحة';

  @override
  String get sharePublicJam3ete => 'مشاركة الجمعية العامة';

  @override
  String get membersAndShares => 'الأعضاء والحصص';

  @override
  String activeMembersCount(Object count) {
    return '$count أعضاء نشطون';
  }

  @override
  String get receivingSchedule => 'جدول الاستلام';

  @override
  String get viewReceivingTurns => 'عرض أدوار الاستلام';

  @override
  String get joinRequests => 'طلبات الانضمام';

  @override
  String get inviteMembers => 'دعوة الأعضاء';

  @override
  String get managementTrainingNotice =>
      'وضع التدريب: جميع الأعضاء والحصص والجداول والدفعات وأنشطة المحفظة محاكاة.';

  @override
  String get unableToValidateCode =>
      'تعذّر التحقق من الرمز الآن. يرجى المحاولة مرة أخرى.';

  @override
  String get enterValidJam3eteCode =>
      'أدخل رمز جمعية صالحًا مكوّنًا من 6 خانات.';

  @override
  String get noAvailableSharesJam3ete =>
      'لا تحتوي هذه الجمعية حاليًا على أي حصص متاحة.';

  @override
  String get unableToSubmitJoinRequestNow =>
      'تعذّر تقديم طلب انضمامك الآن. يرجى المحاولة مرة أخرى.';

  @override
  String get alreadyPendingRequest =>
      'لديك بالفعل طلب قيد الانتظار لهذه الجمعية.';

  @override
  String get requestedSharesNoLongerAvailable => 'لم تعد الحصص المطلوبة متاحة.';

  @override
  String get notAcceptingJoinRequests =>
      'لا تقبل هذه الجمعية طلبات الانضمام حاليًا.';

  @override
  String get notPermittedRequestMembership =>
      'غير مسموح لك بطلب العضوية في هذه الجمعية.';

  @override
  String get jam3eteNoLongerAvailable => 'لم تعد هذه الجمعية متاحة.';

  @override
  String get joinCodeNoLongerValid =>
      'لم يعد رمز الانضمام هذا صالحًا. يرجى التحقق من الرمز مرة أخرى.';

  @override
  String get unableToSubmitJoinRequestConnection =>
      'تعذّر تقديم طلب انضمامك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get privateJam3eteCode => 'رمز الجمعية الخاصة';

  @override
  String get enterSixCharCode =>
      'أدخل الرمز المكوّن من 6 خانات الذي شاركه معك مالك الجمعية.';

  @override
  String get clearCode => 'مسح الرمز';

  @override
  String get validatingCode => 'جارٍ التحقق من الرمز...';

  @override
  String get validateCode => 'التحقق من الرمز';

  @override
  String get validationUnavailable => 'التحقق غير متاح';

  @override
  String get editCode => 'تعديل الرمز';

  @override
  String get jam3etePreview => 'معاينة الجمعية';

  @override
  String get codeVerifiedLower => 'تم التحقق من الرمز';

  @override
  String get chooseSharesToRequest =>
      'اختر عدد الحصص التي تريد طلبها. يجب أن يوافق مالك الجمعية على الطلب قبل إنشاء العضوية.';

  @override
  String get submittingRequest => 'جارٍ تقديم الطلب...';

  @override
  String get selectSharesAndRequest => 'اختيار الحصص وطلب الانضمام';

  @override
  String get requestNotSubmitted => 'لم يتم تقديم الطلب';

  @override
  String get joinPrivateJam3ete => 'الانضمام إلى جمعية خاصة';

  @override
  String get joinPrivateJam3eteIntro =>
      'تحقّق من رمزك، وراجع ملخص المجموعة الآمن، واختر حصصك، ثم أرسل طلبًا إلى المالك.';

  @override
  String get codeFormatNote =>
      'تتكوّن الرموز من 6 أحرف إنجليزية كبيرة أو أرقام، وتُستخدم مرة واحدة فقط.';

  @override
  String get joinRequestsAccessRequired => 'يلزم إذن الوصول إلى طلبات الانضمام';

  @override
  String get approveJoinRequestQuestion => 'الموافقة على طلب الانضمام؟';

  @override
  String approveJoinRequestMessage(Object name, Object name2, Object shares) {
    return 'هل توافق على ⁨$name⁩؟ سيؤدي ذلك إلى إضافة ⁨$name2⁩ كعضو بـ ⁨$shares⁩.';
  }

  @override
  String get approve => 'موافقة';

  @override
  String get rejectJoinRequestQuestion => 'رفض طلب الانضمام؟';

  @override
  String rejectJoinRequestMessage(Object name) {
    return 'هل تريد رفض طلب انضمام ⁨$name⁩؟';
  }

  @override
  String get reject => 'رفض';

  @override
  String applicantRejected(Object name) {
    return 'تم رفض ⁨$name⁩.';
  }

  @override
  String get assignTurn => 'تعيين دور';

  @override
  String get joinRequestsUnavailableTitle => 'طلبات الانضمام غير متاحة';

  @override
  String get couldNotLoadRequests => 'تعذّر تحميل الطلبات';

  @override
  String get requestDataNeedsRefresh => 'بيانات الطلبات بحاجة إلى تحديث';

  @override
  String get currentQueue => 'قائمة الانتظار الحالية';

  @override
  String get joinRequestsTrainingNotice =>
      'وضع التدريب: طلبات الانضمام والعضويات والحصص وأدوار الاستلام محاكاة.';

  @override
  String get membersManagementAccessRequired =>
      'يلزم إذن الوصول إلى إدارة الأعضاء';

  @override
  String get membersManagementUnavailableTitle => 'إدارة الأعضاء غير متاحة';

  @override
  String get memberDataUnavailableTitle => 'بيانات الأعضاء غير متاحة';

  @override
  String get couldNotLoadMembers => 'تعذّر تحميل الأعضاء';

  @override
  String get memberInformationUpdated => 'تم تحديث معلومات العضو.';

  @override
  String get backToManagement => 'العودة إلى الإدارة';

  @override
  String get ownerManagement => 'إدارة المالك';

  @override
  String get inviteMembersLower => 'دعوة الأعضاء';

  @override
  String get invitationsCurrentlyUnavailable => 'الدعوات غير متاحة حاليًا';

  @override
  String get searchPublicJam3ete => 'ابحث في الجمعيات العامة';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get couldNotLoadPublicJam3ete => 'تعذّر تحميل الجمعيات العامة.';

  @override
  String get noPublicJam3eteMatch =>
      'لا توجد جمعيات عامة تطابق بحثك أو عوامل التصفية.';

  @override
  String get noPublicJam3eteAvailable => 'لا توجد جمعيات عامة متاحة الآن.';

  @override
  String get clearFiltersTryAgain => 'امسح عوامل التصفية وحاول مرة أخرى.';

  @override
  String get createNewTrainingJam3ete =>
      'يمكنك إنشاء جمعية تدريبية جديدة بدلًا من ذلك.';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get scheduleManagementAccessRequired =>
      'يلزم إذن الوصول إلى إدارة الجدول';

  @override
  String get scheduleManagementUnavailable => 'إدارة الجدول غير متاحة';

  @override
  String get couldNotLoadSchedule => 'تعذّر تحميل الجدول';

  @override
  String get scheduleDataUnavailable => 'بيانات الجدول غير متاحة';

  @override
  String get scheduleSavedSuccessfully => 'تم حفظ جدول الاستلام بنجاح.';

  @override
  String get memberCannotBeAssignedTurn =>
      'لا يمكن تعيين هذا العضو للدور المحدد.';

  @override
  String get turnCannotBeCleared => 'لا يمكن مسح دور الاستلام هذا.';

  @override
  String get discardScheduleChangesQuestion => 'تجاهل تغييرات الجدول؟';

  @override
  String get discardScheduleChangesMessage =>
      'لديك تعيينات أدوار استلام غير محفوظة. سيؤدي المغادرة الآن إلى تجاهل هذه التغييرات.';

  @override
  String get assignTurnForEveryShare => 'عيّن دور استلام واحدًا لكل حصة';

  @override
  String get scheduleInformation => 'معلومات الجدول';

  @override
  String get scheduleInformationMessage =>
      'تتطلب كل حصة دور استلام واحدًا بالضبط. دور المالك الذي تم اختياره عند إنشاء الجمعية محجوز ولا يمكن تغييره.';

  @override
  String get gotIt => 'حسنًا';

  @override
  String get edit => 'تعديل';

  @override
  String get creatingJam3ete => 'جارٍ إنشاء الجمعية...';

  @override
  String get confirmAndCreate => 'تأكيد وإنشاء';

  @override
  String get creationDraftNotFound => 'لم يتم العثور على مسودة الإنشاء';

  @override
  String get draftNeedsAttentionRequiredFields =>
      'بعض معلومات الإنشاء مفقودة أو لم تعد صالحة. عُد إلى النموذج وراجع الحقول المطلوبة.';

  @override
  String get returnToCreateMessage =>
      'عُد إلى إنشاء جمعية وأكمل نموذج الإنشاء قبل فتح شاشة المراجعة.';

  @override
  String get editDraft => 'تعديل المسودة';

  @override
  String get startCreation => 'بدء الإنشاء';

  @override
  String turnsRemainingLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دور متبقٍ',
      few: 'أدوار متبقية',
      two: 'دوران متبقيان',
      one: 'دور متبقٍ',
    );
    return '$_temp0';
  }

  @override
  String memberNeedsMoreTurns(Object name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يحتاج ⁨$name⁩ إلى ⁨$count⁩ دور استلام إضافي.',
      few: 'يحتاج ⁨$name⁩ إلى ⁨$count⁩ أدوار استلام إضافية.',
      two: 'يحتاج ⁨$name⁩ إلى دوري استلام إضافيين.',
      one: 'يحتاج ⁨$name⁩ إلى دور استلام إضافي واحد.',
    );
    return '$_temp0';
  }

  @override
  String receivingTurnsStillNeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لا يزال ⁨$count⁩ دور استلام مطلوبًا',
      few: 'لا تزال ⁨$count⁩ أدوار استلام مطلوبة',
      two: 'لا يزال دورا استلام مطلوبين',
      one: 'لا يزال دور استلام واحد مطلوبًا',
    );
    return '$_temp0';
  }

  @override
  String sharesAvailablePlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ حصة متاحة',
      few: '⁨$count⁩ حصص متاحة',
      two: 'حصتان متاحتان',
      one: 'حصة واحدة متاحة',
      zero: 'لا توجد حصص متاحة',
    );
    return '$_temp0';
  }

  @override
  String availabilityText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ حصة متاحة',
      few: '⁨$count⁩ حصص متاحة',
      two: 'حصتان متاحتان',
      one: 'حصة واحدة متاحة فقط',
      zero: 'لا توجد حصص متاحة',
    );
    return '$_temp0';
  }

  @override
  String shareWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حصة',
      few: 'حصص',
      two: 'حصتان',
      one: 'حصة',
    );
    return '$_temp0';
  }

  @override
  String get assignedUpper => 'المُعيّنة';

  @override
  String get remainingUpper => 'المتبقية';

  @override
  String get availableSharesTitle => 'الحصص المتاحة';

  @override
  String filledFraction(Object filled, Object total) {
    return '$filled/⁨$total⁩ مشغولة';
  }

  @override
  String get inviteByUsername => 'الدعوة باسم المستخدم';

  @override
  String get inviteByUsernameIntro =>
      'أدخل اسم مستخدم DARRA واختر عدد الحصص التي تريد عرضها.';

  @override
  String get usernameExampleHint => 'مثال: maya.khalil';

  @override
  String get sending => 'جارٍ الإرسال...';

  @override
  String get sendInvitation => 'إرسال الدعوة';

  @override
  String get privateAccess => 'وصول خاص';

  @override
  String get privateAccessNote =>
      'يمكن للأعضاء أيضًا استخدام رمز الانضمام الخاص هذا لطلب الوصول.';

  @override
  String get copyCode => 'نسخ الرمز';

  @override
  String get share => 'مشاركة';

  @override
  String sentOn(Object date) {
    return 'أُرسلت في ⁨$date⁩';
  }

  @override
  String get cancelling => 'جارٍ الإلغاء...';

  @override
  String get noInvitationsYet => 'لا توجد دعوات بعد';

  @override
  String get invitationsWillAppearHere => 'ستظهر هنا الدعوات التي ترسلها.';

  @override
  String get pendingRequests => 'الطلبات قيد الانتظار';

  @override
  String get pendingRequestsIntro =>
      'راجع الأشخاص الذين يطلبون الانضمام إلى جمعيتك.';

  @override
  String requestedOn(Object date) {
    return 'طُلب في ⁨$date⁩';
  }

  @override
  String get processing => 'جارٍ المعالجة...';

  @override
  String get readOnly => 'للقراءة فقط';

  @override
  String get joinRequestsReadOnlyNote =>
      'يمكن عرض طلبات الانضمام، لكن لا يمكن تغييرها في حالة الجمعية الحالية.';

  @override
  String get noPendingRequestsTitle => 'لا توجد طلبات قيد الانتظار';

  @override
  String get queueClear =>
      'قائمة الانتظار فارغة. ستظهر طلبات الانضمام الجديدة هنا.';

  @override
  String get withdrawSharesLower => 'سحب الحصص';

  @override
  String get withdrawSharesQuestion =>
      'هل تريد سحب الحصة (الحصص) المحددة قبل بدء الجمعية؟';

  @override
  String shareNumberHash(Object number) {
    return 'الحصة رقم ⁨$number⁩';
  }

  @override
  String get noReceivingTurnAssigned => 'لم يتم تعيين دور استلام';

  @override
  String receivingTurnHash(Object number) {
    return 'دور الاستلام رقم ⁨$number⁩';
  }

  @override
  String get keepShares => 'الإبقاء على الحصص';

  @override
  String get withdraw => 'سحب';

  @override
  String get sharesWithdrawnOwnerNotified =>
      'تم سحب الحصة (الحصص) المحددة. تم إشعار المالك.';

  @override
  String get cancelJam3eteQuestion => 'إلغاء الجمعية؟';

  @override
  String get cancelAssociationMessage =>
      'هل تريد إلغاء هذه الجمعية؟ يُسمح بذلك فقط قبل بدئها.';

  @override
  String get keepAssociation => 'الإبقاء على الجمعية';

  @override
  String get cancelAssociation => 'إلغاء الجمعية';

  @override
  String get associationCancelled => 'تم إلغاء الجمعية.';

  @override
  String get startReadiness => 'جاهزية البدء';

  @override
  String get allSharesAssigned => 'تم تعيين جميع الحصص';

  @override
  String get membersApproved => 'تمت الموافقة على الأعضاء';

  @override
  String get invitationsResolved => 'تمت معالجة الدعوات';

  @override
  String get receivingTurnsAssigned => 'تم تعيين أدوار الاستلام';

  @override
  String get mockPaymentCardsReady => 'بطاقات الدفع التجريبية جاهزة';

  @override
  String get cannotStartUntilReady =>
      'لا يمكن بدء هذه الجمعية حتى تكتمل جميع عناصر الجاهزية.';

  @override
  String get withdrawShares => 'سحب الحصص';

  @override
  String jam3eteIdLabel(Object id) {
    return 'معرّف الجمعية: ⁨$id⁩';
  }

  @override
  String get filledSharesUpper => 'الحصص المشغولة';

  @override
  String get activeMembersUpper => 'الأعضاء النشطون';

  @override
  String sharesAvailableCount(Object count) {
    return '$count حصة متاحة';
  }

  @override
  String get viewJam3eteDetails => 'عرض تفاصيل الجمعية';

  @override
  String get plannedStartUpper => 'البدء المخطط';

  @override
  String get receivingDayUpper => 'يوم الاستلام';

  @override
  String dayMonthly(Object day) {
    return 'اليوم ⁨$day⁩ من كل شهر';
  }

  @override
  String get totalMembersUpper => 'إجمالي الأعضاء';

  @override
  String get sharesFilledUpper => 'الحصص المشغولة';

  @override
  String get sortMembers => 'ترتيب الأعضاء';

  @override
  String sortLabel(Object sort) {
    return 'الترتيب: ⁨$sort⁩';
  }

  @override
  String get receivingTurn => 'دور الاستلام';

  @override
  String get memberName => 'اسم العضو';

  @override
  String get shareCount => 'عدد الحصص';

  @override
  String get memberActions => 'إجراءات العضو';

  @override
  String get activeJam3ete => 'جمعية نشطة';

  @override
  String get memberSharesLockedNote =>
      'تُقفل حصص الأعضاء وأدوار الاستلام بعد بدء الجمعية.';

  @override
  String get jam3eteSuspended => 'جمعية معلّقة';

  @override
  String get memberManagementSuspendedNote =>
      'إدارة الأعضاء غير متاحة أثناء تعليق هذه الجمعية.';

  @override
  String get jam3eteCancelled => 'جمعية ملغاة';

  @override
  String get memberDirectoryReferenceOnly =>
      'دليل الأعضاء هذا متاح للاطلاع فقط.';

  @override
  String get jam3eteCompleted => 'جمعية مكتملة';

  @override
  String get completedRecordsCannotChange =>
      'لا يمكن تغيير سجلات الأعضاء والحصص المكتملة.';

  @override
  String get close => 'إغلاق';

  @override
  String get allocatedShares => 'الحصص المخصصة';

  @override
  String get currentContribution => 'المساهمة الحالية';

  @override
  String get memberStillNeedsTurns =>
      'لا يزال هذا العضو بحاجة إلى أدوار استلام لجميع الحصص المخصصة.';

  @override
  String get noReceivingTurnAssignedYet =>
      'لم يتم تعيين أي دور استلام لهذا العضو بعد.';

  @override
  String get noManagementActionsMember =>
      'لا توجد إجراءات إدارة متاحة حاليًا لهذا العضو.';

  @override
  String get adjustShares => 'تعديل الحصص';

  @override
  String get adjustSharesSubtitle => 'غيّر الحصص المخصصة لهذا العضو.';

  @override
  String get assignReceivingTurns => 'تعيين أدوار الاستلام';

  @override
  String get editReceivingTurns => 'تعديل أدوار الاستلام';

  @override
  String get openScheduleForMember => 'افتح جدول الاستلام لهذا العضو.';

  @override
  String get removeMember => 'إزالة العضو';

  @override
  String get removeMemberSubtitle => 'حرّر حصص هذا العضو وأدوار استلامه.';

  @override
  String get enterAtLeastOneShare => 'أدخل حصة واحدة على الأقل.';

  @override
  String maximumSharesAvailable(Object max) {
    return 'الحد الأقصى المتاح هو ⁨$max⁩ حصة.';
  }

  @override
  String updateSharesAllocatedTo(Object name) {
    return 'حدّث عدد الحصص المخصصة لـ ⁨$name⁩.';
  }

  @override
  String get numberOfShares => 'عدد الحصص';

  @override
  String availableRange(Object max) {
    return 'النطاق المتاح: 1–⁨$max⁩';
  }

  @override
  String get reducingSharesNote =>
      'قد يؤدي تقليل الحصص إلى إزالة أدوار استلام لم تعد مطلوبة.';

  @override
  String get removeMemberQuestion => 'إزالة العضو؟';

  @override
  String removeMemberMessage(Object name, Object shares) {
    return 'ستتم إزالة ⁨$name⁩ و⁨$shares⁩ الخاصة به. سيتم تحديث السعة المتاحة وأدوار الاستلام.';
  }

  @override
  String get membersTrainingNotice =>
      'وضع التدريب: الأعضاء والحصص وأدوار الاستلام والمساهمات والدفعات محاكاة.';

  @override
  String get scheduleComplete => 'اكتمل الجدول';

  @override
  String get receivingTurnsLower => 'أدوار الاستلام';

  @override
  String memberHasAllTurns(Object name) {
    return 'تم تعيين جميع أدوار الاستلام المطلوبة لـ ⁨$name⁩.';
  }

  @override
  String get focusedMember => 'العضو المحدد';

  @override
  String get receivingTurnsTitle => 'أدوار الاستلام';

  @override
  String get oneTurnPerShare => 'يلزم دور استلام واحد لكل حصة.';

  @override
  String get assignMember => 'تعيين عضو';

  @override
  String get change => 'تغيير';

  @override
  String get clear => 'مسح';

  @override
  String get changeAssignment => 'تغيير التعيين';

  @override
  String turnWithDate(Object turn, Object date) {
    return 'الدور ⁨$turn⁩ • ⁨$date⁩';
  }

  @override
  String get noMembersNeedTurn => 'لا يوجد أعضاء بحاجة إلى دور';

  @override
  String get everyMemberHasTurns =>
      'لدى كل عضو معتمد حاليًا العدد المطلوب من أدوار الاستلام لحصصه.';

  @override
  String get onlyMembersNeedingTurns =>
      'يتوفر فقط الأعضاء الذين لا يزالون بحاجة إلى أدوار استلام لحصصهم.';

  @override
  String get scheduleTrainingNotice =>
      'وضع التدريب: جداول الاستلام والأنشطة المرتبطة بها محاكاة. لا يتم أي دفع أو تحويل أموال حقيقي.';

  @override
  String get unsavedScheduleChanges => 'لديك تغييرات غير محفوظة على الجدول.';

  @override
  String get scheduleUpToDate => 'الجدول محدّث.';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get saveSchedule => 'حفظ الجدول';

  @override
  String get assignedMember => 'العضو المعيّن';

  @override
  String get reservedOwnerTurn => 'دور استلام محجوز للمالك';

  @override
  String get assignedReceivingTurn => 'دور استلام مُعيّن';

  @override
  String get noMemberAssigned => 'لم يتم تعيين عضو';

  @override
  String get assignEligibleMember => 'عيّن عضوًا مؤهلًا عند الجاهزية.';

  @override
  String get turnReservedDuringCreation =>
      'تم حجز هذا الدور أثناء إنشاء الجمعية ولا يمكن تغييره.';

  @override
  String startsOn(Object date) {
    return 'تبدأ في ⁨$date⁩';
  }

  @override
  String receivingDayNumber(Object day) {
    return 'يوم الاستلام ⁨$day⁩';
  }

  @override
  String get scheduleLocked => 'الجدول مقفل';

  @override
  String get scheduleLockedActive =>
      'بدأت هذه الجمعية. أصبحت تعيينات أدوار الاستلام للقراءة فقط.';

  @override
  String get scheduleLockedSuspended =>
      'هذه الجمعية معلّقة. لا يمكن تغيير تعيينات أدوار الاستلام.';

  @override
  String get scheduleLockedCancelled =>
      'تم إلغاء هذه الجمعية. يتم الاحتفاظ بجدول الاستلام للقراءة فقط.';

  @override
  String get scheduleCompleted => 'اكتمل الجدول';

  @override
  String get scheduleCompletedHistory =>
      'اكتملت هذه الجمعية. يتم الاحتفاظ بجدول الاستلام كسجل.';

  @override
  String get scheduleEditable => 'الجدول قابل للتعديل';

  @override
  String get scheduleEditableNote =>
      'لا يزال من الممكن تحديث تعيينات أدوار الاستلام قبل بدء الجمعية.';

  @override
  String get monthlyContributionPerShareUpper => 'المساهمة الشهرية لكل حصة';

  @override
  String get enterAmountToCalculate => 'أدخل مبلغًا لإجراء الحساب';

  @override
  String amountDividedByShares(Object amount, Object shares) {
    return '$amount د.أ ÷ ⁨$shares⁩ حصة';
  }

  @override
  String get contributionCalculatedAutomatically =>
      'تُحسب المساهمة تلقائيًا من مبلغ الاستلام وإجمالي الحصص.';

  @override
  String get receivingAmountUpper => 'مبلغ الاستلام';

  @override
  String get notEntered => 'غير مُدخل';

  @override
  String get sharesCyclesUpper => 'الحصص / الدورات';

  @override
  String get previewCalculationNote =>
      'هذا حساب تقديري. سيتحقق الخادم من جميع المبالغ قبل الإنشاء.';

  @override
  String ownerWithName(Object name) {
    return 'المالك: ⁨$name⁩';
  }

  @override
  String get fillingProgressUpper => 'تقدّم الامتلاء';

  @override
  String sharesFilledOf(Object filled, Object total) {
    return '$filled من ⁨$total⁩ حصة مشغولة';
  }

  @override
  String get monthlyContributionUpper => 'المساهمة الشهرية';

  @override
  String get perShare => 'لكل حصة';

  @override
  String get eachCycle => 'كل دورة';

  @override
  String monthsCount(Object months) {
    return '$months شهرًا';
  }

  @override
  String approvedMembersCount(Object count) {
    return '$count أعضاء معتمدون';
  }

  @override
  String sharesFraction(Object filled, Object total) {
    return '$filled/⁨$total⁩ حصة';
  }

  @override
  String get review => 'مراجعة';

  @override
  String get invitationDeclinedTitle => 'تم رفض الدعوة';

  @override
  String get invitationDeclinedNote =>
      'لقد رفضت دعوة هذه الجمعية. لم يتم إنشاء أي عضوية.';

  @override
  String get youAreTheOwner => 'أنت المالك';

  @override
  String get activeMember => 'عضو نشط';

  @override
  String get activeMemberNote =>
      'أنت عضو معتمد في هذه الجمعية. أدوات الإدارة متاحة للمالك فقط.';

  @override
  String get noSharesAvailableTitle => 'لا توجد حصص متاحة';

  @override
  String get jam3eteFullNote =>
      'هذه الجمعية مكتملة العدد حاليًا. لا يمكن تقديم طلب انضمام.';

  @override
  String get notAcceptingJoinRequestsGroup =>
      'لا تقبل هذه الجمعية طلبات الانضمام.';

  @override
  String sharesCurrentlyAvailableApproval(Object count) {
    return '$count حصة (حصص) متاحة حاليًا. موافقة المالك مطلوبة.';
  }

  @override
  String get joinRequestPending => 'طلب الانضمام قيد الانتظار';

  @override
  String get ownerReviewingRequest => 'يراجع مالك الجمعية طلبك.';

  @override
  String requestedSharesValue(Object count) {
    return 'الحصص المطلوبة: ⁨$count⁩';
  }

  @override
  String get openManagement => 'فتح الإدارة';

  @override
  String get privateInvitation => 'دعوة خاصة';

  @override
  String get privateInvitationNote =>
      'راجع تفاصيل الجمعية قبل قبول هذه الدعوة أو رفضها.';

  @override
  String get jam3eteDetailsUpper => 'تفاصيل الجمعية';

  @override
  String get receivingAmount => 'مبلغ الاستلام';

  @override
  String get totalShares => 'إجمالي الحصص';

  @override
  String get monthlyCycles => 'الدورات الشهرية';

  @override
  String get notSelected => 'غير محدد';

  @override
  String get reviewTrainingNotice =>
      'وضع التدريب — جميع الأنشطة المالية محاكاة. سيتحقق الخادم من كل قيمة قبل الإنشاء النهائي.';

  @override
  String get calculationUnavailable => 'الحساب غير متاح';

  @override
  String get returnToFormReviewFinancial =>
      'عُد إلى نموذج الإنشاء وراجع المعلومات المالية.';

  @override
  String get backendValidationRequired => 'يلزم تحقق الخادم';

  @override
  String get notProvided => 'غير مُقدّم';

  @override
  String get readyForReviewUpper => 'جاهزة للمراجعة';

  @override
  String get reviewBeforeCreation => 'راجع قبل الإنشاء';

  @override
  String get accessiblePrivateCode =>
      'يمكن الوصول إليها باستخدام رمز خاص أو دعوة.';

  @override
  String get visibleInPublicDirectory => 'تظهر في دليل الجمعيات العامة.';

  @override
  String get reviewAllCarefully =>
      'راجع جميع المعلومات بعناية. لم يتم إنشاء أي شيء بعد.';

  @override
  String get joinCode => 'رمز الانضمام';

  @override
  String get shareCodeWithInvitees =>
      'شارك هذا الرمز مع الأشخاص الذين تريد دعوتهم.';

  @override
  String jam3eteJoinCodeSemantic(Object code) {
    return 'رمز الانضمام إلى الجمعية ⁨$code⁩';
  }

  @override
  String get copied => 'تم النسخ';

  @override
  String get membersCanFindPublic =>
      'يمكن للأعضاء العثور على هذه الجمعية في دليل الجمعيات العامة.';

  @override
  String get shareJam3ete => 'مشاركة الجمعية';

  @override
  String get joinCodeUnavailable => 'رمز الانضمام غير متاح حاليًا.';

  @override
  String get jam3eteCreatedSuccessfully => 'تم إنشاء الجمعية بنجاح';

  @override
  String get jam3eteCreated => 'تم إنشاء الجمعية';

  @override
  String nameCreatedSuccessfully(Object name) {
    return 'تم إنشاء ⁨$name⁩ بنجاح.';
  }

  @override
  String get jam3eteTypeUpper => 'نوع الجمعية';

  @override
  String jam3eteTypeSemantic(Object type) {
    return 'نوع الجمعية: ⁨$type⁩';
  }

  @override
  String get privateJam3eteUpper => 'جمعية خاصة';

  @override
  String get codeVerifiedUpper => 'تم التحقق من الرمز';

  @override
  String get reviewConditionsBeforeJoin => 'راجع جميع الشروط قبل طلب الانضمام';

  @override
  String get validatingDoesNotConsume =>
      'لا يؤدي التحقق من هذا الرمز إلى إنشاء عضوية أو استهلاك الرمز.';

  @override
  String openNameDetails(Object name) {
    return 'فتح تفاصيل ⁨$name⁩';
  }

  @override
  String get viewDetailsTitle => 'عرض التفاصيل';

  @override
  String get ownerApprovalRequired => 'موافقة المالك مطلوبة';

  @override
  String get filterPublicJam3ete => 'تصفية الجمعيات العامة';

  @override
  String get closeFilters => 'إغلاق عوامل التصفية';

  @override
  String get any => 'أي';

  @override
  String get clearDateRange => 'مسح نطاق التاريخ';

  @override
  String get minimumAvailableShares => 'الحد الأدنى للحصص المتاحة';

  @override
  String get applyFilters => 'تطبيق عوامل التصفية';

  @override
  String get anyFutureDate => 'أي تاريخ مستقبلي';

  @override
  String get invitedBy => 'الدعوة من';

  @override
  String get requestedSharesLower => 'الحصص المطلوبة';

  @override
  String get monthlyContributionLower => 'المساهمة الشهرية';

  @override
  String amountPerShare(Object amount) {
    return '$amount د.أ / حصة';
  }

  @override
  String get plannedStart => 'البدء المخطط';

  @override
  String get invitationSent => 'تاريخ إرسال الدعوة';

  @override
  String get expires => 'تنتهي في';

  @override
  String get accept => 'قبول';

  @override
  String get noPendingInvitations => 'لا توجد دعوات قيد الانتظار';

  @override
  String get noPendingInvitationsMessage =>
      'ليس لديك أي دعوات جمعيات بانتظار ردك.';

  @override
  String get noInvitationHistory => 'لا يوجد سجل دعوات';

  @override
  String get noInvitationHistoryMessage =>
      'ستظهر هنا الدعوات المقبولة والمرفوضة والملغاة والمنتهية.';

  @override
  String get unableToLoadInvitations => 'تعذّر تحميل الدعوات';

  @override
  String get receivedInvitationsTrainingNotice =>
      'وضع التدريب — الدعوات والعضويات والحصص والمساهمات المعروضة هنا محاكاة.';

  @override
  String get selectShares => 'اختيار الحصص';

  @override
  String get chooseSharesOwnerApprove =>
      'اختر عدد الحصص التي تريد طلبها. يجب أن يوافق مالك الجمعية على طلبك.';

  @override
  String get requestedShares => 'الحصص المطلوبة';

  @override
  String get decreaseShares => 'تقليل الحصص';

  @override
  String get increaseShares => 'زيادة الحصص';

  @override
  String get contributionPerShare => 'المساهمة لكل حصة';

  @override
  String get totalMonthlyContribution => 'إجمالي المساهمة الشهرية';

  @override
  String get receivingTurnsAssignedByOwner =>
      'يعيّن مالك الجمعية أدوار الاستلام قبل بدء المجموعة.';

  @override
  String get submitJoinRequest => 'تقديم طلب الانضمام';

  @override
  String get totalSharesUpper => 'إجمالي الحصص';

  @override
  String get removeOneShare => 'إزالة حصة واحدة';

  @override
  String totalSharesCount(Object count) {
    return '$count حصة إجمالًا';
  }

  @override
  String get addOneShare => 'إضافة حصة واحدة';

  @override
  String get monthlyCyclesUpper => 'الدورات الشهرية';

  @override
  String get eachShareOneTurn =>
      'تمثّل كل حصة دور استلام واحدًا، لذا يتطابق عدد الدورات الشهرية دائمًا مع إجمالي الحصص.';

  @override
  String monthsDuration(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ شهرًا',
      few: '⁨$count⁩ أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String daysDuration(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ يومًا',
      few: '⁨$count⁩ أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get statusApproved => 'موافق عليه';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get enterContractCode => 'أدخل رمز العقد.';

  @override
  String get contractCodeInvalid => 'رمز العقد هذا غير صالح أو غير متاح.';

  @override
  String get contractCodeNoLongerUsable =>
      'لم يعد بالإمكان استخدام رمز العقد هذا.';

  @override
  String get alreadyPendingContractRequest =>
      'لديك بالفعل طلب قيد الانتظار لهذا العقد.';

  @override
  String get contractCodeRequestNotRepeatable =>
      'لم يعد من الآمن تكرار هذا الطلب. يرجى إرسال رمز العقد مرة أخرى.';

  @override
  String get tooManyContractCodeAttempts =>
      'محاولات كثيرة لإدخال رمز العقد. يرجى المحاولة لاحقًا.';

  @override
  String get couldNotSendRequestConnection =>
      'تعذّر إرسال طلبك. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get couldNotSendRequest => 'تعذّر إرسال طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String get somethingWentWrongTryAgain =>
      'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get requestSentToLandlord =>
      'تم إرسال طلبك إلى المؤجّر للتحقق من اسم المستخدم.';

  @override
  String get historyContractCreated => 'إنشاء العقد';

  @override
  String get historyTenantLink => 'ربط المستأجر';

  @override
  String get historyTenantReview => 'مراجعة المستأجر';

  @override
  String get historyContractRevision => 'تعديل العقد';

  @override
  String get historyStatusChange => 'تغيير الحالة';

  @override
  String get historyTermination => 'الإنهاء';

  @override
  String get historyPaymentStatus => 'حالة الدفعة';

  @override
  String get historyContractActivity => 'نشاط العقد';

  @override
  String get contractNoAccess => 'ليس لديك صلاحية الوصول إلى هذا العقد.';

  @override
  String get rentalContractNotFound => 'تعذّر العثور على عقد الإيجار هذا.';

  @override
  String get couldNotConnectDarra =>
      'تعذّر الاتصال بـ DARRA. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get couldNotLoadContractDetails => 'تعذّر تحميل تفاصيل العقد.';

  @override
  String get contractDetailsInconsistent =>
      'تفاصيل العقد غير متسقة. حدّث الشاشة وحاول مرة أخرى.';

  @override
  String get contractDetailsServiceUnavailable =>
      'خدمة تفاصيل العقد غير متاحة مؤقتًا. حاول مرة أخرى.';

  @override
  String get contractNameRequired => 'اسم العقد مطلوب.';

  @override
  String get startDateRequired => 'تاريخ البدء مطلوب.';

  @override
  String get endDateRequired => 'تاريخ الانتهاء مطلوب.';

  @override
  String get endDateAfterStart => 'يجب أن يكون تاريخ الانتهاء بعد تاريخ البدء.';

  @override
  String get monthlyRentPositive => 'يجب أن يكون الإيجار الشهري أكبر من صفر.';

  @override
  String get paymentFrequencyRequired => 'تكرار الدفع مطلوب.';

  @override
  String get propertyNameRequired => 'اسم العقار مطلوب.';

  @override
  String get propertyTypeRequired => 'نوع العقار مطلوب.';

  @override
  String get governorateRequired => 'المحافظة مطلوبة.';

  @override
  String get cityAreaRequired => 'المدينة أو المنطقة مطلوبة.';

  @override
  String get detailedAddressRequired => 'العنوان التفصيلي مطلوب.';

  @override
  String get roomsPositive => 'يجب أن يكون عدد الغرف أكبر من صفر.';

  @override
  String get bathroomsPositive => 'يجب أن يكون عدد الحمّامات أكبر من صفر.';

  @override
  String get propertyAreaPositive => 'يجب أن تكون مساحة العقار أكبر من صفر.';

  @override
  String get enterUpfrontAmountReceived => 'أدخل المبلغ المقدّم المُستلم.';

  @override
  String get latestRevisionMustLoad =>
      'يجب تحميل أحدث نسخة من العقد قبل المراجعة.';

  @override
  String get contractNoLongerEditable =>
      'لم يعد هذا العقد متاحًا لتعديل المؤجّر.';

  @override
  String get editContractIdMissing => 'معرّف العقد مفقود.';

  @override
  String get editContractDisplayIdMissing => 'معرّف العرض الخاص بالعقد مفقود.';

  @override
  String get editNotReturnedWithNotes =>
      'العقد ليس في حالة RETURNED_WITH_NOTES.';

  @override
  String get editRevisionPositive => 'يجب أن يكون رقم النسخة أكبر من صفر.';

  @override
  String get editPermissionNotGranted => 'لم يمنح الخادم إذن التعديل للمؤجّر.';

  @override
  String get editTenantReturnRevisionPositive =>
      'يجب أن يكون رقم نسخة إرجاع المستأجر أكبر من صفر.';

  @override
  String get editTenantReturnRevisionMismatch =>
      'لا تتطابق نسخة إرجاع المستأجر مع النسخة القابلة للتعديل.';

  @override
  String get editMustIncludeTenantNotes =>
      'يجب أن يتضمن العقد المُرجع أحدث ملاحظات المستأجر.';

  @override
  String get editPaymentPreviewInvalid =>
      'معاينة الدفع الواردة من الخادم غير صالحة.';

  @override
  String get editContractNameMissing => 'اسم العقد مفقود.';

  @override
  String get editEndDateAfterStart =>
      'يجب أن يكون تاريخ انتهاء العقد بعد تاريخ البدء.';

  @override
  String get editUpfrontPositive =>
      'يجب أن يكون المبلغ المقدّم أكبر من صفر عند تحديده كمُستلم.';

  @override
  String get editPropertyNameMissing => 'اسم العقار مفقود.';

  @override
  String get editGovernorateMissing => 'محافظة العقار مفقودة.';

  @override
  String get editCityMissing => 'مدينة العقار أو منطقته مفقودة.';

  @override
  String get editAddressMissing => 'العنوان التفصيلي للعقار مفقود.';

  @override
  String get editRoomsPositive => 'يجب أن يكون عدد غرف العقار أكبر من صفر.';

  @override
  String get editBathroomsPositive =>
      'يجب أن يكون عدد حمّامات العقار أكبر من صفر.';

  @override
  String get reviewChanges => 'مراجعة التغييرات';

  @override
  String get saveAndGenerateCodeUpper => 'حفظ وإنشاء الرمز';

  @override
  String get resubmitToTenantUpper => 'إعادة الإرسال إلى المستأجر';

  @override
  String get reviewCompleteContract => 'راجع العقد بالكامل قبل إنشائه.';

  @override
  String get reviewCorrectedRevision =>
      'راجع النسخة المصحّحة قبل إعادة إرسالها إلى المستأجر.';

  @override
  String get schedulePreviewLocal =>
      'هذا الجدول معاينة محلية. سيحسب الخادم الجدول المعتمد عند إرسال العقد.';

  @override
  String get schedulePreviewInvalidDraft =>
      'لا يمكن معاينة جدول الدفعات حتى تصبح مسودة العقد صالحة.';

  @override
  String get upfrontRemainderNote =>
      'يحتوي المبلغ المقدّم على باقٍ. لن يفترض DARRA كيف يغيّر هذا الباقي الاقتطاع الأول أو الجدول اللاحق.';

  @override
  String get upfrontCoversPeriodNote =>
      'يبدو أن المبلغ المقدّم يغطي فترة العقد بالكامل. سيؤكد الخادم التغطية المعتمدة عند الإرسال.';

  @override
  String get scheduleCannotDetermineNote =>
      'لا يمكن تحديد الجدول المحلي الكامل دون افتراض قاعدة غير مدعومة لحدود التقويم أو الفترات الجزئية. سيتحقق الخادم من الجدول المعتمد.';

  @override
  String get notAvailable => 'غير متاح';

  @override
  String get subUpfrontNegative =>
      'لا يمكن أن يكون المبلغ المقدّم المعتمد سالبًا.';

  @override
  String get subCoverageNegative =>
      'لا يمكن أن تكون تغطية الأشهر الكاملة المعتمدة سالبة.';

  @override
  String get subRemainderNegative =>
      'لا يمكن أن يكون باقي المبلغ المقدّم المعتمد سالبًا.';

  @override
  String get subUpfrontWhileNotReceived =>
      'أرجع الخادم مبلغًا مقدّمًا رغم أنه غير مُستلم.';

  @override
  String get subInvalidUpfront =>
      'أرجع الخادم مبلغًا مقدّمًا مُستلمًا غير صالح.';

  @override
  String get subScheduleSequencePositive =>
      'يجب أن يكون تسلسل الجدول أكبر من صفر.';

  @override
  String get subScheduleAmountPositive =>
      'يجب أن يكون مبلغ الجدول أكبر من صفر.';

  @override
  String get subSchedulePeriodInvalid =>
      'لا يمكن أن تكون نهاية فترة الجدول قبل بدايتها.';

  @override
  String get subScheduleStatusRequired => 'حالة الجدول مطلوبة.';

  @override
  String get subShareLinkMissing => 'رابط المشاركة من الخادم مفقود.';

  @override
  String get subCodeMissing =>
      'أشار الخادم إلى توفر رمز العقد لكنه لم يُرجع أي رمز.';

  @override
  String get subCreatedIdMissing => 'معرّف العقد المُنشأ مفقود.';

  @override
  String get subCreatedDisplayIdMissing => 'معرّف العرض للعقد المُنشأ مفقود.';

  @override
  String get subCreatedNameMissing => 'اسم العقد المُنشأ مفقود.';

  @override
  String get subCreatedMustBeDraft =>
      'يجب أن يُرجع العقد المُنشأ الحالة DRAFT.';

  @override
  String get subCreatedRevisionPositive =>
      'يجب أن يكون رقم نسخة العقد المُنشأ أكبر من صفر.';

  @override
  String get subCreatedRentPositive =>
      'يجب أن يكون الإيجار الشهري للعقد المُنشأ أكبر من صفر.';

  @override
  String get subCreatedFrequencyUnsupported =>
      'أرجع العقد المُنشأ تكرار دفع غير مدعوم.';

  @override
  String get subCreatedScheduledAmountPositive =>
      'يجب أن يكون مبلغ الدفعة المجدولة للعقد المُنشأ أكبر من صفر.';

  @override
  String get subCreatedEndAfterStart =>
      'يجب أن يكون تاريخ انتهاء العقد المُنشأ بعد تاريخ البدء.';

  @override
  String get subScheduleSequenceInvalid => 'تسلسل الجدول المعتمد غير صالح.';

  @override
  String get subResubmittedIdMissing => 'معرّف العقد المُعاد إرساله مفقود.';

  @override
  String get subResubmittedMustWait =>
      'يجب أن يُرجع العقد المُعاد إرساله الحالة WAITING_FOR_TENANT_REVIEW.';

  @override
  String get subResubmittedRevisionPositive =>
      'يجب أن يكون رقم نسخة العقد المُعاد إرساله أكبر من صفر.';

  @override
  String get subResubmittedAmountPositive =>
      'يجب أن يكون مبلغ الدفعة المجدولة المُعاد إرسالها أكبر من صفر.';

  @override
  String get reviewContractDetailsBeforeContinuing =>
      'راجع تفاصيل العقد قبل المتابعة.';

  @override
  String get subCreateRequiresCreateDraft =>
      'يتطلب الإرسال بوضع الإنشاء مسودة عقد بوضع الإنشاء.';

  @override
  String get subResubmitRequiresEditDraft =>
      'يتطلب الإرسال بوضع إعادة الإرسال مسودة عقد بوضع التعديل.';

  @override
  String get subValidContractIdRequired =>
      'يلزم معرّف عقد صالح لإعادة الإرسال.';

  @override
  String get subOnlyReturnedCanResubmit =>
      'لا يمكن إعادة إرسال إلا العقد المُرجع مع ملاحظات من هذا المسار.';

  @override
  String get subValidRevisionRequired =>
      'يلزم رقم نسخة صالح من الخادم لإعادة الإرسال.';

  @override
  String get subSuccessExpected =>
      'كان من المتوقع تلقي استجابة ناجحة من الخادم.';

  @override
  String subUnexpectedCode(Object code) {
    return 'رمز استجابة غير متوقع من الخادم: ⁨$code⁩.';
  }

  @override
  String subUnsupportedStatus(Object value) {
    return 'حالة عقد إيجار غير مدعومة: ⁨$value⁩.';
  }

  @override
  String subExpectedObject(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" كائنًا.';
  }

  @override
  String subExpectedList(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" قائمة.';
  }

  @override
  String subExpectedObjectItems(Object key) {
    return 'كان من المتوقع أن تكون عناصر \"⁨$key⁩\" كائنات.';
  }

  @override
  String subExpectedValue(Object key) {
    return 'كان من المتوقع أن يحتوي \"⁨$key⁩\" على قيمة.';
  }

  @override
  String subExpectedBoolean(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" قيمة منطقية.';
  }

  @override
  String subExpectedInteger(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" عددًا صحيحًا.';
  }

  @override
  String subExpectedNumber(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" رقمًا.';
  }

  @override
  String subExpectedDate(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" تاريخًا صالحًا.';
  }

  @override
  String subExpectedNullOrDate(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" فارغًا أو تاريخًا صالحًا.';
  }

  @override
  String subExpectedTimestamp(Object key) {
    return 'كان من المتوقع أن يكون \"⁨$key⁩\" طابعًا زمنيًا صالحًا.';
  }

  @override
  String get terminationReviewNotAllowed =>
      'غير مسموح لك بمراجعة طلب الإنهاء هذا.';

  @override
  String get terminationRequestNotFound => 'تعذّر العثور على طلب الإنهاء هذا.';

  @override
  String get terminationAlreadyDecided =>
      'تم البتّ في طلب الإنهاء هذا مسبقًا. سيتم تحميل أحدث حالة.';

  @override
  String get contractStatusChangedBeforeDecision =>
      'تغيّرت حالة العقد قبل إتمام هذا القرار. سيتم تحميل أحدث حالة.';

  @override
  String get terminationInfoInconsistent =>
      'معلومات طلب الإنهاء غير متسقة. عُد إلى العقد وحاول مرة أخرى.';

  @override
  String get terminationRequestTemporarilyUnavailable =>
      'طلب الإنهاء غير متاح مؤقتًا. حاول مرة أخرى.';

  @override
  String get terminationServiceUnavailable =>
      'خدمة الإنهاء غير متاحة مؤقتًا. حاول مرة أخرى.';

  @override
  String get couldNotCompleteTerminationReview =>
      'تعذّر إكمال مراجعة الإنهاء. حاول مرة أخرى.';

  @override
  String get propertyApartment => 'شقة';

  @override
  String get propertyStudio => 'استوديو';

  @override
  String get propertyHouse => 'منزل';

  @override
  String get propertyVilla => 'فيلا';

  @override
  String get propertyOther => 'أخرى';

  @override
  String get frequencyEveryMonth => 'كل شهر';

  @override
  String get frequencyEvery3Months => 'كل 3 أشهر';

  @override
  String get frequencyEvery6Months => 'كل 6 أشهر';

  @override
  String get frequency1Month => 'شهر واحد';

  @override
  String get frequency3Months => '3 أشهر';

  @override
  String get frequency6Months => '6 أشهر';

  @override
  String get roleLandlord => 'المؤجّر';

  @override
  String get roleTenant => 'المستأجر';

  @override
  String get statusWaitingTenantVerification => 'بانتظار التحقق من المستأجر';

  @override
  String get statusTenantVerificationRejected => 'تم رفض التحقق من المستأجر';

  @override
  String get statusWaitingTenantReview => 'بانتظار مراجعة المستأجر';

  @override
  String get statusReturnedWithNotes => 'أُعيد مع ملاحظات';

  @override
  String get statusExpired => 'منتهي';

  @override
  String get statusTerminationRequested => 'طُلب الإنهاء';

  @override
  String get statusTerminationRejected => 'رُفض الإنهاء';

  @override
  String get statusTerminated => 'تم الإنهاء';

  @override
  String get contractReview => 'مراجعة العقد';

  @override
  String get paymentIssue => 'مشكلة في الدفع';

  @override
  String get terminationRequest => 'طلب إنهاء';

  @override
  String get reviewInfoTryAgain => 'راجع المعلومات وحاول مرة أخرى.';

  @override
  String get contractReviewNoAccess =>
      'ليس لديك صلاحية الوصول إلى مراجعة العقد هذه.';

  @override
  String get couldNotLoadContractReview =>
      'تعذّر تحميل مراجعة العقد هذه. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get contractReviewAlreadyProcessed =>
      'تمت معالجة مراجعة العقد هذه مسبقًا.';

  @override
  String get newerRevisionAvailable =>
      'تتوفر نسخة أحدث من العقد. راجع أحدث نسخة.';

  @override
  String get contractStateChangedLatestLoaded =>
      'تغيّرت حالة العقد. سيتم تحميل أحدث معلومات المراجعة.';

  @override
  String get contractReviewDataInconsistent =>
      'بيانات مراجعة العقد غير متسقة. حدّث الشاشة وحاول مرة أخرى.';

  @override
  String get contractReviewServiceUnavailable =>
      'خدمة مراجعة العقود غير متاحة مؤقتًا. حاول مرة أخرى.';

  @override
  String get somethingWentWrongTry => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get errorSessionNoLongerAvailable =>
      'لم تعد جلستك متاحة. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get verificationNoAccess =>
      'ليس لديك صلاحية الوصول إلى طلب التحقق هذا.';

  @override
  String get verificationNotFound => 'تعذّر العثور على طلب التحقق هذا.';

  @override
  String get verificationAlreadyProcessed =>
      'تمت معالجة طلب التحقق هذا مسبقًا.';

  @override
  String get verificationNoLongerAvailable =>
      'لم يعد طلب التحقق هذا متاحًا لاتخاذ قرار.';

  @override
  String get verificationResponseMismatch =>
      'لا تتطابق استجابة التحقق مع الطلب الحالي.';

  @override
  String get validContractIdRequired => 'يلزم معرّف عقد صالح.';

  @override
  String get backendDifferentContract => 'أرجع الخادم بيانات لعقد مختلف.';

  @override
  String editableDataInconsistent(Object errors) {
    return 'بيانات العقد القابلة للتعديل غير متسقة: ⁨$errors⁩';
  }

  @override
  String editableResponseInvalidDetail(Object detail) {
    return 'استجابة العقد القابل للتعديل غير صالحة: ⁨$detail⁩';
  }

  @override
  String get editableResponseInvalid =>
      'استجابة العقد القابل للتعديل غير صالحة.';

  @override
  String get contractCouldNotLoadForEditing => 'تعذّر تحميل العقد للتعديل.';

  @override
  String get noPermissionEditContract => 'ليس لديك إذن بتعديل هذا العقد.';

  @override
  String get rentalContractCouldNotBeFound => 'تعذّر العثور على عقد الإيجار.';

  @override
  String get contractNoLongerAvailableEditing =>
      'لم يعد هذا العقد متاحًا للتعديل.';

  @override
  String get latestRevisionTemporarilyUnavailable =>
      'أحدث نسخة من العقد غير متاحة مؤقتًا.';

  @override
  String get checkConnectionLoadContract =>
      'تحقّق من اتصالك وحاول تحميل العقد مرة أخرى.';

  @override
  String get contractCouldNotLoadNow =>
      'تعذّر تحميل العقد الآن. يرجى المحاولة مرة أخرى.';

  @override
  String get contractCodeUnavailable => 'رمز العقد غير متاح.';

  @override
  String get contractCodeCouldNotCopy => 'تعذّر نسخ رمز العقد.';

  @override
  String get applicationLinkUnavailable => 'رابط التطبيق غير متاح.';

  @override
  String get applicationLinkCouldNotCopy => 'تعذّر نسخ رابط التطبيق.';

  @override
  String get contractSharingInfoUnavailable =>
      'معلومات مشاركة العقد غير متاحة.';

  @override
  String get contractCouldNotBeShared => 'تعذّرت مشاركة العقد.';

  @override
  String get contractSavedSuccessfully => 'تم حفظ العقد بنجاح.';

  @override
  String get contractUpdatedSentToTenant =>
      'تم تحديث العقد وإرساله إلى المستأجر للمراجعة.';

  @override
  String get invalidContractResponse =>
      'تلقّى DARRA استجابة عقد غير صالحة من الخادم.';

  @override
  String get savedContractMismatch =>
      'لا تتطابق استجابة العقد المحفوظ مع العقد الذي تمت مراجعته.';

  @override
  String get savedDatesMismatch =>
      'لا تتطابق تواريخ العقد المحفوظ مع العقد الذي تمت مراجعته.';

  @override
  String get savedRentMismatch =>
      'لا يتطابق الإيجار الشهري المحفوظ مع العقد الذي تمت مراجعته.';

  @override
  String get savedFrequencyMismatch =>
      'لا يتطابق تكرار الدفع المحفوظ مع العقد الذي تمت مراجعته.';

  @override
  String get unexpectedScheduledAmount =>
      'أرجع الخادم مبلغ دفعة مجدولة غير متوقع.';

  @override
  String get savedUpfrontStateMismatch =>
      'لا تتطابق حالة الدفعة المقدّمة المحفوظة مع العقد الذي تمت مراجعته.';

  @override
  String get savedUpfrontAmountMismatch =>
      'لا يتطابق المبلغ المقدّم المحفوظ مع العقد الذي تمت مراجعته.';

  @override
  String get resubmissionDifferentContract =>
      'تخص استجابة إعادة الإرسال عقدًا مختلفًا.';

  @override
  String get noNewerRevision => 'لم يُرجع الخادم نسخة أحدث من العقد.';

  @override
  String get submissionNotPreparedSafely =>
      'تعذّر إعداد إرسال العقد بشكل آمن. يرجى إرسال العقد مرة أخرى.';

  @override
  String get contractCouldNotSaveNow =>
      'تعذّر حفظ العقد الآن. يرجى المحاولة مرة أخرى.';

  @override
  String get previousSubmissionProcessing =>
      'لا يزال الإرسال السابق قيد المعالجة. يرجى المحاولة مرة أخرى.';

  @override
  String get submissionNotRepeatable => 'لم يعد من الآمن تكرار هذا الإرسال.';

  @override
  String get enterTerminationReason => 'أدخل سببًا لطلب الإنهاء.';

  @override
  String get terminationNotAllowed => 'غير مسموح لك بطلب إنهاء هذا العقد.';

  @override
  String get terminationAlreadyPending =>
      'يوجد بالفعل طلب إنهاء قيد الانتظار لهذا العقد.';

  @override
  String get terminationNotRepeatable =>
      'لم يعد من الآمن تكرار هذا الطلب. يرجى إرسال طلب الإنهاء مرة أخرى.';

  @override
  String get contractChangedTermination =>
      'تغيّر العقد ولم يعد بالإمكان استخدام طلب الإنهاء هذا.';

  @override
  String get terminationInfoNotDisplayed =>
      'تعذّر عرض معلومات الإنهاء بشكل آمن.';

  @override
  String get terminationCouldNotSendConnection =>
      'تعذّر إرسال طلب الإنهاء. تحقّق من اتصالك.';

  @override
  String get terminationTemporarilyUnavailable =>
      'إنهاء العقد غير متاح مؤقتًا. يرجى المحاولة مرة أخرى.';

  @override
  String get terminationCouldNotComplete =>
      'تعذّر إكمال طلب الإنهاء. يرجى المحاولة مرة أخرى.';

  @override
  String get terminationProcessingUnknown =>
      'حدث خطأ أثناء معالجة طلب الإنهاء.';

  @override
  String get rentalsNotAllowed => 'غير مسموح لك بالوصول إلى الإيجارات.';

  @override
  String get rentalInfoNotDisplayed => 'تعذّر عرض معلومات الإيجار بشكل آمن.';

  @override
  String get rentalsTemporarilyUnavailable =>
      'الإيجارات غير متاحة مؤقتًا. يرجى المحاولة مرة أخرى.';

  @override
  String get rentalInfoCouldNotLoadConnection =>
      'تعذّر تحميل معلومات الإيجار. تحقّق من اتصالك.';

  @override
  String get rentalsLoadUnknown => 'حدث خطأ أثناء تحميل إيجاراتك.';

  @override
  String get contractApprovedSuccessfully => 'تمت الموافقة على العقد بنجاح.';

  @override
  String get contractReturnedToLandlord =>
      'تمت إعادة العقد إلى المؤجّر مع ملاحظاتك.';

  @override
  String get contractReviewRefreshed =>
      'تم تحديث مراجعة العقد هذه إلى أحدث حالة.';

  @override
  String get contractStateChangedReviewLoaded =>
      'تغيّرت حالة العقد. تم تحميل أحدث مراجعة.';

  @override
  String get contractReviewResponseMismatch =>
      'لا تتطابق استجابة مراجعة العقد مع العقد المطلوب.';

  @override
  String get tenantUsernameApproved =>
      'تمت الموافقة على اسم مستخدم المستأجر. أصبح العقد جاهزًا لمراجعة المستأجر.';

  @override
  String get tenantUsernameRejected => 'تم رفض طلب اسم مستخدم المستأجر.';

  @override
  String get verificationRefreshed => 'تم تحديث طلب التحقق هذا إلى أحدث حالة.';

  @override
  String get verificationResponseRecordMismatch =>
      'لا تتطابق استجابة التحقق مع السجل المطلوب.';

  @override
  String minutesAgoLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل ⁨$count⁩ دقيقة',
      few: 'قبل ⁨$count⁩ دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String hoursAgoLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل ⁨$count⁩ ساعة',
      few: 'قبل ⁨$count⁩ ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String daysAgoLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل ⁨$count⁩ يومًا',
      few: 'قبل ⁨$count⁩ أيام',
      two: 'قبل يومين',
      one: 'قبل يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get tenantVerificationUpper => 'التحقق من المستأجر';

  @override
  String get contractReviewUpper => 'مراجعة العقد';

  @override
  String get changesRequestedUpper => 'مطلوب تعديلات';

  @override
  String get paymentAttentionUpper => 'تنبيه دفع';

  @override
  String get view => 'عرض';

  @override
  String get terminationRequestUpper => 'طلب إنهاء';

  @override
  String get justNow => 'الآن';

  @override
  String get otherParty => 'الطرف الآخر';

  @override
  String get notLinkedYet => 'لم يتم الربط بعد';

  @override
  String get monthlyRent => 'الإيجار الشهري';

  @override
  String get paymentCycle => 'دورة الدفع';

  @override
  String get viewContract => 'عرض العقد';

  @override
  String frequencyEveryNMonths(Object months) {
    return 'كل ⁨$months⁩ أشهر';
  }

  @override
  String get haveContractCodeUpper => 'لديك رمز عقد؟';

  @override
  String get requestAccessSharedRental =>
      'اطلب الوصول إلى عقد إيجار تمت مشاركته معك.';

  @override
  String get enterContractCodeHint => 'أدخل رمز العقد';

  @override
  String get contractDetailsPrivateUntilVerified =>
      'تبقى تفاصيل العقد خاصة حتى يتحقق المؤجّر من حسابك.';

  @override
  String get contractCodeRequestsUnavailable =>
      'طلبات رمز العقد غير متاحة حاليًا لحسابك.';

  @override
  String get requestSentSuccessfully => 'تم إرسال طلبك بنجاح.';

  @override
  String get couldNotSendYourRequest => 'تعذّر إرسال طلبك.';

  @override
  String get myRentals => 'إيجاراتي';

  @override
  String get rentalManagementUpper => 'إدارة الإيجارات';

  @override
  String get manageYourRentals => 'أدِر إيجاراتك';

  @override
  String get rentalsHomeIntro =>
      'أنشئ اتفاقيات الإيجار المحاكاة وأدِرها مع أدوار ومراجعات ودفعات وتتبّع واضح لحالة العقد.';

  @override
  String get addNewContractUpper => 'إضافة عقد جديد';

  @override
  String get noRentalContractsYet => 'ليس لديك أي عقود إيجار بعد.';

  @override
  String get noRentalsAsLandlord => 'ليس لديك أي إيجارات كمؤجّر.';

  @override
  String get noRentalsAsTenant => 'ليس لديك أي إيجارات كمستأجر.';

  @override
  String get couldNotLoadRentalInfo => 'تعذّر تحميل معلومات الإيجار الخاصة بك.';

  @override
  String get rentalsTrainingNotice =>
      'وضع التدريب - جميع أنشطة الإيجار محاكاة.';

  @override
  String get viewContractUpper => 'عرض العقد';

  @override
  String get goToRentalsHomeUpper => 'الانتقال إلى الإيجارات';

  @override
  String get contractCodeCopied => 'تم نسخ رمز العقد.';

  @override
  String get applicationLinkCopied => 'تم نسخ رابط التطبيق.';

  @override
  String shareItem(Object name) {
    return 'مشاركة ⁨$name⁩';
  }

  @override
  String darraRentalContractWithId(Object id) {
    return 'عقد إيجار DARRA ⁨$id⁩';
  }

  @override
  String get darraRentalContract => 'عقد إيجار DARRA';

  @override
  String contractCodeLine(Object code) {
    return 'رمز العقد: ⁨$code⁩';
  }

  @override
  String get applicationLinkLabel => 'رابط التطبيق:';

  @override
  String get shareUseCodeOrLink =>
      'استخدم رمز العقد أو رابط التطبيق في DARRA لبدء عملية التحقق من المستأجر.';

  @override
  String get shareUseLink =>
      'استخدم رابط التطبيق في DARRA لبدء عملية التحقق من المستأجر.';

  @override
  String get contractHiddenUntilApproved =>
      'تبقى تفاصيل العقد مخفية حتى يوافق المؤجّر على اسم مستخدم المستأجر.';

  @override
  String get shareCodeWithTenant =>
      'شارك رمز العقد أو رابط التطبيق مع المستأجر لبدء عملية التحقق.';

  @override
  String get contractSummary => 'ملخص العقد';

  @override
  String get contract => 'العقد';

  @override
  String get contractId => 'معرّف العقد';

  @override
  String get singleUseContractCodeUpper => 'رمز عقد للاستخدام مرة واحدة';

  @override
  String get codeUnavailableUpper => 'الرمز غير متاح';

  @override
  String get copyContractCode => 'نسخ رمز العقد';

  @override
  String get contractCodeUnavailableReturn =>
      'رمز العقد غير متاح. عُد إلى العقد وحاول لاحقًا.';

  @override
  String get shareWithTenant => 'المشاركة مع المستأجر';

  @override
  String get copyLinkUpper => 'نسخ الرابط';

  @override
  String get tenantVerificationNext => 'الخطوة التالية: التحقق من المستأجر';

  @override
  String get tenantNoDetailsUntilApproved =>
      'لن يرى المستأجر تفاصيل العقد حتى توافق على اسم المستخدم الذي يستخدم هذا الرمز.';

  @override
  String get tenantCannotVerifyWithoutCode =>
      'لا يمكن للمستأجر بدء التحقق عبر الرمز حتى يتوفر رمز عقد صالح.';

  @override
  String get contractTrainingNotice =>
      'وضع التدريب: هذا العقد وجدول دفعاته وجميع الأنشطة المالية محاكاة.';

  @override
  String get contractResultNotAvailable => 'نتيجة العقد غير متاحة';

  @override
  String get contractResultNotAvailableMessage =>
      'لم تعد نتيجة العقد المحفوظ متاحة على هذا الجهاز. عُد إلى الإيجارات لفتح عقودك.';

  @override
  String get approveUsername => 'الموافقة على اسم المستخدم';

  @override
  String confirmIntendedTenant(Object username) {
    return 'هل تؤكد أن ⁨$username⁩ هو المستأجر المقصود؟';
  }

  @override
  String get isIntendedTenantAccount => 'هل هذا هو حساب المستأجر المقصود؟';

  @override
  String get userEnteredContractCode =>
      'أدخل أحد المستخدمين رمز العقد لهذا الإيجار. أكّد اسم المستخدم قبل أن يمكن مراجعة العقد.';

  @override
  String get usernameApprovedReady =>
      'تمت الموافقة على اسم المستخدم هذا وأصبح العقد جاهزًا لمراجعة المستأجر.';

  @override
  String get usernameRejectedReadOnly =>
      'تم رفض طلب اسم المستخدم هذا وأصبح للقراءة فقط.';

  @override
  String get requestStatusUpper => 'حالة الطلب';

  @override
  String get property => 'العقار';

  @override
  String get openContractUpper => 'فتح العقد';

  @override
  String get usernameLinkedNote =>
      'تم ربط اسم المستخدم كحساب المستأجر. يمكن للمستأجر الآن فتح مراجعة العقد الكاملة. لا يعني ذلك الموافقة على العقد نيابةً عن المستأجر.';

  @override
  String get usernameRejectedNote =>
      'تم رفض طلب اسم المستخدم هذا. لم يتم ربط الحساب كمستأجر، ولا يحصل على صلاحية الوصول إلى العقد من خلال هذا الطلب.';

  @override
  String get approvingUsernameNote =>
      'تؤدي الموافقة على اسم المستخدم هذا إلى ربط الحساب كمستأجر والسماح له بفتح مراجعة العقد الكاملة. لا يعني ذلك الموافقة على العقد نيابةً عن المستأجر.';

  @override
  String get approvingUpper => 'جارٍ الموافقة...';

  @override
  String get approveUsernameUpper => 'الموافقة على اسم المستخدم';

  @override
  String get rejectingUpper => 'جارٍ الرفض...';

  @override
  String get rejectUsernameUpper => 'رفض اسم المستخدم';

  @override
  String get approvedReadyForReview => 'تمت الموافقة — جاهز لمراجعة المستأجر';

  @override
  String get rejectedNotLinked => 'مرفوض — لم يتم ربط اسم المستخدم';

  @override
  String get backToRentalsUpper => 'العودة إلى الإيجارات';

  @override
  String get rejectUsername => 'رفض اسم المستخدم';

  @override
  String get rejectUsernameQuestion => 'هل تريد رفض طلب اسم المستخدم هذا؟';

  @override
  String get reasonOptional => 'السبب (اختياري)';

  @override
  String get reasonHint => 'أضف سببًا مختصرًا لهذا القرار.';

  @override
  String get verificationTrainingNotice =>
      'وضع التدريب: يستخدم طلب التحقق هذا وأنشطة الإيجار بيانات محاكاة فقط.';

  @override
  String get accessNotAvailable => 'الوصول غير متاح';

  @override
  String get requestNotFound => 'الطلب غير موجود';

  @override
  String get requestUpdated => 'تم تحديث الطلب';

  @override
  String get unableToLoadRequest => 'تعذّر تحميل الطلب';

  @override
  String get governorateAmman => 'عمّان';

  @override
  String get governorateBalqa => 'البلقاء';

  @override
  String get governorateZarqa => 'الزرقاء';

  @override
  String get governorateMadaba => 'مادبا';

  @override
  String get governorateIrbid => 'إربد';

  @override
  String get governorateMafraq => 'المفرق';

  @override
  String get governorateJerash => 'جرش';

  @override
  String get governorateAjloun => 'عجلون';

  @override
  String get governorateKarak => 'الكرك';

  @override
  String get governorateTafilah => 'الطفيلة';

  @override
  String get governorateMaan => 'معان';

  @override
  String get governorateAqaba => 'العقبة';

  @override
  String upfrontCoverageRemainder(int months, Object amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other:
          'يغطي هذا المبلغ ⁨$months⁩ شهرًا كاملًا مع باقٍ قدره ⁦$amount⁩ د.أ. لا يفترض تطبيق الهاتف عمدًا كيفية تطبيق هذا الباقي.',
      few:
          'يغطي هذا المبلغ ⁨$months⁩ أشهر كاملة مع باقٍ قدره ⁦$amount⁩ د.أ. لا يفترض تطبيق الهاتف عمدًا كيفية تطبيق هذا الباقي.',
      two:
          'يغطي هذا المبلغ شهرين كاملين مع باقٍ قدره ⁦$amount⁩ د.أ. لا يفترض تطبيق الهاتف عمدًا كيفية تطبيق هذا الباقي.',
      one:
          'يغطي هذا المبلغ شهرًا كاملًا واحدًا مع باقٍ قدره ⁦$amount⁩ د.أ. لا يفترض تطبيق الهاتف عمدًا كيفية تطبيق هذا الباقي.',
    );
    return '$_temp0';
  }

  @override
  String upfrontCoverageExact(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'يغطي ⁨$months⁩ شهرًا كاملًا من الإيجار.',
      few: 'يغطي ⁨$months⁩ أشهر كاملة من الإيجار.',
      two: 'يغطي شهرين كاملين من الإيجار.',
      one: 'يغطي شهرًا كاملًا واحدًا من الإيجار.',
    );
    return '$_temp0';
  }

  @override
  String get contractInformation => 'معلومات العقد';

  @override
  String get contractNameLabel => 'اسم العقد';

  @override
  String get contractNameHint => 'مثال: عقد إيجار شقة الياسمين';

  @override
  String get endDate => 'تاريخ الانتهاء';

  @override
  String get monthlyRentTitle => 'الإيجار الشهري';

  @override
  String get paymentFrequency => 'تكرار الدفع';

  @override
  String get contractDescription => 'وصف العقد';

  @override
  String get contractDescriptionHint => 'وصف مختصر لاتفاقية الإيجار هذه.';

  @override
  String get terms => 'الشروط';

  @override
  String get termsHint => 'شروط إضافية للعقد.';

  @override
  String get landlordNotes => 'ملاحظات المؤجّر';

  @override
  String get landlordNotesHint => 'ملاحظات اختيارية حول العقد.';

  @override
  String get propertyInformation => 'معلومات العقار';

  @override
  String get propertyName => 'اسم العقار';

  @override
  String get propertyNameHint => 'مثال: شقة الياسمين';

  @override
  String get propertyType => 'نوع العقار';

  @override
  String get governorate => 'المحافظة';

  @override
  String get cityArea => 'المدينة / المنطقة';

  @override
  String get cityAreaHint => 'مثال: خلدا';

  @override
  String get detailedAddress => 'العنوان التفصيلي';

  @override
  String get detailedAddressHint => 'الشارع والمعالم وتفاصيل الموقع.';

  @override
  String get building => 'المبنى';

  @override
  String get numberHint => 'رقم';

  @override
  String get floor => 'الطابق';

  @override
  String get unit => 'الوحدة';

  @override
  String get propertyDetails => 'تفاصيل العقار';

  @override
  String get rooms => 'الغرف';

  @override
  String get totalRoomCount => 'إجمالي عدد الغرف';

  @override
  String get bathrooms => 'الحمّامات';

  @override
  String get totalBathroomCount => 'إجمالي عدد الحمّامات';

  @override
  String get furnished => 'مفروش';

  @override
  String get propertyFurnished => 'هذا العقار مفروش.';

  @override
  String get propertyUnfurnished => 'هذا العقار غير مفروش.';

  @override
  String get approximateArea => 'المساحة التقريبية';

  @override
  String get squareMeterUnit => 'م²';

  @override
  String get propertyDescription => 'وصف العقار';

  @override
  String get propertyDescriptionHint => 'وصف اختياري للعقار.';

  @override
  String get paymentConfiguration => 'إعدادات الدفع';

  @override
  String get upfrontPayment => 'الدفعة المقدّمة';

  @override
  String get upfrontReceivedQuestion =>
      'هل تم استلام أي مبلغ عند إعداد الاتفاقية؟';

  @override
  String get upfrontAmount => 'المبلغ المقدّم';

  @override
  String get discardChangesQuestion => 'تجاهل التغييرات؟';

  @override
  String get discardContractChangesMessage =>
      'هل تريد تجاهل تغييرات العقد غير المحفوظة؟';

  @override
  String get updateRentalContract => 'تحديث عقد الإيجار';

  @override
  String get createRentalContract => 'إنشاء عقد إيجار';

  @override
  String get updateReturnedContractIntro =>
      'حدّث العقد المُرجع، وراجع ملاحظات المستأجر، ثم أرسل النسخة المعدّلة للمراجعة مرة أخرى.';

  @override
  String get createContractIntro =>
      'أدخل معلومات الاتفاقية والعقار. ستراجع كل شيء قبل إنشاء العقد.';

  @override
  String get landlordFromAccountNote =>
      'يتم أخذ المؤجّر من حسابك المسجّل. لا يتم اختيار المستأجر في هذه الشاشة.';

  @override
  String get tenantReturnNotes => 'ملاحظات إرجاع المستأجر';

  @override
  String readOnlyRevision(Object revision) {
    return 'للقراءة فقط • النسخة ⁨$revision⁩';
  }

  @override
  String get selectDate => 'اختر التاريخ';

  @override
  String decreaseItem(Object title) {
    return 'تقليل ⁨$title⁩';
  }

  @override
  String increaseItem(Object title) {
    return 'زيادة ⁨$title⁩';
  }

  @override
  String get enterRentToPreview =>
      'أدخل الإيجار الشهري والمبلغ المقدّم لمعاينة التغطية.';

  @override
  String get paymentPreview => 'معاينة الدفع';

  @override
  String get scheduledPaymentLower => 'الدفعة المجدولة';

  @override
  String get upfrontReceivedLower => 'المقدّم المُستلم';

  @override
  String get fullMonthsCoveredLower => 'الأشهر الكاملة المغطّاة';

  @override
  String get unresolvedRemainder => 'الباقي غير المحسوم';

  @override
  String get previewRemainderPolicyNote =>
      'معاينة فقط. سياسة الباقي لا تزال قاعدة عمل غير محسومة ولا يطبّقها التطبيق.';

  @override
  String get mobilePreviewNote =>
      'هذه القيم معاينة على الهاتف. سيعيد الخادم حساب قيم الدفع المعتمدة.';

  @override
  String get rentalFormTrainingNotice =>
      'وضع التدريب: عقود الإيجار وأنشطة الدفع محاكاة. لا يتم أي دفع أو تحويل أموال حقيقي.';

  @override
  String get unableToEditContract => 'تعذّر تعديل العقد';

  @override
  String get backToRentals => 'العودة إلى الإيجارات';

  @override
  String get noDescriptionProvided => 'لم يتم تقديم وصف.';

  @override
  String get noAdditionalTerms => 'لم يتم تقديم شروط إضافية.';

  @override
  String get noLandlordNotes => 'لا توجد ملاحظات من المؤجّر.';

  @override
  String get finalChangeReviewUpper => 'مراجعة التغييرات النهائية';

  @override
  String get finalReviewUpper => 'المراجعة النهائية';

  @override
  String get changesRequestedByTenant => 'التعديلات المطلوبة من المستأجر';

  @override
  String returnedOnRevision(Object date, Object revision) {
    return 'أُعيد في ⁨$date⁩ • النسخة ⁨$revision⁩';
  }

  @override
  String get contractInfo => 'معلومات العقد';

  @override
  String get contractNameUpper => 'اسم العقد';

  @override
  String get monthlyRentUpper => 'الإيجار الشهري';

  @override
  String get validityPeriodUpper => 'فترة السريان';

  @override
  String get propertyNameUpper => 'اسم العقار';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get cityAreaUpper => 'المدينة / المنطقة';

  @override
  String get detailedAddressUpper => 'العنوان التفصيلي';

  @override
  String get sqM => 'م²';

  @override
  String get propertyDescriptionUpper => 'وصف العقار';

  @override
  String get scheduledPayment => 'الدفعة المجدولة';

  @override
  String get upfrontReceived => 'المقدّم المُستلم';

  @override
  String get fullMonthsCovered => 'الأشهر الكاملة المغطّاة';

  @override
  String get remainder => 'الباقي';

  @override
  String get firstDeductionPreview => 'معاينة الاقتطاع الأول';

  @override
  String get backendConfirmationRequired => 'يلزم تأكيد الخادم';

  @override
  String get upfrontRemainderScheduleNote =>
      'يحتوي المبلغ المقدّم على باقٍ. لا يفترض DARRA كيف يغيّر هذا الباقي جدول الدفعات.';

  @override
  String get schedulePreview => 'معاينة الجدول';

  @override
  String get showFirst3PaymentsUpper => 'عرض أول 3 دفعات';

  @override
  String viewFullScheduleUpper(Object count) {
    return 'عرض الجدول الكامل (⁨$count⁩ دفعة)';
  }

  @override
  String get noScheduledDeductionsPreview =>
      'لا توجد اقتطاعات مجدولة في المعاينة المحلية.';

  @override
  String get schedulePreviewRequiresBackend =>
      'تتطلب معاينة الجدول تأكيد الخادم.';

  @override
  String get schedulePreviewUnavailable => 'معاينة الجدول غير متاحة.';

  @override
  String get completeScheduleRequiresBackend =>
      'يتطلب الجدول الكامل تأكيد الخادم.';

  @override
  String get noPaymentRowsPreview => 'لا توجد صفوف دفع للمعاينة.';

  @override
  String get contractDataChanged => 'تغيّرت بيانات العقد';

  @override
  String get submissionFailed => 'فشل الإرسال';

  @override
  String get reloadContractUpper => 'إعادة تحميل العقد';

  @override
  String get resubmissionTrainingNote =>
      'هذا عقد تدريبي محاكى. تؤدي إعادة الإرسال إلى إنشاء نسخة جديدة وإعادتها إلى المستأجر للمراجعة.';

  @override
  String get submissionTrainingNote =>
      'هذا عقد تدريبي محاكى. يُنشئ الخادم رمز العقد وجدول الدفعات المعتمد بعد الإرسال.';

  @override
  String get editDetailsUpper => 'تعديل التفاصيل';

  @override
  String get submittingUpper => 'جارٍ الإرسال...';

  @override
  String get contractReviewNotAvailable => 'مراجعة العقد غير متاحة.';

  @override
  String get reloadEditableContract =>
      'أعد تحميل العقد القابل للتعديل قبل مراجعة النسخة المعدّلة.';

  @override
  String get completeContractDetailsFirst =>
      'أكمل تفاصيل العقد قبل فتح المراجعة النهائية.';

  @override
  String get returnToContractUpper => 'العودة إلى العقد';

  @override
  String get createContractUpper => 'إنشاء عقد';

  @override
  String get reviewContextChanged => 'تغيّر سياق المراجعة.';

  @override
  String get draftMismatchRoute =>
      'لا تتطابق مسودة العقد الحالية مع مسار المراجعة هذا. عُد إلى محرر العقد قبل المتابعة.';

  @override
  String get returnToEditorUpper => 'العودة إلى المحرر';

  @override
  String get frequencyMonthly => 'شهريًا';

  @override
  String get frequencyEvery3MonthsTitle => 'كل 3 أشهر';

  @override
  String get frequencyEvery6MonthsTitle => 'كل 6 أشهر';

  @override
  String get governorateUpper => 'المحافظة';

  @override
  String revisionNumberLabel(Object revision) {
    return 'النسخة ⁨$revision⁩';
  }

  @override
  String get parties => 'الأطراف';

  @override
  String get noTenantLinked => 'لا يوجد مستأجر مرتبط بهذا العقد بعد.';

  @override
  String get yourRoleUpper => 'دورك';

  @override
  String get contractAndProperty => 'العقد والعقار';

  @override
  String get location => 'الموقع';

  @override
  String get buildingNumber => 'رقم المبنى';

  @override
  String get floorNumber => 'رقم الطابق';

  @override
  String get unitNumber => 'رقم الوحدة';

  @override
  String get contractDescriptionUpper => 'وصف العقد';

  @override
  String get paymentConfigNotAvailable =>
      'إعدادات الدفع المحفوظة غير متاحة لحالة العقد الحالية.';

  @override
  String get noLocalScheduleNote =>
      'لا يُنشئ DARRA جدول دفعات معتمدًا محليًا قبل أن يُرجعه الخادم.';

  @override
  String get received => 'مُستلم';

  @override
  String get notReceived => 'غير مُستلم';

  @override
  String get remainderAmount => 'مبلغ الباقي';

  @override
  String get firstDeductionDate => 'تاريخ الاقتطاع الأول';

  @override
  String get backendControlsRemainder =>
      'يتحكم الخادم في كيفية تأثير باقي المبلغ المقدّم على الاقتطاعات المستقبلية. لا يبتكر DARRA أي قاعدة للباقي.';

  @override
  String get latest6Payments => 'آخر 6 دفعات';

  @override
  String get loadingPaymentRecords => 'جارٍ تحميل أحدث سجلات الدفع...';

  @override
  String get noPaymentRecords => 'لا توجد سجلات دفع متاحة بعد.';

  @override
  String get latestSixRecordsNote =>
      'هذه آخر ست سجلات دفع محاكاة، وليست آخر ستة أشهر تقويمية.';

  @override
  String paymentNumberLabel(Object number) {
    return 'الدفعة ⁨$number⁩';
  }

  @override
  String coveredPeriodRange(Object start, Object end) {
    return 'المغطّاة: ⁨$start⁩ – ⁨$end⁩';
  }

  @override
  String dueOn(Object date) {
    return 'مستحقة في ⁨$date⁩';
  }

  @override
  String paidOn(Object date) {
    return 'مدفوعة في ⁨$date⁩';
  }

  @override
  String get fullPaymentSchedule => 'جدول الدفعات الكامل';

  @override
  String get noPersistedSchedule =>
      'لا يتوفر جدول دفعات معتمد ومحفوظ لهذا العقد.';

  @override
  String get showLessUpper => 'عرض أقل';

  @override
  String viewFullScheduleCountUpper(Object count) {
    return 'عرض الجدول الكامل (⁨$count⁩)';
  }

  @override
  String get backendAuthoritativeScheduleNote =>
      'الجدول المعروض هنا بيانات محاكاة معتمدة من الخادم. لا يعيد DARRA حساب صفوف الجدول المحفوظة.';

  @override
  String scheduledOn(Object date) {
    return 'مجدولة في ⁨$date⁩';
  }

  @override
  String get termsAndNotes => 'الشروط والملاحظات';

  @override
  String get noContractTerms => 'لم يتم تقديم شروط للعقد.';

  @override
  String get landlordNotesUpper => 'ملاحظات المؤجّر';

  @override
  String get noLandlordNotesProvided => 'لم يتم تقديم ملاحظات من المؤجّر.';

  @override
  String get reviewAndContractHistory => 'سجل المراجعة والعقد';

  @override
  String get loadingContractHistory => 'جارٍ تحميل سجل العقد...';

  @override
  String get noContractHistory => 'لا يتوفر سجل للعقد بعد.';

  @override
  String get contractActions => 'إجراءات العقد';

  @override
  String get historicalReadOnlyRecord =>
      'يتم الاحتفاظ بهذا العقد كسجل تاريخي للقراءة فقط. لا يتوفر أي إجراء لتغيير العقد.';

  @override
  String get actionsControlledByBackend =>
      'يتحكم الخادم في الإجراءات المتاحة وفقًا لدورك الحالي وحالة العقد الحالية.';

  @override
  String get editContractUpper => 'تعديل العقد';

  @override
  String get reviewTerminationRequestUpper => 'مراجعة طلب الإنهاء';

  @override
  String get requestTerminationUpper => 'طلب الإنهاء';

  @override
  String get noContractActionAvailable =>
      'لا يتوفر حاليًا أي إجراء على العقد لدورك وحالة العقد.';

  @override
  String get yourTerminationPending =>
      'طلب الإنهاء الخاص بك بانتظار قرار الطرف الآخر. لم يتم إنهاء العقد بعد.';

  @override
  String get otherPartyTerminationPending =>
      'يوجد طلب إنهاء من الطرف الآخر بانتظار قرارك. لم يتم إنهاء العقد بعد.';

  @override
  String get requestStatus => 'حالة الطلب';

  @override
  String get requestedAt => 'تاريخ الطلب';

  @override
  String get contractDetailsTrainingNotice =>
      'وضع التدريب: يستخدم هذا العقد والعقار وجدول الدفعات والدفعات والأرصدة والأنشطة المالية بيانات محاكاة فقط. لا تتم معالجة أي أموال حقيقية، ولا تُعدّ الموافقة داخل التطبيق توقيعًا إلكترونيًا قانونيًا.';

  @override
  String get contractNotFound => 'العقد غير موجود';

  @override
  String get unableToDisplayContract => 'تعذّر عرض العقد';

  @override
  String get unableToLoadContract => 'تعذّر تحميل العقد';

  @override
  String get lifecycleDraft =>
      'لا يزال هذا العقد مسودة. تبقى الإجراءات المتاحة خاضعة لتحكم الخادم.';

  @override
  String get lifecycleWaitingVerification =>
      'العقد بانتظار تحقق المؤجّر من حساب المستأجر المقصود.';

  @override
  String get lifecycleVerificationRejected =>
      'تم رفض طلب التحقق من ربط المستأجر. يتحكم الخادم في أي إجراء تالٍ متاح.';

  @override
  String get lifecycleWaitingReview =>
      'يمكن للمستأجر المرتبط مراجعة النسخة المعتمدة الحالية.';

  @override
  String get lifecycleReturnedWithNotes =>
      'أعاد المستأجر هذه النسخة مع ملاحظات. يمكن للمؤجّر التعديل فقط عندما يمنح الخادم إذن التعديل.';

  @override
  String get lifecycleApproved =>
      'وافق المستأجر على هذه النسخة. تبقى حالة APPROVED مختلفة عن ACTIVE حتى يُرجع الخادم حالة أحدث.';

  @override
  String get lifecycleReadyToStart =>
      'يُظهر الخادم حاليًا أن هذا العقد جاهز للبدء. لا يقوم التطبيق بتفعيله محليًا.';

  @override
  String get lifecycleActive =>
      'يُظهر الخادم حاليًا أن هذا العقد نشط. يبقى سلوك الدفع والإنهاء بالكامل خاضعًا لتحكم الخادم.';

  @override
  String get lifecycleExpired =>
      'يتم الاحتفاظ بهذا العقد المنتهي كسجل تاريخي للقراءة فقط.';

  @override
  String get lifecycleTerminationRequested =>
      'يوجد طلب إنهاء متبادل قيد الانتظار. لا يُعدّ العقد منتهيًا لمجرد وجود طلب.';

  @override
  String get lifecycleTerminationRejected =>
      'تم رفض طلب الإنهاء السابق. يتحكم الخادم في حالة العقد الحالية والإجراءات المتاحة.';

  @override
  String get lifecycleTerminated =>
      'تم إنهاء هذا العقد عبر مسار الإنهاء المتبادل ويتم الاحتفاظ به كسجل تاريخي للقراءة فقط.';

  @override
  String get lifecycleCancelled =>
      'يُظهر الخادم أن هذا العقد ملغى. لا يستنتج التطبيق أي سلوك للإلغاء.';

  @override
  String get unknown => 'غير معروف';

  @override
  String get approveContract => 'الموافقة على العقد';

  @override
  String get approveContractQuestion =>
      'هل توافق على هذا العقد وجدول دفعاته المحاكى؟';

  @override
  String get tenantApprovedRevisionNote =>
      'لقد وافقت على هذه النسخة. أصبحت مراجعة العقد للقراءة فقط.';

  @override
  String get tenantReturnedRevisionNote =>
      'لقد أعدت هذه النسخة إلى المؤجّر. انتظر نسخة أحدث قبل المراجعة مرة أخرى.';

  @override
  String get reviewCompleteContractDecision =>
      'راجع العقد بالكامل وجدول الدفعات المحاكى قبل اتخاذ قرارك.';

  @override
  String get pendingTenantReview => 'بانتظار مراجعة المستأجر';

  @override
  String get revision => 'النسخة';

  @override
  String get backendControlsRemainderScreen =>
      'يتحكم الخادم في كيفية تأثير باقي المبلغ المقدّم على الجدول المعتمد. لا يحسب DARRA أي قاعدة للباقي في هذه الشاشة.';

  @override
  String get paymentSchedule => 'جدول الدفعات';

  @override
  String get noScheduledRowsRevision =>
      'لم يتم إرجاع أي صفوف دفعات مجدولة لهذه النسخة.';

  @override
  String get backendScheduleForRevision =>
      'هذا جدول الدفعات المحاكى المعتمد من الخادم للنسخة التي تراجعها.';

  @override
  String get revisionHistory => 'سجل النسخ';

  @override
  String get noPriorDecisions => 'لا توجد قرارات مراجعة سابقة من المستأجر.';

  @override
  String submittedOn(Object date) {
    return 'أُرسلت في ⁨$date⁩';
  }

  @override
  String decidedOn(Object date) {
    return 'تم البتّ في ⁨$date⁩';
  }

  @override
  String get approveContractUpper => 'الموافقة على العقد';

  @override
  String get returningUpper => 'جارٍ الإرجاع...';

  @override
  String get returnWithNotesUpper => 'الإرجاع مع ملاحظات';

  @override
  String get approvedReviewCompleted => 'تمت الموافقة — اكتملت مراجعة العقد';

  @override
  String get returnedWaitingLandlord =>
      'أُعيد مع ملاحظات — بانتظار تعديل المؤجّر';

  @override
  String get returnWithNotes => 'الإرجاع مع ملاحظات';

  @override
  String get returnWithNotesIntro =>
      'أخبر المؤجّر بما يجب تصحيحه قبل أن تراجع النسخة التالية.';

  @override
  String get whatShouldLandlordChange => 'ما الذي يجب على المؤجّر تغييره؟';

  @override
  String get describeCorrectionNeeded => 'صِف التصحيح المطلوب للنسخة التالية.';

  @override
  String get returnContractUpper => 'إرجاع العقد';

  @override
  String get tenantReviewTrainingNotice =>
      'وضع التدريب: يستخدم هذا العقد والعقار وجدول الدفعات والأرصدة والأنشطة المالية بيانات محاكاة فقط. لا تُعدّ الموافقة داخل التطبيق توقيعًا إلكترونيًا قانونيًا.';

  @override
  String get newerRevisionAvailableTitle => 'تتوفر نسخة أحدث';

  @override
  String get contractReviewUpdated => 'تم تحديث مراجعة العقد';

  @override
  String get requestContractTermination => 'طلب إنهاء العقد';

  @override
  String get whyEndRental => 'لماذا تريد إنهاء هذا الإيجار؟';

  @override
  String get enterClearReason =>
      'أدخل سببًا واضحًا. سيراجع الطرف الآخر هذا الطلب قبل أن يمكن إنهاء العقد.';

  @override
  String get terminationReason => 'سبب الإنهاء';

  @override
  String get explainTerminationReason => 'اشرح سبب طلبك إنهاء عقد الإيجار هذا.';

  @override
  String get submittingSendsRequestOnly =>
      'يؤدي إرسال هذا النموذج إلى إرسال طلب إنهاء فقط. ولا يُنهي العقد فورًا.';

  @override
  String get sendingRequest => 'جارٍ إرسال الطلب...';

  @override
  String get sendTerminationRequest => 'إرسال طلب الإنهاء';

  @override
  String get sendTerminationRequestQuestion => 'إرسال طلب الإنهاء؟';

  @override
  String terminationRequestReviewMessage(Object party) {
    return 'سيتم إرسال هذا الطلب إلى ⁨$party⁩ للمراجعة. لن يتم إنهاء العقد ما لم يوافق الطرف الآخر على الطلب.';
  }

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get terminationRequestSentNotTerminated =>
      'تم إرسال طلب الإنهاء. لن يتم إنهاء العقد حتى يوافق عليه الطرف الآخر.';

  @override
  String get terminationRequestSentAwaiting =>
      'تم إرسال طلب الإنهاء. العقد بانتظار قرار الطرف الآخر.';

  @override
  String get discardRequestQuestion => 'تجاهل هذا الطلب؟';

  @override
  String get terminationReasonNotSubmitted => 'لم يتم إرسال سبب الإنهاء.';

  @override
  String get continueEditing => 'متابعة التعديل';

  @override
  String get theOtherParty => 'الطرف الآخر';

  @override
  String get terminationRequestTrainingNotice =>
      'بيئة تدريبية: هذا مسار إيجار محاكى. لا يتم تنفيذ أي إنهاء قانوني أو معاملة حقيقية.';

  @override
  String get yourRole => 'دورك';

  @override
  String get otherPartyTitle => 'الطرف الآخر';

  @override
  String get retryRequest => 'إعادة محاولة الطلب';

  @override
  String get backToContract => 'العودة إلى العقد';

  @override
  String get terminationRequestPending => 'طلب الإنهاء قيد الانتظار';

  @override
  String get terminationRequestUnavailable => 'طلب الإنهاء غير متاح';

  @override
  String get terminationAwaitingOtherParty =>
      'يوجد بالفعل طلب إنهاء بانتظار قرار الطرف الآخر.';

  @override
  String get cannotRequestTerminationState =>
      'لا يمكنك طلب إنهاء هذا العقد في حالته الحالية.';

  @override
  String get contractUnavailable => 'العقد غير متاح';

  @override
  String get couldNotLoadContract => 'تعذّر تحميل العقد';

  @override
  String get statusReturnedWithNotesAlt => 'أُعيد مع ملاحظات';

  @override
  String get reviewContractTermination => 'مراجعة إنهاء العقد';

  @override
  String get backToContractDetails => 'العودة إلى تفاصيل العقد';

  @override
  String get approveTerminationQuestion => 'الموافقة على الإنهاء؟';

  @override
  String get approveTerminationMessage =>
      'ستؤدي الموافقة على هذا الطلب إلى إنهاء عقد الإيجار المحاكى. ستبقى سجلات العقد والدفعات والأنشطة التاريخية متاحة.';

  @override
  String get approveTermination => 'الموافقة على الإنهاء';

  @override
  String get terminationApprovedMessage =>
      'تمت الموافقة على الإنهاء. تم إنهاء عقد الإيجار المحاكى.';

  @override
  String get rejectTerminationQuestion => 'رفض طلب الإنهاء؟';

  @override
  String get rejectTerminationMessage =>
      'سيبقى عقد الإيجار المحاكى ساريًا. يمكنك اختياريًا إضافة ملاحظة إلى سجل الطلب.';

  @override
  String get rejectionNoteOptional => 'ملاحظة الرفض (اختيارية)';

  @override
  String get rejectionNoteHint => 'أضف توضيحًا مختصرًا إذا أردت.';

  @override
  String get rejectRequest => 'رفض الطلب';

  @override
  String get terminationRejectedMessage =>
      'تم رفض طلب الإنهاء. يبقى عقد الإيجار المحاكى ساريًا.';

  @override
  String get approvingEllipsis => 'جارٍ الموافقة...';

  @override
  String get terminationReviewTrainingNotice =>
      'بيئة تدريبية: مسار الإنهاء هذا محاكى. لا يتم تنفيذ أي إنهاء قانوني أو معاملة مالية حقيقية.';

  @override
  String get terminationRequestTitle => 'طلب الإنهاء';

  @override
  String get requestedBy => 'مقدّم الطلب';

  @override
  String get requesterRole => 'دور مقدّم الطلب';

  @override
  String get reason => 'السبب';

  @override
  String get decision => 'القرار';

  @override
  String get result => 'النتيجة';

  @override
  String get decidedAt => 'تاريخ القرار';

  @override
  String get effectiveAt => 'تاريخ السريان';

  @override
  String get decisionNote => 'ملاحظة القرار';

  @override
  String get terminationApprovedHistorical =>
      'تمت الموافقة على طلب الإنهاء هذا. يتم الاحتفاظ بالعقد المحاكى كسجل تاريخي للقراءة فقط.';

  @override
  String get terminationRejectedNotTerminated =>
      'تم رفض طلب الإنهاء هذا. لم تنتهِ علاقة الإيجار المحاكاة بموجب هذا الطلب.';

  @override
  String get youSubmittedRequestNote =>
      'لقد قدّمت هذا الطلب. يمكن للطرف الآخر في العقد فقط الموافقة عليه أو رفضه.';

  @override
  String get approveOrRejectNote =>
      'وافق لإنهاء عقد الإيجار المحاكى، أو ارفض لاستمرار العقد. يتم الاحتفاظ بالسجلات التاريخية في الحالتين.';

  @override
  String get terminationCannotChange =>
      'لا يمكن تغيير طلب الإنهاء هذا من الحساب الحالي أو حالة العقد الحالية.';

  @override
  String get whatHappensNext => 'ماذا سيحدث بعد ذلك؟';

  @override
  String get terminationApprovedTitle => 'تمت الموافقة على الإنهاء';

  @override
  String get alreadyApprovedNoDecision =>
      'تمت الموافقة على هذا الطلب مسبقًا. لا يتوفر أي قرار إضافي.';

  @override
  String get terminationRejectedTitle => 'تم رفض الإنهاء';

  @override
  String get alreadyRejectedNoDecision =>
      'تم رفض هذا الطلب مسبقًا. لا يتوفر أي قرار إضافي.';

  @override
  String get awaitingOtherParty => 'بانتظار الطرف الآخر';

  @override
  String get youRequestedTermination =>
      'لقد طلبت هذا الإنهاء. يجب أن يراجعه الطرف الآخر في العقد قبل إتمام الطلب.';

  @override
  String get reviewUnavailable => 'المراجعة غير متاحة';

  @override
  String get cannotApproveRejectState =>
      'لا يمكنك الموافقة على هذا الطلب أو رفضه في حالته الحالية.';

  @override
  String get refreshBeforeDecision =>
      'حدّث أحدث حالة قبل محاولة اتخاذ قرار آخر.';

  @override
  String get refreshStatus => 'تحديث الحالة';

  @override
  String get couldNotLoadTerminationRequest => 'تعذّر تحميل طلب الإنهاء';

  @override
  String get directoryUpper => 'الدليل';

  @override
  String get ownerUpper => 'المالك';

  @override
  String get durationUpper => 'المدة';

  @override
  String get startsUpper => 'تبدأ';

  @override
  String get descriptionUpper => 'الوصف';

  @override
  String get conditionsUpper => 'الشروط';

  @override
  String get monthlyUpper => 'شهريًا';

  @override
  String get capacityUpper => 'السعة';

  @override
  String get startingUpper => 'تبدأ في';

  @override
  String get publicUpper => 'عامة';

  @override
  String get expiresUpper => 'تنتهي';

  @override
  String get landlordUpper => 'المؤجّر';

  @override
  String get tenantUpper => 'المستأجر';

  @override
  String get roomsUpper => 'الغرف';

  @override
  String get bathroomsUpper => 'الحمّامات';

  @override
  String get areaUpper => 'المساحة';

  @override
  String get periodUpper => 'الفترة';

  @override
  String get amountUpper => 'المبلغ';

  @override
  String get termsUpper => 'الشروط';

  @override
  String get retryUpper => 'إعادة المحاولة';

  @override
  String get frequencyUpper => 'التكرار';

  @override
  String get typeUpper => 'النوع';

  @override
  String get furnishedUpper => 'مفروش';

  @override
  String get buildingUpper => 'المبنى';

  @override
  String get floorUpper => 'الطابق';

  @override
  String get unitUpper => 'الوحدة';

  @override
  String get dateUpper => 'التاريخ';

  @override
  String get statusUpper => 'الحالة';

  @override
  String get shareUpper => 'مشاركة';

  @override
  String get cancelUpper => 'إلغاء';

  @override
  String get approveUpper => 'موافقة';

  @override
  String get requestedUpper => 'تاريخ الطلب';

  @override
  String get rejectUpper => 'رفض';

  @override
  String get startUpper => 'البدء';

  @override
  String get endUpper => 'الانتهاء';

  @override
  String get continueUpper => 'متابعة';

  @override
  String get paymentUpper => 'الدفعة';

  @override
  String get copyUpper => 'نسخ';

  @override
  String get applyUpper => 'تطبيق';

  @override
  String get invitationStatusPendingUpper => 'قيد الانتظار';

  @override
  String get invitationStatusAcceptedUpper => 'مقبولة';

  @override
  String get invitationStatusDeclinedUpper => 'مرفوضة';

  @override
  String get invitationStatusCancelledUpper => 'ملغاة';

  @override
  String get invitationStatusExpiredUpper => 'منتهية';

  @override
  String get ok => 'حسنًا';

  @override
  String titleWithMessage(Object title, Object message) {
    return '$title: ⁨$message⁩';
  }

  @override
  String get contractAttachmentsTitle => 'صور العقد المرفقة';

  @override
  String get contractAttachmentsAttachedTitle => 'صور العقد المرفقة';

  @override
  String contractAttachmentsSubtitle(int max) {
    return 'صور اختيارية لعقد الإيجار الورقي. حتى $max صفحات، بحد أقصى 5 ميغابايت لكل صورة (JPEG أو PNG أو WebP).';
  }

  @override
  String contractAttachmentsPageCount(int count, int max) {
    return 'تم إرفاق $count من $max صفحات';
  }

  @override
  String get contractAttachmentsEmpty => 'لم يتم إرفاق صور للعقد.';

  @override
  String get contractAttachmentsGallery => 'المعرض';

  @override
  String get contractAttachmentsCamera => 'الكاميرا';

  @override
  String contractAttachmentsPage(int number) {
    return 'صفحة $number';
  }

  @override
  String get contractAttachmentsRemove => 'إزالة';

  @override
  String get contractAttachmentsReplace => 'استبدال';

  @override
  String get contractAttachmentsMoveEarlier => 'تقديم الصفحة';

  @override
  String get contractAttachmentsMoveLater => 'تأخير الصفحة';

  @override
  String get contractAttachmentsUploadSuccess => 'تم رفع صورة العقد بنجاح.';

  @override
  String get contractAttachmentsTooLarge => 'الصورة المختارة كبيرة جدًا.';

  @override
  String get contractAttachmentsUnsupported => 'صيغة الصورة غير مدعومة.';

  @override
  String get contractAttachmentsHeic =>
      'صور HEIC غير مدعومة. اختر صورة بصيغة JPEG أو PNG أو WebP.';

  @override
  String get contractAttachmentsLimitReached =>
      'تم الوصول إلى الحد الأقصى لعدد صور العقد.';

  @override
  String get contractAttachmentsUploadFailed =>
      'فشل الرفع. يرجى المحاولة مرة أخرى.';

  @override
  String get contractAttachmentsNoPermission =>
      'ليس لديك صلاحية لعرض هذا المرفق.';

  @override
  String get contractAttachmentsNewerRevision => 'تتوفر نسخة أحدث من العقد.';

  @override
  String get contractAttachmentsReadOnly =>
      'مرفقات العقد للقراءة فقط بعد الموافقة.';

  @override
  String get contractAttachmentsLockedForReview =>
      'لا يمكن تعديل صور العقد أثناء مراجعة المستأجر لها.';

  @override
  String get contractAttachmentsDuplicate => 'هذه الصورة مرفقة مسبقًا.';

  @override
  String contractAttachmentsUploading(int done, int total) {
    return 'جارٍ رفع صور العقد… $done من $total';
  }

  @override
  String get contractAttachmentsUploadComplete => 'تم رفع جميع صور العقد.';

  @override
  String get contractAttachmentsUploadSomeFailed =>
      'تعذّر رفع بعض صور العقد. تم حفظ العقد — أعد محاولة رفع الصور التي فشلت.';

  @override
  String get contractAttachmentsRetryFailed => 'إعادة رفع الصور التي فشلت';

  @override
  String get contractAttachmentsRetry => 'إعادة المحاولة';

  @override
  String get contractAttachmentsLoadFailed => 'تعذّر تحميل الصورة.';

  @override
  String contractAttachmentsViewerPosition(int current, int total) {
    return 'صفحة $current من $total';
  }

  @override
  String get contractAttachmentsClose => 'إغلاق';

  @override
  String get contractAttachmentsPrevious => 'الصفحة السابقة';

  @override
  String get contractAttachmentsNext => 'الصفحة التالية';

  @override
  String get contractAttachmentsTapToView =>
      'اضغط على الصفحة لعرضها بملء الشاشة وتكبيرها.';

  @override
  String get contractAttachmentsViewingNotApproval =>
      'عرض الصور لا يعني الموافقة على العقد.';

  @override
  String get contractAttachmentsSupportingOnly =>
      'المرفقات صور داعمة فقط، وليست دليلًا على إبرام عقد نافذ قانونيًا.';

  @override
  String get contractAttachmentsPendingUpload => 'بانتظار الرفع';

  @override
  String get contractAttachmentsUploaded => 'تم الرفع';

  @override
  String get contractAttachmentsUploadBeforeSendFailed =>
      'تعذّر رفع بعض صور العقد. أعد المحاولة قبل إرسال العقد.';

  @override
  String get contractAttachmentsAddImages => 'إضافة صور';

  @override
  String get contractAttachmentsNewPage => 'جديدة';

  @override
  String get contractAttachmentsRevisionNotice =>
      'سيتم إرسال هذه الصفحات مع النسخة الجديدة لمراجعة المستأجر.';

  @override
  String get rentalCategoryResidential => 'سكني';

  @override
  String get rentalCategoryCommercial => 'تجاري';

  @override
  String get rentalCategoryVehicle => 'مركبات';

  @override
  String get rentalCategoryMachinery => 'معدات وآليات';

  @override
  String get rentalCategoryResidentialHint => 'شقق، بيوت، فلل وشاليهات';

  @override
  String get rentalCategoryCommercialHint => 'محلات، مكاتب، مستودعات ومعارض';

  @override
  String get rentalCategoryVehicleHint => 'سيارات، بكبات وفانات';

  @override
  String get rentalCategoryMachineryHint => 'حفارات، لودرات، رافعات ومولدات';

  @override
  String get rentalCategoryPickerTitle => 'شو بدك تأجّر؟';

  @override
  String get rentalCategoryLabel => 'نوع الإيجار';

  @override
  String get changeRentalCategory => 'تغيير';

  @override
  String get subtypeChaletFarm => 'شاليه أو مزرعة';

  @override
  String get subtypeShop => 'محل تجاري';

  @override
  String get subtypeOffice => 'مكتب';

  @override
  String get subtypeWarehouse => 'مستودع';

  @override
  String get subtypeShowroom => 'معرض';

  @override
  String get subtypeCar => 'سيارة';

  @override
  String get subtypePickupVan => 'بكب أو فان';

  @override
  String get subtypeExcavator => 'حفارة';

  @override
  String get subtypeLoader => 'لودر (شيول)';

  @override
  String get subtypeBulldozer => 'جرافة (بلدوزر)';

  @override
  String get subtypeCrane => 'رافعة (كرين)';

  @override
  String get subtypeForklift => 'رافعة شوكية (فوركلفت)';

  @override
  String get subtypeGenerator => 'مولد كهرباء';

  @override
  String get subtypeConcreteMixer => 'خلاطة باطون';

  @override
  String get pricingUnitLabel => 'وحدة التسعير';

  @override
  String get pricingUnitDay => 'يومي';

  @override
  String get pricingUnitWeek => 'أسبوعي';

  @override
  String get pricingUnitMonth => 'شهري';

  @override
  String get dailyPrice => 'السعر اليومي';

  @override
  String get weeklyPrice => 'السعر الأسبوعي';

  @override
  String get unitPrice => 'السعر';

  @override
  String get frequencyEveryYear => 'سنوي';

  @override
  String get frequency12Months => '12 شهرًا';

  @override
  String get selectorUnitMonth => 'شهر';

  @override
  String get selectorUnitMonths => 'أشهر';

  @override
  String get selectorUnitDays => 'يوم';

  @override
  String get selectorUnitWeek => 'أسبوع';

  @override
  String get selectorUnitWeeks => 'أسابيع';

  @override
  String get billingSinglePayment => 'دفعة واحدة بتاريخ البداية';

  @override
  String billingEveryNDays(int days) {
    return 'كل ⁨$days⁩ يوم';
  }

  @override
  String billingEveryNWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'كل ⁨$weeks⁩ أسابيع',
      two: 'كل أسبوعين',
      one: 'كل أسبوع',
    );
    return '$_temp0';
  }

  @override
  String get singlePaymentNotice =>
      'هذا العقد بيندفع دفعة وحدة بتاريخ البداية.';

  @override
  String periodMonthN(int n) {
    return 'الشهر ⁨$n⁩';
  }

  @override
  String periodWeekN(int n) {
    return 'الأسبوع ⁨$n⁩';
  }

  @override
  String periodDayN(int n) {
    return 'اليوم ⁨$n⁩';
  }

  @override
  String periodDayRange(int from, int to) {
    return 'اليوم ⁨$from⁩–⁨$to⁩';
  }

  @override
  String get attributeRequired => 'هذا الحقل مطلوب.';

  @override
  String attributeRange(String min, String max) {
    return 'أدخل قيمة بين ⁨$min⁩ و⁨$max⁩.';
  }

  @override
  String attributeMaxLength(int count) {
    return 'استخدم ⁨$count⁩ حرفًا أو أقل.';
  }

  @override
  String get attributeInvalid => 'أدخل قيمة صحيحة.';

  @override
  String dailyLengthRange(int min, int max) {
    return 'العقد اليومي لازم يكون بين ⁨$min⁩ و⁨$max⁩ يوم.';
  }

  @override
  String weeklyLengthRange(int min, int max) {
    return 'العقد الأسبوعي لازم يكون بين ⁨$min⁩ و⁨$max⁩ يوم.';
  }

  @override
  String get unitPricePositive => 'أدخل سعرًا أكبر من صفر.';

  @override
  String get pricingUnitNotAvailable =>
      'وحدة التسعير هاي مش متاحة للنوع المختار.';

  @override
  String get securityDepositInvalid => 'أدخل مبلغ تأمين صحيح.';

  @override
  String get assetTypeRequired => 'اختر النوع.';

  @override
  String get upfrontWholePaymentsOnly =>
      'لازم المبلغ المقدّم يغطي دفعات كاملة بالضبط.';

  @override
  String get securityDeposit => 'التأمين المسترد';

  @override
  String get securityDepositHint =>
      'ضمان مسترد اختياري. بينعرض على العقد وما بيتخصم.';

  @override
  String get vehicleInformation => 'معلومات المركبة';

  @override
  String get equipmentInformation => 'معلومات المعدّة';

  @override
  String get vehicleDetails => 'تفاصيل المركبة';

  @override
  String get equipmentDetails => 'تفاصيل المعدّة';

  @override
  String get assetType => 'النوع';

  @override
  String get vehicleName => 'اسم المركبة';

  @override
  String get vehicleNameHint => 'مثال: تويوتا كورولا 2022';

  @override
  String get equipmentName => 'اسم المعدّة';

  @override
  String get equipmentNameHint => 'مثال: حفارة هيونداي R220';

  @override
  String get pickupLocation => 'مكان الاستلام';

  @override
  String get workSite => 'موقع العمل';

  @override
  String get rentalTerms => 'شروط الإيجار';

  @override
  String get totalContractValue => 'إجمالي قيمة العقد';

  @override
  String get numberOfPayments => 'عدد الدفعات';

  @override
  String get paymentsCoveredByUpfront => 'دفعات مغطاة بالمقدّم';

  @override
  String get contractLength => 'مدة العقد';

  @override
  String valueDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⁨$count⁩ يوم',
      few: '⁨$count⁩ أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String valueMeters(String value) {
    return '⁨$value⁩ م';
  }

  @override
  String valuePercent(String value) {
    return '⁨$value⁩٪';
  }

  @override
  String valueKm(String value) {
    return '⁨$value⁩ كم';
  }

  @override
  String valueHours(String value) {
    return '⁨$value⁩ ساعة';
  }

  @override
  String get valueUnlimited => 'غير محدود';

  @override
  String get valueNotSpecified => 'غير محدد';

  @override
  String get drivingLicenseConfirmation => 'أقرّ بأنني أحمل رخصة قيادة سارية.';

  @override
  String get drivingLicenseConfirmationRequired =>
      'أكّد رخصة القيادة حتى تقدر توافق على العقد.';

  @override
  String get attrMaxGuests => 'الحد الأقصى للضيوف';

  @override
  String get attrHasPool => 'مسبح';

  @override
  String get attrFloorLevel => 'الطابق';

  @override
  String get attrFrontageWidth => 'عرض الواجهة';

  @override
  String get attrStreetFacing => 'على الشارع';

  @override
  String get attrPermittedActivity => 'النشاط التجاري المسموح';

  @override
  String get attrKeyMoney => 'الخلو';

  @override
  String get attrAnnualIncrease => 'نسبة الزيادة السنوية';

  @override
  String get attrSeparateMeters => 'عدادات كهرباء وماء مستقلة';

  @override
  String get attrSignageAllowed => 'مسموح تركيب يافطة';

  @override
  String get attrBusinessLicenseBy => 'مسؤولية رخصة المهن';

  @override
  String get attrMake => 'الشركة المصنعة';

  @override
  String get attrModel => 'الموديل';

  @override
  String get attrYear => 'سنة الصنع';

  @override
  String get attrPlateNumber => 'رقم اللوحة';

  @override
  String get attrColor => 'اللون';

  @override
  String get attrTransmission => 'ناقل الحركة';

  @override
  String get attrFuelType => 'نوع الوقود';

  @override
  String get attrSeats => 'عدد المقاعد';

  @override
  String get attrOdometer => 'عداد الكيلومترات عند الاستلام';

  @override
  String get attrIncludedKmPerDay => 'كيلومترات مسموحة باليوم';

  @override
  String get attrExtraKmFee => 'رسوم الكيلو الإضافي';

  @override
  String get attrFuelPolicy => 'سياسة الوقود';

  @override
  String get attrInsuranceType => 'نوع التأمين';

  @override
  String get attrTrafficFinesPaidBy => 'المخالفات على';

  @override
  String get attrMinimumDriverAge => 'الحد الأدنى لعمر السائق';

  @override
  String get attrDeliveryIncluded => 'التوصيل مشمول';

  @override
  String get attrSerialNumber => 'الرقم التسلسلي أو رقم التسجيل';

  @override
  String get attrCapacity => 'السعة';

  @override
  String get attrCapacityUnit => 'وحدة السعة';

  @override
  String get attrHourMeter => 'عداد ساعات التشغيل عند الاستلام';

  @override
  String get attrOperatorIncluded => 'مع مشغّل';

  @override
  String get attrOperatorCostIncluded => 'أجرة المشغّل مشمولة';

  @override
  String get attrOperatorDailyCost => 'أجرة المشغّل اليومية';

  @override
  String get attrMaxHoursPerDay => 'ساعات العمل اليومية القصوى';

  @override
  String get attrOvertimeRate => 'أجرة الساعة الإضافية';

  @override
  String get attrFuelPaidBy => 'الوقود على';

  @override
  String get attrTransportIncluded => 'النقل للموقع مشمول';

  @override
  String get attrMaintenanceBy => 'مسؤولية الصيانة';

  @override
  String get attrDamageResponsibility => 'مسؤولية الأضرار';

  @override
  String get attrInsured => 'مؤمّنة';

  @override
  String get optFloorGround => 'أرضي';

  @override
  String get optFloorMezzanine => 'ميزانين';

  @override
  String get optFloorBasement => 'تسوية';

  @override
  String get optFloorUpper => 'علوي';

  @override
  String get optPartyRenter => 'المستأجر';

  @override
  String get optPartyOwner => 'المالك';

  @override
  String get optTransmissionAutomatic => 'أوتوماتيك';

  @override
  String get optTransmissionManual => 'عادي (يدوي)';

  @override
  String get optFuelPetrol => 'بنزين';

  @override
  String get optFuelDiesel => 'ديزل';

  @override
  String get optFuelHybrid => 'هايبرد';

  @override
  String get optFuelElectric => 'كهرباء';

  @override
  String get optFuelPolicySameLevel => 'إرجاع بنفس المستوى';

  @override
  String get optFuelPolicyFullToFull => 'فل مقابل فل';

  @override
  String get optInsuranceThirdParty => 'ضد الغير';

  @override
  String get optInsuranceComprehensive => 'شامل';

  @override
  String get optCapacityTons => 'طن';

  @override
  String get optCapacityCubicMeters => 'م³';

  @override
  String get optCapacityKva => 'كيلو فولت أمبير';

  @override
  String get optCapacityMetersReach => 'متر (مدى الوصول)';

  @override
  String upfrontCoversPayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يغطي أول ⁨$count⁩ دفعة مجدولة.',
      few: 'يغطي أول ⁨$count⁩ دفعات مجدولة.',
      two: 'يغطي أول دفعتين مجدولتين.',
      one: 'يغطي أول دفعة مجدولة.',
    );
    return '$_temp0';
  }

  @override
  String get enterPriceToPreview => 'أدخل السعر والتواريخ لتشوف الدفعات.';

  @override
  String get selectOption => 'اختر';

  @override
  String get optionalField => 'اختياري';

  @override
  String get regularPayment => 'الدفعة الدورية';
}
