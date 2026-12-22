import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/reminders.dart';
import '../models/models.dart';
import 'backend.dart';
import 'locale_store.dart';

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

/// The language saved on this device, read in `main.dart` before the app
/// starts. Arabic when nothing has been saved yet.
final savedLocaleProvider = Provider<Locale>((ref) => defaultLocale);

/// App language: Arabic by default, English on request. The choice is saved
/// on the device so the app reopens in the same language.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => ref.watch(savedLocaleProvider);

  void set(Locale locale) {
    state = locale;
    unawaited(saveLocale(locale));
  }

  /// Switches between Arabic and English.
  void toggle() => set(Locale(state.languageCode == 'ar' ? 'en' : 'ar'));
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

// ---------------- Courses ----------------

final publishedCoursesProvider = FutureProvider<List<Course>>(
  (ref) => ref.watch(backendProvider).publishedCourses(),
);

final trainerCoursesProvider = FutureProvider.family<List<Course>, String>(
  (ref, trainerId) => ref.watch(backendProvider).coursesByTrainer(trainerId),
);

/// Every course on the platform, for the admin's course and lesson manager.
final allCoursesProvider = FutureProvider<List<Course>>(
  (ref) => ref.watch(backendProvider).allCourses(),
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

/// Every account (admins only).
final allUsersProvider = FutureProvider<List<AppUser>>(
  (ref) => ref.watch(backendProvider).allUsers(),
);

/// Enrollments of any trainee (admins only).
final userEnrollmentsProvider = FutureProvider.family<List<Enrollment>, String>(
  (ref, userId) => ref.watch(backendProvider).myEnrollments(userId),
);

/// Every certificate issued (admins only).
final allCertificatesProvider = FutureProvider<List<CertificateRecord>>(
  (ref) => ref.watch(backendProvider).allCertificates(),
);

/// Registrations sent from shared forms (admins only).
final registrationsProvider = FutureProvider<List<CourseRegistration>>(
  (ref) => ref.watch(backendProvider).registrations(),
);

// ---------------- Payments ----------------

final paymentSettingsProvider = FutureProvider<PaymentSettings>(
  (ref) => ref.watch(backendProvider).paymentSettings(),
);

final myPaymentRequestsProvider = FutureProvider<List<PaymentRequest>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(backendProvider).myPaymentRequests(user.id);
});

final pendingPaymentsProvider = FutureProvider<List<PaymentRequest>>(
  (ref) => ref.watch(backendProvider).pendingPaymentRequests(),
);

/// Recorded lessons from every published course, newest courses first, for
/// the "video lessons" shelf on the explore page.
final videoLessonsProvider = FutureProvider<List<(Course, Lesson)>>((
  ref,
) async {
  final courses = await ref.watch(publishedCoursesProvider.future);
  final backend = ref.watch(backendProvider);
  final perCourse = await Future.wait(
    courses.map((c) async {
      final lessons = await backend.lessons(c.id);
      return [
        for (final l in lessons)
          if (!l.isLive && l.videoUrl.isNotEmpty) (c, l),
      ];
    }),
  );
  return perCourse.expand((e) => e).take(12).toList();
});

// ---------------- Reviews & trainers ----------------

final reviewsProvider = FutureProvider.family<List<Review>, String>(
  (ref, courseId) => ref.watch(backendProvider).reviews(courseId),
);

final ratingProvider = Provider.family<RatingSummary?, String>(
  (ref, courseId) => switch (ref.watch(reviewsProvider(courseId))) {
    AsyncData(:final value) => RatingSummary.of(value),
    _ => null,
  },
);

final trainerProfilesProvider = FutureProvider<List<TrainerProfile>>(
  (ref) => ref.watch(backendProvider).trainerProfiles(),
);

/// The admin-written profile for a trainer name, or a bare one.
final trainerProfileProvider = Provider.family<TrainerProfile, String>(
  (ref, name) =>
      (ref.watch(trainerProfilesProvider).value ?? const [])
          .where((p) => p.name == name)
          .firstOrNull ??
      TrainerProfile(name: name),
);

// ---- Notifications ----

final myNotificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(backendProvider).myNotifications(user.id);
});

/// Live lessons of my courses starting within a day, or on now.
final liveRemindersProvider = FutureProvider<List<Lesson>>((ref) async {
  final enrollments = await ref.watch(myEnrollmentsProvider.future);
  if (enrollments.isEmpty) return const [];
  final lessons = await ref.watch(liveLessonsProvider.future);
  return liveReminders(lessons, {for (final e in enrollments) e.courseId});
});

/// Number shown on the bell: unread notifications plus live reminders.
final notificationBadgeProvider = Provider<int>((ref) {
  final unread = (ref.watch(myNotificationsProvider).value ?? const [])
      .where((n) => !n.read)
      .length;
  final reminders = ref.watch(liveRemindersProvider).value?.length ?? 0;
  return unread + reminders;
});

/// Public certificate lookup for the verification page.
final certificateLookupProvider =
    FutureProvider.family<CertificateRecord?, String>(
      (ref, number) => ref.watch(backendProvider).certificate(number),
    );

// ---- Site content and subscriptions ----

final siteContentProvider = FutureProvider<SiteContent>(
  (ref) => ref.watch(backendProvider).siteContent(),
);

final plansProvider = FutureProvider<List<SubscriptionPlan>>(
  (ref) => ref.watch(backendProvider).plans(),
);

final mySubscriptionProvider = FutureProvider<Subscription?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(backendProvider).mySubscription(user.id);
});

/// Free sample lessons of published courses, grouped by course. Works for
/// visitors who haven't signed in.
final freeLessonsProvider = FutureProvider<List<(Course, List<Lesson>)>>((
  ref,
) async {
  final courses = await ref.watch(publishedCoursesProvider.future);
  final lessons = await ref.watch(backendProvider).freeLessons();
  final byCourse = <String, List<Lesson>>{};
  for (final l in lessons) {
    if (!l.isLive) (byCourse[l.courseId] ??= []).add(l);
  }
  return [
    for (final c in courses)
      if (byCourse[c.id] case final list?)
        (c, list..sort((a, b) => a.order.compareTo(b.order))),
  ];
});

/// Fetches everything again from the server: courses, lessons, progress,
/// certificates, site pages and the rest. Used by the "Refresh" link.
void refreshAllData(WidgetRef ref) {
  ref
    ..invalidate(publishedCoursesProvider)
    ..invalidate(trainerCoursesProvider)
    ..invalidate(allCoursesProvider)
    ..invalidate(courseProvider)
    ..invalidate(lessonsProvider)
    ..invalidate(quizzesProvider)
    ..invalidate(liveLessonsProvider)
    ..invalidate(enrollmentCountProvider)
    ..invalidate(myEnrollmentsProvider)
    ..invalidate(myAttemptsProvider)
    ..invalidate(courseAttemptsProvider)
    ..invalidate(allTrainersProvider)
    ..invalidate(allUsersProvider)
    ..invalidate(userEnrollmentsProvider)
    ..invalidate(allCertificatesProvider)
    ..invalidate(paymentSettingsProvider)
    ..invalidate(myPaymentRequestsProvider)
    ..invalidate(pendingPaymentsProvider)
    ..invalidate(videoLessonsProvider)
    ..invalidate(reviewsProvider)
    ..invalidate(ratingProvider)
    ..invalidate(trainerProfilesProvider)
    ..invalidate(trainerProfileProvider)
    ..invalidate(myNotificationsProvider)
    ..invalidate(certificateLookupProvider)
    ..invalidate(siteContentProvider)
    ..invalidate(plansProvider)
    ..invalidate(mySubscriptionProvider)
    ..invalidate(freeLessonsProvider);
}
