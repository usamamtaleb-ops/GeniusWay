import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'core/update/app_update.dart';
import 'data/providers.dart';
import 'features/auth/login_screen.dart';
import 'features/certificates/verify_screen.dart';
import 'features/home/home_shell.dart';
import 'features/registration/registration_screen.dart';
import 'l10n/app_localizations.dart';
import 'widgets/common.dart';

class GeniusWayApp extends ConsumerStatefulWidget {
  const GeniusWayApp({this.verifyNumber, this.registerForm, super.key});

  /// Certificate number from a `?verify=` link; opens the public check page
  /// instead of the sign-in flow.
  final String? verifyNumber;

  /// Form id from a `?register=` link; opens the public registration page.
  final String? registerForm;

  @override
  ConsumerState<GeniusWayApp> createState() => _GeniusWayAppState();
}

class _GeniusWayAppState extends ConsumerState<GeniusWayApp> {
  late String? _verify = widget.verifyNumber;
  late String? _register = widget.registerForm;
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _navigatorKey.currentContext;
      if (context != null) checkForAppUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final verify = _verify;
    final register = _register;
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'GeniusWay',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: verify != null
          ? VerifyCertificateScreen(
              number: verify,
              onOpenApp: () => setState(() => _verify = null),
            )
          : register != null
          ? RegistrationScreen(
              formId: register,
              onOpenApp: () => setState(() => _register = null),
            )
          : const AuthGate(),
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
