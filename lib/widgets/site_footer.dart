import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import 'common.dart';

String pageTitle(AppLocalizations l, String key) => switch (key) {
  'about' => l.pageAbout,
  'help' => l.pageHelp,
  'contact' => l.pageContact,
  'privacy' => l.pagePrivacy,
  _ => l.pageTerms,
};

IconData pageIcon(String key) => switch (key) {
  'about' => Icons.info_outline,
  'help' => Icons.help_outline,
  'contact' => Icons.mail_outline,
  'privacy' => Icons.privacy_tip_outlined,
  _ => Icons.gavel_outlined,
};

String socialLabel(AppLocalizations l, String key) => switch (key) {
  'facebook' => 'Facebook',
  'instagram' => 'Instagram',
  'youtube' => 'YouTube',
  'tiktok' => 'TikTok',
  'linkedin' => 'LinkedIn',
  'x' => 'X',
  'telegram' => 'Telegram',
  'whatsapp' => 'WhatsApp',
  _ => l.email,
};

IconData _socialIcon(String key) => switch (key) {
  'youtube' => Icons.play_circle_outline,
  'telegram' || 'whatsapp' => Icons.chat_bubble_outline,
  'email' => Icons.alternate_email,
  _ => Icons.public,
};

/// Turns what the admin typed into an address to open.
String socialUrl(String key, String value) {
  final v = value.trim();
  if (key == 'email') return 'mailto:$v';
  if (key == 'whatsapp' && !v.startsWith('http')) {
    return 'https://wa.me/${v.replaceAll(RegExp(r'[^0-9]'), '')}';
  }
  return v.startsWith('http') ? v : 'https://$v';
}

/// Links to the info pages that have text, plus social links. Shows
/// nothing for parts the admin hasn't filled in.
class SiteFooter extends ConsumerWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final site = ref.watch(siteContentProvider).value;
    if (site == null) return const SizedBox.shrink();
    final pages = [
      for (final k in SiteContent.pageKeys)
        if (site.page(k).isNotEmpty) k,
    ];
    final socials = [
      for (final k in SiteContent.socialKeys)
        if (site.social(k).isNotEmpty) k,
    ];
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Brand.gray);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        children: [
          const Divider(),
          const AppDownloadButtons(),
          if (pages.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final k in pages)
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SitePageScreen(pageKey: k),
                      ),
                    ),
                    child: Text(pageTitle(l, k)),
                  ),
              ],
            ),
          if (socials.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in socials)
                  ActionChip(
                    avatar: Icon(_socialIcon(k), size: 18),
                    label: Text(socialLabel(l, k)),
                    onPressed: () =>
                        openLink(context, socialUrl(k, site.social(k))),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text('© ${DateTime.now().year} GeniusWay', style: muted),
        ],
      ),
    );
  }
}

/// One info page (About, Help…), with social links on the Contact page.
class SitePageScreen extends ConsumerWidget {
  const SitePageScreen({required this.pageKey, super.key});

  final String pageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final site = ref.watch(siteContentProvider);
    return Scaffold(
      appBar: AppBar(title: Text(pageTitle(l, pageKey))),
      body: AsyncBody(
        value: site,
        onRetry: () => ref.invalidate(siteContentProvider),
        builder: (s) {
          final text = s.page(pageKey);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              MaxWidth(
                width: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SelectableText(
                      text.isEmpty ? l.notWrittenYet : text,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(height: 1.7),
                    ),
                    if (pageKey == 'contact') ...[
                      const SizedBox(height: 16),
                      for (final k in SiteContent.socialKeys)
                        if (s.social(k).isNotEmpty)
                          ListTile(
                            leading: Icon(_socialIcon(k)),
                            title: Text(socialLabel(l, k)),
                            subtitle: Text(
                              s.social(k),
                              textDirection: TextDirection.ltr,
                            ),
                            onTap: () =>
                                openLink(context, socialUrl(k, s.social(k))),
                          ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Awards and recognition, shown on the home page once the admin adds any.
class AchievementsSection extends ConsumerWidget {
  const AchievementsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final items =
        ref.watch(siteContentProvider).value?.achievements ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            l.achievementsTitle,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final a = items[i];
              return SizedBox(
                width: 260,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Brand.star.withValues(alpha: 0.18),
                          foregroundImage: a.imageUrl.startsWith('https://')
                              ? NetworkImage(a.imageUrl)
                              : null,
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: Brand.star,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: t.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (a.year.isNotEmpty)
                                Text(a.year, style: t.labelMedium),
                              if (a.description.isNotEmpty)
                                Text(
                                  a.description,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

String appLabel(AppLocalizations l, String key) =>
    key == 'ios' ? l.appIos : l.appAndroid;

/// "Get the app" buttons for Android and iOS, shown on the website only.
/// A button whose link is empty reads "coming soon".
class AppDownloadButtons extends ConsumerWidget {
  const AppDownloadButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kIsWeb) return const SizedBox.shrink();
    final l = context.l10n;
    final site = ref.watch(siteContentProvider).value ?? const SiteContent();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Text(
            l.getTheApp,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in SiteContent.appKeys)
                _AppButton(platform: k, url: site.app(k)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppButton extends StatelessWidget {
  const _AppButton({required this.platform, required this.url});

  final String platform;
  final String url;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ready = url.isNotEmpty;
    final icon = Icon(
      platform == 'ios' ? Icons.phone_iphone : Icons.phone_android,
    );
    final label = Text(
      ready
          ? appLabel(l, platform)
          : '${appLabel(l, platform)} · ${l.comingSoon}',
    );
    return ready
        ? FilledButton.icon(
            onPressed: () => openLink(context, url),
            icon: icon,
            label: label,
          )
        : OutlinedButton.icon(onPressed: null, icon: icon, label: label);
  }
}
