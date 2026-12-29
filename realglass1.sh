#!/usr/bin/env bash
set -euo pipefail
sed -i -E 's/versionCode = [0-9]+/versionCode = 4/; s/versionName = "[^"]+"/versionName = "1.3.0"/' app/build.gradle.kts
mkdir -p app/src/main/res/xml

cat > app/src/main/res/xml/file_paths.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<paths><files-path name="uploads" path="uploads/" /></paths>
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application android:name=".HeritageApplication" android:allowBackup="true"
        android:icon="@mipmap/ic_launcher" android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round" android:supportsRtl="true"
        android:theme="@style/Theme.Heritage.Splash">
        <provider android:name="androidx.core.content.FileProvider" android:authorities="${applicationId}.fileprovider" android:exported="false" android:grantUriPermissions="true">
            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/file_paths" />
        </provider>
        <activity android:name=".MainActivity" android:exported="true" android:theme="@style/Theme.Heritage.Splash">
            <intent-filter><action android:name="android.intent.action.MAIN" /><category android:name="android.intent.category.LAUNCHER" /></intent-filter>
        </activity>
    </application>
</manifest>
EOF

PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/AppPreferences.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import androidx.datastore.preferences.core.*
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.map

private val Context.settingsStore by preferencesDataStore(name = "settings")
class AppPreferences(private val context: Context) {
    private val langK = stringPreferencesKey("language"); private val themeK = stringPreferencesKey("theme")
    private val accentK = stringPreferencesKey("accent_theme"); private val glassK = booleanPreferencesKey("glass_mode")
    private val soundK = booleanPreferencesKey("sound_enabled"); private val autoAmbK = booleanPreferencesKey("auto_ambient")
    val language = context.settingsStore.data.map { Lang.fromCode(it[langK]) }
    val themeMode = context.settingsStore.data.map { ThemeMode.fromKey(it[themeK]) }
    val accentTheme = context.settingsStore.data.map { AccentTheme.fromKey(it[accentK]) }
    val glassMode = context.settingsStore.data.map { it[glassK] ?: true }
    val soundEnabled = context.settingsStore.data.map { it[soundK] ?: true }
    val autoAmbient = context.settingsStore.data.map { it[autoAmbK] ?: true }
    suspend fun setLanguage(l: Lang) { context.settingsStore.edit { it[langK] = l.code } }
    suspend fun setThemeMode(m: ThemeMode) { context.settingsStore.edit { it[themeK] = m.key } }
    suspend fun setAccentTheme(a: AccentTheme) { context.settingsStore.edit { it[accentK] = a.key } }
    suspend fun setGlassMode(g: Boolean) { context.settingsStore.edit { it[glassK] = g } }
    suspend fun setSoundEnabled(s: Boolean) { context.settingsStore.edit { it[soundK] = s } }
    suspend fun setAutoAmbient(a: Boolean) { context.settingsStore.edit { it[autoAmbK] = a } }
}
EOF

cat > "$PKG/ui/theme/ImagePalette.kt" <<'EOF'
package com.narshingpur.heritage.ui.theme
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import androidx.compose.ui.graphics.Color
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.*
import java.io.File
import java.net.URL

data class AmbientColors(val primary: Color, val secondary: Color)

object AmbientController {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val _colors = MutableStateFlow<AmbientColors?>(null)
    val colors: StateFlow<AmbientColors?> = _colors.asStateFlow()
    private val cache = mutableMapOf<String, AmbientColors>()

    fun updateFromDrawable(context: Context, drawableName: String) {
        cache[drawableName]?.let { _colors.value = it; return }
        scope.launch {
            runCatching {
                val id = context.resources.getIdentifier(drawableName, "drawable", context.packageName)
                if (id == 0) return@runCatching
                val opts = BitmapFactory.Options().apply { inSampleSize = 16 }
                val bmp = BitmapFactory.decodeResource(context.resources, id, opts) ?: return@runCatching
                extract(bmp).also { cache[drawableName] = it; _colors.value = it }
                bmp.recycle()
            }
        }
    }

    fun updateFromSource(pathOrUrl: String) {
        cache[pathOrUrl]?.let { _colors.value = it; return }
        scope.launch(Dispatchers.IO) {
            runCatching {
                val opts = BitmapFactory.Options().apply { inSampleSize = 16 }
                val bmp = if (pathOrUrl.startsWith("http")) URL(pathOrUrl).openStream().use { BitmapFactory.decodeStream(it, null, opts) }
                else BitmapFactory.decodeFile(File(pathOrUrl).absolutePath, opts)
                if (bmp != null) { extract(bmp).also { cache[pathOrUrl] = it; _colors.value = it }; bmp.recycle() }
            }
        }
    }

    private fun extract(bmp: Bitmap): AmbientColors {
        var best1: Int? = null; var score1 = -1f
        var best2: Int? = null; var score2 = -1f
        val hsv = FloatArray(3)
        for (y in 0 until bmp.height step 2) {
            for (x in 0 until bmp.width step 2) {
                val px = bmp.getPixel(x, y)
                android.graphics.Color.colorToHSV(px, hsv)
                val sat = hsv[1]; val v = hsv[2]
                if (v < 0.18f || (v > 0.94f && sat < 0.12f)) continue
                val score = sat * 2f + (if (v in 0.3f..0.85f) 1f else 0.3f)
                if (y < bmp.height / 2) { if (score > score1) { score1 = score; best1 = px } }
                else { if (score > score2) { score2 = score; best2 = px } }
            }
        }
        val c1 = best1?.let { Color(it) } ?: HeritageGold
        val c2 = best2?.let { Color(it) } ?: c1
        return AmbientColors(c1, c2)
    }
}
EOF
