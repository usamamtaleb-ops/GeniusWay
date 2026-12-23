import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../../models/models.dart';

/// This build's number, set by CI with `--dart-define=BUILD_NUMBER=<n>`.
/// Zero for local builds, which never ask to update.
const kBuildNumber = int.fromEnvironment('BUILD_NUMBER');

/// Published next to the APK by CI: `{"build": <n>}`.
const _latestUrl =
    'https://github.com/usamamtaleb-ops/GeniusWay/releases/download/'
    'android-latest/version.json';

bool get _isAndroidApp =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// The newest Android build number published, or null if it can't be read.
Future<int?> latestAndroidBuild() async {
  try {
    final r = await http
        .get(Uri.parse(_latestUrl))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) return null;
    final build = (jsonDecode(r.body) as Map<String, dynamic>)['build'];
    return build is int ? build : int.tryParse('$build');
  } on Object {
    return null;
  }
}

/// On the Android app, checks for a newer APK and offers to download it.
/// Returns true when a newer build was found. Does nothing on the web, where
/// every visit already loads the newest version.
Future<bool> checkForAppUpdate(BuildContext context) async {
  if (!_isAndroidApp || kBuildNumber == 0) return false;
  final latest = await latestAndroidBuild();
  if (latest == null || latest <= kBuildNumber || !context.mounted) {
    return false;
  }
  final l = AppLocalizations.of(context);
  final download = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.system_update_rounded),
      title: Text(l.updateAvailableTitle),
      content: Text(l.updateAvailableBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.later),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.downloadUpdate),
        ),
      ],
    ),
  );
  if (download == true) {
    await launchUrl(
      Uri.parse(SiteContent.androidApkUrl),
      mode: LaunchMode.externalApplication,
    );
  }
  return true;
}
