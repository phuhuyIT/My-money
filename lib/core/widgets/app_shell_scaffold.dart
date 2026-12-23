import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/ledger_models.dart';
import '../../features/inbox/data/notification_regex_engine.dart';
import '../../features/transactions/presentation/fast_entry_sheet.dart';
import '../../providers/database_providers.dart';
import '../../providers/ledger_providers.dart';
import '../l10n/l10n_extensions.dart';
import '../utils/currency_formatter.dart';

class AppShellScaffold extends ConsumerStatefulWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
    this.quickAddType,
  });

  final StatefulNavigationShell navigationShell;
  final String? quickAddType;

  @override
  ConsumerState<AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends ConsumerState<AppShellScaffold>
    with WidgetsBindingObserver {
  bool _handledQuickAdd = false;
  StreamSubscription<RawNotificationEvent>? _liveNotifSub;
  StreamSubscription<Uri?>? _widgetClickSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _maybeTriggerQuickAdd();
    _initAndroidIntegrations();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _liveNotifSub?.cancel();
    _widgetClickSub?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AppShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.quickAddType != oldWidget.quickAddType) {
      _handledQuickAdd = false;
      _maybeTriggerQuickAdd();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _drainQueuedNotifications();
    }
  }

  void _initAndroidIntegrations() {
    final bridge = ref.read(androidNotificationBridgeProvider);
    if (bridge.isSupported) {
      _syncAllowedPackages();
      _drainQueuedNotifications();
      _liveNotifSub = bridge.liveEvents().listen((event) {
        ref.read(inboxRepositoryProvider).ingestEvent(event);
      });
    }

    final widgetSync = ref.read(homeWidgetSyncServiceProvider);
    if (widgetSync.isSupported) {
      widgetSync.getInitialWidgetLaunchUri().then((uri) {
        if (uri != null && mounted) {
          _handleWidgetUri(uri);
        }
      });
      _widgetClickSub = widgetSync.widgetClickedStream().listen((uri) {
        if (uri != null && mounted) {
          _handleWidgetUri(uri);
        }
      });
    }
  }

  void _handleWidgetUri(Uri uri) {
    if (uri.scheme == 'mymoney' &&
        (uri.host == 'quick-add' || uri.path == '/quick-add')) {
      final rawType = uri.queryParameters['type'];
      final type = (rawType == TransactionType.income ||
              rawType == TransactionType.transfer)
          ? rawType!
          : TransactionType.expense;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showFastEntrySheet(context, initialType: type);
      });
    }
  }

  Future<void> _syncAllowedPackages() async {
    final bridge = ref.read(androidNotificationBridgeProvider);
    if (!bridge.isSupported) return;
    final rules = await ref.read(inboxRepositoryProvider).getRules();
    final pkgs = rules
        .where((r) => r.isEnabled)
        .map((r) => r.packageName.trim())
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList();
    await bridge.syncAllowedPackages(pkgs);
  }

  Future<void> _drainQueuedNotifications() async {
    final bridge = ref.read(androidNotificationBridgeProvider);
    if (!bridge.isSupported) return;
    final events = await bridge.drainPendingEvents();
    final repo = ref.read(inboxRepositoryProvider);
    for (final ev in events) {
      await repo.ingestEvent(ev);
    }
  }

  void _pushWidgetUpdate() {
    final widgetSync = ref.read(homeWidgetSyncServiceProvider);
    if (!widgetSync.isSupported || !mounted) return;

    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final cycle = ref.read(selectedCycleProvider);
    final summary = ref.read(cycleSummaryProvider).valueOrNull;
    final netWorth = ref.read(netWorthProvider).valueOrNull ?? 0;
    final cycleExpense = summary?.totalExpense ?? 0;
    final cycleLabel =
        '${DateFormat.MMMd(locale).format(cycle.start)} – ${DateFormat.MMMd(locale).format(cycle.inclusiveEndDate)}';

    widgetSync.updateQuickWidget(
      cycleLabel: cycleLabel,
      cycleExpense: CurrencyFormatter.formatVnd(cycleExpense),
      netWorth: CurrencyFormatter.formatVnd(netWorth),
      expenseLabel: l10n.txSummaryExpense,
      netWorthLabel: l10n.accountsNetWorth,
      expenseButtonLabel: l10n.widgetExpenseBtn,
      incomeButtonLabel: l10n.widgetIncomeBtn,
    );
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

    if (ref.read(homeWidgetSyncServiceProvider).isSupported) {
      ref.listen(cycleSummaryProvider, (_, _) => _pushWidgetUpdate());
      ref.listen(netWorthProvider, (_, _) => _pushWidgetUpdate());
    }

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
