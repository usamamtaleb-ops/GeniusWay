import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import 'course_editor_screen.dart';

class TrainerDashboard extends ConsumerWidget {
  const TrainerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider)!;

    if (!user.canTeach) {
      final rejected = user.trainerStatus == TrainerStatus.rejected;
      return Scaffold(
        appBar: AppBar(title: Text(l.navDashboard)),
        body: EmptyView(
          icon: rejected ? Icons.block : Icons.hourglass_top_rounded,
          message: rejected ? l.accountRejected : l.accountPending,
        ),
      );
    }

    // Admins manage every course; trainers see their own.
    final courses = user.isAdmin
        ? ref.watch(allCoursesProvider)
        : ref.watch(trainerCoursesProvider(user.id));
    void openEditor([Course? c]) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CourseEditorScreen(course: c)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(user.isAdmin ? l.allCoursesTitle : l.myCourses),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openEditor,
        icon: const Icon(Icons.add),
        label: Text(l.newCourse),
      ),
      body: AsyncBody(
        value: courses,
        onRetry: () {
          ref
            ..invalidate(allCoursesProvider)
            ..invalidate(trainerCoursesProvider(user.id));
        },
        builder: (list) => list.isEmpty
            ? EmptyView(
                icon: Icons.cast_for_education_outlined,
                message: l.emptyTrainerCourses,
                action: FilledButton.icon(
                  onPressed: openEditor,
                  icon: const Icon(Icons.add),
                  label: Text(l.newCourse),
                ),
              )
            : CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  CourseGrid(
                    itemCount: list.length,
                    itemBuilder: (_, i) => CourseCard(
                      showRegister: false,
                      course: list[i],
                      onTap: () => openEditor(list[i]),
                      trailing: Pill(
                        list[i].published ? l.published : l.draft,
                        color: list[i].published ? Colors.green : Colors.orange,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 96)),
                ],
              ),
      ),
    );
  }
}
