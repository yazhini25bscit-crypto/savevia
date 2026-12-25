import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Cryptographic password hashing and verification using salted iterated HMAC-SHA256.
abstract final class PasswordHasher {
  static const int _iterations = 10000;
  static const int _saltBytes = 16;

  /// Generates a 16-byte cryptographically random URL-safe salt.
  static String generateSalt() {
    final rng = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(_saltBytes, (_) => rng.nextInt(256)),
    );
    return base64UrlEncode(bytes);
  }

  /// Derives a salted iterated HMAC-SHA256 digest (never stores plaintext).
  static String hashPassword(String password, String salt) {
    final passwordBytes = utf8.encode(password);
    var digestBytes = utf8.encode('$salt:$password');

    for (var i = 0; i < _iterations; i++) {
      final hmac = Hmac(sha256, passwordBytes);
      digestBytes = Uint8List.fromList(hmac.convert(digestBytes).bytes);
    }
    return base64UrlEncode(digestBytes);
  }

  /// Verifies a candidate password using constant-time byte comparison.
  static bool verifyPassword(
    String password,
    String salt,
    String expectedHash,
  ) {
    final candidateHash = hashPassword(password, salt);
    return _constantTimeEquals(candidateHash, expectedHash);
  }

  static bool _constantTimeEquals(String a, String b) {
    final bytesA = utf8.encode(a);
    final bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) return false;
    var diff = 0;
    for (var i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }
}
