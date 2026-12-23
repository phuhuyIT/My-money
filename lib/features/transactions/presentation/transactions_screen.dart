import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/cycle_date_utils.dart';
import '../../../core/widgets/app_shell_actions.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/ledger_providers.dart';
import 'fast_entry_sheet.dart';
import 'widgets/transaction_tile.dart';

enum _TransactionsViewMode { daily, calendar }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  _TransactionsViewMode _viewMode = _TransactionsViewMode.daily;
  TransactionFilter _filter = const TransactionFilter();
  final TextEditingController _searchController = TextEditingController();

  DateTime? _selectedDay;
  DateTime? _focusedDay;
  CyclePeriod? _lastObservedCycle;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cycle = ref.watch(selectedCycleProvider);
    final offset = ref.watch(selectedCycleOffsetProvider);
    final summaryAsync = ref.watch(cycleSummaryProvider);
    final txsAsync = ref.watch(cycleTransactionsProvider);
    final accounts = ref.watch(accountsWithBalancesProvider).valueOrNull ??
        const <AccountWithBalance>[];
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <MoneyCategory>[];

    // Keep calendar focus synced to the selected cycle
    if (_lastObservedCycle != cycle) {
      _lastObservedCycle = cycle;
      final now = DateTime.now();
      final todayLocal = DateTime(now.year, now.month, now.day);
      final defaultDay =
          cycle.contains(todayLocal) ? todayLocal : cycle.start;
      _focusedDay = defaultDay;
      _selectedDay = defaultDay;
    }

    final rawTransactions =
        txsAsync.valueOrNull ?? const <TransactionWithDetails>[];
    final filteredTransactions = _applyFilter(rawTransactions);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navTransactions),
        actions: const [AppShellActions()],
      ),
      body: Column(
        children: [
          _buildCycleSwitcher(context, cycle, offset),
          _buildSummaryCard(context, summaryAsync),
          _buildFilterBar(context, accounts, categories),
          Expanded(
            child: txsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(l10n.commonErrorGeneric(e.toString()))),
              data: (_) {
                if (_viewMode == _TransactionsViewMode.daily) {
                  return _buildDailyList(context, filteredTransactions);
                }
                return _buildCalendarView(
                  context,
                  cycle,
                  filteredTransactions,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleSwitcher(
    BuildContext context,
    CyclePeriod cycle,
    int offset,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final startFmt = DateFormat.MMMd(locale).format(cycle.start);
    final endFmt = DateFormat.yMMMd(locale).format(cycle.inclusiveEndDate);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: Row(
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
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    AsyncValue<CycleSummary> summaryAsync,
  ) {
    final l10n = context.l10n;
    final summary =
        summaryAsync.valueOrNull ?? const CycleSummary(totalIncome: 0, totalExpense: 0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              _SummaryMetric(
                label: l10n.txSummaryIncome,
                amount: summary.totalIncome,
                color: AppColors.income,
              ),
              const SizedBox(width: 8),
              _SummaryMetric(
                label: l10n.txSummaryExpense,
                amount: summary.totalExpense,
                color: AppColors.expense,
              ),
              const SizedBox(width: 8),
              _SummaryMetric(
                label: l10n.txSummaryNet,
                amount: summary.net,
                color: summary.net >= 0
                    ? AppColors.primary
                    : AppColors.expense,
                showPlus: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    List<AccountWithBalance> accounts,
    List<MoneyCategory> categories,
  ) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _filter = _filter.copyWith(query: value);
                    });
                  },
                  decoration: InputDecoration(
                    hintText: l10n.txSearchHint,
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _filter = _filter.copyWith(query: '');
                              });
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SegmentedButton<_TransactionsViewMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _TransactionsViewMode.daily,
                    icon: const Icon(Icons.view_agenda_outlined, size: 18),
                    tooltip: l10n.txViewDaily,
                  ),
                  ButtonSegment(
                    value: _TransactionsViewMode.calendar,
                    icon: const Icon(Icons.calendar_month_outlined, size: 18),
                    tooltip: l10n.txViewCalendar,
                  ),
                ],
                selected: {_viewMode},
                onSelectionChanged: (sel) {
                  setState(() => _viewMode = sel.first);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _typeChip(null, l10n.commonAll),
                const SizedBox(width: 6),
                _typeChip(TransactionType.expense, l10n.txTypeExpense),
                const SizedBox(width: 6),
                _typeChip(TransactionType.income, l10n.txTypeIncome),
                const SizedBox(width: 6),
                _typeChip(TransactionType.transfer, l10n.txTypeTransfer),
                const SizedBox(width: 6),
                FilterChip(
                  label: Text(
                    _filter.accountId == null
                        ? l10n.txFilterAccount
                        : accounts
                                .where((a) => a.account.id == _filter.accountId)
                                .firstOrNull
                                ?.account
                                .name ??
                            l10n.txFilterAccount,
                  ),
                  selected: _filter.accountId != null,
                  onSelected: (_) => _pickAccountFilter(accounts),
                ),
                const SizedBox(width: 6),
                FilterChip(
                  label: Text(
                    _filter.categoryId == null
                        ? l10n.txFilterCategory
                        : (() {
                            final cat = categories
                                .where((c) => c.id == _filter.categoryId)
                                .firstOrNull;
                            return cat != null
                                ? context.categoryDisplayName(cat)
                                : l10n.txFilterCategory;
                          })(),
                  ),
                  selected: _filter.categoryId != null,
                  onSelected: (_) => _pickCategoryFilter(categories),
                ),
                if (!_filter.isEmpty) ...[
                  const SizedBox(width: 6),
                  ActionChip(
                    avatar: const Icon(Icons.clear_all_rounded, size: 16),
                    label: Text(l10n.actionReset),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _filter = const TransactionFilter());
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeChip(String? type, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter.type == type,
      onSelected: (_) {
        setState(() {
          _filter = _filter.copyWith(type: () => type);
        });
      },
    );
  }

  Future<void> _pickAccountFilter(List<AccountWithBalance> accounts) async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(l10n.txFilterAllAccounts),
              trailing: _filter.accountId == null
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.of(ctx).pop(''),
            ),
            for (final acc in accounts)
              ListTile(
                title: Text(acc.account.name),
                trailing: _filter.accountId == acc.account.id
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(ctx).pop(acc.account.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _filter = _filter.copyWith(
        accountId: () => picked.isEmpty ? null : picked,
      );
    });
  }

  Future<void> _pickCategoryFilter(List<MoneyCategory> categories) async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(l10n.txFilterAllCategories),
              trailing: _filter.categoryId == null
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.of(ctx).pop(''),
            ),
            for (final cat in categories)
              ListTile(
                contentPadding: EdgeInsets.only(
                  left: cat.parentId == null ? 16 : 36,
                  right: 16,
                ),
                title: Text(context.categoryDisplayName(cat)),
                trailing: _filter.categoryId == cat.id
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.of(ctx).pop(cat.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _filter = _filter.copyWith(
        categoryId: () => picked.isEmpty ? null : picked,
      );
    });
  }

  List<TransactionWithDetails> _applyFilter(
    List<TransactionWithDetails> items,
  ) {
    final q = _filter.query.trim().toLowerCase();
    return items.where((item) {
      final tx = item.transaction;
      if (_filter.type != null && tx.type != _filter.type) {
        return false;
      }
      if (_filter.accountId != null &&
          tx.accountId != _filter.accountId &&
          tx.toAccountId != _filter.accountId) {
        return false;
      }
      if (_filter.categoryId != null) {
        final matchesExact = tx.categoryId == _filter.categoryId;
        final matchesParent = item.parentCategory?.id == _filter.categoryId;
        if (!matchesExact && !matchesParent) {
          return false;
        }
      }
      if (q.isNotEmpty) {
        final haystack = <String>[
          tx.note,
          item.account.name,
          item.toAccount?.name ?? '',
          item.category?.nameEn ?? '',
          item.category?.nameVi ?? '',
          item.parentCategory?.nameEn ?? '',
          item.parentCategory?.nameVi ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Widget _buildDailyList(
    BuildContext context,
    List<TransactionWithDetails> items,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 52,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(l10n.txEmptyTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                l10n.txEmptySubtitle,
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

    final grouped = <DateTime, List<TransactionWithDetails>>{};
    for (final item in items) {
      final dt = item.transaction.occurredAt;
      final key = DateTime(dt.year, dt.month, dt.day);
      grouped.putIfAbsent(key, () => []).add(item);
    }
    final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    final locale = Localizations.localeOf(context).toLanguageTag();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      itemCount: days.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final day = days[index];
        final dayItems = grouped[day]!;
        final totals = _computeDayTotals(dayItems);

        return Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    Text(
                      DateFormat.yMMMEd(locale).format(day),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (totals.income > 0) ...[
                      Text(
                        CurrencyFormatter.formatVnd(
                          totals.income,
                          showPlus: true,
                        ),
                        style: AppTheme.moneyStyle(
                          context,
                          fontSize: 12,
                          color: AppColors.income,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (totals.expense > 0)
                      Text(
                        CurrencyFormatter.formatVnd(-totals.expense),
                        style: AppTheme.moneyStyle(
                          context,
                          fontSize: 12,
                          color: AppColors.expense,
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              for (var i = 0; i < dayItems.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 68),
                TransactionTile(
                  item: dayItems[i],
                  onTap: () => showFastEntrySheet(
                    context,
                    editing: dayItems[i],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalendarView(
    BuildContext context,
    CyclePeriod cycle,
    List<TransactionWithDetails> items,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    final dayTotals = <DateTime, DailyTotal>{};
    final dayTransactions = <DateTime, List<TransactionWithDetails>>{};
    for (final item in items) {
      final dt = item.transaction.occurredAt;
      final key = DateTime(dt.year, dt.month, dt.day);
      dayTransactions.putIfAbsent(key, () => []).add(item);
      final prev = dayTotals[key] ?? const DailyTotal(income: 0, expense: 0);
      if (item.transaction.type == TransactionType.income) {
        dayTotals[key] = DailyTotal(
          income: prev.income + item.transaction.amount,
          expense: prev.expense,
        );
      } else if (item.transaction.type == TransactionType.expense) {
        dayTotals[key] = DailyTotal(
          income: prev.income,
          expense: prev.expense + item.transaction.amount,
        );
      }
    }

    final firstCalendarDay = DateTime(cycle.start.year, cycle.start.month, 1);
    final lastCalendarDay = DateTime(
      cycle.inclusiveEndDate.year,
      cycle.inclusiveEndDate.month + 1,
      0,
    );
    var focused = _focusedDay ?? cycle.start;
    if (focused.isBefore(firstCalendarDay) || focused.isAfter(lastCalendarDay)) {
      focused = cycle.start;
    }
    final selected = _selectedDay ?? focused;
    final selectedKey = DateTime(selected.year, selected.month, selected.day);
    final selectedItems = dayTransactions[selectedKey] ?? const [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TableCalendar<TransactionWithDetails>(
              locale: locale,
              firstDay: firstCalendarDay,
              lastDay: lastCalendarDay,
              focusedDay: focused,
              rowHeight: 58,
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              selectedDayPredicate: (day) => isSameDay(day, selected),
              onDaySelected: (selDay, focDay) {
                setState(() {
                  _selectedDay = selDay;
                  _focusedDay = focDay;
                });
              },
              onPageChanged: (focDay) {
                _focusedDay = focDay;
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (ctx, day, _) => _buildCalendarCell(
                  ctx,
                  day,
                  cycle,
                  dayTotals,
                  isSelected: false,
                  isToday: false,
                ),
                todayBuilder: (ctx, day, _) => _buildCalendarCell(
                  ctx,
                  day,
                  cycle,
                  dayTotals,
                  isSelected: false,
                  isToday: true,
                ),
                selectedBuilder: (ctx, day, _) => _buildCalendarCell(
                  ctx,
                  day,
                  cycle,
                  dayTotals,
                  isSelected: true,
                  isToday: isSameDay(day, DateTime.now()),
                ),
                outsideBuilder: (ctx, day, _) => _buildCalendarCell(
                  ctx,
                  day,
                  cycle,
                  dayTotals,
                  isSelected: false,
                  isToday: false,
                  isOutside: true,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            DateFormat.yMMMEd(locale).format(selectedKey),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 6),
        if (selectedItems.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  l10n.txDayEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < selectedItems.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 68),
                  TransactionTile(
                    item: selectedItems[i],
                    onTap: () => showFastEntrySheet(
                      context,
                      editing: selectedItems[i],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCalendarCell(
    BuildContext context,
    DateTime day,
    CyclePeriod cycle,
    Map<DateTime, DailyTotal> totalsMap, {
    required bool isSelected,
    required bool isToday,
    bool isOutside = false,
  }) {
    final theme = Theme.of(context);
    final key = DateTime(day.year, day.month, day.day);
    final inCycle = cycle.contains(key);
    final totals = totalsMap[key];

    final bgColor = isSelected
        ? theme.colorScheme.primaryContainer
        : (isToday
            ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.45)
            : Colors.transparent);

    final dayColor = isSelected
        ? theme.colorScheme.onPrimaryContainer
        : (isOutside || !inCycle
            ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
            : theme.colorScheme.onSurface);

    return Container(
      margin: const EdgeInsets.all(2),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: isToday && !isSelected
            ? Border.all(color: theme.colorScheme.primary, width: 1.2)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
              color: dayColor,
            ),
          ),
          if (totals != null && totals.income > 0)
            Text(
              '+${CurrencyFormatter.formatCompactVnd(totals.income)}',
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.income,
              ),
            ),
          if (totals != null && totals.expense > 0)
            Text(
              '-${CurrencyFormatter.formatCompactVnd(totals.expense)}',
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.expense,
              ),
            ),
        ],
      ),
    );
  }

  /// Sums strictly `income` and `expense` for daily header display.
  /// `transfer` and `adjustment` rows are never counted.
  DailyTotal _computeDayTotals(List<TransactionWithDetails> dayItems) {
    var income = 0;
    var expense = 0;
    for (final item in dayItems) {
      if (item.transaction.type == TransactionType.income) {
        income += item.transaction.amount;
      } else if (item.transaction.type == TransactionType.expense) {
        expense += item.transaction.amount;
      }
    }
    return DailyTotal(income: income, expense: expense);
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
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
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatVnd(amount, showPlus: showPlus),
              style: AppTheme.moneyStyle(
                context,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
