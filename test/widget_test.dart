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

  Future<void> flushDb(WidgetTester tester, [int ms = 150]) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: ms)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'MyMoneyApp renders 4 navigation tabs, switches screens, and supports VI locale',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final testDb = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.runAsync(() async {
        await testDb.customSelect('SELECT 1').get();
      });

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(testDb),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MyMoneyApp(),
        ),
      );
      await flushDb(tester);

      expect(find.text('Transactions'), findsWidgets);
      expect(find.text('Stats'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.text('Budgets'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.text('No transactions in this cycle'), findsOneWidget);

      await tester.tap(find.text('Stats'));
      await flushDb(tester, 100);
      expect(find.text('Cash Flow'), findsOneWidget);

      await tester.tap(find.text('Accounts'));
      await flushDb(tester, 100);
      expect(find.text('Net Worth'), findsOneWidget);

      await tester.tap(find.text('Budgets'));
      await flushDb(tester, 100);
      expect(find.text('Overall Monthly Budget'), findsOneWidget);
      expect(find.text('No category budgets yet'), findsOneWidget);

      await container.read(appSettingsProvider.notifier).setLocale('vi');
      await tester.pumpAndSettle();
      expect(find.text('Giao dịch'), findsOneWidget);
      expect(find.text('Thống kê'), findsOneWidget);
      expect(find.text('Tài khoản'), findsOneWidget);
      expect(find.text('Ngân sách'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(testDb.close);
    },
  );

  testWidgets(
    'Fast Entry calculator flow saves expense and updates Transactions & Net Worth',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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
      await flushDb(tester);

      // Open Fast Entry sheet via center '+' FAB
      await tester.tap(find.byIcon(Icons.add_rounded));
      await flushDb(tester, 100);
      expect(find.text('New Transaction'), findsOneWidget);

      // Enter 25000 + 15000 using the VND calculator keypad & '000' shortcut
      await tester.tap(find.text('2'));
      await tester.tap(find.text('5'));
      await tester.tap(find.text('000'));
      await tester.tap(find.text('+'));
      await tester.tap(find.text('1'));
      await tester.tap(find.text('5'));
      await tester.tap(find.text('000'));
      await tester.pump();

      expect(find.text('25000+15000'), findsOneWidget);
      expect(find.text('40.000 ₫'), findsOneWidget);

      // Evaluate with '=' and save
      await tester.tap(find.text('='));
      await tester.pump();
      expect(find.text('25000+15000'), findsNothing);
      expect(find.text('40.000 ₫'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await flushDb(tester, 200);

      // Verify Transactions tab updated
      expect(find.text('No transactions in this cycle'), findsNothing);
      expect(find.text('-40.000 ₫'), findsWidgets);

      // Switch to Accounts tab and verify Net Worth reflects -40.000 ₫
      await tester.tap(find.text('Accounts'));
      await flushDb(tester, 150);
      expect(find.text('Net Worth'), findsOneWidget);
      expect(find.text('-40.000 ₫'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(testDb.close);
    },
  );
}
