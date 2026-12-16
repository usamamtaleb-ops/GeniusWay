import '../models/models.dart';

/// Whether [attempts] include one at [quiz] scoring its pass mark or more. External quizzes
/// (Google Forms, Kahoot…) are graded outside the platform, so they never
/// block the certificate.
bool quizPassed(Quiz quiz, List<QuizAttempt> attempts) =>
    quiz.isExternal ||
    attempts.any(
      (a) => a.quizId == quiz.id && a.total > 0 && a.percent >= quiz.passMark,
    );

/// A trainee's standing in one course.
class CourseProgress {
  const CourseProgress({
    required this.lessons,
    required this.enrollment,
    this.quizzes = const [],
    this.attempts = const [],
  });

  final List<Lesson> lessons;
  final Enrollment? enrollment;
  final List<Quiz> quizzes;
  final List<QuizAttempt> attempts;

  int get total => lessons.length;

  int get done => enrollment == null
      ? 0
      : lessons
            .where((l) => enrollment!.completedLessons.contains(l.id))
            .length;

  double get fraction => total == 0 ? 0 : done / total;

  /// The first lesson, in course order, not marked done yet.
  Lesson? get nextLesson {
    final e = enrollment;
    if (e == null) return lessons.firstOrNull;
    return lessons.where((l) => !e.completedLessons.contains(l.id)).firstOrNull;
  }

  bool get allLessonsDone => total > 0 && done == total;

  bool get quizzesPassed => quizzes.every((q) => quizPassed(q, attempts));

  /// Completion certificate: every lesson done and every quiz passed.
  bool get certificateEarned =>
      enrollment != null && allLessonsDone && quizzesPassed;
}
