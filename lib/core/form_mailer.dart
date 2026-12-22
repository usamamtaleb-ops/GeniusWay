import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Emails a registration to [to] through FormSubmit (formsubmit.co), a free
/// form-to-email relay that needs no server or key. The first message to a
/// new address asks its owner, by email, to confirm once; later ones arrive
/// directly. Returns false when the message could not be sent.
Future<bool> emailRegistration({
  required String to,
  required String subject,
  required Map<String, String> fields,
}) async {
  if (!to.contains('@')) return false;
  try {
    final res = await http
        .post(
          Uri.https('formsubmit.co', '/ajax/${Uri.encodeComponent(to)}'),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            '_subject': subject,
            '_template': 'table',
            '_captcha': 'false',
            ...fields,
          }),
        )
        .timeout(const Duration(seconds: 20));
    return res.statusCode == 200;
  } on Object catch (e) {
    debugPrint('Registration email failed: $e');
    return false;
  }
}
