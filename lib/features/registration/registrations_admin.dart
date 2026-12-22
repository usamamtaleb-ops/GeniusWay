import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../admin/admin_sections.dart';
import '../admin/site_admin.dart';
import '../certificates/certificate_screen.dart' show siteUrl;

/// The public link of a registration form (or course id, or `all`).
String registerUrl(String id) => '$siteUrl?register=$id';

Future<void> shareRegisterLink(String title, String id) =>
    SharePlus.instance.share(ShareParams(text: '$title\n${registerUrl(id)}'));

/// Digits of a phone number in international form for wa.me links
/// (Libyan local numbers starting with 0 get the 218 country code).
String whatsappDigits(String phone) {
  var d = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (d.startsWith('00')) d = d.substring(2);
  if (d.startsWith('0')) d = '218${d.substring(1)}';
  return d;
}

/// Admin tab: the names of everyone who registered (tap for details), the
/// shareable forms, and where new registrations are sent.
class RegistrationsAdminCard extends ConsumerStatefulWidget {
  const RegistrationsAdminCard({super.key});

  @override
  ConsumerState<RegistrationsAdminCard> createState() =>
      _RegistrationsAdminCardState();
}

class _RegistrationsAdminCardState
    extends ConsumerState<RegistrationsAdminCard> {
  /// Form id to filter by; null shows all.
  String? _filter;

  Future<void> _saveSite(SiteContent next) async {
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).saveSiteContent(next),
    );
    ref.invalidate(siteContentProvider);
    if (ok && mounted) context.toast(context.l10n.saved);
  }

  Future<void> _editForm(SiteContent site, [RegistrationForm? f]) async {
    final l = context.l10n;
    final v = await showFieldsDialog(
      context,
      title: f == null ? l.regAddForm : l.regEditForm,
      fields: [
        FieldSpec(l.regFieldTitle, initial: f?.title ?? ''),
        FieldSpec(l.regTrainer, initial: f?.trainer ?? ''),
        FieldSpec(l.regFieldWhen, initial: f?.when ?? ''),
        FieldSpec(l.regFieldPlace, initial: f?.place ?? ''),
        FieldSpec(l.regFieldPrice, initial: f?.price ?? ''),
        FieldSpec(
          l.regFieldDescription,
          initial: f?.description ?? '',
          lines: 5,
        ),
        FieldSpec(
          l.regFieldImage,
          initial: f?.image ?? '',
          keyboard: TextInputType.url,
        ),
      ],
    );
    if (v == null || v.first.trim().isEmpty || !mounted) return;
    final form = RegistrationForm(
      id:
          f?.id ??
          'f${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
      title: v[0].trim(),
      trainer: v[1].trim(),
      when: v[2].trim(),
      place: v[3].trim(),
      price: v[4].trim(),
      description: v[5].trim(),
      image: v[6].trim(),
      courseId: f?.courseId ?? '',
      open: f?.open ?? true,
    );
    final list = [...site.forms];
    final i = list.indexWhere((x) => x.id == form.id);
    i < 0 ? list.add(form) : list[i] = form;
    await _saveSite(site.copyWith(forms: list));
  }

  Future<void> _editNotify(SiteContent site) async {
    final l = context.l10n;
    final v = await showFieldsDialog(
      context,
      title: l.regNotifyTitle,
      fields: [
        FieldSpec(
          l.regNotifyWhatsapp,
          initial: site.notifyWhatsapp,
          keyboard: TextInputType.phone,
          hint: l.whatsappHint,
        ),
        FieldSpec(
          l.regNotifyEmail,
          initial: site.notifyEmail,
          keyboard: TextInputType.emailAddress,
          hint: l.regNotifyEmailHint,
        ),
      ],
    );
    if (v == null || !mounted) return;
    await _saveSite(
      site.copyWith(
        notify: {'whatsapp': whatsappDigits(v[0]), 'email': v[1].trim()},
      ),
    );
  }

  Future<void> _copyTable(List<CourseRegistration> list) async {
    final l = context.l10n;
    String cell(String v) => v.replaceAll(RegExp(r'[\t\n]+'), ' ');
    final rows = [
      [
        l.regLabelForm,
        l.regFullName,
        l.regPhone,
        l.email,
        l.regCity,
        l.regSpecialty,
        l.regNotes,
        l.regSentAt,
      ],
      for (final r in list)
        [
          r.formTitle,
          r.name,
          r.phone,
          r.email,
          r.city,
          r.specialty,
          r.notes,
          DateFormat('yyyy-MM-dd HH:mm').format(r.createdAt),
        ],
    ];
    await Clipboard.setData(
      ClipboardData(text: rows.map((r) => r.map(cell).join('\t')).join('\n')),
    );
    if (mounted) context.toast(l.regTableCopied);
  }

  Future<void> _copyLink(String id) async {
    await Clipboard.setData(ClipboardData(text: registerUrl(id)));
    if (mounted) context.toast(context.l10n.linkCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final site = ref.watch(siteContentProvider).value ?? const SiteContent();
    final regs = ref.watch(registrationsProvider);
    final isDemo = ref.watch(backendProvider).isDemo;

    Widget linkActions(String title, String id) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l.copyLink,
          icon: const Icon(Icons.link_rounded),
          onPressed: () => _copyLink(id),
        ),
        IconButton(
          tooltip: l.regShareLink,
          icon: const Icon(Icons.share_outlined),
          onPressed: () => shareRegisterLink(title, id),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ---- Names: the main thing the admin looks at ----
        AdminHeader(l.regListTitle),
        if (isDemo)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l.regDemoNote,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        AsyncBody(
          value: regs,
          onRetry: () => ref.invalidate(registrationsProvider),
          builder: (all) {
            final formIds = {for (final r in all) r.formId: r.formTitle};
            final list = _filter == null
                ? all
                : all.where((r) => r.formId == _filter).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String?>(
                          value: formIds.containsKey(_filter) ? _filter : null,
                          isExpanded: true,
                          items: [
                            DropdownMenuItem(child: Text(l.regAllForms)),
                            for (final e in formIds.entries)
                              DropdownMenuItem(
                                value: e.key,
                                child: Text(
                                  e.value,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() => _filter = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(l.regCount(list.length)),
                      IconButton(
                        tooltip: l.regCopyAll,
                        icon: const Icon(Icons.table_view_outlined),
                        onPressed: list.isEmpty ? null : () => _copyTable(list),
                      ),
                    ],
                  ),
                ),
                if (list.isEmpty)
                  ListTile(
                    leading: const Icon(Icons.inbox_outlined),
                    title: Text(l.regNone),
                  )
                else
                  for (final r in list)
                    ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          r.name.isEmpty ? '?' : r.name.characters.first,
                        ),
                      ),
                      title: Text(
                        r.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${r.formTitle}\n'
                        '${DateFormat('yyyy-MM-dd HH:mm').format(r.createdAt)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              RegistrationDetailsScreen(registration: r),
                        ),
                      ),
                    ),
              ],
            );
          },
        ),

        // ---- Forms to share ----
        AdminHeader(l.regFormsTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l.regFormsHint),
        ),
        ListTile(
          leading: const Icon(Icons.public_rounded),
          title: Text(l.regGeneralForm),
          subtitle: Text(
            registerUrl('all'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: linkActions(l.regOpenForm, 'all'),
        ),
        for (final f in site.forms)
          ListTile(
            leading: Icon(
              f.open ? Icons.event_available_outlined : Icons.event_busy,
              color: f.open ? Colors.green : Colors.grey,
            ),
            title: Text(f.title, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              [if (f.when.isNotEmpty) f.when, registerUrl(f.id)].join('\n'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: true,
            onTap: () => _editForm(site, f),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                linkActions(f.title, f.id),
                PopupMenuButton<String>(
                  onSelected: (a) async {
                    final list = [...site.forms];
                    final i = list.indexOf(f);
                    if (a == 'toggle') {
                      list[i] = f.copyWith(open: !f.open);
                    } else if (a == 'delete') {
                      if (!await confirmDialog(context, l.confirmDelete)) {
                        return;
                      }
                      list.removeAt(i);
                    } else {
                      await _editForm(site, f);
                      return;
                    }
                    await _saveSite(site.copyWith(forms: list));
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(l.regEditForm)),
                    CheckedPopupMenuItem(
                      value: 'toggle',
                      checked: f.open,
                      child: Text(l.regFormOpen),
                    ),
                    PopupMenuItem(value: 'delete', child: Text(l.delete)),
                  ],
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton.icon(
              onPressed: () => _editForm(site),
              icon: const Icon(Icons.add),
              label: Text(l.regAddForm),
            ),
          ),
        ),

        // ---- Where they are sent ----
        AdminHeader(l.regNotifyTitle),
        ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: Text('${l.regNotifyWhatsapp}: +${site.notifyWhatsapp}'),
          subtitle: Text(
            '${l.regNotifyEmail}: '
            '${site.notifyEmail.isEmpty ? '—' : site.notifyEmail}',
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _editNotify(site),
        ),
      ],
    );
  }
}

/// Everything one person sent, with quick ways to reach them.
class RegistrationDetailsScreen extends ConsumerWidget {
  const RegistrationDetailsScreen({required this.registration, super.key});

  final CourseRegistration registration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final r = registration;
    final rows = [
      (Icons.event_note_outlined, l.regLabelForm, r.formTitle),
      (Icons.person_outline, l.regFullName, r.name),
      (Icons.phone_outlined, l.regPhone, r.phone),
      (Icons.alternate_email, l.email, r.email),
      (Icons.location_city_outlined, l.regCity, r.city),
      (Icons.work_outline, l.regSpecialty, r.specialty),
      (Icons.notes_outlined, l.regNotes, r.notes),
      (
        Icons.schedule_outlined,
        l.regSentAt,
        DateFormat('yyyy-MM-dd HH:mm').format(r.createdAt),
      ),
    ];
    final phone = whatsappDigits(r.phone);
    return Scaffold(
      appBar: AppBar(
        title: Text(r.name),
        actions: [
          IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (!await confirmDialog(context, l.confirmDelete)) return;
              if (!context.mounted) return;
              final ok = await runGuarded(
                context,
                () => ref.read(backendProvider).deleteRegistration(r.id),
              );
              ref.invalidate(registrationsProvider);
              if (ok && context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MaxWidth(
            width: 620,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Column(
                    children: [
                      for (final (icon, label, value) in rows)
                        if (value.trim().isNotEmpty)
                          ListTile(
                            leading: Icon(icon),
                            title: Text(label),
                            subtitle: SelectableText(
                              value,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => openLink(context, 'https://wa.me/$phone'),
                  icon: const Icon(Icons.chat_rounded),
                  label: Text(l.regChat),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => openLink(context, 'tel:${r.phone.trim()}'),
                  icon: const Icon(Icons.call_outlined),
                  label: Text(r.phone),
                ),
                if (r.email.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => openLink(context, 'mailto:${r.email}'),
                    icon: const Icon(Icons.email_outlined),
                    label: Text(r.email),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
