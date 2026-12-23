import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/backend.dart';
import 'data/demo_backend.dart';
import 'data/firebase_backend.dart';
import 'data/locale_store.dart';
import 'data/providers.dart';
import 'firebase_options.dart';

/// Force demo mode with `--dart-define=DEMO=true`.
const _forceDemo = bool.fromEnvironment('DEMO');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (backend, locale) = (await _createBackend(), await loadLocale());
  if (backend == null) {
    runApp(const _ConnectionErrorApp());
    return;
  }
  runApp(
    ProviderScope(
      overrides: [
        backendProvider.overrideWithValue(backend),
        savedLocaleProvider.overrideWithValue(locale),
      ],
      child: GeniusWayApp(
        verifyNumber: _verifyParam(),
        registerForm: _registerParam(),
      ),
    ),
  );
}

/// The certificate number in a `?verify=` web link, upper-cased and trimmed.
String? _verifyParam() {
  if (!kIsWeb) return null;
  final v = Uri.base.queryParameters['verify']?.trim().toUpperCase();
  return (v == null || v.isEmpty) ? null : v;
}

/// The form id in a `?register=` web link (`all` when given empty).
String? _registerParam() {
  if (!kIsWeb) return null;
  final q = Uri.base.queryParameters;
  if (!q.containsKey('register')) return null;
  final v = q['register']!.trim();
  return v.isEmpty ? 'all' : v;
}

/// The real Firebase backend. Demo mode only with `--dart-define=DEMO=true`;
/// a real build never falls back to demo data. Null when Firebase can't start.
Future<Backend?> _createBackend() async {
  if (_forceDemo) return DemoBackend();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return FirebaseBackend();
  } on Object catch (e) {
    debugPrint('Firebase init failed: $e');
    return null;
  }
}

/// Shown instead of the app when the database can't be reached at start.
class _ConnectionErrorApp extends StatelessWidget {
  const _ConnectionErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذّر الاتصال بقاعدة البيانات.\n'
                    'تأكد من الإنترنت ثم أعد المحاولة.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: main,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
