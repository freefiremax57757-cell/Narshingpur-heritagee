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

val HeritageCharcoal = Color(0xFF141311)
val HeritageGold = Color(0xFFC9A227)
val HeritageGoldDeep = Color(0xFF8A6A1F)
val HeritageCream = Color(0xFFF3E9D2)
val HeritageInk = Color(0xFF2A2620)
val HeritageMist = Color(0xFFEDE6D6)

val LocalGlassMode = compositionLocalOf { true }
val LocalAccentTheme = compositionLocalOf { AccentTheme.GOLD }
val LocalIsDarkTheme = compositionLocalOf { true }

private val HeritageTypography = Typography(
    headlineLarge = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.Bold, fontSize = 34.sp, lineHeight = 40.sp),
    headlineMedium = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.Bold, fontSize = 26.sp, lineHeight = 32.sp),
    titleLarge = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold, fontSize = 21.sp, lineHeight = 27.sp),
    titleMedium = TextStyle(fontFamily = FontFamily.Serif, fontWeight = FontWeight.SemiBold, fontSize = 16.sp, lineHeight = 22.sp),
)

@Composable
fun HeritageTheme(darkTheme: Boolean = isSystemInDarkTheme(), accent: AccentTheme = AccentTheme.GOLD, glassMode: Boolean = true, content: @Composable () -> Unit) {
    val p = Color(if (darkTheme) accent.darkHex else accent.lightHex)
    val scheme = if (darkTheme) darkColorScheme(primary = p, onPrimary = HeritageCharcoal, background = HeritageCharcoal, onBackground = HeritageMist, surface = Color(0xFF211E1A), onSurface = HeritageMist, surfaceVariant = Color(0xFF332F28), onSurfaceVariant = Color(0xFFCFC6B0))
    else lightColorScheme(primary = p, onPrimary = Color.White, background = Color(0xFFF5EFE0), onBackground = HeritageInk, surface = Color(0xFFFBF6E9), onSurface = HeritageInk, surfaceVariant = Color(0xFFE8DCC0), onSurfaceVariant = Color(0xFF4A4336))
    CompositionLocalProvider(LocalGlassMode provides glassMode, LocalAccentTheme provides accent, LocalIsDarkTheme provides darkTheme) {
        MaterialTheme(colorScheme = scheme, typography = HeritageTypography, content = content)
    }
}
EOF

cat > "$PKG/ui/AppViewModel.kt" <<'EOF'
package com.narshingpur.heritage.ui
import androidx.lifecycle.*
import com.narshingpur.heritage.data.*
import com.narshingpur.heritage.ui.components.SoundFx
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch

enum class UpdateStatus { IDLE, CHECKING, AVAILABLE, UP_TO_DATE, ERROR }
data class UiState(val loaded: Boolean = false, val language: Lang = Lang.ODIA, val themeMode: ThemeMode = ThemeMode.SYSTEM, val accentTheme: AccentTheme = AccentTheme.GOLD, val glassMode: Boolean = true, val soundEnabled: Boolean = true)

class AppViewModel(private val repo: HeritageRepository) : ViewModel() {
    val currentVersion = repo.currentVersion
    val uiState = combine(repo.prefs.language, repo.prefs.themeMode, repo.prefs.accentTheme, repo.prefs.glassMode, repo.prefs.soundEnabled) { l, t, a, g, s ->
        SoundFx.enabled = s; UiState(true, l, t, a, g, s)
    }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), UiState())
    val bookmarks = repo.bookmarkIds.map { it.toSet() }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptySet())
    private val _updateStatus = MutableStateFlow(UpdateStatus.IDLE); val updateStatus = _updateStatus.asStateFlow()
    private val _updateInfo = MutableStateFlow<UpdateInfo?>(null); val updateInfo = _updateInfo.asStateFlow()
    private val _showUpdateDialog = MutableStateFlow(false); val showUpdateDialog = _showUpdateDialog.asStateFlow()
    init { checkForUpdates(silent = true) }
    fun checkForUpdates(silent: Boolean = false) {
        viewModelScope.launch {
            if (!silent) _updateStatus.value = UpdateStatus.CHECKING
            repo.checkForUpdate().onSuccess { info ->
                if (info != null) { _updateInfo.value = info; _updateStatus.value = UpdateStatus.AVAILABLE; _showUpdateDialog.value = true; SoundFx.chime() }
                else if (!silent) _updateStatus.value = UpdateStatus.UP_TO_DATE
            }.onFailure { if (!silent) _updateStatus.value = UpdateStatus.ERROR }
        }
    }
    fun dismissUpdateDialog() { SoundFx.tap(); _showUpdateDialog.value = false }
    fun openUpdateDialog() { if (_updateInfo.value != null) { SoundFx.tap(); _showUpdateDialog.value = true } }
    fun setLanguage(l: Lang) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setLanguage(l) } }
    fun setThemeMode(m: ThemeMode) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setThemeMode(m) } }
    fun setAccentTheme(a: AccentTheme) { SoundFx.chime(); viewModelScope.launch { repo.prefs.setAccentTheme(a) } }
    fun setGlassMode(g: Boolean) { SoundFx.tap(); viewModelScope.launch { repo.prefs.setGlassMode(g) } }
    fun setSoundEnabled(s: Boolean) { SoundFx.enabled = s; if (s) SoundFx.chime(); viewModelScope.launch { repo.prefs.setSoundEnabled(s) } }
    fun toggleBookmark(id: String) { SoundFx.chime(); viewModelScope.launch { repo.toggleBookmark(id) } }
    fun search(q: String, l: Lang) = repo.search(q, l)
}
class AppViewModelFactory(private val repo: HeritageRepository) : ViewModelProvider.Factory {
    @Suppress("UNCHECKED_CAST") override fun <T : ViewModel> create(modelClass: Class<T>): T = AppViewModel(repo) as T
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
            HeritageTheme(darkTheme = dark, accent = state.accentTheme, glassMode = state.glassMode) {
                if (state.loaded) HeritageApp(vm, state) else LoadingBox()
            }
        }
    }
}
EOF
