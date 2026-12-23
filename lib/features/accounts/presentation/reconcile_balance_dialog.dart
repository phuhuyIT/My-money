import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';

Future<bool?> showReconcileBalanceDialog(
  BuildContext context, {
  required AccountWithBalance accountWithBalance,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _ReconcileBalanceDialog(
      accountWithBalance: accountWithBalance,
    ),
  );
}

class _ReconcileBalanceDialog extends ConsumerStatefulWidget {
  const _ReconcileBalanceDialog({required this.accountWithBalance});

  final AccountWithBalance accountWithBalance;

  @override
  ConsumerState<_ReconcileBalanceDialog> createState() =>
      _ReconcileBalanceDialogState();
}

class _ReconcileBalanceDialogState
    extends ConsumerState<_ReconcileBalanceDialog> {
  late final TextEditingController _targetController;
  late final TextEditingController _noteController;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _targetController = TextEditingController(
      text: widget.accountWithBalance.balance.toString(),
    )..addListener(() => setState(() => _errorText = null));
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _targetController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final current = widget.accountWithBalance.balance;
    final parsedTarget = int.tryParse(_targetController.text.trim());
    final delta = parsedTarget != null ? parsedTarget - current : null;

    return AlertDialog(
      title: Text(l10n.reconcileTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reconcileCurrentBalance,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              CurrencyFormatter.formatVnd(current),
              style: AppTheme.moneyStyle(context, fontSize: 18),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _targetController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
              ],
              decoration: InputDecoration(
                labelText: l10n.reconcileTargetBalance,
                suffixText: '₫',
              ),
            ),
            const SizedBox(height: 10),
            if (delta != null && delta != 0)
              Text(
                l10n.reconcileDeltaPreview(
                  CurrencyFormatter.formatVnd(delta, showPlus: true),
                ),
                style: AppTheme.moneyStyle(
                  context,
                  fontSize: 14,
                  color: delta > 0 ? AppColors.income : AppColors.expense,
                ),
              )
            else if (delta == 0)
              Text(
                l10n.reconcileNoChange,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.commonNotes,
                hintText: l10n.reconcileNoteHint,
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _isSaving || delta == null || delta == 0 ? null : _confirm,
          child: Text(l10n.actionConfirm),
        ),
      ],
    );
  }

  Future<void> _confirm() async {
    final l10n = context.l10n;
    final target = int.tryParse(_targetController.text.trim());
    if (target == null) {
      setState(() => _errorText = l10n.accountFormInitialBalanceInvalid);
      return;
    }

    setState(() => _isSaving = true);
    final note = _noteController.text.trim().isEmpty
        ? l10n.reconcileDefaultNote
        : _noteController.text.trim();

    await ref.read(accountsRepositoryProvider).reconcileBalance(
          accountId: widget.accountWithBalance.account.id,
          targetBalance: target,
          note: note,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reconcileSuccess)),
      );
      Navigator.of(context).pop(true);
    }
  }
}
