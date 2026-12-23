import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/cycle_date_utils.dart';
import '../data/db/app_database.dart';
import '../data/models/ledger_models.dart';
import 'app_settings_provider.dart';
import 'database_providers.dart';

final selectedCycleOffsetProvider = StateProvider<int>((ref) => 0);

final selectedCycleProvider = Provider<CyclePeriod>((ref) {
  final startDay = ref.watch(
    appSettingsProvider.select((s) => s.monthStartDay),
  );
  final offset = ref.watch(selectedCycleOffsetProvider);
  final current = CycleDateUtils.periodForDate(DateTime.now(), startDay);
  if (offset == 0) return current;
  return CycleDateUtils.shiftPeriod(current, offset, startDay);
});

final accountsWithBalancesProvider =
    StreamProvider<List<AccountWithBalance>>((ref) {
  return ref
      .watch(accountsRepositoryProvider)
      .watchAccountsWithBalances(includeArchived: false);
});

final allAccountsWithBalancesProvider =
    StreamProvider<List<AccountWithBalance>>((ref) {
  return ref
      .watch(accountsRepositoryProvider)
      .watchAccountsWithBalances(includeArchived: true);
});

final netWorthProvider = StreamProvider<int>((ref) {
  return ref.watch(accountsRepositoryProvider).watchNetWorth();
});

final categoriesProvider = StreamProvider<List<MoneyCategory>>((ref) {
  return ref
      .watch(categoriesRepositoryProvider)
      .watchAllCategories(includeArchived: false);
});

final expenseCategoryTreeProvider =
    StreamProvider<List<CategoryNode>>((ref) {
  return ref
      .watch(categoriesRepositoryProvider)
      .watchCategoryTree(TransactionType.expense);
});

final incomeCategoryTreeProvider =
    StreamProvider<List<CategoryNode>>((ref) {
  return ref
      .watch(categoriesRepositoryProvider)
      .watchCategoryTree(TransactionType.income);
});

final cycleTransactionsProvider =
    StreamProvider<List<TransactionWithDetails>>((ref) {
  final cycle = ref.watch(selectedCycleProvider);
  return ref.watch(transactionsRepositoryProvider).watchTransactionsForCycle(cycle);
});

final cycleSummaryProvider = StreamProvider<CycleSummary>((ref) {
  final cycle = ref.watch(selectedCycleProvider);
  return ref.watch(transactionsRepositoryProvider).watchCycleSummary(cycle);
});

final accountWithBalanceProvider =
    StreamProvider.family<AccountWithBalance?, String>((ref, accountId) {
  return ref
      .watch(accountsRepositoryProvider)
      .watchAccountWithBalance(accountId);
});

final accountTransactionsProvider =
    StreamProvider.family<List<TransactionWithDetails>, String>((ref, accountId) {
  return ref
      .watch(transactionsRepositoryProvider)
      .watchTransactionsForAccount(accountId);
});

final pendingInboxCountProvider = StreamProvider<int>((ref) {
  return ref.watch(transactionsRepositoryProvider).watchPendingInboxCount();
});
