import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';

Future<bool?> showAccountFormSheet(
  BuildContext context, {
  Account? editing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _AccountFormSheet(editing: editing),
  );
}

class _AccountFormSheet extends ConsumerStatefulWidget {
  const _AccountFormSheet({this.editing});

  final Account? editing;

  @override
  ConsumerState<_AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends ConsumerState<_AccountFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late String _group;
  late String _iconKey;
  late int _colorValue;
  late bool _includeInNetWorth;
  String? _errorText;
  bool _isSaving = false;

  static const _iconChoices = <String>[
    'wallet',
    'account_balance',
    'smartphone',
    'savings',
    'payments',
    'home',
  ];

  static const _colorChoices = <int>[
    0xFF16A34A,
    0xFF0284C7,
    0xFFDB2777,
    0xFF7C3AED,
    0xFF0F766E,
    0xFFF59E0B,
    0xFFEF4444,
    0xFF64748B,
  ];

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.editing;
    _nameController = TextEditingController(text: edit?.name ?? '');
    _balanceController = TextEditingController(
      text: (edit?.initialBalance ?? 0).toString(),
    );
    _group = edit?.accountGroup ?? AccountGroup.cash;
    _iconKey = edit?.iconKey ?? 'wallet';
    _colorValue = edit?.colorValue ?? 0xFF0F766E;
    _includeInNetWorth = edit?.includeInNetWorth ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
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
                  _isEditing ? l10n.accountsEditAccount : l10n.accountsAddAccount,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (_isEditing)
                  TextButton(
                    onPressed: _isSaving ? null : _toggleArchive,
                    child: Text(
                      widget.editing!.isArchived
                          ? l10n.actionRestore
                          : l10n.actionArchive,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.accountFormName,
                hintText: l10n.accountFormNameHint,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _group,
              decoration: InputDecoration(
                labelText: l10n.accountFormGroup,
              ),
              items: AccountGroup.ordered
                  .map(
                    (g) => DropdownMenuItem<String>(
                      value: g,
                      child: Text(context.accountGroupLabel(g)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _group = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _balanceController,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
              ],
              decoration: InputDecoration(
                labelText: l10n.accountFormInitialBalance,
                suffixText: '₫',
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.accountFormIncludeNetWorth),
              subtitle: Text(l10n.accountFormIncludeNetWorthSubtitle),
              value: _includeInNetWorth,
              onChanged: (v) => setState(() => _includeInNetWorth = v),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.accountFormColor,
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _colorChoices.map((colorVal) {
                final selected = colorVal == _colorValue;
                return InkWell(
                  onTap: () => setState(() => _colorValue = colorVal),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Color(colorVal),
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(
                              color: theme.colorScheme.onSurface,
                              width: 2.5,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.accountFormIcon,
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconChoices.map((key) {
                return ChoiceChip(
                  label: Icon(DefaultSeedData.iconForKey(key), size: 18),
                  selected: _iconKey == key,
                  onSelected: (_) => setState(() => _iconKey = key),
                );
              }).toList(),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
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
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = l10n.accountFormNameRequired);
      return;
    }

    final rawBalance = _balanceController.text.trim();
    final initialBalance = rawBalance.isEmpty ? 0 : int.tryParse(rawBalance);
    if (initialBalance == null) {
      setState(() => _errorText = l10n.accountFormInitialBalanceInvalid);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final repo = ref.read(accountsRepositoryProvider);
    if (_isEditing) {
      await repo.updateAccount(
        id: widget.editing!.id,
        name: name,
        accountGroup: _group,
        initialBalance: initialBalance,
        iconKey: _iconKey,
        colorValue: _colorValue,
        includeInNetWorth: _includeInNetWorth,
      );
    } else {
      await repo.createAccount(
        name: name,
        accountGroup: _group,
        initialBalance: initialBalance,
        iconKey: _iconKey,
        colorValue: _colorValue,
        includeInNetWorth: _includeInNetWorth,
      );
    }

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _toggleArchive() async {
    final edit = widget.editing!;
    setState(() => _isSaving = true);
    await ref
        .read(accountsRepositoryProvider)
        .archiveAccount(edit.id, archived: !edit.isArchived);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }
}
