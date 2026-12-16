import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../quiz/quiz_screen.dart';
import '../trainer/course_editor_screen.dart';
import 'lesson_screen.dart';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({required this.courseId, super.key});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider(courseId));
    return Scaffold(
      body: AsyncBody(
        value: course,
        onRetry: () => ref.invalidate(courseProvider(courseId)),
        builder: (c) => c == null
            ? Scaffold(
                appBar: AppBar(),
                body: EmptyView(
                  icon: Icons.search_off,
                  message: context.l10n.noCourses,
                ),
              )
            : _CourseBody(course: c),
      ),
    );
  }
}

class _CourseBody extends ConsumerWidget {
  const _CourseBody({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider)!;
    final enrollments = ref.watch(myEnrollmentsProvider).value ?? const [];
    final enrollment = enrollments
        .where((e) => e.courseId == course.id)
        .firstOrNull;
    final isOwner = user.id == course.trainerId || user.isAdmin;
    final hasAccess = enrollment != null || isOwner;
    final lessons = ref.watch(lessonsProvider(course.id));
    final quizzes = ref.watch(quizzesProvider(course.id));
    final lessonList = lessons.value ?? const <Lesson>[];
    final done = enrollment?.completedLessons.length ?? 0;
    final progress = lessonList.isEmpty
        ? 0.0
        : (done / lessonList.length).clamp(0.0, 1.0);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 200,
          foregroundColor: Colors.white,
          backgroundColor: Brand.purple,
          actions: [
            IconButton(
              tooltip: l.share,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => SharePlus.instance.share(
                ShareParams(text: l.shareText(course.title)),
              ),
            ),
            if (isOwner)
              IconButton(
                tooltip: l.editCourse,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CourseEditorScreen(course: course),
                  ),
                ),
              ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: CourseCover(course: course, height: 260),
          ),
        ),
        SliverToBoxAdapter(
          child: MaxWidth(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      CategoryPill(course.category),
                      if (course.software.isNotEmpty)
                        Pill(course.software, icon: Icons.terminal_rounded),
                      Pill(
                        levelLabel(context, course.level),
                        color: Brand.gray,
                      ),
                      Pill(
                        course.language.toUpperCase(),
                        color: Brand.gray,
                        icon: Icons.language,
                      ),
                      if (!course.published)
                        Pill(l.draft, color: Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    course.title,
                    style: t.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(l.byTrainer(course.trainerName), style: t.titleSmall),
                  const SizedBox(height: 16),
                  if (enrollment != null) ...[
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.progress((progress * 100).round()),
                      style: t.labelLarge,
                    ),
                  ] else if (!isOwner)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.how_to_reg_rounded),
                        label: Text(l.enroll),
                        onPressed: () async {
                          final ok = await runGuarded(
                            context,
                            () => ref
                                .read(backendProvider)
                                .enroll(user.id, course.id),
                          );
                          ref.invalidate(myEnrollmentsProvider);
                          if (ok && context.mounted) {
                            context.toast(l.enrolledSuccess);
                          }
                        },
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    l.aboutCourse,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(course.description, style: t.bodyLarge),
                  const SizedBox(height: 24),
                  Text(
                    '${l.lessons} · ${l.lessonsCount(lessonList.length)}',
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (!hasAccess)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.enrollToAccess, style: t.bodySmall),
                    ),
                ],
              ),
            ),
          ),
        ),
        ...switch (lessons) {
          AsyncData(value: final list) when list.isEmpty => [
            SliverToBoxAdapter(
              child: MaxWidth(child: ListTile(title: Text(l.noLessons))),
            ),
          ],
          AsyncData(value: final list) => [
            SliverList.builder(
              itemCount: list.length,
              itemBuilder: (context, i) => MaxWidth(
                child: _LessonTile(
                  lesson: list[i],
                  index: i + 1,
                  done:
                      enrollment?.completedLessons.contains(list[i].id) ??
                      false,
                  locked: !hasAccess,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LessonScreen(
                        course: course,
                        lesson: list[i],
                        enrolled: enrollment != null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          AsyncError(:final error) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(lessonsProvider(course.id)),
              ),
            ),
          ],
          _ => [const SliverToBoxAdapter(child: LoadingView())],
        },
        SliverToBoxAdapter(
          child: MaxWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
              child: Text(
                l.quizzes,
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        ...switch (quizzes) {
          AsyncData(value: final list) when list.isEmpty => [
            SliverToBoxAdapter(
              child: MaxWidth(child: ListTile(title: Text(l.noQuizzes))),
            ),
          ],
          AsyncData(value: final list) => [
            SliverList.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final q = list[i];
                return MaxWidth(
                  child: ListTile(
                    enabled: hasAccess,
                    leading: CircleAvatar(
                      child: Icon(
                        q.isExternal
                            ? Icons.open_in_new_rounded
                            : Icons.quiz_outlined,
                      ),
                    ),
                    title: Text(q.title),
                    subtitle: Text(
                      q.isExternal
                          ? l.externalQuiz
                          : l.questionsCount(q.questions.length),
                    ),
                    trailing: Icon(
                      hasAccess ? Icons.chevron_right : Icons.lock_outline,
                    ),
                    onTap: () => q.isExternal
                        ? openLink(context, q.externalUrl)
                        : Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => QuizScreen(quiz: q),
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
          AsyncError(:final error) => [
            SliverToBoxAdapter(
              child: ErrorView(
                error: error,
                onRetry: () => ref.invalidate(quizzesProvider(course.id)),
              ),
            ),
          ],
          _ => [const SliverToBoxAdapter(child: LoadingView())],
        },
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.index,
    required this.done,
    required this.locked,
    required this.onTap,
  });

  final Lesson lesson;
  final int index;
  final bool done;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final subtitle = lesson.isLive
        ? '${l.liveSession} · ${lesson.liveAt == null ? '' : formatDateTime(context, lesson.liveAt!)}'
        : '${l.recorded}${lesson.durationMin > 0 ? ' · ${l.minutes(lesson.durationMin)}' : ''}';
    return ListTile(
      enabled: !locked,
      leading: CircleAvatar(
        backgroundColor: done
            ? Colors.green.withValues(alpha: 0.15)
            : scheme.primaryContainer,
        child: done
            ? const Icon(Icons.check, color: Colors.green)
            : lesson.isLive
            ? Icon(Icons.videocam_rounded, color: scheme.primary)
            : Text('$index'),
      ),
      title: Text(lesson.title),
      subtitle: Text(subtitle),
      trailing: Icon(locked ? Icons.lock_outline : Icons.play_circle_outline),
      onTap: onTap,
    );
  }
}
