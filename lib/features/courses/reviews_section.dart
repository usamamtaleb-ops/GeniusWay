import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

/// Ratings and comments on the course page. Enrolled trainees can add or
/// change their own review; admins can remove any review.
class ReviewsSection extends ConsumerWidget {
  const ReviewsSection({
    required this.course,
    required this.enrolled,
    super.key,
  });

  final Course course;
  final bool enrolled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider)!;
    final reviews = ref.watch(reviewsProvider(course.id));
    final list = reviews.value ?? const <Review>[];
    final summary = RatingSummary.of(list);
    final mine = list.where((r) => r.userId == user.id).firstOrNull;

    Future<void> remove(Review r) async {
      await runGuarded(
        context,
        () => ref.read(backendProvider).deleteReview(r),
      );
      ref.invalidate(reviewsProvider(course.id));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.reviewsTitle,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          if (summary.count > 0)
            Row(
              children: [
                Text(
                  summary.average.toStringAsFixed(1),
                  style: t.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StarRow(summary.average, size: 20),
                    Text(l.reviewsCount(summary.count), style: t.bodySmall),
                  ],
                ),
              ],
            ),
          if (enrolled) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => _ReviewDialog(course: course, existing: mine),
              ),
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(mine == null ? l.rateCourse : l.editYourReview),
            ),
          ],
          if (reviews.hasValue && list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.noReviews, style: t.bodyMedium),
            ),
          for (final r in list)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Text(
                  r.userName.isEmpty ? '?' : r.userName.characters.first,
                ),
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      r.userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    label: l.starsOf5(r.stars),
                    child: ExcludeSemantics(
                      child: StarRow(r.stars.toDouble(), size: 15),
                    ),
                  ),
                ],
              ),
              subtitle: Text(
                [
                  if (r.comment.isNotEmpty) r.comment,
                  if (r.createdAt != null)
                    formatDateTime(context, r.createdAt!),
                ].join('\n'),
              ),
              trailing: r.userId == user.id || user.isAdmin
                  ? IconButton(
                      tooltip: l.delete,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => remove(r),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

class _ReviewDialog extends ConsumerStatefulWidget {
  const _ReviewDialog({required this.course, this.existing});

  final Course course;
  final Review? existing;

  @override
  ConsumerState<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends ConsumerState<_ReviewDialog> {
  late int _stars = widget.existing?.stars ?? 0;
  late final _comment = TextEditingController(text: widget.existing?.comment);
  var _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final user = ref.read(currentUserProvider)!;
    setState(() => _busy = true);
    final ok = await runGuarded(
      context,
      () => ref
          .read(backendProvider)
          .saveReview(
            Review(
              userId: user.id,
              courseId: widget.course.id,
              userName: user.name.isNotEmpty ? user.name : user.email,
              stars: _stars,
              comment: _comment.text.trim(),
            ),
          ),
    );
    ref.invalidate(reviewsProvider(widget.course.id));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l.reviewSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.existing == null ? l.rateCourse : l.editYourReview),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _stars == 0 ? l.pickStars : l.starsOf5(_stars),
              textAlign: TextAlign.center,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: l.starsOf5(i),
                    iconSize: 34,
                    onPressed: () => setState(() => _stars = i),
                    icon: Icon(
                      i <= _stars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: Brand.star,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _comment,
              minLines: 2,
              maxLines: 4,
              maxLength: Review.maxComment,
              decoration: InputDecoration(
                labelText: l.yourComment,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _busy || _stars == 0 ? null : _save,
          child: Text(l.save),
        ),
      ],
    );
  }
}
