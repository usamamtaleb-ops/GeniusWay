import 'dart:convert';

import 'package:crypto/crypto.dart';

/// SHA-256 of the site owner's Google email (lower case). Only the hash is
/// kept in the code, so the address itself is not published with the site.
/// firestore.rules holds the same hash.
const ownerEmailSha256 =
    'a8b7b5c42880d5b5a772d45ca8083b5fbf25db89af6c2857da4e0d9e8d4adebb';

/// True for the owner's account when its email is verified (Google sign-in
/// always is). That account is made an admin on sign-in.
bool isOwnerAccount(String? email, {required bool verified}) {
  if (!verified || email == null || email.isEmpty) return false;
  final digest = sha256.convert(utf8.encode(email.trim().toLowerCase()));
  return digest.toString() == ownerEmailSha256;
}
