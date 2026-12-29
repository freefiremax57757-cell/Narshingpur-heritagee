#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/Language.kt" <<'EOF'
package com.narshingpur.heritage.data
enum class Lang(val code: String, val nativeName: String) {
    ODIA("or", "ଓଡ଼ିଆ"), HINDI("hi", "हिन्दी"), HINGLISH("hg", "Hinglish");
    companion object { fun fromCode(code: String?) = entries.firstOrNull { it.code == code } ?: ODIA }
}
enum class ThemeMode(val key: String) {
    SYSTEM("system"), DARK("dark"), LIGHT("light");
    companion object { fun fromKey(key: String?) = entries.firstOrNull { it.key == key } ?: SYSTEM }
}
enum class AccentTheme(val key: String, val label: L, val darkHex: Long, val lightHex: Long, val glowHex: Long) {
    GOLD("gold", L("ସୁନା", "स्वर्ण", "Gold", "Gold"), 0xFFC9A227L, 0xFF8A6A1FL, 0xFFFFD166L),
    EMERALD("emerald", L("ସବୁଜ", "पन्ना", "Emerald", "Emerald"), 0xFF34D399L, 0xFF0F766EL, 0xFF10B981L),
    SAPPHIRE("sapphire", L("ନୀଳ", "नीलम", "Sapphire", "Sapphire"), 0xFF60A5FAL, 0xFF1D4ED8L, 0xFF3B82F6L),
    CRIMSON("crimson", L("ଲାଲ୍", "सिंदूरी", "Crimson", "Crimson"), 0xFFF87171L, 0xFF9A3B22L, 0xFFEF4444L),
    AMETHYST("amethyst", L("ବାଇଗଣୀ", "नीलमणि", "Amethyst", "Amethyst"), 0xFFC084FCL, 0xFF6D28D9L, 0xFFA855F7L);
    companion object { fun fromKey(key: String?) = entries.firstOrNull { it.key == key } ?: GOLD }
}
data class L(val or: String = "", val hi: String = "", val hg: String = "", val en: String = "") {
    operator fun get(lang: Lang) = when (lang) { Lang.ODIA -> or.ifBlank { en }; Lang.HINDI -> hi.ifBlank { en }; Lang.HINGLISH -> hg.ifBlank { en } }
    fun searchable() = listOf(or, hi, hg, en).joinToString(" ").lowercase()
}
enum class Status(val label: L) {
    DOCUMENTED(L("ପ୍ରମାଣିତ ଇତିହାସ", "दस्तावेज़ी इतिहास", "Documented History", "Documented")),
    ORAL(L("ମୌଖିକ ପରମ୍ପରା", "मौखिक परंपरा", "Oral Tradition", "Oral tradition")),
    VERIFY(L("ଯାଞ୍ଚ ଆବଶ୍ୟକ", "सत्यापन आवश्यक", "Verification Needed", "Verification needed")),
}
EOF

cat > "$PKG/ui/components/SoundFx.kt" <<'EOF'
package com.narshingpur.heritage.ui.components
import android.media.*
import kotlinx.coroutines.*
import kotlin.math.*

object SoundFx {
    @Volatile var enabled: Boolean = true
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    fun tap() = playTone(560.0, 0.045, 3600)
    fun nav() = playTone(740.0, 0.06, 4200)
    fun chime() { if (!enabled) return; scope.launch { playSync(880.0, 0.07, 4500); delay(45); playSync(1174.66, 0.09, 4500) } }
    private fun playTone(freq: Double, secs: Double, amp: Int) { if (enabled) scope.launch { playSync(freq, secs, amp) } }
    private suspend fun playSync(freq: Double, secs: Double, amp: Int) = runCatching {
        val sr = 22050; val count = (sr * secs).toInt().coerceAtLeast(1)
        val buf = ShortArray(count) { i -> (sin(2.0 * Math.PI * freq * i / sr) * exp(-i / (sr * (secs * 0.35))) * amp).toInt().toShort() }
        val track = AudioTrack.Builder()
            .setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
            .setAudioFormat(AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(sr).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
            .setBufferSizeInBytes(buf.size * 2).setTransferMode(AudioTrack.MODE_STATIC).build()
        track.write(buf, 0, buf.size); track.play(); delay((secs * 1000).toLong() + 30); track.release()
    }
}
EOF

cat > "$PKG/ui/navigation/AppNavHost.kt" <<'EOF'
package com.narshingpur.heritage.ui.navigation
import android.content.Intent
import android.net.Uri
import androidx.compose.animation.*
import androidx.compose.animation.core.tween
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavType
import androidx.navigation.compose.*
import androidx.navigation.navArgument
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.*
import com.narshingpur.heritage.ui.components.*
import com.narshingpur.heritage.ui.screens.*
import com.narshingpur.heritage.ui.theme.LocalGlassMode

private data class BottomTab(val route: String, val label: L, val icon: androidx.compose.ui.graphics.vector.ImageVector, val selected: Boolean)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HeritageApp(vm: AppViewModel, state: UiState) {
    val nav = rememberNavController(); val entry by nav.currentBackStackEntryAsState(); val route = entry?.destination?.route.orEmpty(); val itemId = entry?.arguments?.getString("id")
    val lang = state.language; val bookmarks by vm.bookmarks.collectAsStateWithLifecycle(); val commPhotos by vm.communityPhotos.collectAsStateWithLifecycle(); val context = LocalContext.current
    var showLang by remember { mutableStateOf(false) }; val showChrome = !route.startsWith("photo/") && !route.startsWith("cphoto/"); val glass = LocalGlassMode.current
    val updateStatus by vm.updateStatus.collectAsStateWithLifecycle(); val updateInfo by vm.updateInfo.collectAsStateWithLifecycle(); val showUpdate by vm.showUpdateDialog.collectAsStateWithLifecycle()
    val open: (String) -> Unit = { SoundFx.tap(); nav.navigate(it) { launchSingleTop = true } }
    val tab: (String) -> Unit = { SoundFx.nav(); nav.navigate(it) { popUpTo(nav.graph.findStartDestination().id) { saveState = true }; launchSingleTop = true; restoreState = true } }
    val tabs = listOf(BottomTab("home", UI.home, Icons.Filled.Home, route == "home"), BottomTab("article/history", UI.history, Icons.Filled.Info, route == "article/{id}" && itemId == "history"), BottomTab("article/rajabati", UI.rajabati, Icons.Filled.Place, route == "article/{id}" && itemId == "rajabati"), BottomTab("gallery", UI.gallery, Icons.Filled.Star, route == "gallery"), BottomTab("more", UI.more, Icons.Filled.Menu, route !in setOf("home", "gallery") && !(route == "article/{id}" && (itemId == "history" || itemId == "rajabati"))))

    AmbientLightBackground {
        Scaffold(
            containerColor = Color.Transparent,
            topBar = { if (showChrome) TopAppBar(colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface.copy(alpha = if (glass) 0.45f else 0.98f)), title = { Text(titleFor(route, itemId, lang), maxLines = 1, overflow = TextOverflow.Ellipsis) }, navigationIcon = { if (nav.previousBackStackEntry != null) IconButton({ SoundFx.tap(); nav.popBackStack() }) { Icon(Icons.AutoMirrored.Filled.ArrowBack, UI.back[lang]) } }, actions = { TextButton({ SoundFx.tap(); showLang = true }) { Text(lang.nativeName) }; TextButton({ open("search") }) { Text(UI.search[lang]) } }) },
            bottomBar = {
                if (showChrome) {
                    if (glass) {
                        Box(Modifier.fillMaxWidth().navigationBarsPadding().padding(horizontal = 14.dp, vertical = 10.dp)) {
                            LiquidGlassSurface(Modifier.fillMaxWidth(), RoundedCornerShape(30.dp)) {
                                Row(Modifier.fillMaxWidth().padding(horizontal = 6.dp, vertical = 6.dp), horizontalArrangement = Arrangement.SpaceEvenly) {
                                    tabs.forEach { t ->
                                        val pillBg by animateColorAsState(if (t.selected) MaterialTheme.colorScheme.primary.copy(0.24f) else Color.Transparent, label = "tab")
                                        Column(Modifier.weight(1f).clip(RoundedCornerShape(22.dp)).background(pillBg).clickable { tab(t.route) }.padding(vertical = 6.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                                            Icon(t.icon, null, tint = if (t.selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant)
                                            Text(t.label[lang], style = MaterialTheme.typography.labelSmall, maxLines = 1, color = if (t.selected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurfaceVariant)
                                        }
                                    }
                                }
                            }
                        }
                    } else NavigationBar { tabs.forEach { t -> NavigationBarItem(t.selected, { tab(t.route) }, { Icon(t.icon, null) }, label = { Text(t.label[lang]) }) } }
                }
            },
        ) { inner ->
            NavHost(nav, "home", Modifier.padding(inner),
                enterTransition = { fadeIn(tween(280)) + slideInHorizontally(tween(280)) { it / 12 } + scaleIn(tween(280), initialScale = 0.96f) },
                exitTransition = { fadeOut(tween(200)) + scaleOut(tween(200), targetScale = 0.98f) },
                popEnterTransition = { fadeIn(tween(260)) + slideInHorizontally(tween(260)) { -it / 12 } },
                popExitTransition = { fadeOut(tween(200)) + scaleOut(tween(200), targetScale = 0.96f) }
            ) {
                composable("home") { HomeScreen(lang, { open("article/$it") }, { open("place/$it") }, { open("photo/$it") }, { open("stories") }) }
                composable("article/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val id = bs.arguments?.getString("id").orEmpty(); val a = Content.article(id); if (a == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else ArticleScreen(a, lang, id in bookmarks, { vm.toggleBookmark(id) }, { SoundFx.tap(); shareText(context, a.title[lang], a.intro[lang]) }, { open("photo/$it") }) }
                composable("place/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val p = Content.place(bs.arguments?.getString("id").orEmpty()); if (p == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else PlaceScreen(p, lang) { open("photo/$it") } }
                composable("places") { PlacesListScreen(lang) { open("place/$it") } }
                composable("timeline") { TimelineScreen(lang) { open("photo/$it") } }
                composable("people") { PeopleScreen(lang) }
                composable("stories") { StoriesScreen(lang) { open("article/$it") } }
                composable("gallery") { GalleryScreen(lang, commPhotos, { vm.refreshCommunity() }, { open("photo/$it") }, { open("cphoto/$it") }, { open("upload") }) }
                composable("upload") { UploadPhotoScreen(lang, { u, t, a, c -> vm.saveUpload(u, t, a, c) }, { nav.popBackStack() }) }
                composable("photo/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val p = Content.photo(bs.arguments?.getString("id").orEmpty()); if (p == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else PhotoViewerScreen(p, lang) { nav.popBackStack() } }
                composable("cphoto/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val cp = commPhotos.firstOrNull { it.id == bs.arguments?.getString("id") }; if (cp == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else CommunityPhotoViewerScreen(cp) { nav.popBackStack() } }
                composable("more") { MoreScreen(lang, state.themeMode, state.accentTheme, state.glassMode, state.soundEnabled, state.autoAmbient, vm.currentVersion, updateStatus, { if (updateStatus == UpdateStatus.AVAILABLE) vm.openUpdateDialog() else vm.checkForUpdates(false) }, { vm.setThemeMode(it) }, { vm.setAccentTheme(it) }, { vm.setGlassMode(it) }, { vm.setSoundEnabled(it) }, { vm.setAutoAmbient(it) }, open) }
                composable("search") { SearchScreen(lang, { vm.search(it, lang) }, open) }
                composable("bookmarks") { BookmarksScreen(lang, bookmarks) { open("article/$it") } }
            }
        }
    }
    if (showLang) AlertDialog({ showLang = false }, title = { Text(UI.language[lang]) }, text = { Column { Lang.entries.forEach { o -> TextButton({ vm.setLanguage(o); showLang = false }, Modifier.fillMaxWidth()) { Text((if (o == lang) "✓  " else "") + o.nativeName) } } } }, confirmButton = { TextButton({ showLang = false }) { Text(UI.close[lang]) } })
    val info = updateInfo
    if (showUpdate && info != null) {
        val t = L("ନୂଆ ଅପଡେଟ୍ (${info.latestVersion})", "नया अपडेट (${info.latestVersion})", "New Update (${info.latestVersion})", "Update (${info.latestVersion})")[lang]
        val d = L("ଆପ୍ (v${vm.currentVersion}) ର ନୂଆ ସଂସ୍କରଣ ଉପଲବ୍ଧ।", "आपके ऐप (v${vm.currentVersion}) का नया संस्करण उपलब्ध है।", "Naya version download karne ke liye ready hai.", "A newer version is ready.")[lang] + if (info.notes.isNotBlank()) "\n\n${info.notes}" else ""
        AlertDialog(onDismissRequest = { vm.dismissUpdateDialog() }, title = { Text(t) }, text = { Text(d) },
            confirmButton = { Button({ vm.dismissUpdateDialog(); runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(info.downloadUrl))) } }) { Text(L("ଡାଉନଲୋଡ୍", "डाउनलोड", "Download", "Download")[lang]) } },
            dismissButton = { TextButton({ vm.dismissUpdateDialog() }) { Text(L("ପରେ", "बाद में", "Later", "Later")[lang]) } })
    }
}

private fun titleFor(route: String, id: String?, lang: Lang) = when (route) {
    "home" -> UI.appName[lang]; "article/{id}" -> Content.article(id.orEmpty())?.title?.get(lang) ?: UI.notFound[lang]; "place/{id}" -> Content.place(id.orEmpty())?.name?.get(lang) ?: UI.notFound[lang]
    "places" -> UI.places[lang]; "timeline" -> UI.timeline[lang]; "people" -> UI.people[lang]; "stories" -> UI.stories[lang]; "gallery" -> UI.gallery[lang]; "upload" -> L("ଫଟୋ ଅପଲୋଡ୍", "फ़ोटो अपलोड", "Upload Photo", "Upload Photo")[lang]; "more" -> UI.more[lang]; "search" -> UI.search[lang]; "bookmarks" -> UI.bookmarks[lang]; else -> ""
}
EOF
