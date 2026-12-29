package com.apollo.plant_care

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetPlugin

/** Done taps on a widget, and the moments at which the widgets change by themselves. */
class CareReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ADDED) {
            MainActivity.onWidgetAdded?.invoke(
                intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0),
            )
        }
        val done = intent.data?.takeIf { intent.action == DONE }
        if (done != null) {
            // Kept until the app has stored it, so no tap is lost.
            val saved = HomeWidgetPlugin.getData(context)
            val tap = listOf(
                done.getQueryParameter("plant"),
                done.getQueryParameter("type"),
                System.currentTimeMillis(),
            ).joinToString("|")
            val taps = saved.getString(KEY, null).orEmpty()
            saved.edit().putString(KEY, if (taps.isEmpty()) tap else "$taps,$tap").commit()
        }
        CareWidget.updateAll(context)
        if (done != null) {
            // A running app stores the tap itself: two at once could undo each
            // other's changes.
            MainActivity.channel?.invokeMethod("widgetDone", null)
                ?: HomeWidgetBackgroundIntent.getBroadcast(context, done).send()
        }
    }

    companion object {
        const val REFRESH = "com.apollo.plant_care.REFRESH"
        private const val ADDED = "com.apollo.plant_care.ADDED"
        private const val DONE = "com.apollo.plant_care.DONE"
        private const val KEY = "widget_done"

        fun done(context: Context, item: Item): PendingIntent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, CareReceiver::class.java).setAction(DONE).setData(
                Uri.parse("plantcare://done").buildUpon()
                    .appendQueryParameter("plant", item.plantId)
                    .appendQueryParameter("type", item.type)
                    .build(),
            ),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        /** Sent by the launcher with the new widget's id, so it has to be mutable. */
        fun added(context: Context): PendingIntent = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, CareReceiver::class.java).setAction(ADDED),
            PendingIntent.FLAG_UPDATE_CURRENT or
                (if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0),
        )

        /** Forgets the taps in [applied]; newer ones stay. */
        fun forget(context: Context, applied: String) {
            val saved = HomeWidgetPlugin.getData(context)
            val left = saved.getString(KEY, null).orEmpty().split(',') - applied.split(',').toSet()
            saved.edit().putString(KEY, left.joinToString(",")).commit()
        }
    }
}
