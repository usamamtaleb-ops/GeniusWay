import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;

import '../core/owner.dart';
import '../models/models.dart';
import 'backend.dart';

/// Production backend on Firebase Auth + Cloud Firestore (free Spark plan).
///
/// Queries use single-field filters only and sort on the client, so no
/// composite indexes have to be created in the Firebase console.
class FirebaseBackend implements Backend {
  FirebaseBackend({FirebaseAuth? auth, FirebaseFirestore? db})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _courses =>
      _db.collection('courses');
  CollectionReference<Map<String, dynamic>> get _lessons =>
      _db.collection('lessons');
  CollectionReference<Map<String, dynamic>> get _quizzes =>
      _db.collection('quizzes');
  CollectionReference<Map<String, dynamic>> get _enrollments =>
      _db.collection('enrollments');
  CollectionReference<Map<String, dynamic>> get _attempts =>
      _db.collection('attempts');
  CollectionReference<Map<String, dynamic>> get _reviews =>
      _db.collection('reviews');
  CollectionReference<Map<String, dynamic>> get _trainerProfiles =>
      _db.collection('trainerProfiles');
  CollectionReference<Map<String, dynamic>> get _plans =>
      _db.collection('plans');
  CollectionReference<Map<String, dynamic>> get _subscriptions =>
      _db.collection('subscriptions');
  DocumentReference<Map<String, dynamic>> get _site =>
      _db.collection('settings').doc('site');
  CollectionReference<Map<String, dynamic>> get _certificates =>
      _db.collection('certificates');
  CollectionReference<Map<String, dynamic>> get _registrations =>
      _db.collection('registrations');
  CollectionReference<Map<String, dynamic>> get _notifications =>
      _db.collection('notifications');
  CollectionReference<Map<String, dynamic>> get _payments =>
      _db.collection('paymentRequests');
  DocumentReference<Map<String, dynamic>> get _paymentSettings =>
      _db.collection('settings').doc('payments');

  @override
  bool get isDemo => false;

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on FirebaseAuthException catch (e) {
      throw BackendException(e.code, e.message);
    } on FirebaseException catch (e) {
      throw BackendException(e.code, e.message);
    }
  }

  // ---------------- Auth ----------------

  @override
  Stream<AppUser?> authChanges() {
    return _auth.authStateChanges().asyncExpand((user) async* {
      if (user == null) {
        yield null;
        return;
      }
      if (isOwnerAccount(user.email, verified: user.emailVerified)) {
        await _ensureOwnerIsAdmin(user);
      }
      yield* _users.doc(user.uid).snapshots().map((snap) {
        final data = snap.data();
        if (data == null) {
          return AppUser(
            id: user.uid,
            name: user.displayName ?? '',
            email: user.email ?? '',
          );
        }
        return AppUser.fromMap(user.uid, data);
      });
    });
  }

  /// Makes the owner's account an admin, creating its profile if needed.
  /// Fails quietly (for example before the new rules are published), and
  /// the account then stays as it was.
  Future<void> _ensureOwnerIsAdmin(User user) async {
    try {
      final doc = _users.doc(user.uid);
      final snap = await doc.get();
      if (!snap.exists) {
        final admin = AppUser(
          id: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? '',
          role: UserRole.admin,
        );
        await doc.set({
          ...admin.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else if (snap.data()?['role'] != UserRole.admin.name) {
        await doc.update({'role': UserRole.admin.name});
      }
    } on Object catch (e) {
      debugPrint('Owner admin setup skipped: $e');
    }
  }

  @override
  Future<void> signIn(String email, String password) => _guard(() async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  });

  /// Error codes that only mean the person closed the Google window.
  static const _cancelCodes = {
    'popup-closed-by-user',
    'cancelled-popup-request',
    'web-context-canceled',
    'web-context-cancelled',
    'canceled',
  };

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    final provider = GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});
    final UserCredential cred;
    try {
      cred = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
    } on FirebaseAuthException catch (e) {
      if (_cancelCodes.contains(e.code)) return;
      rethrow;
    }
    final fbUser = cred.user;
    if (fbUser == null) return;
    final doc = _users.doc(fbUser.uid);
    if ((await doc.get()).exists) return;
    // First Google sign-in: create a learner profile from the Google account.
    final owner = isOwnerAccount(fbUser.email, verified: fbUser.emailVerified);
    final user = AppUser(
      id: fbUser.uid,
      name: fbUser.displayName ?? '',
      email: fbUser.email ?? '',
      role: owner ? UserRole.admin : UserRole.student,
    );
    await doc.set({...user.toMap(), 'createdAt': FieldValue.serverTimestamp()});
  });

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required bool asTrainer,
    String specialty = '',
  }) => _guard(() async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    final user = AppUser(
      id: cred.user!.uid,
      name: name,
      email: email.trim(),
      role: asTrainer ? UserRole.trainer : UserRole.student,
      trainerStatus: asTrainer ? TrainerStatus.pending : TrainerStatus.none,
      specialty: specialty,
    );
    await _users.doc(user.id).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> resetPassword(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> updateProfile(AppUser user) => _guard(
    () => _users.doc(user.id).update({
      'name': user.name,
      'bio': user.bio,
      'specialty': user.specialty,
    }),
  );

  // ---------------- Admin ----------------

  Future<List<AppUser>> _trainers() => _guard(() async {
    final q = await _users.where('role', isEqualTo: 'trainer').get();
    return q.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList();
  });

  @override
  Future<List<AppUser>> pendingTrainers() async => (await _trainers())
      .where((u) => u.trainerStatus == TrainerStatus.pending)
      .toList();

  @override
  Future<List<AppUser>> allTrainers() => _trainers();

  @override
  Future<void> setTrainerStatus(String userId, TrainerStatus status) =>
      _guard(() => _users.doc(userId).update({'trainerStatus': status.name}));

  @override
  Future<List<AppUser>> allUsers() => _guard(() async {
    final q = await _users.get();
    return q.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  });

  @override
  Future<void> setUserRole(String userId, UserRole role) => _guard(
    () => _users.doc(userId).update({
      'role': role.name,
      if (role == UserRole.trainer)
        'trainerStatus': TrainerStatus.approved.name,
    }),
  );

  @override
  Future<void> createDemoTrainee() => _guard(() async {
    final (inProgress, finished) = demoCourses(await allCourses());
    final now = DateTime.now();
    await _users.doc(demoTraineeId).set({
      ...const AppUser(
        id: demoTraineeId,
        name: demoTraineeName,
        email: 'demo@geniusway.example',
      ).toMap(),
      'demo': true,
      'createdAt': now,
    });
    if (inProgress != null) {
      final lessons = await this.lessons(inProgress.id);
      await _enrollments
          .doc(Enrollment.docId(demoTraineeId, inProgress.id))
          .set(
            Enrollment(
              userId: demoTraineeId,
              courseId: inProgress.id,
              completedLessons: [
                for (final x in lessons.take((lessons.length + 1) ~/ 2)) x.id,
              ],
              enrolledAt: now,
            ).toMap(),
          );
    }
    if (finished != null) {
      final lessons = await this.lessons(finished.id);
      await _enrollments
          .doc(Enrollment.docId(demoTraineeId, finished.id))
          .set(
            Enrollment(
              userId: demoTraineeId,
              courseId: finished.id,
              completedLessons: [for (final x in lessons) x.id],
              enrolledAt: now,
            ).toMap(),
          );
      await _certificates.doc(demoCertificateNumber(finished.id)).set({
        ...CertificateRecord(
          number: demoCertificateNumber(finished.id),
          userId: demoTraineeId,
          traineeName: demoTraineeName,
          courseId: finished.id,
          courseTitle: finished.title,
          trainerName: finished.trainerName,
          completedAt: now,
        ).toMap(),
        'demo': true,
      });
    }
  });

  @override
  Future<void> deleteDemoTrainee() => _guard(() async {
    final batch = _db.batch();
    for (final d
        in (await _enrollments.where('userId', isEqualTo: demoTraineeId).get())
            .docs) {
      batch.delete(d.reference);
    }
    for (final d
        in (await _certificates.where('userId', isEqualTo: demoTraineeId).get())
            .docs) {
      batch.delete(d.reference);
    }
    batch.delete(_users.doc(demoTraineeId));
    await batch.commit();
  });

  // ---------------- Courses ----------------

  List<Course> _sortedCourses(QuerySnapshot<Map<String, dynamic>> q) {
    final list = q.docs.map((d) => Course.fromMap(d.id, d.data())).toList()
      ..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );
    return list;
  }

  @override
  Future<List<Course>> publishedCourses() => _guard(
    () async => _sortedCourses(
      await _courses.where('published', isEqualTo: true).get(),
    ),
  );

  @override
  Future<List<Course>> coursesByTrainer(String trainerId) => _guard(
    () async => _sortedCourses(
      await _courses.where('trainerId', isEqualTo: trainerId).get(),
    ),
  );

  @override
  Future<List<Course>> allCourses() =>
      _guard(() async => _sortedCourses(await _courses.get()));

  @override
  Future<Course?> course(String id) => _guard(() async {
    final d = await _courses.doc(id).get();
    final data = d.data();
    return data == null ? null : Course.fromMap(d.id, data);
  });

  @override
  Future<String> saveCourse(Course course) => _guard(() async {
    if (course.id.isEmpty) {
      final ref = await _courses.add(course.toMap());
      return ref.id;
    }
    await _courses.doc(course.id).set(course.toMap());
    return course.id;
  });

  @override
  Future<void> deleteCourse(String id) => _guard(() async {
    final batch = _db.batch();
    for (final d
        in (await _lessons.where('courseId', isEqualTo: id).get()).docs) {
      batch.delete(d.reference);
    }
    for (final d
        in (await _quizzes.where('courseId', isEqualTo: id).get()).docs) {
      batch.delete(d.reference);
    }
    batch.delete(_courses.doc(id));
    await batch.commit();
  });

  // ---------------- Lessons ----------------

  @override
  Future<List<Lesson>> lessons(String courseId) => _guard(() async {
    final q = await _lessons.where('courseId', isEqualTo: courseId).get();
    return q.docs.map((d) => Lesson.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  });

  @override
  Future<List<Lesson>> liveLessons() => _guard(() async {
    final q = await _lessons.where('type', isEqualTo: 'live').get();
    return q.docs.map((d) => Lesson.fromMap(d.id, d.data())).toList()..sort(
      (a, b) => (a.liveAt ?? DateTime(0)).compareTo(b.liveAt ?? DateTime(0)),
    );
  });

  @override
  Future<List<Lesson>> freeLessons() => _guard(() async {
    final q = await _lessons.where('freePreview', isEqualTo: true).get();
    return q.docs.map((d) => Lesson.fromMap(d.id, d.data())).toList();
  });

  @override
  Future<void> saveLesson(Lesson lesson) => _guard(() async {
    if (lesson.id.isEmpty) {
      await _lessons.add(lesson.toMap());
    } else {
      await _lessons.doc(lesson.id).set(lesson.toMap());
    }
  });

  @override
  Future<void> deleteLesson(String id) =>
      _guard(() => _lessons.doc(id).delete());

  // ---------------- Quizzes ----------------

  @override
  Future<List<Quiz>> quizzes(String courseId) => _guard(() async {
    final q = await _quizzes.where('courseId', isEqualTo: courseId).get();
    return q.docs.map((d) => Quiz.fromMap(d.id, d.data())).toList();
  });

  @override
  Future<void> saveQuiz(Quiz quiz) => _guard(() async {
    if (quiz.id.isEmpty) {
      await _quizzes.add(quiz.toMap());
    } else {
      await _quizzes.doc(quiz.id).set(quiz.toMap());
    }
  });

  @override
  Future<void> deleteQuiz(String id) => _guard(() => _quizzes.doc(id).delete());

  // ---------------- Enrollment ----------------

  @override
  Future<List<Enrollment>> myEnrollments(String userId) => _guard(() async {
    final q = await _enrollments.where('userId', isEqualTo: userId).get();
    return q.docs.map((d) => Enrollment.fromMap(d.data())).toList();
  });

  @override
  Future<int> enrollmentCount(String courseId) => _guard(() async {
    final q = await _enrollments
        .where('courseId', isEqualTo: courseId)
        .count()
        .get();
    return q.count ?? 0;
  });

  @override
  Future<void> enroll(
    String userId,
    String courseId, {
    bool viaSubscription = false,
  }) => _guard(
    () => _enrollments
        .doc(Enrollment.docId(userId, courseId))
        .set(
          Enrollment(
            userId: userId,
            courseId: courseId,
            viaSubscription: viaSubscription,
          ).toMap(),
        ),
  );

  @override
  Future<void> setLessonDone(
    String userId,
    String courseId,
    String lessonId, {
    required bool done,
  }) => _guard(
    () => _enrollments.doc(Enrollment.docId(userId, courseId)).update({
      'completedLessons': done
          ? FieldValue.arrayUnion([lessonId])
          : FieldValue.arrayRemove([lessonId]),
    }),
  );

  // ---------------- Attempts ----------------

  @override
  Future<void> saveAttempt(QuizAttempt attempt) =>
      _guard(() => _attempts.add(attempt.toMap()));

  List<QuizAttempt> _attemptsOf(QuerySnapshot<Map<String, dynamic>> q) =>
      q.docs.map((d) => QuizAttempt.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));

  @override
  Future<List<QuizAttempt>> myAttempts(String userId) => _guard(
    () async =>
        _attemptsOf(await _attempts.where('userId', isEqualTo: userId).get()),
  );

  @override
  Future<List<QuizAttempt>> attemptsForCourse(String courseId) => _guard(
    () async => _attemptsOf(
      await _attempts.where('courseId', isEqualTo: courseId).get(),
    ),
  );

  // ---------------- Payments ----------------

  @override
  Future<PaymentSettings> paymentSettings() => _guard(() async {
    final snap = await _paymentSettings.get();
    return PaymentSettings.fromMap(snap.data() ?? const {});
  });

  @override
  Future<void> savePaymentSettings(PaymentSettings settings) =>
      _guard(() => _paymentSettings.set(settings.toMap()));

  @override
  Future<void> requestPayment(PaymentRequest request) => _guard(
    () => _payments
        .doc(PaymentRequest.docId(request.userId, request.courseId))
        .set(request.toMap()),
  );

  List<PaymentRequest> _paymentsOf(QuerySnapshot<Map<String, dynamic>> q) =>
      q.docs.map((d) => PaymentRequest.fromMap(d.id, d.data())).toList()..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );

  @override
  Future<List<PaymentRequest>> myPaymentRequests(String userId) => _guard(
    () async =>
        _paymentsOf(await _payments.where('userId', isEqualTo: userId).get()),
  );

  @override
  Future<List<PaymentRequest>> pendingPaymentRequests() => _guard(
    () async => _paymentsOf(
      await _payments.where('status', isEqualTo: 'pending').get(),
    ),
  );

  @override
  Future<void> decidePayment(
    PaymentRequest request, {
    required bool approve,
  }) => _guard(() async {
    final current = approve && request.isSubscription
        ? await mySubscription(request.userId)
        : null;
    final batch = _db.batch()
      ..update(_payments.doc(request.id), {
        'status': approve ? 'approved' : 'rejected',
        'decidedAt': DateTime.now(),
      });
    if (approve && request.isSubscription) {
      batch.set(
        _subscriptions.doc(request.userId),
        Subscription.extend(current, request).toMap(),
      );
    } else if (approve) {
      batch.set(
        _enrollments.doc(Enrollment.docId(request.userId, request.courseId)),
        Enrollment(userId: request.userId, courseId: request.courseId).toMap(),
        SetOptions(merge: true),
      );
    }
    if (approve) {
      final note = AppNotification.activated(request);
      batch.set(_notifications.doc(note.id), note.toMap());
    }
    await batch.commit();
  });

  // ---------------- Reviews ----------------

  @override
  Future<List<Review>> reviews(String courseId) => _guard(() async {
    final q = await _reviews.where('courseId', isEqualTo: courseId).get();
    return q.docs.map((d) => Review.fromMap(d.data())).toList()..sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
  });

  @override
  Future<void> saveReview(Review review) =>
      _guard(() => _reviews.doc(review.id).set(review.toMap()));

  @override
  Future<void> deleteReview(Review review) =>
      _guard(() => _reviews.doc(review.id).delete());

  // ---------------- Trainer profiles ----------------

  @override
  Future<List<TrainerProfile>> trainerProfiles() => _guard(() async {
    final q = await _trainerProfiles.get();
    return q.docs.map((d) => TrainerProfile.fromMap(d.data())).toList();
  });

  @override
  Future<void> saveTrainerProfile(TrainerProfile profile) => _guard(
    () => _trainerProfiles
        .doc(TrainerProfile.docId(profile.name))
        .set(profile.toMap()),
  );

  // ---------------- Certificates ----------------

  @override
  Future<void> issueCertificate(CertificateRecord record) =>
      _guard(() => _certificates.doc(record.number).set(record.toMap()));

  @override
  Future<List<CertificateRecord>> allCertificates() => _guard(() async {
    final q = await _certificates.get();
    return q.docs.map((d) => CertificateRecord.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  });

  @override
  Future<void> deleteCertificate(String number) =>
      _guard(() => _certificates.doc(number).delete());

  @override
  Future<CertificateRecord?> certificate(String number) => _guard(() async {
    if (!CertificateRecord.pattern.hasMatch(number)) return null;
    final d = await _certificates.doc(number).get();
    final data = d.data();
    return data == null ? null : CertificateRecord.fromMap(d.id, data);
  });

  // ---------------- Notifications ----------------

  @override
  Future<List<AppNotification>> myNotifications(
    String userId,
  ) => _guard(() async {
    final q = await _notifications.where('userId', isEqualTo: userId).get();
    return q.docs.map((d) => AppNotification.fromMap(d.id, d.data())).toList()
      ..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );
  });

  @override
  Future<void> markNotificationsRead(List<AppNotification> items) =>
      _guard(() async {
        final unread = items.where((n) => !n.read).toList();
        if (unread.isEmpty) return;
        final batch = _db.batch();
        for (final n in unread) {
          batch.update(_notifications.doc(n.id), {'read': true});
        }
        await batch.commit();
      });

  // ---------------- Site content ----------------

  @override
  Future<SiteContent> siteContent() => _guard(() async {
    final d = await _site.get();
    return SiteContent.fromMap(d.data() ?? const {});
  });

  @override
  Future<void> saveSiteContent(SiteContent content) =>
      _guard(() => _site.set(content.toMap()));

  // ---------------- Registration forms ----------------

  @override
  Future<void> submitRegistration(CourseRegistration registration) => _guard(
    () => _registrations.add({
      ...registration.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<List<CourseRegistration>> registrations() => _guard(() async {
    final q = await _registrations.get();
    return q.docs
        .map((d) => CourseRegistration.fromMap(d.id, d.data()))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  @override
  Future<void> deleteRegistration(String id) =>
      _guard(() => _registrations.doc(id).delete());

  // ---------------- Subscriptions ----------------

  @override
  Future<List<SubscriptionPlan>> plans() => _guard(() async {
    final q = await _plans.get();
    return q.docs.map((d) => SubscriptionPlan.fromMap(d.id, d.data())).toList()
      ..sort((a, b) => a.months.compareTo(b.months));
  });

  @override
  Future<void> savePlan(SubscriptionPlan plan) => _guard(
    () => (plan.id.isEmpty ? _plans.doc() : _plans.doc(plan.id)).set(
      plan.toMap(),
    ),
  );

  @override
  Future<void> deletePlan(String id) => _guard(() => _plans.doc(id).delete());

  @override
  Future<Subscription?> mySubscription(String userId) => _guard(() async {
    final d = await _subscriptions.doc(userId).get();
    final data = d.data();
    return data == null ? null : Subscription.fromMap(d.id, data);
  });
}
