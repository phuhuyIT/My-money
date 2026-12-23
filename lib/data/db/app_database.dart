import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/constants/default_seed_data.dart';

part 'app_database.g.dart';

@DataClassName('Account')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get accountGroup => text()();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  TextColumn get iconKey => text().withDefault(const Constant('wallet'))();
  IntColumn get colorValue =>
      integer().withDefault(const Constant(0xFF0F766E))();
  BoolColumn get includeInNetWorth =>
      boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (account_group IN ('cash', 'bank', 'ewallet', 'savings'))",
      ];
}

@DataClassName('MoneyCategory')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get parentId => text().nullable()();
  TextColumn get type => text()();
  TextColumn get nameEn => text()();
  TextColumn get nameVi => text()();
  TextColumn get iconKey => text().withDefault(const Constant('category'))();
  IntColumn get colorValue =>
      integer().withDefault(const Constant(0xFF64748B))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (type IN ('expense', 'income'))",
        'FOREIGN KEY (parent_id) REFERENCES categories (id) ON DELETE SET NULL',
      ];
}

@DataClassName('LedgerTransaction')
@TableIndex(name: 'idx_transactions_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'idx_transactions_dedup_hash', columns: {#dedupHash})
@TableIndex(name: 'idx_transactions_account_id', columns: {#accountId})
@TableIndex(name: 'idx_transactions_to_account_id', columns: {#toAccountId})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get receiptLocalPath => text().nullable()();
  TextColumn get receiptHash => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get dedupHash => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        "CHECK (type IN ('expense', 'income', 'transfer', 'adjustment'))",
        "CHECK ((type = 'transfer' AND to_account_id IS NOT NULL AND to_account_id != account_id AND category_id IS NULL) OR (type != 'transfer' AND to_account_id IS NULL))",
        "CHECK ((type IN ('transfer', 'adjustment') AND category_id IS NULL) OR (type IN ('expense', 'income')))",
        "CHECK (type = 'adjustment' OR amount > 0)",
        'FOREIGN KEY (account_id) REFERENCES accounts (id)',
        'FOREIGN KEY (to_account_id) REFERENCES accounts (id)',
        'FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL',
      ];
}

@DataClassName('Budget')
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().nullable()();
  IntColumn get amountLimit => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (amount_limit > 0)',
        'FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE',
      ];
}

@DataClassName('ParserRule')
class ParserRules extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get packageName => text()();
  TextColumn get regexPattern => text()();
  IntColumn get amountGroup => integer().withDefault(const Constant(1))();
  TextColumn get directionMode =>
      text().withDefault(const Constant('keyword'))();
  TextColumn get incomeKeywords => text().withDefault(const Constant(''))();
  TextColumn get expenseKeywords => text().withDefault(const Constant(''))();
  IntColumn get noteGroup => integer().nullable()();
  TextColumn get defaultAccountId => text().nullable()();
  TextColumn get defaultCategoryId => text().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'FOREIGN KEY (default_account_id) REFERENCES accounts (id) ON DELETE SET NULL',
        'FOREIGN KEY (default_category_id) REFERENCES categories (id) ON DELETE SET NULL',
      ];
}

@DataClassName('NotificationDraft')
@TableIndex(name: 'idx_notification_drafts_dedup_hash', columns: {#dedupHash})
@TableIndex(name: 'idx_notification_drafts_status', columns: {#status})
class NotificationDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get packageName => text()();
  TextColumn get rawTitle => text().withDefault(const Constant(''))();
  TextColumn get rawText => text()();
  DateTimeColumn get receivedAt => dateTime()();
  IntColumn get parsedAmount => integer()();
  TextColumn get parsedType => text()();
  TextColumn get parsedNote => text().withDefault(const Constant(''))();
  TextColumn get suggestedAccountId => text().nullable()();
  TextColumn get suggestedCategoryId => text().nullable()();
  TextColumn get matchedRuleId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get dedupHash => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'FOREIGN KEY (suggested_account_id) REFERENCES accounts (id) ON DELETE SET NULL',
        'FOREIGN KEY (suggested_category_id) REFERENCES categories (id) ON DELETE SET NULL',
        'FOREIGN KEY (matched_rule_id) REFERENCES parser_rules (id) ON DELETE SET NULL',
      ];
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Transactions,
    Budgets,
    ParserRules,
    NotificationDrafts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'my_money_ledger');
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await seedDefaultsIfEmpty();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Seeds starter accounts and 2-level categories if their tables are empty.
  /// Idempotent across repeated calls.
  Future<void> seedDefaultsIfEmpty() async {
    await transaction(() async {
      final existingAccount =
          await (select(accounts)..limit(1)).getSingleOrNull();
      if (existingAccount == null) {
        await batch((b) {
          b.insertAll(
            accounts,
            DefaultSeedData.accounts
                .map(
                  (a) => AccountsCompanion.insert(
                    id: a.id,
                    name: a.name,
                    accountGroup: a.group,
                    initialBalance: const Value(0),
                    iconKey: Value(a.iconKey),
                    colorValue: Value(a.colorValue),
                    includeInNetWorth: const Value(true),
                    sortOrder: Value(a.sortOrder),
                    isArchived: const Value(false),
                  ),
                )
                .toList(),
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      final existingCategory =
          await (select(categories)..limit(1)).getSingleOrNull();
      if (existingCategory == null) {
        final parents = DefaultSeedData.categories
            .where((c) => c.parentId == null)
            .toList();
        final children = DefaultSeedData.categories
            .where((c) => c.parentId != null)
            .toList();

        await batch((b) {
          b.insertAll(
            categories,
            parents
                .map(
                  (c) => CategoriesCompanion.insert(
                    id: c.id,
                    parentId: const Value(null),
                    type: c.type,
                    nameEn: c.nameEn,
                    nameVi: c.nameVi,
                    iconKey: Value(c.iconKey),
                    colorValue: Value(c.colorValue),
                    sortOrder: Value(c.sortOrder),
                    isArchived: const Value(false),
                  ),
                )
                .toList(),
            mode: InsertMode.insertOrIgnore,
          );
          b.insertAll(
            categories,
            children
                .map(
                  (c) => CategoriesCompanion.insert(
                    id: c.id,
                    parentId: Value(c.parentId),
                    type: c.type,
                    nameEn: c.nameEn,
                    nameVi: c.nameVi,
                    iconKey: Value(c.iconKey),
                    colorValue: Value(c.colorValue),
                    sortOrder: Value(c.sortOrder),
                    isArchived: const Value(false),
                  ),
                )
                .toList(),
            mode: InsertMode.insertOrIgnore,
          );
        });
      }
    });
  }

  static const String _accountsWithBalancesSql = '''
SELECT
  a.*,
  a.initial_balance + COALESCE((
    SELECT SUM(
      CASE
        WHEN t.type = 'income' AND t.account_id = a.id THEN t.amount
        WHEN t.type = 'expense' AND t.account_id = a.id THEN -t.amount
        WHEN t.type = 'transfer' AND t.account_id = a.id THEN -t.amount
        WHEN t.type = 'transfer' AND t.to_account_id = a.id THEN t.amount
        WHEN t.type = 'adjustment' AND t.account_id = a.id THEN t.amount
        ELSE 0
      END
    )
    FROM transactions t
    WHERE t.account_id = a.id OR t.to_account_id = a.id
  ), 0) AS current_balance
FROM accounts a
WHERE (? = 1 OR a.is_archived = 0)
ORDER BY a.sort_order ASC, a.name ASC
''';

  Stream<List<({Account account, int balance})>> watchAccountsWithBalances({
    bool includeArchived = false,
  }) {
    final query = customSelect(
      _accountsWithBalancesSql,
      variables: [Variable.withInt(includeArchived ? 1 : 0)],
      readsFrom: {accounts, transactions},
    );
    return query.watch().asyncMap(_mapAccountBalanceRows);
  }

  Future<List<({Account account, int balance})>> getAccountsWithBalances({
    bool includeArchived = false,
  }) async {
    final rows = await customSelect(
      _accountsWithBalancesSql,
      variables: [Variable.withInt(includeArchived ? 1 : 0)],
      readsFrom: {accounts, transactions},
    ).get();
    return _mapAccountBalanceRows(rows);
  }

  Future<List<({Account account, int balance})>> _mapAccountBalanceRows(
    List<QueryRow> rows,
  ) async {
    final result = <({Account account, int balance})>[];
    for (final row in rows) {
      final account = await accounts.mapFromRow(row);
      final balance = row.read<int>('current_balance');
      result.add((account: account, balance: balance));
    }
    return result;
  }

  Future<int?> getAccountBalance(String accountId) async {
    final row = await customSelect(
      '''
SELECT
  a.initial_balance + COALESCE((
    SELECT SUM(
      CASE
        WHEN t.type = 'income' AND t.account_id = a.id THEN t.amount
        WHEN t.type = 'expense' AND t.account_id = a.id THEN -t.amount
        WHEN t.type = 'transfer' AND t.account_id = a.id THEN -t.amount
        WHEN t.type = 'transfer' AND t.to_account_id = a.id THEN t.amount
        WHEN t.type = 'adjustment' AND t.account_id = a.id THEN t.amount
        ELSE 0
      END
    )
    FROM transactions t
    WHERE t.account_id = a.id OR t.to_account_id = a.id
  ), 0) AS current_balance
FROM accounts a
WHERE a.id = ?
''',
      variables: [Variable.withString(accountId)],
      readsFrom: {accounts, transactions},
    ).getSingleOrNull();
    return row?.read<int>('current_balance');
  }

  Stream<int> watchPendingNotificationDraftCount() {
    final countExp = notificationDrafts.id.count();
    final query = selectOnly(notificationDrafts)
      ..addColumns([countExp])
      ..where(notificationDrafts.status.equals('pending'));
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }
}
