import 'package:video_player/video_player.dart';

/// Whether this platform can keep videos for offline viewing.
const offlineSupported = false;

Future<String?> localVideoPath(String lessonId) async => null;

Future<void> downloadVideo(
  String lessonId,
  String url,
  void Function(double progress) onProgress,
) => throw UnsupportedError('Downloads are only in the mobile app');

Future<void> deleteVideo(String lessonId) async {}

VideoPlayerController fileVideoController(String path) =>
    throw UnsupportedError('Downloads are only in the mobile app');
