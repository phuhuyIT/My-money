package com.mymoney.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class MoneyHomeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val cycleLabel = widgetData.getString("widget_cycle_label", "") ?: ""
        val cycleExpense = widgetData.getString("widget_cycle_expense", "0 ₫") ?: "0 ₫"
        val netWorth = widgetData.getString("widget_net_worth", "0 ₫") ?: "0 ₫"
        val expenseLabel = widgetData.getString("widget_expense_label", "Expense") ?: "Expense"
        val netWorthLabel = widgetData.getString("widget_net_worth_label", "Net Worth") ?: "Net Worth"
        val expenseBtnLabel = widgetData.getString("widget_expense_btn_label", "+ Expense") ?: "+ Expense"
        val incomeBtnLabel = widgetData.getString("widget_income_btn_label", "+ Income") ?: "+ Income"

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.money_home_widget).apply {
                setTextViewText(R.id.widget_cycle_label, cycleLabel)
                setTextViewText(R.id.widget_expense_label, expenseLabel)
                setTextViewText(R.id.widget_cycle_expense, cycleExpense)
                setTextViewText(R.id.widget_net_worth_label, netWorthLabel)
                setTextViewText(R.id.widget_net_worth, netWorth)
                setTextViewText(R.id.widget_btn_expense, expenseBtnLabel)
                setTextViewText(R.id.widget_btn_income, incomeBtnLabel)

                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
                setOnClickPendingIntent(
                    R.id.widget_btn_expense,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("mymoney://quick-add?type=expense"),
                    ),
                )
                setOnClickPendingIntent(
                    R.id.widget_btn_income,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("mymoney://quick-add?type=income"),
                    ),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
