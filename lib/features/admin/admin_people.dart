import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/owner.dart';
import '../../core/utils.dart';
import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import 'admin_sections.dart';

/// Whether [u] is the site owner, who is always an admin.
bool _isOwner(AppUser u) => isOwnerAccount(u.email, verified: true);

/// Headline numbers for the admin overview.
class AdminOverview extends ConsumerWidget {
  const AdminOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final users = ref.watch(allUsersProvider).value ?? const <AppUser>[];
    final courses = ref.watch(allCoursesProvider).value ?? const <Course>[];
    final certs =
        ref.watch(allCertificatesProvider).value ?? const <CertificateRecord>[];
    final payments =
        ref.watch(pendingPaymentsProvider).value ?? const <PaymentRequest>[];
    int count(UserRole r) => users.where((u) => u.role == r).length;

    final stats = [
      (Icons.school_outlined, l.statCourses, courses.length),
      (Icons.public, l.statPublished, courses.where((c) => c.published).length),
      (Icons.people_outline, l.statTrainees, count(UserRole.student)),
      (Icons.co_present_outlined, l.statTrainers, count(UserRole.trainer)),
      (
        Icons.admin_panel_settings_outlined,
        l.statAdmins,
        count(UserRole.admin),
      ),
      (Icons.workspace_premium_outlined, l.statCertificates, certs.length),
      (Icons.hourglass_top_rounded, l.statPendingPayments, payments.length),
    ];
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final (icon, label, value) in stats)
            SizedBox(
              width: 160,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: scheme.primary),
                      const SizedBox(height: 8),
                      Text(
                        '$value',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(label, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Admins of the platform: add one by Google email, or remove one.
class AdminsCard extends ConsumerStatefulWidget {
  const AdminsCard({super.key});

  @override
  ConsumerState<AdminsCard> createState() => _AdminsCardState();
}

class _AdminsCardState extends ConsumerState<AdminsCard> {
  final _email = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l = context.l10n;
    final mail = _email.text.trim().toLowerCase();
    if (mail.isEmpty) return;
    setState(() => _busy = true);
    AppUser? found;
    final ok = await runGuarded(context, () async {
      final users = await ref.read(backendProvider).allUsers();
      for (final u in users) {
        if (u.email.trim().toLowerCase() == mail) found = u;
      }
      final f = found;
      if (f != null && f.role != UserRole.admin) {
        await ref.read(backendProvider).setUserRole(f.id, UserRole.admin);
      }
    });
    ref.invalidate(allUsersProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    final f = found;
    if (f == null) {
      context.toast(l.adminNotFound);
    } else {
      _email.clear();
      context.toast(l.adminAdded(f.name.isEmpty ? f.email : f.name));
    }
  }

  Future<void> _remove(AppUser u) async {
    final l = context.l10n;
    final name = u.name.isEmpty ? u.email : u.name;
    if (!await confirmDialog(context, l.confirmRemoveAdmin(name))) return;
    if (!mounted) return;
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).setUserRole(u.id, UserRole.student),
    );
    ref.invalidate(allUsersProvider);
    if (ok && mounted) context.toast(l.roleChanged);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = ref.watch(currentUserProvider);
    final admins = (ref.watch(allUsersProvider).value ?? const <AppUser>[])
        .where((u) => u.role == UserRole.admin)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.adminsTitle),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final u in admins)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.admin_panel_settings),
                    title: Text(u.name.isEmpty ? u.email : u.name),
                    subtitle: Text(u.email),
                    trailing: _isOwner(u)
                        ? Pill(l.ownerBadge, color: Colors.purple)
                        : u.id == me?.id
                        ? Pill(l.youBadge, color: Colors.blue)
                        : IconButton(
                            tooltip: l.removeAdmin,
                            onPressed: () => _remove(u),
                            icon: const Icon(Icons.person_remove_outlined),
                          ),
                  ),
                const Divider(),
                Text(l.adminsHint),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: l.adminEmailLabel,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _busy ? null : _add,
                      icon: const Icon(Icons.person_add_alt_1),
                      label: Text(l.addAdmin),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Every account with a search box and a role menu.
class AllUsersCard extends ConsumerStatefulWidget {
  const AllUsersCard({super.key});

  @override
  ConsumerState<AllUsersCard> createState() => _AllUsersCardState();
}

class _AllUsersCardState extends ConsumerState<AllUsersCard> {
  var _query = '';

  Future<void> _setRole(AppUser u, UserRole role) async {
    final l = context.l10n;
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).setUserRole(u.id, role),
    );
    ref
      ..invalidate(allUsersProvider)
      ..invalidate(allTrainersProvider);
    if (ok && mounted) context.toast(l.roleChanged);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = ref.watch(currentUserProvider);
    final users = ref.watch(allUsersProvider);
    final q = _query.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.usersTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.searchUsers,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        const SizedBox(height: 8),
        switch (users) {
          AsyncData(:final value) => () {
            final list = value
                .where(
                  (u) =>
                      q.isEmpty ||
                      u.name.toLowerCase().contains(q) ||
                      u.email.toLowerCase().contains(q),
                )
                .toList();
            if (list.isEmpty) return ListTile(title: Text(l.noUsersFound));
            return Column(
              children: [
                for (final u in list)
                  ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        u.name.isEmpty ? '?' : u.name.characters.first,
                      ),
                    ),
                    title: Text(u.name.isEmpty ? u.email : u.name),
                    subtitle: Text(u.email),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => TraineeDetailSheet(user: u),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (u.id == demoTraineeId) ...[
                          Pill(l.demoBadge, color: Colors.orange),
                          const SizedBox(width: 4),
                        ],
                        Pill(
                          roleLabel(context, u),
                          color: switch (u.role) {
                            UserRole.admin => Colors.purple,
                            UserRole.trainer => Colors.teal,
                            UserRole.student => Colors.blueGrey,
                          },
                        ),
                        if (!_isOwner(u) && u.id != me?.id)
                          PopupMenuButton<UserRole>(
                            tooltip: l.changeRole,
                            onSelected: (r) => _setRole(u, r),
                            itemBuilder: (_) => [
                              for (final r in UserRole.values)
                                if (r != u.role)
                                  PopupMenuItem(
                                    value: r,
                                    child: Text(
                                      roleLabel(context, u.copyWith(role: r)),
                                    ),
                                  ),
                            ],
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
              ],
            );
          }(),
          AsyncError() => TextButton.icon(
            onPressed: () => ref.invalidate(allUsersProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l.retry),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }
}

/// Every certificate issued, with a link to its public check and a delete.
class CertificatesAdminCard extends ConsumerWidget {
  const CertificatesAdminCard({required this.onVerify, super.key});

  /// Opens the public verification page for a certificate number.
  final void Function(String number) onVerify;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final certs = ref.watch(allCertificatesProvider);

    Future<void> delete(CertificateRecord c) async {
      if (!await confirmDialog(context, l.confirmDelete)) return;
      if (!context.mounted) return;
      await runGuarded(
        context,
        () => ref.read(backendProvider).deleteCertificate(c.number),
      );
      ref.invalidate(allCertificatesProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.certificatesAdminTitle),
        switch (certs) {
          AsyncData(:final value) when value.isEmpty => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l.certificatesAdminEmpty),
          ),
          AsyncData(:final value) => Column(
            children: [
              for (final c in value)
                ListTile(
                  leading: const Icon(Icons.workspace_premium_outlined),
                  title: Text('${c.traineeName} · ${c.courseTitle}'),
                  subtitle: Text(
                    '${c.number} · ${formatDate(context, c.completedAt)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => onVerify(c.number),
                        child: Text(l.verifyCertificate),
                      ),
                      IconButton(
                        tooltip: l.delete,
                        onPressed: () => delete(c),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          AsyncError() => TextButton.icon(
            onPressed: () => ref.invalidate(allCertificatesProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l.retry),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }
}

/// Adds or removes the fictional demo trainee.
class DemoTraineeCard extends ConsumerStatefulWidget {
  const DemoTraineeCard({super.key});

  @override
  ConsumerState<DemoTraineeCard> createState() => _DemoTraineeCardState();
}

class _DemoTraineeCardState extends ConsumerState<DemoTraineeCard> {
  var _busy = false;

  Future<void> _run({required bool add}) async {
    final l = context.l10n;
    setState(() => _busy = true);
    final backend = ref.read(backendProvider);
    final ok = await runGuarded(
      context,
      add ? backend.createDemoTrainee : backend.deleteDemoTrainee,
    );
    ref
      ..invalidate(allUsersProvider)
      ..invalidate(allCertificatesProvider)
      ..invalidate(userEnrollmentsProvider(demoTraineeId));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) context.toast(add ? l.demoAdded : l.demoRemoved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final exists = (ref.watch(allUsersProvider).value ?? const <AppUser>[]).any(
      (u) => u.id == demoTraineeId,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.demoTraineeTitle),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.demoTraineeHint),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: exists
                      ? OutlinedButton.icon(
                          onPressed: _busy ? null : () => _run(add: false),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l.removeDemoTrainee),
                        )
                      : FilledButton.tonalIcon(
                          onPressed: _busy ? null : () => _run(add: true),
                          icon: const Icon(Icons.person_add_alt),
                          label: Text(l.addDemoTrainee),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A trainee's courses with progress, and their certificates.
class TraineeDetailSheet extends ConsumerWidget {
  const TraineeDetailSheet({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final enrollments = ref.watch(userEnrollmentsProvider(user.id));
    final courses = {
      for (final c in ref.watch(allCoursesProvider).value ?? const <Course>[])
        c.id: c,
    };
    final certs =
        (ref.watch(allCertificatesProvider).value ??
                const <CertificateRecord>[])
            .where((c) => c.userId == user.id)
            .toList();
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  user.name.isEmpty ? user.email : user.name,
                  style: text.titleLarge,
                ),
              ),
              if (user.id == demoTraineeId)
                Pill(l.demoBadge, color: Colors.orange),
            ],
          ),
          Text(user.email, style: text.bodySmall),
          const SizedBox(height: 16),
          Text(l.traineeCourses, style: text.titleMedium),
          switch (enrollments) {
            AsyncData(:final value) when value.isEmpty => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l.noEnrollments),
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final e in value)
                  _EnrollmentProgress(
                    enrollment: e,
                    title: courses[e.courseId]?.title ?? e.courseId,
                  ),
              ],
            ),
            AsyncError() => Text(l.errorGeneric),
            _ => const LinearProgressIndicator(),
          },
          const SizedBox(height: 16),
          Text(l.traineeCertificates, style: text.titleMedium),
          if (certs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l.certificatesAdminEmpty),
            )
          else
            for (final c in certs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(c.courseTitle),
                subtitle: Text(
                  '${c.number} · ${formatDate(context, c.completedAt)}',
                ),
              ),
        ],
      ),
    );
  }
}

class _EnrollmentProgress extends ConsumerWidget {
  const _EnrollmentProgress({required this.enrollment, required this.title});

  final Enrollment enrollment;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final total = ref.watch(lessonsProvider(enrollment.courseId)).value?.length;
    final done = enrollment.completedLessons.length;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: total == null
          ? const LinearProgressIndicator()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: total == 0 ? 0 : (done / total).clamp(0, 1),
                ),
                const SizedBox(height: 4),
                Text(l.lessonsProgress(done, total)),
              ],
            ),
    );
  }
}
