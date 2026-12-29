package com.apollo.plant_care

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Android brings the app back with its last intent. A widget tap from
        // before must not open its page again.
        if (savedInstanceState != null) intent = Intent(this, MainActivity::class.java)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        // For a widget tap that arrives while Flutter is still starting.
        setIntent(intent)
        super.onNewIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.apollo.plant_care/widget",
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "widgets" -> {
                        val texts = CareData.textsIn(this@MainActivity, call.arguments as String)
                        result.success(
                            CareWidget.all.map { (widget, label, description) ->
                                mapOf(
                                    "name" to widget.simpleName,
                                    "label" to texts.getString(label),
                                    "description" to texts.getString(description),
                                )
                            },
                        )
                    }
                    "addWidgetToHomeScreen" -> result.success(addWidgetToHomeScreen(call.arguments as String))
                    "widgetDoneApplied" -> {
                        CareReceiver.forget(this@MainActivity, call.arguments as String)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel = null
        onWidgetAdded = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * True only when the launcher is now asking the user where to put the
     * widget. The user can still say no, so this is not "widget created".
     */
    private fun addWidgetToHomeScreen(name: String): Boolean {
        // Apps can ask to pin a widget from Android 8, and not on every launcher.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            val widget = CareWidget.all.first { it.first.simpleName == name }.first
            val manager = AppWidgetManager.getInstance(this)
            onWidgetAdded = { id ->
                if (widget == PlantWidget::class.java) {
                    val choice = Intent(this, PlantChoiceActivity::class.java)
                        .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                    startActivityForResult(choice, CHOICE)
                } else {
                    moveTaskToBack(true)
                }
            }
            manager.isRequestPinAppWidgetSupported && manager.requestPinAppWidget(
                ComponentName(this, widget),
                null,
                CareReceiver.added(this),
            )
        } catch (e: Exception) {
            android.util.Log.e("WidgetInstall", "Error: ${e.message}")
            false
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == CHOICE) moveTaskToBack(true)
    }

    companion object {
        private const val CHOICE = 7301

        /**
         * Shows the home screen once a widget is on it. Not only to let the user
         * see it: the Pixel launcher crashes and loses the new widgets when
         * several wait for it and need more than one new page.
         */
        var onWidgetAdded: ((Int) -> Unit)? = null
            private set

        /** Set while the app's own Flutter engine is running. */
        var channel: MethodChannel? = null
            private set
    }
}
