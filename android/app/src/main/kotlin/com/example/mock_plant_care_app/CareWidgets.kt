package com.apollo.plant_care

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.net.Uri
import android.os.Bundle
import android.text.format.DateFormat
import android.view.Gravity
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Calendar

/** A fill and the colour that reads on it, as in app_colors.dart. */
enum class Tone(val light: Int, val dark: Int, val onLight: Long, val onDark: Long) {
    QUIET(R.drawable.w_tile_quiet, R.drawable.w_tile_quiet_dark, 0xFF101312, 0xFFF3F6F4),
    OK(R.drawable.w_tile_ok, R.drawable.w_tile_ok_dark, 0xFF0D3A1F, 0xFFC4F0CD),
    ALERT(R.drawable.w_tile_alert, R.drawable.w_tile_alert_dark, 0xFF5A1A0C, 0xFFFFD9CF),
    INK(R.drawable.w_tile_ink, R.drawable.w_tile_ink_dark, 0xFFFFFFFF, 0xFF0C0F0E),
    PANEL(R.drawable.w_tile_panel, R.drawable.w_tile_panel_dark, 0xFF101312, 0xFFF3F6F4),
    WATER(R.drawable.w_tile_water, R.drawable.w_tile_water, 0xFFFFFFFF, 0xFFFFFFFF),
    FEED(R.drawable.w_tile_feed, R.drawable.w_tile_feed, 0xFF241A00, 0xFF241A00),
    OTHER(R.drawable.w_tile_other, R.drawable.w_tile_other, 0xFF1E1045, 0xFF1E1045),
}

/** One widget on the home screen while it is being drawn. */
class Drawing(val context: Context, val id: Int, val data: CareData, options: Bundle) {
    private val portrait =
        context.resources.configuration.orientation != Configuration.ORIENTATION_LANDSCAPE

    /** The size in dp. The launcher reports one pair for each orientation. */
    val width = options.getInt(
        if (portrait) AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH
        else AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH,
    ).let { if (it > 0) it else 160 }
    val height = options.getInt(
        if (portrait) AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT
        else AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT,
    ).let { if (it > 0) it else 110 }

    fun text(id: Int, vararg args: Any): String = data.texts.getString(id, *args)

    /** Numbers go in as text: the app writes them in Latin digits everywhere. */
    fun plural(id: Int, count: Int): String =
        data.texts.resources.getQuantityString(id, count, count.toString())

    fun views(layout: Int) = RemoteViews(context.packageName, layout)

    fun RemoteViews.tone(box: Int, tone: Tone, texts: List<Int> = listOf(), icons: List<Int> = listOf()) {
        setInt(box, "setBackgroundResource", if (data.dark) tone.dark else tone.light)
        val color = (if (data.dark) tone.onDark else tone.onLight).toInt()
        texts.forEach { setTextColor(it, color) }
        icons.forEach { setInt(it, "setColorFilter", color) }
    }

    /** Sets the text, or takes the view away when there is none. */
    fun RemoteViews.show(id: Int, text: String?) {
        setTextViewText(id, text ?: "")
        setViewVisibility(id, if (text == null) View.GONE else View.VISIBLE)
    }

    fun RemoteViews.open(id: Int, link: String?) = setOnClickPendingIntent(
        id,
        HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            link?.let { Uri.parse("plantcare://$it") },
        ),
    )

    fun panel(layout: Int, link: String?, texts: List<Int> = listOf()) = views(layout).apply {
        setInt(R.id.widget_root, "setLayoutDirection", if (data.rtl) 1 else 0)
        tone(R.id.widget_root, Tone.PANEL, texts)
        open(R.id.widget_root, link)
    }

    fun message(text: Int, link: String? = null) = panel(R.layout.widget_layout, link).apply {
        tone(R.id.widget_root, Tone.PANEL, listOf(R.id.label), listOf(R.id.icon))
        setTextViewText(R.id.label, text(text))
    }

    /** A big number or word on a tile. */
    fun number(
        tone: Tone,
        number: String,
        label: String,
        link: String,
        icon: Int? = null,
        name: String? = null,
        detail: String? = null,
    ) = panel(R.layout.widget_number, link).apply {
        tone(
            R.id.tile,
            tone,
            listOf(R.id.name, R.id.number, R.id.label, R.id.detail),
            listOf(R.id.icon),
        )
        setViewVisibility(R.id.top, if (icon == null) View.GONE else View.VISIBLE)
        if (icon != null) setImageViewResource(R.id.icon, icon)
        show(R.id.name, name)
        show(R.id.number, number)
        show(R.id.label, label)
        show(R.id.detail, detail)
    }

    fun allDone(): RemoteViews {
        val next = data.items.first()
        return number(
            Tone.OK,
            text(R.string.w_all_done),
            text(R.string.w_next_item, next.plantName, data.dayName(next.day)),
            "today",
            icon = R.drawable.w_check,
        )
    }
}

/** A home screen widget. Its class name is saved on home screens: never rename one. */
abstract class CareWidget : AppWidgetProvider() {
    /** Shortcuts work without any data; the others need at least one plant. */
    protected open val needsPlants = true

    protected abstract fun Drawing.draw(): RemoteViews

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val data = CareData.load(context)
        for (id in ids) {
            val drawing = Drawing(context, id, data, manager.getAppWidgetOptions(id))
            manager.updateAppWidget(
                id,
                when {
                    needsPlants && !data.filled -> drawing.message(R.string.w_open_app)
                    needsPlants && data.plants.isEmpty() ->
                        drawing.message(R.string.w_no_plants, "add")
                    else -> drawing.draw()
                },
            )
        }
        planNextUpdate(context, data)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = onUpdate(context, manager, intArrayOf(id))

    companion object {
        /** Every widget with its name and description, in the order of the settings page. */
        val all: List<Triple<Class<out CareWidget>, Int, Int>> = listOf(
            Triple(MyWidgetProvider::class.java, R.string.w_care, R.string.w_care_desc),
            Triple(NextWidget::class.java, R.string.w_next, R.string.w_next_desc),
            Triple(TodayWidget::class.java, R.string.w_list, R.string.w_list_desc),
            Triple(DoneWidget::class.java, R.string.w_buttons, R.string.w_buttons_desc),
            Triple(PlantWidget::class.java, R.string.w_one, R.string.w_one_desc),
            Triple(WeekWidget::class.java, R.string.w_week, R.string.w_week_desc),
            Triple(StreakWidget::class.java, R.string.w_streak, R.string.w_streak_desc),
            Triple(PhotoWidget::class.java, R.string.w_memory, R.string.w_memory_desc),
            Triple(ShortcutWidget::class.java, R.string.w_shortcuts, R.string.w_shortcuts_desc),
        )

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            for ((widget) in all) {
                val ids = manager.getAppWidgetIds(ComponentName(context, widget))
                if (ids.isNotEmpty()) widget.getDeclaredConstructor().newInstance()
                    .onUpdate(context, manager, ids)
            }
        }

        /**
         * Draws again when something changes by itself: a task's time comes, or
         * a new day starts. Does not wake a sleeping phone, since nobody is
         * looking at the widget then.
         */
        private fun planNextUpdate(context: Context, data: CareData) {
            val minute = data.due.map { it.minute }.filter { it > data.minuteNow }.minOrNull()
                ?: (24 * 60)
            val at = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 1)
            }
            val refresh = PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, CareReceiver::class.java).setAction(CareReceiver.REFRESH),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            context.getSystemService(AlarmManager::class.java)
                .setWindow(AlarmManager.RTC, at.timeInMillis, 10 * 60_000L, refresh)
        }
    }
}

/** How many plants need care today. The app's first widget, hence the name. */
class MyWidgetProvider : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        val names = data.due.distinctBy { it.plantId }.map { it.plantName }
        val views = if (names.isEmpty()) allDone() else number(
            Tone.ALERT,
            names.size.toString(),
            plural(R.plurals.w_need_care, names.size),
            "today",
            detail = names.take(2).joinToString() + if (names.size > 2) " +${names.size - 2}" else "",
        )
        if (width < 220) return views
        views.setViewVisibility(R.id.side, View.VISIBLE)
        with(views) {
            val water = data.due.count { it.type == "water" }
            tone(
                R.id.side_water,
                if (water == 0) Tone.QUIET else Tone.WATER,
                listOf(R.id.side_water_number, R.id.side_water_label),
                listOf(R.id.side_water_icon),
            )
            setTextViewText(R.id.side_water_number, water.toString())
            setTextViewText(R.id.side_water_label, text(R.string.w_water))
            val feed = data.due.count { it.type == "feed" }
            tone(
                R.id.side_feed,
                if (feed == 0) Tone.QUIET else Tone.FEED,
                listOf(R.id.side_feed_number, R.id.side_feed_label),
                listOf(R.id.side_feed_icon),
            )
            setTextViewText(R.id.side_feed_number, feed.toString())
            setTextViewText(R.id.side_feed_label, text(R.string.w_feed))
        }
        return views
    }
}

/** The next care of all, as a countdown. */
class NextWidget : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        val next = data.items.first()
        val days = next.day - data.today
        val care = next.care(data.texts)
        return number(
            next.tone,
            if (days <= 0) text(R.string.w_today) else days.toString(),
            if (days <= 0) care else plural(R.plurals.w_days_left, days),
            "plant?id=${Uri.encode(next.plantId)}",
            icon = next.icon,
            name = next.plantName,
            detail = if (days <= 0) null else care,
        )
    }
}

/** Today's tasks, with their time or with a button to tick them off. */
abstract class ListWidget(private val buttons: Boolean) : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        if (data.due.isEmpty()) return allDone()
        val views = panel(R.layout.widget_list, "today", listOf(R.id.name, R.id.detail))
        val space = height - 20 - (if (buttons) 0 else 30)
        // The line under the rows tells what did not fit, or what comes tomorrow.
        val line = 18
        val fit = if (data.due.size * 52 <= space) data.due.size else (space - line) / 52
        val shown = data.due.take(maxOf(1, fit))
        val more = data.due.size - shown.size
        val tomorrow = data.items.count { data.isDue(it, data.today + 1) }
        views.show(
            R.id.detail,
            when {
                more > 0 -> "+$more"
                !buttons && tomorrow > 0 && space - shown.size * 52 >= line ->
                    text(R.string.w_tomorrow, tomorrow.toString())
                else -> null
            },
        )
        if (buttons) {
            views.setViewVisibility(R.id.header, View.GONE)
        } else {
            views.setInt(R.id.rows, "setGravity", Gravity.TOP)
            views.setTextViewText(R.id.name, text(R.string.w_today))
            views.setTextViewText(R.id.number, data.due.size.toString())
            views.tone(R.id.number, Tone.ALERT, listOf(R.id.number))
        }
        views.removeAllViews(R.id.rows)
        shown.forEach { views.addView(R.id.rows, row(it)) }
        return views
    }

    private fun Drawing.row(item: Item) = views(R.layout.widget_row).apply {
        val care = item.care(data.texts)
        val now = item.day < data.today || item.minute <= data.minuteNow
        val time = if (now) text(R.string.w_due_now) else {
            val at = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, item.minute / 60)
                set(Calendar.MINUTE, item.minute % 60)
            }
            DateFormat.getTimeFormat(context).format(at.time)
        }
        tone(R.id.icon, item.tone, icons = listOf(R.id.icon))
        setImageViewResource(R.id.icon, item.icon)
        val ink = (if (data.dark) Tone.PANEL.onDark else Tone.PANEL.onLight).toInt()
        setTextColor(R.id.name, ink)
        setTextColor(R.id.label, ink)
        setTextViewText(R.id.name, item.plantName)
        setTextViewText(R.id.label, if (buttons) "$care · $time" else care)
        if (buttons) {
            setViewVisibility(R.id.pill, View.GONE)
            show(R.id.button, text(R.string.w_done))
            tone(R.id.button, Tone.INK, listOf(R.id.button))
            setContentDescription(R.id.button, "${text(R.string.w_done)}: ${item.plantName}, $care")
            setOnClickPendingIntent(R.id.button, CareReceiver.done(context, item))
        } else {
            setTextViewText(R.id.pill, time)
            tone(R.id.pill, if (now) Tone.ALERT else Tone.QUIET, listOf(R.id.pill))
        }
    }
}

class TodayWidget : ListWidget(buttons = false)

class DoneWidget : ListWidget(buttons = true)

/** One plant, picked in PlantChoiceActivity; the first one until then. */
class PlantWidget : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        val chosen = HomeWidgetPlugin.getData(context).getString(key(id), null)
        val plant = data.plants.find { it.id == chosen } ?: data.plants.first()
        val next = plant.items.first()
        val days = next.day - data.today
        val views = panel(
            R.layout.widget_plant,
            "plant?id=${Uri.encode(plant.id)}",
            listOf(R.id.name, R.id.detail),
        )
        views.tone(R.id.tile, Tone.OK, icons = listOf(R.id.icon))
        val photo = plant.photos.lastOrNull()?.let {
            photoBitmap(it.file, width - 20, height - 76, 18)
        }
        views.setViewVisibility(R.id.photo, if (photo == null) View.GONE else View.VISIBLE)
        if (photo != null) views.setImageViewBitmap(R.id.photo, photo)
        views.setTextViewText(R.id.name, plant.name)
        views.setTextViewText(
            R.id.detail,
            next.care(data.texts) + " · " +
                if (days <= 0) text(R.string.w_today) else "$days ${plural(R.plurals.w_days_left, days)}",
        )
        views.setProgressBar(
            R.id.progress,
            100,
            ((next.every - days) * 100 / next.every).coerceIn(0, 100),
            false,
        )
        return views
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        HomeWidgetPlugin.getData(context).edit().apply { ids.forEach { remove(key(it)) } }.apply()
    }

    companion object {
        fun key(id: Int) = "widget_plant_$id"
    }
}

/** Seven days from today, with a dot for each kind of care. */
class WeekWidget : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        val views = panel(R.layout.widget_week, "today")
        views.removeAllViews(R.id.widget_root)
        for (day in data.today until data.today + 7) {
            val due = data.items.filter { data.isDue(it, day) }
            val isToday = day == data.today
            views.addView(
                R.id.widget_root,
                views(R.layout.widget_day).apply {
                    tone(R.id.day, if (isToday) Tone.INK else Tone.QUIET, listOf(R.id.name, R.id.number))
                    setTextViewText(R.id.name, data.format(day, "ccccc"))
                    setTextViewText(R.id.number, dayOfMonth(day).toString())
                    dot(R.id.dot_water, due.any { it.type == "water" }, if (isToday != data.dark) 0xFF7FA0FF else 0xFF1746E0)
                    dot(R.id.dot_feed, due.any { it.type == "feed" }, 0xFFE0A800)
                    dot(R.id.dot_other, due.any { it.type != "water" && it.type != "feed" }, 0xFFA07CFF)
                    setContentDescription(
                        R.id.day,
                        (listOf(data.format(day, "EEEEd")) +
                            due.map { "${it.plantName}: ${it.care(data.texts)}" }).joinToString(),
                    )
                },
            )
        }
        return views
    }

    private fun RemoteViews.dot(id: Int, visible: Boolean, color: Long) {
        setViewVisibility(id, if (visible) View.VISIBLE else View.GONE)
        setInt(id, "setColorFilter", color.toInt())
    }

    private fun dayOfMonth(day: Int) =
        Calendar.getInstance(java.util.TimeZone.getTimeZone("UTC"))
            .apply { timeInMillis = day * 86_400_000L }
            .get(Calendar.DAY_OF_MONTH)
}

/** Days in a row without late care, and the last seven days as squares. */
class StreakWidget : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        val views = number(
            if (data.streak > 0) Tone.OK else Tone.QUIET,
            data.streak.toString(),
            plural(R.plurals.w_days_on_time, data.streak),
            "today",
        )
        if (height < 130) return views
        val tone = if (data.streak > 0) Tone.OK else Tone.QUIET
        val color = (if (data.dark) tone.onDark else tone.onLight).toInt()
        views.setViewVisibility(R.id.squares, View.VISIBLE)
        views.removeAllViews(R.id.squares)
        for (day in data.today - 6..data.today) {
            views.addView(
                R.id.squares,
                views(R.layout.widget_square).apply {
                    setInt(R.id.square, "setColorFilter", color)
                    setInt(R.id.square, "setImageAlpha", if (data.missedOn(day)) 60 else 255)
                },
            )
        }
        return views
    }
}

/** A photo from at least a month ago, another one each day. */
class PhotoWidget : CareWidget() {
    override fun Drawing.draw(): RemoteViews {
        val old = data.plants.flatMap { it.photos }.filter { data.today - it.day >= 30 }
        val photo = if (old.isEmpty()) null else old[data.today % old.size]
        val bitmap = photo?.let { photoBitmap(it.file, width, height, 26) }
            ?: return message(R.string.w_no_photos)
        return panel(R.layout.widget_photo, "today").apply {
            setImageViewBitmap(R.id.photo, bitmap)
            tone(R.id.tile, Tone.PANEL, listOf(R.id.name, R.id.detail))
            setTextViewText(R.id.name, photo.plant)
            setTextViewText(
                R.id.detail,
                plural(R.plurals.w_months_ago, (data.today - photo.day) / 30),
            )
        }
    }
}

/** Buttons for three pages. */
class ShortcutWidget : CareWidget() {
    override val needsPlants = false

    override fun Drawing.draw() = panel(R.layout.widget_shortcuts, null).apply {
        tone(R.id.add, Tone.INK, listOf(R.id.add_label), listOf(R.id.add_icon))
        tone(R.id.today, Tone.QUIET, listOf(R.id.today_label), listOf(R.id.today_icon))
        tone(R.id.doctor, Tone.QUIET, listOf(R.id.doctor_label), listOf(R.id.doctor_icon))
        setTextViewText(R.id.add_label, text(R.string.w_add_plant))
        setTextViewText(R.id.today_label, text(R.string.w_today))
        setTextViewText(R.id.doctor_label, text(R.string.w_doctor))
        open(R.id.add, "add")
        open(R.id.today, "today")
        open(R.id.doctor, "doctor")
    }
}
