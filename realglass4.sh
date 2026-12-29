#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/screens/HomeScreen.kt" <<'EOF'
package com.narshingpur.heritage.ui.screens
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.*
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.*
import com.narshingpur.heritage.ui.theme.*

@Composable
fun HomeScreen(lang: Lang, onOpenArticle: (String) -> Unit, onOpenPlace: (String) -> Unit, onOpenPhoto: (String) -> Unit, onOpenStories: () -> Unit) {
    SyncAmbientWithPhoto("rajabati_01")
    val intro = Content.article("intro"); val culture = Content.article("culture"); val stories = Content.articles.filter { it.category == Category.STORIES }; val photos = Content.photos.filter { it.identityConfirmed }
    LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
        item {
            Box(Modifier.fillMaxWidth().height(360.dp)) {
                PhotoImage("rajabati_01", UI.appName[lang], Modifier.fillMaxSize())
                Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color.Transparent, HeritageCharcoal.copy(0.95f)))))
                Column(Modifier.align(Alignment.BottomStart).padding(20.dp)) {
                    Text(UI.appName[lang], style = MaterialTheme.typography.headlineLarge, color = MaterialTheme.colorScheme.primary)
                    Text(UI.subtitle[lang], style = MaterialTheme.typography.titleMedium, color = HeritageMist)
                    Spacer(Modifier.height(4.dp)); Text(UI.tagline[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageMist.copy(0.8f)); Spacer(Modifier.height(14.dp))
                    Button({ SoundFx.tap(); onOpenArticle("history") }) { Text(UI.exploreHistory[lang]) }
                }
            }
        }
        item { Column(Modifier.padding(horizontal = 20.dp, vertical = 12.dp)) { intro?.sections?.firstOrNull()?.let { SectionCard(it, lang) } } }
        item { SectionHeader(UI.featuredPlaces[lang]) }
        item {
            LazyRow(contentPadding = PaddingValues(horizontal = 20.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                items(Content.places) { place ->
                    LiquidGlassSurface(Modifier.width(220.dp), onClick = { onOpenPlace(place.id) }) {
                        PhotoImage(place.photoIds.firstOrNull() ?: "rajabati_01", place.name[lang], Modifier.fillMaxWidth().height(120.dp))
                        Text(place.name[lang], style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary, maxLines = 2, overflow = TextOverflow.Ellipsis, modifier = Modifier.padding(12.dp))
                    }
                }
            }
        }
        item { SectionHeader(UI.featuredPhotos[lang]) }
        item {
            LazyRow(contentPadding = PaddingValues(horizontal = 20.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                items(photos) { photo -> PhotoImage(photo.drawable, photo.caption[lang], Modifier.width(160.dp).height(120.dp).clip(RoundedCornerShape(14.dp)).clickable { SoundFx.tap(); onOpenPhoto(photo.id) }) }
            }
        }
        item { SectionHeader(UI.latestStories[lang]) }
        items(stories) { s -> ArticleCard(s.title[lang], s.intro[lang], { onOpenArticle(s.id) }, Modifier.padding(horizontal = 20.dp, vertical = 6.dp)) }
        item { Button({ SoundFx.tap(); onOpenStories() }, modifier = Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) { Text(UI.stories[lang]) } }
        item { SectionHeader(UI.culturalHighlights[lang]) }
        item { ArticleCard(culture?.title?.get(lang).orEmpty(), culture?.intro?.get(lang).orEmpty(), { onOpenArticle("culture") }, Modifier.padding(horizontal = 20.dp)) }
        item { CreatorContactCard(lang, Modifier.padding(horizontal = 20.dp, vertical = 20.dp)) }
    }
}
EOF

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
    photos.firstOrNull()?.let { SyncAmbientWithPhoto(it.drawable) }
    LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
        photos.firstOrNull()?.let { hero -> item { PhotoImage(hero.drawable, hero.caption[lang], Modifier.fillMaxWidth().height(260.dp).clickable { SoundFx.tap(); onOpenPhoto(hero.id) }) } }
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
            item { LazyRow(contentPadding = PaddingValues(horizontal = 20.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) { items(photos.drop(1)) { p -> PhotoImage(p.drawable, p.caption[lang], Modifier.size(150.dp).clip(RoundedCornerShape(12.dp)).clickable { SoundFx.tap(); onOpenPhoto(p.id) }) } } }
        }
        item { Text(UI.offlineNote[lang], style = MaterialTheme.typography.labelMedium, modifier = Modifier.padding(horizontal = 20.dp, vertical = 16.dp)) }
        item { CreatorContactCard(lang, Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) }
    }
}

@Composable
fun PlaceScreen(place: Place, lang: Lang, onOpenPhoto: (String) -> Unit) {
    val context = LocalContext.current; val photos = place.photoIds.mapNotNull { Content.photo(it) }
    photos.firstOrNull()?.let { SyncAmbientWithPhoto(it.drawable) }
    LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
        item { LazyRow(contentPadding = PaddingValues(20.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) { items(photos) { p -> PhotoImage(p.drawable, p.caption[lang], Modifier.size(220.dp, 160.dp).clip(RoundedCornerShape(14.dp)).clickable { SoundFx.tap(); onOpenPhoto(p.id) }) } } }
        item { Column(Modifier.padding(horizontal = 20.dp)) { Text(place.name[lang], style = MaterialTheme.typography.headlineMedium, color = MaterialTheme.colorScheme.primary); GoldRule(); Button({ SoundFx.tap(); openInMaps(context, place.mapQuery) }) { Text(UI.openMap[lang]) } } }
        item { Column(Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) { SectionCard(Section(UI.source, place.description, place.status, place.sources), lang) } }
    }
}

fun openInMaps(context: Context, query: String) { runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, android.net.Uri.parse("geo:0,0?q=" + android.net.Uri.encode(query)))) } }
fun shareText(context: Context, title: String, body: String) {
    val send = Intent(Intent.ACTION_SEND).apply { type = "text/plain"; putExtra(Intent.EXTRA_SUBJECT, title); putExtra(Intent.EXTRA_TEXT, "$title\n\n$body\n\n— Narshingpur Heritage (@Keshavv_patra)") }
    runCatching { context.startActivity(Intent.createChooser(send, title)) }
}
EOF
