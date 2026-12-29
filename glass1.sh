#!/usr/bin/env bash
set -euo pipefail
sed -i -E 's/versionCode = [0-9]+/versionCode = 3/; s/versionName = "[^"]+"/versionName = "1.2.0"/' app/build.gradle.kts
PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/Language.kt" <<'EOF'
package com.narshingpur.heritage.data
enum class Lang(val code: String, val nativeName: String) {
    ODIA("or", "ଓଡ଼ିଆ"), HINDI("hi", "हिन्दी"), HINGLISH("hg", "Hinglish");
    companion object { fun fromCode(code: String?) = entries.firstOrNull { it.code == code } ?: ODIA }
}
enum class ThemeMode(val key: String) {
    SYSTEM("system"), DARK("dark"), LIGHT("light");
    companion object { fun fromKey(key: String?) = entries.firstOrNull { it.key == key } ?: SYSTEM }
}
enum class AccentTheme(val key: String, val label: L, val darkHex: Long, val lightHex: Long, val glowHex: Long) {
    GOLD("gold", L("ସୁନା", "स्वर्ण", "Gold", "Gold"), 0xFFC9A227L, 0xFF8A6A1FL, 0xFFFFD166L),
    EMERALD("emerald", L("ସବୁଜ", "पन्ना", "Emerald", "Emerald"), 0xFF34D399L, 0xFF0F766EL, 0xFF10B981L),
    SAPPHIRE("sapphire", L("ନୀଳ", "नीलम", "Sapphire", "Sapphire"), 0xFF60A5FAL, 0xFF1D4ED8L, 0xFF3B82F6L),
    CRIMSON("crimson", L("ଲାଲ୍", "सिंदूरी", "Crimson", "Crimson"), 0xFFF87171L, 0xFF9A3B22L, 0xFFEF4444L),
    AMETHYST("amethyst", L("ବାଇଗଣୀ", "नीलमणि", "Amethyst", "Amethyst"), 0xFFC084FCL, 0xFF6D28D9L, 0xFFA855F7L);
    companion object { fun fromKey(key: String?) = entries.firstOrNull { it.key == key } ?: GOLD }
}
data class L(val or: String = "", val hi: String = "", val hg: String = "", val en: String = "") {
    operator fun get(lang: Lang) = when (lang) { Lang.ODIA -> or.ifBlank { en }; Lang.HINDI -> hi.ifBlank { en }; Lang.HINGLISH -> hg.ifBlank { en } }
    fun searchable() = listOf(or, hi, hg, en).joinToString(" ").lowercase()
}
enum class Status(val label: L) {
    DOCUMENTED(L("ପ୍ରମାଣିତ ଇତିହାସ", "दस्तावेज़ी इतिहास", "Documented History", "Documented")),
    ORAL(L("ମୌଖିକ ପରମ୍ପରା", "मौखिक परंपरा", "Oral Tradition", "Oral tradition")),
    VERIFY(L("ଯାଞ୍ଚ ଆବଶ୍ୟକ", "सत्यापन आवश्यक", "Verification Needed", "Verification needed")),
}
EOF

cat > "$PKG/data/AppPreferences.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import androidx.datastore.preferences.core.*
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.map

private val Context.settingsStore by preferencesDataStore(name = "settings")
class AppPreferences(private val context: Context) {
    private val langK = stringPreferencesKey("language")
    private val themeK = stringPreferencesKey("theme")
    private val accentK = stringPreferencesKey("accent_theme")
    private val glassK = booleanPreferencesKey("glass_mode")
    private val soundK = booleanPreferencesKey("sound_enabled")
    val language = context.settingsStore.data.map { Lang.fromCode(it[langK]) }
    val themeMode = context.settingsStore.data.map { ThemeMode.fromKey(it[themeK]) }
    val accentTheme = context.settingsStore.data.map { AccentTheme.fromKey(it[accentK]) }
    val glassMode = context.settingsStore.data.map { it[glassK] ?: true }
    val soundEnabled = context.settingsStore.data.map { it[soundK] ?: true }
    suspend fun setLanguage(l: Lang) { context.settingsStore.edit { it[langK] = l.code } }
    suspend fun setThemeMode(m: ThemeMode) { context.settingsStore.edit { it[themeK] = m.key } }
    suspend fun setAccentTheme(a: AccentTheme) { context.settingsStore.edit { it[accentK] = a.key } }
    suspend fun setGlassMode(g: Boolean) { context.settingsStore.edit { it[glassK] = g } }
    suspend fun setSoundEnabled(s: Boolean) { context.settingsStore.edit { it[soundK] = s } }
}
EOF

cat > "$PKG/ui/components/SoundFx.kt" <<'EOF'
package com.narshingpur.heritage.ui.components
import android.media.*
import kotlinx.coroutines.*
import kotlin.math.*

object SoundFx {
    @Volatile var enabled: Boolean = true
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    fun tap() = playTone(560.0, 0.045, 3600)
    fun nav() = playTone(740.0, 0.06, 4200)
    fun chime() {
        if (!enabled) return
        scope.launch {
            playSync(880.0, 0.07, 4500)
            delay(45)
            playSync(1174.66, 0.09, 4500)
        }
    }

    private fun playTone(freq: Double, secs: Double, amp: Int) {
        if (!enabled) return
        scope.launch { playSync(freq, secs, amp) }
    }

    private suspend fun playSync(freq: Double, secs: Double, amp: Int) = runCatching {
        val sr = 22050
        val count = (sr * secs).toInt().coerceAtLeast(1)
        val buf = ShortArray(count) { i ->
            val env = exp(-i / (sr * (secs * 0.35)))
            (sin(2.0 * Math.PI * freq * i / sr) * env * amp).toInt().toShort()
        }
        val track = AudioTrack.Builder()
            .setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
            .setAudioFormat(AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(sr).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
            .setBufferSizeInBytes(buf.size * 2)
            .setTransferMode(AudioTrack.MODE_STATIC)
            .build()
        track.write(buf, 0, buf.size)
        track.play()
        delay((secs * 1000).toLong() + 30)
        track.release()
    }
}
EOF
