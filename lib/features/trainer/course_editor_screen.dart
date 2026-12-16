import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/categories.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import 'lesson_editor_screen.dart';
import 'quiz_editor_screen.dart';

/// Create / edit a course with tabs for details, lessons, quizzes and results.
class CourseEditorScreen extends ConsumerStatefulWidget {
  const CourseEditorScreen({this.course, super.key});

  /// Null to create a new course.
  final Course? course;

  @override
  ConsumerState<CourseEditorScreen> createState() => _CourseEditorScreenState();
}

class _CourseEditorScreenState extends ConsumerState<CourseEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.course?.title);
  late final _desc = TextEditingController(text: widget.course?.description);
  late String _category = TrainingCategory.of(
    widget.course?.category ?? 'eng_cad',
  ).key;
  late String _software = widget.course?.software ?? '';
  late final _cover = TextEditingController(text: widget.course?.coverUrl);
  late final _price = TextEditingController(
    text: '${widget.course?.price ?? 0}',
  );
  late String _level = widget.course?.level ?? 'beginner';
  late String _language = widget.course?.language ?? 'ar';
  late bool _published = widget.course?.published ?? false;
  late String _id = widget.course?.id ?? '';
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _cover.dispose();
    _price.dispose();
    super.dispose();
  }

  Course _build(AppUser user) {
    final base =
        widget.course ??
        Course(
          id: '',
          title: '',
          description: '',
          trainerId: user.id,
          trainerName: user.name,
        );
    return base.copyWith(
      id: _id,
      title: _title.text.trim(),
      description: _desc.text.trim(),
      category: _category,
      software: _software,
      coverUrl: _cover.text.trim(),
      level: _level,
      language: _language,
      published: _published,
      price: (int.tryParse(_price.text.trim()) ?? 0).clamp(0, 100000),
    );
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final user = ref.read(currentUserProvider)!;
    setState(() => _busy = true);
    final ok = await runGuarded(context, () async {
      _id = await ref.read(backendProvider).saveCourse(_build(user));
    });
    _refresh();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.toast(context.l10n.saved);
  }

  void _refresh() {
    final user = ref.read(currentUserProvider)!;
    ref
      ..invalidate(trainerCoursesProvider(user.id))
      ..invalidate(allCoursesProvider)
      ..invalidate(publishedCoursesProvider)
      ..invalidate(courseProvider(_id));
  }

  Future<void> _delete() async {
    final l = context.l10n;
    if (!await confirmDialog(context, l.confirmDelete) || !mounted) return;
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).deleteCourse(_id),
    );
    _refresh();
    if (ok && mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final saved = _id.isNotEmpty;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(saved ? l.editCourse : l.newCourse),
          actions: [
            if (saved)
              IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l.aboutCourse),
              Tab(text: l.lessons),
              Tab(text: l.quizzes),
              Tab(text: l.results),
            ],
          ),
        ),
        body: TabBarView(
          physics: saved ? null : const NeverScrollableScrollPhysics(),
          children: [
            _detailsTab(context),
            if (saved)
              _LessonsTab(
                courseId: _id,
                course: _build(ref.read(currentUserProvider)!),
              )
            else
              const _SaveFirst(),
            if (saved) _QuizzesTab(courseId: _id) else const _SaveFirst(),
            if (saved) _ResultsTab(courseId: _id) else const _SaveFirst(),
          ],
        ),
      ),
    );
  }

  Widget _detailsTab(BuildContext context) {
    final l = context.l10n;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l.requiredField : null;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxWidth(
            width: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  decoration: InputDecoration(labelText: l.courseTitle),
                  validator: required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  minLines: 3,
                  maxLines: 8,
                  decoration: InputDecoration(labelText: l.description),
                  validator: required,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.category),
                  items: [
                    for (final c in TrainingCategory.all)
                      DropdownMenuItem(
                        value: c.key,
                        child: Row(
                          children: [
                            Icon(c.icon, color: c.color, size: 20),
                            const SizedBox(width: 8),
                            Flexible(child: Text(c.label(l))),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _category = v ?? _category;
                    if (!TrainingCategory.of(_category).software
                        .contains(_software)) {
                      _software = '';
                    }
                  }),
                ),
                if (TrainingCategory.of(_category).software.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    // Rebuild when the field changes so the value resets.
                    key: ValueKey(_category),
                    initialValue:
                        TrainingCategory.of(_category).software
                            .contains(_software)
                        ? _software
                        : '',
                    decoration: InputDecoration(labelText: l.software),
                    items: [
                      DropdownMenuItem(value: '', child: Text(l.noSoftware)),
                      for (final sw in TrainingCategory.of(_category).software)
                        DropdownMenuItem(value: sw, child: Text(sw)),
                    ],
                    onChanged: (v) => setState(() => _software = v ?? ''),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _level,
                        decoration: InputDecoration(labelText: l.level),
                        items: [
                          for (final v in const [
                            'beginner',
                            'intermediate',
                            'advanced',
                          ])
                            DropdownMenuItem(
                              value: v,
                              child: Text(levelLabel(context, v)),
                            ),
                        ],
                        onChanged: (v) => setState(() => _level = v ?? _level),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _language,
                        decoration: InputDecoration(
                          labelText: l.teachingLanguage,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'ar', child: Text('العربية')),
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(
                            value: 'fr',
                            child: Text('Français'),
                          ),
                          DropdownMenuItem(
                            value: 'other',
                            child: Text('Other'),
                          ),
                        ],
                        onChanged: (v) =>
                            setState(() => _language = v ?? _language),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cover,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(labelText: l.coverUrl),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l.coursePrice,
                    helperText: l.coursePriceHint,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.publishCourse),
                  value: _published,
                  onChanged: (v) => setState(() => _published = v),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l.save),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveFirst extends StatelessWidget {
  const _SaveFirst();

  @override
  Widget build(BuildContext context) => EmptyView(
    icon: Icons.save_outlined,
    message: context.l10n.saveCourseFirst,
  );
}

class _LessonsTab extends ConsumerWidget {
  const _LessonsTab({required this.courseId, required this.course});

  final String courseId;
  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lessons = ref.watch(lessonsProvider(courseId));
    void open(List<Lesson> list, [Lesson? lesson]) =>
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LessonEditorScreen(
              course: course,
              lesson: lesson,
              nextOrder: list.isEmpty ? 1 : list.last.order + 1,
            ),
          ),
        );
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addLesson',
        onPressed: () => open(lessons.value ?? const []),
        icon: const Icon(Icons.add),
        label: Text(l.addLesson),
      ),
      body: AsyncBody(
        value: lessons,
        onRetry: () => ref.invalidate(lessonsProvider(courseId)),
        builder: (list) => list.isEmpty
            ? EmptyView(
                icon: Icons.video_library_outlined,
                message: l.noLessons,
              )
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final x = list[i];
                  return MaxWidth(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          x.isLive
                              ? Icons.videocam_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      title: Text(x.title),
                      subtitle: Text(
                        x.isLive
                            ? '${l.liveSession} · ${x.liveAt == null ? '' : formatDateTime(context, x.liveAt!)}'
                            : l.recorded,
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => open(list, x),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _QuizzesTab extends ConsumerWidget {
  const _QuizzesTab({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final quizzes = ref.watch(quizzesProvider(courseId));
    void open([Quiz? q]) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizEditorScreen(courseId: courseId, quiz: q),
      ),
    );
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addQuiz',
        onPressed: open,
        icon: const Icon(Icons.add),
        label: Text(l.addQuiz),
      ),
      body: AsyncBody(
        value: quizzes,
        onRetry: () => ref.invalidate(quizzesProvider(courseId)),
        builder: (list) => list.isEmpty
            ? EmptyView(icon: Icons.quiz_outlined, message: l.noQuizzes)
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final q = list[i];
                  return MaxWidth(
                    child: ListTile(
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
                            ? q.externalUrl
                            : l.questionsCount(q.questions.length),
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => open(q),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ResultsTab extends ConsumerWidget {
  const _ResultsTab({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final count = ref.watch(enrollmentCountProvider(courseId)).value;
    final attempts = ref.watch(courseAttemptsProvider(courseId));
    final quizzes = {
      for (final q
          in ref.watch(quizzesProvider(courseId)).value ?? const <Quiz>[])
        q.id: q.title,
    };
    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(enrollmentCountProvider(courseId))
          ..invalidate(courseAttemptsProvider(courseId));
        await ref.read(courseAttemptsProvider(courseId).future);
      },
      child: ListView(
        children: [
          MaxWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  leading: const Icon(Icons.groups_outlined),
                  title: Text(
                    count == null ? '…' : l.studentsCount(count),
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const Divider(),
                switch (attempts) {
                  AsyncData(value: final list) when list.isEmpty => ListTile(
                    title: Text(l.noResults),
                  ),
                  AsyncData(value: final list) => Column(
                    children: [
                      for (final a in list)
                        ListTile(
                          leading: CircleAvatar(
                            child: Text('${a.percent}%', style: t.labelSmall),
                          ),
                          title: Text(a.userName),
                          subtitle: Text(
                            '${quizzes[a.quizId] ?? ''} · ${a.score}/${a.total}'
                            '${a.at == null ? '' : ' · ${formatDateTime(context, a.at!)}'}',
                          ),
                        ),
                    ],
                  ),
                  AsyncError(:final error) => ErrorView(
                    error: error,
                    onRetry: () =>
                        ref.invalidate(courseAttemptsProvider(courseId)),
                  ),
                  _ => const Padding(
                    padding: EdgeInsets.all(24),
                    child: LoadingView(),
                  ),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}
