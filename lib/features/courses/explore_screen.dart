import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../widgets/site_footer.dart';
import '../../widgets/site_video.dart';
import '../notifications/notifications_screen.dart';
import '../trainers/trainer_profile_screen.dart';
import 'course_detail_screen.dart';
import 'free_lessons_screen.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String _query = '';
  String? _category;
  String? _software;
  String? _trainer;
  String? _level;

  bool get _filtering =>
      _query.isNotEmpty ||
      _category != null ||
      _software != null ||
      _trainer != null ||
      _level != null;

  bool _matches(Course c) {
    if (_level != null && c.level != _level) return false;
    if (_trainer != null && c.trainerName != _trainer) return false;
    if (_category != null && c.category != _category) return false;
    if (_software != null && c.software != _software) return false;
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return c.title.toLowerCase().contains(q) ||
        c.description.toLowerCase().contains(q) ||
        c.trainerName.toLowerCase().contains(q) ||
        c.software.toLowerCase().contains(q) ||
        TrainingCategory.of(c.category)
            .label(context.l10n)
            .toLowerCase()
            .contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider);
    final courses = ref.watch(publishedCoursesProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(publishedCoursesProvider.future),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(gradient: Brand.gradient),
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.paddingOf(context).top + 20,
                  20,
                  24,
                ),
                child: MaxWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.welcomeUser(user?.name ?? ''),
                              style: t.titleMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          if (user != null)
                            const NotificationBell(color: Colors.white),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.exploreHeadline,
                        style: t.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        onChanged: (v) => setState(() => _query = v.trim()),
                        decoration: InputDecoration(
                          hintText: l.searchCourses,
                          prefixIcon: const Icon(Icons.search),
                          fillColor: Theme.of(context).colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ...switch (courses) {
              AsyncData(value: final list) => _content(context, list),
              AsyncError(:final error) => [
                SliverFillRemaining(
                  child: ErrorView(
                    error: error,
                    onRetry: () => ref.invalidate(publishedCoursesProvider),
                  ),
                ),
              ],
              _ => [const SliverFillRemaining(child: LoadingView())],
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, List<Course> all) {
    final l = context.l10n;
    final list = all.where(_matches).toList();
    final trainers = {
      for (final c in all)
        if (c.trainerName.isNotEmpty) c.trainerName,
    }.toList()..sort();
    final t = Theme.of(context).textTheme;

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

    // Phones scroll the chips sideways; wider screens wrap them onto
    // more lines so none is cut off at the edge.
    Widget row(List<Widget> chips) => LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 700
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Wrap(spacing: 8, runSpacing: 8, children: chips),
            )
          : SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                itemCount: chips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => chips[i],
              ),
            ),
    );

    return [
      if (!_filtering)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: MaxWidth(width: 720, child: SiteVideo('intro')),
          ),
        ),
      // Engineering software first: the platform's main focus.
      SliverToBoxAdapter(child: header(l.engineeringSoftware)),
      SliverToBoxAdapter(
        child: row([
          for (final sw in TrainingCategory.engineeringSoftware)
            FilterChip(
              avatar: SoftwareBadge(
                software: sw,
                category: TrainingCategory.ofSoftware(sw)?.key ?? 'other',
                size: 22,
              ),
              label: Text(sw),
              selected: _software == sw,
              onSelected: (sel) => setState(() {
                _software = sel ? sw : null;
                if (sel) _category = null;
              }),
            ),
        ]),
      ),
      SliverToBoxAdapter(child: header(l.fieldsTitle)),
      SliverToBoxAdapter(
        child: row([
          ChoiceChip(
            label: Text(l.allCategories),
            selected:
                _category == null &&
                _software == null &&
                _trainer == null &&
                _level == null,
            onSelected: (_) => setState(() {
              _category = null;
              _software = null;
              _trainer = null;
              _level = null;
            }),
          ),
          for (final c in TrainingCategory.all)
            ChoiceChip(
              avatar: Icon(c.icon, size: 18, color: c.color),
              label: Text(c.label(l)),
              selected: _category == c.key,
              onSelected: (sel) => setState(() {
                _category = sel ? c.key : null;
                _software = null;
              }),
            ),
        ]),
      ),
      SliverToBoxAdapter(child: header(l.level)),
      SliverToBoxAdapter(
        child: row([
          for (final lv in const ['beginner', 'intermediate', 'advanced'])
            FilterChip(
              avatar: Icon(switch (lv) {
                'advanced' => Icons.signal_cellular_alt_rounded,
                'intermediate' => Icons.signal_cellular_alt_2_bar_rounded,
                _ => Icons.signal_cellular_alt_1_bar_rounded,
              }, size: 18),
              label: Text(levelLabel(context, lv)),
              selected: _level == lv,
              onSelected: (sel) => setState(() => _level = sel ? lv : null),
            ),
        ]),
      ),
      if (trainers.isNotEmpty) ...[
        SliverToBoxAdapter(child: header(l.filterByTrainer)),
        SliverToBoxAdapter(
          child: row([
            for (final name in trainers)
              FilterChip(
                avatar: TrainerAvatar(
                  profile: ref.watch(trainerProfileProvider(name)),
                  radius: 12,
                ),
                label: Text(name),
                selected: _trainer == name,
                onSelected: (sel) =>
                    setState(() => _trainer = sel ? name : null),
              ),
          ]),
        ),
      ],
      if (!_filtering) ...[
        const SliverToBoxAdapter(child: AchievementsSection()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Row(
              children: [
                Expanded(child: header(l.videoLessons)),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FreeLessonsScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: Text(l.browseFreeLessons),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _VideoLessonsShelf()),
        SliverToBoxAdapter(child: header(l.navExplore)),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
      if (list.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(icon: Icons.search_off, message: l.noCourses),
        )
      else
        CourseGrid(
          itemCount: list.length,
          itemBuilder: (context, i) => CourseCard(
            course: list[i],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CourseDetailScreen(courseId: list[i].id),
              ),
            ),
          ),
        ),
      const SliverToBoxAdapter(child: SiteFooter()),
    ];
  }
}

/// Horizontal shelf of recorded lessons; paid ones show their price.
class _VideoLessonsShelf extends ConsumerWidget {
  const _VideoLessonsShelf();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(videoLessonsProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox(height: 8);
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final (course, lesson) = items[i];
          return _VideoLessonCard(course: course, lesson: lesson);
        },
      ),
    );
  }
}

class _VideoLessonCard extends StatelessWidget {
  const _VideoLessonCard({required this.course, required this.lesson});

  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final id = youTubeId(lesson.videoUrl);
    final cat = TrainingCategory.of(course.category);
    final open = !course.isPaid || lesson.freePreview;
    return SizedBox(
      width: 230,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CourseDetailScreen(courseId: course.id),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [cat.color, Brand.purple],
                        ),
                      ),
                    ),
                    if (id != null)
                      Image.network(
                        'https://img.youtube.com/vi/$id/hqdefault.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    const Center(
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.black54,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 6,
                      start: 6,
                      child: SoftwareBadge(
                        software: course.software,
                        category: course.category,
                        size: 30,
                      ),
                    ),
                    PositionedDirectional(
                      top: 6,
                      end: 6,
                      // White backing so the label reads on the dark cover.
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: open
                            ? Pill(
                                course.isPaid ? l.freePreview : l.free,
                                color: const Color(0xFF2E7D32),
                              )
                            : Pill(
                                l.priceLyd(course.price),
                                color: const Color(0xFFB26A00),
                                icon: Icons.lock_outline,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${course.title} · ${course.trainerName}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
