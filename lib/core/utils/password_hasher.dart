import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Stores passwords safely: we never save the real password.
/// We save a "salt" (random text) and a hash (a scrambled result)
/// that cannot be turned back into the password.
class PasswordHasher {
  PasswordHasher._();

  static String generateSalt() {
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hash(String password, String salt) {
    List<int> digest = sha256.convert(utf8.encode('$salt:$password')).bytes;
    // Repeating the hash makes guessing passwords much slower.
    for (int i = 0; i < 5000; i++) {
      digest = sha256.convert([...digest, ...utf8.encode(salt)]).bytes;
    }
    return base64UrlEncode(digest);
  }

  static bool verify(String password, String salt, String expectedHash) {
    return hash(password, salt) == expectedHash;
  }
}
