import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/accounts/presentation/account_detail_screen.dart';
import '../../features/accounts/presentation/accounts_screen.dart';
import '../../features/backup/presentation/backup_screen.dart';
import '../../features/budgets/presentation/budgets_screen.dart';
import '../../features/import_export/presentation/import_export_screen.dart';
import '../../features/inbox/presentation/inbox_screen.dart';
import '../../features/inbox/presentation/parser_rules_screen.dart';
import '../../features/settings/presentation/categories_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../widgets/app_shell_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/transactions',
    redirect: (context, state) {
      final uri = state.uri;
      if (uri.path == '/quick-add' || uri.host == 'quick-add') {
        final rawType = uri.queryParameters['type'];
        final type = (rawType == 'income' || rawType == 'transfer')
            ? rawType
            : 'expense';
        return '/transactions?quickAdd=$type';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScaffold(
            navigationShell: navigationShell,
            quickAddType: state.uri.queryParameters['quickAdd'],
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accounts',
                builder: (context, state) => const AccountsScreen(),
                routes: [
                  GoRoute(
                    path: ':accountId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => AccountDetailScreen(
                      accountId: state.pathParameters['accountId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budgets',
                builder: (context, state) => const BudgetsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/import-export',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ImportExportScreen(),
      ),
      GoRoute(
        path: '/inbox',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const InboxScreen(),
      ),
      GoRoute(
        path: '/parser-rules',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ParserRulesScreen(),
      ),
      GoRoute(
        path: '/backup',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: '/quick-add',
        redirect: (context, state) {
          final rawType = state.uri.queryParameters['type'];
          final type = (rawType == 'income' || rawType == 'transfer')
              ? rawType
              : 'expense';
          return '/transactions?quickAdd=$type';
        },
      ),
    ],
  );
});
