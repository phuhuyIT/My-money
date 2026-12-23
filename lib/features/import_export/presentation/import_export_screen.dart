import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/ledger_models.dart';
import '../../../data/models/stats_budget_models.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/ledger_providers.dart';
import '../data/realbyte_import_service.dart';

enum _ExportScope { allTime, currentCycle }

class ImportExportScreen extends ConsumerStatefulWidget {
  const ImportExportScreen({super.key});

  @override
  ConsumerState<ImportExportScreen> createState() => _ImportExportScreenState();
}

class _ImportExportScreenState extends ConsumerState<ImportExportScreen> {
  bool _isParsing = false;
  bool _isCommitting = false;
  bool _isExporting = false;
  ImportPreview? _preview;
  String? _importError;
  ImportCommitResult? _commitResult;
  _ExportScope _exportScope = _ExportScope.allTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.importExportTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.file_upload_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.importSectionTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.importSectionSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: (_isParsing || _isCommitting)
                          ? null
                          : _pickAndPreviewFile,
                      icon: _isParsing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.folder_open_outlined, size: 18),
                      label: Text(l10n.importPickFile),
                    ),
                  ),
                  if (_importError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _importError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (_commitResult != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.income.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.income.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        l10n.importSuccessSummary(
                          _commitResult!.importedCount,
                          _commitResult!.duplicateSkippedCount,
                          _commitResult!.createdAccountsCount,
                          _commitResult!.createdCategoriesCount,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.income,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_preview != null) ...[
            const SizedBox(height: 12),
            _buildPreviewCard(context, _preview!),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.file_download_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.exportSectionTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.exportSectionSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<_ExportScope>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: _ExportScope.allTime,
                          label: Text(l10n.exportScopeAll),
                        ),
                        ButtonSegment(
                          value: _ExportScope.currentCycle,
                          label: Text(l10n.exportScopeCycle),
                        ),
                      ],
                      selected: {_exportScope},
                      onSelectionChanged: (sel) {
                        setState(() => _exportScope = sel.first);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed:
                              _isExporting ? null : () => _export(isXlsx: true),
                          icon: const Icon(Icons.table_view_outlined, size: 18),
                          label: Text(l10n.exportXlsxButton),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isExporting
                              ? null
                              : () => _export(isXlsx: false),
                          icon: const Icon(Icons.description_outlined, size: 18),
                          label: Text(l10n.exportCsvButton),
                        ),
                      ),
                    ],
                  ),
                  if (_isExporting) ...[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(BuildContext context, ImportPreview preview) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final sample = preview.importableRows.take(8).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.importPreviewTitle(preview.fileName),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatPill(
                  label: l10n.importStatReady,
                  value: '${preview.importableCount}',
                  color: AppColors.income,
                ),
                _StatPill(
                  label: l10n.importStatDuplicates,
                  value: '${preview.duplicateCount}',
                  color: AppColors.warning,
                ),
                _StatPill(
                  label: l10n.importStatErrors,
                  value: '${preview.errors.length}',
                  color: AppColors.expense,
                ),
                if (preview.skippedTransferInCount > 0)
                  _StatPill(
                    label: l10n.importStatSkippedTransferIn,
                    value: '${preview.skippedTransferInCount}',
                    color: AppColors.transfer,
                  ),
              ],
            ),
            if (preview.newAccountsToCreate.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.importNewAccounts,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final name in preview.newAccountsToCreate)
                    Chip(
                      label: Text(name),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (preview.newCategoriesToCreate.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.importNewCategories,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final cat in preview.newCategoriesToCreate)
                    Chip(
                      label: Text(
                        cat.parentName != null
                            ? '${cat.parentName} › ${cat.name}'
                            : cat.name,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (preview.errors.isNotEmpty) ...[
              const SizedBox(height: 10),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  l10n.importRowErrors(preview.errors.length),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                children: [
                  for (final err in preview.errors.take(20))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.importErrorPrefix(err.rowNumber, err.message),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                      subtitle: err.rawSummary.isNotEmpty
                          ? Text(
                              err.rawSummary,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : null,
                    ),
                ],
              ),
            ],
            if (sample.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                l10n.importSampleRows,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < sample.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    sample[i].type == TransactionType.transfer
                        ? '${sample[i].accountName} → ${sample[i].toAccountName}'
                        : (sample[i].subcategoryName != null
                            ? '${sample[i].categoryName} › ${sample[i].subcategoryName}'
                            : sample[i].categoryName ?? ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${DateFormat.yMMMd(locale).format(sample[i].occurredAt)} • ${sample[i].accountName}${sample[i].note.isNotEmpty ? ' • ${sample[i].note}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    CurrencyFormatter.formatVnd(
                      sample[i].type == TransactionType.expense
                          ? -sample[i].amount
                          : sample[i].amount,
                      showPlus: sample[i].type == TransactionType.income,
                    ),
                    style: AppTheme.moneyStyle(
                      context,
                      fontSize: 13,
                      color: switch (sample[i].type) {
                        TransactionType.income => AppColors.income,
                        TransactionType.transfer => AppColors.transfer,
                        _ => AppColors.expense,
                      },
                    ),
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(height: 10),
              Text(
                l10n.importNothingToImport,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: (_isCommitting || preview.importableCount == 0)
                    ? null
                    : () => _commitImport(preview),
                child: _isCommitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(l10n.importCommitButton(preview.importableCount)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndPreviewFile() async {
    setState(() {
      _importError = null;
      _commitResult = null;
      _isParsing = true;
    });

    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'csv'],
      );
      if (picked.isEmpty) {
        if (mounted) {
          setState(() => _isParsing = false);
        }
        return;
      }

      final file = picked.first;
      final bytes = await file.xFile.readAsBytes();
      final preview = await ref
          .read(realbyteImportServiceProvider)
          .parseAndPreview(bytes: bytes, fileName: file.name);

      if (mounted) {
        setState(() {
          _preview = preview;
          _isParsing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isParsing = false;
          _importError = context.l10n.commonErrorGeneric(e.toString());
        });
      }
    }
  }

  Future<void> _commitImport(ImportPreview preview) async {
    setState(() {
      _isCommitting = true;
      _importError = null;
    });

    try {
      final result =
          await ref.read(realbyteImportServiceProvider).commitImport(preview);
      if (mounted) {
        setState(() {
          _isCommitting = false;
          _preview = null;
          _commitResult = result;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCommitting = false;
          _importError = context.l10n.commonErrorGeneric(e.toString());
        });
      }
    }
  }

  Future<void> _export({required bool isXlsx}) async {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;
    final range = _exportScope == _ExportScope.currentCycle
        ? DateRangePeriod.fromCycle(ref.read(selectedCycleProvider))
        : null;

    setState(() => _isExporting = true);
    try {
      final exporter = ref.read(ledgerExportServiceProvider);
      if (isXlsx) {
        await exporter.exportAndShareXlsx(
          range: range,
          localeCode: localeCode,
          subject: l10n.exportShareSubject,
        );
      } else {
        await exporter.exportAndShareCsv(
          range: range,
          localeCode: localeCode,
          subject: l10n.exportShareSubject,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.commonErrorGeneric(e.toString()))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: color,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
