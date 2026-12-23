import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import 'database_providers.dart';

final parserRulesProvider = StreamProvider<List<ParserRule>>((ref) {
  return ref.watch(inboxRepositoryProvider).watchRules();
});

final pendingDraftsProvider = StreamProvider<List<NotificationDraft>>((ref) {
  return ref.watch(inboxRepositoryProvider).watchPendingDrafts();
});
