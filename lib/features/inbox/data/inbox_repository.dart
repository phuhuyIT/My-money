import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import 'notification_regex_engine.dart';

class InboxRepository {
  InboxRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  // --- Parser Rules CRUD ---

  Stream<List<ParserRule>> watchRules() {
    return (_db.select(_db.parserRules)
          ..orderBy([(r) => OrderingTerm.asc(r.name)]))
        .watch();
  }

  Future<List<ParserRule>> getRules() {
    return (_db.select(_db.parserRules)
          ..orderBy([(r) => OrderingTerm.asc(r.name)]))
        .get();
  }

  Future<String> upsertRule({
    String? id,
    required String name,
    required String packageName,
    required String regexPattern,
    int amountGroup = 1,
    String directionMode = DirectionMode.keyword,
    String incomeKeywords = '',
    String expenseKeywords = '',
    int? noteGroup,
    String? defaultAccountId,
    String? defaultCategoryId,
    bool isEnabled = true,
  }) async {
    final trimmedName = name.trim();
    final trimmedPkg = packageName.trim();
    final trimmedPattern = regexPattern.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Rule name cannot be empty.');
    }
    if (trimmedPkg.isEmpty) {
      throw ArgumentError.value(
        packageName,
        'packageName',
        'Package name cannot be empty.',
      );
    }
    // Validate regex compiles cleanly
    RegExp(trimmedPattern);

    final ruleId = id ?? _uuid.v4();
    await _db.into(_db.parserRules).insertOnConflictUpdate(
          ParserRulesCompanion.insert(
            id: ruleId,
            name: trimmedName,
            packageName: trimmedPkg,
            regexPattern: trimmedPattern,
            amountGroup: Value(amountGroup),
            directionMode: Value(directionMode),
            incomeKeywords: Value(incomeKeywords.trim()),
            expenseKeywords: Value(expenseKeywords.trim()),
            noteGroup: Value(noteGroup),
            defaultAccountId: Value(defaultAccountId),
            defaultCategoryId: Value(defaultCategoryId),
            isEnabled: Value(isEnabled),
          ),
        );
    return ruleId;
  }

  Future<void> toggleRuleEnabled(String id, bool enabled) async {
    await (_db.update(_db.parserRules)..where((r) => r.id.equals(id))).write(
      ParserRulesCompanion(isEnabled: Value(enabled)),
    );
  }

  Future<void> deleteRule(String id) async {
    await (_db.delete(_db.parserRules)..where((r) => r.id.equals(id))).go();
  }

  // --- Notification Drafts Workflow ---

  Stream<List<NotificationDraft>> watchPendingDrafts() {
    return (_db.select(_db.notificationDrafts)
          ..where((d) => d.status.equals('pending'))
          ..orderBy([(d) => OrderingTerm.desc(d.receivedAt)]))
        .watch();
  }

  /// Parses [event] against enabled rules and inserts a pending [NotificationDraft]
  /// if matched and not already present (by 60s `dedupHash`).
  Future<String?> ingestEvent(RawNotificationEvent event) async {
    final rules = await getRules();
    final matched = NotificationRegexEngine.matchFirst(
      rules: rules,
      event: event,
    );
    if (matched == null) return null;

    final existingDraft = await (_db.select(_db.notificationDrafts)
          ..where((d) => d.dedupHash.equals(matched.dedupHash))
          ..limit(1))
        .getSingleOrNull();
    if (existingDraft != null) return null;

    final existingTx = await (_db.select(_db.transactions)
          ..where((t) => t.dedupHash.equals(matched.dedupHash))
          ..limit(1))
        .getSingleOrNull();
    if (existingTx != null) return null;

    final id = _uuid.v4();
    await _db.into(_db.notificationDrafts).insert(
          NotificationDraftsCompanion.insert(
            id: id,
            packageName: event.packageName,
            rawTitle: Value(event.title),
            rawText: event.text,
            receivedAt: event.receivedAt,
            parsedAmount: matched.parsedAmount,
            parsedType: matched.parsedType,
            parsedNote: Value(matched.parsedNote),
            suggestedAccountId: Value(matched.rule.defaultAccountId),
            suggestedCategoryId: Value(matched.rule.defaultCategoryId),
            matchedRuleId: Value(matched.rule.id),
            status: const Value('pending'),
            dedupHash: matched.dedupHash,
          ),
        );
    return id;
  }

  /// Atomically creates a ledger transaction (`source = notification`) and marks [draft] approved.
  Future<String> approveDraft({
    required NotificationDraft draft,
    required int amount,
    required String type,
    required String accountId,
    required String categoryId,
    required String note,
    required DateTime occurredAt,
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Amount must be positive.');
    }
    if (type != TransactionType.expense && type != TransactionType.income) {
      throw ArgumentError.value(
        type,
        'type',
        'Approved draft must be expense or income.',
      );
    }

    return _db.transaction(() async {
      final txId = _uuid.v4();
      final now = DateTime.now();

      await _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              id: txId,
              type: type,
              amount: amount,
              accountId: accountId,
              toAccountId: const Value(null),
              categoryId: Value(categoryId),
              occurredAt: occurredAt,
              note: Value(note.trim()),
              source: const Value(TransactionSource.notification),
              dedupHash: Value(draft.dedupHash),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      await (_db.update(_db.notificationDrafts)
            ..where((d) => d.id.equals(draft.id)))
          .write(const NotificationDraftsCompanion(status: Value('approved')));

      return txId;
    });
  }

  Future<void> dismissDraft(String id) async {
    await (_db.update(_db.notificationDrafts)..where((d) => d.id.equals(id)))
        .write(const NotificationDraftsCompanion(status: Value('dismissed')));
  }

  Future<void> dismissAllPending() async {
    await (_db.update(_db.notificationDrafts)
          ..where((d) => d.status.equals('pending')))
        .write(const NotificationDraftsCompanion(status: Value('dismissed')));
  }
}
