import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/inbox_providers.dart';
import '../../../providers/ledger_providers.dart';
import '../../transactions/presentation/category_picker_sheet.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen>
    with WidgetsBindingObserver {
  bool _permissionGranted = false;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshPermission();
    }
  }

  Future<void> _refreshPermission() async {
    final bridge = ref.read(androidNotificationBridgeProvider);
    if (!bridge.isSupported) return;
    final granted = await bridge.isPermissionGranted();
    if (mounted) {
      setState(() => _permissionGranted = granted);
    }
  }

  Future<void> _syncPendingEvents() async {
    final bridge = ref.read(androidNotificationBridgeProvider);
    if (!bridge.isSupported) return;
    setState(() => _isSyncing = true);
    try {
      final events = await bridge.drainPendingEvents();
      final repo = ref.read(inboxRepositoryProvider);
      var captured = 0;
      for (final ev in events) {
        final inserted = await repo.ingestEvent(ev);
        if (inserted != null) captured++;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.inboxSyncedCount(captured))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bridge = ref.watch(androidNotificationBridgeProvider);
    final draftsAsync = ref.watch(pendingDraftsProvider);
    final drafts = draftsAsync.valueOrNull ?? const <NotificationDraft>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inboxTitle),
        actions: [
          if (drafts.isNotEmpty)
            IconButton(
              tooltip: l10n.inboxDismissAll,
              icon: const Icon(Icons.done_all_rounded),
              onPressed: _confirmDismissAll,
            ),
          TextButton.icon(
            onPressed: () => context.push('/parser-rules'),
            icon: const Icon(Icons.rule_rounded, size: 18),
            label: Text(l10n.inboxRulesButton),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: _buildPlatformBanner(context, bridge.isSupported),
          ),
          Expanded(
            child: draftsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text(l10n.commonErrorGeneric(e.toString()))),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 52,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.inboxEmptyTitle,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.inboxEmptySubtitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _DraftCard(
                    draft: items[index],
                    onApprove: () => _showApproveSheet(items[index]),
                    onDismiss: () => ref
                        .read(inboxRepositoryProvider)
                        .dismissDraft(items[index].id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformBanner(BuildContext context, bool isAndroid) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (!isAndroid) {
      return Card(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.inboxNonAndroidNotice,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final bannerColor =
        _permissionGranted ? AppColors.income : AppColors.warning;
    return Card(
      color: bannerColor.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _permissionGranted
                      ? Icons.verified_user_outlined
                      : Icons.notifications_paused_outlined,
                  color: bannerColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _permissionGranted
                        ? l10n.inboxPermissionGranted
                        : l10n.inboxPermissionMissing,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (!_permissionGranted)
                  FilledButton.tonal(
                    onPressed: () => ref
                        .read(androidNotificationBridgeProvider)
                        .openNotificationAccessSettings(),
                    child: Text(l10n.inboxGrantAccess),
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: _isSyncing ? null : _syncPendingEvents,
                    icon: _isSyncing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync_rounded, size: 16),
                    label: Text(l10n.inboxSyncNow),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDismissAll() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.inboxDismissAllConfirmTitle),
        content: Text(l10n.inboxDismissAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.actionConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(inboxRepositoryProvider).dismissAllPending();
    }
  }

  Future<void> _showApproveSheet(NotificationDraft draft) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ApproveDraftSheet(draft: draft),
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({
    required this.draft,
    required this.onApprove,
    required this.onDismiss,
  });

  final NotificationDraft draft;
  final VoidCallback onApprove;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final isIncome = draft.parsedType == TransactionType.income;
    final accent = isIncome ? AppColors.income : AppColors.expense;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    draft.packageName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  DateFormat.MMMd(locale).add_Hm().format(draft.receivedAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isIncome ? l10n.txTypeIncome : l10n.txTypeExpense,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  CurrencyFormatter.formatVnd(
                    isIncome ? draft.parsedAmount : -draft.parsedAmount,
                    showPlus: isIncome,
                  ),
                  style: AppTheme.moneyStyle(
                    context,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
            if (draft.rawTitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                draft.rawTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 2),
            Text(
              draft.rawText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onDismiss,
                  child: Text(l10n.inboxDismiss),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onApprove,
                  child: Text(l10n.inboxApprove),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ApproveDraftSheet extends ConsumerStatefulWidget {
  const _ApproveDraftSheet({required this.draft});

  final NotificationDraft draft;

  @override
  ConsumerState<_ApproveDraftSheet> createState() => _ApproveDraftSheetState();
}

class _ApproveDraftSheetState extends ConsumerState<_ApproveDraftSheet> {
  late String _type;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  String? _accountId;
  String? _categoryId;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _type = widget.draft.parsedType;
    _amountController =
        TextEditingController(text: widget.draft.parsedAmount.toString());
    _noteController = TextEditingController(text: widget.draft.parsedNote);
    _accountId = widget.draft.suggestedAccountId;
    _categoryId = widget.draft.suggestedCategoryId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsWithBalancesProvider).valueOrNull ??
        const <AccountWithBalance>[];
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <MoneyCategory>[];

    if ((_accountId == null || !accounts.any((a) => a.account.id == _accountId)) &&
        accounts.isNotEmpty) {
      _accountId = accounts.first.account.id;
    }
    final matchingCats = categories.where((c) => c.type == _type).toList();
    if ((_categoryId == null || !matchingCats.any((c) => c.id == _categoryId)) &&
        matchingCats.isNotEmpty) {
      _categoryId = matchingCats.first.id;
    }
    final selectedCat = _categoryId != null
        ? matchingCats.where((c) => c.id == _categoryId).firstOrNull
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.inboxApproveSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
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
                selected: {_type},
                onSelectionChanged: (sel) => setState(() => _type = sel.first),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.commonAmount,
                suffixText: '₫',
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: accounts.any((a) => a.account.id == _accountId)
                  ? _accountId
                  : null,
              decoration: InputDecoration(labelText: l10n.fastEntryAccount),
              items: accounts
                  .map(
                    (a) => DropdownMenuItem<String>(
                      value: a.account.id,
                      child: Text(a.account.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _accountId = v),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                final picked = await showCategoryPickerSheet(
                  context,
                  type: _type,
                  selectedCategoryId: _categoryId,
                );
                if (picked != null && mounted) {
                  setState(() => _categoryId = picked.id);
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.fastEntryCategory,
                  suffixIcon: const Icon(Icons.chevron_right_rounded),
                ),
                child: Text(
                  selectedCat != null
                      ? context.categoryDisplayName(selectedCat)
                      : l10n.fastEntrySelectCategory,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(labelText: l10n.commonNotes),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _approve,
                child: Text(l10n.inboxApprove),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _approve() async {
    final l10n = context.l10n;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _errorText = l10n.fastEntryValidationAmount);
      return;
    }
    if (_accountId == null) {
      setState(() => _errorText = l10n.fastEntryValidationAccounts);
      return;
    }
    if (_categoryId == null) {
      setState(() => _errorText = l10n.fastEntryValidationCategory);
      return;
    }

    setState(() => _isSaving = true);
    await ref.read(inboxRepositoryProvider).approveDraft(
          draft: widget.draft,
          amount: amount,
          type: _type,
          accountId: _accountId!,
          categoryId: _categoryId!,
          note: _noteController.text,
          occurredAt: widget.draft.receivedAt,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.inboxApprovedSuccess)),
      );
      Navigator.of(context).pop(true);
    }
  }
}
