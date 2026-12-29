package com.apollo.plant_care

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class MyWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        // A tap anywhere on the widget opens the app.
        val openApp = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        // The app draws pictures ahead for the days on which the numbers
        // change, as "startMillis:key,startMillis:key". Showing the newest
        // one whose day has started keeps the widget right while the app is
        // closed.
        val now = System.currentTimeMillis()
        val pictureKey = widgetData.getString("widget_schedule", null)
            ?.split(',')
            ?.mapNotNull { entry ->
                val parts = entry.split(':')
                val from = parts.getOrNull(0)?.toLongOrNull()
                if (parts.size == 2 && from != null && from <= now) parts[1] else null
            }
            ?.lastOrNull() ?: "widget_image_path"
        for (appWidgetId in appWidgetIds) {
            val imagePath = widgetData.getString(pictureKey, null)
            val views = RemoteViews(context.packageName, R.layout.widget_layout)
            views.setOnClickPendingIntent(R.id.widget_root, openApp)

            if (!imagePath.isNullOrEmpty()) {
                val file = File(imagePath)
                if (file.exists()) {
                    val bitmap = BitmapFactory.decodeFile(file.absolutePath)
                    if (bitmap != null) {
                        views.setImageViewBitmap(R.id.widget_image, bitmap)
                        views.setViewVisibility(R.id.widget_placeholder, View.GONE)
                    }
                }
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}