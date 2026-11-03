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
  String get country => 'الدولة';

  @override
  String get typeToSearch => 'اكتب للبحث';

  @override
  String get openShortSheet => 'فتح نافذة قصيرة';

  @override
  String get openLongSheet => 'فتح نافذة طويلة';

  @override
  String get shortSheetBody =>
      'هذه النافذة بطول محتواها فقط. اضغط خارجها أو اسحبها لأسفل لإغلاقها.';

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
  String get showSuccess => 'عرض رسالة نجاح';

  @override
  String get showError => 'عرض رسالة خطأ';

  @override
  String get demoSuccessMessage => 'تم حفظ تغييراتك.';

  @override
  String get demoErrorMessage => 'تعذّر حفظ تغييراتك.';

  @override
  String get openDialog => 'فتح نافذة منبثقة';

  @override
  String get dialogTitle => 'حفظ التغييرات؟';

  @override
  String get dialogBody => 'سيتم حفظ تغييراتك في حسابك.';

  @override
  String get screenStates => 'حالات الشاشة';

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
  String get paginatedList => 'قائمة بصفحات (اسحب لأسفل للتحديث)';

  @override
  String itemNumber(int number) {
    return 'عنصر $number';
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
  String get uploadFile => 'رفع ملف';

  @override
  String get takePhotoAndUpload => 'التقاط صورة ورفعها';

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
}
