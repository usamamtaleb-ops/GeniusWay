import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/models.dart';
import 'offline_files.dart';

/// Video addresses the app can save: direct video files over https.
/// YouTube, Vimeo and Google Drive pages stream only and can't be saved.
bool isDownloadableVideo(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.scheme != 'https') return false;
  return RegExp(
    r'\.(mp4|m4v|mov|webm)$',
    caseSensitive: false,
  ).hasMatch(uri.path);
}

/// A lesson saved on this device.
class DownloadedLesson {
  const DownloadedLesson({
    required this.lessonId,
    required this.courseId,
    required this.title,
    required this.courseTitle,
  });

  factory DownloadedLesson.fromJson(Map<String, dynamic> m) => DownloadedLesson(
    lessonId: m['lessonId'] as String,
    courseId: (m['courseId'] as String?) ?? '',
    title: (m['title'] as String?) ?? '',
    courseTitle: (m['courseTitle'] as String?) ?? '',
  );

  final String lessonId;
  final String courseId;
  final String title;
  final String courseTitle;

  Map<String, dynamic> toJson() => {
    'lessonId': lessonId,
    'courseId': courseId,
    'title': title,
    'courseTitle': courseTitle,
  };
}

const _key = 'downloadedLessons';

/// Lessons saved on this device, newest first.
class DownloadsNotifier extends AsyncNotifier<List<DownloadedLesson>> {
  @override
  Future<List<DownloadedLesson>> build() async {
    if (!offlineSupported) return const [];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    final list = <DownloadedLesson>[];
    for (final r in raw) {
      final d = DownloadedLesson.fromJson(
        (jsonDecode(r) as Map).cast<String, dynamic>(),
      );
      // Drop entries whose file was removed by the system.
      if (await localVideoPath(d.lessonId) != null) list.add(d);
    }
    return list;
  }

  Future<void> _store(List<DownloadedLesson> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [
      for (final d in list) jsonEncode(d.toJson()),
    ]);
    state = AsyncData(list);
  }

  /// Saves [lesson]'s video. [onProgress] gets 0..1 when the size is known.
  Future<void> download(
    Course course,
    Lesson lesson,
    void Function(double) onProgress,
  ) async {
    await downloadVideo(lesson.id, lesson.videoUrl, onProgress);
    final current = [...await future]
      ..removeWhere((d) => d.lessonId == lesson.id);
    await _store([
      DownloadedLesson(
        lessonId: lesson.id,
        courseId: course.id,
        title: lesson.title,
        courseTitle: course.title,
      ),
      ...current,
    ]);
  }

  Future<void> remove(String lessonId) async {
    await deleteVideo(lessonId);
    final current = [...await future]
      ..removeWhere((d) => d.lessonId == lessonId);
    await _store(current);
  }
}

final downloadsProvider =
    AsyncNotifierProvider<DownloadsNotifier, List<DownloadedLesson>>(
      DownloadsNotifier.new,
    );
