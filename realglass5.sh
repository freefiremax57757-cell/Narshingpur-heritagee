#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/ui/screens/GalleryScreens.kt" <<'EOF'
package com.narshingpur.heritage.ui.screens
import android.content.Intent
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.lazy.grid.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.core.content.FileProvider
import coil.compose.AsyncImage
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.*
import com.narshingpur.heritage.ui.theme.*
import java.io.File

@Composable
fun GalleryScreen(lang: Lang, communityPhotos: List<CommunityPhoto>, onRefreshCommunity: () -> Unit, onOpenPhoto: (String) -> Unit, onOpenCommunityPhoto: (String) -> Unit, onOpenUpload: () -> Unit) {
    var filter by remember { mutableStateOf<PhotoCategory?>(null) }
    val photos = Content.photos.filter { filter == null || it.category == filter }
    val comm = communityPhotos.filter { filter == null || it.category == filter }
    Box(Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize()) {
            Row(Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 4.dp), verticalAlignment = Alignment.CenterVertically) {
                LazyRow(Modifier.weight(1f), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    item { FilterChip(filter == null, { SoundFx.tap(); filter = null }, { Text(UI.allCategories[lang]) }) }
                    items(PhotoCategory.entries) { c -> FilterChip(filter == c, { SoundFx.tap(); filter = c }, { Text(c.label[lang]) }) }
                }
                IconButton({ SoundFx.tap(); onRefreshCommunity() }) { Icon(Icons.Filled.Refresh, "Sync") }
            }
            LazyVerticalGrid(columns = GridCells.Adaptive(150.dp), contentPadding = PaddingValues(start = 12.dp, end = 12.dp, top = 8.dp, bottom = 90.dp), verticalArrangement = Arrangement.spacedBy(12.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                items(comm, key = { it.id }) { cp ->
                    LiquidGlassSurface(Modifier.fillMaxWidth(), RoundedCornerShape(14.dp), onClick = { onOpenCommunityPhoto(cp.id) }) {
                        AsyncImage(model = if (cp.isRemote) cp.source else File(cp.source), contentDescription = cp.title, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxWidth().aspectRatio(1f))
                        Text("${cp.title} • ${cp.author}", style = MaterialTheme.typography.labelSmall, maxLines = 2, modifier = Modifier.padding(8.dp))
                    }
                }
                items(photos, key = { it.id }) { p ->
                    LiquidGlassSurface(Modifier.fillMaxWidth(), RoundedCornerShape(14.dp), onClick = { onOpenPhoto(p.id) }) {
                        PhotoImage(p.drawable, p.caption[lang], Modifier.fillMaxWidth().aspectRatio(1f))
                        Text(p.caption[lang], style = MaterialTheme.typography.labelSmall, maxLines = 2, modifier = Modifier.padding(8.dp))
                    }
                }
            }
        }
        FloatingActionButton(onClick = { SoundFx.tap(); onOpenUpload() }, modifier = Modifier.align(Alignment.BottomEnd).padding(18.dp), containerColor = MaterialTheme.colorScheme.primary) {
            Icon(Icons.Filled.Add, contentDescription = "Upload Photo", tint = MaterialTheme.colorScheme.onPrimary)
        }
    }
}

@Composable
fun UploadPhotoScreen(lang: Lang, onSave: (Uri, String, String, PhotoCategory) -> CommunityPhoto?, onDone: () -> Unit) {
    val context = LocalContext.current
    var pickedUri by remember { mutableStateOf<Uri?>(null) }; var title by remember { mutableStateOf("") }
    var author by remember { mutableStateOf("@") }; var category by remember { mutableStateOf(PhotoCategory.LOCATIONS) }
    var saved by remember { mutableStateOf<CommunityPhoto?>(null) }
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri -> pickedUri = uri; saved = null }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        LiquidGlassSurface(Modifier.fillMaxWidth()) {
            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text(L("ଫଟୋ ଅପଲୋଡ୍ କରନ୍ତୁ", "फ़ोटो अपलोड करें", "Upload Heritage Photo", "Upload Photo")[lang], style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.primary)
                Button({ SoundFx.tap(); picker.launch("image/*") }, Modifier.fillMaxWidth()) { Text(L("ଗ୍ୟାଲେରୀରୁ ଫଟୋ ବାଛନ୍ତୁ", "गैलरी से फ़ोटो चुनें", "Gallery se Photo Chunein", "Pick Photo")[lang]) }
                pickedUri?.let { AsyncImage(it, null, Modifier.fillMaxWidth().height(200.dp).clip(RoundedCornerShape(14.dp)), contentScale = ContentScale.Crop) }
                OutlinedTextField(title, { title = it }, label = { Text(L("ସ୍ଥାନ / ବିଷୟ ନାମ", "स्थान / शीर्षक", "Place / Title", "Title")[lang]) }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(author, { author = it }, label = { Text(L("ଆପଣଙ୍କ ନାମ / @Handle", "आपका नाम / @Handle", "Your Name / @Handle", "Your Name")[lang]) }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) { items(PhotoCategory.entries) { c -> FilterChip(category == c, { SoundFx.tap(); category = c }, { Text(c.label[lang]) }) } }
                Button(onClick = { pickedUri?.let { saved = onSave(it, title, author, category) } }, enabled = pickedUri != null && title.isNotBlank(), modifier = Modifier.fillMaxWidth()) {
                    Text(L("ଗ୍ୟାଲେରୀରେ ଯୋଡ଼ନ୍ତୁ", "गैलरी में जोड़ें", "Save to Gallery", "Save to Gallery")[lang])
                }
                saved?.let { cp ->
                    Text(L("ଆପଣଙ୍କ ଗ୍ୟାଲେରୀରେ ଯୋଡ଼ାଗଲା! ସବୁ ବ୍ୟବହାରକାରୀଙ୍କ ପାଇଁ ପ୍ରକାଶ କରିବାକୁ ସେୟାର୍ କରନ୍ତୁ:", "आपकी गैलरी में सहेजा गया! सभी के लिए जोड़ने हेतु साझा करें:", "Gallery mein save ho gaya! Sabke liye add karne ke liye Share karein:", "Saved! Share with @Keshavv_patra to publish to everyone:")[lang], style = MaterialTheme.typography.bodyMedium)
                    OutlinedButton(onClick = {
                        SoundFx.chime()
                        runCatching {
                            val shareUri = FileProvider.getUriForFile(context, "${context.packageName}.fileprovider", File(cp.source))
                            val i = Intent(Intent.ACTION_SEND).apply {
                                type = "image/*"; putExtra(Intent.EXTRA_STREAM, shareUri)
                                putExtra(Intent.EXTRA_TEXT, "Narshingpur Photo Submission\nTitle: ${cp.title}\nCategory: ${cp.category.name}\nBy: ${cp.author}")
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            context.startActivity(Intent.createChooser(i, "Submit Photo"))
                        }
                    }, modifier = Modifier.fillMaxWidth()) { Text(L("ସମସ୍ତଙ୍କ ପାଇଁ ପଠାନ୍ତୁ (Share)", "सभी के लिए भेजें (Share)", "Submit for Everyone (Share)", "Submit for Everyone")[lang]) }
                    TextButton(onClick = onDone, modifier = Modifier.align(Alignment.End)) { Text(UI.close[lang]) }
                }
            }
        }
    }
}

@Composable
fun PhotoViewerScreen(photo: Photo, lang: Lang, onBack: () -> Unit) {
    SyncAmbientWithPhoto(photo.drawable)
    ZoomViewerBox(photo.drawable, photo.caption[lang].takeIf { photo.identityConfirmed }, onBack) { model, desc, mod -> PhotoImage(model as String, desc, mod, ContentScale.Fit) }
}

@Composable
fun CommunityPhotoViewerScreen(photo: CommunityPhoto, onBack: () -> Unit) {
    LaunchedEffect(photo.source) { AmbientController.updateFromSource(photo.source) }
    ZoomViewerBox(if (photo.isRemote) photo.source else File(photo.source), "${photo.title} — ${photo.author}", onBack) { model, desc, mod -> AsyncImage(model, desc, mod, contentScale = ContentScale.Fit) }
}

@Composable
private fun ZoomViewerBox(model: Any, caption: String?, onBack: () -> Unit, img: @Composable (Any, String?, Modifier) -> Unit) {
    var scale by remember { mutableFloatStateOf(1f) }; var offset by remember { mutableStateOf(Offset.Zero) }
    Box(Modifier.fillMaxSize().background(Color.Black).pointerInput(Unit) { detectTransformGestures { _, pan, zoom, _ -> scale = (scale * zoom).coerceIn(1f, 5f); offset = if (scale > 1f) offset + pan else Offset.Zero } }, contentAlignment = Alignment.Center) {
        img(model, caption, Modifier.fillMaxSize().graphicsLayer(scaleX = scale, scaleY = scale, translationX = offset.x, translationY = offset.y))
        IconButton(onClick = { SoundFx.tap(); onBack() }, modifier = Modifier.align(Alignment.TopStart).padding(8.dp)) { Icon(Icons.AutoMirrored.Filled.ArrowBack, "Back", tint = Color.White) }
        WatermarkTag(color = Color.White.copy(0.75f), modifier = Modifier.align(Alignment.TopEnd).padding(16.dp))
        if (!caption.isNullOrBlank()) Text(caption, style = MaterialTheme.typography.bodyMedium, color = Color.White, textAlign = TextAlign.Center, modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth().background(Color.Black.copy(0.55f)).padding(16.dp))
    }
}
EOF
