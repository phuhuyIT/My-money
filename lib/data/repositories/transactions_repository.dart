import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/cycle_date_utils.dart';
import '../db/app_database.dart';
import '../models/ledger_models.dart';

class TransactionsRepository {
  TransactionsRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  void _validateTransaction({
    required String type,
    required int amount,
    required String accountId,
    String? toAccountId,
    String? categoryId,
  }) {
    if (type != TransactionType.expense &&
        type != TransactionType.income &&
        type != TransactionType.transfer &&
        type != TransactionType.adjustment) {
      throw ArgumentError.value(type, 'type', 'Invalid transaction type.');
    }

    if (type == TransactionType.transfer) {
      if (amount <= 0) {
        throw ArgumentError.value(amount, 'amount', 'Transfer amount must be positive.');
      }
      if (toAccountId == null || toAccountId.isEmpty) {
        throw ArgumentError('Transfer requires a destination account.');
      }
      if (toAccountId == accountId) {
        throw ArgumentError('Source and destination accounts must differ.');
      }
      if (categoryId != null) {
        throw ArgumentError('Transfer cannot have a categoryId.');
      }
      return;
    }

    if (type == TransactionType.adjustment) {
      if (toAccountId != null) {
        throw ArgumentError('Adjustment cannot have toAccountId.');
      }
      if (categoryId != null) {
        throw ArgumentError('Adjustment cannot have categoryId.');
      }
      return;
    }

    // expense | income
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Amount must be positive.');
    }
    if (toAccountId != null) {
      throw ArgumentError('$type cannot have toAccountId.');
    }
  }

  Future<String> addExpense({
    required int amount,
    required String accountId,
    required String categoryId,
    required DateTime occurredAt,
    String note = '',
    String? receiptLocalPath,
    String? receiptHash,
    String source = TransactionSource.manual,
    String? dedupHash,
  }) {
    return _insertTransaction(
      type: TransactionType.expense,
      amount: amount,
      accountId: accountId,
      categoryId: categoryId,
      occurredAt: occurredAt,
      note: note,
      receiptLocalPath: receiptLocalPath,
      receiptHash: receiptHash,
      source: source,
      dedupHash: dedupHash,
    );
  }

  Future<String> addIncome({
    required int amount,
    required String accountId,
    required String categoryId,
    required DateTime occurredAt,
    String note = '',
    String? receiptLocalPath,
    String? receiptHash,
    String source = TransactionSource.manual,
    String? dedupHash,
  }) {
    return _insertTransaction(
      type: TransactionType.income,
      amount: amount,
      accountId: accountId,
      categoryId: categoryId,
      occurredAt: occurredAt,
      note: note,
      receiptLocalPath: receiptLocalPath,
      receiptHash: receiptHash,
      source: source,
      dedupHash: dedupHash,
    );
  }

  Future<String> addTransfer({
    required int amount,
    required String fromAccountId,
    required String toAccountId,
    required DateTime occurredAt,
    String note = '',
    String? receiptLocalPath,
    String? receiptHash,
    String source = TransactionSource.manual,
    String? dedupHash,
  }) {
    return _insertTransaction(
      type: TransactionType.transfer,
      amount: amount,
      accountId: fromAccountId,
      toAccountId: toAccountId,
      categoryId: null,
      occurredAt: occurredAt,
      note: note,
      receiptLocalPath: receiptLocalPath,
      receiptHash: receiptHash,
      source: source,
      dedupHash: dedupHash,
    );
  }

  Future<String> addAdjustment({
    required int signedAmount,
    required String accountId,
    required DateTime occurredAt,
    String note = '',
  }) {
    return _insertTransaction(
      type: TransactionType.adjustment,
      amount: signedAmount,
      accountId: accountId,
      toAccountId: null,
      categoryId: null,
      occurredAt: occurredAt,
      note: note,
      source: TransactionSource.manual,
    );
  }

  Future<String> _insertTransaction({
    required String type,
    required int amount,
    required String accountId,
    String? toAccountId,
    String? categoryId,
    required DateTime occurredAt,
    String note = '',
    String? receiptLocalPath,
    String? receiptHash,
    String source = TransactionSource.manual,
    String? dedupHash,
  }) async {
    _validateTransaction(
      type: type,
      amount: amount,
      accountId: accountId,
      toAccountId: toAccountId,
      categoryId: categoryId,
    );

    final id = _uuid.v4();
    final now = DateTime.now();
    await _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            id: id,
            type: type,
            amount: amount,
            accountId: accountId,
            toAccountId: Value(toAccountId),
            categoryId: Value(categoryId),
            occurredAt: occurredAt,
            note: Value(note.trim()),
            receiptLocalPath: Value(receiptLocalPath),
            receiptHash: Value(receiptHash),
            source: Value(source),
            dedupHash: Value(dedupHash),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return id;
  }

  Future<void> updateTransaction({
    required String id,
    required String type,
    required int amount,
    required String accountId,
    String? toAccountId,
    String? categoryId,
    required DateTime occurredAt,
    String note = '',
    String? receiptLocalPath,
    String? receiptHash,
  }) async {
    _validateTransaction(
      type: type,
      amount: amount,
      accountId: accountId,
      toAccountId: toAccountId,
      categoryId: categoryId,
    );

    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        type: Value(type),
        amount: Value(amount),
        accountId: Value(accountId),
        toAccountId: Value(toAccountId),
        categoryId: Value(categoryId),
        occurredAt: Value(occurredAt),
        note: Value(note.trim()),
        receiptLocalPath: Value(receiptLocalPath),
        receiptHash: Value(receiptHash),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTransaction(String id) async {
    await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<TransactionWithDetails>> watchTransactionsForCycle(
    CyclePeriod period,
  ) {
    final txStream = (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.occurredAt.isBiggerOrEqualValue(period.start) &
                t.occurredAt.isSmallerThanValue(period.endExclusive),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();

    return _hydrateStream(txStream);
  }

  Stream<List<TransactionWithDetails>> watchTransactionsForAccount(
    String accountId,
  ) {
    final txStream = (_db.select(_db.transactions)
          ..where(
            (t) =>
                t.accountId.equals(accountId) | t.toAccountId.equals(accountId),
          )
          ..orderBy([
            (t) => OrderingTerm.desc(t.occurredAt),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();

    return _hydrateStream(txStream);
  }

  Stream<List<TransactionWithDetails>> _hydrateStream(
    Stream<List<LedgerTransaction>> txStream,
  ) {
    final controller = StreamController<List<TransactionWithDetails>>();
    List<LedgerTransaction>? latestTxs;
    Map<String, Account>? latestAccounts;
    Map<String, MoneyCategory>? latestCategories;

    void emitIfReady() {
      if (latestTxs == null ||
          latestAccounts == null ||
          latestCategories == null) {
        return;
      }
      final txs = latestTxs!;
      final accMap = latestAccounts!;
      final catMap = latestCategories!;
      final hydrated = <TransactionWithDetails>[];
      for (final tx in txs) {
        final acc = accMap[tx.accountId];
        if (acc == null) continue;
        final toAcc =
            tx.toAccountId != null ? accMap[tx.toAccountId!] : null;
        final cat = tx.categoryId != null ? catMap[tx.categoryId!] : null;
        final parentCat =
            cat?.parentId != null ? catMap[cat!.parentId!] : null;
        hydrated.add(
          TransactionWithDetails(
            transaction: tx,
            account: acc,
            toAccount: toAcc,
            category: cat,
            parentCategory: parentCat,
          ),
        );
      }
      if (!controller.isClosed) {
        controller.add(hydrated);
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

  /// Sums strictly `income` and `expense` transactions in `[period.start, period.endExclusive)`.
  /// `transfer` and `adjustment` rows are never included.
  Stream<CycleSummary> watchCycleSummary(CyclePeriod period) {
    final query = _db.customSelect(
      '''
SELECT
  COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_income,
  COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense
FROM transactions
WHERE occurred_at >= ? AND occurred_at < ?
  AND type IN ('income', 'expense')
''',
      variables: [
        Variable.withDateTime(period.start),
        Variable.withDateTime(period.endExclusive),
      ],
      readsFrom: {_db.transactions},
    );

    return query.watchSingle().map(
          (row) => CycleSummary(
            totalIncome: row.read<int>('total_income'),
            totalExpense: row.read<int>('total_expense'),
          ),
        );
  }

  Future<CycleSummary> getCycleSummary(CyclePeriod period) async {
    final row = await _db.customSelect(
      '''
SELECT
  COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0) AS total_income,
  COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense
FROM transactions
WHERE occurred_at >= ? AND occurred_at < ?
  AND type IN ('income', 'expense')
''',
      variables: [
        Variable.withDateTime(period.start),
        Variable.withDateTime(period.endExclusive),
      ],
      readsFrom: {_db.transactions},
    ).getSingle();

    return CycleSummary(
      totalIncome: row.read<int>('total_income'),
      totalExpense: row.read<int>('total_expense'),
    );
  }

  Stream<int> watchPendingInboxCount() {
    return _db.watchPendingNotificationDraftCount();
  }
}
