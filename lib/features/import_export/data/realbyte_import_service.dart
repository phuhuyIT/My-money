import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';

class ImportRowError {
  const ImportRowError({
    required this.rowNumber,
    required this.message,
    required this.rawSummary,
  });

  final int rowNumber;
  final String message;
  final String rawSummary;
}

class PendingCategorySpec {
  const PendingCategorySpec({
    required this.type,
    required this.name,
    this.parentName,
  });

  final String type;
  final String name;
  final String? parentName;
}

class ParsedImportRow {
  const ParsedImportRow({
    required this.rowNumber,
    required this.type,
    required this.occurredAt,
    required this.amount,
    required this.accountName,
    this.toAccountName,
    this.categoryName,
    this.subcategoryName,
    required this.note,
    required this.dedupHash,
    required this.isDuplicate,
  });

  final int rowNumber;
  final String type; // expense | income | transfer
  final DateTime occurredAt;
  final int amount;
  final String accountName;
  final String? toAccountName;
  final String? categoryName;
  final String? subcategoryName;
  final String note;
  final String dedupHash;
  final bool isDuplicate;
}

class ImportPreview {
  const ImportPreview({
    required this.fileName,
    required this.totalDataRows,
    required this.rows,
    required this.errors,
    required this.skippedTransferInCount,
    required this.newAccountsToCreate,
    required this.newCategoriesToCreate,
  });

  final String fileName;
  final int totalDataRows;
  final List<ParsedImportRow> rows;
  final List<ImportRowError> errors;
  final int skippedTransferInCount;
  final List<String> newAccountsToCreate;
  final List<PendingCategorySpec> newCategoriesToCreate;

  List<ParsedImportRow> get importableRows =>
      rows.where((r) => !r.isDuplicate).toList();

  int get importableCount => rows.where((r) => !r.isDuplicate).length;
  int get duplicateCount => rows.where((r) => r.isDuplicate).length;
  int get expenseCount =>
      rows.where((r) => !r.isDuplicate && r.type == TransactionType.expense).length;
  int get incomeCount =>
      rows.where((r) => !r.isDuplicate && r.type == TransactionType.income).length;
  int get transferCount =>
      rows.where((r) => !r.isDuplicate && r.type == TransactionType.transfer).length;
}

class ImportCommitResult {
  const ImportCommitResult({
    required this.importedCount,
    required this.duplicateSkippedCount,
    required this.createdAccountsCount,
    required this.createdCategoriesCount,
  });

  final int importedCount;
  final int duplicateSkippedCount;
  final int createdAccountsCount;
  final int createdCategoriesCount;
}

class _ColumnMap {
  const _ColumnMap({
    this.dateIdx,
    this.accountIdx,
    this.categoryIdx,
    this.subcategoryIdx,
    this.noteIdx,
    this.descriptionIdx,
    this.amountIdx,
    this.typeIdx,
  });

  final int? dateIdx;
  final int? accountIdx;
  final int? categoryIdx;
  final int? subcategoryIdx;
  final int? noteIdx;
  final int? descriptionIdx;
  final int? amountIdx;
  final int? typeIdx;

  bool get hasRequiredColumns =>
      dateIdx != null &&
      accountIdx != null &&
      amountIdx != null &&
      typeIdx != null;
}

class RealbyteImportService {
  RealbyteImportService(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<ImportPreview> parseAndPreview({
    required Uint8List bytes,
    required String fileName,
  }) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.xlsx')) {
      return parseAndPreviewXlsx(bytes, fileName: fileName);
    }
    if (lower.endsWith('.csv')) {
      final text = utf8.decode(bytes, allowMalformed: true);
      return parseAndPreviewCsv(text, fileName: fileName);
    }
    throw FormatException('Unsupported file format: $fileName');
  }

  Future<ImportPreview> parseAndPreviewCsv(
    String csvContent, {
    String fileName = 'import.csv',
  }) async {
    var normalized = csvContent;
    if (normalized.startsWith('\uFEFF')) {
      normalized = normalized.substring(1);
    }
    normalized = normalized.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

    final rawRows = const CsvToListConverter(
      shouldParseNumbers: false,
      eol: '\n',
    ).convert(normalized);

    return _buildPreview(rawRows, fileName: fileName);
  }

  Future<ImportPreview> parseAndPreviewXlsx(
    Uint8List bytes, {
    String fileName = 'import.xlsx',
  }) async {
    final workbook = Excel.decodeBytes(bytes);
    Sheet? targetSheet;
    for (final sheet in workbook.tables.values) {
      if (sheet.rows.isNotEmpty) {
        targetSheet = sheet;
        break;
      }
    }
    if (targetSheet == null) {
      return ImportPreview(
        fileName: fileName,
        totalDataRows: 0,
        rows: const [],
        errors: const [],
        skippedTransferInCount: 0,
        newAccountsToCreate: const [],
        newCategoriesToCreate: const [],
      );
    }

    final rawRows = targetSheet.rows
        .map((row) => row.map<dynamic>((cell) => cell?.value).toList())
        .toList();

    return _buildPreview(rawRows, fileName: fileName);
  }

  Future<ImportPreview> _buildPreview(
    List<List<dynamic>> rawRows, {
    required String fileName,
  }) async {
    if (rawRows.isEmpty) {
      return ImportPreview(
        fileName: fileName,
        totalDataRows: 0,
        rows: const [],
        errors: const [],
        skippedTransferInCount: 0,
        newAccountsToCreate: const [],
        newCategoriesToCreate: const [],
      );
    }

    // Locate header row (skip any leading blank lines)
    var headerIndex = -1;
    for (var i = 0; i < rawRows.length; i++) {
      if (_isRowEmpty(rawRows[i])) continue;
      final candidate = _detectColumns(rawRows[i]);
      if (candidate.hasRequiredColumns) {
        headerIndex = i;
        break;
      }
    }

    if (headerIndex == -1) {
      throw const FormatException(
        'Missing required Realbyte headers (Date, Account, VND/Amount, Income/Expense).',
      );
    }

    final cols = _detectColumns(rawRows[headerIndex]);
    final existingAccounts = await _db.select(_db.accounts).get();
    final existingCategories = await _db.select(_db.categories).get();
    final existingHashes = await _loadExistingDedupHashes();

    final knownAccountKeys = <String>{
      for (final a in existingAccounts) a.name.trim().toLowerCase(),
    };
    final newAccounts = <String>[];

    // Key format for matching existing or pending categories:
    // main: "$type|root|$lowerName"
    // sub:  "$type|${parentLower}|$lowerName"
    final knownMainCatKeys = <String>{};
    final knownSubCatKeys = <String>{};
    final catById = {for (final c in existingCategories) c.id: c};

    for (final c in existingCategories) {
      if (c.parentId == null) {
        knownMainCatKeys.add(_mainCatKey(c.type, c.nameEn));
        knownMainCatKeys.add(_mainCatKey(c.type, c.nameVi));
      } else {
        final parent = catById[c.parentId!];
        if (parent != null) {
          knownSubCatKeys.add(_subCatKey(c.type, parent.nameEn, c.nameEn));
          knownSubCatKeys.add(_subCatKey(c.type, parent.nameVi, c.nameEn));
          knownSubCatKeys.add(_subCatKey(c.type, parent.nameEn, c.nameVi));
          knownSubCatKeys.add(_subCatKey(c.type, parent.nameVi, c.nameVi));
        }
      }
    }

    final pendingCategories = <PendingCategorySpec>[];
    final parsedRows = <ParsedImportRow>[];
    final errors = <ImportRowError>[];
    final occurrenceCounts = <String, int>{};
    var skippedTransferIn = 0;
    var totalDataRows = 0;

    for (var i = headerIndex + 1; i < rawRows.length; i++) {
      final raw = rawRows[i];
      if (_isRowEmpty(raw)) continue;
      totalDataRows++;
      final rowNumber = i + 1; // 1-based sheet row

      final rawDate = _cellAt(raw, cols.dateIdx);
      final rawAccount = _cellString(raw, cols.accountIdx);
      final rawCategory = _cellString(raw, cols.categoryIdx);
      final rawSubcategory = _cellString(raw, cols.subcategoryIdx);
      final rawNote = _cellString(raw, cols.noteIdx);
      final rawDesc = _cellString(raw, cols.descriptionIdx);
      final rawAmount = _cellAt(raw, cols.amountIdx);
      final rawType = _cellString(raw, cols.typeIdx);

      final summary = [rawDate, rawAccount, rawCategory, rawAmount, rawType]
          .where((v) => v != null && v.toString().trim().isNotEmpty)
          .join(' | ');

      final typeResult = _parseType(rawType);
      if (typeResult == 'skip_transfer_in') {
        skippedTransferIn++;
        continue;
      }
      if (typeResult == null) {
        errors.add(
          ImportRowError(
            rowNumber: rowNumber,
            message: 'Unknown transaction type: "$rawType"',
            rawSummary: summary,
          ),
        );
        continue;
      }

      final occurredAt = _parseDate(rawDate);
      if (occurredAt == null) {
        errors.add(
          ImportRowError(
            rowNumber: rowNumber,
            message: 'Invalid date: "$rawDate"',
            rawSummary: summary,
          ),
        );
        continue;
      }

      final amount = _parseVndAmount(rawAmount);
      if (amount == null || amount <= 0) {
        errors.add(
          ImportRowError(
            rowNumber: rowNumber,
            message: 'Invalid positive VND amount: "$rawAmount"',
            rawSummary: summary,
          ),
        );
        continue;
      }

      if (rawAccount.isEmpty) {
        errors.add(
          ImportRowError(
            rowNumber: rowNumber,
            message: 'Missing account name.',
            rawSummary: summary,
          ),
        );
        continue;
      }

      final note = _combineNotes(rawNote, rawDesc);
      String? toAccountName;
      String? categoryName;
      String? subcategoryName;

      if (typeResult == TransactionType.transfer) {
        // Realbyte Transfer-Out quirk: Account = source, Category = destination.
        if (rawCategory.isEmpty) {
          errors.add(
            ImportRowError(
              rowNumber: rowNumber,
              message: 'Transfer row is missing destination account in Category column.',
              rawSummary: summary,
            ),
          );
          continue;
        }
        if (rawCategory.toLowerCase() == rawAccount.toLowerCase()) {
          errors.add(
            ImportRowError(
              rowNumber: rowNumber,
              message: 'Transfer source and destination accounts cannot be identical.',
              rawSummary: summary,
            ),
          );
          continue;
        }
        toAccountName = rawCategory;
        categoryName = null;
        subcategoryName = null;

        final destKey = toAccountName.toLowerCase();
        if (knownAccountKeys.add(destKey)) {
          newAccounts.add(toAccountName);
        }
      } else {
        categoryName = rawCategory.isEmpty ? 'Other' : rawCategory;
        subcategoryName = rawSubcategory.isEmpty ? null : rawSubcategory;

        final mainKey = _mainCatKey(typeResult, categoryName);
        if (knownMainCatKeys.add(mainKey)) {
          pendingCategories.add(
            PendingCategorySpec(type: typeResult, name: categoryName),
          );
        }
        if (subcategoryName != null) {
          final subKey = _subCatKey(typeResult, categoryName, subcategoryName);
          if (knownSubCatKeys.add(subKey)) {
            pendingCategories.add(
              PendingCategorySpec(
                type: typeResult,
                name: subcategoryName,
                parentName: categoryName,
              ),
            );
          }
        }
      }

      final accKey = rawAccount.toLowerCase();
      if (knownAccountKeys.add(accKey)) {
        newAccounts.add(rawAccount);
      }

      final baseHashKey = _buildBaseDedupKey(
        type: typeResult,
        occurredAt: occurredAt,
        amount: amount,
        accountName: rawAccount,
        toAccountName: toAccountName,
        categoryName: categoryName,
        subcategoryName: subcategoryName,
        note: note,
      );
      final occIndex = occurrenceCounts[baseHashKey] ?? 0;
      occurrenceCounts[baseHashKey] = occIndex + 1;
      final dedupHash = sha256
          .convert(utf8.encode('$baseHashKey|$occIndex'))
          .toString();

      parsedRows.add(
        ParsedImportRow(
          rowNumber: rowNumber,
          type: typeResult,
          occurredAt: occurredAt,
          amount: amount,
          accountName: rawAccount,
          toAccountName: toAccountName,
          categoryName: categoryName,
          subcategoryName: subcategoryName,
          note: note,
          dedupHash: dedupHash,
          isDuplicate: existingHashes.contains(dedupHash),
        ),
      );
    }

    return ImportPreview(
      fileName: fileName,
      totalDataRows: totalDataRows,
      rows: parsedRows,
      errors: errors,
      skippedTransferInCount: skippedTransferIn,
      newAccountsToCreate: newAccounts,
      newCategoriesToCreate: pendingCategories,
    );
  }

  Future<ImportCommitResult> commitImport(ImportPreview preview) async {
    return _db.transaction(() async {
      final existingAccounts = await _db.select(_db.accounts).get();
      final existingCategories = await _db.select(_db.categories).get();
      final existingHashes = await _loadExistingDedupHashes();

      final accountIdByName = <String, String>{
        for (final a in existingAccounts) a.name.trim().toLowerCase(): a.id,
      };
      var nextAccSort = 0;
      for (final a in existingAccounts) {
        if (a.sortOrder > nextAccSort) nextAccSort = a.sortOrder;
      }

      var createdAccountsCount = 0;
      Future<String> ensureAccount(String name) async {
        final key = name.trim().toLowerCase();
        final existing = accountIdByName[key];
        if (existing != null) return existing;

        nextAccSort++;
        final id = _uuid.v4();
        final group = _inferAccountGroup(name);
        await _db.into(_db.accounts).insert(
              AccountsCompanion.insert(
                id: id,
                name: name.trim(),
                accountGroup: group,
                initialBalance: const Value(0),
                iconKey: Value(_iconForGroup(group)),
                colorValue: Value(_colorForGroup(group)),
                includeInNetWorth: const Value(true),
                sortOrder: Value(nextAccSort),
              ),
            );
        accountIdByName[key] = id;
        createdAccountsCount++;
        return id;
      }

      final mainCatIdByKey = <String, String>{};
      final subCatIdByKey = <String, String>{};
      final catById = {for (final c in existingCategories) c.id: c};
      var nextCatSort = 0;
      for (final c in existingCategories) {
        if (c.sortOrder > nextCatSort) nextCatSort = c.sortOrder;
      }

      for (final c in existingCategories) {
        if (c.parentId == null) {
          mainCatIdByKey[_mainCatKey(c.type, c.nameEn)] = c.id;
          mainCatIdByKey[_mainCatKey(c.type, c.nameVi)] = c.id;
        } else {
          final parent = catById[c.parentId!];
          if (parent != null) {
            subCatIdByKey[_subCatKey(c.type, parent.nameEn, c.nameEn)] = c.id;
            subCatIdByKey[_subCatKey(c.type, parent.nameVi, c.nameEn)] = c.id;
            subCatIdByKey[_subCatKey(c.type, parent.nameEn, c.nameVi)] = c.id;
            subCatIdByKey[_subCatKey(c.type, parent.nameVi, c.nameVi)] = c.id;
          }
        }
      }

      var createdCategoriesCount = 0;
      Future<String> ensureCategory({
        required String type,
        required String mainName,
        String? subName,
      }) async {
        final mainKey = _mainCatKey(type, mainName);
        var mainId = mainCatIdByKey[mainKey];
        if (mainId == null) {
          nextCatSort++;
          mainId = _uuid.v4();
          final colorVal =
              type == TransactionType.income ? 0xFF16A34A : 0xFF0F766E;
          await _db.into(_db.categories).insert(
                CategoriesCompanion.insert(
                  id: mainId,
                  parentId: const Value(null),
                  type: type,
                  nameEn: mainName.trim(),
                  nameVi: mainName.trim(),
                  iconKey: Value(
                    type == TransactionType.income ? 'payments' : 'category',
                  ),
                  colorValue: Value(colorVal),
                  sortOrder: Value(nextCatSort),
                ),
              );
          mainCatIdByKey[mainKey] = mainId;
          createdCategoriesCount++;
        }

        if (subName == null || subName.trim().isEmpty) {
          return mainId;
        }

        final subKey = _subCatKey(type, mainName, subName);
        var subId = subCatIdByKey[subKey];
        if (subId == null) {
          nextCatSort++;
          subId = _uuid.v4();
          final parentColor =
              type == TransactionType.income ? 0xFF16A34A : 0xFF0F766E;
          await _db.into(_db.categories).insert(
                CategoriesCompanion.insert(
                  id: subId,
                  parentId: Value(mainId),
                  type: type,
                  nameEn: subName.trim(),
                  nameVi: subName.trim(),
                  iconKey: const Value('category'),
                  colorValue: Value(parentColor),
                  sortOrder: Value(nextCatSort),
                ),
              );
          subCatIdByKey[subKey] = subId;
          createdCategoriesCount++;
        }
        return subId;
      }

      var importedCount = 0;
      var duplicateSkippedCount = 0;
      final now = DateTime.now();

      for (final row in preview.rows) {
        if (existingHashes.contains(row.dedupHash)) {
          duplicateSkippedCount++;
          continue;
        }

        final accountId = await ensureAccount(row.accountName);
        String? toAccountId;
        String? categoryId;

        if (row.type == TransactionType.transfer) {
          toAccountId = await ensureAccount(row.toAccountName!);
          categoryId = null;
        } else {
          categoryId = await ensureCategory(
            type: row.type,
            mainName: row.categoryName ?? 'Other',
            subName: row.subcategoryName,
          );
        }

        await _db.into(_db.transactions).insert(
              TransactionsCompanion.insert(
                id: _uuid.v4(),
                type: row.type,
                amount: row.amount,
                accountId: accountId,
                toAccountId: Value(toAccountId),
                categoryId: Value(categoryId),
                occurredAt: row.occurredAt,
                note: Value(row.note),
                source: const Value(TransactionSource.import),
                dedupHash: Value(row.dedupHash),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        existingHashes.add(row.dedupHash);
        importedCount++;
      }

      return ImportCommitResult(
        importedCount: importedCount,
        duplicateSkippedCount: duplicateSkippedCount,
        createdAccountsCount: createdAccountsCount,
        createdCategoriesCount: createdCategoriesCount,
      );
    });
  }

  Future<Set<String>> _loadExistingDedupHashes() async {
    final rows = await (_db.selectOnly(_db.transactions)
          ..addColumns([_db.transactions.dedupHash])
          ..where(_db.transactions.dedupHash.isNotNull()))
        .get();
    return {
      for (final r in rows)
        if (r.read(_db.transactions.dedupHash) case final String h) h,
    };
  }

  _ColumnMap _detectColumns(List<dynamic> headerRow) {
    int? dateIdx;
    int? accountIdx;
    int? categoryIdx;
    int? subcategoryIdx;
    int? noteIdx;
    int? descriptionIdx;
    int? amountIdx;
    int? amountPriority = 999;
    int? typeIdx;

    for (var i = 0; i < headerRow.length; i++) {
      final h = _valueToPlainText(headerRow[i]).trim().toLowerCase();
      if (h.isEmpty) continue;

      if (dateIdx == null &&
          const {'date', 'ngày', 'thời gian', 'datetime', 'period'}.contains(h)) {
        dateIdx = i;
      } else if (accountIdx == null &&
          const {'account', 'accounts', 'tài khoản'}.contains(h)) {
        accountIdx = i;
      } else if (categoryIdx == null &&
          const {'category', 'danh mục', 'hạng mục'}.contains(h)) {
        categoryIdx = i;
      } else if (subcategoryIdx == null &&
          const {
            'subcategory',
            'sub category',
            'sub-category',
            'danh mục con',
            'hạng mục con',
          }.contains(h)) {
        subcategoryIdx = i;
      } else if (noteIdx == null &&
          const {'note', 'notes', 'ghi chú', 'title'}.contains(h)) {
        noteIdx = i;
      } else if (descriptionIdx == null &&
          const {'description', 'mô tả', 'detail', 'details'}.contains(h)) {
        descriptionIdx = i;
      } else if (typeIdx == null &&
          const {
            'income/expense',
            'income / expense',
            'type',
            'loại',
            'thu/chi',
          }.contains(h)) {
        typeIdx = i;
      } else {
        final p = switch (h) {
          'vnd' || 'vnđ' => 1,
          'số tiền' => 2,
          'amount' => 3,
          'total' || 'value' => 4,
          _ => 999,
        };
        if (p < amountPriority!) {
          amountPriority = p;
          amountIdx = i;
        }
      }
    }

    return _ColumnMap(
      dateIdx: dateIdx,
      accountIdx: accountIdx,
      categoryIdx: categoryIdx,
      subcategoryIdx: subcategoryIdx,
      noteIdx: noteIdx,
      descriptionIdx: descriptionIdx,
      amountIdx: amountIdx,
      typeIdx: typeIdx,
    );
  }

  bool _isRowEmpty(List<dynamic> row) {
    for (final cell in row) {
      if (_valueToPlainText(cell).trim().isNotEmpty) return false;
    }
    return true;
  }

  dynamic _cellAt(List<dynamic> row, int? idx) {
    if (idx == null || idx < 0 || idx >= row.length) return null;
    return row[idx];
  }

  String _cellString(List<dynamic> row, int? idx) {
    return _valueToPlainText(_cellAt(row, idx)).trim();
  }

  String _valueToPlainText(dynamic value) {
    if (value == null) return '';
    if (value is TextCellValue) {
      return value.toString();
    }
    if (value is DateTimeCellValue) {
      return value.asDateTimeLocal().toIso8601String();
    }
    if (value is DateCellValue) {
      return value.asDateTimeLocal().toIso8601String();
    }
    if (value is IntCellValue) {
      return value.value.toString();
    }
    if (value is DoubleCellValue) {
      return value.value.toString();
    }
    if (value is FormulaCellValue) {
      return value.formula;
    }
    return value.toString();
  }

  String? _parseType(String raw) {
    final normalized = raw.trim().toLowerCase();
    switch (normalized) {
      case 'expense':
      case 'exp.':
      case 'exp':
      case 'chi':
      case 'chi tiêu':
        return TransactionType.expense;
      case 'income':
      case 'inc.':
      case 'inc':
      case 'thu':
      case 'thu nhập':
        return TransactionType.income;
      case 'transfer-out':
      case 'transfer out':
      case 'transfer':
      case 'chuyển khoản':
      case 'chuyển đi':
      case 'chuyển tiền':
        return TransactionType.transfer;
      case 'transfer-in':
      case 'transfer in':
      case 'chuyển đến':
        return 'skip_transfer_in';
      default:
        return null;
    }
  }

  DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTimeCellValue) {
      return DateTime(
        raw.year,
        raw.month,
        raw.day,
        raw.hour,
        raw.minute,
        raw.second,
      );
    }
    if (raw is DateCellValue) {
      return DateTime(raw.year, raw.month, raw.day);
    }
    if (raw is DateTime) {
      return raw;
    }
    if (raw is IntCellValue) {
      return _fromExcelSerial(raw.value.toDouble());
    }
    if (raw is DoubleCellValue) {
      return _fromExcelSerial(raw.value);
    }

    final text = _valueToPlainText(raw).trim();
    if (text.isEmpty) return null;

    // ISO-8601 (e.g. 2026-12-10 or 2026-12-10 14:30:00 or 2026-12-10T14:30:00)
    final isoParsed = DateTime.tryParse(text);
    if (isoParsed != null) {
      return DateTime(
        isoParsed.year,
        isoParsed.month,
        isoParsed.day,
        isoParsed.hour,
        isoParsed.minute,
        isoParsed.second,
      );
    }

    // yyyy/MM/dd [HH:mm[:ss]]
    final ymdMatch = RegExp(
      r'^(\d{4})[/-](\d{1,2})[/-](\d{1,2})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?$',
    ).firstMatch(text);
    if (ymdMatch != null) {
      return _safeDate(
        int.parse(ymdMatch.group(1)!),
        int.parse(ymdMatch.group(2)!),
        int.parse(ymdMatch.group(3)!),
        int.tryParse(ymdMatch.group(4) ?? '0') ?? 0,
        int.tryParse(ymdMatch.group(5) ?? '0') ?? 0,
        int.tryParse(ymdMatch.group(6) ?? '0') ?? 0,
      );
    }

    // dd/MM/yyyy or MM/dd/yyyy (prefer dd/MM/yyyy unless second part > 12)
    final dmyMatch = RegExp(
      r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?$',
    ).firstMatch(text);
    if (dmyMatch != null) {
      final p1 = int.parse(dmyMatch.group(1)!);
      final p2 = int.parse(dmyMatch.group(2)!);
      final year = int.parse(dmyMatch.group(3)!);
      final hour = int.tryParse(dmyMatch.group(4) ?? '0') ?? 0;
      final minute = int.tryParse(dmyMatch.group(5) ?? '0') ?? 0;
      final second = int.tryParse(dmyMatch.group(6) ?? '0') ?? 0;

      if (p2 > 12 && p1 <= 12) {
        return _safeDate(year, p1, p2, hour, minute, second);
      }
      return _safeDate(year, p2, p1, hour, minute, second);
    }

    // Numeric Excel serial date encoded as text
    final serial = double.tryParse(text);
    if (serial != null && serial > 20000 && serial < 90000) {
      return _fromExcelSerial(serial);
    }

    return null;
  }

  DateTime? _fromExcelSerial(double serial) {
    if (serial <= 0 || !serial.isFinite) return null;
    final epoch = DateTime(1899, 12, 30);
    final totalSeconds = (serial * 86400).round();
    return epoch.add(Duration(seconds: totalSeconds));
  }

  DateTime? _safeDate(int y, int m, int d, int h, int min, int s) {
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    final dt = DateTime(y, m, d, h, min, s);
    if (dt.year != y || dt.month != m || dt.day != d) return null;
    return dt;
  }

  int? _parseVndAmount(dynamic raw) {
    if (raw == null) return null;
    if (raw is IntCellValue) {
      return raw.value.abs();
    }
    if (raw is DoubleCellValue) {
      if (!raw.value.isFinite) return null;
      return raw.value.abs().round();
    }
    if (raw is num) {
      if (!raw.isFinite) return null;
      return raw.abs().round();
    }

    var text = _valueToPlainText(raw).trim();
    if (text.isEmpty) return null;

    // Strip currency labels, spaces, and sign
    text = text
        .replaceAll(RegExp(r'(vnd|vnđ|đ|₫)', caseSensitive: false), '')
        .replaceAll(RegExp(r'[\s+]'), '');
    if (text.startsWith('-')) {
      text = text.substring(1);
    }
    if (text.isEmpty) return null;

    // Reject anything containing non-digit/separator characters
    if (!RegExp(r'^[\d.,]+$').hasMatch(text)) {
      return null;
    }

    final hasDot = text.contains('.');
    final hasComma = text.contains(',');

    if (hasDot && hasComma) {
      final lastDot = text.lastIndexOf('.');
      final lastComma = text.lastIndexOf(',');
      if (lastComma > lastDot) {
        // European/VN style: 1.250.000,00
        final decimalLen = text.length - lastComma - 1;
        final integerPart = decimalLen <= 2 ? text.substring(0, lastComma) : text;
        return int.tryParse(integerPart.replaceAll(RegExp(r'[.,]'), ''));
      } else {
        // US style: 1,250,000.00
        final decimalLen = text.length - lastDot - 1;
        final integerPart = decimalLen <= 2 ? text.substring(0, lastDot) : text;
        return int.tryParse(integerPart.replaceAll(RegExp(r'[.,]'), ''));
      }
    }

    if (hasDot || hasComma) {
      final sep = hasDot ? '.' : ',';
      final parts = text.split(sep);
      if (parts.length == 2 && parts[1].length <= 2 && parts[0].isNotEmpty) {
        // Single decimal suffix e.g. "150000.00" or "50000,0"
        return int.tryParse(parts[0]);
      }
      // Thousands grouping e.g. "150.000" or "1,250,000"
      return int.tryParse(text.replaceAll(sep, ''));
    }

    return int.tryParse(text);
  }

  String _combineNotes(String note, String description) {
    final a = note.trim();
    final b = description.trim();
    if (a.isEmpty) return b;
    if (b.isEmpty) return a;
    if (a.toLowerCase() == b.toLowerCase()) return a;
    return '$a - $b';
  }

  String _mainCatKey(String type, String name) =>
      '$type|root|${name.trim().toLowerCase()}';

  String _subCatKey(String type, String parentName, String childName) =>
      '$type|${parentName.trim().toLowerCase()}|${childName.trim().toLowerCase()}';

  String _buildBaseDedupKey({
    required String type,
    required DateTime occurredAt,
    required int amount,
    required String accountName,
    String? toAccountName,
    String? categoryName,
    String? subcategoryName,
    required String note,
  }) {
    final isoSec =
        '${occurredAt.year.toString().padLeft(4, '0')}-${occurredAt.month.toString().padLeft(2, '0')}-${occurredAt.day.toString().padLeft(2, '0')}T${occurredAt.hour.toString().padLeft(2, '0')}:${occurredAt.minute.toString().padLeft(2, '0')}:${occurredAt.second.toString().padLeft(2, '0')}';
    return 'v1|$type|$isoSec|$amount|${accountName.trim().toLowerCase()}|${(toAccountName ?? '').trim().toLowerCase()}|${(categoryName ?? '').trim().toLowerCase()}|${(subcategoryName ?? '').trim().toLowerCase()}|${note.trim().toLowerCase()}';
  }

  String _inferAccountGroup(String name) {
    final lower = name.trim().toLowerCase();
    if (lower.contains('cash') || lower.contains('tiền mặt')) {
      return AccountGroup.cash;
    }
    if (lower.contains('momo') ||
        lower.contains('zalo') ||
        lower.contains('vnpay') ||
        lower.contains('wallet') ||
        lower.contains('ví')) {
      return AccountGroup.ewallet;
    }
    if (lower.contains('saving') || lower.contains('tiết kiệm')) {
      return AccountGroup.savings;
    }
    return AccountGroup.bank;
  }

  String _iconForGroup(String group) {
    switch (group) {
      case AccountGroup.cash:
        return 'wallet';
      case AccountGroup.ewallet:
        return 'smartphone';
      case AccountGroup.savings:
        return 'savings';
      default:
        return 'account_balance';
    }
  }

  int _colorForGroup(String group) {
    switch (group) {
      case AccountGroup.cash:
        return 0xFF16A34A;
      case AccountGroup.ewallet:
        return 0xFFDB2777;
      case AccountGroup.savings:
        return 0xFF7C3AED;
      default:
        return 0xFF0284C7;
    }
  }
}
