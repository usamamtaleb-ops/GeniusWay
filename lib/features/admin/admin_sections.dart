import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../data/starter_catalog.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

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
        ..invalidate(enrollmentCountProvider(r.courseId));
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
                        leading: const CircleAvatar(
                          child: Icon(Icons.receipt_long_outlined),
                        ),
                        title: Text(r.courseTitle),
                        subtitle: Text(
                          [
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
  var _sadadOn = false;
  var _mobicashOn = false;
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
    _sadadOn = s.sadadEnabled;
    _mobicashOn = s.mobicashEnabled;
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
              sadadEnabled: _sadadOn,
              sadadLink: _sadad.text.trim(),
              mobicashEnabled: _mobicashOn,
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

    List<Widget> gateway(
      String name,
      TextEditingController link,
      bool on,
      ValueChanged<bool> setOn,
    ) => [
      const SizedBox(height: 12),
      TextField(
        controller: link,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          labelText: l.gatewayLinkLabel(name),
          hintText: 'https://',
          border: const OutlineInputBorder(),
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l.gatewayEnable(name)),
        subtitle: Text(l.gatewayHint),
        value: on,
        onChanged: (v) => setState(() => setOn(v)),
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
                ...gateway(l.payBySadad, _sadad, _sadadOn, (v) => _sadadOn = v),
                ...gateway(
                  l.payByMobicash,
                  _mobicash,
                  _mobicashOn,
                  (v) => _mobicashOn = v,
                ),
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
