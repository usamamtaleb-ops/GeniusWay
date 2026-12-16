import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'backend.dart';

/// Overridden in `main.dart` with [FirebaseBackend] or [DemoBackend].
final backendProvider = Provider<Backend>(
  (ref) => throw UnimplementedError('backendProvider must be overridden'),
);

final authUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(backendProvider).authChanges(),
);

/// The signed-in user, or null. Convenience for screens behind the auth gate.
final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authUserProvider).value,
);

/// App language. `null` follows the device language.
class LocaleNotifier extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void set(Locale? locale) => state = locale;
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

// ---------------- Courses ----------------

final publishedCoursesProvider = FutureProvider<List<Course>>(
  (ref) => ref.watch(backendProvider).publishedCourses(),
);

final trainerCoursesProvider = FutureProvider.family<List<Course>, String>(
  (ref, trainerId) => ref.watch(backendProvider).coursesByTrainer(trainerId),
);

final courseProvider = FutureProvider.family<Course?, String>(
  (ref, id) => ref.watch(backendProvider).course(id),
);

final lessonsProvider = FutureProvider.family<List<Lesson>, String>(
  (ref, courseId) => ref.watch(backendProvider).lessons(courseId),
);

final quizzesProvider = FutureProvider.family<List<Quiz>, String>(
  (ref, courseId) => ref.watch(backendProvider).quizzes(courseId),
);

final liveLessonsProvider = FutureProvider<List<Lesson>>(
  (ref) => ref.watch(backendProvider).liveLessons(),
);

final enrollmentCountProvider = FutureProvider.family<int, String>(
  (ref, courseId) => ref.watch(backendProvider).enrollmentCount(courseId),
);

// ---------------- Per-user ----------------

final myEnrollmentsProvider = FutureProvider<List<Enrollment>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(backendProvider).myEnrollments(user.id);
});

final myAttemptsProvider = FutureProvider<List<QuizAttempt>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(backendProvider).myAttempts(user.id);
});

final courseAttemptsProvider = FutureProvider.family<List<QuizAttempt>, String>(
  (ref, courseId) => ref.watch(backendProvider).attemptsForCourse(courseId),
);

// ---------------- Admin ----------------

final allTrainersProvider = FutureProvider<List<AppUser>>(
  (ref) => ref.watch(backendProvider).allTrainers(),
);
