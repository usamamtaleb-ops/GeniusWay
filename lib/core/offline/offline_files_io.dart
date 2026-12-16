import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

/// Whether this platform can keep videos for offline viewing.
const offlineSupported = true;

Future<File> _fileFor(String lessonId) async {
  final dir = await getApplicationSupportDirectory();
  final safe = lessonId.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
  return File('${dir.path}/videos/$safe.video');
}

/// The saved file for a lesson, or null when it hasn't been downloaded.
Future<String?> localVideoPath(String lessonId) async {
  final f = await _fileFor(lessonId);
  return f.existsSync() ? f.path : null;
}

/// Streams the video to a temporary file, then moves it into place, so a
/// broken download never leaves a half file that looks complete.
Future<void> downloadVideo(
  String lessonId,
  String url,
  void Function(double progress) onProgress,
) async {
  final target = await _fileFor(lessonId);
  await target.parent.create(recursive: true);
  final part = File('${target.path}.part');
  final client = http.Client();
  try {
    final res = await client.send(http.Request('GET', Uri.parse(url)));
    if (res.statusCode != 200) {
      throw HttpException('HTTP ${res.statusCode}', uri: Uri.parse(url));
    }
    final total = res.contentLength ?? 0;
    var got = 0;
    final sink = part.openWrite();
    try {
      await for (final chunk in res.stream) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) onProgress(got / total);
      }
    } finally {
      await sink.close();
    }
    await part.rename(target.path);
  } on Object {
    if (part.existsSync()) await part.delete();
    rethrow;
  } finally {
    client.close();
  }
}

Future<void> deleteVideo(String lessonId) async {
  final f = await _fileFor(lessonId);
  if (f.existsSync()) await f.delete();
}

VideoPlayerController fileVideoController(String path) =>
    VideoPlayerController.file(File(path));
