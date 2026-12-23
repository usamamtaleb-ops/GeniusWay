import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/update/app_update.dart';
import '../../core/reload/reload.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../admin/admin_screen.dart';
import '../courses/explore_screen.dart';
import '../courses/my_learning_screen.dart';
import '../live/live_screen.dart';
import '../profile/profile_screen.dart';
import '../trainer/trainer_dashboard.dart';

class _Tab {
  const _Tab(this.icon, this.selectedIcon, this.label, this.page);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget page;
}

/// Main navigation. Bottom bar on phones, side rail on tablets / web.
/// Tabs depend on the user's role.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  List<_Tab> _tabs(BuildContext context, AppUser user) {
    final l = context.l10n;
    return [
      _Tab(
        Icons.explore_outlined,
        Icons.explore,
        l.navExplore,
        const ExploreScreen(),
      ),
      _Tab(
        Icons.menu_book_outlined,
        Icons.menu_book,
        l.navMyLearning,
        const MyLearningScreen(),
      ),
      _Tab(
        Icons.videocam_outlined,
        Icons.videocam,
        l.navLive,
        const LiveScreen(),
      ),
      if (user.role != UserRole.student)
        _Tab(
          Icons.cast_for_education_outlined,
          Icons.cast_for_education,
          l.navDashboard,
          const TrainerDashboard(),
        ),
      if (user.isAdmin)
        _Tab(
          Icons.admin_panel_settings_outlined,
          Icons.admin_panel_settings,
          l.navAdmin,
          const AdminScreen(),
        ),
      _Tab(
        Icons.person_outline,
        Icons.person,
        l.navProfile,
        const ProfileScreen(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const Scaffold(body: LoadingView());
    final tabs = _tabs(context, user);
    final index = _index.clamp(0, tabs.length - 1);
    final wide = MediaQuery.sizeOf(context).width >= 840;

    final body = Column(
      children: [
        const RefreshBar(),
        Expanded(
          child: IndexedStack(
            index: index,
            children: [for (final t in tabs) t.page],
          ),
        ),
      ],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: BrandLogo(size: 56, full: false),
              ),
              destinations: [
                for (final t in tabs)
                  NavigationRailDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.selectedIcon),
                    label: Text(t.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selectedIcon),
              label: t.label,
            ),
        ],
      ),
    );
  }
}

/// A slim bar at the top with a "Refresh" link. It fetches everything again
/// from the server, and on the website also loads the newest version of the
/// site, so nobody has to reinstall or clear anything.
class RefreshBar extends ConsumerWidget {
  const RefreshBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton.icon(
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              onPressed: () async {
                refreshAllData(ref);
                if (reloadApp()) return;
                if (await checkForAppUpdate(context)) return;
                if (context.mounted) context.toast(l.refreshed);
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l.refresh),
            ),
          ),
        ),
      ),
    );
  }
}
