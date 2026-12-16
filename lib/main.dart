import 'package:firebase_core/firebase_core.dart';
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
  runApp(
    ProviderScope(
      overrides: [
        backendProvider.overrideWithValue(backend),
        savedLocaleProvider.overrideWithValue(locale),
      ],
      child: const GeniusWayApp(),
    ),
  );
}

Future<Backend> _createBackend() async {
  final options = DefaultFirebaseOptions.currentPlatform;
  if (_forceDemo || options.apiKey.startsWith('REPLACE')) {
    return DemoBackend();
  }
  try {
    await Firebase.initializeApp(options: options);
    return FirebaseBackend();
  } on Object catch (e) {
    debugPrint('Firebase init failed, falling back to demo mode: $e');
    return DemoBackend();
  }
}
