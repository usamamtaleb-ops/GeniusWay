import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({
    required this.course,
    required this.lesson,
    required this.enrolled,
    super.key,
  });

  final Course course;
  final Lesson lesson;
  final bool enrolled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider)!;
    final enrollment = (ref.watch(myEnrollmentsProvider).value ?? const [])
        .where((e) => e.courseId == course.id)
        .firstOrNull;
    final done = enrollment?.completedLessons.contains(lesson.id) ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: ListView(
        children: [
          MaxWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (lesson.isLive)
                  _LivePanel(course: course, lesson: lesson)
                else
                  _VideoPanel(url: lesson.videoUrl),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: t.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(course.title, style: t.bodyMedium),
                      if (lesson.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(lesson.description, style: t.bodyLarge),
                      ],
                      const SizedBox(height: 24),
                      if (enrolled)
                        done
                            ? OutlinedButton.icon(
                                icon: const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                label: Text(l.completed),
                                onPressed: () =>
                                    _setDone(context, ref, user, false),
                              )
                            : FilledButton.icon(
                                icon: const Icon(Icons.check),
                                label: Text(l.markComplete),
                                onPressed: () =>
                                    _setDone(context, ref, user, true),
                              ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setDone(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
    bool done,
  ) async {
    await runGuarded(
      context,
      () => ref
          .read(backendProvider)
          .setLessonDone(user.id, course.id, lesson.id, done: done),
    );
    ref.invalidate(myEnrollmentsProvider);
  }
}

/// Plays YouTube links inline; other links (Vimeo, Drive…) open externally.
class _VideoPanel extends StatefulWidget {
  const _VideoPanel({required this.url});

  final String url;

  @override
  State<_VideoPanel> createState() => _VideoPanelState();
}

class _VideoPanelState extends State<_VideoPanel> {
  YoutubePlayerController? _yt;

  @override
  void initState() {
    super.initState();
    final id = youTubeId(widget.url);
    if (id != null) {
      _yt = YoutubePlayerController.fromVideoId(
        videoId: id,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _yt?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final yt = _yt;
    if (yt != null) return YoutubePlayer(controller: yt);
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Center(
          child: widget.url.isEmpty
              ? Text(l.videoUnavailable)
              : FilledButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l.openVideo),
                  onPressed: () => openLink(context, widget.url),
                ),
        ),
      ),
    );
  }
}

class _LivePanel extends StatelessWidget {
  const _LivePanel({required this.course, required this.lesson});

  final Course course;
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final state = liveState(lesson);
    final (label, color) = switch (state) {
      LiveState.now => (l.liveNow, Colors.red),
      LiveState.ended => (l.liveEnded, Colors.grey),
      LiveState.upcoming => (
        l.liveUpcoming,
        Theme.of(context).colorScheme.primary,
      ),
    };
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Pill(label, color: color, icon: Icons.circle),
                const Spacer(),
                if (lesson.durationMin > 0) Text(l.minutes(lesson.durationMin)),
              ],
            ),
            const SizedBox(height: 12),
            if (lesson.liveAt != null)
              Text(
                l.startsAt(formatDateTime(context, lesson.liveAt!)),
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.video_call_rounded),
                label: Text(l.joinLive),
                onPressed: state == LiveState.ended
                    ? null
                    : () => openLink(context, lesson.joinUrl),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (state == LiveState.upcoming)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event_available_outlined),
                    label: Text(l.addToCalendar),
                    onPressed: () => openLink(
                      context,
                      googleCalendarUrl(lesson, course.title),
                    ),
                  ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.link),
                  label: Text(l.copyLink),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: lesson.joinUrl),
                    );
                    if (context.mounted) context.toast(l.linkCopied);
                  },
                ),
              ],
            ),
            if (lesson.meetingUrl.isEmpty) ...[
              const SizedBox(height: 12),
              Text(l.poweredByJitsi, style: t.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
