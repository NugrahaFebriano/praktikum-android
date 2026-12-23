import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Utilitas hashing PIN.
///
/// Alur: generate salt acak -> hash = SHA-256(salt:pin) -> simpan keduanya.
/// Salt unik membuat dua user dengan PIN sama tetap punya hash berbeda
/// dan mencegah rainbow table attack.
class PinHasher {
  PinHasher._();

  /// Panjang salt dalam byte.
  static const int _saltLength = 16;

  /// Generate salt kriptografis acak (base64).
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  /// Hash PIN dengan salt. Format yang di-hash: `salt:pin`.
  static String hash(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  /// Verifikasi PIN dengan perbandingan constant-time.
  static bool verify(String pin, String salt, String expectedHash) {
    final actualHash = hash(pin, salt);
    if (actualHash.length != expectedHash.length) return false;

    var result = 0;
    for (var i = 0; i < actualHash.length; i++) {
      result |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return result == 0;
  }
}