import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/site_footer.dart';
import 'admin_sections.dart';

/// One field in [showFieldsDialog].
class FieldSpec {
  const FieldSpec(
    this.label, {
    this.initial = '',
    this.lines = 1,
    this.keyboard,
    this.hint,
  });

  final String label;
  final String initial;
  final int lines;
  final TextInputType? keyboard;
  final String? hint;
}

/// A dialog of text fields. Returns the trimmed values, or null on cancel.
Future<List<String>?> showFieldsDialog(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
}) => showDialog<List<String>>(
  context: context,
  builder: (_) => _FieldsDialog(title: title, fields: fields),
);

class _FieldsDialog extends StatefulWidget {
  const _FieldsDialog({required this.title, required this.fields});

  final String title;
  final List<FieldSpec> fields;

  @override
  State<_FieldsDialog> createState() => _FieldsDialogState();
}

class _FieldsDialogState extends State<_FieldsDialog> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.fields.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _controllers[i],
                    keyboardType: widget.fields[i].keyboard,
                    minLines: widget.fields[i].lines,
                    maxLines: widget.fields[i].lines == 1
                        ? 1
                        : widget.fields[i].lines + 8,
                    decoration: InputDecoration(
                      labelText: widget.fields[i].label,
                      helperText: widget.fields[i].hint,
                      helperMaxLines: 3,
                      border: const OutlineInputBorder(),
                    ),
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
        FilledButton(
          onPressed: () =>
              Navigator.of(context)
                  .pop([for (final c in _controllers) c.text.trim()]),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// All-access plans: name, months and price, all set by the admin.
class PlansCard extends ConsumerWidget {
  const PlansCard({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    SubscriptionPlan? plan,
  ]) async {
    final l = context.l10n;
    final v = await showFieldsDialog(
      context,
      title: plan == null ? l.addPlan : plan.name,
      fields: [
        FieldSpec(l.planName, initial: plan?.name ?? ''),
        FieldSpec(
          l.planDurationMonths,
          initial: plan == null ? '' : '${plan.months}',
          keyboard: TextInputType.number,
        ),
        FieldSpec(
          l.planPrice,
          initial: plan == null ? '' : '${plan.price}',
          keyboard: TextInputType.number,
        ),
      ],
    );
    if (v == null || !context.mounted) return;
    final months = int.tryParse(v[1]) ?? 0;
    final price = int.tryParse(v[2]) ?? 0;
    if (v[0].isEmpty || months <= 0 || price <= 0) {
      context.toast(l.planInvalid);
      return;
    }
    await runGuarded(
      context,
      () => ref
          .read(backendProvider)
          .savePlan(
            SubscriptionPlan(
              id: plan?.id ?? '',
              name: v[0],
              months: months,
              price: price,
              active: plan?.active ?? true,
            ),
          ),
    );
    ref.invalidate(plansProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final plans = ref.watch(plansProvider).value ?? const [];
    final backend = ref.read(backendProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.plansTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l.plansHint),
        ),
        for (final p in plans)
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(p.name),
            subtitle: Text(
              '${l.planMonths(p.months)} · ${l.priceLyd(p.price)}',
            ),
            onTap: () => _edit(context, ref, p),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: p.active,
                  onChanged: (on) async {
                    await runGuarded(
                      context,
                      () => backend.savePlan(
                        SubscriptionPlan(
                          id: p.id,
                          name: p.name,
                          months: p.months,
                          price: p.price,
                          active: on,
                        ),
                      ),
                    );
                    ref.invalidate(plansProvider);
                  },
                ),
                IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await runGuarded(context, () => backend.deletePlan(p.id));
                    ref.invalidate(plansProvider);
                  },
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton.icon(
              onPressed: () => _edit(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l.addPlan),
            ),
          ),
        ),
      ],
    );
  }
}

/// Info pages, social links and achievements shown on the public site.
class SiteContentCard extends ConsumerWidget {
  const SiteContentCard({super.key});

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    SiteContent next,
  ) async {
    final l = context.l10n;
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).saveSiteContent(next),
    );
    ref.invalidate(siteContentProvider);
    if (ok && context.mounted) context.toast(l.saved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final site = ref.watch(siteContentProvider).value ?? const SiteContent();

    Future<void> editPage(String key) async {
      final v = await showFieldsDialog(
        context,
        title: pageTitle(l, key),
        fields: [
          FieldSpec(
            pageTitle(l, key),
            initial: site.page(key),
            lines: 8,
            hint: l.pageTextHint,
          ),
        ],
      );
      if (v == null || !context.mounted) return;
      await _save(
        context,
        ref,
        site.copyWith(pages: {...site.pages, key: v.first}),
      );
    }

    Future<void> editSocials() async {
      final v = await showFieldsDialog(
        context,
        title: l.socialLinksTitle,
        fields: [
          for (final k in SiteContent.socialKeys)
            FieldSpec(
              socialLabel(l, k),
              initial: site.social(k),
              keyboard: k == 'email'
                  ? TextInputType.emailAddress
                  : TextInputType.url,
              hint: k == 'whatsapp' ? l.whatsappHint : null,
            ),
        ],
      );
      if (v == null || !context.mounted) return;
      await _save(
        context,
        ref,
        site.copyWith(
          socials: {
            for (var i = 0; i < SiteContent.socialKeys.length; i++)
              SiteContent.socialKeys[i]: v[i],
          },
        ),
      );
    }

    Future<void> editApps() async {
      final v = await showFieldsDialog(
        context,
        title: l.appLinksTitle,
        fields: [
          for (final k in SiteContent.appKeys)
            FieldSpec(
              appLabel(l, k),
              initial: site.app(k),
              keyboard: TextInputType.url,
              hint: l.appLinkHint,
            ),
        ],
      );
      if (v == null || !context.mounted) return;
      await _save(
        context,
        ref,
        site.copyWith(
          apps: {
            for (var i = 0; i < SiteContent.appKeys.length; i++)
              SiteContent.appKeys[i]: v[i],
          },
        ),
      );
    }

    Future<void> editVideos() async {
      final v = await showFieldsDialog(
        context,
        title: l.siteVideosTitle,
        fields: [
          for (final k in SiteContent.videoKeys)
            FieldSpec(
              k == 'intro' ? l.introVideoLabel : l.freeVideoLabel,
              initial: site.videos[k] ?? '',
              keyboard: TextInputType.url,
              hint: l.videoLinkHint,
            ),
        ],
      );
      if (v == null || !context.mounted) return;
      await _save(
        context,
        ref,
        site.copyWith(
          videos: {
            for (var i = 0; i < SiteContent.videoKeys.length; i++)
              SiteContent.videoKeys[i]: v[i],
          },
        ),
      );
    }

    Future<void> editAchievement([int? index]) async {
      final a = index == null ? null : site.achievements[index];
      final v = await showFieldsDialog(
        context,
        title: a?.title ?? l.addAchievement,
        fields: [
          FieldSpec(l.achievementTitle, initial: a?.title ?? ''),
          FieldSpec(l.achievementYear, initial: a?.year ?? ''),
          FieldSpec(l.description, initial: a?.description ?? '', lines: 3),
          FieldSpec(
            l.photoUrl,
            initial: a?.imageUrl ?? '',
            keyboard: TextInputType.url,
            hint: l.photoUrlHint,
          ),
        ],
      );
      if (v == null || !context.mounted || v.first.isEmpty) return;
      final item = Achievement(
        title: v[0],
        year: v[1],
        description: v[2],
        imageUrl: v[3],
      );
      final list = [...site.achievements];
      index == null ? list.add(item) : list[index] = item;
      await _save(context, ref, site.copyWith(achievements: list));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminHeader(l.siteContentTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l.siteContentHint),
        ),
        for (final key in SiteContent.pageKeys)
          ListTile(
            leading: Icon(pageIcon(key)),
            title: Text(pageTitle(l, key)),
            subtitle: Text(
              site.page(key).isEmpty ? l.notWrittenYet : site.page(key),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => editPage(key),
          ),
        ListTile(
          leading: const Icon(Icons.share_outlined),
          title: Text(l.socialLinksTitle),
          subtitle: Text(
            l.socialLinksCount(
              SiteContent.socialKeys
                  .where((k) => site.social(k).isNotEmpty)
                  .length,
            ),
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: editSocials,
        ),
        ListTile(
          leading: const Icon(Icons.smart_display_outlined),
          title: Text(l.siteVideosTitle),
          subtitle: Text(
            [
              '${l.introVideoLabel}: '
                  '${site.video('intro').isEmpty ? l.notWrittenYet : '✓'}',
              '${l.freeVideoLabel}: '
                  '${site.video('free').isEmpty ? l.notWrittenYet : '✓'}',
            ].join(' · '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: editVideos,
        ),
        ListTile(
          leading: const Icon(Icons.install_mobile_outlined),
          title: Text(l.appLinksTitle),
          subtitle: Text(
            [
              for (final k in SiteContent.appKeys)
                '${appLabel(l, k)}: '
                    '${site.app(k).isEmpty ? l.comingSoon : '✓'}',
            ].join(' · '),
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: editApps,
        ),
        AdminHeader(l.achievementsTitle),
        for (var i = 0; i < site.achievements.length; i++)
          ListTile(
            leading: const Icon(Icons.emoji_events_outlined),
            title: Text(site.achievements[i].title),
            subtitle: site.achievements[i].year.isEmpty
                ? null
                : Text(site.achievements[i].year),
            onTap: () => editAchievement(i),
            trailing: IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _save(
                context,
                ref,
                site.copyWith(
                  achievements: [...site.achievements]..removeAt(i),
                ),
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton.icon(
              onPressed: editAchievement,
              icon: const Icon(Icons.add),
              label: Text(l.addAchievement),
            ),
          ),
        ),
      ],
    );
  }
}
