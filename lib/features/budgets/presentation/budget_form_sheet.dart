import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/ledger_providers.dart';

Future<bool?> showBudgetFormSheet(
  BuildContext context, {
  Budget? editing,
  bool defaultOverall = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _BudgetFormSheet(
      editing: editing,
      defaultOverall: defaultOverall,
    ),
  );
}

class _BudgetFormSheet extends ConsumerStatefulWidget {
  const _BudgetFormSheet({
    this.editing,
    this.defaultOverall = false,
  });

  final Budget? editing;
  final bool defaultOverall;

  @override
  ConsumerState<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<_BudgetFormSheet> {
  static const _overallSentinel = '__overall__';

  late String _selectedTarget;
  late final TextEditingController _limitController;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.editing;
    if (edit != null) {
      _selectedTarget = edit.categoryId ?? _overallSentinel;
      _limitController =
          TextEditingController(text: edit.amountLimit.toString());
    } else {
      _selectedTarget = widget.defaultOverall ? _overallSentinel : '';
      _limitController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <MoneyCategory>[];

    final mainExpenseCats = categories
        .where((c) => c.type == TransactionType.expense && c.parentId == null)
        .toList();

    // Ensure any pre-existing subcategory/archived target remains selectable when editing
    final editingCatId = widget.editing?.categoryId;
    if (editingCatId != null &&
        !mainExpenseCats.any((c) => c.id == editingCatId)) {
      final extra = categories.where((c) => c.id == editingCatId).firstOrNull;
      if (extra != null) {
        mainExpenseCats.add(extra);
      }
    }

    if (_selectedTarget.isEmpty) {
      _selectedTarget = mainExpenseCats.isNotEmpty
          ? mainExpenseCats.first.id
          : _overallSentinel;
    }

    final dropdownValue = (_selectedTarget == _overallSentinel ||
            mainExpenseCats.any((c) => c.id == _selectedTarget))
        ? _selectedTarget
        : _overallSentinel;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _isEditing ? l10n.budgetsEditBudget : l10n.budgetsAddBudget,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (_isEditing)
                  IconButton(
                    tooltip: l10n.actionDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: _isSaving ? null : _confirmDelete,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: dropdownValue,
              decoration: InputDecoration(
                labelText: l10n.budgetsTargetLabel,
              ),
              items: [
                DropdownMenuItem<String>(
                  value: _overallSentinel,
                  child: Row(
                    children: [
                      Icon(
                        Icons.track_changes_rounded,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.budgetsOverallOption,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final cat in mainExpenseCats)
                  DropdownMenuItem<String>(
                    value: cat.id,
                    child: Row(
                      children: [
                        Icon(
                          DefaultSeedData.iconForKey(cat.iconKey),
                          size: 18,
                          color: Color(cat.colorValue),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.categoryDisplayName(cat),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _errorText = null;
                    _selectedTarget = value;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _limitController,
              autofocus: !_isEditing,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                labelText: l10n.budgetsMonthlyLimit,
                suffixText: '₫',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _save,
                child: Text(l10n.actionSave),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final limit = int.tryParse(_limitController.text.trim());
    if (limit == null || limit <= 0) {
      setState(() => _errorText = l10n.budgetsValidationLimit);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      final categoryId =
          _selectedTarget == _overallSentinel ? null : _selectedTarget;
      await ref.read(budgetsRepositoryProvider).upsertBudget(
            id: widget.editing?.id,
            categoryId: categoryId,
            amountLimit: limit,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.budgetsSaved)),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorText = l10n.commonErrorGeneric(e.toString());
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.budgetsDeleteConfirmTitle),
        content: Text(l10n.budgetsDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    await ref.read(budgetsRepositoryProvider).deleteBudget(widget.editing!.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.budgetsDeleted)),
      );
      Navigator.of(context).pop(true);
    }
  }
}
