import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

/// Opens the "pay to open this course" sheet for a paid course.
Future<void> showPaymentSheet(BuildContext context, Course course) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PaymentSheet(course: course),
    );

/// Opens the sheet for an all-access subscription.
Future<void> showSubscriptionSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const PaymentSheet(),
    );

/// Manual activation: the trainee pays by transfer (or a gateway link once
/// the academy has one), then sends a request an admin approves.
class PaymentSheet extends ConsumerStatefulWidget {
  const PaymentSheet({this.course, super.key});

  /// The course to open, or null for an all-access subscription.
  final Course? course;

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  final _reference = TextEditingController();
  var _method = PaymentMethod.transfer;
  var _busy = false;
  SubscriptionPlan? _plan;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = context.l10n;
    final user = ref.read(currentUserProvider)!;
    setState(() => _busy = true);
    final course = widget.course;
    final reference = _reference.text.trim();
    final request = course == null
        ? PaymentRequest.subscription(
            user: user,
            plan: _plan!,
            method: _method,
            reference: reference,
          )
        : PaymentRequest(
            id: '',
            userId: user.id,
            userName: user.name,
            userEmail: user.email,
            courseId: course.id,
            courseTitle: course.title,
            amount: course.price,
            method: _method,
            reference: reference,
          );
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).requestPayment(request),
    );
    ref.invalidate(myPaymentRequestsProvider);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(l.paymentRequestSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final course = widget.course;
    final plans = [
      for (final p
          in ref.watch(plansProvider).value ?? const <SubscriptionPlan>[])
        if (p.active) p,
    ];
    final settings =
        ref.watch(paymentSettingsProvider).value ?? const PaymentSettings();
    final gatewayLink = switch (_method) {
      PaymentMethod.sadad => settings.sadadLink,
      PaymentMethod.mobicash => settings.mobicashLink,
      PaymentMethod.transfer => '',
    };

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: 20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              course == null ? l.subscribeAll : l.payToOpen,
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            if (course != null) ...[
              Text(course.title, style: t.titleSmall),
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PricePill(course),
              ),
            ] else ...[
              Text(l.subscribeAllHint, style: t.bodyMedium),
              const SizedBox(height: 8),
              if (plans.isEmpty)
                Card.outlined(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(l.noPlansYet),
                  ),
                ),
              for (final p in plans)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  selected: _plan?.id == p.id,
                  leading: Icon(
                    _plan?.id == p.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(p.name),
                  subtitle: Text(l.planMonths(p.months)),
                  trailing: Text(
                    l.priceLyd(p.price),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  onTap: () => setState(() => _plan = p),
                ),
            ],
            const SizedBox(height: 16),
            Text(l.paymentMethods, style: t.labelLarge),
            _MethodTile(
              label: l.payByTransfer,
              icon: Icons.account_balance_outlined,
              selected: _method == PaymentMethod.transfer,
              enabled: true,
              onTap: () => setState(() => _method = PaymentMethod.transfer),
            ),
            _MethodTile(
              label: l.payBySadad,
              icon: Icons.payments_outlined,
              selected: _method == PaymentMethod.sadad,
              enabled: settings.sadadReady,
              onTap: () => setState(() => _method = PaymentMethod.sadad),
            ),
            _MethodTile(
              label: l.payByMobicash,
              icon: Icons.phone_iphone_rounded,
              selected: _method == PaymentMethod.mobicash,
              enabled: settings.mobicashReady,
              onTap: () => setState(() => _method = PaymentMethod.mobicash),
            ),
            const SizedBox(height: 12),
            if (_method == PaymentMethod.transfer)
              Card.outlined(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(
                    settings.transferInstructions.isEmpty
                        ? l.transferNotSet
                        : settings.transferInstructions,
                  ),
                ),
              )
            else ...[
              Text(
                l.payGatewayOpen(
                  _method == PaymentMethod.sadad
                      ? l.payBySadad
                      : l.payByMobicash,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => openLink(context, gatewayLink),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(l.openPaymentPage),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _reference,
              decoration: InputDecoration(
                labelText: l.paymentReference,
                helperText: l.paymentReferenceHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy || (course == null && _plan == null)
                  ? null
                  : _send,
              icon: const Icon(Icons.send_rounded),
              label: Text(l.sendActivationRequest),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      selected: selected,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text(label),
      trailing: enabled
          ? Icon(icon)
          : Pill(context.l10n.comingSoon, color: Colors.grey),
      onTap: enabled ? onTap : null,
    );
  }
}
