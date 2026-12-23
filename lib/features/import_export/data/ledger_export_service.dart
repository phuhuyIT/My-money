import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../data/models/stats_budget_models.dart';

class LedgerExportService {
  LedgerExportService(this._db);

  final AppDatabase _db;

  static const _headers = <String>[
    'Date',
    'Account',
    'Category',
    'Subcategory',
    'Note',
    'VND',
    'Income/Expense',
  ];

  static final _dateFmt = DateFormat('yyyy-MM-dd HH:mm:ss');

  Future<List<List<dynamic>>> _buildExportRows({
    DateRangePeriod? range,
    String localeCode = 'en',
  }) async {
    final txQuery = _db.select(_db.transactions)
      ..orderBy([
        (t) => OrderingTerm.asc(t.occurredAt),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    if (range != null) {
      txQuery.where(
        (t) =>
            t.occurredAt.isBiggerOrEqualValue(range.start) &
            t.occurredAt.isSmallerThanValue(range.endExclusive),
      );
    }

    final txs = await txQuery.get();
    final accounts = await _db.select(_db.accounts).get();
    final categories = await _db.select(_db.categories).get();

    final accMap = {for (final a in accounts) a.id: a};
    final catMap = {for (final c in categories) c.id: c};

    String catName(MoneyCategory? c) {
      if (c == null) return '';
      return localeCode == 'vi' ? c.nameVi : c.nameEn;
    }

    final rows = <List<dynamic>>[_headers];
    for (final tx in txs) {
      final accName = accMap[tx.accountId]?.name ?? tx.accountId;
      final dateStr = _dateFmt.format(tx.occurredAt);

      if (tx.type == TransactionType.transfer) {
        final toAccName =
            tx.toAccountId != null ? (accMap[tx.toAccountId!]?.name ?? '') : '';
        rows.add([
          dateStr,
          accName,
          toAccName,
          '',
          tx.note,
          tx.amount,
          'Transfer-Out',
        ]);
      } else if (tx.type == TransactionType.adjustment) {
        rows.add([
          dateStr,
          accName,
          'Balance Adjustment',
          '',
          tx.note,
          tx.amount,
          'Adjustment',
        ]);
      } else {
        final cat = tx.categoryId != null ? catMap[tx.categoryId!] : null;
        final parent = cat?.parentId != null ? catMap[cat!.parentId!] : null;
        final mainCatName = parent != null ? catName(parent) : catName(cat);
        final subCatName = parent != null ? catName(cat) : '';
        final typeLabel =
            tx.type == TransactionType.income ? 'Income' : 'Expense';
        rows.add([
          dateStr,
          accName,
          mainCatName,
          subCatName,
          tx.note,
          tx.amount,
          typeLabel,
        ]);
      }
    }

    return rows;
  }

  Future<Uint8List> buildXlsxBytes({
    DateRangePeriod? range,
    String localeCode = 'en',
  }) async {
    final rows = await _buildExportRows(range: range, localeCode: localeCode);
    final workbook = Excel.createExcel();
    final defaultSheet = workbook.getDefaultSheet() ?? 'Sheet1';
    workbook.rename(defaultSheet, 'MyMoney');
    final sheet = workbook['MyMoney'];

    for (final row in rows) {
      sheet.appendRow(
        row.map<CellValue>((value) {
          if (value is int) {
            return IntCellValue(value);
          }
          return TextCellValue(value.toString());
        }).toList(),
      );
    }

    final encoded = workbook.encode();
    if (encoded == null) {
      throw StateError('Failed to encode Excel workbook.');
    }
    return Uint8List.fromList(encoded);
  }

  Future<Uint8List> buildCsvBytes({
    DateRangePeriod? range,
    String localeCode = 'en',
  }) async {
    final rows = await _buildExportRows(range: range, localeCode: localeCode);
    final csvText = const ListToCsvConverter().convert(rows);
    final contentBytes = utf8.encode(csvText);
    // Prepend UTF-8 BOM so Microsoft Excel detects Vietnamese accents properly.
    return Uint8List.fromList(<int>[0xEF, 0xBB, 0xBF, ...contentBytes]);
  }

  Future<File> writeTempExportFile({
    required Uint8List bytes,
    required String extension,
  }) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File(p.join(dir.path, 'mymoney_export_$stamp.$extension'));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<void> exportAndShareXlsx({
    DateRangePeriod? range,
    String localeCode = 'en',
    String? subject,
  }) async {
    final bytes = await buildXlsxBytes(range: range, localeCode: localeCode);
    final file = await writeTempExportFile(bytes: bytes, extension: 'xlsx');
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        subject: subject,
      ),
    );
  }

  Future<void> exportAndShareCsv({
    DateRangePeriod? range,
    String localeCode = 'en',
    String? subject,
  }) async {
    final bytes = await buildCsvBytes(range: range, localeCode: localeCode);
    final file = await writeTempExportFile(bytes: bytes, extension: 'csv');
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: 'text/csv',
          ),
        ],
        subject: subject,
      ),
    );
  }
}
