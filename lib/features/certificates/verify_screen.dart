import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../profile/language_button.dart';

/// Public page opened by the QR code on a certificate. Works without
/// signing in.
class VerifyCertificateScreen extends ConsumerWidget {
  const VerifyCertificateScreen({
    required this.number,
    required this.onOpenApp,
    super.key,
  });

  final String number;
  final VoidCallback onOpenApp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lookup = ref.watch(certificateLookupProvider(number));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.verifyTitle),
        actions: const [LanguageButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: MaxWidth(
          width: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: BrandLogo(size: 96)),
              const SizedBox(height: 24),
              switch (lookup) {
                AsyncData(value: final record?) => _Valid(record: record),
                AsyncData() => _NotFound(number: number),
                AsyncError(:final error) => ErrorView(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(certificateLookupProvider(number)),
                ),
                _ => const LoadingView(),
              },
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: onOpenApp,
                child: Text(l.openGeniusWay),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Valid extends StatelessWidget {
  const _Valid({required this.record});

  final CertificateRecord record;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.verified_rounded, size: 56, color: Brand.purple),
            const SizedBox(height: 8),
            Text(
              l.verifyValid,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _Row(label: l.traineeLabel, value: record.traineeName),
            _Row(label: l.courseLabel, value: record.courseTitle),
            _Row(label: l.trainerLabel, value: record.trainerName),
            _Row(
              label: l.dateLabel,
              value: DateFormat.yMMMMd(locale).format(record.completedAt),
            ),
            _Row(label: l.certificateNo, value: record.number),
          ],
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.gpp_bad_rounded, size: 56, color: error),
            const SizedBox(height: 8),
            Text(
              l.verifyNotFound,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              number,
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Brand.gray),
            ),
            const SizedBox(height: 8),
            Text(l.verifyNotFoundHint, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Brand.gray)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
