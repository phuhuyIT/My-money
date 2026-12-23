import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_money/data/db/app_database.dart';
import 'package:my_money/data/models/ledger_models.dart';
import 'package:my_money/data/repositories/accounts_repository.dart';
import 'package:my_money/features/inbox/data/inbox_repository.dart';
import 'package:my_money/features/inbox/data/notification_regex_engine.dart';

import '../helpers/test_sqlite.dart';

void main() {
  ensureTestSqliteLoaded();

  group('NotificationRegexEngine', () {
    test('parseVndAmount normalizes VN and international formats to positive int', () {
      expect(NotificationRegexEngine.parseVndAmount('150.000'), 150000);
      expect(NotificationRegexEngine.parseVndAmount('1,250,000'), 1250000);
      expect(NotificationRegexEngine.parseVndAmount('+1.200.000 VND'), 1200000);
      expect(NotificationRegexEngine.parseVndAmount('-45.000 ₫'), 45000);
      expect(NotificationRegexEngine.parseVndAmount('150,000.00'), 150000);
      expect(NotificationRegexEngine.parseVndAmount('150.000,00'), 150000);
      expect(NotificationRegexEngine.parseVndAmount('0'), isNull);
      expect(NotificationRegexEngine.parseVndAmount('abc'), isNull);
      expect(NotificationRegexEngine.parseVndAmount(''), isNull);
    });

    test('matchRule supports sign, keyword, fixed_expense, fixed_income, and noteGroup', () {
      final ts = DateTime.utc(2026, 12, 23, 10, 0, 15);

      final vcbRule = ParserRule(
        id: 'r1',
        name: 'VCB',
        packageName: 'com.VCB',
        regexPattern: r'([+-]?\s?[\d.,]+)\s*VND(?:.*?ND[:\s]+(.+))?',
        amountGroup: 1,
        directionMode: DirectionMode.sign,
        incomeKeywords: '+,nhận',
        expenseKeywords: '-,trừ',
        noteGroup: 2,
        defaultAccountId: 'acc_bank',
        defaultCategoryId: 'cat_food_dining',
        isEnabled: true,
      );

      final expenseMatch = NotificationRegexEngine.matchRule(
        rule: vcbRule,
        event: RawNotificationEvent(
          packageName: 'com.VCB',
          title: 'VCB Digibank',
          text: 'SD TK 123 -150.000 VND. ND: GrabFood lunch',
          receivedAt: ts,
        ),
      );
      expect(expenseMatch, isNotNull);
      expect(expenseMatch!.parsedAmount, 150000);
      expect(expenseMatch.parsedType, TransactionType.expense);
      expect(expenseMatch.parsedNote, 'GrabFood lunch');

      final incomeMatch = NotificationRegexEngine.matchRule(
        rule: vcbRule,
        event: RawNotificationEvent(
          packageName: 'com.VCB',
          title: 'VCB Digibank',
          text: 'SD TK 123 +5.000.000 VND. ND: Salary Dec',
          receivedAt: ts,
        ),
      );
      expect(incomeMatch, isNotNull);
      expect(incomeMatch!.parsedAmount, 5000000);
      expect(incomeMatch.parsedType, TransactionType.income);
      expect(incomeMatch.parsedNote, 'Salary Dec');

      // Keyword mode
      final momoRule = vcbRule.copyWith(
        id: 'r2',
        packageName: 'com.mservice.momotransfer',
        regexPattern: r'([\d.,]+)\s*đ',
        directionMode: DirectionMode.keyword,
        incomeKeywords: 'nhận tiền,hoàn tiền',
        expenseKeywords: 'thanh toán,trả tiền',
      );
      final momoMatch = NotificationRegexEngine.matchRule(
        rule: momoRule,
        event: RawNotificationEvent(
          packageName: 'com.mservice.momotransfer',
          title: 'MoMo',
          text: 'Bạn được hoàn tiền 25.000đ',
          receivedAt: ts,
        ),
      );
      expect(momoMatch!.parsedAmount, 25000);
      expect(momoMatch.parsedType, TransactionType.income);

      // Fixed direction modes
      final fixedExp = momoRule.copyWith(directionMode: DirectionMode.fixedExpense);
      expect(
        NotificationRegexEngine.matchRule(
          rule: fixedExp,
          event: RawNotificationEvent(
            packageName: 'com.mservice.momotransfer',
            title: 'MoMo',
            text: 'Bạn được hoàn tiền 25.000đ',
            receivedAt: ts,
          ),
        )!
            .parsedType,
        TransactionType.expense,
      );

      final fixedInc = momoRule.copyWith(directionMode: DirectionMode.fixedIncome);
      expect(
        NotificationRegexEngine.matchRule(
          rule: fixedInc,
          event: RawNotificationEvent(
            packageName: 'com.mservice.momotransfer',
            title: 'MoMo',
            text: 'Bạn đã thanh toán 25.000đ',
            receivedAt: ts,
          ),
        )!
            .parsedType,
        TransactionType.income,
      );

      // Disabled rule, package mismatch, invalid regex
      expect(
        NotificationRegexEngine.matchRule(
          rule: vcbRule.copyWith(isEnabled: false),
          event: RawNotificationEvent(
            packageName: 'com.VCB',
            title: '',
            text: '-150.000 VND',
            receivedAt: ts,
          ),
        ),
        isNull,
      );
      expect(
        NotificationRegexEngine.matchRule(
          rule: vcbRule,
          event: RawNotificationEvent(
            packageName: 'com.other.bank',
            title: '',
            text: '-150.000 VND',
            receivedAt: ts,
          ),
        ),
        isNull,
      );
      expect(
        NotificationRegexEngine.matchRule(
          rule: vcbRule.copyWith(regexPattern: r'([unclosed'),
          event: RawNotificationEvent(
            packageName: 'com.VCB',
            title: '',
            text: '-150.000 VND',
            receivedAt: ts,
          ),
        ),
        isNull,
      );
    });

    test('dedupHash buckets notifications by 60-second window', () {
      final t1 = DateTime.utc(2026, 12, 23, 10, 5, 10);
      final t2 = DateTime.utc(2026, 12, 23, 10, 5, 59);
      final t3 = DateTime.utc(2026, 12, 23, 10, 6, 0);

      final h1 = NotificationRegexEngine.computeDedupHash(
        packageName: 'com.VCB',
        parsedAmount: 50000,
        rawText: 'Paid 50.000 VND',
        receivedAt: t1,
      );
      final h2 = NotificationRegexEngine.computeDedupHash(
        packageName: 'com.VCB',
        parsedAmount: 50000,
        rawText: '  paid   50.000 vnd ',
        receivedAt: t2,
      );
      final h3 = NotificationRegexEngine.computeDedupHash(
        packageName: 'com.VCB',
        parsedAmount: 50000,
        rawText: 'Paid 50.000 VND',
        receivedAt: t3,
      );

      expect(h1, h2);
      expect(h1, isNot(h3));
    });
  });

  group('InboxRepository', () {
    late AppDatabase db;
    late AccountsRepository accountsRepo;
    late InboxRepository inboxRepo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      accountsRepo = AccountsRepository(db);
      inboxRepo = InboxRepository(db);
      await accountsRepo.getAccountsWithBalances();
    });

    tearDown(() async {
      await db.close();
    });

    test('ingestEvent deduplicates, approveDraft posts transaction atomically, dismissDraft leaves balances unchanged', () async {
      final preset = StarterParserTemplate.presets.first;
      await inboxRepo.upsertRule(
        name: preset.name,
        packageName: preset.packageName,
        regexPattern: preset.regexPattern,
        amountGroup: preset.amountGroup,
        noteGroup: preset.noteGroup,
        directionMode: preset.directionMode,
        incomeKeywords: preset.incomeKeywords,
        expenseKeywords: preset.expenseKeywords,
        defaultAccountId: 'acc_bank',
        defaultCategoryId: 'cat_food_dining',
      );

      final ts1 = DateTime.utc(2026, 12, 23, 12, 0, 10);
      final ev1 = RawNotificationEvent(
        packageName: 'com.VCB',
        title: 'VCB',
        text: 'SD TK 123 -120.000 VND. ND: Lunch',
        receivedAt: ts1,
      );
      final ev1Dup = RawNotificationEvent(
        packageName: 'com.VCB',
        title: 'VCB',
        text: 'SD TK 123 -120.000 VND. ND: Lunch',
        receivedAt: DateTime.utc(2026, 12, 23, 12, 0, 45),
      );

      final draftId1 = await inboxRepo.ingestEvent(ev1);
      expect(draftId1, isNotNull);
      expect(await inboxRepo.ingestEvent(ev1Dup), isNull);

      final pending = await inboxRepo.watchPendingDrafts().first;
      expect(pending.length, 1);

      final txId = await inboxRepo.approveDraft(
        draft: pending.first,
        amount: pending.first.parsedAmount,
        type: pending.first.parsedType,
        accountId: 'acc_bank',
        categoryId: 'cat_food_dining',
        note: pending.first.parsedNote,
        occurredAt: pending.first.receivedAt,
      );
      expect(txId, isNotNull);

      final createdTx = await (db.select(db.transactions)
            ..where((t) => t.id.equals(txId)))
          .getSingle();
      expect(createdTx.source, TransactionSource.notification);
      expect(await accountsRepo.getAccountBalance('acc_bank'), -120000);
      expect(await inboxRepo.watchPendingDrafts().first, isEmpty);

      // Re-ingesting the same notification after approval is still skipped
      expect(await inboxRepo.ingestEvent(ev1), isNull);

      // Dismiss leaves balances unchanged
      final ev2 = RawNotificationEvent(
        packageName: 'com.VCB',
        title: 'VCB',
        text: 'SD TK 123 -80.000 VND. ND: Ignored',
        receivedAt: DateTime.utc(2026, 12, 23, 12, 5, 0),
      );
      final draftId2 = await inboxRepo.ingestEvent(ev2);
      expect(draftId2, isNotNull);
      await inboxRepo.dismissDraft(draftId2!);
      expect(await accountsRepo.getAccountBalance('acc_bank'), -120000);
      expect(await inboxRepo.watchPendingDrafts().first, isEmpty);
    });
  });
}
