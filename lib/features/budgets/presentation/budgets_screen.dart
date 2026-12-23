import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/cycle_date_utils.dart';
import '../../../core/widgets/app_shell_actions.dart';
import '../../../data/models/stats_budget_models.dart';
import '../../../providers/ledger_providers.dart';
import '../../../providers/stats_budget_providers.dart';
import 'budget_form_sheet.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cycle = ref.watch(selectedCycleProvider);
    final offset = ref.watch(selectedCycleOffsetProvider);
    final budgetsAsync = ref.watch(budgetProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navBudgets),
        actions: const [AppShellActions()],
      ),
      body: Column(
        children: [
          _buildCycleSwitcher(context, ref, cycle, offset),
          Expanded(
            child: budgetsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(l10n.commonErrorGeneric(e.toString()))),
              data: (items) {
                BudgetProgress? overall;
                final categoryBudgets = <BudgetProgress>[];
                for (final item in items) {
                  if (item.budget.categoryId == null) {
                    overall = item;
                  } else {
                    categoryBudgets.add(item);
                  }
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  children: [
                    _buildOverallCard(context, overall),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.budgetsCategorySection,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => showBudgetFormSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(l10n.budgetsAddBudget),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (categoryBudgets.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.track_changes_rounded,
                                size: 44,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.budgetsEmptyTitle,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.budgetsEmptySubtitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < categoryBudgets.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        _BudgetProgressCard(progress: categoryBudgets[i]),
                      ],
                  ],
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
    WidgetRef ref,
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

  Widget _buildOverallCard(BuildContext context, BudgetProgress? overall) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (overall == null) {
      return Card(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.budgetsOverallTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.budgetsNoOverall,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () =>
                    showBudgetFormSheet(context, defaultOverall: true),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.budgetsSetOverall),
              ),
            ],
          ),
        ),
      );
    }

    return _BudgetProgressCard(
      progress: overall,
      isOverallHero: true,
    );
  }
}

class _BudgetProgressCard extends StatelessWidget {
  const _BudgetProgressCard({
    required this.progress,
    this.isOverallHero = false,
  });

  final BudgetProgress progress;
  final bool isOverallHero;

  Color _statusColor(BudgetStatus status) {
    switch (status) {
      case BudgetStatus.safe:
        return AppColors.income;
      case BudgetStatus.warning:
        return AppColors.warning;
      case BudgetStatus.exceeded:
        return AppColors.expense;
    }
  }

  String _statusLabel(BuildContext context, BudgetStatus status) {
    final l10n = context.l10n;
    switch (status) {
      case BudgetStatus.safe:
        return l10n.budgetsStatusSafe;
      case BudgetStatus.warning:
        return l10n.budgetsStatusWarning;
      case BudgetStatus.exceeded:
        return l10n.budgetsStatusExceeded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final statusColor = _statusColor(progress.status);
    final cat = progress.category;
    final title = cat != null
        ? context.categoryDisplayName(cat)
        : l10n.budgetsOverallTitle;
    final pct = (progress.usageRatio * 100).round();

    final remaining = progress.remainingAmount;
    final remainingText = remaining >= 0
        ? l10n.budgetsLeftAmount(CurrencyFormatter.formatVnd(remaining))
        : l10n.budgetsOverByAmount(
            CurrencyFormatter.formatVnd(remaining.abs()),
          );

    return Card(
      color: isOverallHero
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showBudgetFormSheet(context, editing: progress.budget),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: (cat != null
                            ? Color(cat.colorValue)
                            : theme.colorScheme.primary)
                        .withValues(alpha: 0.16),
                    foregroundColor: cat != null
                        ? Color(cat.colorValue)
                        : theme.colorScheme.primary,
                    child: Icon(
                      cat != null
                          ? DefaultSeedData.iconForKey(cat.iconKey)
                          : Icons.track_changes_rounded,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (progress.hasSubcategories)
                          Text(
                            l10n.budgetsIncludesSubcategories,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$pct% • ${_statusLabel(context, progress.status)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.usageRatio.clamp(0.0, 1.0),
                  minHeight: 8,
                  color: statusColor,
                  backgroundColor: statusColor.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${CurrencyFormatter.formatVnd(progress.spentAmount)} / ${CurrencyFormatter.formatVnd(progress.limitAmount)}',
                      style: AppTheme.moneyStyle(
                        context,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    remainingText,
                    style: AppTheme.moneyStyle(
                      context,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: remaining >= 0 ? statusColor : AppColors.expense,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
