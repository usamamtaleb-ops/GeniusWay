import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../core/offline/downloads.dart';
import '../../core/offline/offline_files.dart';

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
    final user = ref.watch(currentUserProvider);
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
                  LessonVideo(lessonId: lesson.id, url: lesson.videoUrl),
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
                      if (offlineSupported &&
                          !lesson.isLive &&
                          (enrolled || lesson.freePreview) &&
                          isDownloadableVideo(lesson.videoUrl)) ...[
                        const SizedBox(height: 16),
                        _DownloadButton(course: course, lesson: lesson),
                      ],
                      const SizedBox(height: 24),
                      if (enrolled && user != null)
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

/// Plays a lesson video: the saved copy when there is one, direct video
/// files with the built-in player, YouTube inline, and other links (Vimeo,
/// Drive…) in the browser.
class LessonVideo extends StatefulWidget {
  const LessonVideo({required this.lessonId, required this.url, super.key});

  final String lessonId;
  final String url;

  @override
  State<LessonVideo> createState() => _LessonVideoState();
}

class _LessonVideoState extends State<LessonVideo> {
  YoutubePlayerController? _yt;
  VideoPlayerController? _video;
  bool _failed = false;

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
    unawaited(_openPlayer());
  }

  Future<void> _openPlayer() async {
    final bundled = widget.url.startsWith('assets/');
    final local = offlineSupported && !bundled
        ? await localVideoPath(widget.lessonId)
        : null;
    final VideoPlayerController? c;
    if (bundled) {
      c = VideoPlayerController.asset(widget.url);
    } else if (local != null) {
      c = fileVideoController(local);
    } else if (_yt == null && isDownloadableVideo(widget.url)) {
      c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    } else {
      c = null;
    }
    if (c == null || !mounted) return;
    try {
      await c.initialize();
    } on Object catch (e) {
      debugPrint('Video failed to open: $e');
      await c.dispose();
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (!mounted) {
      await c.dispose();
      return;
    }
    setState(() => _video = c);
  }

  @override
  void dispose() {
    _yt?.close();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final video = _video;
    if (video != null) return _FilePlayer(controller: video);
    final yt = _yt;
    if (yt != null) return YoutubePlayer(controller: yt);
    final scheme = Theme.of(context).colorScheme;
    final waiting =
        !_failed &&
        (isDownloadableVideo(widget.url) || widget.url.startsWith('assets/'));
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Center(
          child: waiting
              ? const CircularProgressIndicator()
              : widget.url.isEmpty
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

class _FilePlayer extends StatefulWidget {
  const _FilePlayer({required this.controller});

  final VideoPlayerController controller;

  @override
  State<_FilePlayer> createState() => _FilePlayerState();
}

class _FilePlayerState extends State<_FilePlayer> {
  static const _barHeight = 44.0;

  Future<void> _toggle() async {
    final c = widget.controller;
    c.value.isPlaying ? await c.pause() : await c.play();
  }

  String _time(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final l = context.l10n;
    final ratio = c.value.aspectRatio == 0 ? 16 / 9 : c.value.aspectRatio;
    // The controls sit under the picture, not on it: in browsers the
    // video element takes the clicks made on top of it.
    return LayoutBuilder(
      builder: (context, box) {
        var width = box.maxWidth;
        if (box.maxHeight.isFinite) {
          final fit = (box.maxHeight - _barHeight) * ratio;
          if (fit < width) width = fit;
        }
        return Center(
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: width / ratio,
                  child: GestureDetector(onTap: _toggle, child: VideoPlayer(c)),
                ),
                ColoredBox(
                  color: Colors.black87,
                  child: SizedBox(
                    height: _barHeight,
                    child: ValueListenableBuilder(
                      valueListenable: c,
                      builder: (context, value, _) => Row(
                        children: [
                          IconButton(
                            tooltip: value.isPlaying
                                ? l.pauseVideo
                                : l.playVideo,
                            color: Colors.white,
                            onPressed: _toggle,
                            icon: Icon(
                              value.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                          ),
                          Expanded(
                            child: VideoProgressIndicator(
                              c,
                              allowScrubbing: true,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '${_time(value.position)} / '
                              '${_time(value.duration)}',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Saves the lesson's video on the phone, or removes the saved copy.
class _DownloadButton extends ConsumerStatefulWidget {
  const _DownloadButton({required this.course, required this.lesson});

  final Course course;
  final Lesson lesson;

  @override
  ConsumerState<_DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends ConsumerState<_DownloadButton> {
  double? _progress;

  Future<void> _download() async {
    setState(() => _progress = 0);
    final ok = await runGuarded(
      context,
      () => ref
          .read(downloadsProvider.notifier)
          .download(
            widget.course,
            widget.lesson,
            (p) => mounted ? setState(() => _progress = p) : null,
          ),
    );
    if (!mounted) return;
    setState(() => _progress = null);
    if (ok) context.toast(context.l10n.savedForOffline);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final saved = (ref.watch(downloadsProvider).value ?? const []).any(
      (d) => d.lessonId == widget.lesson.id,
    );
    final progress = _progress;
    if (progress != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: progress == 0 ? null : progress),
          const SizedBox(height: 6),
          Text(l.downloading((progress * 100).round())),
        ],
      );
    }
    return saved
        ? OutlinedButton.icon(
            icon: const Icon(Icons.download_done_rounded, color: Colors.green),
            label: Text(l.removeDownload),
            onPressed: () => runGuarded(
              context,
              () =>
                  ref.read(downloadsProvider.notifier).remove(widget.lesson.id),
            ),
          )
        : OutlinedButton.icon(
            icon: const Icon(Icons.download_rounded),
            label: Text(l.downloadForOffline),
            onPressed: _download,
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
