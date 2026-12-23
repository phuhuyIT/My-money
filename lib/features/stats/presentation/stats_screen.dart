import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/cycle_date_utils.dart';
import '../../../core/widgets/app_shell_actions.dart';
import '../../../data/models/ledger_models.dart';
import '../../../data/models/stats_budget_models.dart';
import '../../../providers/ledger_providers.dart';
import '../../../providers/stats_budget_providers.dart';
import 'category_drilldown_sheet.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int? _touchedPieIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final periodMode = ref.watch(statsPeriodModeProvider);
    final selectedType = ref.watch(statsSelectedTypeProvider);
    final cycle = ref.watch(selectedCycleProvider);
    final offset = ref.watch(selectedCycleOffsetProvider);
    final selectedYear = ref.watch(statsSelectedYearProvider);
    final effectiveRange = ref.watch(statsEffectiveRangeProvider);
    final breakdownAsync = ref.watch(categoryBreakdownProvider);
    final cashFlowAsync = ref.watch(cashFlowHistoryProvider);
    final cashFlowMonths = ref.watch(statsCashFlowMonthsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navStats),
        actions: const [AppShellActions()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          SegmentedButton<StatsPeriodMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: StatsPeriodMode.cycle,
                label: Text(l10n.statsPeriodCycle),
              ),
              ButtonSegment(
                value: StatsPeriodMode.year,
                label: Text(l10n.statsPeriodYear),
              ),
              ButtonSegment(
                value: StatsPeriodMode.custom,
                label: Text(l10n.statsPeriodCustom),
              ),
            ],
            selected: {periodMode},
            onSelectionChanged: (sel) {
              setState(() => _touchedPieIndex = null);
              ref.read(statsPeriodModeProvider.notifier).state = sel.first;
            },
          ),
          const SizedBox(height: 8),
          _buildPeriodNavigator(
            context,
            mode: periodMode,
            cycle: cycle,
            offset: offset,
            selectedYear: selectedYear,
            effectiveRange: effectiveRange,
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: TransactionType.expense,
                label: Text(l10n.txTypeExpense),
              ),
              ButtonSegment(
                value: TransactionType.income,
                label: Text(l10n.txTypeIncome),
              ),
            ],
            selected: {selectedType},
            onSelectionChanged: (sel) {
              setState(() => _touchedPieIndex = null);
              ref.read(statsSelectedTypeProvider.notifier).state = sel.first;
            },
          ),
          const SizedBox(height: 12),
          breakdownAsync.when(
            loading: () => const Card(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(l10n.commonErrorGeneric(e.toString())),
              ),
            ),
            data: (breakdown) =>
                _buildBreakdownSection(context, breakdown, selectedType),
          ),
          const SizedBox(height: 14),
          _buildCashFlowSection(
            context,
            cashFlowAsync: cashFlowAsync,
            monthsCount: cashFlowMonths,
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodNavigator(
    BuildContext context, {
    required StatsPeriodMode mode,
    required CyclePeriod cycle,
    required int offset,
    required int selectedYear,
    required DateRangePeriod effectiveRange,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (mode == StatsPeriodMode.cycle) {
      final startFmt = DateFormat.MMMd(locale).format(cycle.start);
      final endFmt = DateFormat.yMMMd(locale).format(cycle.inclusiveEndDate);
      return Row(
        children: [
          IconButton(
            tooltip: l10n.txCyclePrevious,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () {
              ref.read(selectedCycleOffsetProvider.notifier).state--;
            },
          ),
          Expanded(
            child: InkWell(
              onTap: offset == 0
                  ? null
                  : () {
                      ref.read(selectedCycleOffsetProvider.notifier).state = 0;
                    },
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Text(
                      '$startFmt – $endFmt',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (offset != 0)
                      Text(
                        l10n.txCycleJumpCurrent,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.txCycleNext,
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () {
              ref.read(selectedCycleOffsetProvider.notifier).state++;
            },
          ),
        ],
      );
    }

    if (mode == StatsPeriodMode.year) {
      return Row(
        children: [
          IconButton(
            tooltip: l10n.statsPreviousYear,
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () {
              ref.read(statsSelectedYearProvider.notifier).state--;
            },
          ),
          Expanded(
            child: Center(
              child: Text(
                '$selectedYear',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.statsNextYear,
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () {
              ref.read(statsSelectedYearProvider.notifier).state++;
            },
          ),
        ],
      );
    }

    final startFmt = DateFormat.yMMMd(locale).format(effectiveRange.start);
    final endFmt =
        DateFormat.yMMMd(locale).format(effectiveRange.inclusiveEndDate);

    return Center(
      child: OutlinedButton.icon(
        onPressed: () async {
          final picked = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            initialDateRange: DateTimeRange(
              start: effectiveRange.start,
              end: effectiveRange.inclusiveEndDate,
            ),
          );
          if (picked != null && mounted) {
            ref.read(statsCustomRangeProvider.notifier).state =
                DateRangePeriod.custom(picked.start, picked.end);
          }
        },
        icon: const Icon(Icons.date_range_outlined, size: 18),
        label: Text('$startFmt – $endFmt'),
      ),
    );
  }

  Widget _buildBreakdownSection(
    BuildContext context,
    CategoryBreakdown breakdown,
    String type,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accentColor =
        type == TransactionType.income ? AppColors.income : AppColors.expense;

    if (breakdown.items.isEmpty || breakdown.grandTotal == 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                type == TransactionType.income
                    ? l10n.statsEmptyIncome
                    : l10n.statsEmptyExpense,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final safeTouched = (_touchedPieIndex != null &&
            _touchedPieIndex! >= 0 &&
            _touchedPieIndex! < breakdown.items.length)
        ? _touchedPieIndex
        : null;
    final touchedStat =
        safeTouched != null ? breakdown.items[safeTouched] : null;
    final centerLabel = touchedStat != null
        ? (touchedStat.mainCategory != null
            ? context.categoryDisplayName(touchedStat.mainCategory!)
            : l10n.statsUncategorized)
        : (type == TransactionType.income
            ? l10n.txSummaryIncome
            : l10n.txSummaryExpense);
    final centerAmount = touchedStat?.totalAmount ?? breakdown.grandTotal;

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.statsCategoryBreakdown,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          centerSpaceRadius: 58,
                          sectionsSpace: 2,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                if (_touchedPieIndex != null) {
                                  setState(() => _touchedPieIndex = null);
                                }
                                return;
                              }
                              final idx =
                                  response.touchedSection!.touchedSectionIndex;
                              if (idx != _touchedPieIndex) {
                                setState(() => _touchedPieIndex = idx);
                              }
                            },
                          ),
                          sections: [
                            for (var i = 0; i < breakdown.items.length; i++)
                              _buildPieSection(
                                context,
                                stat: breakdown.items[i],
                                isTouched: safeTouched == i,
                              ),
                          ],
                        ),
                      ),
                      IgnorePointer(
                        child: SizedBox(
                          width: 104,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                centerLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  CurrencyFormatter.formatVnd(centerAmount),
                                  style: AppTheme.moneyStyle(
                                    context,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: accentColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    l10n.statsDrilldownHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < breakdown.items.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 64),
                _buildCategoryStatRow(
                  context,
                  stat: breakdown.items[i],
                  type: type,
                  accentColor: accentColor,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  PieChartSectionData _buildPieSection(
    BuildContext context, {
    required CategoryStat stat,
    required bool isTouched,
  }) {
    final color = stat.mainCategory != null
        ? Color(stat.mainCategory!.colorValue)
        : Theme.of(context).colorScheme.outline;
    final pct = (stat.share * 100).round();

    return PieChartSectionData(
      color: color,
      value: stat.totalAmount.toDouble(),
      radius: isTouched ? 52 : 44,
      title: pct >= 7 ? '$pct%' : '',
      titleStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    );
  }

  Widget _buildCategoryStatRow(
    BuildContext context, {
    required CategoryStat stat,
    required String type,
    required Color accentColor,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cat = stat.mainCategory;
    final color = cat != null
        ? Color(cat.colorValue)
        : theme.colorScheme.outline;
    final name = cat != null
        ? context.categoryDisplayName(cat)
        : l10n.statsUncategorized;

    return InkWell(
      onTap: () => showCategoryDrilldownSheet(
        context,
        stat: stat,
        type: type,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.15),
              foregroundColor: color,
              child: Icon(
                cat != null
                    ? DefaultSeedData.iconForKey(cat.iconKey)
                    : Icons.category_outlined,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(stat.share * 100).toStringAsFixed(1)}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        CurrencyFormatter.formatVnd(stat.totalAmount),
                        style: AppTheme.moneyStyle(
                          context,
                          fontSize: 14,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: stat.share.clamp(0.0, 1.0),
                      minHeight: 5,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.14),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.statsTxCount(stat.transactionCount),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashFlowSection(
    BuildContext context, {
    required AsyncValue<List<MonthlyCashFlowPoint>> cashFlowAsync,
    required int monthsCount,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.statsCashFlow,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 6, label: Text(l10n.statsCashFlow6M)),
                    ButtonSegment(value: 12, label: Text(l10n.statsCashFlow12M)),
                  ],
                  selected: {monthsCount},
                  onSelectionChanged: (sel) {
                    ref.read(statsCashFlowMonthsProvider.notifier).state =
                        sel.first;
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _LegendDot(color: AppColors.income, label: l10n.txSummaryIncome),
                const SizedBox(width: 14),
                _LegendDot(
                  color: AppColors.expense,
                  label: l10n.txSummaryExpense,
                ),
              ],
            ),
            const SizedBox(height: 14),
            cashFlowAsync.when(
              loading: () => const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text(l10n.commonErrorGeneric(e.toString())),
              data: (points) {
                var maxAmount = 0;
                var sumIncome = 0;
                var sumExpense = 0;
                for (final p in points) {
                  sumIncome += p.totalIncome;
                  sumExpense += p.totalExpense;
                  if (p.totalIncome > maxAmount) maxAmount = p.totalIncome;
                  if (p.totalExpense > maxAmount) maxAmount = p.totalExpense;
                }
                final maxY = maxAmount <= 0 ? 1000000.0 : maxAmount * 1.2;
                final rodWidth = points.length > 8 ? 6.0 : 10.0;

                return Column(
                  children: [
                    SizedBox(
                      height: 210,
                      child: BarChart(
                        BarChartData(
                          maxY: maxY,
                          minY: 0,
                          alignment: BarChartAlignment.spaceAround,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: maxY / 4,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.4),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barTouchData: BarTouchData(
                            touchTooltipData: BarTouchTooltipData(
                              fitInsideHorizontally: true,
                              fitInsideVertically: true,
                              getTooltipColor: (_) =>
                                  theme.colorScheme.inverseSurface,
                              getTooltipItem:
                                  (group, groupIndex, rod, rodIndex) {
                                final point = points[group.x];
                                final labelDate = DateFormat.yMMM(locale)
                                    .format(point.period.start);
                                final inText = CurrencyFormatter.formatVnd(
                                  point.totalIncome,
                                );
                                final outText = CurrencyFormatter.formatVnd(
                                  point.totalExpense,
                                );
                                return BarTooltipItem(
                                  '$labelDate\n+$inText\n-$outText',
                                  TextStyle(
                                    color: theme.colorScheme.onInverseSurface,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 44,
                                interval: maxY / 4,
                                getTitlesWidget: (value, meta) {
                                  if (value <= 0) {
                                    return const SizedBox.shrink();
                                  }
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text(
                                      CurrencyFormatter.formatCompactVnd(
                                        value.round(),
                                      ),
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, meta) {
                                  final idx = value.toInt();
                                  if (idx < 0 || idx >= points.length) {
                                    return const SizedBox.shrink();
                                  }
                                  if (points.length > 8 && idx.isOdd) {
                                    return const SizedBox.shrink();
                                  }
                                  final mLabel = DateFormat.MMM(locale)
                                      .format(points[idx].period.start);
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text(
                                      mLabel,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 10,
                                        color: theme
                                            .colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            for (var i = 0; i < points.length; i++)
                              BarChartGroupData(
                                x: i,
                                barsSpace: 3,
                                barRods: [
                                  BarChartRodData(
                                    toY: points[i].totalIncome.toDouble(),
                                    color: AppColors.income,
                                    width: rodWidth,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                  BarChartRodData(
                                    toY: points[i].totalExpense.toDouble(),
                                    color: AppColors.expense,
                                    width: rodWidth,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _CashFlowStat(
                          label: l10n.txSummaryIncome,
                          amount: sumIncome,
                          color: AppColors.income,
                        ),
                        const SizedBox(width: 8),
                        _CashFlowStat(
                          label: l10n.txSummaryExpense,
                          amount: sumExpense,
                          color: AppColors.expense,
                        ),
                        const SizedBox(width: 8),
                        _CashFlowStat(
                          label: l10n.txSummaryNet,
                          amount: sumIncome - sumExpense,
                          color: (sumIncome - sumExpense) >= 0
                              ? AppColors.primary
                              : AppColors.expense,
                          showPlus: true,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _CashFlowStat extends StatelessWidget {
  const _CashFlowStat({
    required this.label,
    required this.amount,
    required this.color,
    this.showPlus = false,
  });

  final String label;
  final int amount;
  final Color color;
  final bool showPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatVnd(amount, showPlus: showPlus),
              style: AppTheme.moneyStyle(
                context,
                fontSize: 13,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
