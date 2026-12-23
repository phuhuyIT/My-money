import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/cycle_date_utils.dart';
import '../db/app_database.dart';
import '../models/ledger_models.dart';
import '../models/stats_budget_models.dart';

class BudgetsRepository {
  BudgetsRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Future<List<Budget>> getAllBudgets() {
    return (_db.select(_db.budgets)
          ..orderBy([(b) => OrderingTerm.asc(b.createdAt)]))
        .get();
  }

  Future<String> upsertBudget({
    String? id,
    String? categoryId,
    required int amountLimit,
    bool isActive = true,
  }) async {
    if (amountLimit <= 0) {
      throw ArgumentError.value(
        amountLimit,
        'amountLimit',
        'Budget limit must be greater than 0.',
      );
    }

    if (categoryId != null) {
      final cat = await (_db.select(_db.categories)
            ..where((c) => c.id.equals(categoryId)))
          .getSingleOrNull();
      if (cat == null) {
        throw StateError('Category $categoryId not found.');
      }
      if (cat.type != TransactionType.expense) {
        throw ArgumentError.value(
          categoryId,
          'categoryId',
          'Budgets only support expense categories.',
        );
      }
    }

    return _db.transaction(() async {
      final now = DateTime.now();

      final existingForTarget = await (_db.select(_db.budgets)
            ..where(
              (b) => categoryId == null
                  ? b.categoryId.isNull()
                  : b.categoryId.equals(categoryId),
            ))
          .getSingleOrNull();

      if (id == null) {
        if (existingForTarget != null) {
          await (_db.update(_db.budgets)
                ..where((b) => b.id.equals(existingForTarget.id)))
              .write(
            BudgetsCompanion(
              amountLimit: Value(amountLimit),
              isActive: Value(isActive),
              updatedAt: Value(now),
            ),
          );
          return existingForTarget.id;
        }

        final newId = _uuid.v4();
        await _db.into(_db.budgets).insert(
              BudgetsCompanion.insert(
                id: newId,
                categoryId: Value(categoryId),
                amountLimit: amountLimit,
                isActive: Value(isActive),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        return newId;
      }

      if (existingForTarget != null && existingForTarget.id != id) {
        throw StateError('A budget already exists for the selected category.');
      }

      await (_db.update(_db.budgets)..where((b) => b.id.equals(id))).write(
        BudgetsCompanion(
          categoryId: Value(categoryId),
          amountLimit: Value(amountLimit),
          isActive: Value(isActive),
          updatedAt: Value(now),
        ),
      );
      return id;
    });
  }

  Future<void> deleteBudget(String id) async {
    await (_db.delete(_db.budgets)..where((b) => b.id.equals(id))).go();
  }

  Stream<List<BudgetProgress>> watchBudgetProgress(CyclePeriod period) {
    final budgetsStream = (_db.select(_db.budgets)
          ..where((b) => b.isActive.equals(true)))
        .watch();
    final categoriesStream = _db.select(_db.categories).watch();
    final expensesStream = (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.occurredAt.isBiggerOrEqualValue(period.start) &
                t.occurredAt.isSmallerThanValue(period.endExclusive) &
                t.type.equals(TransactionType.expense),
          ))
        .watch();

    final controller = StreamController<List<BudgetProgress>>();
    List<Budget>? latestBudgets;
    List<MoneyCategory>? latestCategories;
    List<LedgerTransaction>? latestExpenses;

    void emitIfReady() {
      if (latestBudgets == null ||
          latestCategories == null ||
          latestExpenses == null) {
        return;
      }
      if (!controller.isClosed) {
        controller.add(
          _computeBudgetProgress(
            budgets: latestBudgets!,
            categories: latestCategories!,
            expenses: latestExpenses!,
          ),
        );
      }
    }

    late final StreamSubscription<List<Budget>> budgetSub;
    late final StreamSubscription<List<MoneyCategory>> catSub;
    late final StreamSubscription<List<LedgerTransaction>> txSub;

    controller.onListen = () {
      budgetSub = budgetsStream.listen((rows) {
        latestBudgets = rows;
        emitIfReady();
      }, onError: controller.addError);

      catSub = categoriesStream.listen((rows) {
        latestCategories = rows;
        emitIfReady();
      }, onError: controller.addError);

      txSub = expensesStream.listen((rows) {
        latestExpenses = rows;
        emitIfReady();
      }, onError: controller.addError);
    };

    controller.onCancel = () async {
      await budgetSub.cancel();
      await catSub.cancel();
      await txSub.cancel();
    };

    return controller.stream;
  }

  Future<List<BudgetProgress>> getBudgetProgress(CyclePeriod period) async {
    final budgets = await (_db.select(_db.budgets)
          ..where((b) => b.isActive.equals(true)))
        .get();
    final categories = await _db.select(_db.categories).get();
    final expenses = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.occurredAt.isBiggerOrEqualValue(period.start) &
                t.occurredAt.isSmallerThanValue(period.endExclusive) &
                t.type.equals(TransactionType.expense),
          ))
        .get();

    return _computeBudgetProgress(
      budgets: budgets,
      categories: categories,
      expenses: expenses,
    );
  }

  List<BudgetProgress> _computeBudgetProgress({
    required List<Budget> budgets,
    required List<MoneyCategory> categories,
    required List<LedgerTransaction> expenses,
  }) {
    final catMap = {for (final c in categories) c.id: c};
    final parentIdsWithChildren = <String>{};
    for (final c in categories) {
      if (!c.isArchived && c.parentId != null) {
        parentIdsWithChildren.add(c.parentId!);
      }
    }

    var totalExpenses = 0;
    final spentByCategory = <String, int>{};

    for (final tx in expenses) {
      if (tx.type != TransactionType.expense) continue;
      totalExpenses += tx.amount;

      final catId = tx.categoryId;
      if (catId != null) {
        spentByCategory[catId] = (spentByCategory[catId] ?? 0) + tx.amount;
        final parentId = catMap[catId]?.parentId;
        if (parentId != null) {
          spentByCategory[parentId] =
              (spentByCategory[parentId] ?? 0) + tx.amount;
        }
      }
    }

    final result = <BudgetProgress>[];
    for (final budget in budgets) {
      final catId = budget.categoryId;
      final category = catId != null ? catMap[catId] : null;
      final spent = catId == null ? totalExpenses : (spentByCategory[catId] ?? 0);

      result.add(
        BudgetProgress(
          budget: budget,
          category: category,
          spentAmount: spent,
          hasSubcategories:
              catId != null && parentIdsWithChildren.contains(catId),
        ),
      );
    }

    result.sort((a, b) {
      final aOverall = a.budget.categoryId == null;
      final bOverall = b.budget.categoryId == null;
      if (aOverall != bOverall) {
        return aOverall ? -1 : 1;
      }
      final ratioCmp = b.usageRatio.compareTo(a.usageRatio);
      if (ratioCmp != 0) return ratioCmp;
      return b.limitAmount.compareTo(a.limitAmount);
    });

    return result;
  }
}
