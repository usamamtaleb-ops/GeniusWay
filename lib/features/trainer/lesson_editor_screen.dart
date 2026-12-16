import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

class LessonEditorScreen extends ConsumerStatefulWidget {
  const LessonEditorScreen({
    required this.course,
    required this.nextOrder,
    this.lesson,
    super.key,
  });

  final Course course;
  final Lesson? lesson;
  final int nextOrder;

  @override
  ConsumerState<LessonEditorScreen> createState() => _LessonEditorScreenState();
}

class _LessonEditorScreenState extends ConsumerState<LessonEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.lesson?.title);
  late final _desc = TextEditingController(text: widget.lesson?.description);
  late final _video = TextEditingController(text: widget.lesson?.videoUrl);
  late final _meeting = TextEditingController(text: widget.lesson?.meetingUrl);
  late final _duration = TextEditingController(
    text: '${widget.lesson?.durationMin ?? 60}',
  );
  late final _order = TextEditingController(
    text: '${widget.lesson?.order ?? widget.nextOrder}',
  );
  late LessonType _type = widget.lesson?.type ?? LessonType.recorded;
  late DateTime? _liveAt = widget.lesson?.liveAt;
  late bool _freePreview = widget.lesson?.freePreview ?? false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_title, _desc, _video, _meeting, _duration, _order]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initial = _liveAt ?? now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    setState(() {
      _liveAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _invalidate() {
    ref
      ..invalidate(lessonsProvider(widget.course.id))
      ..invalidate(liveLessonsProvider);
  }

  Future<void> _save() async {
    final l = context.l10n;
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_type == LessonType.live && _liveAt == null) {
      context.toast(l.pickDateTime);
      return;
    }
    final lesson = Lesson(
      id: widget.lesson?.id ?? '',
      courseId: widget.course.id,
      trainerId: widget.course.trainerId,
      title: _title.text.trim(),
      description: _desc.text.trim(),
      type: _type,
      videoUrl: _type == LessonType.recorded ? _video.text.trim() : '',
      meetingUrl: _type == LessonType.live ? _meeting.text.trim() : '',
      liveAt: _type == LessonType.live ? _liveAt : null,
      durationMin: int.tryParse(_duration.text) ?? 0,
      order: int.tryParse(_order.text) ?? widget.nextOrder,
      freePreview: _freePreview,
    );
    setState(() => _busy = true);
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).saveLesson(lesson),
    );
    _invalidate();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (!await confirmDialog(context, context.l10n.confirmDelete) || !mounted) {
      return;
    }
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).deleteLesson(widget.lesson!.id),
    );
    _invalidate();
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l.requiredField : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson == null ? l.addLesson : l.editLesson),
        actions: [
          if (widget.lesson != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            MaxWidth(
              width: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<LessonType>(
                    segments: [
                      ButtonSegment(
                        value: LessonType.recorded,
                        icon: const Icon(Icons.play_circle_outline),
                        label: Text(l.recorded),
                      ),
                      ButtonSegment(
                        value: LessonType.live,
                        icon: const Icon(Icons.videocam_outlined),
                        label: Text(l.liveSession),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    decoration: InputDecoration(labelText: l.lessonTitle),
                    validator: required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _desc,
                    minLines: 2,
                    maxLines: 6,
                    decoration: InputDecoration(labelText: l.description),
                  ),
                  const SizedBox(height: 12),
                  if (_type == LessonType.recorded)
                    TextFormField(
                      controller: _video,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: l.videoUrl,
                        helperText: l.videoUrlHint,
                        prefixIcon: const Icon(Icons.link),
                      ),
                      validator: required,
                    )
                  else ...[
                    OutlinedButton.icon(
                      icon: const Icon(Icons.event),
                      label: Text(
                        _liveAt == null
                            ? l.pickDateTime
                            : formatDateTime(context, _liveAt!),
                      ),
                      onPressed: _pickDateTime,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _meeting,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: l.meetingUrl,
                        helperText: l.meetingUrlHint,
                        helperMaxLines: 2,
                        prefixIcon: const Icon(Icons.video_call_outlined),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _duration,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: l.durationMin),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _order,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: l.order),
                        ),
                      ),
                    ],
                  ),
                  if (widget.course.isPaid)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.lessonFreePreview),
                      subtitle: Text(l.lessonFreePreviewHint),
                      value: _freePreview,
                      onChanged: (v) => setState(() => _freePreview = v),
                    ),
                  const SizedBox(height: 24),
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
      ),
    );
  }
}
