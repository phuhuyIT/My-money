import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../providers/app_settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.settingsGeneralSection,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.settingsLanguage),
                  subtitle: Text(_localeLabel(context, settings.localeCode)),
                  trailing: DropdownButton<String?>(
                    value: settings.localeCode,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.settingsLanguageSystem),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'en',
                        child: Text(l10n.settingsLanguageEn),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'vi',
                        child: Text(l10n.settingsLanguageVi),
                      ),
                    ],
                    onChanged: notifier.setLocale,
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.palette_outlined, size: 22),
                          const SizedBox(width: 14),
                          Text(
                            l10n.settingsTheme,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(l10n.settingsThemeSystem),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(l10n.settingsThemeLight),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(l10n.settingsThemeDark),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            notifier.setThemeMode(selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: Text(l10n.settingsMonthStartDay),
                  subtitle: Text(
                    l10n.settingsMonthStartDaySubtitle(settings.monthStartDay),
                  ),
                  trailing: DropdownButton<int>(
                    value: settings.monthStartDay,
                    underline: const SizedBox.shrink(),
                    items: List.generate(28, (i) => i + 1)
                        .map(
                          (day) => DropdownMenuItem<int>(
                            value: day,
                            child: Text('$day'),
                          ),
                        )
                        .toList(),
                    onChanged: (day) {
                      if (day != null) {
                        notifier.setMonthStartDay(day);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.settingsLedgerSection,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(l10n.settingsManageCategories),
              subtitle: Text(l10n.settingsManageCategoriesSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/categories'),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.settingsUpcomingSection,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined),
                  title: Text(l10n.settingsImportExport),
                  subtitle: Text(l10n.settingsImportExportSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/import-export'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(l10n.settingsNotificationParser),
                  subtitle: Text(l10n.settingsNotificationParserSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/parser-rules'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: Text(l10n.settingsCloudBackup),
                  subtitle: Text(l10n.settingsCloudBackupSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/backup'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _localeLabel(BuildContext context, String? code) {
    final l10n = context.l10n;
    switch (code) {
      case 'en':
        return l10n.settingsLanguageEn;
      case 'vi':
        return l10n.settingsLanguageVi;
      default:
        return l10n.settingsLanguageSystem;
    }
  }
}
