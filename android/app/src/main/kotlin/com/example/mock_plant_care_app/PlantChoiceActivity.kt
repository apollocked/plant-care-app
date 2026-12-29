package com.apollo.plant_care

import android.app.Activity
import android.app.AlertDialog
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle
import es.antonborri.home_widget.HomeWidgetPlugin

/** Asks which plant a "One plant" widget is about. */
class PlantChoiceActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val id = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        val result = Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
        setResult(RESULT_CANCELED, result)
        val data = CareData.load(this)
        if (data.plants.isEmpty()) {
            // Nothing to choose yet: the widget itself says what to do.
            setResult(RESULT_OK, result)
            finish()
            return
        }
        AlertDialog.Builder(
            this,
            if (data.dark) android.R.style.Theme_DeviceDefault_Dialog_Alert
            else android.R.style.Theme_DeviceDefault_Light_Dialog_Alert,
        )
            .setTitle(data.texts.getString(R.string.w_choose))
            .setItems(data.plants.map { it.name }.toTypedArray()) { _, index ->
                HomeWidgetPlugin.getData(this).edit()
                    .putString(PlantWidget.key(id), data.plants[index].id).commit()
                CareWidget.updateAll(this)
                setResult(RESULT_OK, result)
            }
            .setOnDismissListener { finish() }
            .show()
    }
}
