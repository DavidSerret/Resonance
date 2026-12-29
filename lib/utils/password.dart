import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

// 16 random bytes. Each user has a different salt, so two users with the same
// password get different hashes.
String createSalt() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return base64Encode(bytes);
}

// SHA-256 of the salt and the password together, as hexadecimal text.
String hashPassword(String password, String salt) {
  return sha256.convert(utf8.encode(salt + password)).toString();
}
