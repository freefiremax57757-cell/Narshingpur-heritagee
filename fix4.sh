#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application android:name=".HeritageApplication" android:allowBackup="true"
        android:icon="@mipmap/ic_launcher" android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round" android:supportsRtl="true"
        android:theme="@style/Theme.Heritage.Splash">
        <activity android:name=".MainActivity" android:exported="true" android:theme="@style/Theme.Heritage.Splash">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > "$PKG/data/AppUpdater.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

data class UpdateInfo(val latestVersion: String, val notes: String, val downloadUrl: String)

object AppUpdater {
    private const val API = "https://api.github.com/repos/freefiremax57757-cell/Narshingpur-heritagee/releases/latest"
    fun currentVersionName(context: Context): String = runCatching { context.packageManager.getPackageInfo(context.packageName, 0).versionName }.getOrNull() ?: "1.1.0"
    suspend fun checkLatest(currentVersion: String): Result<UpdateInfo?> = withContext(Dispatchers.IO) {
        runCatching {
            val conn = (URL(API).openConnection() as HttpURLConnection).apply {
                connectTimeout = 5000; readTimeout = 5000
                setRequestProperty("Accept", "application/vnd.github+json")
                setRequestProperty("User-Agent", "NarshingpurHeritageAndroid")
            }
            if (conn.responseCode != 200) error("HTTP ${conn.responseCode}")
            val json = JSONObject(conn.inputStream.bufferedReader().use { it.readText() })
            val tag = json.optString("tag_name").trim()
            if (tag.isBlank() || !isNewer(tag, currentVersion)) return@runCatching null
            val assets = json.optJSONArray("assets"); var apkUrl = json.optString("html_url")
            if (assets != null) for (i in 0 until assets.length()) { val u = assets.getJSONObject(i).optString("browser_download_url"); if (u.endsWith(".apk", true)) { apkUrl = u; break } }
            UpdateInfo(tag, json.optString("body").take(300), apkUrl)
        }
    }
    private fun isNewer(remote: String, local: String): Boolean {
        val r = remote.trimStart('v', 'V').split('.').mapNotNull { it.takeWhile(Char::isDigit).toIntOrNull() }
        val l = local.trimStart('v', 'V').split('.').mapNotNull { it.takeWhile(Char::isDigit).toIntOrNull() }
        for (i in 0 until maxOf(r.size, l.size)) { val rv = r.getOrElse(i) { 0 }; val lv = l.getOrElse(i) { 0 }; if (rv != lv) return rv > lv }
        return false
    }
}
EOF

cat > "$PKG/data/HeritageRepository.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import androidx.room.Room
import com.narshingpur.heritage.data.db.*
import kotlinx.coroutines.flow.Flow

data class SearchHit(val route: String, val title: String, val snippet: String)

class HeritageRepository(context: Context) {
    private val db = Room.databaseBuilder(context, HeritageDatabase::class.java, "heritage.db").build()
    val prefs = AppPreferences(context)
    val currentVersion: String = AppUpdater.currentVersionName(context)
    val bookmarkIds: Flow<List<String>> = db.bookmarkDao().observeIds()
    suspend fun checkForUpdate() = AppUpdater.checkLatest(currentVersion)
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
import androidx.lifecycle.*
import com.narshingpur.heritage.data.*
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

enum class UpdateStatus { IDLE, CHECKING, AVAILABLE, UP_TO_DATE, ERROR }
data class UiState(val loaded: Boolean = false, val language: Lang = Lang.ODIA, val themeMode: ThemeMode = ThemeMode.SYSTEM)

class AppViewModel(private val repo: HeritageRepository) : ViewModel() {
    val currentVersion = repo.currentVersion
    val uiState = combine(repo.prefs.language, repo.prefs.themeMode) { l, t -> UiState(true, l, t) }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), UiState())
    val bookmarks = repo.bookmarkIds.map { it.toSet() }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptySet())
    private val _updateStatus = MutableStateFlow(UpdateStatus.IDLE); val updateStatus = _updateStatus.asStateFlow()
    private val _updateInfo = MutableStateFlow<UpdateInfo?>(null); val updateInfo = _updateInfo.asStateFlow()
    private val _showUpdateDialog = MutableStateFlow(false); val showUpdateDialog = _showUpdateDialog.asStateFlow()
    init { checkForUpdates(silent = true) }
    fun checkForUpdates(silent: Boolean = false) {
        viewModelScope.launch {
            if (!silent) _updateStatus.value = UpdateStatus.CHECKING
            repo.checkForUpdate().onSuccess { info ->
                if (info != null) { _updateInfo.value = info; _updateStatus.value = UpdateStatus.AVAILABLE; _showUpdateDialog.value = true }
                else if (!silent) _updateStatus.value = UpdateStatus.UP_TO_DATE
            }.onFailure { if (!silent) _updateStatus.value = UpdateStatus.ERROR }
        }
    }
    fun dismissUpdateDialog() { _showUpdateDialog.value = false }
    fun openUpdateDialog() { if (_updateInfo.value != null) _showUpdateDialog.value = true }
    fun setLanguage(l: Lang) { viewModelScope.launch { repo.prefs.setLanguage(l) } }
    fun setThemeMode(m: ThemeMode) { viewModelScope.launch { repo.prefs.setThemeMode(m) } }
    fun toggleBookmark(id: String) { viewModelScope.launch { repo.toggleBookmark(id) } }
    fun search(q: String, l: Lang) = repo.search(q, l)
}
class AppViewModelFactory(private val repo: HeritageRepository) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST") override fun <T : ViewModel> create(modelClass: Class<T>): T = AppViewModel(repo) as T
}
EOF
