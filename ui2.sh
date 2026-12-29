#!/usr/bin/env bash
set -euo pipefail

PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/screens/ArticleScreens.kt" <<'EOF'
package com.narshingpur.heritage.ui.screens
import android.content.*
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.*

@Composable
fun ArticleScreen(article: Article, lang: Lang, bookmarked: Boolean, onToggleBookmark: () -> Unit, onShare: () -> Unit, onOpenPhoto: (String) -> Unit) {
    val photos = article.photoIds.mapNotNull { Content.photo(it) }
    LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
        photos.firstOrNull()?.let { hero -> item { PhotoImage(hero.drawable, hero.caption[lang], Modifier.fillMaxWidth().height(260.dp).clickable { onOpenPhoto(hero.id) }) } }
        item {
            Column(Modifier.padding(horizontal = 20.dp, vertical = 16.dp)) {
                Text(article.title[lang], style = MaterialTheme.typography.headlineMedium, color = MaterialTheme.colorScheme.primary); GoldRule()
                if (article.intro[lang].isNotBlank()) Text(article.intro[lang], style = MaterialTheme.typography.bodyLarge); Spacer(Modifier.height(12.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(onClick = onToggleBookmark) { Text(if (bookmarked) UI.bookmarked[lang] else UI.bookmark[lang]) }
                    OutlinedButton(onClick = onShare) { Text(UI.share[lang]) }
                }
            }
        }
        items(article.sections) { sec -> Column(Modifier.padding(horizontal = 20.dp, vertical = 6.dp)) { SectionCard(sec, lang) } }
        if (photos.size > 1) {
            item { Text(UI.photographs[lang], style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary, modifier = Modifier.padding(start = 20.dp, top = 24.dp, bottom = 8.dp)) }
            item { LazyRow(contentPadding = PaddingValues(horizontal = 20.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) { items(photos.drop(1)) { p -> PhotoImage(p.drawable, p.caption[lang], Modifier.size(150.dp).clip(RoundedCornerShape(10.dp)).clickable { onOpenPhoto(p.id) }) } } }
        }
        item { Text(UI.offlineNote[lang], style = MaterialTheme.typography.labelMedium, modifier = Modifier.padding(horizontal = 20.dp, vertical = 16.dp)) }
        item { CreatorContactCard(lang, Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) }
    }
}

@Composable
fun PlaceScreen(place: Place, lang: Lang, onOpenPhoto: (String) -> Unit) {
    val context = LocalContext.current; val photos = place.photoIds.mapNotNull { Content.photo(it) }
    LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
        item { LazyRow(contentPadding = PaddingValues(20.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) { items(photos) { p -> PhotoImage(p.drawable, p.caption[lang], Modifier.size(220.dp, 160.dp).clip(RoundedCornerShape(10.dp)).clickable { onOpenPhoto(p.id) }) } } }
        item { Column(Modifier.padding(horizontal = 20.dp)) { Text(place.name[lang], style = MaterialTheme.typography.headlineMedium, color = MaterialTheme.colorScheme.primary); GoldRule(); Button(onClick = { openInMaps(context, place.mapQuery) }) { Text(UI.openMap[lang]) } } }
        item { Column(Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) { SectionCard(Section(UI.source, place.description, place.status, place.sources), lang) } }
    }
}

fun openInMaps(context: Context, query: String) { runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, android.net.Uri.parse("geo:0,0?q=" + android.net.Uri.encode(query)))) } }
fun shareText(context: Context, title: String, body: String) {
    val send = Intent(Intent.ACTION_SEND).apply { type = "text/plain"; putExtra(Intent.EXTRA_SUBJECT, title); putExtra(Intent.EXTRA_TEXT, "$title\n\n$body\n\n— Narshingpur Heritage (@Keshavv_patra)") }
    runCatching { context.startActivity(Intent.createChooser(send, title)) }
}
EOF

cat > "$PKG/ui/screens/GalleryScreens.kt" <<'EOF'
package com.narshingpur.heritage.ui.screens
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.lazy.grid.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.*

@Composable
fun GalleryScreen(lang: Lang, onOpenPhoto: (String) -> Unit) {
    var filter by remember { mutableStateOf<PhotoCategory?>(null) }
    val photos = Content.photos.filter { filter == null || it.category == filter }
    Column(Modifier.fillMaxSize()) {
        LazyRow(contentPadding = PaddingValues(horizontal = 12.dp, vertical = 8.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            item { FilterChip(selected = filter == null, onClick = { filter = null }, label = { Text(UI.allCategories[lang]) }) }
            items(PhotoCategory.entries) { c -> FilterChip(selected = filter == c, onClick = { filter = c }, label = { Text(c.label[lang]) }) }
        }
        LazyVerticalGrid(columns = GridCells.Adaptive(150.dp), contentPadding = PaddingValues(12.dp), verticalArrangement = Arrangement.spacedBy(12.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            items(photos, key = { it.id }) { p ->
                Column { PhotoImage(p.drawable, p.caption[lang], Modifier.fillMaxWidth().aspectRatio(1f).clip(RoundedCornerShape(10.dp)).clickable { onOpenPhoto(p.id) }); Text(p.caption[lang], style = MaterialTheme.typography.labelSmall, maxLines = 2, modifier = Modifier.padding(top = 4.dp)) }
            }
        }
    }
}

@Composable
fun PhotoViewerScreen(photo: Photo, lang: Lang, onBack: () -> Unit) {
    var scale by remember { mutableFloatStateOf(1f) }; var offset by remember { mutableStateOf(Offset.Zero) }
    Box(Modifier.fillMaxSize().background(Color.Black).pointerInput(Unit) { detectTransformGestures { _, pan, zoom, _ -> scale = (scale * zoom).coerceIn(1f, 5f); offset = if (scale > 1f) offset + pan else Offset.Zero } }, contentAlignment = Alignment.Center) {
        PhotoImage(photo.drawable, photo.caption[lang], Modifier.fillMaxSize().graphicsLayer(scaleX = scale, scaleY = scale, translationX = offset.x, translationY = offset.y), ContentScale.Fit)
        IconButton(onClick = onBack, modifier = Modifier.align(Alignment.TopStart).padding(8.dp)) { Icon(Icons.AutoMirrored.Filled.ArrowBack, UI.back[lang], tint = Color.White) }
        WatermarkTag(color = Color.White.copy(alpha = 0.72f), modifier = Modifier.align(Alignment.TopEnd).padding(16.dp))
        if (photo.identityConfirmed) Text(photo.caption[lang], style = MaterialTheme.typography.bodyMedium, color = Color.White, textAlign = TextAlign.Center, modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth().background(Color.Black.copy(alpha = 0.55f)).padding(16.dp))
    }
}
EOF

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

@Composable fun PlacesListScreen(lang: Lang, onOpen: (String) -> Unit) {
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.places) { p -> ArticleCard(p.name[lang], p.description[lang], { onOpen(p.id) }) } }
}
@Composable fun PeopleScreen(lang: Lang) {
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        items(Content.people) { p -> PaperCard { Text(p.category[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(6.dp)); Text(p.name?.get(lang) ?: UI.namePending[lang], style = MaterialTheme.typography.bodyLarge, color = HeritageInk); Spacer(Modifier.height(4.dp)); Text(p.bio?.get(lang) ?: UI.peoplePending[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageInk.copy(alpha = 0.75f)) } }
    }
}
@Composable fun StoriesScreen(lang: Lang, onOpen: (String) -> Unit) {
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) { items(Content.articles.filter { it.category == Category.STORIES }) { s -> ArticleCard(s.title[lang], s.intro[lang], { onOpen(s.id) }) } }
}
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
@Composable fun MoreScreen(lang: Lang, themeMode: ThemeMode, onThemeChange: (ThemeMode) -> Unit, onOpen: (String) -> Unit) {
    val rows = listOf("bookmarks" to UI.bookmarks, "search" to UI.search, "article/intro" to (Content.article("intro")?.title ?: UI.notFound), "article/royal" to (Content.article("royal")?.title ?: UI.notFound), "article/temples" to (Content.article("temples")?.title ?: UI.notFound), "article/culture" to (Content.article("culture")?.title ?: UI.notFound), "article/architecture" to (Content.article("architecture")?.title ?: UI.notFound), "article/festivals" to (Content.article("festivals")?.title ?: UI.notFound), "article/about" to (Content.article("about")?.title ?: UI.notFound), "people" to UI.people, "places" to UI.places, "timeline" to UI.timeline, "stories" to UI.stories)
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        item {
            SectionHeader(UI.theme[lang])
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                ThemeMode.entries.forEach { m -> val lbl = when (m) { ThemeMode.SYSTEM -> UI.themeSystem; ThemeMode.DARK -> UI.themeDark; ThemeMode.LIGHT -> UI.themeLight }; FilterChip(selected = themeMode == m, onClick = { onThemeChange(m) }, label = { Text(lbl[lang]) }) }
            }
            Spacer(Modifier.height(8.dp))
        }
        items(rows) { (r, l) -> Card(onClick = { onOpen(r) }, modifier = Modifier.fillMaxWidth()) { Text(l[lang], style = MaterialTheme.typography.titleMedium, modifier = Modifier.padding(16.dp)) } }
        item { Spacer(Modifier.height(8.dp)); CreatorContactCard(lang) }
    }
}
EOF

cat > "$PKG/ui/navigation/AppNavHost.kt" <<'EOF'
package com.narshingpur.heritage.ui.navigation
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
    val lang = state.language; val bookmarks by vm.bookmarks.collectAsStateWithLifecycle(); val context = LocalContext.current; var showLang by remember { mutableStateOf(false) }; val showChrome = !route.startsWith("photo/")
    val open: (String) -> Unit = { nav.navigate(it) { launchSingleTop = true } }
    val tab: (String) -> Unit = { nav.navigate(it) { popUpTo(nav.graph.findStartDestination().id) { saveState = true }; launchSingleTop = true; restoreState = true } }
    val tabs = listOf(BottomTab("home", UI.home, Icons.Filled.Home, route == "home"), BottomTab("article/history", UI.history, Icons.Filled.Info, route == "article/{id}" && itemId == "history"), BottomTab("article/rajabati", UI.rajabati, Icons.Filled.Place, route == "article/{id}" && itemId == "rajabati"), BottomTab("gallery", UI.gallery, Icons.Filled.Star, route == "gallery"), BottomTab("more", UI.more, Icons.Filled.Menu, route !in setOf("home", "gallery") && !(route == "article/{id}" && (itemId == "history" || itemId == "rajabati"))))

    Scaffold(
        topBar = { if (showChrome) TopAppBar(title = { Text(titleFor(route, itemId, lang), maxLines = 1, overflow = TextOverflow.Ellipsis) }, navigationIcon = { if (nav.previousBackStackEntry != null) IconButton({ nav.popBackStack() }) { Icon(Icons.AutoMirrored.Filled.ArrowBack, UI.back[lang]) } }, actions = { TextButton({ showLang = true }) { Text(lang.nativeName) }; TextButton({ open("search") }) { Text(UI.search[lang]) } }) },
        bottomBar = { if (showChrome) NavigationBar { tabs.forEach { t -> NavigationBarItem(t.selected, { tab(t.route) }, { Icon(t.icon, null) }, label = { Text(t.label[lang]) }) } } },
    ) { inner ->
        NavHost(nav, "home", Modifier.padding(inner)) {
            composable("home") { HomeScreen(lang, { open("article/$it") }, { open("place/$it") }, { open("photo/$it") }, { open("stories") }) }
            composable("article/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs ->
                val id = bs.arguments?.getString("id").orEmpty(); val a = Content.article(id)
                if (a == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else ArticleScreen(a, lang, id in bookmarks, { vm.toggleBookmark(id) }, { shareText(context, a.title[lang], a.intro[lang]) }, { open("photo/$it") })
            }
            composable("place/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs ->
                val p = Content.place(bs.arguments?.getString("id").orEmpty())
                if (p == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else PlaceScreen(p, lang) { open("photo/$it") }
            }
            composable("places") { PlacesListScreen(lang) { open("place/$it") } }
            composable("timeline") { TimelineScreen(lang) { open("photo/$it") } }
            composable("people") { PeopleScreen(lang) }
            composable("stories") { StoriesScreen(lang) { open("article/$it") } }
            composable("gallery") { GalleryScreen(lang) { open("photo/$it") } }
            composable("photo/{id}", listOf(navArgument("id") { type = NavType.StringType })) { bs ->
                val p = Content.photo(bs.arguments?.getString("id").orEmpty())
                if (p == null) ErrorBox(UI.notFound[lang], UI.back[lang]) { nav.popBackStack() } else PhotoViewerScreen(p, lang) { nav.popBackStack() }
            }
            composable("more") { MoreScreen(lang, state.themeMode, { vm.setThemeMode(it) }, open) }
            composable("search") { SearchScreen(lang, { vm.search(it, lang) }, open) }
            composable("bookmarks") { BookmarksScreen(lang, bookmarks) { open("article/$it") } }
        }
    }
    if (showLang) AlertDialog({ showLang = false }, title = { Text(UI.language[lang]) }, text = { Column { Lang.entries.forEach { o -> TextButton({ vm.setLanguage(o); showLang = false }, Modifier.fillMaxWidth()) { Text((if (o == lang) "✓  " else "") + o.nativeName) } } } }, confirmButton = { TextButton({ showLang = false }) { Text(UI.close[lang]) } })
}

private fun titleFor(route: String, id: String?, lang: Lang) = when (route) {
    "home" -> UI.appName[lang]; "article/{id}" -> Content.article(id.orEmpty())?.title?.get(lang) ?: UI.notFound[lang]; "place/{id}" -> Content.place(id.orEmpty())?.name?.get(lang) ?: UI.notFound[lang]
    "places" -> UI.places[lang]; "timeline" -> UI.timeline[lang]; "people" -> UI.people[lang]; "stories" -> UI.stories[lang]; "gallery" -> UI.gallery[lang]; "more" -> UI.more[lang]; "search" -> UI.search[lang]; "bookmarks" -> UI.bookmarks[lang]; else -> ""
}
EOF
