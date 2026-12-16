import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../courses/lesson_screen.dart';

/// Upcoming and running live sessions of the courses the user is enrolled in
/// (or teaches).
class LiveScreen extends ConsumerWidget {
  const LiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider)!;
    final enrolled = {
      for (final e
          in ref.watch(myEnrollmentsProvider).value ?? const <Enrollment>[])
        e.courseId,
    };
    final live = ref.watch(liveLessonsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.upcomingLive)),
      body: AsyncBody(
        value: live,
        onRetry: () => ref.invalidate(liveLessonsProvider),
        builder: (all) {
          final list = all
              .where(
                (x) =>
                    user.isAdmin ||
                    x.trainerId == user.id ||
                    enrolled.contains(x.courseId),
              )
              .where((x) => liveState(x) != LiveState.ended)
              .toList();
          if (list.isEmpty) {
            return EmptyView(
              icon: Icons.videocam_off_outlined,
              message: l.noLiveSessions,
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(liveLessonsProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: list.length,
              itemBuilder: (_, i) => MaxWidth(
                child: _LiveTile(
                  lesson: list[i],
                  enrolled: enrolled.contains(list[i].courseId),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LiveTile extends ConsumerWidget {
  const _LiveTile({required this.lesson, required this.enrolled});

  final Lesson lesson;
  final bool enrolled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final course = ref.watch(courseProvider(lesson.courseId)).value;
    final isNow = liveState(lesson) == LiveState.now;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: isNow ? Colors.red : null,
          child: Icon(
            Icons.videocam_rounded,
            color: isNow ? Colors.white : null,
          ),
        ),
        title: Text(lesson.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (course != null) Text(course.title),
            if (lesson.liveAt != null)
              Text(formatDateTime(context, lesson.liveAt!)),
            const SizedBox(height: 4),
            Pill(
              isNow ? l.liveNow : l.liveUpcoming,
              color: isNow ? Colors.red : null,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: course == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LessonScreen(
                    course: course,
                    lesson: lesson,
                    enrolled: enrolled,
                  ),
                ),
              ),
      ),
    );
  }
}
