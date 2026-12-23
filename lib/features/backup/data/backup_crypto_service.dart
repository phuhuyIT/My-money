import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class BackupCryptoException implements Exception {
  const BackupCryptoException(this.message);

  final String message;

  @override
  String toString() => 'BackupCryptoException: $message';
}

/// Client-side encryption format matching `docs/SPEC.md` Section 6:
/// `[4B magic "MYM1"][16B salt][12B nonce][16B MAC][ciphertext]`
///
/// Key derivation: PBKDF2-HMAC-SHA256 (100,000 iterations, 32-byte key).
/// Cipher: AES-256-GCM (12-byte nonce, 16-byte MAC).
class BackupCryptoService {
  BackupCryptoService({
    int pbkdf2Iterations = defaultIterations,
    Random? random,
  })  : _iterations = pbkdf2Iterations,
        _random = random ?? Random.secure();

  static const List<int> magic = <int>[0x4D, 0x59, 0x4D, 0x31]; // "MYM1"
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const int macLength = 16;
  static const int headerLength = 4 + saltLength + nonceLength + macLength; // 48
  static const int defaultIterations = 100000;

  static const List<int> _sqliteHeader = <int>[
    0x53, 0x51, 0x4C, 0x69, 0x74, 0x65, 0x20, 0x66,
    0x6F, 0x72, 0x6D, 0x61, 0x74, 0x20, 0x33, 0x00,
  ]; // "SQLite format 3\0"

  final int _iterations;
  final Random _random;

  Future<SecretKey> _deriveKey(String passphrase, List<int> salt) async {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: _iterations,
      bits: 256,
    );
    return kdf.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  List<int> _randomBytes(int length) {
    return List<int>.generate(length, (_) => _random.nextInt(256));
  }

  Future<Uint8List> encryptBytes({
    required Uint8List plaintext,
    required String passphrase,
  }) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoException('Passphrase cannot be empty.');
    }

    final salt = _randomBytes(saltLength);
    final nonce = _randomBytes(nonceLength);
    final key = await _deriveKey(passphrase, salt);
    final cipher = AesGcm.with256bits();

    final secretBox = await cipher.encrypt(
      plaintext,
      secretKey: key,
      nonce: nonce,
    );

    final out = BytesBuilder(copy: false)
      ..add(magic)
      ..add(salt)
      ..add(nonce)
      ..add(secretBox.mac.bytes)
      ..add(secretBox.cipherText);
    return out.toBytes();
  }

  Future<Uint8List> decryptBytes({
    required Uint8List encrypted,
    required String passphrase,
  }) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoException('Passphrase cannot be empty.');
    }
    if (encrypted.length < headerLength) {
      throw const BackupCryptoException('Encrypted payload is truncated.');
    }

    for (var i = 0; i < magic.length; i++) {
      if (encrypted[i] != magic[i]) {
        throw const BackupCryptoException('Invalid backup header (expected MYM1).');
      }
    }

    var offset = magic.length;
    final salt = encrypted.sublist(offset, offset + saltLength);
    offset += saltLength;
    final nonce = encrypted.sublist(offset, offset + nonceLength);
    offset += nonceLength;
    final macBytes = encrypted.sublist(offset, offset + macLength);
    offset += macLength;
    final cipherText = encrypted.sublist(offset);

    final key = await _deriveKey(passphrase, salt);
    final cipher = AesGcm.with256bits();

    try {
      final clear = await cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: key,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const BackupCryptoException(
        'Decryption failed: wrong passphrase or corrupted backup data.',
      );
    } catch (e) {
      throw BackupCryptoException('Decryption failed: $e');
    }
  }

  Future<Uint8List> encryptJson(
    Map<String, dynamic> data,
    String passphrase,
  ) {
    final encoded = utf8.encode(jsonEncode(data));
    return encryptBytes(
      plaintext: Uint8List.fromList(encoded),
      passphrase: passphrase,
    );
  }

  Future<Map<String, dynamic>> decryptJson(
    Uint8List encrypted,
    String passphrase,
  ) async {
    final bytes = await decryptBytes(
      encrypted: encrypted,
      passphrase: passphrase,
    );
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw const BackupCryptoException('Manifest payload is not a JSON object.');
    } on FormatException catch (e) {
      throw BackupCryptoException('Invalid manifest JSON: ${e.message}');
    }
  }

  static bool hasValidSqliteHeader(Uint8List bytes) {
    if (bytes.length < _sqliteHeader.length) return false;
    for (var i = 0; i < _sqliteHeader.length; i++) {
      if (bytes[i] != _sqliteHeader[i]) return false;
    }
    return true;
  }
}
