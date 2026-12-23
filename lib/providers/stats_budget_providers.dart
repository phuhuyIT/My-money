import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/ledger_models.dart';
import '../data/models/stats_budget_models.dart';
import 'app_settings_provider.dart';
import 'database_providers.dart';
import 'ledger_providers.dart';

enum StatsPeriodMode { cycle, year, custom }

final statsPeriodModeProvider =
    StateProvider<StatsPeriodMode>((ref) => StatsPeriodMode.cycle);

final statsSelectedTypeProvider =
    StateProvider<String>((ref) => TransactionType.expense);

final statsSelectedYearProvider =
    StateProvider<int>((ref) => DateTime.now().year);

final statsCustomRangeProvider =
    StateProvider<DateRangePeriod?>((ref) => null);

final statsCashFlowMonthsProvider = StateProvider<int>((ref) => 6);

final statsEffectiveRangeProvider = Provider<DateRangePeriod>((ref) {
  final mode = ref.watch(statsPeriodModeProvider);
  switch (mode) {
    case StatsPeriodMode.cycle:
      return DateRangePeriod.fromCycle(ref.watch(selectedCycleProvider));
    case StatsPeriodMode.year:
      return DateRangePeriod.forYear(ref.watch(statsSelectedYearProvider));
    case StatsPeriodMode.custom:
      return ref.watch(statsCustomRangeProvider) ??
          DateRangePeriod.fromCycle(ref.watch(selectedCycleProvider));
  }
});

final categoryBreakdownProvider = StreamProvider<CategoryBreakdown>((ref) {
  final range = ref.watch(statsEffectiveRangeProvider);
  final type = ref.watch(statsSelectedTypeProvider);
  return ref
      .watch(statsRepositoryProvider)
      .watchCategoryBreakdown(range: range, type: type);
});

final cashFlowHistoryProvider =
    StreamProvider<List<MonthlyCashFlowPoint>>((ref) {
  final cycle = ref.watch(selectedCycleProvider);
  final startDay = ref.watch(
    appSettingsProvider.select((s) => s.monthStartDay),
  );
  final monthsCount = ref.watch(statsCashFlowMonthsProvider);

  return ref.watch(statsRepositoryProvider).watchCashFlowHistory(
        referenceDate: cycle.start,
        monthStartDay: startDay,
        monthsCount: monthsCount,
      );
});

final budgetProgressProvider = StreamProvider<List<BudgetProgress>>((ref) {
  final cycle = ref.watch(selectedCycleProvider);
  return ref.watch(budgetsRepositoryProvider).watchBudgetProgress(cycle);
});
