#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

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
    val lang = state.language; val bookmarks by vm.bookmarks.collectAsStateWithLifecycle(); val commPhotos by vm.communityPhotos.collectAsStateWithLifecycle()
    val newsPosts by vm.newsPosts.collectAsStateWithLifecycle(); val newsLoading by vm.newsLoading.collectAsStateWithLifecycle(); val gKey by vm.geminiKey.collectAsStateWithLifecycle()
    val context = LocalContext.current; var showLang by remember { mutableStateOf(false) }; val showChrome = !route.startsWith("photo/") && !route.startsWith("cphoto/"); val glass = LocalGlassMode.current
    val updateStatus by vm.updateStatus.collectAsStateWithLifecycle(); val updateInfo by vm.updateInfo.collectAsStateWithLifecycle(); val showUpdate by vm.showUpdateDialog.collectAsStateWithLifecycle()
    val open: (String) -> Unit = { SoundFx.tap(); nav.navigate(it) { launchSingleTop = true } }
    val tab: (String) -> Unit = { SoundFx.nav(); nav.navigate(it) { popUpTo(nav.graph.findStartDestination().id) { saveState = true }; launchSingleTop = true; restoreState = true } }
    val tabs = listOf(BottomTab("home", UI.home, Icons.Filled.Home, route == "home"), BottomTab("article/history", UI.history, Icons.Filled.Info, route == "article/{id}" && itemId == "history"), BottomTab("article/rajabati", UI.rajabati, Icons.Filled.Place, route == "article/{id}" && itemId == "rajabati"), BottomTab("gallery", UI.gallery, Icons.Filled.Star, route == "gallery"), BottomTab("more", UI.more, Icons.Filled.Menu, route !in setOf("home", "gallery") && !(route == "article/{id}" && (itemId == "history" || itemId == "rajabati"))))

    AmbientLightBackground {
        Scaffold(
            containerColor = Color.Transparent,
            topBar = { if (showChrome) TopAppBar(colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface.copy(alpha = if (glass) 0.45f else 0.98f)), title = { Text(titleFor(route, itemId, lang), maxLines = 1, overflow = TextOverflow.Ellipsis) }, navigationIcon = { if (nav.previousBackStackEntry != null) IconButton({ SoundFx.tap(); nav.popBackStack() }) { Icon(Icons.AutoMirrored.Filled.ArrowBack, UI.back[lang]) } }, actions = { TextButton({ open("news") }) { Text(L("ଖବର", "न्यूज़", "News", "News")[lang]) }; TextButton({ SoundFx.tap(); showLang = true }) { Text(lang.nativeName) }; TextButton({ open("search") }) { Text(UI.search[lang]) } }) },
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
            NavHost(nav, "home", Modifier.padding(inner), enterTransition = { fadeIn(tween(280)) + slideInHorizontally(tween(280)) { it / 12 } + scaleIn(tween(280), 0.96f) }, exitTransition = { fadeOut(tween(200)) + scaleOut(tween(200), 0.98f) }, popEnterTransition = { fadeIn(tween(260)) + slideInHorizontally(tween(260)) { -it / 12 } }, popExitTransition = { fadeOut(tween(200)) + scaleOut(tween(200), 0.96f) }) {
                composable("home") { HomeScreen(lang, { open("article/$it") }, { open("place/$it") }, { open("photo/$it") }, { open("stories") }) }
                composable("news") { NewsScreen(lang, newsPosts, newsLoading, { vm.refreshNews() }, { open("ai_upload") }) }
                composable("ai_upload") { AiNewsUploadScreen(lang, { vm.aiCaption(it, lang) }, { u, t, s, a -> vm.publishNewsPost(u, t, s, a) }, { nav.popBackStack() }) }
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
                composable("more") { MoreScreen(lang, state.themeMode, state.accentTheme, state.glassMode, state.soundEnabled, state.autoAmbient, gKey, vm.currentVersion, updateStatus, { if (updateStatus == UpdateStatus.AVAILABLE) vm.openUpdateDialog() else vm.checkForUpdates(false) }, { vm.setThemeMode(it) }, { vm.setAccentTheme(it) }, { vm.setGlassMode(it) }, { vm.setSoundEnabled(it) }, { vm.setAutoAmbient(it) }, { vm.setGeminiKey(it) }, open) }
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
    "home" -> UI.appName[lang]; "news" -> L("ତାଜା ଖବର", "ताज़ा समाचार", "Latest News", "News")[lang]; "ai_upload" -> L("AI ଖବର ପୋଷ୍ଟ", "AI न्यूज़ पोस्ट", "AI News Post", "AI Post")[lang]
    "article/{id}" -> Content.article(id.orEmpty())?.title?.get(lang) ?: UI.notFound[lang]; "place/{id}" -> Content.place(id.orEmpty())?.name?.get(lang) ?: UI.notFound[lang]
    "places" -> UI.places[lang]; "timeline" -> UI.timeline[lang]; "people" -> UI.people[lang]; "stories" -> UI.stories[lang]; "gallery" -> UI.gallery[lang]; "upload" -> "Upload Photo"; "more" -> UI.more[lang]; "search" -> UI.search[lang]; "bookmarks" -> UI.bookmarks[lang]; else -> ""
}
EOF
