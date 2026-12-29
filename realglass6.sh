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
fun MoreScreen(lang: Lang, themeMode: ThemeMode, accentTheme: AccentTheme, glassMode: Boolean, soundEnabled: Boolean, autoAmbient: Boolean, currentVersion: String, updateStatus: UpdateStatus, onCheckUpdate: () -> Unit, onThemeChange: (ThemeMode) -> Unit, onAccentChange: (AccentTheme) -> Unit, onGlassChange: (Boolean) -> Unit, onSoundChange: (Boolean) -> Unit, onAutoAmbientChange: (Boolean) -> Unit, onOpen: (String) -> Unit) {
    val rows = listOf("upload" to L("ଫଟୋ ଅପଲୋଡ୍ କରନ୍ତୁ", "फ़ोटो अपलोड करें", "Upload Photo", "Upload Photo"), "bookmarks" to UI.bookmarks, "search" to UI.search, "article/intro" to (Content.article("intro")?.title ?: UI.notFound), "article/royal" to (Content.article("royal")?.title ?: UI.notFound), "article/temples" to (Content.article("temples")?.title ?: UI.notFound), "article/culture" to (Content.article("culture")?.title ?: UI.notFound), "article/architecture" to (Content.article("architecture")?.title ?: UI.notFound), "article/festivals" to (Content.article("festivals")?.title ?: UI.notFound), "article/about" to (Content.article("about")?.title ?: UI.notFound), "people" to UI.people, "places" to UI.places, "timeline" to UI.timeline, "stories" to UI.stories)
    val updateTitle = L("ଆପ୍ ଅପଡେଟ୍ (v$currentVersion)", "ऐप अपडेट (v$currentVersion)", "App Update (v$currentVersion)", "App Update (v$currentVersion)")[lang]
    val btnText = L("ଅପଡେଟ୍ ଯାଞ୍ଚ", "अपडेट जांचें", "Check Update", "Check Update")[lang]
    val statusMsg = when (updateStatus) {
        UpdateStatus.CHECKING -> L("ଯାଞ୍ଚ ହେଉଛି...", "जांच हो रही है...", "Checking...", "Checking...")[lang]
        UpdateStatus.AVAILABLE -> L("ନୂଆ ଅପଡେଟ୍ ଉପଲବ୍ଧ!", "नया अपडेट उपलब्ध!", "New update available!", "New update available!")[lang]
        UpdateStatus.UP_TO_DATE -> L("ଆପ୍ ଅଦ୍ୟତନ ଅଛି!", "ऐप नवीनतम है!", "Up to date!", "Up to date!")[lang]
        UpdateStatus.ERROR -> L("ଅଫଲାଇନ୍", "ऑफ़लाइन", "Offline", "Offline")[lang]
        UpdateStatus.IDLE -> ""
    }
    LazyColumn(contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
        item {
            LiquidGlassSurface(Modifier.fillMaxWidth()) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(UI.theme[lang], style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { ThemeMode.entries.forEach { m -> val lbl = when (m) { ThemeMode.SYSTEM -> UI.themeSystem; ThemeMode.DARK -> UI.themeDark; ThemeMode.LIGHT -> UI.themeLight }; FilterChip(themeMode == m, { onThemeChange(m) }, { Text(lbl[lang]) }) } }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text(L("ଫଟୋ ଅନୁସାରେ ଆମ୍ବିଏଣ୍ଟ ଲାଇଟ୍", "फ़ोटो के अनुसार एम्बिएंट लाइट", "Image Ambient Light", "Image Ambient Light")[lang]); Switch(autoAmbient, onAutoAmbientChange)
                    }
                    LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        items(AccentTheme.entries) { a -> FilterChip(accentTheme == a, { onAccentChange(a) }, { Text(a.label[lang]) }, leadingIcon = { Box(Modifier.size(12.dp).clip(CircleShape).background(Color(a.glowHex))) }) }
                    }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text(L("ରିଅଲ୍ ଲିକ୍ୱିଡ୍ ଗ୍ଲାସ୍", "रियल लिक्विड ग्लास", "Real Liquid Glass", "Real Liquid Glass")[lang]); Switch(glassMode, onGlassChange)
                    }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text(L("ସାଉଣ୍ଡ ଇଫେକ୍ଟସ୍", "साउंड इफ़ेक्ट्स", "Sound Effects", "Sound FX")[lang]); Switch(soundEnabled, onSoundChange)
                    }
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
