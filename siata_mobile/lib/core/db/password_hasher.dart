import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Password hashing utility using SHA-256 with a 16-byte random base64 salt.
class PasswordHasher {
  PasswordHasher._();

  static final Random _random = Random.secure();

  /// Generates a 16-byte random salt encoded as base64.
  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64Encode(bytes);
  }

  /// Computes SHA-256 hex digest of `salt + plain.toUpperCase()`.
  ///
  /// Uppercasing matches the original VB6 case-insensitive password behavior.
  static String hash(String plain, String salt) {
    final input = '$salt${plain.toUpperCase()}';
    return sha256.convert(utf8.encode(input)).toString();
  }
}
