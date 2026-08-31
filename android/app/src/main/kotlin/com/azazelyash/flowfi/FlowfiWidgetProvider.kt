package com.azazelyash.flowfi

import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import android.widget.RemoteViews
import es.nfield.home_widget.HomeWidgetLaunchIntent
import es.nfield.home_widget.HomeWidgetProvider

class FlowfiWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.flowfi_widget_layout).apply {
                val todaySpent = widgetData.getString("today_spent", "₹0") ?: "₹0"
                val topCategory = widgetData.getString("top_category", "Top: None") ?: "Top: None"
                val draftStatus = widgetData.getString("draft_status", "No drafts") ?: "No drafts"

                setTextViewText(R.id.widget_today_spent, todaySpent)
                setTextViewText(R.id.widget_top_category, topCategory)
                setTextViewText(R.id.widget_draft_status, draftStatus)

                // Launch App on tap anywhere on widget container
                val openAppIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("flowfi://open_app")
                )
                setOnClickPendingIntent(R.id.widget_container, openAppIntent)

                // Quick add action tap on "+ Log" button
                val addTxIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("flowfi://add_transaction")
                )
                setOnClickPendingIntent(R.id.widget_quick_add_button, addTxIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
