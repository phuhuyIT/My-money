import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/database_providers.dart';
import '../data/google_drive_backup_service.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _passphraseController = TextEditingController();
  bool _obscurePassphrase = true;
  bool _isBusy = false;
  String? _errorText;
  String? _successText;
  BackupRemoteStatus? _remoteStatus;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final service = ref.read(googleDriveBackupServiceProvider);
      if (service.savedPassphrase.isNotEmpty) {
        _passphraseController.text = service.savedPassphrase;
      }
      if (service.currentUser != null) {
        _refreshRemoteStatus();
      }
    }
  }

  @override
  void dispose() {
    _passphraseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final service = ref.watch(googleDriveBackupServiceProvider);
    final user = service.currentUser;
    final lastBackup = service.lastBackupTime;
    final lastBackupLabel = lastBackup != null
        ? DateFormat.yMMMd(locale).add_Hm().format(lastBackup.toLocal())
        : l10n.backupNever;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.backupTitle),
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
                  Text(
                    l10n.backupAccountSection,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: (user != null
                                ? AppColors.income
                                : theme.colorScheme.outline)
                            .withValues(alpha: 0.14),
                        foregroundColor: user != null
                            ? AppColors.income
                            : theme.colorScheme.onSurfaceVariant,
                        child: Icon(
                          user != null
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_off_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          user != null
                              ? l10n.backupSignedInAs(user.email)
                              : l10n.backupSignedOut,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.backupOAuthHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (user == null)
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isBusy ? null : _signIn,
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: Text(l10n.backupSignInButton),
                          ),
                        )
                      else
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isBusy ? null : _signOut,
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: Text(l10n.backupSignOutButton),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.backupEncryptionSection,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _passphraseController,
                    obscureText: _obscurePassphrase,
                    decoration: InputDecoration(
                      labelText: l10n.backupPassphraseLabel,
                      hintText: l10n.backupPassphraseHint,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassphrase
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(
                            () => _obscurePassphrase = !_obscurePassphrase,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.backupPassphraseWarning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.backupAutoToggleTitle),
                    subtitle: Text(
                      BackupScheduler.isSupported
                          ? l10n.backupAutoToggleSubtitle
                          : l10n.backupAutoNonAndroid,
                    ),
                    value: service.isAutoBackupEnabled,
                    onChanged: (_isBusy || user == null)
                        ? null
                        : _toggleAutoBackup,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.backupActionsSection,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (user != null)
                        IconButton(
                          tooltip: l10n.backupRefreshStatus,
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: _isBusy ? null : _refreshRemoteStatus,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.backupLastLocal(lastBackupLabel),
                    style: theme.textTheme.bodySmall,
                  ),
                  if (_remoteStatus != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _remoteStatus!.hasRemoteBackup &&
                              _remoteStatus!.lastModified != null
                          ? l10n.backupRemoteAvailable(
                              DateFormat.yMMMd(locale)
                                  .add_Hm()
                                  .format(_remoteStatus!.lastModified!),
                            )
                          : l10n.backupRemoteNone,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: (_isBusy || user == null) ? null : _backupNow,
                          icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                          label: Text(l10n.backupNowButton),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: (_isBusy || user == null)
                              ? null
                              : _confirmAndRestore,
                          icon: const Icon(
                            Icons.cloud_download_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.backupRestoreButton),
                        ),
                      ),
                    ],
                  ),
                  if (_isBusy) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                  ],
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
                  if (_successText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _successText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.income,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signIn() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
      _successText = null;
    });
    try {
      await ref.read(googleDriveBackupServiceProvider).signIn();
      await _refreshRemoteStatus();
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = context.l10n.commonErrorGeneric('$e'));
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _isBusy = true;
      _errorText = null;
      _successText = null;
      _remoteStatus = null;
    });
    try {
      await ref.read(googleDriveBackupServiceProvider).signOut();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _refreshRemoteStatus() async {
    try {
      final status =
          await ref.read(googleDriveBackupServiceProvider).checkRemoteStatus();
      if (mounted) {
        setState(() => _remoteStatus = status);
      }
    } catch (_) {
      // Non-fatal status check failure
    }
  }

  Future<void> _toggleAutoBackup(bool enabled) async {
    final l10n = context.l10n;
    final passphrase = _passphraseController.text.trim();
    if (enabled && passphrase.isEmpty) {
      setState(() => _errorText = l10n.backupPassphraseRequired);
      return;
    }
    setState(() {
      _isBusy = true;
      _errorText = null;
    });
    try {
      await ref.read(googleDriveBackupServiceProvider).setAutoBackupPreference(
            enabled: enabled,
            passphrase: passphrase,
          );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _backupNow() async {
    final l10n = context.l10n;
    final passphrase = _passphraseController.text.trim();
    if (passphrase.isEmpty) {
      setState(() => _errorText = l10n.backupPassphraseRequired);
      return;
    }
    setState(() {
      _isBusy = true;
      _errorText = null;
      _successText = null;
    });
    try {
      final result = await ref
          .read(googleDriveBackupServiceProvider)
          .backupToDrive(passphrase: passphrase);
      await _refreshRemoteStatus();
      if (mounted) {
        setState(() {
          _successText = l10n.backupSuccessMessage(result.uploadedReceipts);
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = l10n.commonErrorGeneric('$e'));
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _confirmAndRestore() async {
    final l10n = context.l10n;
    final passphrase = _passphraseController.text.trim();
    if (passphrase.isEmpty) {
      setState(() => _errorText = l10n.backupPassphraseRequired);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.backupRestoreConfirmTitle),
        content: Text(l10n.backupRestoreConfirmBody),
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
    if (confirmed != true || !mounted) return;

    setState(() {
      _isBusy = true;
      _errorText = null;
      _successText = null;
    });
    try {
      final result = await ref
          .read(googleDriveBackupServiceProvider)
          .restoreFromDrive(passphrase: passphrase);
      ref.invalidate(appDatabaseProvider);
      if (mounted) {
        setState(() {
          _successText = l10n.backupRestoreSuccessMessage(
            result.manifest.transactionCount,
            result.restoredReceipts,
          );
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = l10n.commonErrorGeneric('$e'));
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
