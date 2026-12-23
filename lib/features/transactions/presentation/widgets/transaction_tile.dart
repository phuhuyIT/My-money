import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/default_seed_data.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/ledger_models.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.item,
    this.perspectiveAccountId,
    this.onTap,
  });

  final TransactionWithDetails item;
  final String? perspectiveAccountId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tx = item.transaction;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final timeLabel = DateFormat.Hm(locale).format(tx.occurredAt);

    late final String title;
    late final String subtitleAccount;
    late final IconData icon;
    late final Color badgeColor;
    late final String amountText;
    late final Color amountColor;

    if (tx.type == TransactionType.transfer) {
      final fromName = item.account.name;
      final toName = item.toAccount?.name ?? l10n.commonUnknown;
      title = '$fromName → $toName';
      subtitleAccount = l10n.txTypeTransfer;
      icon = Icons.swap_horiz_rounded;
      badgeColor = AppColors.transfer;

      if (perspectiveAccountId != null &&
          tx.toAccountId == perspectiveAccountId) {
        amountText = CurrencyFormatter.formatVnd(tx.amount, showPlus: true);
        amountColor = AppColors.income;
      } else if (perspectiveAccountId != null &&
          tx.accountId == perspectiveAccountId) {
        amountText = CurrencyFormatter.formatVnd(-tx.amount);
        amountColor = AppColors.expense;
      } else {
        amountText = CurrencyFormatter.formatVnd(tx.amount);
        amountColor = AppColors.transfer;
      }
    } else if (tx.type == TransactionType.adjustment) {
      title = l10n.txTypeAdjustment;
      subtitleAccount = item.account.name;
      icon = Icons.tune_rounded;
      badgeColor = AppColors.warning;
      amountText = CurrencyFormatter.formatVnd(tx.amount, showPlus: true);
      amountColor = tx.amount >= 0 ? AppColors.income : AppColors.expense;
    } else {
      final cat = item.category;
      final parent = item.parentCategory;
      if (cat == null) {
        title = tx.type == TransactionType.income
            ? l10n.txTypeIncome
            : l10n.txTypeExpense;
        icon = Icons.category_rounded;
        badgeColor = tx.type == TransactionType.income
            ? AppColors.income
            : AppColors.expense;
      } else {
        title = parent != null
            ? '${context.categoryDisplayName(parent)} › ${context.categoryDisplayName(cat)}'
            : context.categoryDisplayName(cat);
        icon = DefaultSeedData.iconForKey(cat.iconKey);
        badgeColor = Color(cat.colorValue);
      }
      subtitleAccount = item.account.name;

      if (tx.type == TransactionType.income) {
        amountText = CurrencyFormatter.formatVnd(tx.amount, showPlus: true);
        amountColor = AppColors.income;
      } else {
        amountText = CurrencyFormatter.formatVnd(-tx.amount);
        amountColor = AppColors.expense;
      }
    }

    final notePart = tx.note.trim().isNotEmpty ? ' • ${tx.note.trim()}' : '';

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: badgeColor.withValues(alpha: 0.14),
        foregroundColor: badgeColor,
        child: Icon(icon, size: 20),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Row(
        children: [
          Flexible(
            child: Text(
              '$subtitleAccount • $timeLabel$notePart',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (tx.receiptLocalPath != null) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.receipt_outlined,
              size: 14,
              color: theme.colorScheme.primary,
            ),
          ],
        ],
      ),
      trailing: Text(
        amountText,
        style: AppTheme.moneyStyle(
          context,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: amountColor,
        ),
      ),
    );
  }
}
