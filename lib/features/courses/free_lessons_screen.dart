import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/site_video.dart';
import 'lesson_screen.dart';

/// Free sample lessons, grouped by course. Open to visitors without an
/// account, so they can try the teaching before signing up.
class FreeLessonsScreen extends ConsumerWidget {
  const FreeLessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final groups = ref.watch(freeLessonsProvider);
    final guest = ref.watch(currentUserProvider) == null;
    return Scaffold(
      appBar: AppBar(title: Text(l.browseFreeLessons)),
      body: AsyncBody(
        value: groups,
        onRetry: () => ref.invalidate(freeLessonsProvider),
        builder: (list) => list.isEmpty
            ? Column(
                children: [
                  const _FreeVideo(),
                  Expanded(
                    child: EmptyView(
                      icon: Icons.play_disabled_rounded,
                      message: l.noFreeLessons,
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  MaxWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _FreeVideo(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                          child: Text(l.freeLessonsHint, style: t.bodyMedium),
                        ),
                        for (final (course, lessons) in list) ...[
                          ListTile(
                            leading: SoftwareBadge(
                              software: course.software,
                              category: course.category,
                              size: 36,
                            ),
                            title: Text(
                              course.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(course.trainerName),
                          ),
                          for (final lesson in lessons)
                            ListTile(
                              contentPadding: const EdgeInsetsDirectional.only(
                                start: 72,
                                end: 16,
                              ),
                              leading: const Icon(
                                Icons.play_circle_fill_rounded,
                                color: Brand.purple,
                              ),
                              title: Text(lesson.title),
                              subtitle: lesson.durationMin > 0
                                  ? Text(l.minutes(lesson.durationMin))
                                  : null,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => LessonScreen(
                                    course: course,
                                    lesson: lesson,
                                    enrolled: false,
                                  ),
                                ),
                              ),
                            ),
                          const Divider(indent: 16, endIndent: 16),
                        ],
                        if (guest)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: FilledButton.icon(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.login_rounded),
                              label: Text(l.signUpToContinue),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _FreeVideo extends StatelessWidget {
  const _FreeVideo();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: MaxWidth(width: 720, child: SiteVideo('free', showTitle: false)),
  );
}
