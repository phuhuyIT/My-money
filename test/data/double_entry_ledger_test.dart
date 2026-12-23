import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/core/constants/default_seed_data.dart';
import 'package:my_money/core/utils/cycle_date_utils.dart';
import 'package:my_money/data/db/app_database.dart';
import 'package:my_money/data/models/ledger_models.dart';
import 'package:my_money/data/repositories/accounts_repository.dart';
import 'package:my_money/data/repositories/categories_repository.dart';
import 'package:my_money/data/repositories/transactions_repository.dart';

import '../helpers/test_sqlite.dart';

void main() {
  ensureTestSqliteLoaded();

  late AppDatabase db;
  late AccountsRepository accountsRepo;
  late CategoriesRepository categoriesRepo;
  late TransactionsRepository txRepo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    accountsRepo = AccountsRepository(db);
    categoriesRepo = CategoriesRepository(db);
    txRepo = TransactionsRepository(db);
    // Ensure DB is opened and seeded
    await accountsRepo.getAccountsWithBalances();
  });

  tearDown(() async {
    await db.close();
  });

  test('seedDefaultsIfEmpty is idempotent and seeds accounts and 2-level categories', () async {
    final accountsBefore = await accountsRepo.getAccountsWithBalances();
    final categoriesBefore = await categoriesRepo.getAllCategories();

    expect(accountsBefore.length, DefaultSeedData.accounts.length);
    expect(categoriesBefore.length, DefaultSeedData.categories.length);

    await db.seedDefaultsIfEmpty();

    final accountsAfter = await accountsRepo.getAccountsWithBalances();
    final categoriesAfter = await categoriesRepo.getAllCategories();

    expect(accountsAfter.length, DefaultSeedData.accounts.length);
    expect(categoriesAfter.length, DefaultSeedData.categories.length);
  });

  test('double-entry equation computes exact 64-bit VND balances and cancels transfers in Net Worth', () async {
    final customCashId = await accountsRepo.createAccount(
      name: 'Big Wallet',
      accountGroup: AccountGroup.cash,
      initialBalance: 3000000000, // 3 billion VND (tests int64)
    );
    final bankId = 'acc_bank';

    final now = DateTime(2026, 12, 10, 12, 0);
    await txRepo.addIncome(
      amount: 2500000000,
      accountId: customCashId,
      categoryId: 'cat_salary',
      occurredAt: now,
      note: 'Bonus',
    );
    await txRepo.addExpense(
      amount: 500000000,
      accountId: customCashId,
      categoryId: 'cat_food_dining',
      occurredAt: now,
      note: 'Dinner',
    );
    await txRepo.addTransfer(
      amount: 1000000000,
      fromAccountId: customCashId,
      toAccountId: bankId,
      occurredAt: now,
      note: 'Deposit',
    );

    // 3B + 2.5B - 0.5B - 1B = 4B
    expect(await accountsRepo.getAccountBalance(customCashId), 4000000000);
    // 0 + 1B = 1B
    expect(await accountsRepo.getAccountBalance(bankId), 1000000000);
    // Net worth = 4B + 1B = 5B (transfer cancels out)
    expect(await accountsRepo.getNetWorth(), 5000000000);
  });

  test('transfers reject self-transfers and non-positive amounts', () async {
    await expectLater(
      txRepo.addTransfer(
        amount: 100000,
        fromAccountId: 'acc_cash',
        toAccountId: 'acc_cash',
        occurredAt: DateTime(2026, 12, 10),
      ),
      throwsArgumentError,
    );

    await expectLater(
      txRepo.addTransfer(
        amount: 0,
        fromAccountId: 'acc_cash',
        toAccountId: 'acc_bank',
        occurredAt: DateTime(2026, 12, 10),
      ),
      throwsArgumentError,
    );
  });

  test('reconcileBalance creates signed adjustment rows and updates balance without affecting CycleSummary', () async {
    final now = DateTime(2026, 12, 15, 9, 0);
    await txRepo.addIncome(
      amount: 1000000,
      accountId: 'acc_cash',
      categoryId: 'cat_salary',
      occurredAt: now,
    );
    await txRepo.addExpense(
      amount: 250000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_coffee',
      occurredAt: now,
    );
    // Current balance = 750,000
    expect(await accountsRepo.getAccountBalance('acc_cash'), 750000);

    // Reconcile down to 700,000 -> adjustment of -50,000
    final adjDownId = await accountsRepo.reconcileBalance(
      accountId: 'acc_cash',
      targetBalance: 700000,
      note: 'Cash mismatch',
      occurredAt: now,
    );
    expect(adjDownId, isNotNull);
    expect(await accountsRepo.getAccountBalance('acc_cash'), 700000);

    // Reconcile with same balance -> null (no row inserted)
    final noOpId = await accountsRepo.reconcileBalance(
      accountId: 'acc_cash',
      targetBalance: 700000,
      occurredAt: now,
    );
    expect(noOpId, isNull);

    // Reconcile up to 820,000 -> adjustment of +120,000
    final adjUpId = await accountsRepo.reconcileBalance(
      accountId: 'acc_cash',
      targetBalance: 820000,
      occurredAt: now,
    );
    expect(adjUpId, isNotNull);
    expect(await accountsRepo.getAccountBalance('acc_cash'), 820000);

    // Add a transfer too -> must also be excluded from CycleSummary
    await txRepo.addTransfer(
      amount: 200000,
      fromAccountId: 'acc_cash',
      toAccountId: 'acc_bank',
      occurredAt: now,
    );

    final period = CycleDateUtils.periodForDate(now, 1);
    final summary = await txRepo.getCycleSummary(period);
    expect(summary.totalIncome, 1000000);
    expect(summary.totalExpense, 250000);
    expect(summary.net, 750000);
  });

  test('CycleSummary respects custom monthStartDay boundaries', () async {
    const startDay = 25;
    final cycle = CycleDateUtils.periodForDate(DateTime(2026, 12, 10), startDay);
    // Cycle is [2026-11-25, 2026-12-25)

    // Before cycle start -> excluded
    await txRepo.addExpense(
      amount: 50000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: DateTime(2026, 11, 24, 23, 59),
    );
    // Inside cycle start (inclusive) -> included
    await txRepo.addExpense(
      amount: 120000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: DateTime(2026, 11, 25, 0, 0),
    );
    // On exclusive end boundary -> excluded from this cycle
    await txRepo.addExpense(
      amount: 90000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: DateTime(2026, 12, 25, 0, 0),
    );

    final summary = await txRepo.getCycleSummary(cycle);
    expect(summary.totalExpense, 120000);
    expect(summary.totalIncome, 0);
  });

  test('accounts with includeInNetWorth = false are excluded from getNetWorth', () async {
    await accountsRepo.createAccount(
      name: 'Escrow',
      accountGroup: AccountGroup.savings,
      initialBalance: 5000000,
      includeInNetWorth: false,
    );
    await accountsRepo.createAccount(
      name: 'Emergency',
      accountGroup: AccountGroup.savings,
      initialBalance: 2000000,
      includeInNetWorth: true,
    );

    expect(await accountsRepo.getNetWorth(), 2000000);
  });

  test('2-level category hierarchy rejects level-3 subcategory', () async {
    // cat_food_dining already has parentId = 'cat_food'
    await expectLater(
      categoriesRepo.createCategory(
        parentId: 'cat_food_dining',
        type: TransactionType.expense,
        nameEn: 'Level 3',
        nameVi: 'Cấp 3',
      ),
      throwsStateError,
    );
  });
}
