import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_money/app.dart';
import 'package:my_money/data/db/app_database.dart';
import 'package:my_money/providers/app_settings_provider.dart';
import 'package:my_money/providers/database_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_sqlite.dart';

void main() {
  ensureTestSqliteLoaded();

  testWidgets('MyMoneyApp renders 4 navigation tabs and switches to Stats & Budgets', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final testDb = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.runAsync(() async {
      await testDb.customSelect('SELECT 1').get();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(testDb),
        ],
        child: const MyMoneyApp(),
      ),
    );

    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transactions'), findsWidgets);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Accounts'), findsOneWidget);
    expect(find.text('Budgets'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(find.text('No transactions in this cycle'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cash Flow'), findsOneWidget);

    await tester.tap(find.text('Budgets'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Overall Monthly Budget'), findsOneWidget);
    expect(find.text('No category budgets yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(testDb.close);
  });
}
