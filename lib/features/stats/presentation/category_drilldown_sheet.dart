import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/ledger_models.dart';
import '../../../data/models/stats_budget_models.dart';
import '../../transactions/presentation/fast_entry_sheet.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';

Future<void> showCategoryDrilldownSheet(
  BuildContext context, {
  required CategoryStat stat,
  required String type,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _CategoryDrilldownSheet(stat: stat, type: type),
  );
}

class _CategoryDrilldownSheet extends StatefulWidget {
  const _CategoryDrilldownSheet({
    required this.stat,
    required this.type,
  });

  final CategoryStat stat;
  final String type;

  @override
  State<_CategoryDrilldownSheet> createState() =>
      _CategoryDrilldownSheetState();
}

class _CategoryDrilldownSheetState extends State<_CategoryDrilldownSheet> {
  String? _selectedSubcategoryId;
  bool _filterDirectOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final mainCat = widget.stat.mainCategory;
    final color = mainCat != null
        ? Color(mainCat.colorValue)
        : theme.colorScheme.outline;
    final accentAmountColor = widget.type == TransactionType.income
        ? AppColors.income
        : AppColors.expense;

    final title = mainCat != null
        ? context.categoryDisplayName(mainCat)
        : l10n.statsUncategorized;

    final visibleTxs = widget.stat.transactions.where((item) {
      if (_filterDirectOnly && mainCat != null) {
        return item.category?.id == mainCat.id;
      }
      if (_selectedSubcategoryId != null) {
        return item.category?.id == _selectedSubcategoryId;
      }
      return true;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.48,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: color.withValues(alpha: 0.16),
                  foregroundColor: color,
                  child: Icon(
                    mainCat != null
                        ? DefaultSeedData.iconForKey(mainCat.iconKey)
                        : Icons.category_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${l10n.statsTxCount(widget.stat.transactionCount)} • ${(widget.stat.share * 100).toStringAsFixed(1)}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyFormatter.formatVnd(widget.stat.totalAmount),
                  style: AppTheme.moneyStyle(
                    context,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: accentAmountColor,
                  ),
                ),
              ],
            ),
            if (widget.stat.subcategories.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                l10n.statsSubcategories,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < widget.stat.subcategories.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _buildSubcategoryRow(
                        context,
                        sub: widget.stat.subcategories[i],
                        mainColor: color,
                        accentAmountColor: accentAmountColor,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  l10n.navTransactions,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (_selectedSubcategoryId != null || _filterDirectOnly)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedSubcategoryId = null;
                        _filterDirectOnly = false;
                      });
                    },
                    child: Text(l10n.statsAllInCategory),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < visibleTxs.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 68),
                    TransactionTile(
                      item: visibleTxs[i],
                      onTap: () {
                        Navigator.of(context).pop();
                        showFastEntrySheet(
                          context,
                          editing: visibleTxs[i],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubcategoryRow(
    BuildContext context, {
    required SubcategoryStat sub,
    required Color mainColor,
    required Color accentAmountColor,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cat = sub.category;
    final label = sub.isDirectParent
        ? '${cat != null ? context.categoryDisplayName(cat) : ''} (${l10n.statsDirectCategory})'
        : (cat != null
            ? context.categoryDisplayName(cat)
            : l10n.statsUncategorized);
    final subColor = cat != null ? Color(cat.colorValue) : mainColor;

    final isSelected = sub.isDirectParent
        ? _filterDirectOnly
        : (!(_filterDirectOnly) && _selectedSubcategoryId == cat?.id);

    return InkWell(
      onTap: () {
        setState(() {
          if (sub.isDirectParent) {
            _filterDirectOnly = !_filterDirectOnly;
            _selectedSubcategoryId = null;
          } else if (cat != null) {
            _filterDirectOnly = false;
            _selectedSubcategoryId =
                _selectedSubcategoryId == cat.id ? null : cat.id;
          }
        });
      },
      child: Container(
        color: isSelected
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
            : null,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  cat != null
                      ? DefaultSeedData.iconForKey(cat.iconKey)
                      : Icons.category_outlined,
                  size: 18,
                  color: subColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(sub.share * 100).toStringAsFixed(0)}%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  CurrencyFormatter.formatVnd(sub.totalAmount),
                  style: AppTheme.moneyStyle(
                    context,
                    fontSize: 13,
                    color: accentAmountColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: sub.share.clamp(0.0, 1.0),
                minHeight: 5,
                color: subColor,
                backgroundColor: subColor.withValues(alpha: 0.14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
