import 'dart:async';

import '../models/models.dart';
import 'backend.dart';

/// In-memory backend with sample data. Used automatically while Firebase is
/// not configured, so the platform can be explored (and deployed as a demo
/// to GitHub Pages) before any server exists. Data resets on reload.
///
/// Demo accounts (password `123456`):
///   admin@geniusway.app · ibrahim@geniusway.app · usama@geniusway.app ·
///   student@geniusway.app
class DemoBackend implements Backend {
  DemoBackend() {
    _seed();
  }

  static const demoPassword = '123456';

  final _users = <String, AppUser>{};
  final _passwords = <String, String>{};
  final _courses = <String, Course>{};
  final _lessons = <String, Lesson>{};
  final _quizzes = <String, Quiz>{};
  final _enrollments = <String, Enrollment>{};
  final _attempts = <String, QuizAttempt>{};

  final _auth = StreamController<AppUser?>.broadcast();
  AppUser? _current;
  int _seq = 100;

  String _id(String prefix) => '$prefix${_seq++}';

  Future<T> _delay<T>(T Function() body) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return body();
  }

  @override
  bool get isDemo => true;

  // ---------------- Auth ----------------

  @override
  Stream<AppUser?> authChanges() async* {
    yield _current;
    yield* _auth.stream;
  }

  void _emit(AppUser? u) {
    _current = u;
    _auth.add(u);
  }

  @override
  Future<void> signIn(String email, String password) => _delay(() {
    final user = _users.values
        .where((u) => u.email.toLowerCase() == email.trim().toLowerCase())
        .firstOrNull;
    if (user == null || _passwords[user.id] != password) {
      throw const BackendException('invalid-credential');
    }
    _emit(user);
  });

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required bool asTrainer,
    String specialty = '',
  }) => _delay(() {
    final mail = email.trim().toLowerCase();
    if (_users.values.any((u) => u.email == mail)) {
      throw const BackendException('email-already-in-use');
    }
    if (password.length < 6) throw const BackendException('weak-password');
    final user = AppUser(
      id: _id('u'),
      name: name,
      email: mail,
      role: asTrainer ? UserRole.trainer : UserRole.student,
      trainerStatus: asTrainer ? TrainerStatus.pending : TrainerStatus.none,
      specialty: specialty,
    );
    _users[user.id] = user;
    _passwords[user.id] = password;
    _emit(user);
  });

  @override
  Future<void> signInWithGoogle() =>
      Future.error(const BackendException('google-needs-firebase'));

  @override
  Future<void> resetPassword(String email) => _delay(() {});

  @override
  Future<void> signOut() => _delay(() => _emit(null));

  @override
  Future<void> updateProfile(AppUser user) => _delay(() {
    _users[user.id] = user;
    if (_current?.id == user.id) _emit(user);
  });

  // ---------------- Admin ----------------

  @override
  Future<List<AppUser>> pendingTrainers() => _delay(
    () => _users.values
        .where(
          (u) =>
              u.role == UserRole.trainer &&
              u.trainerStatus == TrainerStatus.pending,
        )
        .toList(),
  );

  @override
  Future<List<AppUser>> allTrainers() => _delay(
    () => _users.values.where((u) => u.role == UserRole.trainer).toList(),
  );

  @override
  Future<void> setTrainerStatus(String userId, TrainerStatus status) =>
      _delay(() {
        final u = _users[userId];
        if (u == null) return;
        _users[userId] = u.copyWith(trainerStatus: status);
        if (_current?.id == userId) _emit(_users[userId]);
      });

  // ---------------- Courses ----------------

  List<Course> _sorted(Iterable<Course> c) => c.toList()
    ..sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );

  @override
  Future<List<Course>> publishedCourses() =>
      _delay(() => _sorted(_courses.values.where((c) => c.published)));

  @override
  Future<List<Course>> coursesByTrainer(String trainerId) => _delay(
    () => _sorted(_courses.values.where((c) => c.trainerId == trainerId)),
  );

  @override
  Future<Course?> course(String id) => _delay(() => _courses[id]);

  @override
  Future<String> saveCourse(Course course) => _delay(() {
    final c = course.id.isEmpty ? course.copyWith(id: _id('c')) : course;
    _courses[c.id] = Course.fromMap(c.id, c.toMap());
    return c.id;
  });

  @override
  Future<void> deleteCourse(String id) => _delay(() {
    _courses.remove(id);
    _lessons.removeWhere((_, l) => l.courseId == id);
    _quizzes.removeWhere((_, q) => q.courseId == id);
  });

  // ---------------- Lessons ----------------

  @override
  Future<List<Lesson>> lessons(String courseId) => _delay(
    () =>
        _lessons.values.where((l) => l.courseId == courseId).toList()
          ..sort((a, b) => a.order.compareTo(b.order)),
  );

  @override
  Future<List<Lesson>> liveLessons() => _delay(
    () => _lessons.values.where((l) => l.isLive).toList()
      ..sort(
        (a, b) => (a.liveAt ?? DateTime(0)).compareTo(b.liveAt ?? DateTime(0)),
      ),
  );

  @override
  Future<void> saveLesson(Lesson lesson) => _delay(() {
    final id = lesson.id.isEmpty ? _id('l') : lesson.id;
    _lessons[id] = Lesson.fromMap(id, lesson.toMap());
  });

  @override
  Future<void> deleteLesson(String id) => _delay(() => _lessons.remove(id));

  // ---------------- Quizzes ----------------

  @override
  Future<List<Quiz>> quizzes(String courseId) => _delay(
    () => _quizzes.values.where((q) => q.courseId == courseId).toList(),
  );

  @override
  Future<void> saveQuiz(Quiz quiz) => _delay(() {
    final id = quiz.id.isEmpty ? _id('q') : quiz.id;
    _quizzes[id] = Quiz.fromMap(id, quiz.toMap());
  });

  @override
  Future<void> deleteQuiz(String id) => _delay(() => _quizzes.remove(id));

  // ---------------- Enrollment ----------------

  @override
  Future<List<Enrollment>> myEnrollments(String userId) => _delay(
    () => _enrollments.values.where((e) => e.userId == userId).toList(),
  );

  @override
  Future<int> enrollmentCount(String courseId) => _delay(
    () => _enrollments.values.where((e) => e.courseId == courseId).length,
  );

  @override
  Future<void> enroll(String userId, String courseId) => _delay(() {
    _enrollments.putIfAbsent(
      Enrollment.docId(userId, courseId),
      () => Enrollment(
        userId: userId,
        courseId: courseId,
        enrolledAt: DateTime.now(),
      ),
    );
  });

  @override
  Future<void> setLessonDone(
    String userId,
    String courseId,
    String lessonId, {
    required bool done,
  }) => _delay(() {
    final key = Enrollment.docId(userId, courseId);
    final e = _enrollments[key];
    if (e == null) return;
    final set = {...e.completedLessons};
    done ? set.add(lessonId) : set.remove(lessonId);
    _enrollments[key] = Enrollment(
      userId: userId,
      courseId: courseId,
      completedLessons: set.toList(),
      enrolledAt: e.enrolledAt,
    );
  });

  // ---------------- Attempts ----------------

  @override
  Future<void> saveAttempt(QuizAttempt attempt) => _delay(() {
    final id = _id('a');
    _attempts[id] = QuizAttempt.fromMap(id, attempt.toMap());
  });

  List<QuizAttempt> _attemptsWhere(bool Function(QuizAttempt) test) =>
      _attempts.values.where(test).toList()
        ..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));

  @override
  Future<List<QuizAttempt>> myAttempts(String userId) =>
      _delay(() => _attemptsWhere((a) => a.userId == userId));

  @override
  Future<List<QuizAttempt>> attemptsForCourse(String courseId) =>
      _delay(() => _attemptsWhere((a) => a.courseId == courseId));

  // ---------------- Seed data ----------------

  static const _ibrahim = 'ibrahim';
  static const _usama = 'usama';
  static const _academy = 'admin';

  void _seed() {
    void addUser(AppUser u) {
      _users[u.id] = u;
      _passwords[u.id] = demoPassword;
    }

    addUser(
      const AppUser(
        id: _academy,
        name: 'GeniusWay',
        email: 'admin@geniusway.app',
        role: UserRole.admin,
      ),
    );
    addUser(
      const AppUser(
        id: _ibrahim,
        name: 'م. إبراهيم بن خليل',
        email: 'ibrahim@geniusway.app',
        role: UserRole.trainer,
        trainerStatus: TrainerStatus.approved,
        specialty: 'Civil 3D · AutoCAD · SketchUp',
      ),
    );
    addUser(
      const AppUser(
        id: _usama,
        name: 'م. أسامة بن طالب',
        email: 'usama@geniusway.app',
        role: UserRole.trainer,
        trainerStatus: TrainerStatus.approved,
        specialty: 'Revit · ArchiCAD · Lumion · Enscape · V-Ray · الذكاء الاصطناعي المعماري',
      ),
    );
    addUser(
      const AppUser(
        id: 'applicant',
        name: 'Trainer Applicant',
        email: 'applicant@geniusway.app',
        role: UserRole.trainer,
        trainerStatus: TrainerStatus.pending,
        specialty: 'ETABS · SAFE',
      ),
    );
    addUser(
      const AppUser(
        id: 'student1',
        name: 'محمد علي',
        email: 'student@geniusway.app',
      ),
    );

    const trainerNames = {
      _ibrahim: 'م. إبراهيم بن خليل',
      _usama: 'م. أسامة بن طالب',
      _academy: 'GeniusWay',
    };

    final now = DateTime.now();
    var age = 0;
    Course c(
      String id,
      String trainerId,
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
      trainerId: trainerId,
      trainerName: trainerNames[trainerId]!,
      category: category,
      software: software,
      level: level,
      language: language,
      published: true,
      createdAt: now.subtract(Duration(hours: age++)),
    );

    final courses = [
      // ---- م. إبراهيم بن خليل: Civil 3D, AutoCAD, SketchUp ----
      c(
        'c1',
        _ibrahim,
        'أوتوكاد من الصفر للاحتراف 2D و 3D',
        'إتقان الرسم الهندسي ثنائي وثلاثي الأبعاد، الطبقات، البلوكات، الإخراج والطباعة بمقاييس الرسم.',
        'eng_cad',
        software: 'AutoCAD',
      ),
      c(
        'c2',
        _ibrahim,
        'تصميم الطرق والبنية التحتية بـ Civil 3D',
        'المساحة والأسطح، المسارات الأفقية والرأسية، القطاعات العرضية وحساب الكميات.',
        'eng_civil',
        software: 'Civil 3D',
        level: 'intermediate',
      ),
      c(
        'c3',
        _ibrahim,
        'النمذجة المعمارية بـ SketchUp',
        'نمذجة المباني والتصميم الداخلي، المكونات، المواد، وتجهيز النموذج للإظهار.',
        'eng_cad',
        software: 'SketchUp',
      ),
      // ---- م. أسامة بن طالب: Revit, ArchiCAD, AI, Enscape, Lumion, V-Ray ----
      c(
        'c4',
        _usama,
        'ريفيت المعماري — نمذجة معلومات البناء BIM',
        'نمذجة مبنى كامل: الجدران والأرضيات والعائلات (Families) والجداول ولوحات التنفيذ.',
        'eng_bim',
        software: 'Revit',
        level: 'intermediate',
      ),
      c(
        'c5',
        _usama,
        'الذكاء الاصطناعي في العمارة',
        'توظيف أدوات الذكاء الاصطناعي في توليد الأفكار التصميمية، وأتمتة المهام، وكتابة التقارير المعمارية.',
        'eng_ai',
        software: 'ChatGPT',
      ),
      c(
        'c6',
        _usama,
        'الإظهار المعماري بالذكاء الاصطناعي',
        'تحويل الاسكتشات والنماذج إلى صور واقعية باستخدام Midjourney و Stable Diffusion و Veras.',
        'eng_ai',
        software: 'AI Rendering',
      ),
      c(
        'c7',
        _usama,
        'ArchiCAD للمعماريين',
        'التصميم المعماري وتوثيق المشاريع بأسلوب BIM باستخدام ArchiCAD.',
        'eng_bim',
        software: 'ArchiCAD',
      ),
      c(
        'c8',
        _usama,
        'الإظهار الفوري باستخدام Enscape',
        'الإظهار اللحظي من Revit و SketchUp: المواد، الإضاءة، الجولات الافتراضية والواقع الافتراضي.',
        'eng_render',
        software: 'Enscape',
      ),
      c(
        'c9',
        _usama,
        'الإظهار المعماري الواقعي باستخدام Lumion',
        'المواد، الإضاءة، المشاهد الخارجية والداخلية، وإخراج صور وفيديو احترافية للمشاريع.',
        'eng_render',
        software: 'Lumion',
      ),
      c(
        'c10',
        _usama,
        'الإظهار الاحترافي بمحرك V-Ray',
        'إعدادات الرندر، الإضاءة الطبيعية والصناعية، المواد الواقعية والمعالجة النهائية.',
        'eng_render',
        software: 'V-Ray',
        level: 'advanced',
      ),
      // ---- GeniusWay academy: other fields ----
      c(
        'c11',
        _academy,
        'أساسيات القيادة الفعّالة',
        'التحفيز، التفويض، إدارة الفرق، واتخاذ القرار.',
        'management',
      ),
      c(
        'c12',
        _academy,
        'English for Engineers',
        'Technical vocabulary, site communication and writing professional reports and emails.',
        'languages',
        language: 'en',
      ),
    ];
    for (final c in courses) {
      _courses[c.id] = c;
    }

    final lessons = [
      const Lesson(
        id: 'l1',
        courseId: 'c1',
        trainerId: _ibrahim,
        title: 'واجهة البرنامج وأوامر الرسم الأساسية',
        description: 'Line, Circle, Polyline وأدوات التعديل.',
        videoUrl: 'https://www.youtube.com/watch?v=fq4N0hgOWzU',
        durationMin: 25,
        order: 1,
      ),
      const Lesson(
        id: 'l2',
        courseId: 'c1',
        trainerId: _ibrahim,
        title: 'الطبقات والبلوكات والأبعاد',
        videoUrl: 'https://www.youtube.com/watch?v=W1pNjxmNHNQ',
        durationMin: 32,
        order: 2,
      ),
      Lesson(
        id: 'l3',
        courseId: 'c1',
        trainerId: _ibrahim,
        title: 'جلسة مباشرة: تطبيق على مسقط أفقي',
        type: LessonType.live,
        liveAt: now.add(const Duration(days: 2, hours: 3)),
        durationMin: 90,
        order: 3,
      ),
      const Lesson(
        id: 'l4',
        courseId: 'c4',
        trainerId: _usama,
        title: 'المستويات والمحاور والجدران',
        videoUrl: 'https://www.youtube.com/watch?v=fq4N0hgOWzU',
        durationMin: 28,
        order: 1,
      ),
      Lesson(
        id: 'l5',
        courseId: 'c4',
        trainerId: _usama,
        title: 'ورشة مباشرة: العائلات والجداول',
        type: LessonType.live,
        liveAt: now.add(const Duration(hours: 5)),
        durationMin: 90,
        order: 2,
      ),
      const Lesson(
        id: 'l6',
        courseId: 'c9',
        trainerId: _usama,
        title: 'استيراد النموذج من Revit و SketchUp',
        videoUrl: 'https://www.youtube.com/watch?v=fq4N0hgOWzU',
        durationMin: 20,
        order: 1,
      ),
      const Lesson(
        id: 'l7',
        courseId: 'c6',
        trainerId: _usama,
        title: 'من الاسكتش إلى صورة واقعية',
        videoUrl: 'https://www.youtube.com/watch?v=fq4N0hgOWzU',
        durationMin: 22,
        order: 1,
      ),
    ];
    for (final l in lessons) {
      _lessons[l.id] = l;
    }

    _quizzes['q1'] = const Quiz(
      id: 'q1',
      courseId: 'c1',
      trainerId: _ibrahim,
      title: 'اختبار الوحدة الأولى — أوتوكاد',
      questions: [
        QuizQuestion(
          text: 'أي أمر يُستخدم لرسم خط متصل قابل للتحرير ككائن واحد؟',
          options: ['LINE', 'PLINE', 'CIRCLE'],
          answer: 1,
        ),
        QuizQuestion(
          text: 'الهدف الأساسي من استخدام الطبقات (Layers) هو:',
          options: [
            'تنظيم العناصر والتحكم في ظهورها وخصائصها',
            'تسريع البرنامج فقط',
            'حفظ الملف بصيغة PDF',
          ],
          answer: 0,
        ),
        QuizQuestion(
          text: 'لتحويل مجموعة عناصر إلى وحدة واحدة قابلة لإعادة الاستخدام نستخدم:',
          options: ['EXPLODE', 'BLOCK', 'TRIM'],
          answer: 1,
        ),
      ],
    );
    _quizzes['q2'] = const Quiz(
      id: 'q2',
      courseId: 'c4',
      trainerId: _usama,
      title: 'تقييم ذاتي — ريفيت (Google Forms)',
      type: QuizType.external,
      externalUrl: 'https://forms.google.com',
    );

    _enrollments[Enrollment.docId('student1', 'c1')] = Enrollment(
      userId: 'student1',
      courseId: 'c1',
      completedLessons: const ['l1'],
      enrolledAt: now.subtract(const Duration(days: 2)),
    );
  }
}
