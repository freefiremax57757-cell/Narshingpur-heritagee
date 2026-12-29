#!/usr/bin/env bash
set -euo pipefail
sed -i -E 's/versionCode = [0-9]+/versionCode = 5/; s/versionName = "[^"]+"/versionName = "1.4.0"/' app/build.gradle.kts
PKG="app/src/main/java/com/narshingpur/heritage/data"

cat > "$PKG/AppPreferences.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import androidx.datastore.preferences.core.*
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.map

private val Context.settingsStore by preferencesDataStore(name = "settings")
class AppPreferences(private val context: Context) {
    private val langK = stringPreferencesKey("language"); private val themeK = stringPreferencesKey("theme")
    private val accentK = stringPreferencesKey("accent_theme"); private val glassK = booleanPreferencesKey("glass_mode")
    private val soundK = booleanPreferencesKey("sound_enabled"); private val autoAmbK = booleanPreferencesKey("auto_ambient")
    private val geminiK = stringPreferencesKey("gemini_api_key")
    val language = context.settingsStore.data.map { Lang.fromCode(it[langK]) }
    val themeMode = context.settingsStore.data.map { ThemeMode.fromKey(it[themeK]) }
    val accentTheme = context.settingsStore.data.map { AccentTheme.fromKey(it[accentK]) }
    val glassMode = context.settingsStore.data.map { it[glassK] ?: true }
    val soundEnabled = context.settingsStore.data.map { it[soundK] ?: true }
    val autoAmbient = context.settingsStore.data.map { it[autoAmbK] ?: true }
    val geminiKey = context.settingsStore.data.map { it[geminiK].orEmpty() }
    suspend fun setLanguage(l: Lang) { context.settingsStore.edit { it[langK] = l.code } }
    suspend fun setThemeMode(m: ThemeMode) { context.settingsStore.edit { it[themeK] = m.key } }
    suspend fun setAccentTheme(a: AccentTheme) { context.settingsStore.edit { it[accentK] = a.key } }
    suspend fun setGlassMode(g: Boolean) { context.settingsStore.edit { it[glassK] = g } }
    suspend fun setSoundEnabled(s: Boolean) { context.settingsStore.edit { it[soundK] = s } }
    suspend fun setAutoAmbient(a: Boolean) { context.settingsStore.edit { it[autoAmbK] = a } }
    suspend fun setGeminiKey(k: String) { context.settingsStore.edit { it[geminiK] = k.trim() } }
}
EOF

cat > "$PKG/NewsEngine.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import android.net.Uri
import android.util.Xml
import kotlinx.coroutines.*
import org.json.*
import org.xmlpull.v1.XmlPullParser
import java.io.File
import java.net.*

data class NewsPost(val id: String, val title: String, val summary: String, val source: String, val date: String, val url: String, val imageUrl: String? = null, val isCommunity: Boolean = false)

object NewsEngine {
    private const val RSS_1 = "https://news.google.com/rss/search?q=Narasinghpur+Cuttack+Odisha&hl=en-IN&gl=IN&ceid=IN:en"
    private const val RSS_2 = "https://news.google.com/rss/search?q=Narsinghpur+Cuttack&hl=en-IN&gl=IN&ceid=IN:en"
    private const val COMM_NEWS = "https://raw.githubusercontent.com/freefiremax57757-cell/Narshingpur-heritagee/main/community_news.json"

    fun loadLocal(context: Context): List<NewsPost> = runCatching {
        val f = File(context.filesDir, "uploads/local_news.json"); if (!f.exists()) return emptyList()
        val arr = JSONArray(f.readText())
        List(arr.length()) { i ->
            val o = arr.getJSONObject(i)
            NewsPost(o.getString("id"), o.getString("title"), o.getString("summary"), o.optString("author", "@Community"), o.optString("date", "Today"), "", o.optString("imagePath").ifBlank { null }, true)
        }
    }.getOrDefault(emptyList())

    fun saveLocal(context: Context, uri: Uri, title: String, summary: String, author: String): NewsPost? = runCatching {
        val dir = File(context.filesDir, "uploads").apply { mkdirs() }
        val id = "news_${System.currentTimeMillis()}"; val dest = File(dir, "$id.jpg")
        context.contentResolver.openInputStream(uri)?.use { i -> dest.outputStream().use { o -> i.copyTo(o) } } ?: return null
        val post = NewsPost(id, title.trim(), summary.trim(), author.ifBlank { "@Community" }, "Just now", "", dest.absolutePath, true)
        val meta = File(dir, "local_news.json"); val arr = if (meta.exists()) JSONArray(meta.readText()) else JSONArray()
        arr.put(JSONObject().put("id", post.id).put("title", post.title).put("summary", post.summary).put("author", post.source).put("date", post.date).put("imagePath", dest.absolutePath))
        meta.writeText(arr.toString()); post
    }.getOrNull()

    suspend fun fetchAll(context: Context): List<NewsPost> = withContext(Dispatchers.IO) {
        val out = mutableListOf<NewsPost>()
        out += loadLocal(context)
        runCatching {
            val c = (URL(COMM_NEWS).openConnection() as HttpURLConnection).apply { connectTimeout = 5000; readTimeout = 5000 }
            if (c.responseCode == 200) {
                val arr = JSONArray(c.inputStream.bufferedReader().use { it.readText() })
                for (i in 0 until arr.length()) {
                    val o = arr.getJSONObject(i)
                    out += NewsPost("cn_$i", o.optString("title"), o.optString("summary"), o.optString("author", "@Community"), o.optString("date"), o.optString("url"), o.optString("imageUrl").ifBlank { null }, true)
                }
            }
        }
        val rss = fetchRss(RSS_1).ifEmpty { fetchRss(RSS_2) }
        out + rss
    }

    private fun fetchRss(urlStr: String): List<NewsPost> = runCatching {
        val c = (URL(urlStr).openConnection() as HttpURLConnection).apply { connectTimeout = 6000; readTimeout = 6000; setRequestProperty("User-Agent", "Mozilla/5.0") }
        if (c.responseCode != 200) return emptyList()
        val xml = c.inputStream.bufferedReader().use { it.readText() }
        val p = Xml.newPullParser(); p.setInput(xml.reader())
        val items = mutableListOf<NewsPost>(); var inItem = false; var tag = ""
        var t = ""; var l = ""; var d = ""; var s = ""
        while (p.eventType != XmlPullParser.END_DOCUMENT) {
            when (p.eventType) {
                XmlPullParser.START_TAG -> { tag = p.name.orEmpty(); if (tag == "item") { inItem = true; t = ""; l = ""; d = ""; s = "" } }
                XmlPullParser.TEXT -> if (inItem) {
                    val txt = p.text.orEmpty()
                    when (tag) { "title" -> t += txt; "link" -> l += txt; "pubDate" -> d += txt; "source" -> s += txt }
                }
                XmlPullParser.END_TAG -> if (p.name == "item" && inItem) {
                    val cleanTitle = t.replace(Regex("<[^>]*>"), "").trim()
                    val src = s.ifBlank { cleanTitle.substringAfterLast(" - ", "News") }
                    val headline = if (s.isNotBlank()) cleanTitle.removeSuffix(" - $s").trim() else cleanTitle
                    items += NewsPost("rss_${items.size}", headline, tagCategory(headline), src, d.take(16), l.trim())
                    inItem = false
                }
            }
            p.next()
        }
        items.take(20)
    }.getOrDefault(emptyList())

    private fun tagCategory(h: String): String {
        val lo = h.lowercase()
        return when {
            "temple" in lo || "yatra" in lo || "shiva" in lo || "pragala" in lo -> "Temples & Culture • Narasinghpur, Cuttack"
            "rain" in lo || "waterfall" in lo || "deojhar" in lo || "satakosia" in lo -> "Nature & Weather • Narasinghpur, Cuttack"
            "school" in lo || "road" in lo || "hospital" in lo || "police" in lo -> "Civic Update • Narasinghpur, Cuttack"
            else -> "Latest Regional News • Narasinghpur, Cuttack"
        }
    }
}
EOF
