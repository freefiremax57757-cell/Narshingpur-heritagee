#!/usr/bin/env bash
set -euo pipefail

PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/theme/Theme.kt" <<'EOF'
package com.narshingpur.heritage.ui.theme
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

val HeritageCharcoal = Color(0xFF1C1A17)
val HeritageGold = Color(0xFFC9A227)
val HeritageGoldDeep = Color(0xFF8A6A1F)
val HeritageCream = Color(0xFFF3E9D2)
val HeritageInk = Color(0xFF2A2620)
val HeritageMist = Color(0xFFEDE6D6)

private val DarkScheme = darkColorScheme(primary = HeritageGold, onPrimary = HeritageCharcoal, background = HeritageCharcoal, onBackground = HeritageMist, surface = Color(0xFF26231E), onSurface = HeritageMist, surfaceVariant = Color(0xFF3A352C), onSurfaceVariant = Color(0xFFCFC6B0))
private val LightScheme = lightColorScheme(primary = HeritageGoldDeep, onPrimary = Color.White, background = Color(0xFFF7F0DE), onBackground = HeritageInk, surface = Color(0xFFFBF6E9), onSurface = HeritageInk, surfaceVariant = Color(0xFFE8DCC0), onSurfaceVariant = Color(0xFF4A4336))
private val HeritageTypography = Typography(
    headlineLarge = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.Bold, fontSize = 34.sp, lineHeight = 40.sp),
    headlineMedium = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.Bold, fontSize = 26.sp, lineHeight = 32.sp),
    titleLarge = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold, fontSize = 21.sp, lineHeight = 27.sp),
    titleMedium = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold, fontSize = 16.sp, lineHeight = 22.sp),
)

@Composable
fun HeritageTheme(darkTheme: Boolean = isSystemInDarkTheme(), content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = if (darkTheme) DarkScheme else LightScheme, typography = HeritageTypography, content = content)
}
EOF

cat > "$PKG/ui/AppViewModel.kt" <<'EOF'
package com.narshingpur.heritage.ui
import androidx.lifecycle.*
import com.narshingpur.heritage.data.*
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

data class UiState(val loaded: Boolean = false, val language: Lang = Lang.ODIA, val themeMode: ThemeMode = ThemeMode.SYSTEM)

class AppViewModel(private val repo: HeritageRepository) : ViewModel() {
    val uiState = combine(repo.prefs.language, repo.prefs.themeMode) { l, t -> UiState(true, l, t) }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), UiState())
    val bookmarks = repo.bookmarkIds.map { it.toSet() }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptySet())
    fun setLanguage(l: Lang) { viewModelScope.launch { repo.prefs.setLanguage(l) } }
    fun setThemeMode(m: ThemeMode) { viewModelScope.launch { repo.prefs.setThemeMode(m) } }
    fun toggleBookmark(id: String) { viewModelScope.launch { repo.toggleBookmark(id) } }
    fun search(q: String, l: Lang) = repo.search(q, l)
}
class AppViewModelFactory(private val repo: HeritageRepository) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST") override fun <T : ViewModel> create(modelClass: Class<T>): T = AppViewModel(repo) as T
}
EOF

cat > "$PKG/ui/components/Components.kt" <<'EOF'
package com.narshingpur.heritage.ui.components
import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.*
import androidx.compose.ui.text.style.*
import androidx.compose.ui.unit.*
import coil.compose.AsyncImage
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.theme.*

const val CREATOR_HANDLE = "@Keshavv_patra"
const val CREATOR_INSTAGRAM_URL = "https://www.instagram.com/keshavv_patra?evlk=YWd3bno4cjc1cXg2"

@Composable
fun WatermarkTag(modifier: Modifier = Modifier, color: Color = MaterialTheme.colorScheme.primary) {
    Text("✦  $CREATOR_HANDLE  ✦", style = MaterialTheme.typography.titleMedium.copy(fontFamily = FontFamily.Serif, fontStyle = FontStyle.Italic, fontWeight = FontWeight.Bold, letterSpacing = 2.sp), color = color, modifier = modifier)
}

@Composable
fun CreatorContactCard(lang: Lang, modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val prompt = when (lang) { Lang.ODIA -> "କୌଣସି ପ୍ରଶ୍ନ ପାଇଁ ଯୋଗାଯୋଗ କରନ୍ତୁ:"; Lang.HINDI -> "किसी भी प्रश्न के लिए जुड़ें:"; Lang.HINGLISH -> "Kisi bhi sawaal ke liye connect karein:" }
    val btn = when (lang) { Lang.ODIA -> "Instagram ରେ ପଚାରନ୍ତୁ ($CREATOR_HANDLE)"; Lang.HINDI -> "Instagram पर पूछें ($CREATOR_HANDLE)"; Lang.HINGLISH -> "Instagram par poochein ($CREATOR_HANDLE)" }
    Surface(modifier = modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp), color = MaterialTheme.colorScheme.surface, border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary.copy(alpha = 0.5f))) {
        Column(modifier = Modifier.padding(16.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            WatermarkTag(); Spacer(Modifier.height(6.dp)); Text(prompt, style = MaterialTheme.typography.bodyMedium, textAlign = TextAlign.Center); Spacer(Modifier.height(10.dp))
            OutlinedButton(onClick = { runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(CREATOR_INSTAGRAM_URL))) } }, border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary)) {
                Text(btn, fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold)
            }
        }
    }
}

@Composable
fun PhotoImage(drawable: String, contentDescription: String?, modifier: Modifier = Modifier, contentScale: ContentScale = ContentScale.Crop) {
    val context = LocalContext.current
    val resId = remember(drawable) { context.resources.getIdentifier(drawable, "drawable", context.packageName) }
    if (resId == 0) Box(modifier = modifier.background(MaterialTheme.colorScheme.surfaceVariant), contentAlignment = Alignment.Center) { Text("Slot: $drawable", style = MaterialTheme.typography.labelMedium, modifier = Modifier.padding(8.dp)) }
    else AsyncImage(model = resId, contentDescription = contentDescription, modifier = modifier, contentScale = contentScale)
}

@Composable fun PaperCard(modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    Surface(modifier = modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp), color = HeritageCream, contentColor = HeritageInk) { Column(modifier = Modifier.padding(16.dp), content = content) }
}
@Composable fun StatusChip(status: Status, lang: Lang) {
    val c = when (status) { Status.DOCUMENTED -> Color(0xFF3E6B45); Status.ORAL -> Color(0xFF7A5C1E); Status.VERIFY -> Color(0xFF9A3B22) }
    Surface(shape = RoundedCornerShape(50), border = BorderStroke(1.dp, c), color = Color.Transparent) { Text(status.label[lang], style = MaterialTheme.typography.labelSmall, color = c, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)) }
}
@Composable fun SectionCard(section: Section, lang: Lang) {
    PaperCard {
        if (section.heading[lang].isNotBlank()) { Text(section.heading[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(6.dp)) }
        StatusChip(section.status, lang); Spacer(Modifier.height(10.dp)); Text(section.body[lang], style = MaterialTheme.typography.bodyLarge, color = HeritageInk)
        section.sources.forEach { Spacer(Modifier.height(6.dp)); Text("• $it", style = MaterialTheme.typography.labelMedium, color = HeritageInk.copy(alpha = 0.75f)) }
    }
}
@Composable fun SectionHeader(title: String, modifier: Modifier = Modifier) {
    Column(modifier = modifier.padding(start = 20.dp, end = 20.dp, top = 24.dp, bottom = 8.dp)) { Text(title, style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary); GoldRule() }
}
@Composable fun GoldRule(modifier: Modifier = Modifier) { HorizontalDivider(modifier = modifier.width(72.dp).padding(vertical = 8.dp), thickness = 2.dp, color = MaterialTheme.colorScheme.primary) }
@Composable fun ArticleCard(title: String, subtitle: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Card(onClick = onClick, modifier = modifier.fillMaxWidth(), colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface)) {
        Column(modifier = Modifier.padding(16.dp)) { Text(title, style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary, maxLines = 2, overflow = TextOverflow.Ellipsis); Spacer(Modifier.height(6.dp)); Text(subtitle, style = MaterialTheme.typography.bodyMedium, maxLines = 3, overflow = TextOverflow.Ellipsis) }
    }
}
@Composable fun LoadingBox() { Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = MaterialTheme.colorScheme.primary) } }
@Composable fun ErrorBox(message: String, actionLabel: String, onAction: () -> Unit) {
    Column(Modifier.fillMaxSize().padding(24.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) { Text(message, style = MaterialTheme.typography.titleMedium, textAlign = TextAlign.Center); Spacer(Modifier.height(16.dp)); Button(onClick = onAction) { Text(actionLabel) } }
}
EOF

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
    val intro = Content.article("intro"); val culture = Content.article("culture"); val stories = Content.articles.filter { it.category == Category.STORIES }; val photos = Content.photos.filter { it.identityConfirmed }
    LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
        item {
            Box(Modifier.fillMaxWidth().height(360.dp)) {
                PhotoImage("rajabati_01", UI.appName[lang], Modifier.fillMaxSize())
                Box(Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color.Transparent, HeritageCharcoal.copy(alpha = 0.95f)))))
                Column(Modifier.align(Alignment.BottomStart).padding(20.dp)) {
                    Text(UI.appName[lang], style = MaterialTheme.typography.headlineLarge, color = MaterialTheme.colorScheme.primary)
                    Text(UI.subtitle[lang], style = MaterialTheme.typography.titleMedium, color = HeritageMist)
                    Spacer(Modifier.height(4.dp)); Text(UI.tagline[lang], style = MaterialTheme.typography.bodyMedium, color = HeritageMist.copy(alpha = 0.8f)); Spacer(Modifier.height(14.dp))
                    Button(onClick = { onOpenArticle("history") }) { Text(UI.exploreHistory[lang]) }
                }
            }
        }
        item { Column(Modifier.padding(horizontal = 20.dp, vertical = 12.dp)) { intro?.sections?.firstOrNull()?.let { SectionCard(it, lang) } } }
        item { SectionHeader(UI.featuredPlaces[lang]) }
        item {
            LazyRow(contentPadding = PaddingValues(horizontal = 20.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                items(Content.places) { place ->
                    Card(onClick = { onOpenPlace(place.id) }, modifier = Modifier.width(220.dp), colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface)) {
                        Column { PhotoImage(place.photoIds.firstOrNull() ?: "rajabati_01", place.name[lang], Modifier.fillMaxWidth().height(120.dp)); Text(place.name[lang], style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary, maxLines = 2, overflow = TextOverflow.Ellipsis, modifier = Modifier.padding(12.dp)) }
                    }
                }
            }
        }
        item { SectionHeader(UI.featuredPhotos[lang]) }
        item {
            LazyRow(contentPadding = PaddingValues(horizontal = 20.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                items(photos) { photo -> PhotoImage(photo.drawable, photo.caption[lang], Modifier.width(160.dp).height(120.dp).clip(RoundedCornerShape(10.dp)).clickable { onOpenPhoto(photo.id) }) }
            }
        }
        item { SectionHeader(UI.latestStories[lang]) }
        items(stories) { s -> ArticleCard(s.title[lang], s.intro[lang], { onOpenArticle(s.id) }, Modifier.padding(horizontal = 20.dp, vertical = 6.dp)) }
        item { Button(onClick = onOpenStories, modifier = Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) { Text(UI.stories[lang]) } }
        item { SectionHeader(UI.culturalHighlights[lang]) }
        item { ArticleCard(culture?.title?.get(lang).orEmpty(), culture?.intro?.get(lang).orEmpty(), { onOpenArticle("culture") }, Modifier.padding(horizontal = 20.dp)) }
        item { CreatorContactCard(lang, Modifier.padding(horizontal = 20.dp, vertical = 20.dp)) }
    }
}
EOF
