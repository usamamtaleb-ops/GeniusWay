import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/offline/downloads.dart';
import '../../core/utils.dart';
import '../../widgets/common.dart';
import '../courses/lesson_screen.dart';

/// Lessons saved on this phone, playable without internet.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final downloads = ref.watch(downloadsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.downloadsTitle)),
      body: AsyncBody(
        value: downloads,
        onRetry: () => ref.invalidate(downloadsProvider),
        builder: (list) => list.isEmpty
            ? EmptyView(
                icon: Icons.download_for_offline_outlined,
                message: l.noDownloads,
              )
            : ListView(
                children: [
                  for (final d in list)
                    ListTile(
                      leading: const Icon(Icons.offline_pin_rounded),
                      title: Text(d.title),
                      subtitle: Text(d.courseTitle),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                            appBar: AppBar(title: Text(d.title)),
                            body: Center(
                              child: LessonVideo(lessonId: d.lessonId, url: ''),
                            ),
                          ),
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: l.removeDownload,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => runGuarded(
                          context,
                          () => ref
                              .read(downloadsProvider.notifier)
                              .remove(d.lessonId),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
