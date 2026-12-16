import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';

/// App-bar button that switches between Arabic and English. It shows the
/// name of the other language, so it can be found without reading the
/// current one.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(localeProvider).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Tooltip(
        message: context.l10n.language,
        child: TextButton.icon(
          onPressed: () => ref.read(localeProvider.notifier).toggle(),
          icon: const Icon(Icons.translate_rounded),
          label: Text(isArabic ? 'English' : 'العربية'),
          style: TextButton.styleFrom(
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
