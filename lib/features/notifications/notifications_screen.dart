import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../courses/course_detail_screen.dart';

/// Bell with a count of unread notifications and upcoming live lessons.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(notificationBadgeProvider);
    return IconButton(
      tooltip: context.l10n.notificationsTitle,
      color: color,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// Live lessons coming up in my courses, then my stored notifications.
/// Opening it marks the stored ones as read.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _marked = false;

  Future<void> _markRead(List<AppNotification> items) async {
    if (_marked || items.every((n) => n.read)) return;
    _marked = true;
    try {
      await ref.read(backendProvider).markNotificationsRead(items);
    } on Object catch (e) {
      debugPrint('Marking notifications read failed: $e');
      return;
    }
    if (mounted) ref.invalidate(myNotificationsProvider);
  }

  Future<void> _refresh() async {
    _marked = false;
    ref
      ..invalidate(myNotificationsProvider)
      ..invalidate(liveLessonsProvider)
      ..invalidate(myEnrollmentsProvider);
    await ref.read(myNotificationsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final notes = ref.watch(myNotificationsProvider);
    final reminders = ref.watch(liveRemindersProvider).value ?? const [];
    final courses = {
      for (final c in ref.watch(publishedCoursesProvider).value ?? const [])
        c.id: c,
    };

    ref.listen(myNotificationsProvider, (_, next) {
      if (next case AsyncData(:final value)) unawaited(_markRead(value));
    });
    if (notes case AsyncData(:final value)) {
      // First build after the data is already cached.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_markRead(value)),
      );
    }

    void open(String courseId) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseDetailScreen(courseId: courseId),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: switch (notes) {
          AsyncError(:final error) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(myNotificationsProvider),
          ),
          AsyncData(value: final list) =>
            list.isEmpty && reminders.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 120),
                      const Icon(
                        Icons.notifications_off_outlined,
                        size: 56,
                        color: Brand.grayLight,
                      ),
                      const SizedBox(height: 12),
                      Text(l.noNotifications, textAlign: TextAlign.center),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      if (reminders.isNotEmpty)
                        _SectionTitle(l.upcomingLiveSection),
                      for (final lesson in reminders)
                        _ReminderTile(
                          lesson: lesson,
                          courseTitle: courses[lesson.courseId]?.title ?? '',
                          onTap: () => open(lesson.courseId),
                        ),
                      if (list.isNotEmpty && reminders.isNotEmpty)
                        _SectionTitle(l.earlierSection),
                      for (final n in list)
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Brand.purple.withValues(
                              alpha: 0.12,
                            ),
                            child: const Icon(
                              Icons.lock_open_rounded,
                              color: Brand.purple,
                            ),
                          ),
                          title: Text(
                            n.kind == NotificationKind.subscriptionActivated
                                ? l.subscriptionActivatedTitle
                                : l.courseActivatedTitle,
                            style: TextStyle(
                              fontWeight: n.read
                                  ? FontWeight.w500
                                  : FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(l.courseActivatedBody(n.courseTitle)),
                          trailing: n.createdAt == null
                              ? null
                              : Text(
                                  formatDateTime(context, n.createdAt!),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Brand.gray,
                                  ),
                                ),
                          onTap: n.kind == NotificationKind.courseActivated
                              ? () => open(n.courseId)
                              : null,
                        ),
                    ],
                  ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Brand.purple),
    ),
  );
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.lesson,
    required this.courseTitle,
    required this.onTap,
  });

  final Lesson lesson;
  final String courseTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = liveState(lesson) == LiveState.now;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: (now ? Colors.red : Brand.star).withValues(
          alpha: 0.15,
        ),
        child: Icon(
          Icons.videocam_rounded,
          color: now ? Colors.red : Brand.star,
        ),
      ),
      title: Text(
        now ? l.liveNowTitle : l.liveReminderTitle,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        [
          l.liveReminderBody(
            lesson.title,
            formatDateTime(context, lesson.liveAt!),
          ),
          if (courseTitle.isNotEmpty) courseTitle,
        ].join('\n'),
      ),
      isThreeLine: courseTitle.isNotEmpty,
      onTap: onTap,
    );
  }
}
