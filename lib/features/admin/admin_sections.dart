import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../data/starter_catalog.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../trainer/course_editor_screen.dart';
import '../trainer/lesson_editor_screen.dart';
import '../trainers/trainer_profile_screen.dart';

/// Section title used across the admin tab.
class AdminHeader extends StatelessWidget {
  const AdminHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

/// Every course on the platform with a direct "Add lesson" button, so the
/// admin can add lessons to any course without hunting through the tabs.
class AdminCoursesCard extends ConsumerWidget {
  const AdminCoursesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final courses = ref.watch(allCoursesProvider);

    void editCourse([Course? c]) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CourseEditorScreen(course: c)),
    );

    Future<void> addLesson(Course c) async {
      var next = 1;
      final ok = await runGuarded(context, () async {
        final lessons = await ref.read(backendProvider).lessons(c.id);
        for (final x in lessons) {
          if (x.order >= next) next = x.order + 1;
        }
      });
      if (!ok || !context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LessonEditorScreen(course: c, nextOrder: next),
        ),
      );
      ref.invalidate(lessonsProvider(c.id));
    }

    Future<void> togglePublished(Course c) async {
      final ok = await runGuarded(
        context,
        () => ref
            .read(backendProvider)
            .saveCourse(c.copyWith(published: !c.published)),
      );
      ref
        ..invalidate(allCoursesProvider)
        ..invalidate(publishedCoursesProvider);
      if (ok && context.mounted) {
        context.toast(c.published ? l.courseHidden : l.coursePublished);
      }
    }

    Future<void> deleteCourse(Course c) async {
      if (!await confirmDialog(context, l.confirmDelete)) return;
      if (!context.mounted) return;
      await runGuarded(
        context,
        () => ref.read(backendProvider).deleteCourse(c.id),
      );
      ref
        ..invalidate(allCoursesProvider)
        ..invalidate(publishedCoursesProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.coursesAndLessons),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.coursesAndLessonsHint),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    onPressed: editCourse,
                    icon: const Icon(Icons.add),
                    label: Text(l.newCourse),
                  ),
                ),
                const SizedBox(height: 8),
                switch (courses) {
                  AsyncData(:final value) when value.isEmpty => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l.emptyTrainerCourses),
                  ),
                  AsyncData(:final value) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final c in value) ...[
                        const Divider(height: 16),
                        _AdminCourseRow(
                          course: c,
                          onEdit: () => editCourse(c),
                          onAddLesson: () => addLesson(c),
                          onTogglePublished: () => togglePublished(c),
                          onDelete: () => deleteCourse(c),
                        ),
                      ],
                    ],
                  ),
                  AsyncError() => TextButton.icon(
                    onPressed: () => ref.invalidate(allCoursesProvider),
                    icon: const Icon(Icons.refresh),
                    label: Text(l.retry),
                  ),
                  _ => const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminCourseRow extends StatelessWidget {
  const _AdminCourseRow({
    required this.course,
    required this.onEdit,
    required this.onAddLesson,
    required this.onTogglePublished,
    required this.onDelete,
  });

  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onAddLesson;
  final VoidCallback onTogglePublished;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (course.trainerName.isNotEmpty)
                    Text(
                      course.trainerName,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Pill(
              course.published ? l.published : l.draft,
              color: course.published ? Colors.green : Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: onAddLesson,
              icon: const Icon(Icons.playlist_add_rounded),
              label: Text(l.addLesson),
            ),
            OutlinedButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.video_library_outlined),
              label: Text(l.manageLessons),
            ),
            OutlinedButton.icon(
              onPressed: onTogglePublished,
              icon: Icon(
                course.published
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              label: Text(
                course.published ? l.unpublishCourse : l.publishCourse,
              ),
            ),
            IconButton(
              tooltip: l.delete,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ],
    );
  }
}

/// Paid-course activation requests waiting for the admin.
class PaymentRequestsSection extends ConsumerWidget {
  const PaymentRequestsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final requests = ref.watch(pendingPaymentsProvider);

    Future<void> decide(PaymentRequest r, {required bool approve}) async {
      final ok = await runGuarded(
        context,
        () => ref.read(backendProvider).decidePayment(r, approve: approve),
      );
      ref
        ..invalidate(pendingPaymentsProvider)
        ..invalidate(enrollmentCountProvider(r.courseId))
        ..invalidate(myNotificationsProvider);
      if (ok && approve && context.mounted) context.toast(l.paymentActivated);
    }

    String method(PaymentMethod m) => switch (m) {
      PaymentMethod.transfer => l.payByTransfer,
      PaymentMethod.sadad => l.payBySadad,
      PaymentMethod.mobicash => l.payByMobicash,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.paymentRequestsTitle),
        ...switch (requests) {
          AsyncData(value: final list) when list.isEmpty => [
            ListTile(title: Text(l.noPaymentRequests)),
          ],
          AsyncData(value: final list) => [
            for (final r in list)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            r.isSubscription
                                ? Icons.workspace_premium_outlined
                                : Icons.receipt_long_outlined,
                          ),
                        ),
                        title: Text(r.courseTitle),
                        subtitle: Text(
                          [
                            if (r.isSubscription)
                              '${l.allAccessTitle} · ${l.planMonths(r.months)}',
                            if (r.userName.isNotEmpty) r.userName,
                            r.userEmail,
                            '${l.priceLyd(r.amount)} · ${method(r.method)}',
                            if (r.reference.isNotEmpty)
                              '${l.paymentReference}: ${r.reference}',
                            if (r.createdAt != null)
                              formatDateTime(context, r.createdAt!),
                          ].join('\n'),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => decide(r, approve: false),
                            child: Text(l.reject),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed: () => decide(r, approve: true),
                            icon: const Icon(Icons.lock_open_rounded),
                            label: Text(l.activate),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
          AsyncError(:final error) => [
            ErrorView(
              error: error,
              onRetry: () => ref.invalidate(pendingPaymentsProvider),
            ),
          ],
          _ => [const LoadingView()],
        },
      ],
    );
  }
}

/// Transfer details and gateway links shown on the payment sheet.
class PaymentSettingsCard extends ConsumerStatefulWidget {
  const PaymentSettingsCard({super.key});

  @override
  ConsumerState<PaymentSettingsCard> createState() =>
      _PaymentSettingsCardState();
}

class _PaymentSettingsCardState extends ConsumerState<PaymentSettingsCard> {
  final _transfer = TextEditingController();
  final _sadad = TextEditingController();
  final _mobicash = TextEditingController();
  var _loaded = false;
  var _busy = false;

  @override
  void dispose() {
    _transfer.dispose();
    _sadad.dispose();
    _mobicash.dispose();
    super.dispose();
  }

  void _load(PaymentSettings s) {
    if (_loaded) return;
    _loaded = true;
    _transfer.text = s.transferInstructions;
    _sadad.text = s.sadadLink;
    _mobicash.text = s.mobicashLink;
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final ok = await runGuarded(
      context,
      () => ref
          .read(backendProvider)
          .savePaymentSettings(
            PaymentSettings(
              transferInstructions: _transfer.text.trim(),
              sadadLink: _sadad.text.trim(),
              mobicashLink: _mobicash.text.trim(),
            ),
          ),
    );
    ref.invalidate(paymentSettingsProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.toast(l.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = ref.watch(paymentSettingsProvider);
    if (settings case AsyncData(:final value)) _load(value);

    List<Widget> gateway(String name, TextEditingController link) => [
      const SizedBox(height: 12),
      TextField(
        controller: link,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          labelText: l.gatewayLinkLabel(name),
          helperText: l.gatewayHint,
          helperMaxLines: 3,
          hintText: 'https://',
          border: const OutlineInputBorder(),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.paymentSettingsTitle),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _transfer,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: l.transferInstructionsLabel,
                    hintText: l.transferInstructionsHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                ...gateway(l.payBySadad, _sadad),
                ...gateway(l.payByMobicash, _mobicash),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _busy || !_loaded ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l.save),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One-step seeding of GeniusWay's starter courses on the live platform.
class StarterCoursesCard extends ConsumerStatefulWidget {
  const StarterCoursesCard({super.key});

  @override
  ConsumerState<StarterCoursesCard> createState() => _StarterCoursesCardState();
}

class _StarterCoursesCardState extends ConsumerState<StarterCoursesCard> {
  var _busy = false;

  Future<void> _add() async {
    final l = context.l10n;
    final admin = ref.read(currentUserProvider)!;
    final backend = ref.read(backendProvider);
    var added = 0;
    setState(() => _busy = true);
    final ok = await runGuarded(context, () async {
      final existing = {
        for (final c in await backend.coursesByTrainer(admin.id)) c.title,
      };
      for (final c in starterCourses(trainerIdFor: (_) => admin.id)) {
        if (existing.contains(c.title)) continue;
        await backend.saveCourse(c.copyWith(id: ''));
        added++;
      }
    });
    ref
      ..invalidate(publishedCoursesProvider)
      ..invalidate(allCoursesProvider)
      ..invalidate(trainerCoursesProvider(admin.id));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.toast(l.starterCoursesAdded(added));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.starterCoursesTitle),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.starterCoursesBody),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : _add,
                  icon: const Icon(Icons.library_add_rounded),
                  label: Text(l.addStarterCourses),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Photo, specialty and bio of each trainer, shown on their public page.
class TrainerProfilesCard extends ConsumerWidget {
  const TrainerProfilesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final courses = ref.watch(publishedCoursesProvider).value ?? const [];
    final profiles = ref.watch(trainerProfilesProvider).value ?? const [];
    final names = {
      for (final c in courses)
        if (c.trainerName.isNotEmpty) c.trainerName,
      for (final p in profiles) p.name,
    }.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.trainerProfilesTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l.trainerProfilesHint),
        ),
        for (final name in names)
          ListTile(
            leading: TrainerAvatar(
              profile: ref.watch(trainerProfileProvider(name)),
            ),
            title: Text(name),
            subtitle: Text(
              ref.watch(trainerProfileProvider(name)).specialty,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => _TrainerProfileDialog(
                profile: ref.read(trainerProfileProvider(name)),
              ),
            ),
          ),
      ],
    );
  }
}

class _TrainerProfileDialog extends ConsumerStatefulWidget {
  const _TrainerProfileDialog({required this.profile});

  final TrainerProfile profile;

  @override
  ConsumerState<_TrainerProfileDialog> createState() =>
      _TrainerProfileDialogState();
}

class _TrainerProfileDialogState extends ConsumerState<_TrainerProfileDialog> {
  late final _specialty = TextEditingController(text: widget.profile.specialty);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _photo = TextEditingController(text: widget.profile.photoUrl);
  var _busy = false;

  @override
  void dispose() {
    _specialty.dispose();
    _bio.dispose();
    _photo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final ok = await runGuarded(
      context,
      () => ref
          .read(backendProvider)
          .saveTrainerProfile(
            TrainerProfile(
              name: widget.profile.name,
              specialty: _specialty.text.trim(),
              bio: _bio.text.trim(),
              photoUrl: _photo.text.trim(),
            ),
          ),
    );
    ref.invalidate(trainerProfilesProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l.saved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.profile.name),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _photo,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l.photoUrl,
                  helperText: l.photoUrlHint,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _specialty,
                decoration: InputDecoration(labelText: l.specialty),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _bio,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l.bio,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
      ],
    );
  }
}
