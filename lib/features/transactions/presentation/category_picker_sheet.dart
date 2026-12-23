import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/default_seed_data.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/ledger_models.dart';
import '../../../providers/ledger_providers.dart';

Future<MoneyCategory?> showCategoryPickerSheet(
  BuildContext context, {
  required String type,
  String? selectedCategoryId,
}) {
  return showModalBottomSheet<MoneyCategory>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _CategoryPickerSheet(
      type: type,
      selectedCategoryId: selectedCategoryId,
    ),
  );
}

class _CategoryPickerSheet extends ConsumerStatefulWidget {
  const _CategoryPickerSheet({
    required this.type,
    this.selectedCategoryId,
  });

  final String type;
  final String? selectedCategoryId;

  @override
  ConsumerState<_CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<_CategoryPickerSheet> {
  String? _expandedParentId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final treeAsync = ref.watch(
      widget.type == TransactionType.income
          ? incomeCategoryTreeProvider
          : expenseCategoryTreeProvider,
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Text(
                    l10n.categoryPickerTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: treeAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text(l10n.commonErrorGeneric(e.toString()))),
                data: (nodes) {
                  if (nodes.isEmpty) {
                    return Center(child: Text(l10n.categoriesEmpty));
                  }

                  // Auto-expand the parent containing the preselected category
                  var effectiveExpanded = _expandedParentId;
                  if (effectiveExpanded == null &&
                      widget.selectedCategoryId != null) {
                    for (final node in nodes) {
                      if (node.category.id == widget.selectedCategoryId ||
                          node.children
                              .any((c) => c.id == widget.selectedCategoryId)) {
                        effectiveExpanded = node.category.id;
                        break;
                      }
                    }
                  }

                  return ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: nodes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final node = nodes[index];
                      final parent = node.category;
                      final hasChildren = node.children.isNotEmpty;
                      final isExpanded = effectiveExpanded == parent.id;
                      final color = Color(parent.colorValue);
                      final isParentSelected =
                          widget.selectedCategoryId == parent.id;

                      return Card(
                        child: Column(
                          children: [
                            ListTile(
                              selected: isParentSelected,
                              leading: CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.16),
                                foregroundColor: color,
                                child: Icon(
                                  DefaultSeedData.iconForKey(parent.iconKey),
                                ),
                              ),
                              title: Text(
                                context.categoryDisplayName(parent),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: hasChildren
                                  ? Icon(
                                      isExpanded
                                          ? Icons.expand_less_rounded
                                          : Icons.expand_more_rounded,
                                    )
                                  : (isParentSelected
                                      ? Icon(
                                          Icons.check_rounded,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        )
                                      : null),
                              onTap: () {
                                if (!hasChildren) {
                                  Navigator.of(context).pop(parent);
                                } else {
                                  setState(() {
                                    _expandedParentId =
                                        isExpanded ? '' : parent.id;
                                  });
                                }
                              },
                            ),
                            if (hasChildren && isExpanded) ...[
                              const Divider(height: 1),
                              ListTile(
                                dense: true,
                                selected: isParentSelected,
                                contentPadding: const EdgeInsets.only(
                                  left: 56,
                                  right: 16,
                                ),
                                leading: Icon(
                                  Icons.subdirectory_arrow_right_rounded,
                                  size: 18,
                                  color: color,
                                ),
                                title: Text(
                                  l10n.categoryUseParent(
                                    context.categoryDisplayName(parent),
                                  ),
                                ),
                                trailing: isParentSelected
                                    ? Icon(
                                        Icons.check_rounded,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      )
                                    : null,
                                onTap: () => Navigator.of(context).pop(parent),
                              ),
                              for (final child in node.children) ...[
                                const Divider(height: 1, indent: 56),
                                ListTile(
                                  dense: true,
                                  selected:
                                      widget.selectedCategoryId == child.id,
                                  contentPadding: const EdgeInsets.only(
                                    left: 56,
                                    right: 16,
                                  ),
                                  leading: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Color(child.colorValue)
                                        .withValues(alpha: 0.14),
                                    foregroundColor: Color(child.colorValue),
                                    child: Icon(
                                      DefaultSeedData.iconForKey(child.iconKey),
                                      size: 16,
                                    ),
                                  ),
                                  title: Text(
                                    context.categoryDisplayName(child),
                                  ),
                                  trailing:
                                      widget.selectedCategoryId == child.id
                                          ? Icon(
                                              Icons.check_rounded,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            )
                                          : null,
                                  onTap: () => Navigator.of(context).pop(child),
                                ),
                              ],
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
        );
      },
    );
  }
}
