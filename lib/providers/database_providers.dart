import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/repositories/accounts_repository.dart';
import '../data/repositories/budgets_repository.dart';
import '../data/repositories/categories_repository.dart';
import '../data/repositories/stats_repository.dart';
import '../data/repositories/transactions_repository.dart';
import '../data/services/receipt_storage_service.dart';
import '../features/backup/data/backup_crypto_service.dart';
import '../features/backup/data/google_drive_backup_service.dart';
import '../features/import_export/data/ledger_export_service.dart';
import '../features/import_export/data/realbyte_import_service.dart';
import '../features/inbox/data/android_notification_bridge.dart';
import '../features/inbox/data/home_widget_sync_service.dart';
import '../features/inbox/data/inbox_repository.dart';
import 'app_settings_provider.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final accountsRepositoryProvider = Provider<AccountsRepository>((ref) {
  return AccountsRepository(ref.watch(appDatabaseProvider));
});

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(ref.watch(appDatabaseProvider));
});

final transactionsRepositoryProvider = Provider<TransactionsRepository>((ref) {
  return TransactionsRepository(ref.watch(appDatabaseProvider));
});

final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  return StatsRepository(ref.watch(appDatabaseProvider));
});

final budgetsRepositoryProvider = Provider<BudgetsRepository>((ref) {
  return BudgetsRepository(ref.watch(appDatabaseProvider));
});

final receiptStorageServiceProvider = Provider<ReceiptStorageService>((ref) {
  return ReceiptStorageService();
});

final realbyteImportServiceProvider = Provider<RealbyteImportService>((ref) {
  return RealbyteImportService(ref.watch(appDatabaseProvider));
});

final ledgerExportServiceProvider = Provider<LedgerExportService>((ref) {
  return LedgerExportService(ref.watch(appDatabaseProvider));
});

final inboxRepositoryProvider = Provider<InboxRepository>((ref) {
  return InboxRepository(ref.watch(appDatabaseProvider));
});

final androidNotificationBridgeProvider =
    Provider<AndroidNotificationBridge>((ref) {
  return AndroidNotificationBridge();
});

final homeWidgetSyncServiceProvider = Provider<HomeWidgetSyncService>((ref) {
  return HomeWidgetSyncService();
});

final backupCryptoServiceProvider = Provider<BackupCryptoService>((ref) {
  return BackupCryptoService();
});

final googleDriveBackupServiceProvider =
    Provider<GoogleDriveBackupService>((ref) {
  return GoogleDriveBackupService(
    db: ref.watch(appDatabaseProvider),
    crypto: ref.watch(backupCryptoServiceProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});
