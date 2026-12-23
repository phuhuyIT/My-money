import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/ledger_providers.dart';
import '../../transactions/presentation/fast_entry_sheet.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import 'account_form_sheet.dart';
import 'reconcile_balance_dialog.dart';

class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({
    super.key,
    required this.accountId,
  });

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accountAsync = ref.watch(accountWithBalanceProvider(accountId));
    final txsAsync = ref.watch(accountTransactionsProvider(accountId));

    return accountAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.commonErrorGeneric(e.toString()))),
      ),
      data: (accountWithBalance) {
        if (accountWithBalance == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.accountDetailNotFound)),
          );
        }

        final acc = accountWithBalance.account;
        final color = Color(acc.colorValue);

        return Scaffold(
          appBar: AppBar(
            title: Text(acc.name),
            actions: [
              IconButton(
                tooltip: l10n.actionEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showAccountFormSheet(context, editing: acc),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: color.withValues(alpha: 0.16),
                            foregroundColor: color,
                            child: Icon(DefaultSeedData.iconForKey(acc.iconKey)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.accountGroupLabel(acc.accountGroup),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatVnd(
                                    accountWithBalance.balance,
                                  ),
                                  style: AppTheme.moneyStyle(
                                    context,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: accountWithBalance.balance < 0
                                        ? AppColors.expense
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.accountDetailInitialBalance,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatVnd(acc.initialBalance),
                            style: AppTheme.moneyStyle(
                              context,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (!acc.includeInNetWorth) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.accountDetailExcludedNetWorth,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => showReconcileBalanceDialog(
                                context,
                                accountWithBalance: accountWithBalance,
                              ),
                              icon: const Icon(Icons.tune_rounded, size: 18),
                              label: Text(l10n.accountDetailReconcile),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => showFastEntrySheet(
                                context,
                                initialType: TransactionType.transfer,
                                initialAccountId: acc.id,
                              ),
                              icon:
                                  const Icon(Icons.swap_horiz_rounded, size: 18),
                              label: Text(l10n.txTypeTransfer),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    l10n.accountDetailTransactions,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => showFastEntrySheet(
                      context,
                      initialType: TransactionType.expense,
                      initialAccountId: acc.id,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.actionAdd),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              txsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) =>
                    Text(l10n.commonErrorGeneric(e.toString())),
                data: (items) {
                  if (items.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            l10n.accountDetailNoTransactions,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  return Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 68),
                          TransactionTile(
                            item: items[i],
                            perspectiveAccountId: acc.id,
                            onTap: () => showFastEntrySheet(
                              context,
                              editing: items[i],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
