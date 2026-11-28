package com.kurdi.translate

import android.util.Log
import org.json.JSONArray
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder

/**
 * ترجمەی بێ API بۆ کوردیی سۆرانی.
 * بەکاردێت لە خزمەتگوزاری ئازادی Google Translate (client=gtx) — بەبێ کلیل.
 * تەنیا لە دوواینەکێک (thread)ـی پاشەکەوتکراو بانگ بکرێت.
 */
object KurdishTranslator {
    private const val ENDPOINT = "https://translate.googleapis.com/translate_a/single"
    private const val TARGET = "ku" // کوردی

    fun translate(text: String, source: String = "auto"): String {
        if (text.isBlank()) return ""
        return try {
            val q = URLEncoder.encode(text, "UTF-8")
            val url = "$ENDPOINT?client=gtx&sl=$source&tl=$TARGET&dt=t&q=$q"
            val conn = URL(url).openConnection() as HttpURLConnection
            conn.requestMethod = "GET"
            conn.setRequestProperty("User-Agent", "Mozilla/5.0")
            conn.connectTimeout = 15000
            conn.readTimeout = 15000
            val body = conn.inputStream.bufferedReader().use { it.readText() }
            val json = JSONArray(body)
            val sentences = json.getJSONArray(0)
            val sb = StringBuilder()
            for (i in 0 until sentences.length()) {
                val seg = sentences.getJSONArray(i)
                if (seg.length() > 0 && !seg.isNull(0)) sb.append(seg.getString(0))
            }
            sb.toString()
        } catch (e: Exception) {
            Log.e("KurdishTranslator", "هەڵە لە ترجمە: ${e.message}")
            ""
        }
    }
}
