import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils.dart';
import '../../data/providers.dart';

/// App-bar button to switch between Arabic, English and the device language.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l.language,
      icon: const Icon(Icons.translate_rounded),
      onSelected: (code) => ref
          .read(localeProvider.notifier)
          .set(code.isEmpty ? null : Locale(code)),
      itemBuilder: (_) => [
        PopupMenuItem(value: '', child: Text(l.systemDefault)),
        const PopupMenuItem(value: 'ar', child: Text('العربية')),
        const PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }
}
