import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/core/utils/cycle_date_utils.dart';
import 'package:my_money/data/db/app_database.dart';
import 'package:my_money/data/models/ledger_models.dart';
import 'package:my_money/data/repositories/accounts_repository.dart';
import 'package:my_money/data/repositories/categories_repository.dart';
import 'package:my_money/data/repositories/transactions_repository.dart';
import 'package:my_money/features/import_export/data/ledger_export_service.dart';
import 'package:my_money/features/import_export/data/realbyte_import_service.dart';

import '../helpers/test_sqlite.dart';

void main() {
  ensureTestSqliteLoaded();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late AppDatabase db;
  late AccountsRepository accountsRepo;
  late CategoriesRepository categoriesRepo;
  late TransactionsRepository txRepo;
  late RealbyteImportService importService;
  late LedgerExportService exportService;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    accountsRepo = AccountsRepository(db);
    categoriesRepo = CategoriesRepository(db);
    txRepo = TransactionsRepository(db);
    importService = RealbyteImportService(db);
    exportService = LedgerExportService(db);
    await accountsRepo.getAccountsWithBalances();
  });

  tearDown(() async {
    await db.close();
  });

  test('CSV import maps Transfer-Out account pair, skips Transfer-In, parses VN numbers, and enforces double-entry', () async {
    const csv = '''
Date,Account,Category,Subcategory,Note,VND,Income/Expense
2026-12-01 08:30:00,Bank Account,Salary,,December payroll,15.000.000,Income
2026-12-02 12:15:00,Cash,Ăn uống,Cà phê & Đồ uống,Highlands Coffee,"55.000 ₫",Expense
2026-12-03 18:00:00,Bank Account,Pet Care,Vet Visit,Annual checkup,450000,Expense
2026-12-04 09:00:00,Bank Account,MoMo Wallet,,Top up e-wallet,2.000.000,Transfer-Out
2026-12-04 09:00:00,MoMo Wallet,Bank Account,,Counterpart row,2.000.000,Transfer-In
bad-date,Cash,Food,,Broken row,10000,Expense
2026-12-05 10:00:00,Cash,Food,,Zero amount,0,Expense
''';

    final preview = await importService.parseAndPreviewCsv(csv);
    expect(preview.totalDataRows, 7);
    expect(preview.importableCount, 4);
    expect(preview.duplicateCount, 0);
    expect(preview.skippedTransferInCount, 1);
    expect(preview.errors.length, 2);
    expect(preview.newAccountsToCreate, ['MoMo Wallet']);

    // Matches existing VI category "Ăn uống" / "Cà phê & Đồ uống" and "Salary",
    // creates only "Pet Care" and its child "Vet Visit".
    expect(preview.newCategoriesToCreate.length, 2);
    expect(preview.newCategoriesToCreate[0].name, 'Pet Care');
    expect(preview.newCategoriesToCreate[0].parentName, isNull);
    expect(preview.newCategoriesToCreate[1].name, 'Vet Visit');
    expect(preview.newCategoriesToCreate[1].parentName, 'Pet Care');

    final result = await importService.commitImport(preview);
    expect(result.importedCount, 4);
    expect(result.duplicateSkippedCount, 0);
    expect(result.createdAccountsCount, 1);
    expect(result.createdCategoriesCount, 2);

    // Balances:
    // Bank Account: +15,000,000 - 450,000 - 2,000,000 = 12,550,000
    // Cash: -55,000
    // MoMo Wallet: +2,000,000
    // Net Worth: 12,550,000 - 55,000 + 2,000,000 = 14,495,000
    final accounts = await accountsRepo.getAccountsWithBalances();
    final momo = accounts.firstWhere((a) => a.account.name == 'MoMo Wallet');
    expect(momo.account.accountGroup, AccountGroup.ewallet);
    expect(momo.balance, 2000000);
    expect(await accountsRepo.getAccountBalance('acc_bank'), 12550000);
    expect(await accountsRepo.getAccountBalance('acc_cash'), -55000);
    expect(await accountsRepo.getNetWorth(), 14495000);

    // Transfer row has categoryId == null and is excluded from CycleSummary.
    final allTxs = await db.select(db.transactions).get();
    final transfer =
        allTxs.singleWhere((t) => t.type == TransactionType.transfer);
    expect(transfer.categoryId, isNull);
    expect(transfer.accountId, 'acc_bank');
    expect(transfer.toAccountId, momo.account.id);

    final cycle = CycleDateUtils.periodForDate(DateTime(2026, 12, 10), 1);
    final summary = await txRepo.getCycleSummary(cycle);
    expect(summary.totalIncome, 15000000);
    expect(summary.totalExpense, 505000);
    expect(summary.net, 14495000);

    // Verify 2-level category created cleanly
    final cats = await categoriesRepo.getAllCategories();
    final petParent = cats.singleWhere((c) => c.nameEn == 'Pet Care');
    final vetChild = cats.singleWhere((c) => c.nameEn == 'Vet Visit');
    expect(petParent.parentId, isNull);
    expect(vetChild.parentId, petParent.id);
  });

  test('re-importing identical CSV skips duplicates via SHA-256 dedupHash and preserves distinct duplicate rows in same file', () async {
    const csvPass1 = '''
Date,Account,Category,Subcategory,Note,VND,Income/Expense
2026-12-10 12:00:00,Cash,Food,Eating out,Pho,50000,Expense
2026-12-10 12:00:00,Cash,Food,Eating out,Pho,50000,Expense
''';

    final preview1 = await importService.parseAndPreviewCsv(csvPass1);
    expect(preview1.importableCount, 2);
    final commit1 = await importService.commitImport(preview1);
    expect(commit1.importedCount, 2);

    // Re-importing exact same CSV skips both rows
    final preview2 = await importService.parseAndPreviewCsv(csvPass1);
    expect(preview2.importableCount, 0);
    expect(preview2.duplicateCount, 2);
    final commit2 = await importService.commitImport(preview2);
    expect(commit2.importedCount, 0);
    expect(commit2.duplicateSkippedCount, 2);

    // Adding one new row imports only that row
    const csvPass2 = '''
Date,Account,Category,Subcategory,Note,VND,Income/Expense
2026-12-10 12:00:00,Cash,Food,Eating out,Pho,50000,Expense
2026-12-10 12:00:00,Cash,Food,Eating out,Pho,50000,Expense
2026-12-11 08:00:00,Cash,Food,Coffee & Drinks,Espresso,35000,Expense
''';
    final preview3 = await importService.parseAndPreviewCsv(csvPass2);
    expect(preview3.importableCount, 1);
    expect(preview3.duplicateCount, 2);
    final commit3 = await importService.commitImport(preview3);
    expect(commit3.importedCount, 1);
    expect(await accountsRepo.getAccountBalance('acc_cash'), -135000);
  });

  test('XLSX binary workbook import handles DateTimeCellValue, IntCellValue, DoubleCellValue, and Transfer-Out', () async {
    final wb = Excel.createExcel();
    final sheet = wb[wb.getDefaultSheet()!];
    sheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Account'),
      TextCellValue('Category'),
      TextCellValue('Subcategory'),
      TextCellValue('Note'),
      TextCellValue('VND'),
      TextCellValue('Income/Expense'),
    ]);
    sheet.appendRow([
      DateTimeCellValue(year: 2026, month: 12, day: 15, hour: 9, minute: 30),
      TextCellValue('Bank Account'),
      TextCellValue('Salary'),
      TextCellValue(''),
      TextCellValue('Payroll'),
      const IntCellValue(10000000),
      TextCellValue('Income'),
    ]);
    sheet.appendRow([
      DateTimeCellValue(year: 2026, month: 12, day: 16, hour: 13, minute: 0),
      TextCellValue('Bank Account'),
      TextCellValue('Food'),
      TextCellValue('Groceries'),
      TextCellValue('Supermarket'),
      const DoubleCellValue(250000.0),
      TextCellValue('Expense'),
    ]);
    sheet.appendRow([
      DateTimeCellValue(year: 2026, month: 12, day: 17, hour: 10, minute: 0),
      TextCellValue('Bank Account'),
      TextCellValue('Savings'),
      TextCellValue(''),
      TextCellValue('Monthly save'),
      const IntCellValue(3000000),
      TextCellValue('Transfer-Out'),
    ]);

    final bytes = Uint8List.fromList(wb.encode()!);
    final preview = await importService.parseAndPreview(
      bytes: bytes,
      fileName: 'realbyte.xlsx',
    );
    expect(preview.errors, isEmpty);
    expect(preview.importableCount, 3);
    expect(preview.transferCount, 1);

    final commit = await importService.commitImport(preview);
    expect(commit.importedCount, 3);
    expect(await accountsRepo.getAccountBalance('acc_bank'), 6750000);
    expect(await accountsRepo.getAccountBalance('acc_savings'), 3000000);
    expect(await accountsRepo.getNetWorth(), 9750000);
  });

  test('CSV (UTF-8 BOM) and XLSX exports round-trip cleanly into a fresh database', () async {
    await txRepo.addIncome(
      amount: 8000000,
      accountId: 'acc_bank',
      categoryId: 'cat_salary',
      occurredAt: DateTime(2026, 12, 1, 9, 0),
      note: 'Lương tháng 12',
    );
    await txRepo.addExpense(
      amount: 120000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: DateTime(2026, 12, 2, 12, 30),
      note: 'Cơm trưa văn phòng',
    );
    await txRepo.addTransfer(
      amount: 1500000,
      fromAccountId: 'acc_bank',
      toAccountId: 'acc_cash',
      occurredAt: DateTime(2026, 12, 3, 17, 15),
      note: 'Rút tiền mặt',
    );

    // 1. Verify CSV UTF-8 BOM & Vietnamese accents & Transfer-Out
    final csvBytes = await exportService.buildCsvBytes(localeCode: 'vi');
    expect(csvBytes.length, greaterThan(3));
    expect(csvBytes[0], 0xEF);
    expect(csvBytes[1], 0xBB);
    expect(csvBytes[2], 0xBF);
    final csvText = utf8.decode(csvBytes.sublist(3));
    expect(csvText, contains('Lương tháng 12'));
    expect(csvText, contains('Cơm trưa văn phòng'));
    expect(csvText, contains('Transfer-Out'));
    expect(csvText, contains('8000000'));

    // 2. Round-trip XLSX into fresh in-memory database
    final xlsxBytes = await exportService.buildXlsxBytes(localeCode: 'en');
    final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(freshDb.close);
    final freshAccounts = AccountsRepository(freshDb);
    await freshAccounts.getAccountsWithBalances();

    final freshImporter = RealbyteImportService(freshDb);
    final preview = await freshImporter.parseAndPreview(
      bytes: xlsxBytes,
      fileName: 'mymoney_export.xlsx',
    );
    expect(preview.errors, isEmpty);
    expect(preview.importableCount, 3);

    final commit = await freshImporter.commitImport(preview);
    expect(commit.importedCount, 3);
    expect(await freshAccounts.getAccountBalance('acc_bank'), 6500000);
    expect(await freshAccounts.getAccountBalance('acc_cash'), 1380000);
    expect(await freshAccounts.getNetWorth(), 7880000);
  });
}
