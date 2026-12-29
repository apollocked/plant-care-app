package com.apollo.plant_care

import android.content.Context
import android.content.res.Configuration
import android.text.format.DateFormat
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import org.json.JSONArray
import org.json.JSONObject

private const val DAY = 86_400_000L

/** The day number of a moment on this phone, as counted by care_plan.dart. */
fun dayNumber(millis: Long): Int =
    Math.floorDiv(millis + TimeZone.getDefault().getOffset(millis), DAY).toInt()

class Photo(val plant: String, val file: String, val day: Int)

class Item(
    val plantId: String,
    val plantName: String,
    val type: String,
    private val ownName: String?,
    val day: Int,
    val every: Int,
    val minute: Int,
) {
    val icon = when (type) {
        "water" -> R.drawable.w_water
        "feed" -> R.drawable.w_feed
        "mist" -> R.drawable.w_mist
        "rotate" -> R.drawable.w_rotate
        "wipe" -> R.drawable.w_wipe
        "repot" -> R.drawable.w_repot
        else -> R.drawable.w_task
    }
    val tone = when (type) {
        "water" -> Tone.WATER
        "feed" -> Tone.FEED
        else -> Tone.OTHER
    }

    fun care(texts: Context): String = when (type) {
        "water" -> texts.getString(R.string.w_water)
        "feed" -> texts.getString(R.string.w_feed)
        "mist" -> texts.getString(R.string.w_mist)
        "rotate" -> texts.getString(R.string.w_rotate)
        "wipe" -> texts.getString(R.string.w_wipe)
        "repot" -> texts.getString(R.string.w_repot)
        else -> ownName ?: ""
    }
}

class Plant(val id: String, val name: String, val items: List<Item>, val photos: List<Photo>)

/**
 * What the app last saved for the widgets (widgetData in care_plan.dart), seen
 * from today. Counting here keeps the widgets right while the app is closed.
 */
class CareData private constructor(context: Context, json: JSONObject, done: String) {
    /** False until the app has run once with this version. */
    val filled = json.has("plants")
    private val language: String = json.optString("language")
    val rtl: Boolean
    val dark: Boolean

    /** Texts in the app's language, which may differ from the phone's. */
    val texts: Context

    val today: Int
    val minuteNow: Int
    val plants: List<Plant>

    /** Every job, the most urgent first. */
    val items: List<Item>
    val due: List<Item>
    private val streakFrom = if (json.isNull("streakFrom")) null else json.getInt("streakFrom")
    private val missed: Set<Int>

    init {
        val now = Calendar.getInstance()
        today = dayNumber(now.timeInMillis)
        minuteNow = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
        texts = textsIn(context, language)
        val config = texts.resources.configuration
        rtl = config.layoutDirection == android.view.View.LAYOUT_DIRECTION_RTL
        dark = when (json.optString("theme")) {
            "dark" -> true
            "light" -> false
            // shortcut: when the phone turns dark, widgets follow at their next update;
            // use night resources if that is ever too late.
            else -> context.resources.configuration.uiMode and
                Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
        }
        // Done taps the app has not stored yet.
        val doneOn = done.split(',').map { it.split('|') }.filter { it.size == 3 }
            .associate { "${it[0]}|${it[1]}" to dayNumber(it[2].toLong()) }
        plants = json.optJSONArray("plants").objects().map { p ->
            val id = p.getString("id")
            val name = p.getString("name")
            Plant(
                id,
                name,
                p.getJSONArray("items").objects().map { i ->
                    val type = i.getString("type")
                    val every = i.getInt("every")
                    val doneDay = doneOn["$id|$type"]
                    Item(
                        id,
                        name,
                        type,
                        if (i.isNull("name")) null else i.getString("name"),
                        maxOf(i.getInt("day"), if (doneDay == null) 0 else doneDay + every),
                        every,
                        i.getInt("minute"),
                    )
                }.sortedWith(compareBy({ it.day }, { it.minute })),
                p.getJSONArray("photos").objects().map {
                    Photo(name, it.getString("file"), it.getInt("day"))
                },
            )
        }
        items = plants.flatMap { it.items }.sortedWith(compareBy({ it.day }, { it.minute }))
        due = items.filter { it.day <= today }
        missed = json.optJSONArray("missed").let { a ->
            (0 until (a?.length() ?: 0)).map { a!!.getInt(it) }.toSet()
        }
    }

    /** Days in a row up to today without late care. */
    val streak: Int
        get() = if (streakFrom == null || items.any { it.day < today }) 0
        else maxOf(0, today - streakFrom + 1)

    /** Whether care was late on [day]; also counts what is still undone. */
    fun missedOn(day: Int) = day in missed || items.any { it.day <= day && day < today }

    /** Whether [item] is due on [day], if everything is done when it is due. */
    fun isDue(item: Item, day: Int): Boolean {
        val first = maxOf(item.day, today)
        return day >= first && (day - first) % item.every == 0
    }

    fun format(day: Int, skeleton: String): String {
        val locale = texts.resources.configuration.locales[0]
        return SimpleDateFormat(DateFormat.getBestDateTimePattern(locale, skeleton), locale)
            .apply { timeZone = TimeZone.getTimeZone("UTC") }
            .format(Date(day * DAY))
    }

    /** A weekday within the coming week, otherwise a date. */
    fun dayName(day: Int) = format(day, if (day - today < 7) "EEEE" else "dMMM")

    companion object {
        fun load(context: Context): CareData {
            val saved = HomeWidgetPlugin.getData(context)
            val done = saved.getString("widget_done", null) ?: ""
            return try {
                CareData(context, JSONObject(saved.getString("care_data", null) ?: "{}"), done)
            } catch (e: Exception) {
                android.util.Log.e("CareData", "The saved widget data cannot be read", e)
                CareData(context, JSONObject(), "")
            }
        }

        /** The app calls Kurdish "ku", but its texts are Sorani, "ckb". */
        fun textsIn(context: Context, language: String): Context {
            if (language.isEmpty()) return context
            val config = Configuration(context.resources.configuration)
            config.setLocale(Locale(if (language == "ku") "ckb" else language))
            return context.createConfigurationContext(config)
        }
    }
}

private fun JSONArray?.objects(): List<JSONObject> =
    if (this == null) emptyList() else (0 until length()).map { getJSONObject(it) }
