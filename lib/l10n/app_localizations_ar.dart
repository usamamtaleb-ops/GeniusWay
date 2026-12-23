// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'GeniusWay';

  @override
  String get tagline => 'للتدريب والتطوير';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get errorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get confirmDelete => 'هل تريد حذف هذا العنصر؟ لا يمكن التراجع عن ذلك.';

  @override
  String get requiredField => 'هذا الحقل مطلوب';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get resetSent => 'أرسلنا رابط إعادة تعيين كلمة المرور إلى بريدك.';

  @override
  String get noAccount => 'جديد في GeniusWay؟ أنشئ حسابًا';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get iAmTrainer => 'أريد الانضمام كمدرب';

  @override
  String get specialty => 'التخصص';

  @override
  String get trainerPendingNote =>
      'تتم مراجعة حسابات المدربين من الإدارة قبل نشر الدورات.';

  @override
  String get demoBanner =>
      'وضع التجربة: البيانات لا تُحفظ. جرّب student@geniusway.app أو ibrahim@geniusway.app أو usama@geniusway.app أو admin@geniusway.app بكلمة المرور 123456.';

  @override
  String get errInvalidCredential =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errEmailInUse => 'هذا البريد مسجّل مسبقًا.';

  @override
  String get errWeakPassword => 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.';

  @override
  String get errInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get errNetwork => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errPermission => 'ليست لديك صلاحية لهذا الإجراء.';

  @override
  String get navExplore => 'استكشف';

  @override
  String get navMyLearning => 'تعلّمي';

  @override
  String get navLive => 'مباشر';

  @override
  String get navProfile => 'حسابي';

  @override
  String get navDashboard => 'التدريس';

  @override
  String get navAdmin => 'الإدارة';

  @override
  String get searchCourses => 'ابحث عن دورة';

  @override
  String get allCategories => 'الكل';

  @override
  String get noCourses => 'لا توجد دورات بعد.';

  @override
  String welcomeUser(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get exploreHeadline => 'ماذا تريد أن تتعلم اليوم؟';

  @override
  String lessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count درس',
      many: '$count درسًا',
      few: '$count دروس',
      two: 'درسان',
      one: 'درس واحد',
      zero: 'لا توجد دروس',
    );
    return '$_temp0';
  }

  @override
  String studentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متدرب',
      many: '$count متدربًا',
      few: '$count متدربين',
      two: 'متدربان',
      one: 'متدرب واحد',
      zero: 'لا يوجد متدربون',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count دقيقة';
  }

  @override
  String get levelBeginner => 'مبتدئ';

  @override
  String get levelIntermediate => 'متوسط';

  @override
  String get levelAdvanced => 'متقدم';

  @override
  String byTrainer(String name) {
    return 'تقديم $name';
  }

  @override
  String get enroll => 'التحق مجانًا';

  @override
  String get enrolled => 'ملتحق';

  @override
  String get enrolledSuccess => 'تم التحاقك بالدورة. تعلّمًا ممتعًا!';

  @override
  String get aboutCourse => 'عن الدورة';

  @override
  String get lessons => 'الدروس';

  @override
  String get quizzes => 'الاختبارات';

  @override
  String get recorded => 'مسجّل';

  @override
  String get liveSession => 'جلسة مباشرة';

  @override
  String progress(int percent) {
    return 'أُنجز $percent%';
  }

  @override
  String get share => 'مشاركة';

  @override
  String shareText(String title) {
    return 'انضم إليّ في منصة GeniusWay: $title';
  }

  @override
  String get enrollToAccess => 'التحق بالدورة للوصول إلى الدروس والاختبارات.';

  @override
  String get noLessons => 'لا توجد دروس بعد.';

  @override
  String get noQuizzes => 'لا توجد اختبارات بعد.';

  @override
  String get noEnrollments => 'غير مسجّل في أي دورة بعد.';

  @override
  String get browseCourses => 'تصفّح الدورات';

  @override
  String get markComplete => 'تحديد كمكتمل';

  @override
  String get completed => 'مكتمل';

  @override
  String get openVideo => 'فتح الفيديو';

  @override
  String get videoUnavailable => 'لا يوجد رابط فيديو لهذا الدرس.';

  @override
  String get joinLive => 'انضم للجلسة المباشرة';

  @override
  String get addToCalendar => 'أضف إلى تقويم Google';

  @override
  String startsAt(String date) {
    return 'تبدأ $date';
  }

  @override
  String get liveNow => 'مباشر الآن';

  @override
  String get liveEnded => 'انتهت';

  @override
  String get liveUpcoming => 'قادمة';

  @override
  String get copyLink => 'نسخ الرابط';

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String get poweredByJitsi =>
      'غرفة فيديو مجانية عبر Jitsi Meet — تعمل من المتصفح أو تطبيق Jitsi.';

  @override
  String get startQuiz => 'ابدأ الاختبار';

  @override
  String get externalQuiz => 'اختبار خارجي';

  @override
  String get openQuizLink => 'فتح رابط الاختبار';

  @override
  String questionOf(int index, int total) {
    return 'السؤال $index من $total';
  }

  @override
  String get next => 'التالي';

  @override
  String get previous => 'السابق';

  @override
  String get submit => 'إرسال';

  @override
  String yourScore(int score, int total, int percent) {
    return 'نتيجتك: $score/$total ($percent%)';
  }

  @override
  String get passed => 'ناجح — أحسنت!';

  @override
  String get failed => 'لم تجتز الاختبار بعد. راجع الدروس وحاول مجددًا.';

  @override
  String get retake => 'إعادة الاختبار';

  @override
  String get answerAll => 'يرجى الإجابة عن جميع الأسئلة.';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال',
      many: '$count سؤالًا',
      few: '$count أسئلة',
      two: 'سؤالان',
      one: 'سؤال واحد',
    );
    return '$_temp0';
  }

  @override
  String passMarkLabel(int percent) {
    return 'درجة النجاح: $percent%';
  }

  @override
  String get upcomingLive => 'الجلسات المباشرة';

  @override
  String get noLiveSessions => 'لا توجد جلسات مباشرة مجدولة لدوراتك.';

  @override
  String get language => 'اللغة';

  @override
  String get systemDefault => 'لغة الجهاز';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get bio => 'نبذة';

  @override
  String get roleStudent => 'متدرب';

  @override
  String get roleTrainer => 'مدرب';

  @override
  String get roleAdmin => 'مدير المنصة';

  @override
  String get pendingApproval => 'بانتظار الموافقة';

  @override
  String get myResults => 'نتائج اختباراتي';

  @override
  String get noResults => 'لا توجد محاولات اختبار بعد.';

  @override
  String get about => 'عن GeniusWay';

  @override
  String get myCourses => 'دوراتي';

  @override
  String get newCourse => 'دورة جديدة';

  @override
  String get published => 'منشورة';

  @override
  String get draft => 'مسودة';

  @override
  String get editCourse => 'تعديل الدورة';

  @override
  String get courseTitle => 'عنوان الدورة';

  @override
  String get description => 'الوصف';

  @override
  String get category => 'التصنيف';

  @override
  String get level => 'المستوى';

  @override
  String get teachingLanguage => 'لغة التدريس';

  @override
  String get coverUrl => 'رابط صورة الغلاف (اختياري)';

  @override
  String get publishCourse => 'نشر';

  @override
  String get addLesson => 'إضافة درس';

  @override
  String get editLesson => 'تعديل الدرس';

  @override
  String get lessonTitle => 'عنوان الدرس';

  @override
  String get lessonType => 'نوع الدرس';

  @override
  String get videoUrl => 'رابط الفيديو';

  @override
  String get videoUrlHint =>
      'YouTube أو Vimeo أو Google Drive أو أي رابط فيديو';

  @override
  String get durationMin => 'المدة (بالدقائق)';

  @override
  String get liveDateTime => 'التاريخ والوقت';

  @override
  String get pickDateTime => 'اختر التاريخ والوقت';

  @override
  String get meetingUrl => 'رابط الاجتماع (اختياري)';

  @override
  String get meetingUrlHint =>
      'اتركه فارغًا لإنشاء غرفة Jitsi Meet مجانية، أو الصق رابط Zoom / Google Meet';

  @override
  String get order => 'الترتيب';

  @override
  String get addQuiz => 'إضافة اختبار';

  @override
  String get editQuiz => 'تعديل الاختبار';

  @override
  String get quizTitle => 'عنوان الاختبار';

  @override
  String get quizType => 'نوع الاختبار';

  @override
  String get internalQuiz => 'اختبار داخلي (تصحيح تلقائي)';

  @override
  String get externalLink => 'رابط خارجي';

  @override
  String get externalUrl => 'رابط الاختبار';

  @override
  String get externalUrlHint => 'Google Forms أو Microsoft Forms أو Kahoot…';

  @override
  String get passMark => 'درجة النجاح (%)';

  @override
  String get addQuestion => 'إضافة سؤال';

  @override
  String questionN(int n) {
    return 'السؤال $n';
  }

  @override
  String optionN(int n) {
    return 'الخيار $n';
  }

  @override
  String get correctAnswerHint => 'اختر الإجابة الصحيحة';

  @override
  String get addOption => 'إضافة خيار';

  @override
  String get results => 'النتائج';

  @override
  String get accountPending =>
      'حساب المدرب بانتظار موافقة الإدارة. ستتمكن من إنشاء الدورات بعد الموافقة.';

  @override
  String get accountRejected =>
      'لم تتم الموافقة على طلب الانضمام كمدرب. تواصل مع فريق GeniusWay للتفاصيل.';

  @override
  String get emptyTrainerCourses => 'أنشئ دورتك الأولى لتبدأ التدريس.';

  @override
  String get pendingTrainers => 'طلبات المدربين';

  @override
  String get allTrainersTitle => 'كل المدربين';

  @override
  String get approve => 'موافقة';

  @override
  String get reject => 'رفض';

  @override
  String get noPending => 'لا توجد طلبات معلّقة.';

  @override
  String get approved => 'معتمد';

  @override
  String get rejected => 'مرفوض';

  @override
  String get saveCourseFirst => 'احفظ بيانات الدورة أولًا.';

  @override
  String get catEngCad => 'الرسم والنمذجة ثلاثية الأبعاد';

  @override
  String get catEngBim => 'نمذجة معلومات البناء BIM والعمارة';

  @override
  String get catEngCivil => 'الهندسة المدنية والبنية التحتية';

  @override
  String get catEngRender => 'الإظهار المعماري';

  @override
  String get catEngStructural => 'الهندسة الإنشائية';

  @override
  String get catManagement => 'الإدارة والقيادة';

  @override
  String get catHumanDev => 'التنمية البشرية';

  @override
  String get catLanguages => 'اللغات';

  @override
  String get catMedical => 'العلوم الطبية والصحية';

  @override
  String get catMethodologies => 'المنهجيات والمناهج';

  @override
  String get catOther => 'أخرى';

  @override
  String get engineeringSoftware => 'البرامج الهندسية';

  @override
  String get software => 'البرنامج (اختياري)';

  @override
  String get noSoftware => 'بدون';

  @override
  String get fieldsTitle => 'مجالات التدريب';

  @override
  String get catEngAi => 'الذكاء الاصطناعي المعماري';

  @override
  String get continueWithGoogle => 'الدخول بحساب Google';

  @override
  String get orDivider => 'أو';

  @override
  String get errGoogleNotReady =>
      'الدخول بحساب Google يعمل بعد ربط المنصة بـ Firebase. جرّب الحسابات التجريبية حاليًا.';

  @override
  String get errPopupBlocked =>
      'المتصفح منع نافذة Google. اسمح بالنوافذ المنبثقة لهذا الموقع ثم حاول مرة أخرى.';

  @override
  String get errGoogleNotEnabled =>
      'الدخول بحساب Google غير مفعّل لهذا الموقع بعد.';

  @override
  String get errAccountOtherMethod =>
      'هذا البريد مسجّل بكلمة مرور. سجّل الدخول بالبريد وكلمة المرور.';

  @override
  String get registerNow => 'سجّل الآن';

  @override
  String get free => 'مجانية';

  @override
  String priceLyd(int price) {
    return '$price د.ل';
  }

  @override
  String get videoLessons => 'دروس تعليمية';

  @override
  String get paidCourseTitle => 'دورة مدفوعة';

  @override
  String paidCourseBody(int price) {
    return 'سعر هذه الدورة $price د.ل. ادفع ثم أرسل طلب التفعيل، ونفتحها لك بعد التأكد.';
  }

  @override
  String get freePreview => 'معاينة مجانية';

  @override
  String get coursePrice => 'سعر الدورة (د.ل)';

  @override
  String get coursePriceHint => '0 يعني أن الدورة مجانية';

  @override
  String get lessonFreePreview => 'درس مجاني للمعاينة';

  @override
  String get lessonFreePreviewHint =>
      'يظهر في صفحة الدروس المجانية ويقدر أي زائر يتفرج عليه بدون حساب';

  @override
  String get paidLocked => 'ضمن دورة مدفوعة';

  @override
  String get starterCoursesTitle => 'الدورات الأساسية';

  @override
  String get starterCoursesBody =>
      'أضف دورات GeniusWay الأساسية (AutoCAD و Civil 3D و SketchUp و Revit و ArchiCAD و 3ds Max و Lumion و V-Ray و Corona و Enscape وغيرها) بأسماء مدربيها. الدورات المضافة سابقًا لا تتكرر.';

  @override
  String get addStarterCourses => 'إضافة الدورات الأساسية';

  @override
  String starterCoursesAdded(int count) {
    return 'تمت إضافة $count دورة.';
  }

  @override
  String get certificate => 'الشهادة';

  @override
  String get certificateTitle => 'شهادة إتمام';

  @override
  String get certifyThat => 'تشهد منصة GeniusWay للتدريب والتطوير بأن';

  @override
  String get completedCourse => 'قد أتمّ بنجاح الدورة التدريبية';

  @override
  String get trainerLabel => 'المدرب';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get certificateNo => 'رقم الشهادة';

  @override
  String get downloadCertificate => 'تحميل الشهادة (PDF)';

  @override
  String get viewCertificate => 'عرض شهادتك';

  @override
  String get certificateReady => 'مبروك! شهادتك جاهزة.';

  @override
  String get certificateHint =>
      'أكمل كل الدروس واجتز اختبارات الدورة لتحصل على شهادة الإتمام.';

  @override
  String get payToOpen => 'ادفع لفتح الدورة';

  @override
  String get paymentMethods => 'طريقة الدفع';

  @override
  String get payByTransfer => 'تحويل مصرفي';

  @override
  String get payBySadad => 'سداد';

  @override
  String get payByMobicash => 'موبي كاش';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get transferNotSet =>
      'فريق GeniusWay سيضيف بيانات التحويل قريبًا. تقدر ترسل طلبك الآن ونتواصل معك.';

  @override
  String payGatewayOpen(String name) {
    return 'افتح صفحة الدفع عبر $name، ادفع، ثم أرسل طلبك بالأسفل.';
  }

  @override
  String get openPaymentPage => 'افتح صفحة الدفع';

  @override
  String get paymentReference => 'رقم الحوالة أو ملاحظة';

  @override
  String get paymentReferenceHint => 'يساعدنا نطابق دفعتك';

  @override
  String get sendActivationRequest => 'أرسل طلب التفعيل';

  @override
  String get paymentRequestSent => 'وصل طلبك. تُفتح الدورة بعد تأكيد الدفع.';

  @override
  String get paymentPending => 'طلب التفعيل قيد المراجعة';

  @override
  String get paymentRejected =>
      'طلب التفعيل لم يُقبل. تواصل مع الفريق أو أعد الإرسال.';

  @override
  String get paymentRequestsTitle => 'طلبات التفعيل';

  @override
  String get noPaymentRequests => 'لا توجد طلبات بانتظار التفعيل.';

  @override
  String get activate => 'تفعيل';

  @override
  String get paymentActivated => 'تم التفعيل. المتدرب يقدر يفتح الدورة الآن.';

  @override
  String get paymentSettingsTitle => 'إعدادات الدفع';

  @override
  String get transferInstructionsLabel =>
      'بيانات التحويل المصرفي التي تظهر للمتدربين';

  @override
  String get transferInstructionsHint => 'المصرف، اسم الحساب، رقم الحساب…';

  @override
  String gatewayLinkLabel(String name) {
    return 'رابط صفحة الدفع عبر $name (من المصرف)';
  }

  @override
  String get gatewayHint =>
      'اتركه فارغًا ليظهر للمتدربين \"قريبًا\". بمجرد لصق رابط صفحة الدفع (https) من المصرف والحفظ، يصير متاحًا لهم.';

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done من $total درس';
  }

  @override
  String nextLesson(String title) {
    return 'الدرس التالي: $title';
  }

  @override
  String get allLessonsDone => 'أكملت كل الدروس';

  @override
  String get passQuizForCertificate => 'اجتز اختبار الدورة لتحصل على شهادتك.';

  @override
  String get courseRequirements => 'شروط الشهادة';

  @override
  String get filterByTrainer => 'المدربون';

  @override
  String get noRatingsYet => 'جديدة';

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String reviewsCount(int count) {
    return '$count تقييم';
  }

  @override
  String get noReviews => 'لا توجد تقييمات بعد.';

  @override
  String get rateCourse => 'قيّم الدورة';

  @override
  String get editYourReview => 'عدّل تقييمك';

  @override
  String get yourComment => 'تعليقك (اختياري)';

  @override
  String get reviewSaved => 'شكرًا، حُفظ تقييمك.';

  @override
  String get pickStars => 'اختر من 1 إلى 5 نجوم';

  @override
  String starsOf5(int stars) {
    return '$stars من 5 نجوم';
  }

  @override
  String get trainerProfileTitle => 'المدرب';

  @override
  String get trainerCourses => 'الدورات';

  @override
  String get trainerProfilesTitle => 'ملفات المدربين';

  @override
  String get trainerProfilesHint => 'اختر مدربًا لتعديل صورته ونبذته.';

  @override
  String get photoUrl => 'رابط الصورة';

  @override
  String get photoUrlHint => 'رابط مباشر لصورة (https://…)';

  @override
  String get scanToVerify => 'امسح للتحقق';

  @override
  String get verifyTitle => 'التحقق من الشهادة';

  @override
  String get verifyValid => 'هذه الشهادة صحيحة';

  @override
  String get verifyNotFound => 'لا توجد شهادة بهذا الرقم';

  @override
  String get verifyNotFoundHint =>
      'تأكد من الرقم المطبوع تحت رمز QR، أو اطلب من المتدرب نسخة جديدة.';

  @override
  String get traineeLabel => 'المتدرب';

  @override
  String get courseLabel => 'الدورة';

  @override
  String get openGeniusWay => 'افتح GeniusWay';

  @override
  String get certificateNotRecorded =>
      'لم يُسجَّل التحقق بعد. سيعمل رمز QR لما تفتح الشهادة مرة ثانية.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get noNotifications => 'لا جديد حاليًا';

  @override
  String get courseActivatedTitle => 'تفعّلت دورتك';

  @override
  String courseActivatedBody(String course) {
    return 'دورة $course مفتوحة الآن، تقدر تبدأ الدروس.';
  }

  @override
  String get liveReminderTitle => 'درس مباشر قريبًا';

  @override
  String get liveNowTitle => 'درس مباشر الآن';

  @override
  String liveReminderBody(String lesson, String time) {
    return '$lesson · $time';
  }

  @override
  String get upcomingLiveSection => 'قريبًا';

  @override
  String get earlierSection => 'سابقًا';

  @override
  String get browseFreeLessons => 'تصفّح الدروس المجانية';

  @override
  String get noFreeLessons => 'لا توجد دروس مجانية بعد';

  @override
  String get freeLessonsHint => 'شاهد دروسًا نموذجية من دوراتنا بدون ما تسجّل.';

  @override
  String get signUpToContinue => 'سجّل لتكمل التعلم';

  @override
  String get subscribeAll => 'اشتراك شامل';

  @override
  String get subscribeAllHint => 'يفتح كل الدورات المدفوعة طول مدة خطتك.';

  @override
  String get noPlansYet => 'خطط الاشتراك غير متاحة بعد.';

  @override
  String planMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      few: '$count أشهر',
      two: 'شهرين',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String get orSubscribeAll => 'أو اشترك في كل الدورات';

  @override
  String get startWithSubscription => 'ابدأ الدورة ضمن اشتراكك';

  @override
  String subscriptionEnded(String date) {
    return 'انتهى اشتراكك في $date';
  }

  @override
  String subscriptionUntil(String date) {
    return 'ساري حتى $date';
  }

  @override
  String subscriptionActive(String plan) {
    return 'اشتراكك: $plan';
  }

  @override
  String get allAccessTitle => 'الاشتراك الشامل';

  @override
  String get noSubscription => 'لا يوجد اشتراك';

  @override
  String get subscribe => 'اشترك';

  @override
  String get renewSubscription => 'جدّد';

  @override
  String get subscriptionActivatedTitle => 'تفعّل اشتراكك';

  @override
  String subscriptionActivatedBody(String plan) {
    return 'خطة $plan شغالة، وكل الدورات المدفوعة مفتوحة لك الآن.';
  }

  @override
  String get plansTitle => 'خطط الاشتراك';

  @override
  String get plansHint =>
      'كل خطة تفتح كل الدورات المدفوعة لعدد أشهرها. المتدرب يدفع بنفس طريقة الدورة، وأنت تفعّل الطلب.';

  @override
  String get addPlan => 'أضف خطة';

  @override
  String get planName => 'اسم الخطة';

  @override
  String get planDurationMonths => 'المدة (بالأشهر)';

  @override
  String get planPrice => 'السعر (د.ل)';

  @override
  String get planInvalid => 'اكتب الاسم والمدة والسعر بأرقام أكبر من 0.';

  @override
  String get siteContentTitle => 'صفحات الموقع وروابطه';

  @override
  String get siteContentHint =>
      'الصفحات اللي فيها نص تظهر روابطها أسفل الموقع، والفارغة تبقى مخفية.';

  @override
  String get pageAbout => 'من نحن';

  @override
  String get pageHelp => 'المساعدة والأسئلة الشائعة';

  @override
  String get pageContact => 'تواصل معنا';

  @override
  String get pagePrivacy => 'سياسة الخصوصية';

  @override
  String get pageTerms => 'شروط الاستخدام';

  @override
  String get pageTextHint => 'نص عادي، واترك سطرًا فارغًا بين الفقرات.';

  @override
  String get notWrittenYet => 'لم يُكتب بعد';

  @override
  String get socialLinksTitle => 'روابط التواصل';

  @override
  String socialLinksCount(int count) {
    return '$count مُعبّأ';
  }

  @override
  String get whatsappHint => 'رقم مع مفتاح الدولة، مثل 2189…';

  @override
  String get achievementsTitle => 'الإنجازات والتكريمات';

  @override
  String get addAchievement => 'أضف إنجازًا';

  @override
  String get achievementTitle => 'العنوان';

  @override
  String get achievementYear => 'السنة';

  @override
  String get downloadForOffline => 'احفظ للمشاهدة بدون نت';

  @override
  String get removeDownload => 'احذف النسخة المحفوظة';

  @override
  String get savedForOffline => 'تم الحفظ، تقدر تشوفه بدون نت.';

  @override
  String downloading(int percent) {
    return 'جاري الحفظ… $percent%';
  }

  @override
  String get downloadsTitle => 'الدروس المحفوظة';

  @override
  String get noDownloads =>
      'لا توجد دروس محفوظة. افتح درسًا واضغط \"احفظ للمشاهدة بدون نت\".';

  @override
  String get getTheApp => 'حمّل تطبيق GeniusWay';

  @override
  String get appAndroid => 'Android';

  @override
  String get appIos => 'iPhone (iOS)';

  @override
  String get appLinksTitle => 'روابط تحميل التطبيق';

  @override
  String get appLinkHint => 'اتركه فارغًا ليظهر الزر \"قريبًا\".';

  @override
  String get downloadApp => 'حمّل التطبيق';

  @override
  String get coursesAndLessons => 'الدورات والدروس';

  @override
  String get coursesAndLessonsHint =>
      '«إضافة درس» يضيف درسًا للدورة. «الدروس والاختبارات» لتعديل الدروس أو حذفها وتعديل الدورة. «إخفاء» يشيل الدورة من الموقع بدون ما تنحذف.';

  @override
  String get allCoursesTitle => 'كل الدورات';

  @override
  String get siteVideosTitle => 'فيديوهات المنصة';

  @override
  String get introVideoLabel => 'فيديو الترحيب (الصفحة الرئيسية)';

  @override
  String get freeVideoLabel => 'فيديو الدروس المجانية';

  @override
  String get videoLinkHint =>
      'رابط YouTube أو رابط ملف ‎.mp4، أو اتركه فارغًا للإخفاء';

  @override
  String get welcomeVideo => 'تعرّف على GeniusWay';

  @override
  String get playVideo => 'تشغيل';

  @override
  String get pauseVideo => 'إيقاف مؤقت';

  @override
  String get adminTabOverview => 'نظرة عامة';

  @override
  String get adminTabCourses => 'الدورات والدروس';

  @override
  String get adminTabUsers => 'المستخدمون';

  @override
  String get adminTabCertificates => 'الشهادات';

  @override
  String get adminTabSettings => 'الإعدادات';

  @override
  String get statCourses => 'الدورات';

  @override
  String get statPublished => 'المنشورة';

  @override
  String get statTrainees => 'المتدربون';

  @override
  String get statTrainers => 'المدربون';

  @override
  String get statAdmins => 'المدراء';

  @override
  String get statCertificates => 'الشهادات';

  @override
  String get statPendingPayments => 'طلبات التفعيل';

  @override
  String get adminsTitle => 'مدراء المنصة';

  @override
  String get adminsHint =>
      'أضف مديرًا ببريد Google اللي يستخدمه. لازم يكون دخل لمنصة GeniusWay مرة قبل.';

  @override
  String get addAdmin => 'إضافة مدير';

  @override
  String get adminEmailLabel => 'بريد Google';

  @override
  String get adminNotFound =>
      'ما فيش حساب بهذا البريد بعد. خليه يدخل للمنصة مرة، وبعدين أضفه.';

  @override
  String adminAdded(String name) {
    return '$name صار مديرًا';
  }

  @override
  String get removeAdmin => 'إزالة من المدراء';

  @override
  String confirmRemoveAdmin(String name) {
    return 'إزالة $name من المدراء؟ يرجع متدربًا.';
  }

  @override
  String get ownerBadge => 'صاحب المنصة';

  @override
  String get youBadge => 'أنت';

  @override
  String get usersTitle => 'كل المستخدمين';

  @override
  String get searchUsers => 'ابحث بالاسم أو البريد';

  @override
  String get changeRole => 'تغيير الدور';

  @override
  String get roleChanged => 'تم تحديث الدور';

  @override
  String get noUsersFound => 'لا يوجد مستخدمون مطابقون.';

  @override
  String get certificatesAdminTitle => 'الشهادات الصادرة';

  @override
  String get certificatesAdminEmpty =>
      'ما فيش شهادات بعد. المتدرب ياخذ شهادة لما يكمل دورة.';

  @override
  String get verifyCertificate => 'تحقق';

  @override
  String get manageLessons => 'الدروس والاختبارات';

  @override
  String get unpublishCourse => 'إخفاء';

  @override
  String get courseHidden => 'تم إخفاء الدورة عن الزوار';

  @override
  String get coursePublished => 'تم نشر الدورة';

  @override
  String get demoTraineeTitle => 'متدرب تجريبي';

  @override
  String get demoTraineeHint =>
      'يضيف متدربًا وهميًا عليه علامة «تجريبي»، ماشي في نص دورة Civil 3D وعنده شهادة تجريبية، باش تشوف كيف يظهر التقدّم والشهادات. تقدر تحذفه في أي وقت.';

  @override
  String get addDemoTrainee => 'إضافة متدرب تجريبي';

  @override
  String get removeDemoTrainee => 'حذف المتدرب التجريبي';

  @override
  String get demoBadge => 'تجريبي';

  @override
  String get demoAdded => 'تمت إضافة المتدرب التجريبي';

  @override
  String get demoRemoved => 'تم حذف المتدرب التجريبي';

  @override
  String get traineeCourses => 'الدورات والتقدّم';

  @override
  String get traineeCertificates => 'الشهادات';

  @override
  String lessonsProgress(int done, int total) {
    return '$done من $total دروس';
  }

  @override
  String get refresh => 'تحديث';

  @override
  String get refreshed => 'تم تحديث كل البيانات';

  @override
  String get regFormTitle => 'التسجيل';

  @override
  String get regOpenForm => 'سجّل في دورة أو محاضرة';

  @override
  String get regChoose => 'في ماذا تريد التسجيل؟';

  @override
  String get regOtherCourse => 'دورة أخرى / لم أحدد بعد';

  @override
  String get regTrainer => 'المدرب';

  @override
  String get regWhen => 'الموعد';

  @override
  String get regPlace => 'المكان';

  @override
  String get regFullName => 'الاسم الكامل';

  @override
  String get regPhone => 'رقم الواتساب / الهاتف';

  @override
  String get regPhoneHint => 'مثل 0912345678 أو ‎+218 91…';

  @override
  String get regEmail => 'البريد الإلكتروني (اختياري)';

  @override
  String get regCity => 'المدينة';

  @override
  String get regSpecialty => 'التخصص / جهة العمل (اختياري)';

  @override
  String get regSpecialtyHint => 'مثل: مهندس معماري، طالب هندسة مدنية';

  @override
  String get regNotes => 'ملاحظات (اختياري)';

  @override
  String get regSubmit => 'تسجيل';

  @override
  String get regRequired => 'مطلوب';

  @override
  String get regInvalidPhone => 'أدخل رقم هاتف صحيحًا';

  @override
  String get regInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get regClosed => 'التسجيل في هذا النموذج مغلق.';

  @override
  String get regNotFound => 'لم يُعثر على نموذج التسجيل هذا.';

  @override
  String get regDoneTitle => 'تم استلام تسجيلك';

  @override
  String regDoneBody(String name) {
    return 'شكرًا $name. حُفظ تسجيلك؛ أكّده من فضلك على واتساب لنتواصل معك.';
  }

  @override
  String get regConfirmWhatsapp => 'تأكيد التسجيل على واتساب';

  @override
  String get regAnother => 'تسجيل شخص آخر';

  @override
  String get regMessageHeader => 'تسجيل جديد — GeniusWay';

  @override
  String get regLabelForm => 'التسجيل في';

  @override
  String get adminTabRegistrations => 'التسجيلات';

  @override
  String get regFormsTitle => 'نماذج التسجيل';

  @override
  String get regFormsHint =>
      'شارك رابط النموذج في المنشورات والمجموعات بدل نماذج Google. يسجّل الناس بدون حساب.';

  @override
  String get regGeneralForm => 'نموذج عام (كل الدورات)';

  @override
  String get regAddForm => 'إضافة نموذج';

  @override
  String get regEditForm => 'تعديل النموذج';

  @override
  String get regFieldTitle => 'العنوان';

  @override
  String get regFieldDescription => 'الوصف';

  @override
  String get regFieldWhen => 'الموعد (كما يُكتب)';

  @override
  String get regFieldPlace => 'المكان';

  @override
  String get regFieldPrice => 'السعر (مثل: مجانية، 150 د.ل)';

  @override
  String get regFieldImage => 'رابط صورة الإعلان (اختياري)';

  @override
  String get regFormOpen => 'مفتوح للتسجيل';

  @override
  String get regNotifyTitle => 'وجهة التسجيلات';

  @override
  String get regNotifyWhatsapp => 'رقم الواتساب';

  @override
  String get regNotifyEmail => 'البريد الإلكتروني (يصل تلقائيًا)';

  @override
  String get regNotifyEmailHint =>
      'أول تسجيل يصلك برسالة تطلب تأكيد البريد مرة واحدة.';

  @override
  String get regListTitle => 'التسجيلات الواصلة';

  @override
  String get regNone => 'لا توجد تسجيلات بعد.';

  @override
  String regCount(int count) {
    return '$count تسجيل';
  }

  @override
  String get regCopyAll => 'نسخ كجدول';

  @override
  String get regTableCopied => 'نُسخت. الصقها في Excel أو Google Sheets.';

  @override
  String get regChat => 'مراسلة على واتساب';

  @override
  String get regShareLink => 'مشاركة رابط التسجيل';

  @override
  String get regAllForms => 'كل النماذج';

  @override
  String get regDemoNote =>
      'وضع التجربة: التسجيلات هنا تضيع عند تحديث الصفحة، لكنها تصلك على واتساب (والبريد إن ضبطته).';

  @override
  String get regSentAt => 'تاريخ التسجيل';

  @override
  String get updateAvailableTitle => 'في نسخة جديدة';

  @override
  String get updateAvailableBody =>
      'نسخة أحدث من تطبيق GeniusWay جاهزة. حمّلها وركّبها باش توصلك آخر التعديلات.';

  @override
  String get later => 'لاحقًا';

  @override
  String get downloadUpdate => 'تحميل التحديث';

  @override
  String get upToDate => 'عندك آخر نسخة';
}
