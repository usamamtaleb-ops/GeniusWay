import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import 'course_detail_screen.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String _query = '';
  String? _category;
  String? _software;

  bool _matches(Course c) {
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
                      Text(
                        l.welcomeUser(user?.name ?? ''),
                        style: t.titleMedium?.copyWith(color: Colors.white70),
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
    final t = Theme.of(context).textTheme;

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

    Widget row(List<Widget> chips) => SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => chips[i],
      ),
    );

    return [
      // Engineering software first: the platform's main focus.
      SliverToBoxAdapter(child: header(l.engineeringSoftware)),
      SliverToBoxAdapter(
        child: row([
          for (final sw in TrainingCategory.engineeringSoftware)
            FilterChip(
              avatar: const Icon(Icons.terminal_rounded, size: 16),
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
            selected: _category == null && _software == null,
            onSelected: (_) => setState(() {
              _category = null;
              _software = null;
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
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }
}
