import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'data/providers.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_shell.dart';
import 'l10n/app_localizations.dart';
import 'widgets/common.dart';

class GeniusWayApp extends ConsumerWidget {
  const GeniusWayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'GeniusWay',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const AuthGate(),
    );
  }
}

/// Shows the login flow or the main app depending on the auth state.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authUserProvider);
    return switch (auth) {
      AsyncData(value: final user?) => HomeShell(key: ValueKey(user.id)),
      AsyncData() => const LoginScreen(),
      AsyncError(:final error) => Scaffold(
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(authUserProvider),
        ),
      ),
      _ => const Scaffold(body: LoadingView()),
    };
  }
}
