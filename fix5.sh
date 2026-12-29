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
import androidx.compose.ui.unit.dp
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.UpdateStatus
import com.narshingpur.heritage.ui.components.*
import com.narshingpur.heritage.ui.theme.*

@Composable
fun TimelineScreen(lang: Lang, onOpenPhoto: (String) -> Unit) {
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        items(Content.timeline) { e ->
            Row(verticalAlignment = Alignment.Top) {
                Box(Modifier.padding(top = 20.dp, end = 10.dp).size(12.dp).clip(CircleShape).background(MaterialTheme.colorScheme.primary))
                PaperCard {
                    Text(e.period[lang], style = MaterialTheme.typography.labelLarge, color = HeritageGoldDeep); Spacer(Modifier.height(4.dp))
                    Text(e.title[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(8.dp))
                    StatusChip(e.status, lang); Spacer(Modifier.height(8.dp)); Text(e.description[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageInk)
                    e.photoId?.let { id -> Content.photo(id)?.let { p -> Spacer(Modifier.height(10.dp)); PhotoImage(p.drawable, p.caption[lang], Modifier.fillMaxWidth().height(160.dp).clip(RoundedCornerShape(8.dp)).clickable { onOpenPhoto(p.id) }) } }
                    Spacer(Modifier.height(8.dp)); Text("${UI.source[lang]}: ${e.source}", style = MaterialTheme.typography.labelSmall, color = HeritageInk.copy(alpha = 0.7f))
                }
            }
        }
    }
}

@Composable fun PlacesListScreen(lang: Lang, onOpen: (String) -> Unit) { LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.places) { p -> ArticleCard(p.name[lang], p.description[lang], { onOpen(p.id) }) } } }
@Composable fun PeopleScreen(lang: Lang) { LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.people) { p -> PaperCard { Text(p.category[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(6.dp)); Text(p.name?.get(lang) ?: UI.namePending[lang], style = MaterialTheme.typography.bodyLarge, color = HeritageInk); Spacer(Modifier.height(4.dp)); Text(p.bio?.get(lang) ?: UI.peoplePending[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageInk.copy(alpha = 0.75f)) } } } }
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
@Composable fun MoreScreen(lang: Lang, themeMode: ThemeMode, currentVersion: String, updateStatus: UpdateStatus, onCheckUpdate: () -> Unit, onThemeChange: (ThemeMode) -> Unit, onOpen: (String) -> Unit) {
    val rows = listOf("bookmarks" to UI.bookmarks, "search" to UI.search, "article/intro" to (Content.article("intro")?.title ?: UI.notFound), "article/royal" to (Content.article("royal")?.title ?: UI.notFound), "article/temples" to (Content.article("temples")?.title ?: UI.notFound), "article/culture" to (Content.article("culture")?.title ?: UI.notFound), "article/architecture" to (Content.article("architecture")?.title ?: UI.notFound), "article/festivals" to (Content.article("festivals")?.title ?: UI.notFound), "article/about" to (Content.article("about")?.title ?: UI.notFound), "people" to UI.people, "places" to UI.places, "timeline" to UI.timeline, "stories" to UI.stories)
    val updateTitle = when (lang) { Lang.ODIA -> "ଆପ୍ ଅପଡେଟ୍ (v$currentVersion)"; Lang.HINDI -> "ऐप अपडेट (v$currentVersion)"; Lang.HINGLISH -> "App Update (v$currentVersion)" }
    val btnText = when (lang) { Lang.ODIA -> "ଅପଡେଟ୍ ଯାଞ୍ଚ କରନ୍ତୁ"; Lang.HINDI -> "अपडेट जांचें"; Lang.HINGLISH -> "Check for Updates" }
    val statusMsg = when (updateStatus) {
        UpdateStatus.CHECKING -> L("ଯାଞ୍ଚ ହେଉଛି...", "जांच हो रही है...", "Checking...", "Checking...")[lang]
        UpdateStatus.AVAILABLE -> L("ନୂଆ ଅପଡେଟ୍ ଉପଲବ୍ଧ!", "नया अपडेट उपलब्ध है!", "New update available!", "New update available!")[lang]
        UpdateStatus.UP_TO_DATE -> L("ଆପଣଙ୍କ ଆପ୍ ଅଦ୍ୟତନ ଅଛି!", "आपका ऐप नवीनतम है!", "App latest version par hai!", "Up to date!")[lang]
        UpdateStatus.ERROR -> L("ଅପଡେଟ୍ ଯାଞ୍ଚ ହୋଇପାରିଲା ନାହିଁ (ଅଫଲାଇନ୍)।", "अपडेट जांच विफल (ऑफ़लाइन)।", "Check fail hua (offline).", "Offline.")[lang]
        UpdateStatus.IDLE -> ""
    }
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        item {
            SectionHeader(UI.theme[lang])
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { ThemeMode.entries.forEach { m -> val lbl = when (m) { ThemeMode.SYSTEM -> UI.themeSystem; ThemeMode.DARK -> UI.themeDark; ThemeMode.LIGHT -> UI.themeLight }; FilterChip(selected = themeMode == m, onClick = { onThemeChange(m) }, label = { Text(lbl[lang]) }) } }
            Spacer(Modifier.height(10.dp))
            Card(Modifier.fillMaxWidth()) { Column(Modifier.padding(16.dp)) { Text(updateTitle, style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary); if (statusMsg.isNotEmpty()) { Spacer(Modifier.height(4.dp)); Text(statusMsg, style = MaterialTheme.typography.bodyMedium) }; Spacer(Modifier.height(8.dp)); OutlinedButton(onClick = onCheckUpdate, enabled = updateStatus != UpdateStatus.CHECKING) { Text(btnText) } } }
            Spacer(Modifier.height(8.dp))
        }
        items(rows) { (r, l) -> Card(onClick = { onOpen(r) }, modifier = Modifier.fillMaxWidth()) { Text(l[lang], style = MaterialTheme.typography.titleMedium, modifier = Modifier.padding(16.dp)) } }
        item { Spacer(Modifier.height(8.dp)); CreatorContactCard(lang) }
    }
}
EOF

cat > "$PKG/ui/navigation/AppNavHost.kt" <<'EOF'
package com.narshingpur.heritage.ui.navigation
import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextOverflow
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavType
import androidx.navigation.compose.*
import androidx.navigation.navArgument
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.*
import com.narshingpur.heritage.ui.components.ErrorBox
import com.narshingpur.heritage.ui.screens.*

private data class BottomTab(val route: String, val label: L, val icon: androidx.compose.ui.graphics.vector.ImageVector, val selected: Boolean)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HeritageApp(vm: AppViewModel, state: UiState) {
    val nav = rememberNavController(); val entry by nav.currentBackStackEntryAsState(); val route = entry?.destination?.route.orEmpty(); val itemId = entry?.arguments?.getString("id")
    val lang = state.language; val bookmarks by vm.bookmarks.collectAsStateWithLifecycle(); val context = LocalContext.current
    var showLang by remember { mutableStateOf(false) }; val showChrome = !route.startsWith("photo/")
    val updateStatus by vm.updateStatus.collectAsStateWithLifecycle(); val updateInfo by vm.updateInfo.collectAsStateWithLifecycle(); val showUpdate by vm.showUpdateDialog.collectAsStateWithLifecycle()
    val open: (String) -> Unit = { nav.navigate(it) { launchSingleTop = true } }
    val tab: (String) -> Unit = { nav.navigate(it) { popUpTo(nav.graph.findStartDestination().id) { saveState = true }; launchSingleTop = true; restoreState = true } }
    val tabs = listOf(BottomTab("home", UI.home, Icons.Filled.Home, route == "home"), BottomTab("article/history", UI.history, Icons.Filled.Info, route == "article/{id}" && itemId == "history"), BottomTab("article/rajabati", UI.rajabati, Icons.Filled.Place, route == "article/{id}" && itemId == "rajabati"), BottomTab("gallery", UI.gallery, Icons.Filled.Star, route == "gallery"), BottomTab("more", UI.more, Icons.Filled.Menu, route !in setOf("home", "gallery") && !(route == "article/{id}" && (itemId == "history" || itemId == "rajabati"))))

    Scaffold(
        topBar = { if (showChrome) TopAppBar(title = { Text(titleFor(route, itemId, lang), maxLines = 1, overflow = TextOverflow.Ellipsis) }, navigationIcon = { if (nav.previousBackStackEntry != null) IconButton({ nav.popBackStack() }) { Icon(Icons.AutoMirrored.Filled.ArrowBack, UI.back[lang]) } }, actions = { TextButton({ showLang = true }) { Text(lang.nativeName) }; TextButton({ open("search") }) { Text(UI.search[lang]) } }) },
        bottomBar = { if (showChrome) NavigationBar { tabs.forEach { t -> NavigationBarItem(t.selected, { tab(t.route) }, { Icon(t.icon, null) }, label = { Text(t.label[lang]) }) } } },
    ) { inner ->
        NavHost(nav, "home", Modifier.padding(inner)) {
            composable("home") { HomeScreen(lang, { open("article/$it") }, { open("place/$it") }, { open("photo/$it") }, { open("stories") }) }
            composable("article/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val id = bs.arguments?.getString("id").orEmpty(); val a = Content.article(id); if (a == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else ArticleScreen(a, lang, id in bookmarks, { vm.toggleBookmark(id) }, { shareText(context, a.title[lang], a.intro[lang]) }, { open("photo/$it") }) }
            composable("place/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val p = Content.place(bs.arguments?.getString("id").orEmpty()); if (p == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else PlaceScreen(p, lang) { open("photo/$it") } }
            composable("places") { PlacesListScreen(lang) { open("place/$it") } }
            composable("timeline") { TimelineScreen(lang) { open("photo/$it") } }
            composable("people") { PeopleScreen(lang) }
            composable("stories") { StoriesScreen(lang) { open("article/$it") } }
            composable("gallery") { GalleryScreen(lang) { open("photo/$it") } }
            composable("photo/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs -> val p = Content.photo(bs.arguments?.getString("id").orEmpty()); if (p == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else PhotoViewerScreen(p, lang) { nav.popBackStack() } }
            composable("more") { MoreScreen(lang, state.themeMode, vm.currentVersion, updateStatus, { if (updateStatus == UpdateStatus.AVAILABLE) vm.openUpdateDialog() else vm.checkForUpdates(false) }, { vm.setThemeMode(it) }, open) }
            composable("search") { SearchScreen(lang, { vm.search(it, lang) }, open) }
            composable("bookmarks") { BookmarksScreen(lang, bookmarks) { open("article/$it") } }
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
    "places" -> UI.places[lang]; "timeline" -> UI.timeline[lang]; "people" -> UI.people[lang]; "stories" -> UI.stories[lang]; "gallery" -> UI.gallery[lang]; "more" -> UI.more[lang]; "search" -> UI.search[lang]; "bookmarks" -> UI.bookmarks[lang]; else -> ""
}
EOF
