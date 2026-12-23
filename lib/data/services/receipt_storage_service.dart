import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ReceiptStorageService {
  ReceiptStorageService({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  Future<Directory> _receiptsDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docsDir.path, 'receipts'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Compresses [sourcePath] into `<appDocs>/receipts/<uuid>.jpg` and computes its SHA-256 hash.
  Future<({String localPath, String sha256Hash})> saveCompressedReceipt(
    String sourcePath,
  ) async {
    final dir = await _receiptsDirectory();
    final targetPath = p.join(dir.path, '${_uuid.v4()}.jpg');

    File savedFile;
    try {
      final compressed = await FlutterImageCompress.compressAndGetFile(
        sourcePath,
        targetPath,
        minWidth: 1280,
        minHeight: 1280,
        quality: 75,
      );
      if (compressed != null) {
        savedFile = File(compressed.path);
      } else {
        savedFile = await File(sourcePath).copy(targetPath);
      }
    } catch (_) {
      // Fallback when platform image compression isn't registered (e.g., tests/desktop)
      savedFile = await File(sourcePath).copy(targetPath);
    }

    final bytes = await savedFile.readAsBytes();
    final hash = sha256.convert(bytes).toString();
    return (localPath: savedFile.path, sha256Hash: hash);
  }

  Future<void> deleteReceipt(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup
    }
  }
}
