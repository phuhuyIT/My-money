import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/calculator_engine.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/ledger_providers.dart';
import 'category_picker_sheet.dart';
import 'receipt_viewer_screen.dart';

Future<bool?> showFastEntrySheet(
  BuildContext context, {
  String initialType = TransactionType.expense,
  String? initialAccountId,
  String? initialToAccountId,
  DateTime? initialDate,
  TransactionWithDetails? editing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => FastEntrySheet(
      initialType: initialType,
      initialAccountId: initialAccountId,
      initialToAccountId: initialToAccountId,
      initialDate: initialDate,
      editing: editing,
    ),
  );
}

class FastEntrySheet extends ConsumerStatefulWidget {
  const FastEntrySheet({
    super.key,
    this.initialType = TransactionType.expense,
    this.initialAccountId,
    this.initialToAccountId,
    this.initialDate,
    this.editing,
  });

  final String initialType;
  final String? initialAccountId;
  final String? initialToAccountId;
  final DateTime? initialDate;
  final TransactionWithDetails? editing;

  @override
  ConsumerState<FastEntrySheet> createState() => _FastEntrySheetState();
}

class _FastEntrySheetState extends ConsumerState<FastEntrySheet> {
  late String _type;
  late String _expression;
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  late DateTime _occurredAt;
  late final TextEditingController _noteController;
  late final FocusNode _noteFocusNode;

  String? _receiptPath;
  String? _receiptHash;
  String? _initialReceiptPath;
  bool _showKeypad = true;
  bool _isSaving = false;
  String? _errorText;

  bool get _isEditing => widget.editing != null;
  bool get _isAdjustment =>
      widget.editing?.transaction.type == TransactionType.adjustment;

  @override
  void initState() {
    super.initState();
    final edit = widget.editing;
    if (edit != null) {
      _type = edit.transaction.type;
      _expression = edit.transaction.amount.abs().toString();
      _accountId = edit.transaction.accountId;
      _toAccountId = edit.transaction.toAccountId;
      _categoryId = edit.transaction.categoryId;
      _occurredAt = edit.transaction.occurredAt;
      _noteController = TextEditingController(text: edit.transaction.note);
      _receiptPath = edit.transaction.receiptLocalPath;
      _receiptHash = edit.transaction.receiptHash;
      _initialReceiptPath = edit.transaction.receiptLocalPath;
    } else {
      _type = widget.initialType;
      _expression = '';
      _accountId = widget.initialAccountId;
      _toAccountId = widget.initialToAccountId;
      _occurredAt = widget.initialDate ?? DateTime.now();
      _noteController = TextEditingController();
    }

    _noteFocusNode = FocusNode()
      ..addListener(() {
        if (_noteFocusNode.hasFocus && _showKeypad) {
          setState(() => _showKeypad = false);
        }
      });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  int? get _evaluatedAmount => CalculatorEngine.evaluate(_expression);

  void _onKeypadToken(String token) {
    setState(() {
      _errorText = null;
      _expression = CalculatorEngine.append(_expression, token);
    });
  }

  void _onBackspace() {
    setState(() {
      _errorText = null;
      _expression = CalculatorEngine.backspace(_expression);
    });
  }

  void _onClear() {
    setState(() {
      _errorText = null;
      _expression = '';
    });
  }

  void _onEquals() {
    final result = _evaluatedAmount;
    if (result == null) {
      setState(() => _errorText = context.l10n.fastEntryValidationAmount);
      return;
    }
    setState(() {
      _errorText = null;
      _expression = result <= 0 ? '' : result.toString();
    });
  }

  Color _typeAccentColor(BuildContext context) {
    switch (_type) {
      case TransactionType.income:
        return AppColors.income;
      case TransactionType.transfer:
        return AppColors.transfer;
      case TransactionType.adjustment:
        return AppColors.warning;
      default:
        return AppColors.expense;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accountsAsync = ref.watch(accountsWithBalancesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    final accounts = accountsAsync.valueOrNull ?? const <AccountWithBalance>[];
    final categories = categoriesAsync.valueOrNull ?? const <MoneyCategory>[];

    // Hydrate default selections once accounts/categories load
    if (_accountId == null && accounts.isNotEmpty) {
      _accountId = accounts.first.account.id;
    }
    if (_type == TransactionType.transfer &&
        (_toAccountId == null || _toAccountId == _accountId) &&
        accounts.length > 1) {
      _toAccountId = accounts
          .firstWhere(
            (a) => a.account.id != _accountId,
            orElse: () => accounts.last,
          )
          .account
          .id;
    }
    if ((_type == TransactionType.expense || _type == TransactionType.income) &&
        categories.isNotEmpty) {
      final matching = categories.where((c) => c.type == _type).toList();
      final stillValid =
          _categoryId != null && matching.any((c) => c.id == _categoryId);
      if (!stillValid && matching.isNotEmpty) {
        final preferred = matching.where((c) => c.parentId != null).isNotEmpty
            ? matching.firstWhere((c) => c.parentId != null)
            : matching.first;
        _categoryId = preferred.id;
      }
    }

    final catMap = {for (final c in categories) c.id: c};
    final selectedCat = _categoryId != null ? catMap[_categoryId!] : null;
    final selectedParentCat =
        selectedCat?.parentId != null ? catMap[selectedCat!.parentId!] : null;

    final accentColor = _typeAccentColor(context);
    final evaluated = _evaluatedAmount;
    final displayAmount = evaluated == null
        ? '—'
        : CurrencyFormatter.formatVnd(
            _isAdjustment && (widget.editing?.transaction.amount ?? 0) < 0
                ? -evaluated
                : evaluated,
          );

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  _isEditing
                      ? l10n.fastEntryEditTitle
                      : l10n.fastEntryNewTitle,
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
          ),
          if (!_isAdjustment)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SizedBox(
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
                    ButtonSegment(
                      value: TransactionType.transfer,
                      label: Text(l10n.txTypeTransfer),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (sel) {
                    final next = sel.first;
                    setState(() {
                      _errorText = null;
                      _type = next;
                      if (next == TransactionType.transfer) {
                        _categoryId = null;
                        if ((_toAccountId == null ||
                                _toAccountId == _accountId) &&
                            accounts.length > 1) {
                          _toAccountId = accounts
                              .firstWhere((a) => a.account.id != _accountId)
                              .account
                              .id;
                        }
                      } else {
                        _toAccountId = null;
                      }
                    });
                  },
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Card(
                color: AppColors.warningLight,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    l10n.fastEntryAdjustmentReadonlyNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),

          // Amount display (tapping brings back calculator keypad)
          InkWell(
            onTap: () {
              _noteFocusNode.unfocus();
              if (!_showKeypad && !_isAdjustment) {
                setState(() => _showKeypad = true);
              }
            },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (CalculatorEngine.hasOperator(_expression))
                    Text(
                      _expression,
                      style: AppTheme.moneyStyle(
                        context,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    displayAmount,
                    style: AppTheme.moneyStyle(
                      context,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_errorText != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                children: [
                  if (_type == TransactionType.transfer)
                    _buildTransferAccountsRow(accounts)
                  else
                    _buildSingleAccountRow(accounts),
                  if (_type == TransactionType.expense ||
                      _type == TransactionType.income) ...[
                    const SizedBox(height: 8),
                    _buildCategorySelector(selectedCat, selectedParentCat),
                  ],
                  const SizedBox(height: 8),
                  _buildDateTimeRow(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _noteController,
                          focusNode: _noteFocusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            _noteFocusNode.unfocus();
                            if (!_isAdjustment) {
                              setState(() => _showKeypad = true);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: l10n.fastEntryNoteHint,
                            prefixIcon: const Icon(Icons.notes_rounded, size: 20),
                          ),
                        ),
                      ),
                      if (!_isAdjustment) ...[
                        const SizedBox(width: 8),
                        _buildReceiptButton(),
                      ],
                    ],
                  ),
                  if (_receiptPath != null) ...[
                    const SizedBox(height: 8),
                    _buildReceiptPreview(),
                  ],
                ],
              ),
            ),
          ),

          if (!_isAdjustment && _showKeypad)
            _CalculatorKeypad(
              accentColor: accentColor,
              isSaving: _isSaving,
              saveLabel: l10n.actionSave,
              clearLabel: 'C',
              onToken: _onKeypadToken,
              onBackspace: _onBackspace,
              onClear: _onClear,
              onEquals: _onEquals,
              onSave: () => _save(accounts),
            )
          else if (!_isAdjustment)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      _noteFocusNode.unfocus();
                      setState(() => _showKeypad = true);
                    },
                    icon: const Icon(Icons.calculate_outlined),
                    label: Text(l10n.fastEntryShowKeypad),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSaving ? null : () => _save(accounts),
                      child: Text(l10n.actionSave),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildSingleAccountRow(List<AccountWithBalance> accounts) {
    final l10n = context.l10n;
    return DropdownButtonFormField<String>(
      initialValue: accounts.any((a) => a.account.id == _accountId)
          ? _accountId
          : null,
      decoration: InputDecoration(
        labelText: l10n.fastEntryAccount,
        prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
      ),
      items: accounts
          .map(
            (a) => DropdownMenuItem<String>(
              value: a.account.id,
              child: Text(
                '${a.account.name} (${CurrencyFormatter.formatVnd(a.balance)})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: _isAdjustment
          ? null
          : (value) => setState(() {
                _errorText = null;
                _accountId = value;
              }),
    );
  }

  Widget _buildTransferAccountsRow(List<AccountWithBalance> accounts) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: accounts.any((a) => a.account.id == _accountId)
                ? _accountId
                : null,
            decoration: InputDecoration(
              labelText: l10n.fastEntryFromAccount,
            ),
            items: accounts
                .map(
                  (a) => DropdownMenuItem<String>(
                    value: a.account.id,
                    child: Text(a.account.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _errorText = null;
              _accountId = value;
            }),
          ),
        ),
        IconButton(
          tooltip: l10n.fastEntrySwapAccounts,
          onPressed: () {
            setState(() {
              final tmp = _accountId;
              _accountId = _toAccountId;
              _toAccountId = tmp;
            });
          },
          icon: const Icon(Icons.swap_horiz_rounded),
        ),
        Expanded(
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: accounts.any((a) => a.account.id == _toAccountId)
                ? _toAccountId
                : null,
            decoration: InputDecoration(
              labelText: l10n.fastEntryToAccount,
            ),
            items: accounts
                .map(
                  (a) => DropdownMenuItem<String>(
                    value: a.account.id,
                    child: Text(a.account.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _errorText = null;
              _toAccountId = value;
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector(
    MoneyCategory? selectedCat,
    MoneyCategory? parentCat,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final label = selectedCat == null
        ? l10n.fastEntrySelectCategory
        : (parentCat != null
            ? '${context.categoryDisplayName(parentCat)} › ${context.categoryDisplayName(selectedCat)}'
            : context.categoryDisplayName(selectedCat));
    final color = selectedCat != null
        ? Color(selectedCat.colorValue)
        : theme.colorScheme.primary;

    return InkWell(
      onTap: () async {
        _noteFocusNode.unfocus();
        final picked = await showCategoryPickerSheet(
          context,
          type: _type,
          selectedCategoryId: _categoryId,
        );
        if (picked != null && mounted) {
          setState(() {
            _errorText = null;
            _categoryId = picked.id;
          });
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.fastEntryCategory,
          prefixIcon: Icon(
            selectedCat != null
                ? DefaultSeedData.iconForKey(selectedCat.iconKey)
                : Icons.category_outlined,
            color: color,
            size: 20,
          ),
          suffixIcon: const Icon(Icons.chevron_right_rounded),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildDateTimeRow() {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateText = DateFormat.yMMMd(locale).format(_occurredAt);
    final timeText = DateFormat.Hm(locale).format(_occurredAt);

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isAdjustment ? null : _pickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(dateText),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: _isAdjustment ? null : _pickTime,
          icon: const Icon(Icons.schedule_rounded, size: 18),
          label: Text(timeText),
        ),
      ],
    );
  }

  Widget _buildReceiptButton() {
    return IconButton.filledTonal(
      tooltip: context.l10n.fastEntryAttachReceipt,
      onPressed: _pickReceiptSource,
      icon: const Icon(Icons.receipt_long_outlined),
    );
  }

  Widget _buildReceiptPreview() {
    final l10n = context.l10n;
    return Card(
      child: ListTile(
        dense: true,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(_receiptPath!),
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.broken_image_outlined),
          ),
        ),
        title: Text(l10n.fastEntryViewReceipt),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ReceiptViewerScreen(imagePath: _receiptPath!),
            ),
          );
        },
        trailing: IconButton(
          tooltip: l10n.fastEntryRemoveReceipt,
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            setState(() {
              _receiptPath = null;
              _receiptHash = null;
            });
          },
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _occurredAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _occurredAt.hour,
          _occurredAt.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (picked != null && mounted) {
      setState(() {
        _occurredAt = DateTime(
          _occurredAt.year,
          _occurredAt.month,
          _occurredAt.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _pickReceiptSource() async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.fastEntryCamera),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.fastEntryGallery),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked == null) return;

    final saved = await ref
        .read(receiptStorageServiceProvider)
        .saveCompressedReceipt(picked.path);
    if (mounted) {
      setState(() {
        _receiptPath = saved.localPath;
        _receiptHash = saved.sha256Hash;
      });
    }
  }

  Future<void> _save(List<AccountWithBalance> accounts) async {
    final l10n = context.l10n;
    final amount = _evaluatedAmount;
    if (amount == null || amount <= 0) {
      setState(() => _errorText = l10n.fastEntryValidationAmount);
      return;
    }
    if (_accountId == null || _accountId!.isEmpty) {
      setState(() => _errorText = l10n.fastEntryValidationAccounts);
      return;
    }
    if (_type == TransactionType.transfer) {
      if (_toAccountId == null || _toAccountId!.isEmpty) {
        setState(() => _errorText = l10n.fastEntryValidationAccounts);
        return;
      }
      if (_toAccountId == _accountId) {
        setState(() => _errorText = l10n.fastEntryValidationTransferSame);
        return;
      }
    } else if (_categoryId == null || _categoryId!.isEmpty) {
      setState(() => _errorText = l10n.fastEntryValidationCategory);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      final repo = ref.read(transactionsRepositoryProvider);
      final note = _noteController.text.trim();
      if (_isEditing) {
        await repo.updateTransaction(
          id: widget.editing!.transaction.id,
          type: _type,
          amount: amount,
          accountId: _accountId!,
          toAccountId:
              _type == TransactionType.transfer ? _toAccountId : null,
          categoryId:
              _type == TransactionType.transfer ? null : _categoryId,
          occurredAt: _occurredAt,
          note: note,
          receiptLocalPath: _receiptPath,
          receiptHash: _receiptHash,
        );
        if (_initialReceiptPath != null &&
            _initialReceiptPath != _receiptPath) {
          await ref
              .read(receiptStorageServiceProvider)
              .deleteReceipt(_initialReceiptPath);
        }
      } else {
        if (_type == TransactionType.expense) {
          await repo.addExpense(
            amount: amount,
            accountId: _accountId!,
            categoryId: _categoryId!,
            occurredAt: _occurredAt,
            note: note,
            receiptLocalPath: _receiptPath,
            receiptHash: _receiptHash,
          );
        } else if (_type == TransactionType.income) {
          await repo.addIncome(
            amount: amount,
            accountId: _accountId!,
            categoryId: _categoryId!,
            occurredAt: _occurredAt,
            note: note,
            receiptLocalPath: _receiptPath,
            receiptHash: _receiptHash,
          );
        } else {
          await repo.addTransfer(
            amount: amount,
            fromAccountId: _accountId!,
            toAccountId: _toAccountId!,
            occurredAt: _occurredAt,
            note: note,
            receiptLocalPath: _receiptPath,
            receiptHash: _receiptHash,
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.fastEntrySaved)),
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
        title: Text(l10n.txDeleteConfirmTitle),
        content: Text(l10n.txDeleteConfirmBody),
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
    final tx = widget.editing!.transaction;
    await ref.read(transactionsRepositoryProvider).deleteTransaction(tx.id);
    if (tx.receiptLocalPath != null) {
      await ref
          .read(receiptStorageServiceProvider)
          .deleteReceipt(tx.receiptLocalPath);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.fastEntryDeleted)),
      );
      Navigator.of(context).pop(true);
    }
  }
}

class _CalculatorKeypad extends StatelessWidget {
  const _CalculatorKeypad({
    required this.accentColor,
    required this.isSaving,
    required this.saveLabel,
    required this.clearLabel,
    required this.onToken,
    required this.onBackspace,
    required this.onClear,
    required this.onEquals,
    required this.onSave,
  });

  final Color accentColor;
  final bool isSaving;
  final String saveLabel;
  final String clearLabel;
  final ValueChanged<String> onToken;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onEquals;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45);
    final opBg = theme.colorScheme.secondaryContainer.withValues(alpha: 0.7);

    Widget buildKey(
      String label, {
      VoidCallback? onTap,
      Color? bg,
      Color? fg,
      IconData? icon,
    }) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Material(
            color: bg ?? surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap ?? () => onToken(label),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: 20, color: fg)
                      : Text(
                          label,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: fg ?? theme.colorScheme.onSurface,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              buildKey('7'),
              buildKey('8'),
              buildKey('9'),
              buildKey('÷', bg: opBg),
            ],
          ),
          Row(
            children: [
              buildKey('4'),
              buildKey('5'),
              buildKey('6'),
              buildKey('×', bg: opBg),
            ],
          ),
          Row(
            children: [
              buildKey('1'),
              buildKey('2'),
              buildKey('3'),
              buildKey('-', bg: opBg),
            ],
          ),
          Row(
            children: [
              buildKey('000'),
              buildKey('0'),
              buildKey(
                '⌫',
                icon: Icons.backspace_outlined,
                onTap: onBackspace,
              ),
              buildKey('+', bg: opBg),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              buildKey(clearLabel, onTap: onClear, bg: opBg),
              buildKey('=', onTap: onEquals, bg: opBg),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isSaving ? null : onSave,
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            saveLabel,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
