import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import '../models/ledger_models.dart';

class AccountsRepository {
  AccountsRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Stream<List<AccountWithBalance>> watchAccountsWithBalances({
    bool includeArchived = false,
  }) {
    return _db
        .watchAccountsWithBalances(includeArchived: includeArchived)
        .map(
          (rows) => rows
              .map(
                (r) => AccountWithBalance(account: r.account, balance: r.balance),
              )
              .toList(),
        );
  }

  Future<List<AccountWithBalance>> getAccountsWithBalances({
    bool includeArchived = false,
  }) async {
    final rows = await _db.getAccountsWithBalances(
      includeArchived: includeArchived,
    );
    return rows
        .map((r) => AccountWithBalance(account: r.account, balance: r.balance))
        .toList();
  }

  Stream<AccountWithBalance?> watchAccountWithBalance(String accountId) {
    return watchAccountsWithBalances(includeArchived: true).map((list) {
      for (final item in list) {
        if (item.account.id == accountId) return item;
      }
      return null;
    });
  }

  Future<int?> getAccountBalance(String accountId) {
    return _db.getAccountBalance(accountId);
  }

  Stream<int> watchNetWorth() {
    return watchAccountsWithBalances(includeArchived: false).map((list) {
      var total = 0;
      for (final item in list) {
        if (item.account.includeInNetWorth) {
          total += item.balance;
        }
      }
      return total;
    });
  }

  Future<int> getNetWorth() async {
    final list = await getAccountsWithBalances(includeArchived: false);
    var total = 0;
    for (final item in list) {
      if (item.account.includeInNetWorth) {
        total += item.balance;
      }
    }
    return total;
  }

  Future<String> createAccount({
    required String name,
    required String accountGroup,
    int initialBalance = 0,
    String iconKey = 'wallet',
    int colorValue = 0xFF0F766E,
    bool includeInNetWorth = true,
    int? sortOrder,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Account name cannot be empty.');
    }
    if (!AccountGroup.ordered.contains(accountGroup)) {
      throw ArgumentError.value(
        accountGroup,
        'accountGroup',
        'Invalid account group.',
      );
    }

    final id = _uuid.v4();
    final effectiveSort = sortOrder ?? await _nextSortOrder();
    await _db.into(_db.accounts).insert(
          AccountsCompanion.insert(
            id: id,
            name: trimmed,
            accountGroup: accountGroup,
            initialBalance: Value(initialBalance),
            iconKey: Value(iconKey),
            colorValue: Value(colorValue),
            includeInNetWorth: Value(includeInNetWorth),
            sortOrder: Value(effectiveSort),
          ),
        );
    return id;
  }

  Future<int> _nextSortOrder() async {
    final existing = await _db.select(_db.accounts).get();
    var maxSort = 0;
    for (final a in existing) {
      if (a.sortOrder > maxSort) maxSort = a.sortOrder;
    }
    return maxSort + 1;
  }

  Future<void> updateAccount({
    required String id,
    required String name,
    required String accountGroup,
    required int initialBalance,
    required String iconKey,
    required int colorValue,
    required bool includeInNetWorth,
    int? sortOrder,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Account name cannot be empty.');
    }
    if (!AccountGroup.ordered.contains(accountGroup)) {
      throw ArgumentError.value(
        accountGroup,
        'accountGroup',
        'Invalid account group.',
      );
    }

    await (_db.update(_db.accounts)..where((t) => t.id.equals(id))).write(
      AccountsCompanion(
        name: Value(trimmed),
        accountGroup: Value(accountGroup),
        initialBalance: Value(initialBalance),
        iconKey: Value(iconKey),
        colorValue: Value(colorValue),
        includeInNetWorth: Value(includeInNetWorth),
        sortOrder: sortOrder != null ? Value(sortOrder) : const Value.absent(),
      ),
    );
  }

  Future<void> archiveAccount(String id, {bool archived = true}) async {
    await (_db.update(_db.accounts)..where((t) => t.id.equals(id))).write(
      AccountsCompanion(isArchived: Value(archived)),
    );
  }

  /// Creates an auditable `adjustment` transaction so [accountId]'s derived
  /// balance equals [targetBalance]. Returns `null` if delta is 0.
  Future<String?> reconcileBalance({
    required String accountId,
    required int targetBalance,
    String note = '',
    DateTime? occurredAt,
  }) async {
    return _db.transaction(() async {
      final currentBalance = await _db.getAccountBalance(accountId);
      if (currentBalance == null) {
        throw StateError('Account $accountId not found.');
      }
      final delta = targetBalance - currentBalance;
      if (delta == 0) {
        return null;
      }
      final id = _uuid.v4();
      final now = DateTime.now();
      await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              id: id,
              type: TransactionType.adjustment,
              amount: delta,
              accountId: accountId,
              toAccountId: const Value(null),
              categoryId: const Value(null),
              occurredAt: occurredAt ?? now,
              note: Value(note.trim()),
              source: const Value(TransactionSource.manual),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      return id;
    });
  }
}
