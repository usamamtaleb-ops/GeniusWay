import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  void toast(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Maps a failure to a translated, user-facing message.
String errorText(BuildContext context, Object error) {
  final l = context.l10n;
  if (error is BackendException) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return l.errInvalidCredential;
      case 'email-already-in-use':
        return l.errEmailInUse;
      case 'weak-password':
        return l.errWeakPassword;
      case 'invalid-email':
        return l.errInvalidEmail;
      case 'network-request-failed':
      case 'unavailable':
        return l.errNetwork;
      case 'permission-denied':
        return l.errPermission;
      case 'google-needs-firebase':
        return l.errGoogleNotReady;
      case 'popup-blocked':
        return l.errPopupBlocked;
      case 'operation-not-allowed':
      case 'unauthorized-domain':
        return l.errGoogleNotEnabled;
      case 'account-exists-with-different-credential':
        return l.errAccountOtherMethod;
    }
  }
  debugPrint('GeniusWay error: $error');
  return l.errorGeneric;
}

/// Runs [action], showing a translated snackbar if it fails.
/// Returns true on success.
Future<bool> runGuarded(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } on Object catch (e) {
    if (context.mounted) context.toast(errorText(context, e));
    return false;
  }
}

Future<void> openLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url.trim());
  final ok =
      uri != null &&
      uri.hasScheme &&
      await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) context.toast(context.l10n.errorGeneric);
}

String formatDate(BuildContext context, DateTime dt) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMMd(locale).format(dt);
}

String formatDateTime(BuildContext context, DateTime dt) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMEd(locale).add_jm().format(dt);
}

String levelLabel(BuildContext context, String level) => switch (level) {
  'intermediate' => context.l10n.levelIntermediate,
  'advanced' => context.l10n.levelAdvanced,
  _ => context.l10n.levelBeginner,
};

String roleLabel(BuildContext context, AppUser u) => switch (u.role) {
  UserRole.admin => context.l10n.roleAdmin,
  UserRole.trainer => context.l10n.roleTrainer,
  UserRole.student => context.l10n.roleStudent,
};

enum LiveState { upcoming, now, ended }

LiveState liveState(Lesson l, [DateTime? now]) {
  final start = l.liveAt;
  if (start == null) return LiveState.upcoming;
  final t = now ?? DateTime.now();
  final end = start.add(
    Duration(minutes: l.durationMin <= 0 ? 60 : l.durationMin),
  );
  // Doors open 10 minutes early.
  if (t.isBefore(start.subtract(const Duration(minutes: 10)))) {
    return LiveState.upcoming;
  }
  if (t.isAfter(end)) return LiveState.ended;
  return LiveState.now;
}

/// A Google Calendar "add event" link for a live lesson — no API key needed.
String googleCalendarUrl(Lesson l, String courseTitle) {
  final start = (l.liveAt ?? DateTime.now()).toUtc();
  final end = start.add(
    Duration(minutes: l.durationMin <= 0 ? 60 : l.durationMin),
  );
  String f(DateTime d) =>
      '${DateFormat('yyyyMMdd').format(d)}T${DateFormat('HHmmss').format(d)}Z';
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': 'GeniusWay: ${l.title}',
    'dates': '${f(start)}/${f(end)}',
    'details': '$courseTitle\n${l.joinUrl}',
    'location': l.joinUrl,
  }).toString();
}

/// Extracts a YouTube video id from common URL shapes, or null.
String? youTubeId(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return null;
  final host = uri.host.replaceFirst('www.', '').replaceFirst('m.', '');
  if (host == 'youtu.be') {
    return uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
  }
  if (host.endsWith('youtube.com') || host.endsWith('youtube-nocookie.com')) {
    if (uri.queryParameters['v'] case final v?) return v;
    final seg = uri.pathSegments;
    if (seg.length >= 2 && const {'embed', 'shorts', 'live'}.contains(seg[0])) {
      return seg[1];
    }
  }
  return null;
}
