#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/CommunityPhotos.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import android.net.Uri
import kotlinx.coroutines.*
import org.json.*
import java.io.File
import java.net.HttpURLConnection
import java.net.URL

data class CommunityPhoto(
    val id: String,
    val title: String,
    val author: String,
    val category: PhotoCategory,
    val source: String, // https:// URL or local file path
    val isRemote: Boolean,
)

object CommunityRepo {
    private const val DIR_API = "https://api.github.com/repos/freefiremax57757-cell/Narshingpur-heritagee/contents/community_photos"
    private const val MANIFEST_RAW = "https://raw.githubusercontent.com/freefiremax57757-cell/Narshingpur-heritagee/main/community_photos.json"
    // Optional: Add a free Cloudflare Worker / Supabase URL here later for instant auto-uploads
    const val UPLOAD_WEBHOOK_URL = ""

    fun loadLocal(context: Context): List<CommunityPhoto> = runCatching {
        val f = File(context.filesDir, "uploads/local_uploads.json")
        if (!f.exists()) return emptyList()
        val arr = JSONArray(f.readText())
        List(arr.length()) { i ->
            val o = arr.getJSONObject(i)
            val cat = PhotoCategory.entries.firstOrNull { it.name == o.optString("category") } ?: PhotoCategory.LOCATIONS
            CommunityPhoto(o.getString("id"), o.getString("title"), o.optString("author", "@Community"), cat, o.getString("path"), false)
        }.filter { File(it.source).exists() }
    }.getOrDefault(emptyList())

    fun saveLocal(context: Context, uri: Uri, title: String, author: String, category: PhotoCategory): CommunityPhoto? = runCatching {
        val dir = File(context.filesDir, "uploads").apply { mkdirs() }
        val id = "local_${System.currentTimeMillis()}"
        val dest = File(dir, "$id.jpg")
        context.contentResolver.openInputStream(uri)?.use { inp -> dest.outputStream().use { out -> inp.copyTo(out) } } ?: return null
        val item = CommunityPhoto(id, title.ifBlank { "Community Photo" }, author.ifBlank { "@Community" }, category, dest.absolutePath, false)
        val meta = File(dir, "local_uploads.json")
        val arr = if (meta.exists()) JSONArray(meta.readText()) else JSONArray()
        arr.put(JSONObject().put("id", item.id).put("title", item.title).put("author", item.author).put("category", category.name).put("path", item.source))
        meta.writeText(arr.toString())
        item
    }.getOrNull()

    suspend fun fetchRemote(): List<CommunityPhoto> = withContext(Dispatchers.IO) {
        val list = mutableListOf<CommunityPhoto>()
        runCatching {
            val c = (URL(MANIFEST_RAW).openConnection() as HttpURLConnection).apply { connectTimeout = 5000; readTimeout = 5000 }
            if (c.responseCode == 200) {
                val arr = JSONArray(c.inputStream.bufferedReader().use { it.readText() })
                for (i in 0 until arr.length()) {
                    val o = arr.getJSONObject(i)
                    val cat = PhotoCategory.entries.firstOrNull { it.name == o.optString("category") } ?: PhotoCategory.LOCATIONS
                    list += CommunityPhoto("rem_$i", o.optString("title", "Narshingpur Photo"), o.optString("author", "@Community"), cat, o.getString("url"), true)
                }
            }
        }
        runCatching {
            val c = (URL(DIR_API).openConnection() as HttpURLConnection).apply { connectTimeout = 5000; readTimeout = 5000; setRequestProperty("User-Agent", "NarshingpurHeritage") }
            if (c.responseCode == 200) {
                val arr = JSONArray(c.inputStream.bufferedReader().use { it.readText() })
                for (i in 0 until arr.length()) {
                    val o = arr.getJSONObject(i); val name = o.optString("name"); val dl = o.optString("download_url")
                    if (dl.isNotBlank() && list.none { it.source == dl } && listOf(".jpg", ".jpeg", ".png", ".webp").any { name.endsWith(it, true) }) {
                        val cleanTitle = name.substringBeforeLast('.').replace('_', ' ').replaceFirstChar { it.uppercase() }
                        list += CommunityPhoto("gh_${o.optString("sha").take(8)}", cleanTitle, "Community Archive", PhotoCategory.LOCATIONS, dl, true)
                    }
                }
            }
        }
        list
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
    suspend fun toggleBookmark(id: String) { val d = db.bookmarkDao(); if (d.count(id) > 0) d.delete(id) else d.insert(BookmarkEntity(id)) }
    fun search(query: String, lang: Lang): List<SearchHit> {
        val q = query.trim().lowercase(); if (q.isEmpty()) return emptyList()
        val a = Content.articles.filter { art -> (listOf(art.title, art.intro) + art.sections.flatMap { listOf(it.heading, it.body) }).any { q in it.searchable() } }.map { SearchHit("article/${it.id}", it.title[lang], it.intro[lang].take(120)) }
        val p = Content.places.filter { q in it.name.searchable() || q in it.description.searchable() }.map { SearchHit("place/${it.id}", it.name[lang], it.description[lang].take(120)) }
        return a + p
    }
}
EOF

cat > "$PKG/ui/AppViewModel.kt" <<'EOF'
package com.narshingpur.heritage.ui
import android.net.Uri
import androidx.lifecycle.*
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.SoundFx
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

enum class UpdateStatus { IDLE, CHECKING, AVAILABLE, UP_TO_DATE, ERROR }
data class UiState(val loaded: Boolean = false, val language: Lang = Lang.ODIA, val themeMode: ThemeMode = ThemeMode.SYSTEM, val accentTheme: AccentTheme = AccentTheme.GOLD, val glassMode: Boolean = true, val soundEnabled: Boolean = true, val autoAmbient: Boolean = true)

class AppViewModel(private val repo: HeritageRepository) : ViewModel() {
    val currentVersion = repo.currentVersion
    private val visual = combine(repo.prefs.accentTheme, repo.prefs.glassMode, repo.prefs.autoAmbient) { a, g, aa -> Triple(a, g, aa) }
    val uiState = combine(repo.prefs.language, repo.prefs.themeMode, visual, repo.prefs.soundEnabled) { l, t, (a, g, aa), s ->
        SoundFx.enabled = s; UiState(true, l, t, a, g, s, aa)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), UiState())
    val bookmarks = repo.bookmarkIds.map { it.toSet() }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptySet())
    private val _updateStatus = MutableStateFlow(UpdateStatus.IDLE); val updateStatus = _updateStatus.asStateFlow()
    private val _updateInfo = MutableStateFlow<UpdateInfo?>(null); val updateInfo = _updateInfo.asStateFlow()
    private val _showUpdateDialog = MutableStateFlow(false); val showUpdateDialog = _showUpdateDialog.asStateFlow()
    private val _community = MutableStateFlow<List<CommunityPhoto>>(repo.loadLocalUploads()); val communityPhotos = _community.asStateFlow()

    init { checkForUpdates(silent = true); refreshCommunity() }

    fun refreshCommunity() {
        viewModelScope.launch {
            val local = repo.loadLocalUploads()
            val remote = repo.fetchRemoteCommunity()
            _community.value = local + remote
        }
    }
    fun saveUpload(uri: Uri, title: String, author: String, cat: PhotoCategory): CommunityPhoto? {
        val added = repo.saveLocalUpload(uri, title, author, cat)
        if (added != null) { SoundFx.chime(); _community.value = listOf(added) + _community.value }
        return added
    }
    fun checkForUpdates(silent: Boolean = false) {
        viewModelScope.launch {
            if (!silent) _updateStatus.value = UpdateStatus.CHECKING
            repo.checkForUpdate().onSuccess { info ->
                if (info != null) { _updateInfo.value = info; _updateStatus.value = UpdateStatus.AVAILABLE; _showUpdateDialog.value = true; SoundFx.chime() }
                else if (!silent) _updateStatus.value = UpdateStatus.UP_TO_DATE
            }.onFailure { if (!silent) _updateStatus.value = UpdateStatus.ERROR }
        }
    }
    fun dismissUpdateDialog() { SoundFx.tap(); _showUpdateDialog.value = false }
    fun openUpdateDialog() { if (_updateInfo.value != null) { SoundFx.tap(); _showUpdateDialog.value = true } }
    fun setLanguage(l: Lang) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setLanguage(l) } }
    fun setThemeMode(m: ThemeMode) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setThemeMode(m) } }
    fun setAccentTheme(a: AccentTheme) { SoundFx.chime(); viewModelScope.launch { repo.prefs.setAccentTheme(a) } }
    fun setGlassMode(g: Boolean) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setGlassMode(g) } }
    fun setSoundEnabled(s: Boolean) { SoundFx.enabled = s; if (s) SoundFx.chime(); viewModelScope.launch { repo.prefs.setSoundEnabled(s) } }
    fun setAutoAmbient(a: Boolean) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setAutoAmbient(a) } }
    fun toggleBookmark(id: String) { SoundFx.chime(); viewModelScope.launch { repo.toggleBookmark(id) } }
    fun search(q: String, l: Lang) = repo.search(q, l)
}
class AppViewModelFactory(private val repo: HeritageRepository) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST") override fun <T : ViewModel> create(modelClass: Class<T>): T = AppViewModel(repo) as T
}
EOF
