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

    return [
      if (!_filtering)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: MaxWidth(width: 720, child: SiteVideo('intro')),
          ),
        ),
      // Filters: each group is a table hidden behind its title, so the page
      // stays tidy; tapping the title shows the cells.
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_filtering)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: Text(l.allCategories),
                    onPressed: () => setState(() {
                      _category = null;
                      _software = null;
                      _trainer = null;
                      _level = null;
                    }),
                  ),
                ),
              // Engineering software first: the platform's main focus.
              _FilterPanel(
                key: const PageStorageKey('filter-software'),
                icon: Icons.apps_rounded,
                title: l.engineeringSoftware,
                count: TrainingCategory.engineeringSoftware.length,
                selected: _software,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final c in TrainingCategory.all.where(
                      (c) => c.isEngineering && c.software.isNotEmpty,
                    )) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
                        child: Row(
                          children: [
                            Icon(c.icon, size: 16, color: c.color),
                            const SizedBox(width: 6),
                            Text(
                              c.label(l),
                              style: t.labelLarge?.copyWith(
                                color: c.color,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _CellTable(
                        cells: [
                          for (final sw in c.software)
                            _FilterCell(
                              leading: SoftwareBadge(
                                software: sw,
                                category: c.key,
                                size: 22,
                              ),
                              label: sw,
                              selected: _software == sw,
                              onTap: () => setState(() {
                                _software = _software == sw ? null : sw;
                                if (_software != null) _category = null;
                              }),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              _FilterPanel(
                key: const PageStorageKey('filter-fields'),
                icon: Icons.category_outlined,
                title: l.fieldsTitle,
                count: TrainingCategory.all.length,
                selected: _category == null
                    ? null
                    : TrainingCategory.of(_category!).label(l),
                child: _CellTable(
                  cells: [
                    for (final c in TrainingCategory.all)
                      _FilterCell(
                        leading: Icon(c.icon, size: 20, color: c.color),
                        label: c.label(l),
                        selected: _category == c.key,
                        onTap: () => setState(() {
                          _category = _category == c.key ? null : c.key;
                          _software = null;
                        }),
                      ),
                  ],
                ),
              ),
              _FilterPanel(
                key: const PageStorageKey('filter-level'),
                icon: Icons.signal_cellular_alt_rounded,
                title: l.level,
                count: 3,
                selected: _level == null ? null : levelLabel(context, _level!),
                child: _CellTable(
                  cells: [
                    for (final lv in const [
                      'beginner',
                      'intermediate',
                      'advanced',
                    ])
                      _FilterCell(
                        leading: Icon(switch (lv) {
                          'advanced' => Icons.signal_cellular_alt_rounded,
                          'intermediate' =>
                            Icons.signal_cellular_alt_2_bar_rounded,
                          _ => Icons.signal_cellular_alt_1_bar_rounded,
                        }, size: 20),
                        label: levelLabel(context, lv),
                        selected: _level == lv,
                        onTap: () =>
                            setState(() => _level = _level == lv ? null : lv),
                      ),
                  ],
                ),
              ),
              if (trainers.isNotEmpty)
                _FilterPanel(
                  key: const PageStorageKey('filter-trainers'),
                  icon: Icons.person_search_outlined,
                  title: l.filterByTrainer,
                  count: trainers.length,
                  selected: _trainer,
                  child: _CellTable(
                    cells: [
                      for (final name in trainers)
                        _FilterCell(
                          leading: TrainerAvatar(
                            profile: ref.watch(trainerProfileProvider(name)),
                            radius: 12,
                          ),
                          label: name,
                          selected: _trainer == name,
                          onTap: () => setState(
                            () => _trainer = _trainer == name ? null : name,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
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

/// One filter group: a card whose table of cells stays hidden until the
/// title is tapped. The subtitle shows the current choice, if any.
class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.icon,
    required this.title,
    required this.count,
    required this.child,
    this.selected,
    super.key,
  });

  final IconData icon;
  final String title;
  final int count;
  final String? selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final picked = selected;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(icon, color: scheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(
          picked ?? '$count',
          style: TextStyle(
            color: picked == null ? null : scheme.primary,
            fontWeight: picked == null ? null : FontWeight.w700,
          ),
        ),
        initiallyExpanded: picked != null,
        shape: const Border(),
        collapsedShape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [child],
      ),
    );
  }
}

/// Cells laid out as a table: equal widths, as many columns as fit.
class _CellTable extends StatelessWidget {
  const _CellTable({required this.cells});

  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 8.0;
        final cols = (box.maxWidth / 230).floor().clamp(2, 6);
        final w = (box.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final c in cells) SizedBox(width: w, child: c)],
        );
      },
    );
  }
}

/// A selectable table cell: icon and label, highlighted when chosen.
class _FilterCell extends StatelessWidget {
  const _FilterCell({
    required this.leading,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget leading;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 10),
                leading,
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w800 : null,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_rounded, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
