import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/ledger_models.dart';
import '../../features/transactions/presentation/fast_entry_sheet.dart';
import '../l10n/l10n_extensions.dart';

class AppShellScaffold extends StatefulWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
    this.quickAddType,
  });

  final StatefulNavigationShell navigationShell;
  final String? quickAddType;

  @override
  State<AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends State<AppShellScaffold> {
  bool _handledQuickAdd = false;

  @override
  void initState() {
    super.initState();
    _maybeTriggerQuickAdd();
  }

  @override
  void didUpdateWidget(covariant AppShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quickAddType != oldWidget.quickAddType) {
      _handledQuickAdd = false;
      _maybeTriggerQuickAdd();
    }
  }

  void _maybeTriggerQuickAdd() {
    final rawType = widget.quickAddType;
    if (rawType == null || _handledQuickAdd) return;
    _handledQuickAdd = true;

    final resolvedType = switch (rawType) {
      TransactionType.income => TransactionType.income,
      TransactionType.transfer => TransactionType.transfer,
      _ => TransactionType.expense,
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go('/transactions');
      showFastEntrySheet(context, initialType: resolvedType);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentIndex = widget.navigationShell.currentIndex;

    return Scaffold(
      body: widget.navigationShell,
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.quickAddTooltip,
        onPressed: () => showFastEntrySheet(context),
        child: const Icon(Icons.add_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        padding: EdgeInsets.zero,
        height: 68,
        child: Row(
          children: [
            _NavTabItem(
              icon: Icons.receipt_long_outlined,
              selectedIcon: Icons.receipt_long_rounded,
              label: l10n.navTransactions,
              selected: currentIndex == 0,
              onTap: () => widget.navigationShell.goBranch(
                0,
                initialLocation: currentIndex == 0,
              ),
            ),
            _NavTabItem(
              icon: Icons.pie_chart_outline_rounded,
              selectedIcon: Icons.pie_chart_rounded,
              label: l10n.navStats,
              selected: currentIndex == 1,
              onTap: () => widget.navigationShell.goBranch(
                1,
                initialLocation: currentIndex == 1,
              ),
            ),
            const SizedBox(width: 56),
            _NavTabItem(
              icon: Icons.account_balance_wallet_outlined,
              selectedIcon: Icons.account_balance_wallet_rounded,
              label: l10n.navAccounts,
              selected: currentIndex == 2,
              onTap: () => widget.navigationShell.goBranch(
                2,
                initialLocation: currentIndex == 2,
              ),
            ),
            _NavTabItem(
              icon: Icons.track_changes_outlined,
              selectedIcon: Icons.track_changes_rounded,
              label: l10n.navBudgets,
              selected: currentIndex == 3,
              onTap: () => widget.navigationShell.goBranch(
                3,
                initialLocation: currentIndex == 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
