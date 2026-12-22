import 'dart:async';

import '../models/models.dart';
import 'backend.dart';
import 'starter_catalog.dart';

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
  final _payments = <String, PaymentRequest>{};
  final _reviews = <String, Review>{};
  final _trainerProfiles = <String, TrainerProfile>{};
  final _certificates = <String, CertificateRecord>{};
  final _plans = <String, SubscriptionPlan>{};
  final _subscriptions = <String, Subscription>{};
  var _site = const SiteContent();
  final _registrations = <CourseRegistration>[];
  final _notifications = <String, AppNotification>{};
  var _paymentSettings = const PaymentSettings();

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

  @override
  Future<List<AppUser>> allUsers() => _delay(
    () => _users.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
  );

  @override
  Future<void> setUserRole(String userId, UserRole role) => _delay(() {
    final u = _users[userId];
    if (u == null) return;
    _users[userId] = u.copyWith(
      role: role,
      trainerStatus: role == UserRole.trainer
          ? TrainerStatus.approved
          : u.trainerStatus,
    );
    if (_current?.id == userId) _emit(_users[userId]);
  });

  @override
  Future<void> createDemoTrainee() => _delay(() {
    final (inProgress, finished) = demoCourses(_courses.values.toList());
    final now = DateTime.now();
    _users[demoTraineeId] = const AppUser(
      id: demoTraineeId,
      name: demoTraineeName,
      email: 'demo@geniusway.example',
    );
    List<String> ids(Course c) => [
      for (final x in _lessons.values.where((x) => x.courseId == c.id)) x.id,
    ];
    if (inProgress != null) {
      final all = ids(inProgress);
      _enrollments[Enrollment.docId(demoTraineeId, inProgress.id)] = Enrollment(
        userId: demoTraineeId,
        courseId: inProgress.id,
        completedLessons: all.take((all.length + 1) ~/ 2).toList(),
        enrolledAt: now,
      );
    }
    if (finished != null) {
      _enrollments[Enrollment.docId(demoTraineeId, finished.id)] = Enrollment(
        userId: demoTraineeId,
        courseId: finished.id,
        completedLessons: ids(finished),
        enrolledAt: now,
      );
      final n = demoCertificateNumber(finished.id);
      _certificates[n] = CertificateRecord(
        number: n,
        userId: demoTraineeId,
        traineeName: demoTraineeName,
        courseId: finished.id,
        courseTitle: finished.title,
        trainerName: finished.trainerName,
        completedAt: now,
      );
    }
  });

  @override
  Future<void> deleteDemoTrainee() => _delay(() {
    _enrollments.removeWhere((_, e) => e.userId == demoTraineeId);
    _certificates.removeWhere((_, c) => c.userId == demoTraineeId);
    _users.remove(demoTraineeId);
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
  Future<List<Course>> allCourses() => _delay(() => _sorted(_courses.values));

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
  Future<List<Lesson>> freeLessons() =>
      _delay(() => _lessons.values.where((l) => l.freePreview).toList());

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
  Future<void> enroll(
    String userId,
    String courseId, {
    bool viaSubscription = false,
  }) => _delay(() {
    final course = _courses[courseId];
    if (course != null && course.isPaid) {
      final sub = _subscriptions[userId];
      if (!viaSubscription || sub == null || !sub.isActive()) {
        throw const BackendException('permission-denied');
      }
    }
    _enrollments.putIfAbsent(
      Enrollment.docId(userId, courseId),
      () => Enrollment(
        userId: userId,
        courseId: courseId,
        enrolledAt: DateTime.now(),
        viaSubscription: viaSubscription,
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

  // ---------------- Payments ----------------

  @override
  Future<PaymentSettings> paymentSettings() => _delay(() => _paymentSettings);

  @override
  Future<void> savePaymentSettings(PaymentSettings settings) =>
      _delay(() => _paymentSettings = settings);

  @override
  Future<void> requestPayment(PaymentRequest request) => _delay(() {
    final id = PaymentRequest.docId(request.userId, request.courseId);
    _payments[id] = PaymentRequest.fromMap(id, request.toMap());
  });

  List<PaymentRequest> _paymentsWhere(bool Function(PaymentRequest) test) =>
      _payments.values.where(test).toList()..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );

  @override
  Future<List<PaymentRequest>> myPaymentRequests(String userId) =>
      _delay(() => _paymentsWhere((p) => p.userId == userId));

  @override
  Future<List<PaymentRequest>> pendingPaymentRequests() =>
      _delay(() => _paymentsWhere((p) => p.status == PaymentStatus.pending));

  @override
  Future<void> decidePayment(PaymentRequest request, {required bool approve}) =>
      _delay(() {
        _payments[request.id] = PaymentRequest.fromMap(request.id, {
          ...request.toMap(),
          'status': approve ? 'approved' : 'rejected',
        });
        if (approve && request.isSubscription) {
          _subscriptions[request.userId] = Subscription.extend(
            _subscriptions[request.userId],
            request,
          );
        } else if (approve) {
          final key = Enrollment.docId(request.userId, request.courseId);
          final had = _enrollments[key];
          _enrollments[key] = Enrollment(
            userId: request.userId,
            courseId: request.courseId,
            completedLessons: had?.completedLessons ?? const [],
            enrolledAt: had?.enrolledAt ?? DateTime.now(),
          );
        }
        if (approve) {
          final note = AppNotification.activated(request);
          _notifications[note.id] = note;
        }
      });

  // ---------------- Site content ----------------

  @override
  Future<SiteContent> siteContent() => _delay(() => _site);

  @override
  Future<void> saveSiteContent(SiteContent content) =>
      _delay(() => _site = content);

  // ---------------- Registration forms ----------------

  @override
  Future<void> submitRegistration(CourseRegistration registration) =>
      _delay(() {
        _registrations.add(
          CourseRegistration.fromMap('reg-${_seq++}', registration.toMap()),
        );
      });

  @override
  Future<List<CourseRegistration>> registrations() => _delay(
    () =>
        [..._registrations]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<void> deleteRegistration(String id) =>
      _delay(() => _registrations.removeWhere((r) => r.id == id));

  // ---------------- Subscriptions ----------------

  @override
  Future<List<SubscriptionPlan>> plans() => _delay(
    () => _plans.values.toList()..sort((a, b) => a.months.compareTo(b.months)),
  );

  @override
  Future<void> savePlan(SubscriptionPlan plan) => _delay(() {
    final id = plan.id.isEmpty ? _id('plan') : plan.id;
    _plans[id] = SubscriptionPlan.fromMap(id, plan.toMap());
  });

  @override
  Future<void> deletePlan(String id) => _delay(() => _plans.remove(id));

  @override
  Future<Subscription?> mySubscription(String userId) =>
      _delay(() => _subscriptions[userId]);

  // ---------------- Certificates ----------------

  @override
  Future<void> issueCertificate(CertificateRecord record) => _delay(() {
    final user = _current;
    if (user == null ||
        user.id != record.userId ||
        !_enrollments.containsKey(
          Enrollment.docId(record.userId, record.courseId),
        )) {
      throw const BackendException('permission-denied');
    }
    _certificates[record.number] = record;
  });

  @override
  Future<CertificateRecord?> certificate(String number) =>
      _delay(() => _certificates[number]);

  @override
  Future<List<CertificateRecord>> allCertificates() => _delay(
    () =>
        _certificates.values.toList()
          ..sort((a, b) => b.completedAt.compareTo(a.completedAt)),
  );

  @override
  Future<void> deleteCertificate(String number) =>
      _delay(() => _certificates.remove(number));

  // ---------------- Notifications ----------------

  @override
  Future<List<AppNotification>> myNotifications(String userId) => _delay(
    () => _notifications.values.where((n) => n.userId == userId).toList()
      ..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      ),
  );

  @override
  Future<void> markNotificationsRead(List<AppNotification> items) => _delay(() {
    for (final n in items) {
      final cur = _notifications[n.id];
      if (cur != null) {
        _notifications[n.id] = AppNotification.fromMap(n.id, {
          ...cur.toMap(),
          'read': true,
        });
      }
    }
  });

  // ---------------- Reviews ----------------

  @override
  Future<List<Review>> reviews(String courseId) => _delay(
    () => _reviews.values.where((r) => r.courseId == courseId).toList()
      ..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      ),
  );

  @override
  Future<void> saveReview(Review review) => _delay(() {
    if (!_enrollments.containsKey(
      Enrollment.docId(review.userId, review.courseId),
    )) {
      throw const BackendException('permission-denied');
    }
    _reviews[review.id] = review;
  });

  @override
  Future<void> deleteReview(Review review) =>
      _delay(() => _reviews.remove(review.id));

  // ---------------- Trainer profiles ----------------

  @override
  Future<List<TrainerProfile>> trainerProfiles() =>
      _delay(() => _trainerProfiles.values.toList());

  @override
  Future<void> saveTrainerProfile(TrainerProfile profile) => _delay(
    () => _trainerProfiles[TrainerProfile.docId(profile.name)] = profile,
  );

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

    const trainerIds = {
      ibrahimName: _ibrahim,
      usamaName: _usama,
      academyName: _academy,
    };

    final now = DateTime.now();
    var age = 0;
    final courses = [
      for (final c in starterCourses(trainerIdFor: (n) => trainerIds[n]!))
        c.copyWith(
          // Sample prices so paid courses can be tried in the demo.
          price: switch (c.id) {
            'c9' => 150,
            'c10' => 200,
            _ => null,
          },
        ),
    ];
    for (final c in courses) {
      _courses[c.id] = Course.fromMap(c.id, {
        ...c.toMap(),
        'createdAt': now.subtract(Duration(hours: age++)),
      });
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
        freePreview: true,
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

    for (final p in const [
      TrainerProfile(
        name: ibrahimName,
        specialty: 'AutoCAD · Civil 3D · SketchUp',
      ),
      TrainerProfile(
        name: usamaName,
        specialty: 'Revit · ArchiCAD · 3ds Max · Lumion · V-Ray · Corona',
        bio: 'مهندس معماري ومدرب في النمذجة والإظهار المعماري.',
      ),
    ]) {
      _trainerProfiles[TrainerProfile.docId(p.name)] = p;
    }
  }
}
