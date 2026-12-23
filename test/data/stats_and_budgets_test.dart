import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/core/utils/cycle_date_utils.dart';
import 'package:my_money/data/db/app_database.dart';
import 'package:my_money/data/models/ledger_models.dart';
import 'package:my_money/data/models/stats_budget_models.dart';
import 'package:my_money/data/repositories/accounts_repository.dart';
import 'package:my_money/data/repositories/budgets_repository.dart';
import 'package:my_money/data/repositories/stats_repository.dart';
import 'package:my_money/data/repositories/transactions_repository.dart';

import '../helpers/test_sqlite.dart';

void main() {
  ensureTestSqliteLoaded();

  late AppDatabase db;
  late AccountsRepository accountsRepo;
  late TransactionsRepository txRepo;
  late StatsRepository statsRepo;
  late BudgetsRepository budgetsRepo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    accountsRepo = AccountsRepository(db);
    txRepo = TransactionsRepository(db);
    statsRepo = StatsRepository(db);
    budgetsRepo = BudgetsRepository(db);
    await accountsRepo.getAccountsWithBalances();
  });

  tearDown(() async {
    await db.close();
  });

  test('category breakdown rolls up child subcategories and direct parent amounts accurately', () async {
    final now = DateTime(2026, 12, 10, 12, 0);
    await txRepo.addExpense(
      amount: 150000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: now,
      note: 'Lunch',
    );
    await txRepo.addExpense(
      amount: 50000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_coffee',
      occurredAt: now,
      note: 'Coffee',
    );
    await txRepo.addExpense(
      amount: 100000,
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      occurredAt: now,
      note: 'Direct food',
    );
    await txRepo.addExpense(
      amount: 200000,
      accountId: 'acc_bank',
      categoryId: 'cat_transport_fuel',
      occurredAt: now,
      note: 'Gas',
    );

    final range = DateRangePeriod.fromCycle(
      CycleDateUtils.periodForDate(now, 1),
    );
    final breakdown = await statsRepo.getCategoryBreakdown(
      range: range,
      type: TransactionType.expense,
    );

    expect(breakdown.grandTotal, 500000);
    expect(breakdown.items.length, 2);

    final food = breakdown.items[0];
    expect(food.mainCategory?.id, 'cat_food');
    expect(food.totalAmount, 300000);
    expect(food.transactionCount, 3);
    expect(food.share, closeTo(0.6, 1e-9));
    expect(food.subcategories.length, 3);
    expect(food.subcategories[0].category?.id, 'cat_food_dining');
    expect(food.subcategories[0].totalAmount, 150000);
    expect(food.subcategories[1].category?.id, 'cat_food');
    expect(food.subcategories[1].isDirectParent, isTrue);
    expect(food.subcategories[2].category?.id, 'cat_food_coffee');

    final transport = breakdown.items[1];
    expect(transport.mainCategory?.id, 'cat_transport');
    expect(transport.totalAmount, 200000);
    expect(transport.share, closeTo(0.4, 1e-9));
  });

  test('transfers and adjustments are strictly excluded from stats and budgets', () async {
    final now = DateTime(2026, 12, 12, 10, 0);
    await txRepo.addIncome(
      amount: 5000000,
      accountId: 'acc_bank',
      categoryId: 'cat_salary',
      occurredAt: now,
    );
    await txRepo.addExpense(
      amount: 400000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: now,
    );
    await txRepo.addTransfer(
      amount: 2000000,
      fromAccountId: 'acc_bank',
      toAccountId: 'acc_cash',
      occurredAt: now,
    );
    await txRepo.addAdjustment(
      signedAmount: 900000,
      accountId: 'acc_cash',
      occurredAt: now,
      note: 'Reconcile up',
    );
    await txRepo.addAdjustment(
      signedAmount: -300000,
      accountId: 'acc_bank',
      occurredAt: now,
      note: 'Reconcile down',
    );

    final cycle = CycleDateUtils.periodForDate(now, 1);
    final range = DateRangePeriod.fromCycle(cycle);

    final expenseBreakdown = await statsRepo.getCategoryBreakdown(
      range: range,
      type: TransactionType.expense,
    );
    expect(expenseBreakdown.grandTotal, 400000);

    final incomeBreakdown = await statsRepo.getCategoryBreakdown(
      range: range,
      type: TransactionType.income,
    );
    expect(incomeBreakdown.grandTotal, 5000000);

    final cashFlow = await statsRepo.getCashFlowHistory(
      referenceDate: now,
      monthStartDay: 1,
      monthsCount: 6,
    );
    expect(cashFlow.last.totalIncome, 5000000);
    expect(cashFlow.last.totalExpense, 400000);
    expect(cashFlow.last.net, 4600000);

    await budgetsRepo.upsertBudget(categoryId: null, amountLimit: 1000000);
    await budgetsRepo.upsertBudget(categoryId: 'cat_food', amountLimit: 500000);
    final budgets = await budgetsRepo.getBudgetProgress(cycle);
    expect(budgets.length, 2);
    expect(budgets[0].spentAmount, 400000);
    expect(budgets[1].spentAmount, 400000);
  });

  test('cash flow history respects custom monthStartDay across 6 and 12 months', () async {
    const startDay = 25;
    final ref = DateTime(2026, 12, 10); // Cycle: [2026-11-25, 2026-12-25)

    // Belongs to previous cycle [2026-10-25, 2026-11-25)
    await txRepo.addExpense(
      amount: 300000,
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      occurredAt: DateTime(2026, 11, 24, 23, 0),
    );
    // Belongs to current cycle [2026-11-25, 2026-12-25)
    await txRepo.addExpense(
      amount: 150000,
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      occurredAt: DateTime(2026, 11, 25, 8, 0),
    );
    await txRepo.addIncome(
      amount: 2000000,
      accountId: 'acc_bank',
      categoryId: 'cat_salary',
      occurredAt: DateTime(2026, 12, 1, 9, 0),
    );
    // Belongs to 10 cycles ago [2026-01-25, 2026-02-25)
    await txRepo.addExpense(
      amount: 500000,
      accountId: 'acc_bank',
      categoryId: 'cat_bills_rent',
      occurredAt: DateTime(2026, 2, 10, 12, 0),
    );

    final history6 = await statsRepo.getCashFlowHistory(
      referenceDate: ref,
      monthStartDay: startDay,
      monthsCount: 6,
    );
    expect(history6.length, 6);
    expect(history6[4].totalExpense, 300000);
    expect(history6[5].totalExpense, 150000);
    expect(history6[5].totalIncome, 2000000);

    final history12 = await statsRepo.getCashFlowHistory(
      referenceDate: ref,
      monthStartDay: startDay,
      monthsCount: 12,
    );
    expect(history12.length, 12);
    expect(history12[1].period.start, DateTime(2026, 1, 25));
    expect(history12[1].totalExpense, 500000);
  });

  test('budgets compute subcategory rollup, exact 80%/100% status thresholds, and CRUD upsert/delete', () async {
    final now = DateTime(2026, 12, 5, 14, 0);
    final cycle = CycleDateUtils.periodForDate(now, 1);

    await budgetsRepo.upsertBudget(categoryId: null, amountLimit: 1000000);
    final foodBudgetId = await budgetsRepo.upsertBudget(
      categoryId: 'cat_food',
      amountLimit: 500000,
    );
    await budgetsRepo.upsertBudget(
      categoryId: 'cat_transport',
      amountLimit: 100000,
    );
    await budgetsRepo.upsertBudget(
      categoryId: 'cat_shopping',
      amountLimit: 200000,
    );

    // Food: 200k + 200k = 400k / 500k = exactly 80% -> warning
    await txRepo.addExpense(
      amount: 200000,
      accountId: 'acc_cash',
      categoryId: 'cat_food_dining',
      occurredAt: now,
    );
    await txRepo.addExpense(
      amount: 200000,
      accountId: 'acc_cash',
      categoryId: 'cat_food',
      occurredAt: now,
    );
    // Transport: 150k / 100k = 150% -> exceeded, remaining = -50k
    await txRepo.addExpense(
      amount: 150000,
      accountId: 'acc_cash',
      categoryId: 'cat_transport_ride',
      occurredAt: now,
    );
    // Shopping: 159999 / 200000 = 79.9995% -> safe
    await txRepo.addExpense(
      amount: 159999,
      accountId: 'acc_bank',
      categoryId: 'cat_shopping',
      occurredAt: now,
    );

    final progresses = await budgetsRepo.getBudgetProgress(cycle);
    expect(progresses.length, 4);

    // Overall first
    final overall = progresses.first;
    expect(overall.budget.categoryId, isNull);
    expect(overall.spentAmount, 709999);
    expect(overall.status, BudgetStatus.safe);

    // Sorted by usageRatio descending among categories: transport (1.5), food (0.8), shopping (0.8-)
    final transport = progresses[1];
    expect(transport.category?.id, 'cat_transport');
    expect(transport.spentAmount, 150000);
    expect(transport.remainingAmount, -50000);
    expect(transport.status, BudgetStatus.exceeded);

    final food = progresses[2];
    expect(food.category?.id, 'cat_food');
    expect(food.spentAmount, 400000);
    expect(food.hasSubcategories, isTrue);
    expect(food.status, BudgetStatus.warning);

    final shopping = progresses[3];
    expect(shopping.category?.id, 'cat_shopping');
    expect(shopping.hasSubcategories, isFalse);
    expect(shopping.status, BudgetStatus.safe);

    // Upsert with same categoryId updates existing budget instead of duplicating
    final updatedId = await budgetsRepo.upsertBudget(
      categoryId: 'cat_food',
      amountLimit: 400000,
    );
    expect(updatedId, foodBudgetId);
    final afterUpsert = await budgetsRepo.getBudgetProgress(cycle);
    final updatedFood =
        afterUpsert.firstWhere((b) => b.category?.id == 'cat_food');
    expect(updatedFood.limitAmount, 400000);
    expect(updatedFood.status, BudgetStatus.warning); // 100% is warning, not exceeded

    // Validation guards
    await expectLater(
      budgetsRepo.upsertBudget(categoryId: null, amountLimit: 0),
      throwsArgumentError,
    );
    await expectLater(
      budgetsRepo.upsertBudget(categoryId: 'cat_salary', amountLimit: 100000),
      throwsArgumentError,
    );

    // Delete works cleanly
    await budgetsRepo.deleteBudget(foodBudgetId);
    final afterDelete = await budgetsRepo.getBudgetProgress(cycle);
    expect(afterDelete.any((b) => b.budget.id == foodBudgetId), isFalse);
  });
}
