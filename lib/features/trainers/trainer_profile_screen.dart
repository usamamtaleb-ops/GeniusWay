import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../courses/course_detail_screen.dart';

/// A trainer's public page: photo, bio, programs and published courses.
class TrainerProfileScreen extends ConsumerWidget {
  const TrainerProfileScreen({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final profile = ref.watch(trainerProfileProvider(name));
    final courses = ref.watch(publishedCoursesProvider);
    final programs = {
      for (final c in courses.value ?? const <Course>[])
        if (c.trainerName == name && c.software.isNotEmpty) c.software,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.trainerProfileTitle)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MaxWidth(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TrainerAvatar(profile: profile, radius: 52),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: t.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (profile.specialty.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        profile.specialty,
                        textAlign: TextAlign.center,
                        style: t.titleSmall?.copyWith(color: Brand.gray),
                      ),
                    ],
                    if (profile.bio.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        profile.bio,
                        textAlign: TextAlign.center,
                        style: t.bodyLarge,
                      ),
                    ],
                    if (programs.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sw in programs)
                            Tooltip(
                              message: sw,
                              child: SoftwareBadge(
                                software: sw,
                                category:
                                    TrainingCategory.ofSoftware(sw)?.key ??
                                    'other',
                                size: 40,
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l.trainerCourses,
                        style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ...switch (courses) {
            AsyncData(value: final all) => () {
              final mine = all.where((c) => c.trainerName == name).toList();
              if (mine.isEmpty) {
                return [
                  SliverToBoxAdapter(
                    child: MaxWidth(child: ListTile(title: Text(l.noCourses))),
                  ),
                ];
              }
              return [
                CourseGrid(
                  itemCount: mine.length,
                  itemBuilder: (context, i) => CourseCard(
                    course: mine[i],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CourseDetailScreen(courseId: mine[i].id),
                      ),
                    ),
                  ),
                ),
              ];
            }(),
            AsyncError(:final error) => [
              SliverToBoxAdapter(
                child: ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(publishedCoursesProvider),
                ),
              ),
            ],
            _ => [const SliverToBoxAdapter(child: LoadingView())],
          },
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

/// The trainer's photo, or their initial on the brand gradient.
class TrainerAvatar extends StatelessWidget {
  const TrainerAvatar({required this.profile, this.radius = 24, super.key});

  final TrainerProfile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = profile.name
        .replaceFirst(RegExp(r'^م\.\s*'), '')
        .characters
        .firstOrNull;
    final fallback = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: Brand.gradient,
      ),
      alignment: Alignment.center,
      child: Text(
        initial ?? '?',
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    if (profile.photoUrl.isEmpty) return fallback;
    return ClipOval(
      child: Image.network(
        profile.photoUrl,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        semanticLabel: profile.name,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
