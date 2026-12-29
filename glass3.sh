#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/components/Components.kt" <<'EOF'
package com.narshingpur.heritage.ui.components
import android.content.*
import android.net.Uri
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.*
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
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
fun AmbientLightBackground(content: @Composable BoxScope.() -> Unit) {
    val accent = LocalAccentTheme.current; val dark = LocalIsDarkTheme.current; val glass = LocalGlassMode.current
    val inf = rememberInfiniteTransition(label = "ambient")
    val p1 by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(9000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "o1")
    val p2 by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(12000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "o2")
    val glow1 = Color(accent.glowHex); val glow2 = MaterialTheme.colorScheme.primary
    Box(Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background)) {
        if (glass) {
            Canvas(Modifier.fillMaxSize()) {
                val w = size.width; val h = size.height
                val c1 = Offset(w * (0.18f + 0.58f * p1), h * (0.14f + 0.22f * p2))
                val c2 = Offset(w * (0.85f - 0.52f * p2), h * (0.82f - 0.28f * p1))
                drawCircle(Brush.radialGradient(listOf(glow1.copy(alpha = if (dark) 0.26f else 0.18f), Color.Transparent), c1, w * 0.78f), w * 0.78f, c1)
                drawCircle(Brush.radialGradient(listOf(glow2.copy(alpha = if (dark) 0.20f else 0.14f), Color.Transparent), c2, w * 0.85f), w * 0.85f, c2)
            }
        }
        content()
    }
}

@Composable
fun LiquidGlassSurface(modifier: Modifier = Modifier, shape: Shape = RoundedCornerShape(20.dp), onClick: (() -> Unit)? = null, content: @Composable ColumnScope.() -> Unit) {
    val glass = LocalGlassMode.current; val dark = LocalIsDarkTheme.current; val primary = MaterialTheme.colorScheme.primary
    val bgBrush = if (glass) {
        if (dark) Brush.linearGradient(listOf(Color(0xFF2D2A24).copy(0.68f), Color(0xFF1D1B17).copy(0.52f), primary.copy(0.10f)))
        else Brush.linearGradient(listOf(Color.White.copy(0.76f), Color(0xFFF6EFE0).copy(0.58f), primary.copy(0.08f)))
    } else Brush.linearGradient(listOf(MaterialTheme.colorScheme.surface, MaterialTheme.colorScheme.surface))
    val rim = if (glass) Brush.linearGradient(listOf(Color.White.copy(if (dark) 0.36f else 0.75f), primary.copy(0.35f), Color.White.copy(0.08f)))
    else Brush.linearGradient(listOf(primary.copy(0.25f), primary.copy(0.25f)))
    Box(
        modifier = modifier.clip(shape).background(bgBrush).border(1.dp, rim, shape)
            .then(if (onClick != null) Modifier.clickable { SoundFx.tap(); onClick() } else Modifier)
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
            OutlinedButton(onClick = { SoundFx.chime(); runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(CREATOR_INSTAGRAM_URL))) } }, border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary)) {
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
    Surface(modifier = modifier.fillMaxWidth().animateContentSize(), shape = RoundedCornerShape(16.dp), color = HeritageCream.copy(alpha = if (glass) 0.90f else 1f), contentColor = HeritageInk, border = BorderStroke(1.dp, MaterialTheme.colorScheme.primary.copy(0.45f))) {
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

@Composable fun SectionHeader(title: String, modifier: Modifier = Modifier) {
    Column(modifier.padding(start = 20.dp, end = 20.dp, top = 24.dp, bottom = 8.dp)) { Text(title, style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary); GoldRule() }
}
@Composable fun GoldRule(modifier: Modifier = Modifier) { HorizontalDivider(modifier.width(72.dp).padding(vertical = 8.dp), thickness = 2.dp, color = MaterialTheme.colorScheme.primary) }
@Composable fun ArticleCard(title: String, subtitle: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    LiquidGlassSurface(modifier = modifier.fillMaxWidth(), onClick = onClick) {
        Column(Modifier.padding(16.dp)) { Text(title, style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary, maxLines = 2, overflow = TextOverflow.Ellipsis); Spacer(Modifier.height(6.dp)); Text(subtitle, style = MaterialTheme.typography.bodyMedium, maxLines = 3, overflow = TextOverflow.Ellipsis) }
    }
}
@Composable fun LoadingBox() { Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = MaterialTheme.colorScheme.primary) } }
@Composable fun ErrorBox(message: String, actionLabel: String, onAction: () -> Unit) {
    Column(Modifier.fillMaxSize().padding(24.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) { Text(message, style = MaterialTheme.typography.titleMedium, textAlign = TextAlign.Center); Spacer(Modifier.height(16.dp)); Button(onAction) { Text(actionLabel) } }
}
EOF
