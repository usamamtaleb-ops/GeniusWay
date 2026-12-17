<div align="center">
  <img src="assets/images/logo.png" width="260" alt="GeniusWay"/>

  # GeniusWay — منصة التدريب والتطوير

  تطبيق Flutter واحد يعمل على **Android** و **iOS** و **الويب**، بالعربية والإنجليزية.

  **الموقع:** <https://usamamtaleb-ops.github.io/GeniusWay/> (الرابط يفرّق بين الحروف الكبيرة والصغيرة)
</div>

## المزايا

| | |
|---|---|
| **مجالات التدريب** | البرامج الهندسية أولًا: AutoCAD، Civil 3D، SketchUp، Revit، 3ds Max، ArchiCAD، برامج الإظهار (Lumion، Enscape، Corona، V-Ray)، الذكاء الاصطناعي المعماري والإظهار بالذكاء الاصطناعي، والبرامج الإنشائية (Robot، ETABS، SAP2000، SAFE)، و ReCap، ثم الإدارة والتنمية البشرية واللغات والطبيات والمنهجيات |
| **الدروس المسجّلة** | روابط YouTube تُعرض داخل التطبيق، وروابط Vimeo و Google Drive تُفتح خارجه |
| **الجلسات المباشرة** | غرفة Jitsi Meet مجانية تُنشأ تلقائيًا لكل جلسة، أو رابط Zoom / Google Meet، مع زر "أضف إلى تقويم Google" |
| **الاختبارات** | اختبارات اختيار من متعدد داخل المنصة مع تصحيح تلقائي وحفظ النتائج، أو روابط خارجية (Google Forms، Microsoft Forms، Kahoot) |
| **حساب لكل مدرب** | تسجيل كمدرب، ثم موافقة الإدارة، ثم إنشاء الدورات والدروس والاختبارات ومتابعة المتدربين ونتائجهم |
| **المتدرب** | التحاق بالدورات، متابعة نسبة الإنجاز، الجلسات المباشرة القادمة، ونتائج الاختبارات |
| **الإدارة** | مراجعة طلبات المدربين وقبولها أو رفضها |
| **عالمية** | عربي وإنجليزي مع دعم كامل للاتجاه من اليمين لليسار (RTL)، وتصميم يتكيّف مع الجوال والتابلت والكمبيوتر |

## وضع التجربة (Demo)

ما دام ملف `lib/firebase_options.dart` يحتوي على `REPLACE_ME`، يعمل التطبيق ببيانات تجريبية في الذاكرة، ولا يُحفظ شيء.
كلمة المرور لجميع الحسابات التجريبية هي `123456`:

- `student@geniusway.app`: متدرب
- `ibrahim@geniusway.app`: م. إبراهيم بن خليل (Civil 3D، AutoCAD، SketchUp)
- `usama@geniusway.app`: م. أسامة بن طالب (Revit، ArchiCAD، الذكاء الاصطناعي المعماري، Enscape، Lumion، V-Ray)
- `admin@geniusway.app`: مدير المنصة

## التشغيل محليًا

```bash
flutter pub get
flutter run -d chrome        # الويب
flutter run                  # جهاز Android أو iOS متصل
flutter test
```

## ربط Firebase (مجاني: خطة Spark)

1. أنشئ مشروعًا من <https://console.firebase.google.com>.
2. فعّل **Authentication**، ومن Sign-in method فعّل **Email/Password** و **Google**.
3. أنشئ قاعدة **Firestore Database** (اختر Production mode وأقرب منطقة).
4. اربط التطبيق من داخل مجلد المشروع:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<project-id> --platforms=android,ios,web
   ```
   يستبدل هذا الأمر ملف `lib/firebase_options.dart` بمفاتيح مشروعك.
5. انشر قواعد الحماية: الصق محتوى `firestore.rules` في Firestore ثم Rules، أو نفّذ `firebase deploy --only firestore:rules`.
6. **أول مدير للمنصة:** سجّل حسابًا من التطبيق، ثم افتح في Firestore المستند `users/<uid>` وغيّر الحقل `role` إلى `admin`.
7. للنشر على الويب: من Authentication ثم Settings ثم Authorized domains، أضف `<username>.github.io`.

### اللغة

يفتح التطبيق بالعربية أول مرة، ويمكن التبديل إلى الإنجليزية من زر اللغة في أعلى شاشة الدخول أو من الملف الشخصي، ويحفظ الجهاز الاختيار.

### الدخول بحساب Google

زر "الدخول بحساب Google" في شاشة الدخول ينشئ حساب متدرب تلقائيًا من اسم وبريد حساب Google، بدون تعبئة بيانات أخرى.
يعمل على الويب بعد ربط Firebase وتفعيل مزوّد Google وإضافة نطاق الموقع في Authorized domains. في وضع التجربة يظهر تنبيه بأنه يحتاج ربط Firebase.

> **تخزين الفيديو:** خطة Firebase المجانية لا تناسب رفع الفيديوهات. ارفع الفيديو على YouTube (يمكن جعله "غير مدرج" Unlisted)
> أو على Vimeo أو Google Drive، ثم الصق الرابط في الدرس.

## الاستضافة المجانية على GitHub

ملف `.github/workflows/build-deploy.yml` يعمل تلقائيًا عند كل `push` إلى الفرع `main`، فيقوم بما يلي:

1. يفحص الكود ويشغّل الاختبارات.
2. يبني نسخة الويب وينشرها على **GitHub Pages** على الرابط `https://<username>.github.io/<repo>/`.
3. يبني ملف **APK** لأندرويد، ويمكن تحميله من صفحة الـ Action تحت Artifacts.
4. يبني نسخة iOS للفحص (عند التشغيل اليدوي فقط عبر Run workflow).

**مرة واحدة فقط:** من إعدادات المستودع افتح Settings ثم Pages، واختر **GitHub Actions** في خانة Source.

## النشر على المتاجر

- **Google Play:** حساب مطوّر برسوم 25$ لمرة واحدة. أنشئ مفتاح توقيع (keystore) ثم نفّذ `flutter build appbundle`.
- **App Store:** حساب Apple Developer برسوم 99$ سنويًا، والبناء يتم على جهاز Mac أو خدمة مثل Codemagic.

## هيكل المشروع

```
lib/
  main.dart                 اختيار Firebase أو وضع التجربة
  app.dart                  الثيم واللغات وبوابة تسجيل الدخول
  core/                     الألوان، مجالات التدريب والبرامج، أدوات مساعدة
  models/                   نماذج البيانات (مستخدم، دورة، درس، اختبار…)
  data/                     Backend: Firebase + Demo، و Riverpod providers
  features/
    auth/                   الدخول والتسجيل
    courses/                الاستكشاف، تفاصيل الدورة، الدرس، تعلّمي
    live/                   الجلسات المباشرة
    quiz/                   حل الاختبار
    trainer/                لوحة المدرب ومحررات الدورة والدرس والاختبار
    admin/                  اعتماد المدربين
    profile/                الملف الشخصي واللغة
  l10n/                     app_ar.arb و app_en.arb
firestore.rules             صلاحيات قاعدة البيانات
```

### إضافة لغة جديدة

انسخ `lib/l10n/app_en.arb` باسم جديد (مثل `app_fr.arb`) وترجم القيم، ثم نفّذ `flutter gen-l10n`.

### ملاحظات أمان

- مفاتيح Firebase في `firebase_options.dart` ليست سرية بطبيعتها؛ الحماية الفعلية تأتي من `firestore.rules`.
- إجابات الاختبارات الداخلية محفوظة داخل مستند الاختبار، لذلك يستطيع متدرب ماهر تقنيًا قراءتها. هذا مناسب للتقييم الذاتي، أما الاختبارات الرسمية فيُفضّل لها رابط خارجي (Google Forms أو Microsoft Forms) أو نقل التصحيح إلى Cloud Functions (يتطلب خطة Blaze).
