import '../../core/utils/cycle_date_utils.dart';
import '../db/app_database.dart';
import 'ledger_models.dart';

class DateRangePeriod {
  const DateRangePeriod({
    required this.start,
    required this.endExclusive,
  });

  factory DateRangePeriod.fromCycle(CyclePeriod cycle) {
    return DateRangePeriod(
      start: cycle.start,
      endExclusive: cycle.endExclusive,
    );
  }

  factory DateRangePeriod.forYear(int year) {
    return DateRangePeriod(
      start: DateTime(year, 1, 1),
      endExclusive: DateTime(year + 1, 1, 1),
    );
  }

  factory DateRangePeriod.custom(
    DateTime startInclusive,
    DateTime endInclusive,
  ) {
    final s = DateTime(
      startInclusive.year,
      startInclusive.month,
      startInclusive.day,
    );
    final e = DateTime(
      endInclusive.year,
      endInclusive.month,
      endInclusive.day + 1,
    );
    return DateRangePeriod(start: s, endExclusive: e);
  }

  final DateTime start;
  final DateTime endExclusive;

  DateTime get inclusiveEndDate =>
      endExclusive.subtract(const Duration(days: 1));

  @override
  bool operator ==(Object other) {
    return other is DateRangePeriod &&
        other.start == start &&
        other.endExclusive == endExclusive;
  }

  @override
  int get hashCode => Object.hash(start, endExclusive);
}

class SubcategoryStat {
  const SubcategoryStat({
    required this.category,
    required this.isDirectParent,
    required this.totalAmount,
    required this.transactionCount,
    required this.share,
  });

  final MoneyCategory? category;
  final bool isDirectParent;
  final int totalAmount;
  final int transactionCount;
  final double share;
}

class CategoryStat {
  const CategoryStat({
    required this.mainCategory,
    required this.totalAmount,
    required this.transactionCount,
    required this.share,
    required this.subcategories,
    required this.transactions,
  });

  final MoneyCategory? mainCategory;
  final int totalAmount;
  final int transactionCount;
  final double share;
  final List<SubcategoryStat> subcategories;
  final List<TransactionWithDetails> transactions;
}

class CategoryBreakdown {
  const CategoryBreakdown({
    required this.type,
    required this.grandTotal,
    required this.items,
  });

  final String type;
  final int grandTotal;
  final List<CategoryStat> items;
}

class MonthlyCashFlowPoint {
  const MonthlyCashFlowPoint({
    required this.period,
    required this.totalIncome,
    required this.totalExpense,
  });

  final CyclePeriod period;
  final int totalIncome;
  final int totalExpense;

  int get net => totalIncome - totalExpense;
}

enum BudgetStatus { safe, warning, exceeded }

class BudgetProgress {
  const BudgetProgress({
    required this.budget,
    required this.category,
    required this.spentAmount,
    required this.hasSubcategories,
  });

  final Budget budget;
  final MoneyCategory? category;
  final int spentAmount;
  final bool hasSubcategories;

  int get limitAmount => budget.amountLimit;

  int get remainingAmount => limitAmount - spentAmount;

  double get usageRatio => limitAmount <= 0 ? 0.0 : spentAmount / limitAmount;

  BudgetStatus get status {
    if (spentAmount > limitAmount) {
      return BudgetStatus.exceeded;
    }
    if (spentAmount * 5 >= limitAmount * 4) {
      return BudgetStatus.warning;
    }
    return BudgetStatus.safe;
  }
}
