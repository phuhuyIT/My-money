import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_shell_actions.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/ledger_providers.dart';
import '../../transactions/presentation/fast_entry_sheet.dart';
import 'account_form_sheet.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final allAccountsAsync = ref.watch(allAccountsWithBalancesProvider);
    final netWorthAsync = ref.watch(netWorthProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navAccounts),
        actions: const [AppShellActions()],
      ),
      body: allAccountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text(l10n.commonErrorGeneric(e.toString()))),
        data: (allAccounts) {
          final active =
              allAccounts.where((a) => !a.account.isArchived).toList();
          final archived =
              allAccounts.where((a) => a.account.isArchived).toList();

          var assets = 0;
          var liabilities = 0;
          for (final item in active) {
            if (!item.account.includeInNetWorth) continue;
            if (item.balance >= 0) {
              assets += item.balance;
            } else {
              liabilities += item.balance;
            }
          }
          final netWorth = netWorthAsync.valueOrNull ?? (assets + liabilities);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _buildNetWorthCard(
                context,
                netWorth: netWorth,
                assets: assets,
                liabilities: liabilities,
                canQuickTransfer: active.length >= 2,
              ),
              const SizedBox(height: 16),
              if (active.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.accountsEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                for (final group in AccountGroup.ordered) ...[
                  ..._buildGroupSection(
                    context,
                    group: group,
                    items: active
                        .where((a) => a.account.accountGroup == group)
                        .toList(),
                  ),
                ],
              if (archived.isNotEmpty) ...[
                const SizedBox(height: 8),
                Card(
                  child: ExpansionTile(
                    title: Text(l10n.accountsArchivedSection(archived.length)),
                    children: [
                      for (var i = 0; i < archived.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        _AccountRowTile(item: archived[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildNetWorthCard(
    BuildContext context, {
    required int netWorth,
    required int assets,
    required int liabilities,
    required bool canQuickTransfer,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.accountsNetWorth,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              CurrencyFormatter.formatVnd(netWorth),
              style: AppTheme.moneyStyle(
                context,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: netWorth >= 0
                    ? theme.colorScheme.primary
                    : AppColors.expense,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.accountsAssets,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatVnd(assets),
                        style: AppTheme.moneyStyle(
                          context,
                          fontSize: 14,
                          color: AppColors.income,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.accountsLiabilities,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.formatVnd(liabilities),
                        style: AppTheme.moneyStyle(
                          context,
                          fontSize: 14,
                          color: liabilities < 0
                              ? AppColors.expense
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: canQuickTransfer
                        ? () => showFastEntrySheet(
                              context,
                              initialType: TransactionType.transfer,
                            )
                        : null,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: Text(l10n.accountsQuickTransfer),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => showAccountFormSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.accountsAddAccount),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupSection(
    BuildContext context, {
    required String group,
    required List<AccountWithBalance> items,
  }) {
    if (items.isEmpty) return const [];
    final theme = Theme.of(context);
    var groupTotal = 0;
    for (final item in items) {
      groupTotal += item.balance;
    }

    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
        child: Row(
          children: [
            Text(
              context.accountGroupLabel(group),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const Spacer(),
            Text(
              CurrencyFormatter.formatVnd(groupTotal),
              style: AppTheme.moneyStyle(
                context,
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      Card(
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 68),
              _AccountRowTile(item: items[i]),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
    ];
  }
}

class _AccountRowTile extends StatelessWidget {
  const _AccountRowTile({required this.item});

  final AccountWithBalance item;

  @override
  Widget build(BuildContext context) {
    final account = item.account;
    final color = Color(account.colorValue);
    final theme = Theme.of(context);

    return ListTile(
      onTap: () => context.push('/accounts/${account.id}'),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.16),
        foregroundColor: color,
        child: Icon(DefaultSeedData.iconForKey(account.iconKey)),
      ),
      title: Text(
        account.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: !account.includeInNetWorth
          ? Text(
              context.l10n.accountDetailExcludedNetWorth,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      trailing: Text(
        CurrencyFormatter.formatVnd(item.balance),
        style: AppTheme.moneyStyle(
          context,
          fontSize: 15,
          color: item.balance < 0
              ? AppColors.expense
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
