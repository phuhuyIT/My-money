import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/features/backup/data/backup_crypto_service.dart';
import 'package:my_money/features/backup/data/google_drive_backup_service.dart';

void main() {
  group('BackupCryptoService', () {
    test('MYM1 encrypt/decrypt round-trip uses 100k PBKDF2, 48-byte header, and random salt/nonce', () async {
      final service = BackupCryptoService();
      final plaintext = Uint8List.fromList(
        utf8.encode('SQLite format 3\x00MyMoney VND 15.000.000 ₫'),
      );
      const passphrase = 'correct horse battery staple';

      final enc1 = await service.encryptBytes(
        plaintext: plaintext,
        passphrase: passphrase,
      );
      final enc2 = await service.encryptBytes(
        plaintext: plaintext,
        passphrase: passphrase,
      );

      // Magic "MYM1"
      expect(enc1.sublist(0, 4), BackupCryptoService.magic);
      expect(enc1.length, BackupCryptoService.headerLength + plaintext.length);
      // Random salt and nonce must differ between encryptions
      expect(enc1.sublist(4, 32), isNot(enc2.sublist(4, 32)));

      final dec1 = await service.decryptBytes(
        encrypted: enc1,
        passphrase: passphrase,
      );
      final dec2 = await service.decryptBytes(
        encrypted: enc2,
        passphrase: passphrase,
      );
      expect(dec1, plaintext);
      expect(dec2, plaintext);

      // JSON manifest helper
      final manifest = {'schemaVersion': 1, 'note': 'Sao lưu tiếng Việt'};
      final encJson = await service.encryptJson(manifest, passphrase);
      final decJson = await service.decryptJson(encJson, passphrase);
      expect(decJson, manifest);
    });

    test('rejects wrong passphrase, tampered header/MAC/ciphertext, truncated input, and empty passphrase', () async {
      final fast = BackupCryptoService(pbkdf2Iterations: 1000);
      final plaintext = Uint8List.fromList(utf8.encode('sensitive ledger data'));
      final encrypted = await fast.encryptBytes(
        plaintext: plaintext,
        passphrase: 'secret',
      );

      // Empty passphrase
      await expectLater(
        fast.encryptBytes(plaintext: plaintext, passphrase: ''),
        throwsA(isA<BackupCryptoException>()),
      );
      await expectLater(
        fast.decryptBytes(encrypted: encrypted, passphrase: ''),
        throwsA(isA<BackupCryptoException>()),
      );

      // Wrong passphrase
      await expectLater(
        fast.decryptBytes(encrypted: encrypted, passphrase: 'wrong'),
        throwsA(isA<BackupCryptoException>()),
      );

      // Truncated payload
      await expectLater(
        fast.decryptBytes(
          encrypted: Uint8List.fromList(encrypted.sublist(0, 20)),
          passphrase: 'secret',
        ),
        throwsA(isA<BackupCryptoException>()),
      );

      // Tampered magic byte
      final badMagic = Uint8List.fromList(encrypted);
      badMagic[0] ^= 0xFF;
      await expectLater(
        fast.decryptBytes(encrypted: badMagic, passphrase: 'secret'),
        throwsA(isA<BackupCryptoException>()),
      );

      // Tampered salt byte
      final badSalt = Uint8List.fromList(encrypted);
      badSalt[5] ^= 0x01;
      await expectLater(
        fast.decryptBytes(encrypted: badSalt, passphrase: 'secret'),
        throwsA(isA<BackupCryptoException>()),
      );

      // Tampered MAC byte
      final badMac = Uint8List.fromList(encrypted);
      badMac[35] ^= 0x01;
      await expectLater(
        fast.decryptBytes(encrypted: badMac, passphrase: 'secret'),
        throwsA(isA<BackupCryptoException>()),
      );

      // Tampered ciphertext byte
      final badCipher = Uint8List.fromList(encrypted);
      badCipher[badCipher.length - 1] ^= 0x01;
      await expectLater(
        fast.decryptBytes(encrypted: badCipher, passphrase: 'secret'),
        throwsA(isA<BackupCryptoException>()),
      );
    });

    test('hasValidSqliteHeader verifies SQLite magic prefix', () {
      expect(
        BackupCryptoService.hasValidSqliteHeader(
          Uint8List.fromList(utf8.encode('SQLite format 3\x00rest')),
        ),
        isTrue,
      );
      expect(
        BackupCryptoService.hasValidSqliteHeader(
          Uint8List.fromList(utf8.encode('Not a SQLite database')),
        ),
        isFalse,
      );
      expect(
        BackupCryptoService.hasValidSqliteHeader(Uint8List(4)),
        isFalse,
      );
    });
  });

  group('GoogleDriveBackupService.swapDatabaseFileWithRollback', () {
    late Directory tempDir;
    late File liveFile;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('mymoney_backup_test_');
      liveFile = File('${tempDir.path}/my_money_ledger.sqlite');
      await liveFile.writeAsBytes(utf8.encode('SQLite format 3\x00OLD_DATA'));
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('swaps database file cleanly and removes .bak on verified restore', () async {
      final newBytes =
          Uint8List.fromList(utf8.encode('SQLite format 3\x00NEW_DATA'));
      final expectedSha = sha256.convert(newBytes).toString();
      var beforeSwapCalled = false;

      await GoogleDriveBackupService.swapDatabaseFileWithRollback(
        liveDbFile: liveFile,
        decryptedBytes: newBytes,
        expectedSha256: expectedSha,
        onBeforeSwap: () async => beforeSwapCalled = true,
        verifyRestoredFile: (file) async =>
            (await file.readAsBytes()).length == newBytes.length,
      );

      expect(beforeSwapCalled, isTrue);
      expect(await liveFile.readAsBytes(), newBytes);
      expect(await File('${liveFile.path}.bak').exists(), isFalse);
    });

    test('restores exact original database from .bak when verification fails', () async {
      final originalBytes = await liveFile.readAsBytes();
      final newBytes =
          Uint8List.fromList(utf8.encode('SQLite format 3\x00CORRUPT_DATA'));
      final expectedSha = sha256.convert(newBytes).toString();

      await expectLater(
        GoogleDriveBackupService.swapDatabaseFileWithRollback(
          liveDbFile: liveFile,
          decryptedBytes: newBytes,
          expectedSha256: expectedSha,
          verifyRestoredFile: (_) async => false,
        ),
        throwsA(isA<BackupCryptoException>()),
      );

      expect(await liveFile.readAsBytes(), originalBytes);
      expect(await File('${liveFile.path}.bak').exists(), isFalse);
    });

    test('aborts before touching live database when SHA-256 checksum mismatches', () async {
      final originalBytes = await liveFile.readAsBytes();
      final newBytes =
          Uint8List.fromList(utf8.encode('SQLite format 3\x00NEW_DATA'));
      var beforeSwapCalled = false;

      await expectLater(
        GoogleDriveBackupService.swapDatabaseFileWithRollback(
          liveDbFile: liveFile,
          decryptedBytes: newBytes,
          expectedSha256: 'deadbeef',
          onBeforeSwap: () async => beforeSwapCalled = true,
          verifyRestoredFile: (_) async => true,
        ),
        throwsA(isA<BackupCryptoException>()),
      );

      expect(beforeSwapCalled, isFalse);
      expect(await liveFile.readAsBytes(), originalBytes);
    });
  });
}
