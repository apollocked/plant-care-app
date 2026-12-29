package com.apollo.plant_care

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Shader
import android.media.ExifInterface

/**
 * The photo in [file], cropped to [width] x [height] dp with round corners, or
 * null if it cannot be read. Kept small: Android limits a widget's pictures.
 */
fun photoBitmap(file: String, width: Int, height: Int, radius: Int): Bitmap? = try {
    val scale = 480f / maxOf(width, height)
    val w = (width * scale).toInt()
    val h = (height * scale).toInt()
    val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(file, options)
    options.inJustDecodeBounds = false
    options.inSampleSize = 1
    while (minOf(options.outWidth, options.outHeight) / (options.inSampleSize * 2) >= 480) {
        options.inSampleSize *= 2
    }
    val photo = BitmapFactory.decodeFile(file, options)!!
    // Cameras often store a photo sideways, with a note on how to turn it.
    val turn = when (
        ExifInterface(file).getAttributeInt(ExifInterface.TAG_ORIENTATION, 1)
    ) {
        ExifInterface.ORIENTATION_ROTATE_90 -> 90
        ExifInterface.ORIENTATION_ROTATE_180 -> 180
        ExifInterface.ORIENTATION_ROTATE_270 -> 270
        else -> 0
    }
    val (pw, ph) = if (turn % 180 == 0) photo.width to photo.height else photo.height to photo.width
    val fill = maxOf(w.toFloat() / pw, h.toFloat() / ph)
    val matrix = Matrix().apply {
        postTranslate(-photo.width / 2f, -photo.height / 2f)
        postRotate(turn.toFloat())
        postScale(fill, fill)
        postTranslate(w / 2f, h / 2f)
    }
    val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG).apply {
        shader = BitmapShader(photo, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
            .apply { setLocalMatrix(matrix) }
    }
    Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888).also {
        Canvas(it).drawRoundRect(0f, 0f, w.toFloat(), h.toFloat(), radius * scale, radius * scale, paint)
    }
} catch (e: Exception) {
    null
}
