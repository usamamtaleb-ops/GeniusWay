import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/progress.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import 'course_detail_screen.dart';

class MyLearningScreen extends ConsumerWidget {
  const MyLearningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final enrollments = ref.watch(myEnrollmentsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.navMyLearning)),
      body: AsyncBody(
        value: enrollments,
        onRetry: () => ref.invalidate(myEnrollmentsProvider),
        builder: (list) => list.isEmpty
            ? EmptyView(
                icon: Icons.menu_book_outlined,
                message: l.noEnrollments,
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(myEnrollmentsProvider.future),
                child: CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                    CourseGrid(
                      itemCount: list.length,
                      itemBuilder: (_, i) => _EnrolledCard(enrollment: list[i]),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              ),
      ),
    );
  }
}

class _EnrolledCard extends ConsumerWidget {
  const _EnrolledCard({required this.enrollment});

  final Enrollment enrollment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider(enrollment.courseId)).value;
    final lessons = ref.watch(lessonsProvider(enrollment.courseId)).value;
    if (course == null) {
      return const Card(child: LoadingView());
    }
    final l = context.l10n;
    final standing = CourseProgress(
      lessons: lessons ?? const [],
      enrollment: enrollment,
      quizzes:
          ref.watch(quizzesProvider(enrollment.courseId)).value ?? const [],
      attempts: (ref.watch(myAttemptsProvider).value ?? const [])
          .where((a) => a.courseId == enrollment.courseId)
          .toList(),
    );
    final next = standing.nextLesson;
    return CourseCard(
      course: course,
      progress: standing.fraction,
      progressNote: [
        l.lessonsDoneOf(standing.done, standing.total),
        if (standing.certificateEarned)
          l.certificateReady
        else if (next != null)
          l.nextLesson(next.title)
        else if (standing.allLessonsDone)
          l.passQuizForCertificate,
      ].join(' · '),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseDetailScreen(courseId: course.id),
        ),
      ),
    );
  }
}
