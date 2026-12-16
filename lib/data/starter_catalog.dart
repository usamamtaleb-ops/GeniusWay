import '../models/models.dart';

/// The trainers who teach GeniusWay's starter courses.
const ibrahimName = 'م. إبراهيم بن خليل';
const usamaName = 'م. أسامة بن طالب';
const academyName = 'GeniusWay';

/// GeniusWay's starter courses. The demo uses them as sample data, and an
/// admin can add them to the live platform in one step from the admin tab.
///
/// `id` is only used by the demo; the live platform gets Firestore ids.
List<Course> starterCourses({
  required String Function(String trainerName) trainerIdFor,
}) {
  Course c(
    String id,
    String trainerName,
    String title,
    String desc,
    String category, {
    String software = '',
    String level = 'beginner',
    String language = 'ar',
  }) => Course(
    id: id,
    title: title,
    description: desc,
    trainerId: trainerIdFor(trainerName),
    trainerName: trainerName,
    category: category,
    software: software,
    level: level,
    language: language,
    published: true,
  );

  return [
    // ---- م. إبراهيم بن خليل: AutoCAD, Civil 3D, SketchUp ----
    c(
      'c1',
      ibrahimName,
      'أوتوكاد من الصفر للاحتراف 2D و 3D',
      'إتقان الرسم الهندسي ثنائي وثلاثي الأبعاد، الطبقات، البلوكات، الإخراج والطباعة بمقاييس الرسم.',
      'eng_cad',
      software: 'AutoCAD',
    ),
    c(
      'c2',
      ibrahimName,
      'تصميم الطرق والبنية التحتية بـ Civil 3D',
      'المساحة والأسطح، المسارات الأفقية والرأسية، القطاعات العرضية وحساب الكميات.',
      'eng_civil',
      software: 'Civil 3D',
      level: 'intermediate',
    ),
    c(
      'c3',
      ibrahimName,
      'النمذجة المعمارية بـ SketchUp',
      'نمذجة المباني والتصميم الداخلي، المكونات، المواد، وتجهيز النموذج للإظهار.',
      'eng_cad',
      software: 'SketchUp',
    ),
    // ---- م. أسامة بن طالب: Revit, ArchiCAD, 3ds Max, visualization, AI ----
    c(
      'c4',
      usamaName,
      'ريفيت المعماري: نمذجة معلومات البناء BIM',
      'نمذجة مبنى كامل: الجدران والأرضيات والعائلات (Families) والجداول ولوحات التنفيذ.',
      'eng_bim',
      software: 'Revit',
      level: 'intermediate',
    ),
    c(
      'c7',
      usamaName,
      'ArchiCAD للمعماريين',
      'التصميم المعماري وتوثيق المشاريع بأسلوب BIM باستخدام ArchiCAD.',
      'eng_bim',
      software: 'ArchiCAD',
    ),
    c(
      'c13',
      usamaName,
      'النمذجة والإظهار بـ 3ds Max',
      'النمذجة ثلاثية الأبعاد للمشاريع المعمارية والداخلية، المواد والإضاءة وتجهيز المشاهد للرندر.',
      'eng_cad',
      software: '3ds Max',
      level: 'intermediate',
    ),
    c(
      'c9',
      usamaName,
      'الإظهار المعماري الواقعي باستخدام Lumion',
      'المواد، الإضاءة، المشاهد الخارجية والداخلية، وإخراج صور وفيديو احترافية للمشاريع.',
      'eng_render',
      software: 'Lumion',
    ),
    c(
      'c10',
      usamaName,
      'الإظهار الاحترافي بمحرك V-Ray',
      'إعدادات الرندر، الإضاءة الطبيعية والصناعية، المواد الواقعية والمعالجة النهائية.',
      'eng_render',
      software: 'V-Ray',
      level: 'advanced',
    ),
    c(
      'c14',
      usamaName,
      'الإظهار الواقعي بمحرك Corona',
      'إعداد المشهد والكاميرا، الإضاءة والمواد الواقعية، وإخراج صور داخلية وخارجية عالية الجودة.',
      'eng_render',
      software: 'Corona',
      level: 'intermediate',
    ),
    c(
      'c8',
      usamaName,
      'الإظهار الفوري باستخدام Enscape',
      'الإظهار اللحظي من Revit و SketchUp: المواد، الإضاءة، الجولات الافتراضية والواقع الافتراضي.',
      'eng_render',
      software: 'Enscape',
    ),
    c(
      'c5',
      usamaName,
      'الذكاء الاصطناعي في العمارة',
      'توظيف أدوات الذكاء الاصطناعي في توليد الأفكار التصميمية، وأتمتة المهام، وكتابة التقارير المعمارية.',
      'eng_ai',
      software: 'ChatGPT',
    ),
    c(
      'c6',
      usamaName,
      'الإظهار المعماري بالذكاء الاصطناعي',
      'تحويل الاسكتشات والنماذج إلى صور واقعية باستخدام Midjourney و Stable Diffusion و Veras.',
      'eng_ai',
      software: 'AI Rendering',
    ),
    // ---- GeniusWay academy: other fields ----
    c(
      'c11',
      academyName,
      'أساسيات القيادة الفعّالة',
      'التحفيز، التفويض، إدارة الفرق، واتخاذ القرار.',
      'management',
    ),
    c(
      'c12',
      academyName,
      'English for Engineers',
      'Technical vocabulary, site communication and writing professional reports and emails.',
      'languages',
      language: 'en',
    ),
  ];
}
