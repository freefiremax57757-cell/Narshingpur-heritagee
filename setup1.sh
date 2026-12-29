#!/usr/bin/env bash
set -euo pipefail

PKG="app/src/main/java/com/narshingpur/heritage"
RES="app/src/main/res"

mkdir -p "$PKG/data/db" "$PKG/ui/components" "$PKG/ui/navigation" "$PKG/ui/screens" "$PKG/ui/theme" \
  "$RES/drawable" "$RES/drawable-nodpi" "$RES/mipmap-anydpi-v26" "$RES/values"

for f in *.jpg *.JPG *.jpeg *.JPEG *.png *.PNG *.webp *.WEBP; do
  [ -e "$f" ] || continue
  lower="$(echo "$f" | tr '[:upper:] -' '[:lower:]__' | sed 's/\.jpeg$/\.jpg/')"
  mv -f "$f" "$RES/drawable-nodpi/$lower"
done

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "2.0.20" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.0.20" apply false
    id("com.google.devtools.ksp") version "2.0.20-1.0.25" apply false
}
EOF

cat > settings.gradle.kts <<'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "NarshingpurHeritage"
include(":app")
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
kotlin.code.style=official
EOF

cat > app/build.gradle.kts <<'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
    id("com.google.devtools.ksp")
}
android {
    namespace = "com.narshingpur.heritage"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.narshingpur.heritage"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }
    buildTypes { release { isMinifyEnabled = false; proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt")) } }
    compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = "17" }
    buildFeatures { compose = true }
}
dependencies {
    val composeBom = platform("androidx.compose:compose-bom:2024.09.00")
    implementation(composeBom)
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.core:core-splashscreen:1.0.1")
    implementation("androidx.activity:activity-compose:1.9.2")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-core")
    implementation("androidx.navigation:navigation-compose:2.8.2")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.6")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.6")
    implementation("androidx.datastore:datastore-preferences:1.1.1")
    implementation("androidx.room:room-runtime:2.6.1")
    implementation("androidx.room:room-ktx:2.6.1")
    ksp("androidx.room:room-compiler:2.6.1")
    implementation("io.coil-kt:coil-compose:2.7.0")
}
EOF

cat > app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:name=".HeritageApplication" android:allowBackup="true"
        android:icon="@mipmap/ic_launcher" android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round" android:supportsRtl="true"
        android:theme="@style/Theme.Heritage.Splash">
        <activity android:name=".MainActivity" android:exported="true" android:theme="@style/Theme.Heritage.Splash">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat > "$RES/values/strings.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources><string name="app_name">Narshingpur – The Untold Heritage</string></resources>
EOF

cat > "$RES/values/themes.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Heritage.Splash" parent="Theme.SplashScreen">
        <item name="windowSplashScreenBackground">#1C1A17</item>
        <item name="windowSplashScreenAnimatedIcon">@mipmap/ic_launcher_round</item>
        <item name="postSplashScreenTheme">@style/Theme.Heritage</item>
    </style>
    <style name="Theme.Heritage" parent="android:Theme.Material.NoActionBar" />
</resources>
EOF

cat > "$RES/mipmap-anydpi-v26/ic_launcher.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF
cp "$RES/mipmap-anydpi-v26/ic_launcher.xml" "$RES/mipmap-anydpi-v26/ic_launcher_round.xml"

cat > "$RES/drawable/ic_launcher_background.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#1C1A17" android:pathData="M0,0h108v108h-108z" />
</vector>
EOF

cat > "$RES/drawable/ic_launcher_foreground.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#C9A227" android:pathData="M34,76 L34,46 C34,34 44,26 54,26 C64,26 74,34 74,46 L74,76 L66,76 L66,46 C66,39 60,34 54,34 C48,34 42,39 42,46 L42,76 Z" />
    <path android:fillColor="#C9A227" android:pathData="M28,76 L80,76 L80,82 L28,82 Z" />
</vector>
EOF

cat > "$PKG/HeritageApplication.kt" <<'EOF'
package com.narshingpur.heritage
import android.app.Application
import com.narshingpur.heritage.data.HeritageRepository
class HeritageApplication : Application() { val repository: HeritageRepository by lazy { HeritageRepository(this) } }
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
            HeritageTheme(darkTheme = dark) { if (state.loaded) HeritageApp(vm, state) else LoadingBox() }
        }
    }
}
EOF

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

cat > "$PKG/data/Models.kt" <<'EOF'
package com.narshingpur.heritage.data
enum class Category { INTRO, HISTORY, ROYAL, RAJABATI, TEMPLES, CULTURE, ARCHITECTURE, FESTIVALS, STORIES, ABOUT }
enum class PhotoCategory(val label: L) {
    RAJABATI(L("ରାଜବାଟୀ", "राजबाड़ी", "Rajabati", "Rajabati")),
    BUILDINGS(L("ଐତିହାସିକ କୋଠା", "ऐतिहासिक इमारतें", "Buildings", "Buildings")),
    TEMPLES(L("ମନ୍ଦିର", "मंदिर", "Temples", "Temples")),
    ROYAL(L("ରାଜକୀୟ ଐତିହ୍ୟ", "राजसी विरासत", "Royal", "Royal Heritage")),
    CULTURE(L("ସଂସ୍କୃତି", "संस्कृति", "Culture", "Culture")),
    FESTIVALS(L("ପର୍ବପର୍ବାଣୀ", "त्योहार", "Festivals", "Festivals")),
    LOCATIONS(L("ସ୍ଥାନ", "स्थान", "Locations", "Locations")),
}
data class Section(val heading: L, val body: L, val status: Status = Status.VERIFY, val sources: List<String> = emptyList())
data class Article(val id: String, val category: Category, val title: L, val intro: L, val sections: List<Section>, val photoIds: List<String> = emptyList())
data class Photo(val id: String, val category: PhotoCategory, val drawable: String, val caption: L, val identityConfirmed: Boolean = false)
data class Place(val id: String, val name: L, val description: L, val mapQuery: String, val photoIds: List<String>, val status: Status = Status.VERIFY, val sources: List<String> = emptyList())
data class TimelineEntry(val period: L, val title: L, val description: L, val photoId: String?, val source: String, val status: Status = Status.VERIFY)
data class Person(val id: String, val category: L, val name: L?, val bio: L?)
EOF

cat > "$PKG/data/UiStrings.kt" <<'EOF'
package com.narshingpur.heritage.data
object UI {
    val appName = L("ନରସିଂହପୁର", "नरसिंहपुर", "NARSHINGPUR", "NARSHINGPUR")
    val tagline = L("ଇତିହାସର ଭୁଲିଯାଇଥିବା ପୃଷ୍ଠାଗୁଡ଼ିକୁ ଖୋଜନ୍ତୁ।", "इतिहास के भूले हुए पन्ने खोजें।", "Itihaas ke bhoole hue panne khojiye.", "Discover the Forgotten Pages of History.")
    val subtitle = L("ଓଡ଼ିଶାର ଅକୁହା ଐତିହ୍ୟ।", "ओडिशा की अनकही विरासत।", "Odisha ki Ankahi Virasat.", "The Untold Heritage of Odisha.")
    val home = L("ମୁଖ୍ୟ", "होम", "Home", "Home")
    val history = L("ଇତିହାସ", "इतिहास", "History", "History")
    val rajabati = L("ରାଜବାଟୀ", "राजबाड़ी", "Rajabati", "Rajabati")
    val gallery = L("ଗ୍ୟାଲେରୀ", "गैलरी", "Gallery", "Gallery")
    val more = L("ଅଧିକ", "और", "More", "More")
    val exploreHistory = L("ଇତିହାସ ଅନ୍ୱେଷଣ କରନ୍ତୁ", "इतिहास खोजें", "Explore History", "Explore History")
    val featuredPlaces = L("ପ୍ରମୁଖ ଐତିହାସିକ ସ୍ଥାନ", "प्रमुख स्थल", "Featured Places", "Featured Places")
    val featuredPhotos = L("ବଛା ଫଟୋଗ୍ରାଫ୍", "चुनी हुई तस्वीरें", "Featured Photographs", "Featured Photographs")
    val latestStories = L("ଐତିହାସିକ କାହାଣୀ", "ताज़ा कहानियाँ", "Latest Stories", "Latest Stories")
    val culturalHighlights = L("ସାଂସ୍କୃତିକ ଝଲକ", "सांस्कृतिक झलक", "Cultural Highlights", "Cultural Highlights")
    val photographs = L("ଫଟୋଗ୍ରାଫ୍", "तस्वीरें", "Photographs", "Photographs")
    val places = L("ଐତିହାସିକ ସ୍ଥାନ", "ऐतिहासिक स्थल", "Historical Places", "Historical Places")
    val timeline = L("ସମୟ ରେଖା", "कालक्रम", "Timeline", "Timeline")
    val people = L("ପ୍ରମୁଖ ବ୍ୟକ୍ତିତ୍ୱ", "व्यक्तित्व", "People & Personalities", "People & Personalities")
    val stories = L("ଐତିହାସିକ ବୃତ୍ତାନ୍ତ", "ऐतिहासिक कहानियाँ", "Historical Stories", "Historical Stories")
    val search = L("ଖୋଜନ୍ତୁ", "खोजें", "Search", "Search")
    val searchHint = L("ଇତିହାସ, ସ୍ଥାନ, କାହାଣୀ ଖୋଜନ୍ତୁ", "इतिहास, स्थल, कहानियाँ खोजें", "History, sthal, kahaniyan khojein", "Search history, places, stories")
    val noResults = L("କୌଣସି ଫଳାଫଳ ମିଳିଲା ନାହିଁ", "कोई परिणाम नहीं", "Koi result nahin", "No results")
    val bookmarks = L("ସଂରକ୍ଷିତ ପ୍ରବନ୍ଧ", "सहेजे गए लेख", "Saved Articles", "Saved Articles")
    val noBookmarks = L("ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ପ୍ରବନ୍ଧ ସଂରକ୍ଷିତ ହୋଇନାହିଁ।", "अभी कोई लेख सहेजा नहीं गया।", "Abhi koi article save nahin hua.", "No saved articles yet.")
    val bookmark = L("ସଂରକ୍ଷଣ କରନ୍ତୁ", "सहेजें", "Save", "Save")
    val bookmarked = L("ସଂରକ୍ଷିତ", "सहेजा गया", "Saved", "Saved")
    val share = L("ସେୟାର୍", "साझा करें", "Share", "Share")
    val openMap = L("ମାନଚିତ୍ରରେ ଖୋଲନ୍ତୁ", "नक्शे में खोलें", "Open in Maps", "Open in Maps")
    val source = L("ଆଧାର", "स्रोत", "Source", "Source")
    val language = L("ଭାଷା", "भाषा", "Language", "Language")
    val theme = L("ଥିମ୍", "थीम", "Theme", "Theme")
    val themeSystem = L("ସିଷ୍ଟମ୍", "सिस्टम", "System", "System")
    val themeDark = L("ଡାର୍କ", "गहरा", "Dark", "Dark")
    val themeLight = L("ଲାଇଟ୍", "हल्का", "Light", "Light")
    val close = L("ବନ୍ଦ କରନ୍ତୁ", "बंद करें", "Close", "Close")
    val back = L("ପଛକୁ", "वापस", "Back", "Back")
    val notFound = L("ବିଷୟବସ୍ତୁ ମିଳିଲା ନାହିଁ", "सामग्री नहीं मिली", "Content nahin mila", "Content not found")
    val allCategories = L("ସବୁ", "सभी", "All", "All")
    val offlineNote = L("ଏହି ବିଷୟବସ୍ତୁ ଆପ୍ ଭିତରେ ସଂରକ୍ଷିତ ଅଛି ଏବଂ ଇଣ୍ଟରନେଟ୍ ବିନା ପଢ଼ିହେବ।", "यह सामग्री ऐप के भीतर सहेजी गई है और बिना इंटरनेट के पढ़ी जा सकती है।", "Yeh content app ke andar saved hai, bina internet ke padha ja sakta hai.", "This content is bundled in the app and readable offline.")
    val peoplePending = L("ଜୀବନୀ ଯାଞ୍ଚ ପରେ ଯୋଡ଼ାଯିବ।", "जीवनी सत्यापन के बाद जोड़ी जाएगी।", "Biography verification ke baad add hogi.", "Biography pending verification.")
    val namePending = L("ନାମ ଯାଞ୍ଚ ଅପେକ୍ଷାରେ", "नाम सत्यापन लंबित", "Naam verification pending", "Name pending verification")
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
    private val languageKey = stringPreferencesKey("language")
    private val themeKey = stringPreferencesKey("theme")
    val language = context.settingsStore.data.map { Lang.fromCode(it[languageKey]) }
    val themeMode = context.settingsStore.data.map { ThemeMode.fromKey(it[themeKey]) }
    suspend fun setLanguage(lang: Lang) { context.settingsStore.edit { it[languageKey] = lang.code } }
    suspend fun setThemeMode(mode: ThemeMode) { context.settingsStore.edit { it[themeKey] = mode.key } }
}
EOF

cat > "$PKG/data/db/Bookmarks.kt" <<'EOF'
package com.narshingpur.heritage.data.db
import androidx.room.*
import kotlinx.coroutines.flow.Flow

@Entity(tableName = "bookmarks")
data class BookmarkEntity(@PrimaryKey val articleId: String, val savedAt: Long = System.currentTimeMillis())

@Dao
interface BookmarkDao {
    @Query("SELECT articleId FROM bookmarks ORDER BY savedAt DESC") fun observeIds(): Flow<List<String>>
    @Query("SELECT COUNT(*) FROM bookmarks WHERE articleId = :articleId") suspend fun count(articleId: String): Int
    @Insert(onConflict = OnConflictStrategy.REPLACE) suspend fun insert(entity: BookmarkEntity)
    @Query("DELETE FROM bookmarks WHERE articleId = :articleId") suspend fun delete(articleId: String)
}

@Database(entities = [BookmarkEntity::class], version = 1, exportSchema = false)
abstract class HeritageDatabase : RoomDatabase() { abstract fun bookmarkDao(): BookmarkDao }
EOF
