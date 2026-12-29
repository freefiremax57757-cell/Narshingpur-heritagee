#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/AiAssistant.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import android.graphics.*
import android.net.Uri
import android.util.Base64
import kotlinx.coroutines.*
import org.json.*
import java.io.ByteArrayOutputStream
import java.net.*

data class AiDraft(val title: String, val summary: String, val usedCloudAi: Boolean, val note: String)

object AiAssistant {
    suspend fun draftCaption(context: Context, uri: Uri, lang: Lang, geminiKey: String, news: List<NewsPost>): AiDraft = withContext(Dispatchers.IO) {
        if (geminiKey.isNotBlank()) {
            val cloud = runCatching { callGemini(context, uri, lang, geminiKey, news) }.getOrNull()
            if (cloud != null) return@withContext cloud
        }
        offlineSmartDraft(context, uri, lang, news)
    }

    private fun offlineSmartDraft(context: Context, uri: Uri, lang: Lang, news: List<NewsPost>): AiDraft {
        val topNews = news.firstOrNull { !it.isCommunity }?.title
        val isGreen = runCatching {
            val opts = BitmapFactory.Options().apply { inSampleSize = 16 }
            val bmp = context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, opts) } ?: return@runCatching false
            var g = 0; var tot = 0
            for (y in 0 until bmp.height step 2) for (x in 0 until bmp.width step 2) {
                val p = bmp.getPixel(x, y); tot++
                if (Color.green(p) > Color.red(p) + 12 && Color.green(p) > Color.blue(p) + 10) g++
            }
            bmp.recycle(); tot > 0 && g.toFloat() / tot > 0.28f
        }.getOrDefault(false)

        val title = if (isGreen) L("ନରସିଂହପୁର ପ୍ରକୃତି ଓ ସବୁଜ ଦୃଶ୍ୟ", "नरसिंहपुर प्रकृति एवं हरियाली", "Narasinghpur Nature & Hills", "Narasinghpur Nature Update")[lang]
        else L("ନରସିଂହପୁର ଓ କଟକ ଆଞ୍ଚଳିକ ଦୃଶ୍ୟ", "नरसिंहपुर एवं कटक क्षेत्रीय अपडेट", "Narasinghpur Cuttack Update", "Narasinghpur Cuttack Update")[lang]

        val base = L("ନରସିଂହପୁର (କଟକ, ଓଡ଼ିଶା) ରୁ ସାମ୍ପ୍ରତିକ ଫଟୋ ଅପଡେଟ୍।", "नरसिंहपुर (कटक, ओडिशा) से ताज़ा फ़ोटो अपडेट।", "Narasinghpur (Cuttack, Odisha) se taza photo update.", "Photo update from Narasinghpur, Cuttack, Odisha.")[lang]
        val extra = if (topNews != null) "\n\n📰 $topNews" else ""
        val hint = L("ସ୍ମାର୍ଟ ଅଫଲାଇନ୍ AI (ରିଅଲ୍ Gemini AI ପାଇଁ More ରେ Key ଦିଅନ୍ତୁ)", "स्मार्ट ऑफ़लाइन AI (रियल AI हेतु More में Key जोड़ें)", "Smart Offline AI (Gemini Key More mein add kar sakte hain)", "Smart Offline Assistant")[lang]
        return AiDraft(title, base + extra, false, hint)
    }

    private fun callGemini(context: Context, uri: Uri, lang: Lang, key: String, news: List<NewsPost>): AiDraft? {
        val raw = context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it) } ?: return null
        val scale = minOf(768f / maxOf(raw.width, raw.height), 1f)
        val bmp = if (scale < 1f) Bitmap.createScaledBitmap(raw, (raw.width * scale).toInt(), (raw.height * scale).toInt(), true) else raw
        val baos = ByteArrayOutputStream(); bmp.compress(Bitmap.CompressFormat.JPEG, 75, baos)
        val b64 = Base64.encodeToString(baos.toByteArray(), Base64.NO_WRAP)
        if (bmp !== raw) bmp.recycle(); raw.recycle()

        val headlines = news.take(3).joinToString(" | ") { it.title }
        val langName = when (lang) { Lang.ODIA -> "Odia (ଓଡ଼ିଆ)"; Lang.HINDI -> "Hindi (हिन्दी)"; Lang.HINGLISH -> "Hinglish" }
        val prompt = "Look strictly at this photo from Narasinghpur, Cuttack, Odisha. Write ONLY 2 lines in $langName without inventing unverified facts. Format:\nTITLE: <short headline>\nSUMMARY: <2 sentence description; mention one of these real local headlines ONLY if relevant: $headlines>"
        val body = JSONObject().put("contents", JSONArray().put(JSONObject().put("parts", JSONArray().put(JSONObject().put("inline_data", JSONObject().put("mime_type", "image/jpeg").put("data", b64))).put(JSONObject().put("text", prompt)))))
        val conn = (URL("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent").openConnection() as HttpURLConnection).apply {
            requestMethod = "POST"; connectTimeout = 10000; readTimeout = 15000; doOutput = true
            setRequestProperty("Content-Type", "application/json"); setRequestProperty("x-goog-api-key", key)
            outputStream.use { it.write(body.toString().toByteArray()) }
        }
        if (conn.responseCode != 200) return null
        val txt = JSONObject(conn.inputStream.bufferedReader().use { it.readText() }).optJSONArray("candidates")?.optJSONObject(0)?.optJSONObject("content")?.optJSONArray("parts")?.optJSONObject(0)?.optString("text").orEmpty()
        if (txt.isBlank()) return null
        val t = txt.lines().firstOrNull { it.startsWith("TITLE:", true) }?.substringAfter(":")?.trim() ?: "Narasinghpur Update"
        val s = txt.lines().firstOrNull { it.startsWith("SUMMARY:", true) }?.substringAfter(":")?.trim() ?: txt.trim()
        return AiDraft(t, s, true, "✨ Gemini Vision AI")
    }
}
EOF

cat > "$PKG/data/HeritageRepository.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import android.net.Uri
import androidx.room.Room
import com.narshingpur.heritage.data.db.*
import kotlinx.coroutines.flow.Flow

data class SearchHit(val route: String, val title: String, val snippet: String)

class HeritageRepository(private val context: Context) {
    private val db = Room.databaseBuilder(context, HeritageDatabase::class.java, "heritage.db").build()
    val prefs = AppPreferences(context)
    val currentVersion: String = AppUpdater.currentVersionName(context)
    val bookmarkIds: Flow<List<String>> = db.bookmarkDao().observeIds()
    suspend fun checkForUpdate() = AppUpdater.checkLatest(currentVersion)
    fun loadLocalUploads() = CommunityRepo.loadLocal(context)
    fun saveLocalUpload(uri: Uri, title: String, author: String, cat: PhotoCategory) = CommunityRepo.saveLocal(context, uri, title, author, cat)
    suspend fun fetchRemoteCommunity() = CommunityRepo.fetchRemote()
    fun loadLocalNews() = NewsEngine.loadLocal(context)
    fun saveLocalNews(uri: Uri, title: String, summary: String, author: String) = NewsEngine.saveLocal(context, uri, title, summary, author)
    suspend fun fetchNews() = NewsEngine.fetchAll(context)
    suspend fun draftAiCaption(uri: Uri, lang: Lang, key: String, news: List<NewsPost>) = AiAssistant.draftCaption(context, uri, lang, key, news)
    suspend fun toggleBookmark(id: String) { val d = db.bookmarkDao(); if (d.count(id) > 0) d.delete(id) else d.insert(BookmarkEntity(id)) }
    fun search(query: String, lang: Lang): List<SearchHit> {
        val q = query.trim().lowercase(); if (q.isEmpty()) return emptyList()
        val a = Content.articles.filter { art -> (listOf(art.title, art.intro) + art.sections.flatMap { listOf(it.heading, it.body) }).any { q in it.searchable() } }.map { SearchHit("article/${it.id}", it.title[lang], it.intro[lang].take(120)) }
        val p = Content.places.filter { q in it.name.searchable() || q in it.description.searchable() }.map { SearchHit("place/${it.id}", it.name[lang], it.description[lang].take(120)) }
        return a + p
    }
}
EOF
