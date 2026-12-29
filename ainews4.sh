#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/screens/ListScreens.kt" <<'EOF'
package com.narshingpur.heritage.ui.screens
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.UpdateStatus
import com.narshingpur.heritage.ui.components.*
import com.narshingpur.heritage.ui.theme.*

@Composable fun TimelineScreen(lang: Lang, onOpenPhoto: (String) -> Unit) {
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        items(Content.timeline) { e ->
            Row(verticalAlignment = Alignment.Top) {
                Box(Modifier.padding(top = 20.dp, end = 10.dp).size(12.dp).clip(CircleShape).background(MaterialTheme.colorScheme.primary))
                PaperCard {
                    Text(e.period[lang], style = MaterialTheme.typography.labelLarge, color = HeritageGoldDeep); Spacer(Modifier.height(4.dp))
                    Text(e.title[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(8.dp))
                    StatusChip(e.status, lang); Spacer(Modifier.height(8.dp)); Text(e.description[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageInk)
                    e.photoId?.let { id -> Content.photo(id)?.let { p -> Spacer(Modifier.height(10.dp)); PhotoImage(p.drawable, p.caption[lang], Modifier.fillMaxWidth().height(160.dp).clip(RoundedCornerShape(8.dp)).clickable { SoundFx.tap(); onOpenPhoto(p.id) }) } }
                    Spacer(Modifier.height(8.dp)); Text("${UI.source[lang]}: ${e.source}", style = MaterialTheme.typography.labelSmall, color = HeritageInk.copy(0.7f))
                }
            }
        }
    }
}

@Composable fun PlacesListScreen(lang: Lang, onOpen: (String) -> Unit) { LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.places) { p -> ArticleCard(p.name[lang], p.description[lang], { onOpen(p.id) }) } } }
@Composable fun PeopleScreen(lang: Lang) { LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.people) { p -> PaperCard { Text(p.category[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(6.dp)); Text(p.name?.get(lang) ?: UI.namePending[lang], style = MaterialTheme.typography.bodyLarge, color = HeritageInk); Spacer(Modifier.height(4.dp)); Text(p.bio?.get(lang) ?: UI.peoplePending[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageInk.copy(0.75f)) } } } }
@Composable fun StoriesScreen(lang: Lang, onOpen: (String) -> Unit) { LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.articles.filter { it.category == Category.STORIES }) { s -> ArticleCard(s.title[lang], s.intro[lang], { onOpen(s.id) }) } } }
@Composable fun BookmarksScreen(lang: Lang, savedIds: Set<String>, onOpen: (String) -> Unit) {
    val saved = Content.articles.filter { it.id in savedIds }
    if (saved.isEmpty()) Box(Modifier.fillMaxSize().padding(24.dp), contentAlignment = Alignment.Center) { Text(UI.noBookmarks[lang], style = MaterialTheme.typography.titleMedium) }
    else LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(saved) { a -> ArticleCard(a.title[lang], a.intro[lang], { onOpen(a.id) }) } }
}
@Composable fun SearchScreen(lang: Lang, search: (String) -> List<SearchHit>, onOpen: (String) -> Unit) {
    var q by remember { mutableStateOf("") }; val hits = remember(q, lang) { search(q) }
    Column(Modifier.fillMaxSize()) {
        OutlinedTextField(q, { q = it }, label = { Text(UI.searchHint[lang]) }, singleLine = true, modifier = Modifier.fillMaxWidth().padding(16.dp))
        if (q.isNotBlank() && hits.isEmpty()) Text(UI.noResults[lang], style = MaterialTheme.typography.titleMedium, modifier = Modifier.padding(horizontal = 16.dp))
        LazyColumn(contentPadding = PaddingValues(horizontal = 16.dp, vertical = 4.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) { items(hits) { h -> ArticleCard(h.title, h.snippet, { onOpen(h.route) }) } }
    }
}

@Composable
fun MoreScreen(lang: Lang, themeMode: ThemeMode, accentTheme: AccentTheme, glassMode: Boolean, soundEnabled: Boolean, autoAmbient: Boolean, geminiKey: String, currentVersion: String, updateStatus: UpdateStatus, onCheckUpdate: () -> Unit, onThemeChange: (ThemeMode) -> Unit, onAccentChange: (AccentTheme) -> Unit, onGlassChange: (Boolean) -> Unit, onSoundChange: (Boolean) -> Unit, onAutoAmbientChange: (Boolean) -> Unit, onSaveGeminiKey: (String) -> Unit, onOpen: (String) -> Unit) {
    val rows = listOf("news" to L("📰 ତାଜା ଖବର (ନରସିଂହପୁର)", "📰 ताज़ा समाचार (नरसिंहपुर)", "📰 Latest News (Narshingpur)", "Latest News"), "ai_upload" to L("✨ AI ଫଟୋ ଓ ଖବର ପୋଷ୍ଟ", "✨ AI फ़ोटो व न्यूज़ पोस्ट", "✨ AI Photo & News Post", "AI Photo & News"), "upload" to L("ଫଟୋ ଅପଲୋଡ୍ (ଗ୍ୟାଲେରୀ)", "फ़ोटो अपलोड (गैलरी)", "Upload Photo (Gallery)", "Upload Photo"), "bookmarks" to UI.bookmarks, "search" to UI.search, "article/intro" to (Content.article("intro")?.title ?: UI.notFound), "article/royal" to (Content.article("royal")?.title ?: UI.notFound), "article/temples" to (Content.article("temples")?.title ?: UI.notFound), "article/culture" to (Content.article("culture")?.title ?: UI.notFound), "article/architecture" to (Content.article("architecture")?.title ?: UI.notFound), "article/festivals" to (Content.article("festivals")?.title ?: UI.notFound), "article/about" to (Content.article("about")?.title ?: UI.notFound), "people" to UI.people, "places" to UI.places, "timeline" to UI.timeline, "stories" to UI.stories)
    var keyDraft by remember(geminiKey) { mutableStateOf(geminiKey) }
    val updateTitle = L("ଆପ୍ ଅପଡେଟ୍ (v$currentVersion)", "ऐप अपडेट (v$currentVersion)", "App Update (v$currentVersion)", "App Update (v$currentVersion)")[lang]
    val btnText = L("ଅପଡେଟ୍ ଯାଞ୍ଚ", "अपडेट जांचें", "Check Update", "Check Update")[lang]
    val statusMsg = when (updateStatus) { UpdateStatus.CHECKING -> "..."; UpdateStatus.AVAILABLE -> "Update ready!"; UpdateStatus.UP_TO_DATE -> "Up to date!"; UpdateStatus.ERROR -> "Offline"; UpdateStatus.IDLE -> "" }

    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        item {
            LiquidGlassSurface(Modifier.fillMaxWidth()) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(UI.theme[lang], style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { ThemeMode.entries.forEach { m -> val lbl = when (m) { ThemeMode.SYSTEM -> UI.themeSystem; ThemeMode.DARK -> UI.themeDark; ThemeMode.LIGHT -> UI.themeLight }; FilterChip(themeMode == m, { onThemeChange(m) }, { Text(lbl[lang]) }) } }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) { Text(L("ଫଟୋ ଆମ୍ବିଏଣ୍ଟ ଲାଇଟ୍", "फ़ोटो एम्बिएंट लाइट", "Image Ambient Light", "Image Ambient")[lang]); Switch(autoAmbient, onAutoAmbientChange) }
                    LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) { items(AccentTheme.entries) { a -> FilterChip(accentTheme == a, { onAccentChange(a) }, { Text(a.label[lang]) }, leadingIcon = { Box(Modifier.size(12.dp).clip(CircleShape).background(Color(a.glowHex))) }) } }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) { Text(L("ରିଅଲ୍ ଲିକ୍ୱିଡ୍ ଗ୍ଲାସ୍", "रियल लिक्विड ग्लास", "Real Liquid Glass", "Liquid Glass")[lang]); Switch(glassMode, onGlassChange) }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) { Text(L("ସାଉଣ୍ଡ ଇଫେକ୍ଟସ୍", "साउंड इफ़ेक्ट्स", "Sound Effects", "Sound FX")[lang]); Switch(soundEnabled, onSoundChange) }
                }
            }
        }
        item {
            LiquidGlassSurface(Modifier.fillMaxWidth()) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text(L("✨ AI ସେଟିଂସ୍ (ଇଚ୍ଛାଧୀନ Gemini Key)", "✨ AI सेटिंग्स (वैकल्पिक Gemini Key)", "✨ AI Settings (Optional Gemini Key)", "AI Settings")[lang], style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
                    OutlinedTextField(keyDraft, { keyDraft = it }, label = { Text("Google AI Studio Key") }, singleLine = true, modifier = Modifier.fillMaxWidth())
                    OutlinedButton({ onSaveGeminiKey(keyDraft) }) { Text(L("Key ସେଭ୍ କରନ୍ତୁ", "Key सेव करें", "Save AI Key", "Save Key")[lang]) }
                }
            }
        }
        item {
            LiquidGlassSurface(Modifier.fillMaxWidth()) {
                Column(Modifier.padding(16.dp)) {
                    Text(updateTitle, style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
                    if (statusMsg.isNotEmpty()) { Spacer(Modifier.height(4.dp)); Text(statusMsg, style = MaterialTheme.typography.bodyMedium) }
                    Spacer(Modifier.height(8.dp)); OutlinedButton(onClick = onCheckUpdate, enabled = updateStatus != UpdateStatus.CHECKING) { Text(btnText) }
                }
            }
        }
        items(rows) { (r, l) -> ArticleCard(l[lang], "", { onOpen(r) }) }
        item { CreatorContactCard(lang) }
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
        val t = L("ନୂଆ ଅପଡେଟ୍ (${info.latestVersion})", "नया अपडेट (${info.latestVersion})", "New Update (${info.latestVersion})", "Update (${info.latestVersion})")[la
