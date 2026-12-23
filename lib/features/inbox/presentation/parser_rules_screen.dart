import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/inbox_providers.dart';
import '../../../providers/ledger_providers.dart';
import '../data/notification_regex_engine.dart';

class ParserRulesScreen extends ConsumerStatefulWidget {
  const ParserRulesScreen({super.key});

  @override
  ConsumerState<ParserRulesScreen> createState() => _ParserRulesScreenState();
}

class _ParserRulesScreenState extends ConsumerState<ParserRulesScreen> {
  final _testPackageController = TextEditingController(text: 'com.VCB');
  final _testTextController = TextEditingController(
    text: StarterParserTemplate.presets.first.sampleText,
  );

  @override
  void dispose() {
    _testPackageController.dispose();
    _testTextController.dispose();
    super.dispose();
  }

  Future<void> _syncAllowedPackages() async {
    final rules = await ref.read(inboxRepositoryProvider).getRules();
    final enabledPkgs = rules
        .where((r) => r.isEnabled)
        .map((r) => r.packageName.trim())
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList();
    await ref
        .read(androidNotificationBridgeProvider)
        .syncAllowedPackages(enabledPkgs);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final rulesAsync = ref.watch(parserRulesProvider);
    final rules = rulesAsync.valueOrNull ?? const <ParserRule>[];

    final testEvent = RawNotificationEvent(
      packageName: _testPackageController.text,
      title: '',
      text: _testTextController.text,
      receivedAt: DateTime.now(),
    );
    final liveMatch = NotificationRegexEngine.matchFirst(
      rules: rules,
      event: testEvent,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rulesTitle),
        actions: [
          IconButton(
            tooltip: l10n.rulesAddRule,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _openRuleForm(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.rulesPresetsTitle,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in StarterParserTemplate.presets)
                ActionChip(
                  avatar: const Icon(Icons.account_balance_outlined, size: 16),
                  label: Text(preset.name),
                  onPressed: () => _openRuleForm(preset: preset),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rulesLiveTesterTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _testPackageController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l10n.rulesSamplePackage,
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _testTextController,
                    onChanged: (_) => setState(() {}),
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.rulesSampleText,
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (liveMatch == null)
                    Text(
                      l10n.rulesTestNoMatch,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (liveMatch.parsedType == TransactionType.income
                                ? AppColors.income
                                : AppColors.expense)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.rulesTestMatched(liveMatch.rule.name),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${liveMatch.parsedType == TransactionType.income ? l10n.txTypeIncome : l10n.txTypeExpense}: ${CurrencyFormatter.formatVnd(liveMatch.parsedAmount)}',
                            style: AppTheme.moneyStyle(
                              context,
                              fontSize: 14,
                              color: liveMatch.parsedType ==
                                      TransactionType.income
                                  ? AppColors.income
                                  : AppColors.expense,
                            ),
                          ),
                          if (liveMatch.parsedNote.isNotEmpty)
                            Text(
                              liveMatch.parsedNote,
                              style: theme.textTheme.bodySmall,
                            ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.rulesTestDedupHash(
                              liveMatch.dedupHash.substring(0, 12),
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          rulesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.commonErrorGeneric(e.toString())),
            data: (items) {
              if (items.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          l10n.rulesEmptyTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.rulesEmptySubtitle,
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
              return Card(
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        onTap: () => _openRuleForm(editing: items[i]),
                        title: Text(
                          items[i].name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          items[i].packageName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Switch(
                          value: items[i].isEnabled,
                          onChanged: (enabled) async {
                            await ref
                                .read(inboxRepositoryProvider)
                                .toggleRuleEnabled(items[i].id, enabled);
                            await _syncAllowedPackages();
                          },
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
  }

  Future<void> _openRuleForm({
    ParserRule? editing,
    StarterParserTemplate? preset,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ParserRuleFormSheet(editing: editing, preset: preset),
    );
    if (saved == true) {
      if (preset != null) {
        _testPackageController.text = preset.packageName;
        _testTextController.text = preset.sampleText;
      }
      await _syncAllowedPackages();
      if (mounted) setState(() {});
    }
  }
}

class _ParserRuleFormSheet extends ConsumerStatefulWidget {
  const _ParserRuleFormSheet({this.editing, this.preset});

  final ParserRule? editing;
  final StarterParserTemplate? preset;

  @override
  ConsumerState<_ParserRuleFormSheet> createState() =>
      _ParserRuleFormSheetState();
}

class _ParserRuleFormSheetState extends ConsumerState<_ParserRuleFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _pkgController;
  late final TextEditingController _regexController;
  late final TextEditingController _amountGroupController;
  late final TextEditingController _noteGroupController;
  late final TextEditingController _incomeKwController;
  late final TextEditingController _expenseKwController;
  late String _directionMode;
  String? _defaultAccountId;
  String? _defaultCategoryId;
  String? _errorText;
  bool _isSaving = false;

  bool get _isEditing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final edit = widget.editing;
    final preset = widget.preset;

    _nameController =
        TextEditingController(text: edit?.name ?? preset?.name ?? '');
    _pkgController = TextEditingController(
      text: edit?.packageName ?? preset?.packageName ?? '',
    );
    _regexController = TextEditingController(
      text: edit?.regexPattern ?? preset?.regexPattern ?? '',
    );
    _amountGroupController = TextEditingController(
      text: (edit?.amountGroup ?? preset?.amountGroup ?? 1).toString(),
    );
    _noteGroupController = TextEditingController(
      text: (edit?.noteGroup ?? preset?.noteGroup)?.toString() ?? '',
    );
    _incomeKwController = TextEditingController(
      text: edit?.incomeKeywords ?? preset?.incomeKeywords ?? '',
    );
    _expenseKwController = TextEditingController(
      text: edit?.expenseKeywords ?? preset?.expenseKeywords ?? '',
    );
    _directionMode =
        edit?.directionMode ?? preset?.directionMode ?? DirectionMode.keyword;
    _defaultAccountId = edit?.defaultAccountId;
    _defaultCategoryId = edit?.defaultCategoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _pkgController.dispose();
    _regexController.dispose();
    _amountGroupController.dispose();
    _noteGroupController.dispose();
    _incomeKwController.dispose();
    _expenseKwController.dispose();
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
            Row(
              children: [
                Text(
                  _isEditing ? l10n.rulesEditRule : l10n.rulesAddRule,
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
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.rulesFormName),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _pkgController,
              decoration: InputDecoration(labelText: l10n.rulesFormPackage),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _regexController,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.rulesFormRegex),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountGroupController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration:
                        InputDecoration(labelText: l10n.rulesFormAmountGroup),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _noteGroupController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration:
                        InputDecoration(labelText: l10n.rulesFormNoteGroup),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _directionMode,
              decoration:
                  InputDecoration(labelText: l10n.rulesFormDirectionMode),
              items: [
                DropdownMenuItem(
                  value: DirectionMode.keyword,
                  child: Text(l10n.rulesDirKeyword),
                ),
                DropdownMenuItem(
                  value: DirectionMode.sign,
                  child: Text(l10n.rulesDirSign),
                ),
                DropdownMenuItem(
                  value: DirectionMode.fixedExpense,
                  child: Text(l10n.rulesDirFixedExpense),
                ),
                DropdownMenuItem(
                  value: DirectionMode.fixedIncome,
                  child: Text(l10n.rulesDirFixedIncome),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _directionMode = v);
              },
            ),
            if (_directionMode == DirectionMode.keyword ||
                _directionMode == DirectionMode.sign) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _incomeKwController,
                decoration:
                    InputDecoration(labelText: l10n.rulesFormIncomeKeywords),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _expenseKwController,
                decoration:
                    InputDecoration(labelText: l10n.rulesFormExpenseKeywords),
              ),
            ],
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: accounts.any((a) => a.account.id == _defaultAccountId)
                  ? _defaultAccountId
                  : null,
              decoration:
                  InputDecoration(labelText: l10n.rulesFormDefaultAccount),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.commonUnknown),
                ),
                for (final a in accounts)
                  DropdownMenuItem<String?>(
                    value: a.account.id,
                    child: Text(a.account.name),
                  ),
              ],
              onChanged: (v) => setState(() => _defaultAccountId = v),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: categories.any((c) => c.id == _defaultCategoryId)
                  ? _defaultCategoryId
                  : null,
              decoration:
                  InputDecoration(labelText: l10n.rulesFormDefaultCategory),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.commonUnknown),
                ),
                for (final c in categories)
                  DropdownMenuItem<String?>(
                    value: c.id,
                    child: Text(context.categoryDisplayName(c)),
                  ),
              ],
              onChanged: (v) => setState(() => _defaultCategoryId = v),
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
    final pkg = _pkgController.text.trim();
    final pattern = _regexController.text.trim();
    if (name.isEmpty || pkg.isEmpty || pattern.isEmpty) {
      setState(() => _errorText = l10n.rulesFormValidationRequired);
      return;
    }
    try {
      RegExp(pattern);
    } on FormatException catch (e) {
      setState(() => _errorText = l10n.rulesFormValidationRegex(e.message));
      return;
    }

    final amountGroup = int.tryParse(_amountGroupController.text.trim()) ?? 1;
    final noteGroup = int.tryParse(_noteGroupController.text.trim());

    setState(() => _isSaving = true);
    await ref.read(inboxRepositoryProvider).upsertRule(
          id: widget.editing?.id,
          name: name,
          packageName: pkg,
          regexPattern: pattern,
          amountGroup: amountGroup,
          noteGroup: noteGroup,
          directionMode: _directionMode,
          incomeKeywords: _incomeKwController.text,
          expenseKeywords: _expenseKwController.text,
          defaultAccountId: _defaultAccountId,
          defaultCategoryId: _defaultCategoryId,
          isEnabled: widget.editing?.isEnabled ?? true,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.rulesSaved)),
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.rulesDeleteConfirmTitle),
        content: Text(l10n.rulesDeleteConfirmBody),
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
    await ref.read(inboxRepositoryProvider).deleteRule(widget.editing!.id);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }
}
