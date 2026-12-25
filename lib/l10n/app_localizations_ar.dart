// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تطبيق فلاتر';

  @override
  String get home => 'الرئيسية';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get name => 'الاسم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get noAccountSignup => 'ليس لديك حساب؟ أنشئ حساباً';

  @override
  String get haveAccountLogin => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get language => 'اللغة';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String helloUser(String name) {
    return 'مرحباً، $name';
  }

  @override
  String userRole(String role) {
    return 'الدور: $role';
  }

  @override
  String get adminPanel => 'لوحة المسؤول';

  @override
  String get adminPanelBody => 'هذه البطاقة تظهر للمسؤولين فقط.';

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get onboardingTitle1 => 'مرحباً بك';

  @override
  String get onboardingBody1 => 'كل ما تحتاجه في تطبيق واحد بسيط.';

  @override
  String get onboardingTitle2 => 'ابقَ منظماً';

  @override
  String get onboardingBody2 => 'تابع أعمالك واعثر عليها في ثوانٍ.';

  @override
  String get onboardingTitle3 => 'تلقَّ الإشعارات';

  @override
  String get onboardingBody3 => 'احصل على التحديثات فور حدوث أي تغيير.';

  @override
  String get close => 'إغلاق';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get success => 'تم بنجاح';

  @override
  String get error => 'خطأ';

  @override
  String get warning => 'تنبيه';

  @override
  String get info => 'معلومة';

  @override
  String get ok => 'موافق';

  @override
  String get cancel => 'إلغاء';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get emptyTitle => 'لا يوجد شيء بعد';

  @override
  String get emptyMessage => 'لا توجد بيانات لعرضها الآن.';

  @override
  String get noResultsTitle => 'لا توجد نتائج';

  @override
  String get noResultsMessage => 'لا شيء يطابق بحثك. جرّب كلمات أخرى.';

  @override
  String get networkErrorTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get networkErrorMessage => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get serverErrorTitle => 'حدث خطأ ما';

  @override
  String get serverErrorMessage => 'تعذّر تحميل هذا المحتوى. حاول مرة أخرى.';

  @override
  String get timeoutTitle => 'استغرق الأمر وقتاً طويلاً';

  @override
  String get timeoutMessage =>
      'لم يستجب الخادم في الوقت المحدد. حاول مرة أخرى.';

  @override
  String get unauthorizedTitle => 'انتهت الجلسة';

  @override
  String get unauthorizedMessage => 'سجّل الدخول مرة أخرى للمتابعة.';

  @override
  String get loadMoreFailed => 'تعذّر تحميل المزيد.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get errorNoInternet =>
      'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get errorTimeout => 'الخادم يستغرق وقتاً طويلاً للرد. حاول مرة أخرى.';

  @override
  String get errorBadCertificate => 'الاتصال غير آمن. حاول مرة أخرى لاحقاً.';

  @override
  String get errorCancelled => 'تم إلغاء الطلب.';

  @override
  String get errorBadRequest => 'الطلب غير صالح. تحقق من بياناتك.';

  @override
  String get errorUnauthorized => 'انتهت جلستك. سجّل الدخول مرة أخرى.';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorForbidden => 'ليست لديك صلاحية للقيام بذلك.';

  @override
  String get errorNotFound => 'لم يتم العثور على ما تبحث عنه.';

  @override
  String get errorConflict => 'هذا موجود بالفعل.';

  @override
  String get errorValidation => 'بعض البيانات التي أدخلتها غير صالحة.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة جداً. انتظر قليلاً ثم حاول مرة أخرى.';

  @override
  String get errorServer => 'حدث خطأ في الخادم. حاول مرة أخرى لاحقاً.';

  @override
  String get errorServiceUnavailable =>
      'الخدمة غير متاحة مؤقتاً. حاول مرة أخرى لاحقاً.';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get invalidEmail => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String passwordTooShort(int min) {
    return 'يجب ألا تقل كلمة المرور عن $min أحرف.';
  }

  @override
  String get permissionNeededTitle => 'مطلوب إذن';

  @override
  String get permissionContinue => 'متابعة';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String permissionBlockedBody(String reason) {
    return '$reason\n\nهذا الإذن مُعطّل. افتح الإعدادات واسمح به للمتابعة.';
  }

  @override
  String get cameraPermissionReason =>
      'تُستخدم الكاميرا لالتقاط الصور التي ترفعها.';

  @override
  String get locationPermissionReason => 'يُستخدم موقعك لتتبّع رحلاتك.';

  @override
  String get backgroundLocationPermissionReason =>
      'لمواصلة التتبّع عند إغلاق التطبيق، اختر \"السماح طوال الوقت\" في الشاشة التالية.';

  @override
  String get notificationPermissionReason =>
      'يظهر إشعار أثناء تشغيل التتبّع حتى تكون على علم دائماً.';

  @override
  String get batteryOptimizationReason =>
      'بعض الهواتف توقف التتبّع لتوفير البطارية. اسمح للتطبيق بالعمل دون قيود البطارية ليستمر التتبّع.';

  @override
  String get locationServiceOffTitle => 'الموقع مُغلق';

  @override
  String get locationServiceOffBody => 'شغّل موقع الهاتف (GPS) لبدء التتبّع.';

  @override
  String get locationTracking => 'تتبّع الموقع';

  @override
  String get trackingOn => 'التتبّع يعمل';

  @override
  String get trackingOff => 'التتبّع متوقف';

  @override
  String get trackingStartFailed => 'تعذّر بدء التتبّع. حاول مرة أخرى.';

  @override
  String lastLocation(String latitude, String longitude) {
    return 'آخر موقع: $latitude، $longitude';
  }

  @override
  String get trackingNotificationTitle => 'جارٍ تتبّع موقعك';

  @override
  String get trackingNotificationText =>
      'تتم مشاركة موقعك أثناء تشغيل التتبّع.';

  @override
  String get uploads => 'الملفات المرفوعة';

  @override
  String get uploadFile => 'رفع ملفات';

  @override
  String get uploadWaiting => 'في انتظار الرفع';

  @override
  String uploadProgress(int percent, String sent, String total) {
    return '$percent٪ · $sent من $total';
  }

  @override
  String get uploadCompleted => 'تم الرفع';

  @override
  String get uploadFailed => 'فشل الرفع';

  @override
  String get uploadCancelled => 'تم إلغاء الرفع';

  @override
  String get uploadInterrupted => 'لم يكتمل: غادرت التطبيق قبل انتهاء الرفع.';

  @override
  String get uploadInterruptedTitle => 'لم يكتمل الرفع';

  @override
  String uploadInterruptedMessage(String name) {
    return 'لم يتم رفع $name لأنك غادرت التطبيق. اضغط إعادة المحاولة لرفعه مرة أخرى.';
  }

  @override
  String uploadsInterruptedMessage(int count) {
    return 'لم يتم رفع $count ملفات لأنك غادرت التطبيق. اضغط إعادة المحاولة لرفعها مرة أخرى.';
  }

  @override
  String get uploadPickAgain => 'اختر الملف مرة أخرى لرفعه.';

  @override
  String get uploadStalled =>
      'توقف الرفع عن التقدّم. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get dismiss => 'إخفاء';

  @override
  String get cancelUpload => 'إلغاء الرفع';

  @override
  String get noUploads => 'لا توجد ملفات مرفوعة بعد.';

  @override
  String get viewPhoto => 'عرض الصورة';

  @override
  String get rotateLeft => 'تدوير لليسار';

  @override
  String get rotateRight => 'تدوير لليمين';

  @override
  String imageCounter(int index, int count) {
    return '$index من $count';
  }

  @override
  String get emailOrPhone => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get phone => 'الهاتف';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get countryCode => 'رمز الدولة';

  @override
  String get invalidPhone => 'أدخل رقم هاتف صحيحاً.';

  @override
  String get invalidEmailOrPhone =>
      'أدخل بريداً إلكترونياً أو رقم هاتف صحيحاً.';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get otpTitle => 'أدخل الرمز';

  @override
  String otpSentSms(int length) {
    return 'أرسلنا رمزاً من $length أرقام برسالة نصية إلى';
  }

  @override
  String otpSentWhatsApp(int length) {
    return 'أرسلنا رمزاً من $length أرقام عبر واتساب إلى';
  }

  @override
  String otpSentEmail(int length) {
    return 'أرسلنا رمزاً من $length أرقام بالبريد الإلكتروني إلى';
  }

  @override
  String get otpChannelSms => 'رسالة نصية';

  @override
  String get otpChannelWhatsApp => 'واتساب';

  @override
  String get otpChannelEmail => 'البريد الإلكتروني';

  @override
  String sendByInstead(String channel) {
    return 'أرسل عبر $channel بدلاً من ذلك';
  }

  @override
  String resendCodeIn(String time) {
    return 'إعادة إرسال الرمز بعد $time';
  }

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String get otpResent => 'تم إرسال رمز جديد.';

  @override
  String get otpInvalid =>
      'الرمز غير صحيح أو انتهت صلاحيته. تحقّق منه وحاول مرة أخرى.';

  @override
  String get verify => 'تحقّق';

  @override
  String get change => 'تغيير';

  @override
  String demoOtpHint(String code) {
    return 'رمز تجريبي: $code';
  }

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordBody =>
      'أدخل البريد الإلكتروني أو رقم الهاتف الخاص بحسابك. سنرسل لك رمزاً.';

  @override
  String get sendCodeTo => 'سنرسل رمزاً إلى:';

  @override
  String get useAnotherContact => 'استخدام بريد إلكتروني أو رقم هاتف آخر';

  @override
  String get useSavedContact => 'استخدام بريد إلكتروني أو رقم محفوظ';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get newPasswordTitle => 'اختر كلمة مرور جديدة';

  @override
  String get newPasswordBody => 'يجب أن تختلف كلمة المرور الجديدة عن القديمة.';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get savePassword => 'حفظ كلمة المرور';

  @override
  String get passwordChanged =>
      'تم تغيير كلمة المرور. سجّل الدخول بالكلمة الجديدة.';

  @override
  String get biometricLogin => 'تسجيل الدخول بالبصمة';

  @override
  String get biometricSettingTitle => 'الدخول بالبصمة وقفل التطبيق';

  @override
  String get biometricSettingBody =>
      'استخدم بصمة الإصبع أو الوجه لتسجيل الدخول ولفتح التطبيق.';

  @override
  String get biometricPromptTitle => 'تأكيد هويتك';

  @override
  String get appLocked => 'التطبيق مقفل';

  @override
  String get appLockedBody =>
      'استخدم بصمة الإصبع أو الوجه للمتابعة من حيث توقفت.';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get usePasswordInstead => 'تسجيل الدخول بكلمة المرور بدلاً من ذلك';

  @override
  String get biometricChangedTitle => 'تغيّرت البصمات';

  @override
  String get biometricChangedBody =>
      'تغيّرت بصمات الإصبع أو الوجه على هذا الهاتف. حفاظاً على أمانك، تم إيقاف الدخول بالبصمة. سجّل الدخول بكلمة المرور ثم فعّله مرة أخرى.';

  @override
  String get biometricRevoked =>
      'الدخول بالبصمة لم يعد صالحاً. سجّل الدخول بكلمة المرور ثم فعّله مرة أخرى.';

  @override
  String get biometricNotEnrolled =>
      'أضف بصمة إصبع أو وجه من إعدادات الهاتف أولاً.';

  @override
  String get biometricFailed =>
      'لم ينجح التحقق بالبصمة. حاول مرة أخرى أو استخدم كلمة المرور.';

  @override
  String get biometricTurnedOn => 'تم تفعيل الدخول بالبصمة.';

  @override
  String get forgotPasswordLinkBody =>
      'أدخل البريد الإلكتروني أو رقم الهاتف الخاص بحسابك. سنرسل لك رابطاً لإعادة تعيين كلمة المرور.';

  @override
  String get sendLinkTo => 'سنرسل رابط إعادة التعيين إلى:';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get usePhoneForCode =>
      'تُرسل الرموز إلى أرقام الهاتف فقط. أدخل رقم هاتفك.';

  @override
  String get useEmailForCode =>
      'تُرسل الرموز بالبريد الإلكتروني فقط. أدخل بريدك.';

  @override
  String get resetLinkSentTitle => 'تفقّد رسائلك';

  @override
  String get resetLinkSentBody =>
      'إذا كان هناك حساب، فقد أرسلنا رابطاً لإعادة تعيين كلمة المرور إلى:';

  @override
  String get backToLogin => 'العودة لتسجيل الدخول';

  @override
  String get justNow => 'الآن';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get tomorrow => 'غداً';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String inMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلال $count دقيقة',
      few: 'خلال $count دقائق',
      two: 'خلال دقيقتين',
      one: 'خلال دقيقة',
    );
    return '$_temp0';
  }

  @override
  String inHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلال $count ساعة',
      few: 'خلال $count ساعات',
      two: 'خلال ساعتين',
      one: 'خلال ساعة',
    );
    return '$_temp0';
  }

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلال $count يوم',
      few: 'خلال $count أيام',
      two: 'خلال يومين',
      one: 'خلال يوم',
    );
    return '$_temp0';
  }

  @override
  String get stageDraft => 'مسودة';

  @override
  String get stageNotSynced => 'لم تُزامن';

  @override
  String get stageReturned => 'مُعادة';

  @override
  String get stageInReview => 'في المراجعة';

  @override
  String get stageFirstWarning => 'الإنذار الأول';

  @override
  String get stageSecondWarning => 'الإنذار الثاني';

  @override
  String get stageCutOff => 'القطع ورفع العداد';

  @override
  String get stageLegalAffairs => 'الشئون القانونية';

  @override
  String get stageReconciled => 'تم التصالح';

  @override
  String get stageRemoval => 'الإزالة';

  @override
  String get taskAssigned => 'مسندة';

  @override
  String get taskUnassigned => 'بدون مسؤول';

  @override
  String get taskDelivered => 'تم التسليم';

  @override
  String get taskExecuted => 'نُفذت';

  @override
  String get taskCutOff => 'تم القطع';

  @override
  String get taskRemoved => 'أُزيلت';

  @override
  String get taskFailed => 'تعذّر';

  @override
  String get taskOverdue => 'متأخرة';

  @override
  String get syncPending => 'في الانتظار';

  @override
  String get syncRejected => 'مرفوضة';

  @override
  String get syncSent => 'تم الإرسال';

  @override
  String get categoryEncroachment => 'تعدي';

  @override
  String get createEncroachment => 'إنشاء تعدي';

  @override
  String get createContractViolation => 'إنشاء مخالفة';

  @override
  String get categoryContractViolation => 'مخالفة';

  @override
  String get dueToday => 'باقي اليوم';

  @override
  String dueOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخرة $count يومًا',
      few: 'متأخرة $count أيام',
      two: 'متأخرة يومين',
      one: 'متأخرة يوم',
    );
    return '$_temp0';
  }

  @override
  String dueRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متبق $count يومًا',
      few: 'متبق $count أيام',
      two: 'متبق يومان',
      one: 'متبق يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get navMyViolations => 'مخالفاتي';

  @override
  String get navViolations => 'المخالفات';

  @override
  String get navRequests => 'الطلبات';

  @override
  String get navSync => 'المزامنة';

  @override
  String get navAccount => 'حسابي';

  @override
  String get roleRegistrar => 'مسجل المخالفات والخلسات';

  @override
  String get roleReviewer => 'مراجع ومعتمد المخالفات';

  @override
  String get roleWarningDeliverer => 'مسلم الإنذار الأول والثاني';

  @override
  String get roleCutOffTeam => 'فريق القطع ورفع العداد';

  @override
  String get roleRemovalTeam => 'فريق الإزالة';

  @override
  String get roleInspector => 'القائم بالمعاينة';

  @override
  String get roleBranchSupervisor => 'مشرف الفرع';

  @override
  String roleScreenTag(String role) {
    return 'شاشة $role';
  }

  @override
  String wizardStep(int current, int total, String title) {
    return 'الخطوة $current من $total: $title';
  }

  @override
  String get draftSavedOnDevice => 'مسودة محفوظة على الجهاز';

  @override
  String get capturePhoto => 'التقاط';

  @override
  String get done => 'تم';

  @override
  String get signHere => 'وقّع هنا';

  @override
  String get clearSignature => 'مسح';

  @override
  String get refuseSignature => 'رفض التوقيع';

  @override
  String get geoLocation => 'الموقع الجغرافي';

  @override
  String geoAccuracy(int meters) {
    return 'الدقة ± $meters م';
  }

  @override
  String get refresh => 'تحديث';

  @override
  String get appName => 'تطبيق العمل الميداني';

  @override
  String get appSubtitle => 'منظومة المخالفات والمعاينات';

  @override
  String get loginWelcome => 'سجّل الدخول بحساب العمل الخاص بك';

  @override
  String get loginAccountsNote =>
      'الحسابات تُنشأ من إدارة النظام. إذا لم يكن لديك حساب، تواصل مع مشرفك.';

  @override
  String get noAppRole =>
      'حسابك ليس له دور في التطبيق الميداني. تواصل مع مشرفك.';

  @override
  String branchName(String name) {
    return 'فرع $name';
  }

  @override
  String get encroachmentSubtitle => 'خلسة مياه أو خلسة صرف صحي';

  @override
  String get contractViolationTitle => 'مخالفة شروط تعاقد';

  @override
  String get contractViolationSubtitle =>
      'العداد والنشاط والتوصيلات والأدوار · 10 أنواع';

  @override
  String get pendingSync => 'منتظرة مزامنة';

  @override
  String get returnedViolations => 'المعاد توجيهها';

  @override
  String get draftViolations => 'المسودات';

  @override
  String get allMyViolations => 'كل مخالفاتي';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get registrarSearchHint =>
      'ابحث برقم الاشتراك أو رقم المخالفة أو امسح الباركود';

  @override
  String returnReasonLabel(String reason) {
    return 'السبب: $reason';
  }

  @override
  String draftStepLabel(int step, int total) {
    return 'الخطوة $step من $total · محفوظة على الجهاز';
  }

  @override
  String subscriptionLabel(String number) {
    return 'اشتراك $number';
  }

  @override
  String get noItems => 'لا يوجد';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterContractViolations => 'مخالفات';

  @override
  String get filterDrafts => 'مسودات';

  @override
  String get filterPaid => 'دُفعت';

  @override
  String get kpiEncroachments => 'خلسات';

  @override
  String get returnedFromReview => 'مُعادة من المراجعة (إعادة توجيه)';

  @override
  String get completedViolations => 'مخالفاتي التامة';

  @override
  String get myViolationsSearchHint =>
      'ابحث في مخالفاتك برقم المخالفة أو اسم المخالف';

  @override
  String get fieldSubService => 'الخدمة الفرعية';

  @override
  String get fieldViolationType => 'نوع المخالفة';

  @override
  String get fieldWaterReference => 'رقم مخالفة المياه أو رقم الاشتراك';

  @override
  String get fieldWaterReferenceHint =>
      'أو اختر «يوجد مصدر آخر للمياه» بالأسفل';

  @override
  String get fieldHasOtherWaterSource =>
      'هل يوجد مصدر آخر للمياه؟ (طلمبة حبشية)';

  @override
  String get fieldWaterConnectionDiameter => 'قطر وصلة المياه';

  @override
  String get fieldSector => 'القطاع';

  @override
  String get fieldSectorHint => 'من صلاحية المستخدم';

  @override
  String get fieldBranch => 'الفرع';

  @override
  String get fieldBranchHint => 'مرتبط بالقطاع';

  @override
  String get fieldGroup => 'المجموعة';

  @override
  String get fieldArea => 'المنطقة';

  @override
  String get fieldAreaHint => 'مرتبطة بالمجموعة';

  @override
  String get fieldNearestRoute => 'أقرب خط سير';

  @override
  String get fieldNearestRouteHint => 'حسب الحاجة';

  @override
  String get fieldResidentialBlock => 'المربع السكني';

  @override
  String get fieldResidentialBlockHint => 'مرتبط بالمنطقة';

  @override
  String get fieldStreet => 'الشارع';

  @override
  String get fieldStreetHint => 'مرتبط بالمربع';

  @override
  String get fieldBuilding => 'المبنى';

  @override
  String get fieldBuildingHint => 'مرتبط بالشارع';

  @override
  String get fieldGeoLocation => 'الموقع الجغرافي';

  @override
  String get fieldCustomerType => 'نوع العميل';

  @override
  String get fieldSubscriptionNumber => 'رقم الاشتراك';

  @override
  String get fieldSubscriptionNumberHint =>
      'يجلب اسم المشترك والعنوان والنشاط من الفوترة';

  @override
  String get fieldOffenderName => 'اسم المخالف رباعي';

  @override
  String get fieldOffenderNameHint => 'لخلسة المياه 15 حرفًا على الأقل';

  @override
  String get fieldFacilityName => 'صاحب / اسم المنشأة';

  @override
  String get fieldAddress => 'العنوان';

  @override
  String get fieldMeterStatus => 'حالة العداد';

  @override
  String get fieldSubscriberName => 'اسم المشترك';

  @override
  String get fieldSubscriberNameHint =>
      'يُملأ من الفوترة عند إدخال رقم الاشتراك';

  @override
  String get fieldBeneficiaryName => 'اسم المستفيد (المخالف الفعلي)';

  @override
  String get fieldIdentityType => 'نوع تحقيق الشخصية';

  @override
  String get fieldNationalId => 'الرقم القومي';

  @override
  String get fieldNationalIdHint =>
      '14 رقمًا بالضبط. لا يمكن إكمال التسجيل بدونه';

  @override
  String get fieldPhone => 'رقم الهاتف';

  @override
  String get fieldNeedsNationalIdInquiry => 'هل يحتاج إلى استعلام رقم قومي؟';

  @override
  String get fieldIsInstallment => 'هل تم التقسيط؟';

  @override
  String get fieldMainActivity => 'النشاط الرئيسي';

  @override
  String get fieldSubActivity => 'النشاط الفرعي';

  @override
  String get fieldSubActivityHint => 'مرتبط بالنشاط الرئيسي';

  @override
  String get fieldToActivity => 'إلى نشاط';

  @override
  String get fieldConsumptionType => 'نوع الاستهلاك';

  @override
  String get fieldConsumptionTypeHint => 'إجباري إذا كان النشاط غير منزلي';

  @override
  String get fieldConnectionDiameter => 'قطر الوصلة';

  @override
  String get fieldMainLineDiameter => 'قطر الخط الرئيسي';

  @override
  String get fieldToDiameter => 'إلى قطر';

  @override
  String get fieldModificationStatus => 'حالة التعديل';

  @override
  String get fieldMeterReading => 'قراءة العداد';

  @override
  String get fieldBuildingDescription => 'وصف المبنى';

  @override
  String get fieldFloorsCount => 'عدد الأدوار';

  @override
  String get fieldUnitArea => 'المساحة (م²)';

  @override
  String get fieldViolatingFloor => 'الدور (الدور المخالف)';

  @override
  String get fieldFromFloor => 'من دور';

  @override
  String get fieldToFloor => 'إلى دور';

  @override
  String get fieldFromHouse => 'من منزل';

  @override
  String get fieldToHouse => 'إلى منزل';

  @override
  String get fieldConsumptionDeductionReason => 'أسباب خصم الاستهلاك';

  @override
  String get fieldDeductionSubscriptionNumber => 'رقم اشتراك وحدة القياس';

  @override
  String get fieldDeductionSubscriptionNumberHint => 'مع سبب «وجود وحدة قياس»';

  @override
  String get fieldWaterUsageStartDate => 'تاريخ بدء استخدام المياه';

  @override
  String get fieldWaterUsageStartDateHint =>
      'يجب أن يكون خلال آخر 36 شهرًا من تاريخ التسجيل';

  @override
  String get fieldConnectionRemovalDate => 'تاريخ إزالة الوصلة';

  @override
  String get fieldCollectorName => 'اسم المحصل';

  @override
  String get fieldSewageServiceStatus => 'حالة الصرف الصحي بالمنطقة';

  @override
  String get fieldBuildingsCalculatedBefore => 'هل تم احتساب المباني سابقًا؟';

  @override
  String get fieldCalculateSewageConsumption => 'هل يتم احتساب استهلاك صرف؟';

  @override
  String get fieldConstructionLines => 'معادلة الإنشاءات';

  @override
  String get fieldConstructionLinesHint =>
      'اختياري. سطر لكل دور أو جزء من المبنى';

  @override
  String get fieldIsCut => 'موقف المخالفة';

  @override
  String get fieldNoCutReason => 'سبب عدم القطع';

  @override
  String get fieldNotes => 'ملاحظات';

  @override
  String get fieldPhotos => 'صور المخالفة';

  @override
  String get fieldPhotosHint => 'صورة واحدة على الأقل';

  @override
  String get fieldDocuments => 'المستندات المطلوبة لنوع المخالفة';

  @override
  String get fieldDiscovererName => 'اسم مكتشف المخالفة';

  @override
  String get fieldDiscovererNameHint => 'المستخدم الحالي تلقائيًا';

  @override
  String get fieldEditor => 'محرر المخالفة';

  @override
  String get fieldEditorHint => 'محررو الفرع (مأمور الضبط القضائي)';

  @override
  String get fieldPayerCategory => 'فئة جهة الولاية';

  @override
  String get fieldPayer => 'القائم بالسداد (جهة الولاية)';

  @override
  String get fieldPayerHint => 'مرتبط بالفئة';

  @override
  String get fieldSignature => 'توقيع المخالف / المستلم';

  @override
  String get stepType => 'النوع';

  @override
  String get stepLocation => 'الموقع';

  @override
  String get stepOffender => 'بيانات المخالف';

  @override
  String get stepBuilding => 'المبنى والوصلة';

  @override
  String get stepConstructions => 'معادلة الإنشاءات';

  @override
  String get stepDescription => 'وصف المخالفة';

  @override
  String get stepMedia => 'الصور والمستندات';

  @override
  String get stepDiscoverer => 'المكتشف والمحرر';

  @override
  String get stepReview => 'المراجعة والإرسال';

  @override
  String get violationTypeWaterStealth => 'وصلة خلسة مياه';

  @override
  String get violationTypeActivityChange => 'شروط تعاقد من نشاط لنشاط';

  @override
  String get violationTypeMeterTampering => 'تلاعب عداد';

  @override
  String get violationTypeMeterRemoval => 'رفع عداد';

  @override
  String get violationTypeWaterConnectionChange =>
      'تعديل توصيلة مياه بدون إجراءات';

  @override
  String get violationTypeNeighborHouse => 'شروط تعاقد لمنزل مجاور';

  @override
  String get violationTypeExtraFloor => 'شروط تعاقد دور إضافي';

  @override
  String get violationTypeWaterSpraying => 'رش مياه';

  @override
  String get violationTypeSewageStealth => 'وصلة خلسة صرف صحي';

  @override
  String get violationTypeSewageConnectionChange =>
      'تعديل توصيلة صرف بدون إجراءات';

  @override
  String get violationTypeSewageContractTerms => 'شروط تعاقد صرف صحي';

  @override
  String get violationTypeMeterRelocation => 'تغيير مكان عداد';

  @override
  String get errorNationalIdLength => 'الرقم القومي يجب أن يكون 14 رقمًا.';

  @override
  String get errorNameNotQuadruple => 'اكتب الاسم رباعيًا.';

  @override
  String get errorNameTooShort =>
      'اسم المخالف في خلسة المياه 15 حرفًا على الأقل.';

  @override
  String get errorInvalidPhone => 'رقم الهاتف يبدأ بـ 01 ويتكون من 11 رقمًا.';

  @override
  String get errorStartDateTooOld => 'التاريخ يجب أن يكون خلال آخر 36 شهرًا.';

  @override
  String get errorStartDateInFuture => 'لا يمكن أن يكون التاريخ في المستقبل.';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get isCutYes => 'تم القطع';

  @override
  String get isCutNo => 'لم يتم القطع';

  @override
  String get previous => 'السابق';

  @override
  String get sendViolation => 'إرسال';

  @override
  String get chooseOption => 'اختر';

  @override
  String get recordEncroachmentTitle => 'تسجيل تعدي (خلسة)';

  @override
  String get recordContractViolationTitle => 'تسجيل مخالفة شروط تعاقد';

  @override
  String get fieldSubscriptionNumberPlaceholder => 'رقم الاشتراك';

  @override
  String get fieldOffenderNamePlaceholder => 'الاسم رباعي';

  @override
  String get fieldNationalIdPlaceholder => '14 رقم';

  @override
  String get fieldPhonePlaceholder => '01xxxxxxxxx';

  @override
  String get fieldNearestRoutePlaceholder =>
      'مثال: بعد مسجد [الاسم] على شارع [الاسم]';

  @override
  String get fieldNotesPlaceholder => 'وصف المخالفة كما في الموقع';

  @override
  String get fieldDatePlaceholder => 'يوم/شهر/سنة';

  @override
  String get fieldViolationTypeEncroachment => 'نوع الخلسة';

  @override
  String get violationTypeWaterStealthDescription =>
      'وصلة خلسة على شبكة المياه';

  @override
  String get violationTypeSewageStealthDescription =>
      'وصلة خلسة على شبكة الصرف الصحي';

  @override
  String get sectionSewageEncroachment => 'إذا كانت خلسة صرف صحي';

  @override
  String get sectionSewageContract => 'إذا كانت المخالفة على الصرف';

  @override
  String get sectionBeneficiary => 'المستفيد والمشترك';

  @override
  String get sectionActivity => 'النشاط';

  @override
  String get sectionConnection => 'الوصلة والعداد';

  @override
  String get sectionBuilding => 'المبنى';

  @override
  String get sectionConsumption => 'الاستهلاك والحساب';
}
