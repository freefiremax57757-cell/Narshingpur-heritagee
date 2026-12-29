#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/theme/Theme.kt" <<'EOF'
package com.narshingpur.heritage.ui.theme
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.*
import androidx.compose.ui.unit.sp
import com.narshingpur.heritage.data.AccentTheme

val HeritageCharcoal = Color(0xFF12110F)
val HeritageGold = Color(0xFFC9A227)
val HeritageGoldDeep = Color(0xFF8A6A1F)
val HeritageCream = Color(0xFFF3E9D2)
val HeritageInk = Color(0xFF2A2620)
val HeritageMist = Color(0xFFEDE6D6)

val LocalGlassMode = compositionLocalOf { true }
val LocalAccentTheme = compositionLocalOf { AccentTheme.GOLD }
val LocalIsDarkTheme = compositionLocalOf { true }
val LocalAutoAmbient = compositionLocalOf { true }

private val HeritageTypography = Typography(
    headlineLarge = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.Bold, fontSize = 34.sp, lineHeight = 40.sp),
    headlineMedium = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.Bold, fontSize = 26.sp, lineHeight = 32.sp),
    titleLarge = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold, fontSize = 21.sp, lineHeight = 27.sp),
    titleMedium = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold, fontSize = 16.sp, lineHeight = 22.sp),
)

@Composable
fun HeritageTheme(darkTheme: Boolean = isSystemInDarkTheme(), accent: AccentTheme = AccentTheme.GOLD, glassMode: Boolean = true, autoAmbient: Boolean = true, content: @Composable () -> Unit) {
    val p = Color(if (darkTheme) accent.darkHex else accent.lightHex)
    val scheme = if (darkTheme) darkColorScheme(primary = p, onPrimary = HeritageCharcoal, background = HeritageCharcoal, onBackground = HeritageMist, surface = Color(0xFF1E1C18), onSurface = HeritageMist, surfaceVariant = Color(0xFF2E2A24), onSurfaceVariant = Color(0xFFCFC6B0))
    else lightColorScheme(primary = p, onPrimary = Color.White, background = Color(0xFFF4EFE4), onBackground = HeritageInk, surface = Color(0xFFFBF6E9), onSurface = HeritageInk, surfaceVariant = Color(0xFFE8DCC0), onSurfaceVariant = Color(0xFF4A4336))
    CompositionLocalProvider(LocalGlassMode provides glassMode, LocalAccentTheme provides accent, LocalIsDarkTheme provides darkTheme, LocalAutoAmbient provides autoAmbient) {
        MaterialTheme(colorScheme = scheme, typography = HeritageTypography, content = content)
    }
}
EOF

cat > "$PKG/MainActivity.kt" <<'EOF'
package com.narshingpur.heritage
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.getValue
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.narshingpur.heritage.data.ThemeMode
import com.narshingpur.heritage.ui.*
import com.narshingpur.heritage.ui.components.LoadingBox
import com.narshingpur.heritage.ui.navigation.HeritageApp
import com.narshingpur.heritage.ui.theme.HeritageTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen(); super.onCreate(savedInstanceState); enableEdgeToEdge()
        val repository = (application as HeritageApplication).repository
        setContent {
            val vm: AppViewModel = viewModel(factory = AppViewModelFactory(repository))
            val state by vm.uiState.collectAsStateWithLifecycle()
            val dark = when (state.themeMode) { ThemeMode.DARK -> true; ThemeMode.LIGHT -> false; ThemeMode.SYSTEM -> isSystemInDarkTheme() }
            HeritageTheme(dark, state.accentTheme, state.glassMode, state.autoAmbient) {
                if (state.loaded) HeritageApp(vm, state) else LoadingBox()
            }
        }
    }
}
EOF

cat > "$PKG/ui/components/Components.kt" <<'EOF'
package com.narshingpur.heritage.ui.components
import android.content.*
import android.net.Uri
import androidx.compose.animation.*
import androidx.compose.animation.core.*
import androidx.compose.foundation.*
import androidx.compose.foundation.interaction.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.*
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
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
fun SyncAmbientWithPhoto(drawable: String) {
    val context = LocalContext.current
    val auto = LocalAutoAmbient.current
    LaunchedEffect(drawable, auto) { if (auto) AmbientController.updateFromDrawable(context, drawable) }
}

@Composable
fun AmbientLightBackground(content: @Composable BoxScope.() -> Unit) {
    val accent = LocalAccentTheme.current; val dark = LocalIsDarkTheme.current; val glass = LocalGlassMode.current; val auto = LocalAutoAmbient.current
    val imgCols by AmbientController.colors.collectAsState()
    val target1 = if (auto && imgCols != null) imgCols!!.primary else Color(accent.glowHex)
    val target2 = if (auto && imgCols != null) imgCols!!.secondary else MaterialTheme.colorScheme.primary
    val glow1 by animateColorAsState(target1, tween(950), label = "g1")
    val glow2 by animateColorAsState(target2, tween(950), label = "g2")
    val inf = rememberInfiniteTransition(label = "ambient")
    val p1 by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(9000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "o1")
    val p2 by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(13000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "o2")

    Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background)) {
        if (glass) {
            Canvas(Modifier.fillMaxSize().blur(48.dp, BlurredEdgeTreatment.Unbounded)) {
                val w = size.width; val h = size.height
                val c1 = Offset(w * (0.15f + 0.60f * p1), h * (0.12f + 0.24f * p2))
                val c2 = Offset(w * (0.86f - 0.55f * p2), h * (0.80f - 0.26f * p1))
                val c3 = Offset(w * (0.5f + 0.22f * (p1 - 0.5f)), h * 0.48f)
                drawCircle(Brush.radialGradient(listOf(glow1.copy(if (dark) 0.42f else 0.30f), Color.Transparent), c1, w * 0.72f), w * 0.72f, c1)
                drawCircle(Brush.radialGradient(listOf(glow2.copy(if (dark) 0.36f else 0.24f), Color.Transparent), c2, w * 0.78f), w * 0.78f, c2)
                drawCircle(Brush.radialGradient(listOf(glow1.copy(if (dark) 0.16f else 0.12f), Color.Transparent), c3, w * 0.60f), w * 0.60f, c3)
            }
        }
        content()
    }
}

@Composable
fun LiquidGlassSurface(modifier: Modifier = Modifier, shape: Shape = RoundedCornerShape(22.dp), onClick: (() -> Unit)? = null, content: @Composable ColumnScope.() -> Unit) {
    val glass = LocalGlassMode.current; val dark = LocalIsDarkTheme.current; val primary = MaterialTheme.colorScheme.primary
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(if (pressed && onClick != null) 0.968f else 1f, spring(Spring.DampingRatioMediumBouncy, Spring.StiffnessMedium), label = "squish")

    val baseBrush = if (glass) {
        if (dark) Brush.linearGradient(listOf(Color.White.copy(0.14f), Color(0xFF1F1D19).copy(0.46f), primary.copy(0.12f)), Offset.Zero, Offset(900f, 900f))
        else Brush.linearGradient(listOf(Color.White.copy(0.68f), Color(0xFFF6EFE0).copy(0.42f), primary.copy(0.10f)), Offset.Zero, Offset(900f, 900f))
    } else Brush.linearGradient(listOf(MaterialTheme.colorScheme.surface, MaterialTheme.colorScheme.surface))

    val causticSheen = Brush.linearGradient(listOf(Color.White.copy(if (dark) 0.18f else 0.48f), Color.Transparent, Color.White.copy(if (dark) 0.05f else 0.18f)), Offset.Zero, Offset(450f, 600f))
    val rim = if (glass) Brush.linearGradient(listOf(Color.White.copy(if (dark) 0.62f else 0.92f), primary.copy(0.48f), Color.Cyan.copy(0.20f), Color.White.copy(0.18f)))
    else Brush.linearGradient(listOf(primary.copy(0.25f), primary.copy(0.25f)))

    Box(
        modifier = modifier.graphicsLayer { scaleX = scale; scaleY = scale }.clip(shape).background(baseBrush)
            .then(if (glass) Modifier.background(causticSheen) else Modifier).border(1.3.dp, rim, shape)
            .then(if (onClick != null) Modifier.clickable(interactionSource = interaction, indication = null) { SoundFx.tap(); onClick() } else Modifier)
    ) { Column(content = content) }
}

@Composable fun WatermarkTag(modifier: Modifier = Modifier, color: Color = MaterialTheme.colorScheme.primary) {
    Text("✦  $CREATOR_HANDLE  ✦", style = MaterialTheme.typography.titleMedium.copy(fontFamily = FontFamily.Serif, fontStyle = FontStyle.Italic, fontWeight = FontWeight.Bold, letterSpacing = 2.sp), color = color, modifier = modifier)
}

@Composable fun CreatorContactCard(lang: Lang, modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val prompt = when (lang) { Lang.ODIA -> "କୌଣସି ପ୍ରଶ୍ନ ପାଇଁ ଯୋଗାଯୋଗ କରନ୍ତୁ:"; Lang.HINDI -> "किसी भी प्रश्न के लिए जुड़ें:"; Lang.HINGLISH -> "Kisi bhi sawaal ke liye connect karein:" }
    val btn = when (lang) { Lang.ODIA -> "Instagram ରେ ପଚାରନ୍ତୁ ($CREATOR_HANDLE)"; Lang.HINDI -> "Instagram पर पूछें ($CREATOR_HANDLE)"; Lang.HINGLISH -> "Instagram par poochein ($CREATOR_HANDLE)" }
    LiquidGlassSurface(modifier = modifier.fillMaxWidth()) {
        Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            WatermarkTag(); Spacer(Modifier.height(6.dp)); Text(prompt, style = MaterialTheme.typography.bodyMedium, textAlign = TextAlign.Center); Spacer(Modifier.height(10.dp))
            OutlinedButton({ SoundFx.chime(); runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(CREATOR_INSTAGRAM_URL))) } }, border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary)) {
                Text(btn, fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold)
            }
        }
    }
}

@Composable fun PhotoImage(drawable: String, contentDescription: String?, modifier: Modifier = Modifier, contentScale: ContentScale = ContentScale.Crop) {
    val context = LocalContext.current
    val resId = remember(drawable) { context.resources.getIdentifier(drawable, "drawable", context.packageName) }
    if (resId == 0) Box(modifier.background(MaterialTheme.colorScheme.surfaceVariant), contentAlignment = Alignment.Center) { Text("Slot: $drawable", style = MaterialTheme.typography.labelMedium, modifier = Modifier.padding(8.dp)) }
    else AsyncImage(model = resId, contentDescription = contentDescription, modifier = modifier, contentScale = contentScale)
}

@Composable fun PaperCard(modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    val glass = LocalGlassMode.current
    Surface(modifier = modifier.fillMaxWidth().animateContentSize(), shape = RoundedCornerShape(18.dp), color = HeritageCream.copy(alpha = if (glass) 0.88f else 1f), contentColor = HeritageInk, border = BorderStroke(1.dp, Color.White.copy(0.55f))) {
        Column(Modifier.padding(16.dp), content = content)
    }
}
@Composable fun StatusChip(status: Status, lang: Lang) {
    val c = when (status) { Status.DOCUMENTED -> Color(0xFF3E6B45); Status.ORAL -> Color(0xFF7A5C1E); Status.VERIFY -> Color(0xFF9A3B22) }
    Surface(shape = RoundedCornerShape(50), border = BorderStroke(1.dp, c), color = Color.Transparent) { Text(status.label[lang], style = MaterialTheme.typography.labelSmall, color = c, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp)) }
}
@Composable fun SectionCard(section: Section, lang: Lang) {
    PaperCard {
        if (section.heading[lang].isNotBlank()) { Text(section.heading[lang], style = MaterialTheme.typography.titleMedium, color = HeritageInk); Spacer(Modifier.height(6.dp)) }
        StatusChip(section.status, lang); Spacer(Modifier.height(10.dp)); Text(section.body[lang], style = MaterialTheme.typography.bodyLarge, color = HeritageInk)
        section.sources.forEach { Spacer(Modifier.height(6.dp)); Text("• $it", style = MaterialTheme.typography.labelMedium, color = HeritageInk.copy(0.75f)) }
    }
}
@Composable fun SectionHeader(title: String, modifier: Modifier = Modifier) { Column(modifier.padding(start = 20.dp, end = 20.dp, top = 24.dp, bottom = 8.dp)) { Text(title, style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary); GoldRule() } }
@Composable fun GoldRule(modifier: Modifier = Modifier) { HorizontalDivider(modifier.width(72.dp).padding(vertical = 8.dp), thickness = 2.dp, color = MaterialTheme.colorScheme.primary) }
@Composable fun ArticleCard(title: String, subtitle: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    LiquidGlassSurface(modifier = modifier.fillMaxWidth(), onClick = onClick) {
        Column(Modifier.padding(16.dp)) { Text(title, style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary, maxLines = 2, overflow = TextOverflow.Ellipsis); if (subtitle.isNotBlank()) { Spacer(Modifier.height(6.dp)); Text(subtitle, style = MaterialTheme.typography.bodyMedium, maxLines = 3, overflow = TextOverflow.Ellipsis) } }
    }
}
@Composable fun LoadingBox() { Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = MaterialTheme.colorScheme.primary) } }
@Composable fun ErrorBox(message: String, actionLabel: String, onAction: () -> Unit) {
    Column(Modifier.fillMaxSize().padding(24.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) { Text(message, style = MaterialTheme.typography.titleMedium, textAlign = TextAlign.Center); Spacer(Modifier.height(16.dp)); Button(onAction) { Text(actionLabel) } }
}
EOF
