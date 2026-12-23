import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/utils/cycle_date_utils.dart';
import '../db/app_database.dart';
import '../models/ledger_models.dart';
import '../models/stats_budget_models.dart';

class StatsRepository {
  StatsRepository(this._db);

  final AppDatabase _db;

  void _validateType(String type) {
    if (type != TransactionType.expense && type != TransactionType.income) {
      throw ArgumentError.value(
        type,
        'type',
        'Stats breakdown only supports expense or income.',
      );
    }
  }

  Stream<CategoryBreakdown> watchCategoryBreakdown({
    required DateRangePeriod range,
    required String type,
  }) {
    _validateType(type);

    final txStream = (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.occurredAt.isBiggerOrEqualValue(range.start) &
                t.occurredAt.isSmallerThanValue(range.endExclusive) &
                t.type.equals(type),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();

    final controller = StreamController<CategoryBreakdown>();
    List<LedgerTransaction>? latestTxs;
    Map<String, Account>? latestAccounts;
    Map<String, MoneyCategory>? latestCategories;

    void emitIfReady() {
      if (latestTxs == null ||
          latestAccounts == null ||
          latestCategories == null) {
        return;
      }
      if (!controller.isClosed) {
        controller.add(
          _buildBreakdown(
            type: type,
            txs: latestTxs!,
            accMap: latestAccounts!,
            catMap: latestCategories!,
          ),
        );
      }
    }

    late final StreamSubscription<List<LedgerTransaction>> txSub;
    late final StreamSubscription<List<Account>> accSub;
    late final StreamSubscription<List<MoneyCategory>> catSub;

    controller.onListen = () {
      txSub = txStream.listen((rows) {
        latestTxs = rows;
        emitIfReady();
      }, onError: controller.addError);

      accSub = _db.select(_db.accounts).watch().listen((rows) {
        latestAccounts = {for (final a in rows) a.id: a};
        emitIfReady();
      }, onError: controller.addError);

      catSub = _db.select(_db.categories).watch().listen((rows) {
        latestCategories = {for (final c in rows) c.id: c};
        emitIfReady();
      }, onError: controller.addError);
    };

    controller.onCancel = () async {
      await txSub.cancel();
      await accSub.cancel();
      await catSub.cancel();
    };

    return controller.stream;
  }

  Future<CategoryBreakdown> getCategoryBreakdown({
    required DateRangePeriod range,
    required String type,
  }) async {
    _validateType(type);

    final txs = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.occurredAt.isBiggerOrEqualValue(range.start) &
                t.occurredAt.isSmallerThanValue(range.endExclusive) &
                t.type.equals(type),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .get();

    final accounts = await _db.select(_db.accounts).get();
    final categories = await _db.select(_db.categories).get();

    return _buildBreakdown(
      type: type,
      txs: txs,
      accMap: {for (final a in accounts) a.id: a},
      catMap: {for (final c in categories) c.id: c},
    );
  }

  CategoryBreakdown _buildBreakdown({
    required String type,
    required List<LedgerTransaction> txs,
    required Map<String, Account> accMap,
    required Map<String, MoneyCategory> catMap,
  }) {
    final groupedTxs = <String?, List<TransactionWithDetails>>{};
    final groupedTotals = <String?, int>{};
    var grandTotal = 0;

    for (final tx in txs) {
      if (tx.type != type) continue;
      final acc = accMap[tx.accountId];
      if (acc == null) continue;
      final cat = tx.categoryId != null ? catMap[tx.categoryId!] : null;
      final parentCat =
          cat?.parentId != null ? catMap[cat!.parentId!] : null;
      final mainCat = parentCat ?? cat;
      final mainKey = mainCat?.id;

      final detail = TransactionWithDetails(
        transaction: tx,
        account: acc,
        toAccount: null,
        category: cat,
        parentCategory: parentCat,
      );

      groupedTxs.putIfAbsent(mainKey, () => []).add(detail);
      groupedTotals[mainKey] = (groupedTotals[mainKey] ?? 0) + tx.amount;
      grandTotal += tx.amount;
    }

    final items = <CategoryStat>[];
    for (final entry in groupedTxs.entries) {
      final mainId = entry.key;
      final mainCategory = mainId != null ? catMap[mainId] : null;
      final totalAmount = groupedTotals[mainId] ?? 0;
      final mainTxs = entry.value;

      final subGroups = <String?, List<TransactionWithDetails>>{};
      final subTotals = <String?, int>{};
      for (final item in mainTxs) {
        final catId = item.category?.id;
        subGroups.putIfAbsent(catId, () => []).add(item);
        subTotals[catId] = (subTotals[catId] ?? 0) + item.transaction.amount;
      }

      final subcategories = <SubcategoryStat>[];
      if (mainCategory != null) {
        final hasChildBuckets =
            subGroups.keys.any((id) => id != null && id != mainCategory.id);
        if (hasChildBuckets) {
          for (final subEntry in subGroups.entries) {
            final subId = subEntry.key;
            final subCat = subId != null ? catMap[subId] : null;
            final subAmount = subTotals[subId] ?? 0;
            subcategories.add(
              SubcategoryStat(
                category: subCat,
                isDirectParent: subId == mainCategory.id,
                totalAmount: subAmount,
                transactionCount: subEntry.value.length,
                share: totalAmount <= 0 ? 0.0 : subAmount / totalAmount,
              ),
            );
          }
          subcategories.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
        }
      }

      items.add(
        CategoryStat(
          mainCategory: mainCategory,
          totalAmount: totalAmount,
          transactionCount: mainTxs.length,
          share: grandTotal <= 0 ? 0.0 : totalAmount / grandTotal,
          subcategories: subcategories,
          transactions: mainTxs,
        ),
      );
    }

    items.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return CategoryBreakdown(
      type: type,
      grandTotal: grandTotal,
      items: items,
    );
  }

  Stream<List<MonthlyCashFlowPoint>> watchCashFlowHistory({
    required DateTime referenceDate,
    required int monthStartDay,
    int monthsCount = 6,
  }) {
    final periods = CycleDateUtils.recentPeriods(
      referenceDate,
      monthStartDay,
      count: monthsCount,
    );
    final start = periods.first.start;
    final endExclusive = periods.last.endExclusive;

    final query = _db.select(_db.transactions)
      ..where(
        (t) =>
            t.occurredAt.isBiggerOrEqualValue(start) &
            t.occurredAt.isSmallerThanValue(endExclusive) &
            t.type.isIn([TransactionType.income, TransactionType.expense]),
      );

    return query.watch().map((rows) => _bucketCashFlow(periods, rows));
  }

  Future<List<MonthlyCashFlowPoint>> getCashFlowHistory({
    required DateTime referenceDate,
    required int monthStartDay,
    int monthsCount = 6,
  }) async {
    final periods = CycleDateUtils.recentPeriods(
      referenceDate,
      monthStartDay,
      count: monthsCount,
    );
    final start = periods.first.start;
    final endExclusive = periods.last.endExclusive;

    final rows = await (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.occurredAt.isBiggerOrEqualValue(start) &
                t.occurredAt.isSmallerThanValue(endExclusive) &
                t.type.isIn([TransactionType.income, TransactionType.expense]),
          ))
        .get();

    return _bucketCashFlow(periods, rows);
  }

  List<MonthlyCashFlowPoint> _bucketCashFlow(
    List<CyclePeriod> periods,
    List<LedgerTransaction> rows,
  ) {
    final incomes = List<int>.filled(periods.length, 0);
    final expenses = List<int>.filled(periods.length, 0);

    for (final tx in rows) {
      if (tx.type != TransactionType.income &&
          tx.type != TransactionType.expense) {
        continue;
      }
      for (var i = 0; i < periods.length; i++) {
        if (periods[i].contains(tx.occurredAt)) {
          if (tx.type == TransactionType.income) {
            incomes[i] += tx.amount;
          } else {
            expenses[i] += tx.amount;
          }
          break;
        }
      }
    }

    return [
      for (var i = 0; i < periods.length; i++)
        MonthlyCashFlowPoint(
          period: periods[i],
          totalIncome: incomes[i],
          totalExpense: expenses[i],
        ),
    ];
  }
}
