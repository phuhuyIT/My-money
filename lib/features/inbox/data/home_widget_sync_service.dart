import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

class HomeWidgetSyncService {
  HomeWidgetSyncService();

  static const _androidWidgetName = 'MoneyHomeWidgetProvider';

  bool get isSupported => !kIsWeb && Platform.isAndroid;

  Future<void> updateQuickWidget({
    required String cycleLabel,
    required String cycleExpense,
    required String netWorth,
    required String expenseLabel,
    required String netWorthLabel,
    required String expenseButtonLabel,
    required String incomeButtonLabel,
  }) async {
    if (!isSupported) return;
    try {
      await HomeWidget.saveWidgetData<String>('widget_cycle_label', cycleLabel);
      await HomeWidget.saveWidgetData<String>(
        'widget_cycle_expense',
        cycleExpense,
      );
      await HomeWidget.saveWidgetData<String>('widget_net_worth', netWorth);
      await HomeWidget.saveWidgetData<String>(
        'widget_expense_label',
        expenseLabel,
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_net_worth_label',
        netWorthLabel,
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_expense_btn_label',
        expenseButtonLabel,
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_income_btn_label',
        incomeButtonLabel,
      );
      await HomeWidget.updateWidget(androidName: _androidWidgetName);
    } catch (_) {
      // Best-effort sync on Android
    }
  }

  Future<Uri?> getInitialWidgetLaunchUri() async {
    if (!isSupported) return null;
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (_) {
      return null;
    }
  }

  Stream<Uri?> widgetClickedStream() {
    if (!isSupported) return const Stream.empty();
    return HomeWidget.widgetClicked;
  }
}
