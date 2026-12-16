import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/offline/offline_files.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../downloads/downloads_screen.dart';
import '../payments/payment_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final user = ref.watch(currentUserProvider)!;
    final locale = ref.watch(localeProvider);
    final attempts = ref.watch(myAttemptsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.navProfile)),
      body: ListView(
        children: [
          MaxWidth(
            width: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Brand.purple,
                    child: Text(
                      user.name.isEmpty ? '?' : user.name.characters.first,
                      style: t.headlineMedium?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(user.email, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    Pill(roleLabel(context, user)),
                    if (user.trainerStatus == TrainerStatus.pending)
                      Pill(l.pendingApproval, color: Colors.orange),
                    if (user.specialty.isNotEmpty)
                      Pill(user.specialty, color: Brand.gray),
                  ],
                ),
                if (user.bio.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(user.bio, textAlign: TextAlign.center),
                  ),
                const SizedBox(height: 8),
                const Divider(),
                const _SubscriptionTile(),
                if (offlineSupported)
                  ListTile(
                    leading: const Icon(Icons.download_for_offline_outlined),
                    title: Text(l.downloadsTitle),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DownloadsScreen(),
                      ),
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l.editProfile),
                  onTap: () => _editProfile(context, ref, user),
                ),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(l.language),
                  trailing: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('ع')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {locale.languageCode},
                    onSelectionChanged: (s) =>
                        ref.read(localeProvider.notifier).set(Locale(s.first)),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l.about),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'GeniusWay',
                    applicationVersion: '1.0.0',
                    applicationIcon: const BrandLogo(size: 48, full: false),
                    applicationLegalese: l.tagline,
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(l.signOut),
                  onTap: () => ref.read(backendProvider).signOut(),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    l.myResults,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                switch (attempts) {
                  AsyncData(value: final list) when list.isEmpty => ListTile(
                    title: Text(l.noResults),
                  ),
                  AsyncData(value: final list) => Column(
                    children: [
                      for (final a in list)
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: a.percent >= 60
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.red.withValues(alpha: 0.15),
                            child: Text('${a.percent}%', style: t.labelSmall),
                          ),
                          title: Text('${a.score}/${a.total}'),
                          subtitle: a.at == null
                              ? null
                              : Text(formatDateTime(context, a.at!)),
                        ),
                    ],
                  ),
                  _ => const Padding(
                    padding: EdgeInsets.all(16),
                    child: LoadingView(),
                  ),
                },
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
  ) async {
    final l = context.l10n;
    final name = TextEditingController(text: user.name);
    final bio = TextEditingController(text: user.bio);
    final specialty = TextEditingController(text: user.specialty);
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.editProfile),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: l.fullName),
              ),
              const SizedBox(height: 12),
              if (user.role != UserRole.student) ...[
                TextField(
                  controller: specialty,
                  decoration: InputDecoration(labelText: l.specialty),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: bio,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.bio),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (save == true && context.mounted && name.text.trim().isNotEmpty) {
      final ok = await runGuarded(
        context,
        () => ref
            .read(backendProvider)
            .updateProfile(
              user.copyWith(
                name: name.text.trim(),
                bio: bio.text.trim(),
                specialty: specialty.text.trim(),
              ),
            ),
      );
      if (ok && context.mounted) context.toast(l.saved);
    }
    name.dispose();
    bio.dispose();
    specialty.dispose();
  }
}

/// All-access subscription status, with a button to subscribe or renew.
class _SubscriptionTile extends ConsumerWidget {
  const _SubscriptionTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final sub = ref.watch(mySubscriptionProvider).value;
    final active = sub?.isActive() ?? false;
    return ListTile(
      leading: Icon(
        Icons.workspace_premium_rounded,
        color: active ? Brand.star : null,
      ),
      title: Text(
        active ? l.subscriptionActive(sub!.planName) : l.allAccessTitle,
      ),
      subtitle: Text(
        sub == null
            ? l.noSubscription
            : active
            ? l.subscriptionUntil(formatDate(context, sub.expiresAt))
            : l.subscriptionEnded(formatDate(context, sub.expiresAt)),
      ),
      trailing: TextButton(
        onPressed: () => showSubscriptionSheet(context),
        child: Text(active ? l.renewSubscription : l.subscribe),
      ),
    );
  }
}
