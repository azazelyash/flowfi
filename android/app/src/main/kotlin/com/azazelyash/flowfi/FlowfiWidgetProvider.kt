package com.azazelyash.flowfi

import android.appwidget.AppWidgetManager
import android.content.Context
import android.net.Uri
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class FlowfiWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: android.content.SharedPreferences
    ) {
        try {
            appWidgetIds.forEach { widgetId ->
                val views = RemoteViews(context.packageName, R.layout.flowfi_widget_layout).apply {
                    val todaySpent = widgetData.getString("today_spent", "₹0") ?: "₹0"
                    val topCategory = widgetData.getString("top_category", "Top: None") ?: "Top: None"
                    val draftStatus = widgetData.getString("draft_status", "") ?: ""
                    val isCapExceeded = widgetData.getBoolean("is_cap_exceeded", false)

                    setTextViewText(R.id.widget_today_spent, todaySpent)
                    val spentTextColor = if (isCapExceeded) android.graphics.Color.parseColor("#EF4444") else android.graphics.Color.parseColor("#F8FAFC")
                    setTextColor(R.id.widget_today_spent, spentTextColor)
                    setTextViewText(R.id.widget_top_category, topCategory)

                    if (draftStatus.isEmpty()) {
                        setViewVisibility(R.id.widget_draft_status, View.GONE)
                    } else {
                        setViewVisibility(R.id.widget_draft_status, View.VISIBLE)
                        setTextViewText(R.id.widget_draft_status, draftStatus)
                    }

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
        } catch (e: Exception) {
            Log.e("FlowfiWidget", "Widget update failed: ${e.message}", e)
        }
    }
}
