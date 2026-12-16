import '../models/models.dart';
import 'utils.dart';

/// How far ahead a live lesson shows up as a reminder.
const reminderWindow = Duration(hours: 24);

/// Live lessons of the trainee's courses that start within [reminderWindow]
/// or are on now, soonest first.
List<Lesson> liveReminders(
  List<Lesson> liveLessons,
  Set<String> enrolledCourseIds, [
  DateTime? now,
]) {
  final t = now ?? DateTime.now();
  return liveLessons.where((l) {
    final start = l.liveAt;
    if (start == null || !enrolledCourseIds.contains(l.courseId)) return false;
    return switch (liveState(l, t)) {
      LiveState.now => true,
      LiveState.ended => false,
      LiveState.upcoming => start.isBefore(t.add(reminderWindow)),
    };
  }).toList()..sort((a, b) => a.liveAt!.compareTo(b.liveAt!));
}
