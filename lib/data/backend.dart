import 'dart:async';

import '../models/models.dart';

/// A user-facing failure. [code] is a stable key translated in the UI.
class BackendException implements Exception {
  const BackendException(this.code, [this.detail]);

  /// e.g. `invalid-credential`, `email-already-in-use`, `weak-password`.
  final String code;
  final String? detail;

  @override
  String toString() =>
      'BackendException($code${detail == null ? '' : ': $detail'})';
}

/// Everything the app needs from a server. Two implementations exist:
/// [FirebaseBackend] (production) and [DemoBackend] (in-memory, used until
/// Firebase is configured so the app can be tried right away).
abstract interface class Backend {
  bool get isDemo;

  // ---- Auth ----
  Stream<AppUser?> authChanges();
  Future<void> signIn(String email, String password);

  /// Signs in (or signs up) with a Google account. New accounts are learners.
  /// Does nothing if the person closes the Google window.
  Future<void> signInWithGoogle();
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required bool asTrainer,
    String specialty = '',
  });
  Future<void> resetPassword(String email);
  Future<void> signOut();
  Future<void> updateProfile(AppUser user);

  // ---- Admin ----
  Future<List<AppUser>> pendingTrainers();
  Future<List<AppUser>> allTrainers();
  Future<void> setTrainerStatus(String userId, TrainerStatus status);

  // ---- Courses ----
  Future<List<Course>> publishedCourses();
  Future<List<Course>> coursesByTrainer(String trainerId);
  Future<Course?> course(String id);
  Future<String> saveCourse(Course course);
  Future<void> deleteCourse(String id);

  // ---- Lessons ----
  Future<List<Lesson>> lessons(String courseId);
  Future<List<Lesson>> liveLessons();
  Future<void> saveLesson(Lesson lesson);
  Future<void> deleteLesson(String id);

  // ---- Quizzes ----
  Future<List<Quiz>> quizzes(String courseId);
  Future<void> saveQuiz(Quiz quiz);
  Future<void> deleteQuiz(String id);

  // ---- Enrollment & progress ----
  Future<List<Enrollment>> myEnrollments(String userId);
  Future<int> enrollmentCount(String courseId);
  Future<void> enroll(String userId, String courseId);
  Future<void> setLessonDone(
    String userId,
    String courseId,
    String lessonId, {
    required bool done,
  });

  // ---- Quiz attempts ----
  Future<void> saveAttempt(QuizAttempt attempt);
  Future<List<QuizAttempt>> myAttempts(String userId);
  Future<List<QuizAttempt>> attemptsForCourse(String courseId);

  // ---- Payments (manual activation) ----
  Future<PaymentSettings> paymentSettings();
  Future<void> savePaymentSettings(PaymentSettings settings);

  /// Files (or refiles) the trainee's request to open a paid course.
  Future<void> requestPayment(PaymentRequest request);
  Future<List<PaymentRequest>> myPaymentRequests(String userId);
  Future<List<PaymentRequest>> pendingPaymentRequests();

  /// Admin only. Approving enrolls the trainee in the course.
  Future<void> decidePayment(PaymentRequest request, {required bool approve});

  // ---- Reviews ----
  Future<List<Review>> reviews(String courseId);

  /// Saves (or replaces) the trainee's own review of a course.
  Future<void> saveReview(Review review);
  Future<void> deleteReview(Review review);

  // ---- Trainer profiles ----
  Future<List<TrainerProfile>> trainerProfiles();
  Future<void> saveTrainerProfile(TrainerProfile profile);

  // ---- Certificates ----
  /// Records (or refreshes) the signed-in trainee's certificate.
  Future<void> issueCertificate(CertificateRecord record);

  /// Public lookup for the verification page. Null when there is none.
  Future<CertificateRecord?> certificate(String number);

  // ---- Notifications ----
  Future<List<AppNotification>> myNotifications(String userId);
  Future<void> markNotificationsRead(List<AppNotification> items);
}
