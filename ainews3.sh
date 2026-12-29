#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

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
    val geminiKey = repo.prefs.geminiKey.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), "")
    val bookmarks = repo.bookmarkIds.map { it.toSet() }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptySet())
    private val _updateStatus = MutableStateFlow(UpdateStatus.IDLE); val updateStatus = _updateStatus.asStateFlow()
    private val _updateInfo = MutableStateFlow<UpdateInfo?>(null); val updateInfo = _updateInfo.asStateFlow()
    private val _showUpdateDialog = MutableStateFlow(false); val showUpdateDialog = _showUpdateDialog.asStateFlow()
    private val _community = MutableStateFlow(repo.loadLocalUploads()); val communityPhotos = _community.asStateFlow()
    private val _news = MutableStateFlow(repo.loadLocalNews()); val newsPosts = _news.asStateFlow()
    private val _newsLoading = MutableStateFlow(false); val newsLoading = _newsLoading.asStateFlow()

    init { checkForUpdates(silent = true); refreshCommunity(); refreshNews() }

    fun refreshNews() { viewModelScope.launch { _newsLoading.value = true; _news.value = repo.fetchNews(); _newsLoading.value = false } }
    suspend fun aiCaption(uri: Uri, lang: Lang): AiDraft = repo.draftAiCaption(uri, lang, geminiKey.value, _news.value)
    fun publishNewsPost(uri: Uri, title: String, summary: String, author: String): NewsPost? {
        val post = repo.saveLocalNews(uri, title, summary, author)
        if (post != null) { SoundFx.chime(); _news.value = listOf(post) + _news.value }
        return post
    }
    fun refreshCommunity() { viewModelScope.launch { _community.value = repo.loadLocalUploads() + repo.fetchRemoteCommunity() } }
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
    fun setGeminiKey(k: String) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setGeminiKey(k) } }
    fun toggleBookmark(id: String) { SoundFx.chime(); viewModelScope.launch { repo.toggleBookmark(id) } }
    fun search(q: String, l: Lang) = repo.search(q, l)
}
class AppViewModelFactory(private val repo: HeritageRepository) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST") override fun <T : ViewModel> create(modelClass: Class<T>): T = AppViewModel(repo) as T
}
EOF

cat > "$PKG/ui/screens/NewsScreen.kt" <<'EOF'
package com.narshingpur.heritage.ui.screens
import android.content.Intent
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.core.content.FileProvider
import coil.compose.AsyncImage
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.*
import com.narshingpur.heritage.ui.theme.AmbientController
import kotlinx.coroutines.launch
import java.io.File

@Composable
fun NewsScreen(lang: Lang, posts: List<NewsPost>, loading: Boolean, onRefresh: () -> Unit, onOpenAiPost: () -> Unit) {
    val context = LocalContext.current
    Box(Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize()) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 10.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text(L("ନରସିଂହପୁର ତାଜା ଖବର", "नरसिंहपुर ताज़ा समाचार", "Narshingpur Latest News", "Latest News")[lang], style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary)
                IconButton({ SoundFx.tap(); onRefresh() }) { Icon(Icons.Filled.Refresh, "Refresh") }
            }
            if (loading && posts.isEmpty()) LoadingBox()
            else if (posts.isEmpty()) Box(Modifier.fillMaxSize().padding(24.dp), contentAlignment = Alignment.Center) { Text(L("ଅଫଲାଇନ୍ ଅଛନ୍ତି କିମ୍ବା ଏବେ ଖବର ନାହିଁ।", "ऑफ़लाइन हैं या अभी कोई समाचार नहीं।", "Offline ya koi news nahi mila.", "Connect to internet for live news.")[lang]) }
            else LazyColumn(contentPadding = PaddingValues(start = 16.dp, end = 16.dp, bottom = 92.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                items(posts, key = { it.id }) { p ->
                    LiquidGlassSurface(Modifier.fillMaxWidth(), onClick = {
                        if (p.imageUrl != null) AmbientController.updateFromSource(p.imageUrl)
                        if (p.url.isNotBlank()) runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(p.url))) }
                    }) {
                        p.imageUrl?.let { img -> AsyncImage(if (img.startsWith("http")) img else File(img), p.title, Modifier.fillMaxWidth().height(180.dp), contentScale = ContentScale.Crop) }
                        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text("${p.source} • ${p.date}", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.primary)
                            Text(p.title, style = MaterialTheme.typography.titleMedium)
                            if (p.summary.isNotBlank()) Text(p.summary, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                }
            }
        }
        FloatingActionButton(onClick = { SoundFx.tap(); onOpenAiPost() }, modifier = Modifier.align(Alignment.BottomEnd).padding(18.dp), containerColor = MaterialTheme.colorScheme.primary) {
            Icon(Icons.Filled.Add, "AI Post", tint = MaterialTheme.colorScheme.onPrimary)
        }
    }
}

@Composable
fun AiNewsUploadScreen(lang: Lang, onDraftAi: suspend (Uri) -> AiDraft, onPublish: (Uri, String, String, String) -> NewsPost?, onDone: () -> Unit) {
    val context = LocalContext.current; val scope = rememberCoroutineScope()
    var uri by remember { mutableStateOf<Uri?>(null) }; var title by remember { mutableStateOf("") }
    var summary by remember { mutableStateOf("") }; var author by remember { mutableStateOf("@") }
    var aiNote by remember { mutableStateOf("") }; var busy by remember { mutableStateOf(false) }; var saved by remember { mutableStateOf<NewsPost?>(null) }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { u -> uri = u; saved = null }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        LiquidGlassSurface(Modifier.fillMaxWidth()) {
            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text(L("AI ଫଟୋ ଓ ଖବର ପୋଷ୍ଟ", "AI फ़ोटो और न्यूज़ पोस्ट", "AI Photo & News Post", "AI Photo & News")[lang], style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary)
                Button({ SoundFx.tap(); picker.launch("image/*") }, Modifier.fillMaxWidth()) { Text(L("ଫଟୋ ବାଛନ୍ତୁ", "फ़ोटो चुनें", "Photo Chunein", "Pick Picture")[lang]) }
                uri?.let { u ->
                    AsyncImage(u, null, Modifier.fillMaxWidth().height(190.dp).clip(RoundedCornerShape(14.dp)), contentScale = ContentScale.Crop)
                    OutlinedButton(onClick = {
                        busy = true; SoundFx.tap()
                        scope.launch { val d = onDraftAi(u); title = d.title; summary = d.summary; aiNote = d.note; busy = false; SoundFx.chime() }
                    }, enabled = !busy, modifier = Modifier.fillMaxWidth()) {
                        Text(if (busy) "..." else L("✨ AI କ୍ୟାପସନ୍ ଲେଖନ୍ତୁ", "✨ AI कैप्शन लिखें", "✨ AI Caption Banayein", "✨ AI Write Caption")[lang])
                    }
                }
                if (aiNote.isNotBlank()) Text(aiNote, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.primary)
                OutlinedTextField(title, { title = it }, label = { Text(L("ଶିରୋନାମା", "शीर्षक", "Headline", "Headline")[lang]) }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(summary, { summary = it }, label = { Text(L("ବିବରଣୀ", "विवरण", "News Details", "Details")[lang]) }, modifier = Modifier.fillMaxWidth(), minLines = 3)
                OutlinedTextField(author, { author = it }, label = { Text("@Handle") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                Button({ uri?.let { saved = onPublish(it, title, summary, author) } }, enabled = uri != null && title.isNotBlank(), modifier = Modifier.fillMaxWidth()) {
                    Text(L("ଖବର ଫିଡ୍ ରେ ସେଭ୍ କରନ୍ତୁ", "न्यूज़ फ़ीड में जोड़ें", "Save to News Feed", "Save to Feed")[lang])
                }
                saved?.let { post ->
                    OutlinedButton(onClick = {
                        SoundFx.chime()
                        runCatching {
                            val imgUri = FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", File(post.imageUrl!!))
                            val i = Intent(Intent.ACTION_SEND).apply { type = "image/*"; putExtra(Intent.EXTRA_STREAM, imgUri); putExtra(Intent.EXTRA_TEXT, "Narasinghpur News\n${post.title}\n${post.summary}\nBy: ${post.source}"); addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION) }
                            context.startActivity(Intent.createChooser(i, "Share News"))
                        }
                    }, modifier = Modifier.fillMaxWidth()) { Text(L("ସମସ୍ତଙ୍କ ପାଇଁ ସେୟାର୍ କରନ୍ତୁ", "सभी के लिए साझा करें", "Submit for Everyone (Share)", "Share for Everyone")[lang]) }
                    TextButton(onDone, Modifier.align(Alignment.End)) { Text(UI.close[lang]) }
                }
            }
        }
    }
}
EOF
