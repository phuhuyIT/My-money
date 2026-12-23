import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/ledger_providers.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  String _selectedType = TransactionType.expense;

  static const _iconChoices = <String>[
    'category',
    'restaurant',
    'lunch_dining',
    'shopping_basket',
    'local_cafe',
    'directions_car',
    'local_gas_station',
    'local_taxi',
    'receipt_long',
    'home',
    'bolt',
    'shopping_bag',
    'medical_services',
    'movie',
    'school',
    'payments',
    'card_giftcard',
    'redeem',
    'attach_money',
  ];

  static const _colorChoices = <int>[
    0xFFEF4444,
    0xFFF59E0B,
    0xFF10B981,
    0xFF0F766E,
    0xFF3B82F6,
    0xFF6366F1,
    0xFF8B5CF6,
    0xFFEC4899,
    0xFF64748B,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final treeAsync = ref.watch(
      _selectedType == TransactionType.expense
          ? expenseCategoryTreeProvider
          : incomeCategoryTreeProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
        actions: [
          IconButton(
            tooltip: l10n.categoriesAddMain,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _openCategoryDialog(
              type: _selectedType,
              parent: null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                ],
                selected: {_selectedType},
                onSelectionChanged: (sel) {
                  setState(() => _selectedType = sel.first);
                },
              ),
            ),
          ),
          Expanded(
            child: treeAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(l10n.commonErrorGeneric(err.toString())),
              ),
              data: (nodes) {
                if (nodes.isEmpty) {
                  return Center(child: Text(l10n.categoriesEmpty));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: nodes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final node = nodes[index];
                    final parent = node.category;
                    final color = Color(parent.colorValue);
                    return Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: color.withValues(alpha: 0.16),
                              foregroundColor: color,
                              child: Icon(
                                DefaultSeedData.iconForKey(parent.iconKey),
                              ),
                            ),
                            title: Text(
                              context.categoryDisplayName(parent),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: l10n.categoriesAddSub,
                                  icon: const Icon(Icons.playlist_add_rounded),
                                  onPressed: () => _openCategoryDialog(
                                    type: _selectedType,
                                    parent: parent,
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.actionEdit,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _openCategoryDialog(
                                    type: _selectedType,
                                    editing: parent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final child in node.children) ...[
                            const Divider(height: 1, indent: 56),
                            ListTile(
                              contentPadding:
                                  const EdgeInsets.only(left: 36, right: 8),
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: Color(child.colorValue)
                                    .withValues(alpha: 0.14),
                                foregroundColor: Color(child.colorValue),
                                child: Icon(
                                  DefaultSeedData.iconForKey(child.iconKey),
                                  size: 18,
                                ),
                              ),
                              title: Text(context.categoryDisplayName(child)),
                              trailing: IconButton(
                                tooltip: l10n.actionEdit,
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () => _openCategoryDialog(
                                  type: _selectedType,
                                  editing: child,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCategoryDialog({
    required String type,
    MoneyCategory? parent,
    MoneyCategory? editing,
  }) async {
    final l10n = context.l10n;
    final enController = TextEditingController(text: editing?.nameEn ?? '');
    final viController = TextEditingController(text: editing?.nameVi ?? '');
    var selectedIcon = editing?.iconKey ?? parent?.iconKey ?? 'category';
    var selectedColor = editing?.colorValue ?? parent?.colorValue ?? 0xFF0F766E;
    String? errorText;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(
                editing != null
                    ? l10n.categoriesEdit
                    : (parent != null
                        ? l10n.categoriesAddSub
                        : l10n.categoriesAddMain),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (parent != null) ...[
                      Text(
                        l10n.categoriesParentLabel(
                          context.categoryDisplayName(parent),
                        ),
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: enController,
                      decoration: InputDecoration(
                        labelText: l10n.categoriesNameEn,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: viController,
                      decoration: InputDecoration(
                        labelText: l10n.categoriesNameVi,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.accountFormColor,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _colorChoices.map((colorVal) {
                        final selected = colorVal == selectedColor;
                        return InkWell(
                          onTap: () => setModalState(() => selectedColor = colorVal),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(colorVal),
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.accountFormIcon,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _iconChoices.map((iconKey) {
                        final selected = iconKey == selectedIcon;
                        return ChoiceChip(
                          label: Icon(
                            DefaultSeedData.iconForKey(iconKey),
                            size: 18,
                          ),
                          selected: selected,
                          onSelected: (_) =>
                              setModalState(() => selectedIcon = iconKey),
                        );
                      }).toList(),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                if (editing != null)
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(categoriesRepositoryProvider)
                          .archiveCategory(editing.id);
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(false);
                      }
                    },
                    child: Text(l10n.actionArchive),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n.actionCancel),
                ),
                FilledButton(
                  onPressed: () async {
                    final en = enController.text.trim();
                    final vi = viController.text.trim();
                    if (en.isEmpty || vi.isEmpty) {
                      setModalState(
                        () => errorText = l10n.categoriesNameRequired,
                      );
                      return;
                    }
                    final repo = ref.read(categoriesRepositoryProvider);
                    if (editing != null) {
                      await repo.updateCategory(
                        id: editing.id,
                        nameEn: en,
                        nameVi: vi,
                        iconKey: selectedIcon,
                        colorValue: selectedColor,
                      );
                    } else {
                      await repo.createCategory(
                        parentId: parent?.id,
                        type: type,
                        nameEn: en,
                        nameVi: vi,
                        iconKey: selectedIcon,
                        colorValue: selectedColor,
                      );
                    }
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: Text(l10n.actionSave),
                ),
              ],
            );
          },
        );
      },
    );

    enController.dispose();
    viController.dispose();
    if (saved == true && mounted) {
      setState(() {});
    }
  }
}
