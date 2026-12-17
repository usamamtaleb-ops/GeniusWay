import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils.dart';
import '../data/providers.dart';
import '../features/courses/lesson_screen.dart';

/// A platform video slot set by the admin (see `SiteContent.videoKeys`):
/// `intro` on the home page, `free` on the free lessons page.
/// Shows nothing while no video is set.
class SiteVideo extends ConsumerWidget {
  const SiteVideo(this.slot, {this.showTitle = true, super.key});

  final String slot;
  final bool showTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(siteContentProvider).value?.video(slot) ?? '';
    if (url.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTitle) ...[
          Text(
            context.l10n.welcomeVideo,
            textAlign: TextAlign.center,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
        ],
        // Portrait clips stay a sensible size instead of filling the page.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 504),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LessonVideo(
                key: ValueKey(url),
                lessonId: 'site-$slot',
                url: url,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
