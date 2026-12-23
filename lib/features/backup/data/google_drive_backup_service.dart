import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../data/db/app_database.dart';
import 'backup_crypto_service.dart';

const String _kAutoBackupUniqueName = 'com.mymoney.app.auto_backup';
const String _kAutoBackupTaskName = 'myMoneyAutoBackupTask';

const String _kPrefAutoBackupEnabled = 'backup.auto_enabled';
const String _kPrefLastBackupIso = 'backup.last_backup_iso';
const String _kPrefAutoPassphrase = 'backup.auto_passphrase';

@pragma('vm:entry-point')
void myMoneyBackupCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != _kAutoBackupTaskName) {
      return Future.value(true);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_kPrefAutoBackupEnabled) ?? false;
      final passphrase = prefs.getString(_kPrefAutoPassphrase) ?? '';
      if (!enabled || passphrase.isEmpty) {
        return true;
      }

      final db = AppDatabase();
      try {
        final service = GoogleDriveBackupService(
          db: db,
          crypto: BackupCryptoService(),
          prefs: prefs,
        );
        final account = await service.signInSilently();
        if (account == null) {
          return true;
        }
        await service.backupToDrive(passphrase: passphrase);
        return true;
      } finally {
        await db.close();
      }
    } catch (_) {
      return false;
    }
  });
}

class BackupScheduler {
  BackupScheduler._();

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  static Future<void> initialize() async {
    if (!isSupported) return;
    try {
      await Workmanager().initialize(myMoneyBackupCallbackDispatcher);
    } catch (_) {
      // Safe fallback if native plugin isn't ready
    }
  }

  static Future<void> setAutoBackupEnabled(
    bool enabled, {
    int frequencyHours = 24,
  }) async {
    if (!isSupported) return;
    try {
      if (enabled) {
        await Workmanager().registerPeriodicTask(
          _kAutoBackupUniqueName,
          _kAutoBackupTaskName,
          frequency: Duration(hours: frequencyHours.clamp(1, 168)),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
          constraints: Constraints(networkType: NetworkType.connected),
        );
      } else {
        await Workmanager().cancelByUniqueName(_kAutoBackupUniqueName);
      }
    } catch (_) {
      // Safe fallback if Workmanager isn't available
    }
  }
}

class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.createdAt,
    required this.ledgerSizeBytes,
    required this.ledgerSha256,
    required this.receiptHashes,
    required this.transactionCount,
    required this.accountCount,
  });

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    final rawReceipts = json['receiptHashes'];
    return BackupManifest(
      formatVersion: (json['formatVersion'] as num?)?.toInt() ?? 1,
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now().toUtc(),
      ledgerSizeBytes: (json['ledgerSizeBytes'] as num?)?.toInt() ?? 0,
      ledgerSha256: (json['ledgerSha256'] ?? '').toString(),
      receiptHashes: rawReceipts is List
          ? rawReceipts.map((e) => e.toString()).toList()
          : const [],
      transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
      accountCount: (json['accountCount'] as num?)?.toInt() ?? 0,
    );
  }

  final int formatVersion;
  final int schemaVersion;
  final DateTime createdAt;
  final int ledgerSizeBytes;
  final String ledgerSha256;
  final List<String> receiptHashes;
  final int transactionCount;
  final int accountCount;

  Map<String, dynamic> toJson() {
    return {
      'formatVersion': formatVersion,
      'schemaVersion': schemaVersion,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'ledgerSizeBytes': ledgerSizeBytes,
      'ledgerSha256': ledgerSha256,
      'receiptHashes': receiptHashes,
      'transactionCount': transactionCount,
      'accountCount': accountCount,
    };
  }
}

class BackupRunResult {
  const BackupRunResult({
    required this.backedUpAt,
    required this.uploadedReceipts,
    required this.totalReceipts,
    required this.ledgerSizeBytes,
  });

  final DateTime backedUpAt;
  final int uploadedReceipts;
  final int totalReceipts;
  final int ledgerSizeBytes;
}

class RestoreRunResult {
  const RestoreRunResult({
    required this.manifest,
    required this.restoredReceipts,
  });

  final BackupManifest manifest;
  final int restoredReceipts;
}

class BackupRemoteStatus {
  const BackupRemoteStatus({
    required this.hasRemoteBackup,
    this.lastModified,
    this.ledgerEncryptedBytes,
  });

  final bool hasRemoteBackup;
  final DateTime? lastModified;
  final int? ledgerEncryptedBytes;
}

class _GoogleAuthClient extends http.BaseClient {
  _GoogleAuthClient(this._headers);

  final Map<String, String> _headers;
  final http.Client _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}

class GoogleDriveBackupService {
  GoogleDriveBackupService({
    required this._db,
    required this._crypto,
    required this._prefs,
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ??
            GoogleSignIn(scopes: const [drive.DriveApi.driveAppdataScope]);

  static const String _ledgerFileName = 'ledger.db.enc';
  static const String _manifestFileName = 'manifest.json.enc';

  final AppDatabase _db;
  final BackupCryptoService _crypto;
  final SharedPreferences _prefs;
  final GoogleSignIn _googleSignIn;

  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;

  bool get isAutoBackupEnabled =>
      _prefs.getBool(_kPrefAutoBackupEnabled) ?? false;

  String get savedPassphrase => _prefs.getString(_kPrefAutoPassphrase) ?? '';

  DateTime? get lastBackupTime {
    final raw = _prefs.getString(_kPrefLastBackupIso);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> setAutoBackupPreference({
    required bool enabled,
    String? passphrase,
  }) async {
    await _prefs.setBool(_kPrefAutoBackupEnabled, enabled);
    if (enabled && passphrase != null && passphrase.isNotEmpty) {
      await _prefs.setString(_kPrefAutoPassphrase, passphrase);
    } else if (!enabled) {
      await _prefs.remove(_kPrefAutoPassphrase);
    }
    await BackupScheduler.setAutoBackupEnabled(enabled);
  }

  Future<GoogleSignInAccount?> signIn() => _googleSignIn.signIn();

  Future<GoogleSignInAccount?> signInSilently() =>
      _googleSignIn.signInSilently();

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await setAutoBackupPreference(enabled: false);
  }

  Future<({drive.DriveApi api, _GoogleAuthClient client})>
      _createDriveApi() async {
    final account =
        _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();
    if (account == null) {
      throw const BackupCryptoException('Please sign in to Google Drive first.');
    }
    final headers = await account.authHeaders;
    final client = _GoogleAuthClient(headers);
    return (api: drive.DriveApi(client), client: client);
  }

  Future<Map<String, drive.File>> _listAppDataFiles(drive.DriveApi api) async {
    final map = <String, drive.File>{};
    String? pageToken;
    do {
      final list = await api.files.list(
        spaces: 'appDataFolder',
        pageSize: 100,
        pageToken: pageToken,
        $fields: 'nextPageToken, files(id, name, modifiedTime, size)',
      );
      for (final file in list.files ?? const <drive.File>[]) {
        final name = file.name;
        if (name != null && file.id != null) {
          map[name] = file;
        }
      }
      pageToken = list.nextPageToken;
    } while (pageToken != null && pageToken.isNotEmpty);
    return map;
  }

  Future<void> _upsertDriveFile({
    required drive.DriveApi api,
    required Map<String, drive.File> existing,
    required String name,
    required Uint8List bytes,
  }) async {
    final media = drive.Media(
      Stream<List<int>>.value(bytes),
      bytes.length,
      contentType: 'application/octet-stream',
    );
    final existingFile = existing[name];
    if (existingFile?.id != null) {
      await api.files.update(
        drive.File(),
        existingFile!.id!,
        uploadMedia: media,
      );
    } else {
      await api.files.create(
        drive.File()
          ..name = name
          ..parents = const ['appDataFolder'],
        uploadMedia: media,
      );
    }
  }

  Future<Uint8List> _downloadDriveFile(
    drive.DriveApi api,
    String fileId,
  ) async {
    final response = await api.files.get(
      fileId,
      downloadOptions: drive.DownloadOptions.fullMedia,
    );
    if (response is! drive.Media) {
      throw const BackupCryptoException('Unexpected Drive download response.');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      builder.add(chunk);
    }
    return builder.toBytes();
  }

  Future<BackupRemoteStatus> checkRemoteStatus() async {
    final bundle = await _createDriveApi();
    try {
      final files = await _listAppDataFiles(bundle.api);
      final ledgerFile = files[_ledgerFileName];
      if (ledgerFile == null) {
        return const BackupRemoteStatus(hasRemoteBackup: false);
      }
      return BackupRemoteStatus(
        hasRemoteBackup: true,
        lastModified: ledgerFile.modifiedTime?.toLocal(),
        ledgerEncryptedBytes: int.tryParse(ledgerFile.size ?? ''),
      );
    } finally {
      bundle.client.close();
    }
  }

  Future<BackupRunResult> backupToDrive({required String passphrase}) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoException('Passphrase cannot be empty.');
    }

    final bundle = await _createDriveApi();
    File? snapshotFile;
    try {
      final tempDir = await getTemporaryDirectory();
      final snapshotPath = p.join(
        tempDir.path,
        'mymoney_snapshot_${DateTime.now().millisecondsSinceEpoch}.sqlite',
      );
      snapshotFile = File(snapshotPath);
      final escapedPath = snapshotPath.replaceAll("'", "''");
      await _db.customStatement("VACUUM INTO '$escapedPath'");

      final ledgerBytes = await snapshotFile.readAsBytes();
      final ledgerSha = sha256.convert(ledgerBytes).toString();
      final encryptedLedger = await _crypto.encryptBytes(
        plaintext: ledgerBytes,
        passphrase: passphrase,
      );

      final txs = await _db.select(_db.transactions).get();
      final accounts = await _db.select(_db.accounts).get();
      final existingFiles = await _listAppDataFiles(bundle.api);

      final receiptHashes = <String>[];
      var uploadedReceipts = 0;
      for (final tx in txs) {
        final hash = tx.receiptHash;
        final path = tx.receiptLocalPath;
        if (hash == null || hash.isEmpty || path == null || path.isEmpty) {
          continue;
        }
        if (receiptHashes.contains(hash)) continue;
        receiptHashes.add(hash);

        final remoteName = 'receipt_$hash.enc';
        if (existingFiles.containsKey(remoteName)) continue;

        final file = File(path);
        if (!await file.exists()) continue;
        final rawReceipt = await file.readAsBytes();
        final encReceipt = await _crypto.encryptBytes(
          plaintext: rawReceipt,
          passphrase: passphrase,
        );
        await _upsertDriveFile(
          api: bundle.api,
          existing: existingFiles,
          name: remoteName,
          bytes: encReceipt,
        );
        uploadedReceipts++;
      }

      final now = DateTime.now().toUtc();
      final manifest = BackupManifest(
        formatVersion: 1,
        schemaVersion: _db.schemaVersion,
        createdAt: now,
        ledgerSizeBytes: ledgerBytes.length,
        ledgerSha256: ledgerSha,
        receiptHashes: receiptHashes,
        transactionCount: txs.length,
        accountCount: accounts.length,
      );
      final encryptedManifest =
          await _crypto.encryptJson(manifest.toJson(), passphrase);

      await _upsertDriveFile(
        api: bundle.api,
        existing: existingFiles,
        name: _ledgerFileName,
        bytes: encryptedLedger,
      );
      await _upsertDriveFile(
        api: bundle.api,
        existing: existingFiles,
        name: _manifestFileName,
        bytes: encryptedManifest,
      );

      await _prefs.setString(_kPrefLastBackupIso, now.toIso8601String());

      return BackupRunResult(
        backedUpAt: now.toLocal(),
        uploadedReceipts: uploadedReceipts,
        totalReceipts: receiptHashes.length,
        ledgerSizeBytes: ledgerBytes.length,
      );
    } finally {
      bundle.client.close();
      if (snapshotFile != null && await snapshotFile.exists()) {
        await snapshotFile.delete();
      }
    }
  }

  Future<RestoreRunResult> restoreFromDrive({
    required String passphrase,
  }) async {
    if (passphrase.isEmpty) {
      throw const BackupCryptoException('Passphrase cannot be empty.');
    }

    final bundle = await _createDriveApi();
    try {
      final files = await _listAppDataFiles(bundle.api);
      final manifestFile = files[_manifestFileName];
      final ledgerFile = files[_ledgerFileName];
      if (manifestFile?.id == null || ledgerFile?.id == null) {
        throw const BackupCryptoException('No backup found on Google Drive.');
      }

      final encryptedManifest =
          await _downloadDriveFile(bundle.api, manifestFile!.id!);
      final manifestMap =
          await _crypto.decryptJson(encryptedManifest, passphrase);
      final manifest = BackupManifest.fromJson(manifestMap);

      final encryptedLedger =
          await _downloadDriveFile(bundle.api, ledgerFile!.id!);
      final decryptedLedger = await _crypto.decryptBytes(
        encrypted: encryptedLedger,
        passphrase: passphrase,
      );

      if (!BackupCryptoService.hasValidSqliteHeader(decryptedLedger)) {
        throw const BackupCryptoException(
          'Restored file is not a valid SQLite database.',
        );
      }

      final docsDir = await getApplicationDocumentsDirectory();
      final liveDbFile = File(p.join(docsDir.path, 'my_money_ledger.sqlite'));

      await swapDatabaseFileWithRollback(
        liveDbFile: liveDbFile,
        decryptedBytes: decryptedLedger,
        expectedSha256: manifest.ledgerSha256,
        onBeforeSwap: () => _db.close(),
        verifyRestoredFile: (restoredFile) async {
          final bytes = await restoredFile.readAsBytes();
          return BackupCryptoService.hasValidSqliteHeader(bytes) &&
              sha256.convert(bytes).toString() == manifest.ledgerSha256;
        },
      );

      final receiptsDir = Directory(p.join(docsDir.path, 'receipts'));
      if (!await receiptsDir.exists()) {
        await receiptsDir.create(recursive: true);
      }
      var restoredReceipts = 0;
      for (final hash in manifest.receiptHashes) {
        final target = File(p.join(receiptsDir.path, '$hash.jpg'));
        if (await target.exists()) continue;
        final remote = files['receipt_$hash.enc'];
        if (remote?.id == null) continue;
        final enc = await _downloadDriveFile(bundle.api, remote!.id!);
        final clear =
            await _crypto.decryptBytes(encrypted: enc, passphrase: passphrase);
        await target.writeAsBytes(clear, flush: true);
        restoredReceipts++;
      }

      return RestoreRunResult(
        manifest: manifest,
        restoredReceipts: restoredReceipts,
      );
    } finally {
      bundle.client.close();
    }
  }

  /// Safely swaps [liveDbFile] with [decryptedBytes] after checking SHA-256
  /// and keeps a `.bak` copy until [verifyRestoredFile] succeeds.
  /// Restores `.bak` on any failure.
  static Future<void> swapDatabaseFileWithRollback({
    required File liveDbFile,
    required Uint8List decryptedBytes,
    required String expectedSha256,
    Future<void> Function()? onBeforeSwap,
    required Future<bool> Function(File restoredFile) verifyRestoredFile,
  }) async {
    final actualSha = sha256.convert(decryptedBytes).toString();
    if (actualSha != expectedSha256) {
      throw const BackupCryptoException(
        'Backup checksum mismatch — restore aborted before modifying local data.',
      );
    }

    if (onBeforeSwap != null) {
      await onBeforeSwap();
    }

    // Remove stale SQLite WAL/SHM sidecar files if present
    for (final suffix in const ['-wal', '-shm']) {
      final sidecar = File('${liveDbFile.path}$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }

    final bakFile = File('${liveDbFile.path}.bak');
    final hadExisting = await liveDbFile.exists();
    if (hadExisting) {
      await liveDbFile.copy(bakFile.path);
    }

    try {
      await liveDbFile.parent.create(recursive: true);
      await liveDbFile.writeAsBytes(decryptedBytes, flush: true);
      final ok = await verifyRestoredFile(liveDbFile);
      if (!ok) {
        throw const BackupCryptoException('Restored database failed verification.');
      }
      if (await bakFile.exists()) {
        await bakFile.delete();
      }
    } catch (e) {
      if (hadExisting && await bakFile.exists()) {
        await bakFile.copy(liveDbFile.path);
        await bakFile.delete();
      } else if (!hadExisting && await liveDbFile.exists()) {
        await liveDbFile.delete();
      }
      rethrow;
    }
  }
}
