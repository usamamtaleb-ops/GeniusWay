import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../certificates/verify_screen.dart';
import '../registration/registrations_admin.dart';
import 'admin_people.dart';
import 'admin_sections.dart';
import 'site_admin.dart';

/// Admin: activate paid courses, payment settings, starter courses, and
/// trainer applications.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final trainers = ref.watch(allTrainersProvider);

    Future<void> setStatus(AppUser u, TrainerStatus s) async {
      await runGuarded(
        context,
        () => ref.read(backendProvider).setTrainerStatus(u.id, s),
      );
      ref.invalidate(allTrainersProvider);
    }

    Widget trainersSection() => AsyncBody(
      value: trainers,
      onRetry: () => ref.invalidate(allTrainersProvider),
      builder: (all) {
        final pending = all
            .where((u) => u.trainerStatus == TrainerStatus.pending)
            .toList();
        final others = all
            .where((u) => u.trainerStatus != TrainerStatus.pending)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminHeader(l.pendingTrainers),
            if (pending.isEmpty)
              ListTile(title: Text(l.noPending))
            else
              for (final u in pending)
                Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TrainerTile(user: u),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  setStatus(u, TrainerStatus.rejected),
                              child: Text(l.reject),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () =>
                                  setStatus(u, TrainerStatus.approved),
                              child: Text(l.approve),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            AdminHeader(l.allTrainersTitle),
            for (final u in others)
              _TrainerTile(
                user: u,
                trailing: PopupMenuButton<TrainerStatus>(
                  onSelected: (s) => setStatus(u, s),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: TrainerStatus.approved,
                      child: Text(l.approve),
                    ),
                    PopupMenuItem(
                      value: TrainerStatus.rejected,
                      child: Text(l.reject),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );

    Future<void> refresh() async {
      ref
        ..invalidate(allCoursesProvider)
        ..invalidate(pendingPaymentsProvider)
        ..invalidate(paymentSettingsProvider)
        ..invalidate(plansProvider)
        ..invalidate(siteContentProvider)
        ..invalidate(trainerProfilesProvider)
        ..invalidate(allTrainersProvider)
        ..invalidate(allUsersProvider)
        ..invalidate(allCertificatesProvider)
        ..invalidate(registrationsProvider);
      await ref.read(allUsersProvider.future);
    }

    Widget page(List<Widget> children) => RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        children: [
          MaxWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...children, const SizedBox(height: 32)],
            ),
          ),
        ],
      ),
    );

    void verify(String number) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => VerifyCertificateScreen(
          number: number,
          onOpenApp: () => Navigator.of(ctx).pop(),
        ),
      ),
    );

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.navAdmin),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(
                icon: const Icon(Icons.dashboard_outlined),
                text: l.adminTabOverview,
              ),
              Tab(
                icon: const _RegistrationsTabIcon(),
                text: l.adminTabRegistrations,
              ),
              Tab(
                icon: const Icon(Icons.school_outlined),
                text: l.adminTabCourses,
              ),
              Tab(
                icon: const Icon(Icons.people_outline),
                text: l.adminTabUsers,
              ),
              Tab(
                icon: const Icon(Icons.workspace_premium_outlined),
                text: l.adminTabCertificates,
              ),
              Tab(
                icon: const Icon(Icons.settings_outlined),
                text: l.adminTabSettings,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            page([const AdminOverview(), const PaymentRequestsSection()]),
            page([const RegistrationsAdminCard()]),
            page([const AdminCoursesCard(), const StarterCoursesCard()]),
            page([
              const AdminsCard(),
              const AllUsersCard(),
              trainersSection(),
              const DemoTraineeCard(),
            ]),
            page([CertificatesAdminCard(onVerify: verify)]),
            page([
              const PaymentSettingsCard(),
              const PlansCard(),
              const SiteContentCard(),
              const TrainerProfilesCard(),
            ]),
          ],
        ),
      ),
    );
  }
}

/// Registrations tab icon with the number received so far.
class _RegistrationsTabIcon extends ConsumerWidget {
  const _RegistrationsTabIcon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(registrationsProvider).value?.length ?? 0;
    return Badge(
      isLabelVisible: n > 0,
      label: Text('$n'),
      child: const Icon(Icons.how_to_reg_outlined),
    );
  }
}

class _TrainerTile extends StatelessWidget {
  const _TrainerTile({required this.user, this.trailing});

  final AppUser user;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (label, color) = switch (user.trainerStatus) {
      TrainerStatus.approved => (l.approved, Colors.green),
      TrainerStatus.rejected => (l.rejected, Colors.red),
      _ => (l.pendingApproval, Colors.orange),
    };
    return ListTile(
      leading: CircleAvatar(
        child: Text(user.name.isEmpty ? '?' : user.name.characters.first),
      ),
      title: Text(user.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user.email),
          if (user.specialty.isNotEmpty) Text(user.specialty),
          const SizedBox(height: 4),
          Pill(label, color: color),
        ],
      ),
      trailing: trailing,
    );
  }
}
