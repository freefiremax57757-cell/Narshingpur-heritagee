#!/usr/bin/env bash
set -euo pipefail
PKG="app/src/main/java/com/narshingpur/heritage/data"

cat > "$PKG/ArticlesPart1.kt" <<'EOF'
package com.narshingpur.heritage.data

internal val introArticle = Article("intro", Category.INTRO,
    L("ନରସିଂହପୁରର ଇତିହାସ", "नरसिंहपुर का इतिहास", "Narshingpur Ka Itihaas", "History of Narasinghpur"),
    L("କଟକ ଜିଲ୍ଲାର ପଶ୍ଚିମ ଭାଗରେ ମହାନଦୀ ଓ ସାତକୋଶିଆ ମଧ୍ୟରେ ନରସିଂହପୁର।", "कटक जिले में महानदी व सतकोसिया के बीच नरसिंहपुर।", "Cuttack mein Mahanadi aur Satakosia ke beech Narshingpur.", "Introduction to Narasinghpur, Cuttack."),
    listOf(
        Section(L(), L("ନରସିଂହପୁର ଓଡ଼ିଶାର କଟକ ଜିଲ୍ଲାର ଏକ ଐତିହାସିକ ଅଞ୍ଚଳ। ଏହା ନିଜର ରାଜକୀୟ ପରମ୍ପରା, ସଂସ୍କୃତି ଓ ଐତିହ୍ୟ ପାଇଁ ପରିଚିତ। ନରସିଂହପୁରର ଇତିହାସ ଏହାର ପୁରାତନ ରାଜଶାସନ, ରାଜବାଟୀ ଏବଂ ସ୍ଥାନୀୟ ପରମ୍ପରା ସହିତ ଜଡ଼ିତ।", "नरसिंहपुर ओडिशा के कटक जिले का एक ऐतिहासिक क्षेत्र है। यह अपनी राजशाही परंपराओं, संस्कृति और विरासत के लिए जाना जाता है।", "Narshingpur Odisha ke Cuttack district ka ek historical region hai.", "Historical region in Cuttack district, Odisha."), Status.DOCUMENTED),
        Section(L("ଭୌଗୋଳିକ ପରିଚୟ", "भौगोलिक पहचान", "Geography", "Geography"), L("ନରସିଂହପୁର ରାଜବାଟୀ ରାଜକୀୟ ଐତିହ୍ୟର ପରିଚୟ। ଭୁବନେଶ୍ୱରଠାରୁ ~୧୦୦ କିମି ଦୂରରେ ମହାନଦୀ, ଅନୁଗୁଳ ଓ ନୟାଗଡ଼ ସୀମାକୁ ସଂଯୋଗ କରେ।", "नरसिंहपुर राजबाड़ी शाही विरासत का प्रतीक है। भुवनेश्वर से ~100 किमी दूर यह महानदी व अंगुल सीमा जोड़ता है।", "Narshingpur Rajabati royal symbol hai; Bhubaneswar se ~100 km door hai.", "Rajabati symbolizes its legacy; ~100 km from Bhubaneswar."), Status.DOCUMENTED, listOf("Imperial Gazetteer; Cuttack Gazetteer")),
    )
)

internal val historyArticle = Article("history", Category.HISTORY,
    L("ନରସିଂହପୁରର ଇତିହାସ", "नरसिंहपुर का इतिहास", "Narshingpur Ka Itihaas", "History of Narasinghpur"),
    L("୧୧ଶ ଶତାବ୍ଦୀ ପ୍ରତ୍ନତତ୍ତ୍ୱରୁ ପ୍ରଜାମଣ୍ଡଳ ଓ ୧୯୪୮ ମିଶ୍ରଣ ପର୍ଯ୍ୟନ୍ତ।", "11वीं सदी पुरातत्व से प्रजामंडल व 1948 विलय तक।", "11th century se 1948 merger tak ka itihaas.", "History from medieval archaeology to 1948."),
    listOf(
        Section(L("ଭୌଗୋଳିକ ଓ ପ୍ରତ୍ନତତ୍ତ୍ୱ", "भौगोलिक व पुरातत्व", "Geography", "Geography"), L("ଆୟତନ ୧୯୯ ବର୍ଗ ମାଇଲ୍ (୧୯୦୧ ଜନସଂଖ୍ୟା ୩୯,୬୧୩)। ବାଣେଶ୍ୱରନାସୀରୁ ୧୧ଶ ଶତାବ୍ଦୀର ବୌଦ୍ଧ ମୂର୍ତ୍ତି ମିଳିଛି।", "क्षेत्रफल 199 वर्ग मील; बाणेश्वरनासी से 11वीं सदी की बौद्ध मूर्तियाँ मिलीं।", "Area 199 sq mi; Baneswaranasi se Buddhist relics mile.", "199 sq mi state; 11th-c. Buddhist relics at Baneswaranasi."), Status.DOCUMENTED, listOf("Imperial Gazetteer; Orissa Review")),
        Section(L("କିମ୍ବଦନ୍ତୀ (ଲୋକକଥା)", "कथा (लोककथा)", "Legend", "Legend"), L("ଧର୍ମ ସିଂହ କନ୍ଧ ସର୍ଦ୍ଦାର ନରସିଂହ-ପୋରୋଙ୍କୁ ପରାସ୍ତ କରିଥିବା ଲୋକକଥା ଅଛି (କୌଣସି ଫରମାନ୍ ନାହିଁ)।", "धर्म सिंह द्वारा नरसिंह-पोरो को हराने की लोककथा (कोई फ़रमान नहीं)।", "Oral legend of Dharma Singh; koi farman nahi.", "Oral legend of Dharma Singh; no early farmans."), Status.ORAL, listOf("Cobden-Ramsay (1910)")),
        Section(L("ପ୍ରଜାମଣ୍ଡଳ ଓ ୧୯୪୮ ମିଶ୍ରଣ", "प्रजामंडल व 1948 विलय", "1948 Merger", "1948 Merger"), L("୧୯୩୮–୩୯ ପ୍ରଜାମଣ୍ଡଳ, ୧୯୪୭ ରେ ଚକ୍ରଧର ଜେନାଙ୍କ ବଳିଦାନ ଓ ୧ ଜାନୁଆରୀ ୧୯୪୮ ରେ କଟକରେ ମିଶ୍ରଣ।", "1938–39 प्रजामंडल, 1947 में चक्रधर जेना का बलिदान व 1 जनवरी 1948 को विलय।", "1938–39 Prajamandal, 1947 martyr Chakradhar Jena, 1948 merger.", "1938–39 Prajamandal, 1947 martyrdom, 1 Jan 1948 merger."), Status.DOCUMENTED, listOf("Ministry of Culture Vol. 4; Cuttack Gazetteer")),
    ), listOf("rajabati_01", "baneswar_01", "satakosia_01")
)

internal val royalArticle = Article("royal", Category.ROYAL,
    L("ରାଜକୀୟ ଐତିହ୍ୟ", "शाही विरासत", "Royal Heritage", "Royal Heritage"),
    L("୧୬୭୧–୧୯୪୮ ହରିଚନ୍ଦନ ମହାପାତ୍ର ରାଜବଂଶ।", "1671–1948 हरिचंदन महापात्र राजवंश।", "1671–1948 Harichandan Mahapatra dynasty.", "Harichandan Mahapatra dynasty (1671–1948)."),
    listOf(
        Section(L("୧୧ ଜଣ ପ୍ରମାଣିତ ଶାସକ", "11 प्रमाणित शासक", "11 Rulers", "Verified rulers"), L("ମାନ୍ଦାରଧର (୧୬୭୧–୧୭୦୧), କୋଚାଳି, ବିଶ୍ୱମ୍ବର, କୃଷ୍ଣଚନ୍ଦ୍ର, ନିମାଇଁ ଚରଣ, ଜଗନ୍ନାଥ, ସୋମନାଥ, ବ୍ରଜସୁନ୍ଦର, ସାଧୁଚରଣ, ରାମଚନ୍ଦ୍ର ଓ ଅନନ୍ତ ନାରାୟଣ (୧୯୨୧–୧୯୪୮)।", "मांदारधर (1671) से अनंत नारायण (1948) तक 11 प्रमाणित शासक।", "Mandardhar (1671) se Ananta Narayan (1948) tak 11 rulers.", "Mandardhar (1671–1701) through Ananta Narayan (1921–1948)."), Status.DOCUMENTED, listOf("Imperial & Cuttack Gazetteers")),
        Section(L("ପାଇକ ଓ ଗଣତାନ୍ତ୍ରିକ ଯୋଗଦାନ", "पाइक व लोकतांत्रिक योगदान", "Administration", "Legacy"), L("ପାଇକ ଓ ବ୍ରାହ୍ମଣ ଜମି ଅନୁଦାନ ପରମ୍ପରା; ପରେ ରାଣୀ କନକଲତା ଓ ତ୍ରିଲୋଚନ ମାନସିଂହ ବିଧାୟକ ହୋଇଥିଲେ।", "पाइक व ब्राह्मण भूमि अनुदान; बाद में रानी कनकलता व त्रिलोचन विधायक बने।", "Paik grants; baad mein Rani Kanaklata aur Trilochan MLA bane.", "Paik service tenures; post-1948 elected MLAs."), Status.DOCUMENTED),
    ), listOf("rajabati_01")
)
EOF

cat > "$PKG/ArticlesPart2.kt" <<'EOF'
package com.narshingpur.heritage.data

internal val rajabatiArticle = Article("rajabati", Category.RAJABATI,
    L("ନରସିଂହପୁର ରାଜବାଟୀ", "नरसिंहपुर राजबाड़ी", "Narshingpur Rajabati", "Narasinghpur Rajabati"),
    L("ସିଂହଦ୍ୱାର ଓ ସାଂସ୍କୃତିକ କେନ୍ଦ୍ର।", "सिंहद्वार और सांस्कृतिक केंद्र।", "Simhadwara aur cultural center.", "Palace gateway and festival center."),
    listOf(Section(L("ଇତିହାସ ଓ ସ୍ଥାପତ୍ୟ", "इतिहास व स्थापत्य", "Heritage", "Heritage"), L("ରଥଯାତ୍ରା ଓ ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା ସହିତ ଜଡ଼ିତ। ସିଂହଦ୍ୱାରରେ ଶିଖର ସ୍ତମ୍ଭ ଓ ସିଂହ ମୂର୍ତ୍ତି ଅଛି; 'ରାଣୀ ମହଲ' ତାରିଖ ଯାଞ୍ଚ ଆବଶ୍ୟକ।", "रथयात्रा व अष्टशंभू यात्रा से जुड़ी है। सिंहद्वार पर बुर्ज व सिंह मूर्तियाँ हैं।", "Ratha Yatra aur Ashtashambhu Yatra se judi hai; wing dates verification ke liye hain.", "Linked to Ratha Yatra & Ashtashambhu Yatra; wing dates need archival check."), Status.VERIFY)),
    listOf("rajabati_01", "jagannath_01")
)

internal val templesArticle = Article("temples", Category.TEMPLES,
    L("ମନ୍ଦିର ଓ ଧାର୍ମିକ ଐତିହ୍ୟ", "मंदिर व धार्मिक विरासत", "Temples", "Temples"),
    L("ମା' ପ୍ରଗଳା, ଚମ୍ପାନାଥ, ବାଣେଶ୍ୱର (ASI) ଓ ଜଗନ୍ନାଥ ମନ୍ଦିର।", "माँ प्रगला, चम्पानाथ, बाणेश्वर (ASI) व जगन्नाथ मंदिर।", "Pragala, Champanath, Baneswara aur Jagannath.", "Sacred temples of Narasinghpur."),
    listOf(Section(L("ମନ୍ଦିର ପରମ୍ପରା", "मंदिर परंपरा", "Temples", "Shrines"), L("ଚମ୍ପାନାଥ (ପଶ୍ଚିମାଭିମୁଖୀ, କଇଁଛ ପୋଖରୀ, ଅଣ-ବ୍ରାହ୍ମଣ ପୂଜା), ମା' ପ୍ରଗଳା (କଟକର ୬ ଗଡ଼ଜାତ ଶକ୍ତିପୀଠ ମଧ୍ୟରେ), ବାଣେଶ୍ୱର (ASI N-OR-17) ଓ ଜଗନ୍ନାଥ ମନ୍ଦିର।", "चम्पानाथ (पश्चिमाभिमुखी, कछुआ सरोवर), माँ प्रगला (खड्ग पूजन), बाणेश्वर (ASI) व मेहराबदार जगन्नाथ मंदिर।", "Champanath, Maa Pragala, Baneswara (ASI) aur Jagannath Mandir.", "Champanath, Maa Pragala, Baneswara (ASI N-OR-17), and Jagannath Temple."), Status.DOCUMENTED, listOf("Orissa Review (2005); ASI"))),
    listOf("temple_01", "pragala_01", "baneswar_01", "jagannath_01")
)

internal val cultureArticle = Article("culture", Category.CULTURE,
    L("ସଂସ୍କୃତି ଓ ପରମ୍ପରା", "संस्कृति और परंपराएँ", "Culture", "Culture"),
    L("ସଂକୀର୍ତ୍ତନ, ପାଲା, ଲୋକଗୀତ ଓ ଖାଦ୍ୟ।", "संकीर्तन, पाला, लोकगीत व व्यंजन।", "Sankirtan, Pala aur food.", "Folk music and Odia cuisine."),
    listOf(Section(L("ଜୀବନଧାରା", "जीवनशैली", "Traditions", "Traditions"), L("ସଂକୀର୍ତ୍ତନ, ପାଲା, ଦେଶାତ୍ମବୋଧକ ଲୋକଗୀତ ସହିତ ପଖାଳ, ଡାଲମା ଓ ମଣ୍ଡା-ଆରିସା ପିଠା।", "संकीर्तन, पाला, लोकगीत और पखाल-डालमा व पीठा।", "Sankirtan, folk songs, Pakhala aur Pitha.", "Sankirtan, Pala, Pakhala Bhata, Dalma, and pithas."), Status.DOCUMENTED)),
    listOf("temple_01", "jagannath_01")
)

internal val architectureArticle = Article("architecture", Category.ARCHITECTURE,
    L("ସ୍ଥାପତ୍ୟ କଳା", "स्थापत्य कला", "Architecture", "Architecture"),
    L("ପାଷାଣ କଳିଙ୍ଗ, ପିଢ଼ା ଓ ଖିଲାଣ ଗଠନ।", "पाषाण कलिंग, पीढ़ा व मेहराब स्थापत्य।", "Kalinga, Pidha aur arched styles.", "Three architectural styles."),
    listOf(Section(L("ସ୍ଥାପତ୍ୟ", "स्थापत्य", "Styles", "Styles"), L("ବାଣେଶ୍ୱରରେ ପଞ୍ଚାୟତନ ପାଷାଣ କଳା, ଚମ୍ପାନାଥରେ ପିଢ଼ା ଶୈଳୀ, ଓ ରାଜବାଟୀ/ଜଗନ୍ନାଥରେ ଖିଲାଣ ସ୍ଥାପତ୍ୟ।", "बाणेश्वर में पाषाण कला, चम्पानाथ में पीढ़ा और राजबाड़ी/जगन्नाथ में मेहराब।", "Baneswara stone art, Champanath Pidha, Rajabati/Jagannath arches.", "Kalinga stonework, Pidha shrines, and pointed-arch masonry."), Status.DOCUMENTED)),
    listOf("baneswar_01", "jagannath_01", "rajabati_01", "temple_01")
)

internal val festivalsArticle = Article("festivals", Category.FESTIVALS,
    L("ପର୍ବପର୍ବାଣୀ", "पर्व और उत्सव", "Festivals", "Festivals"),
    L("ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା, ପ୍ରଗଳା ଯାତ୍ରା, ଶିବରାତ୍ରୀ ଓ ରଥଯାତ୍ରା।", "अष्टशंभू यात्रा, प्रगला यात्रा, शिवरात्रि व रथयात्रा।", "Ashtashambhu, Pragala, Shivaratri & Ratha Yatra.", "Regional festivals."),
    listOf(Section(L("ଉତ୍ସବ", "उत्सव", "Festivals", "Festivals"), L("ବସନ୍ତରେ ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା (୮ ଶିବ ପୀଠରୁ ରାଜବାଟୀ ଅଭିମୁଖେ ଶୋଭାଯାତ୍ରା), ଶିବରାତ୍ରୀ, ଶ୍ରାବଣ ଓ ରଥଯାତ୍ରା।", "वसंत में अष्टशंभू यात्रा, शिवरात्रि, प्रगला यात्रा व रथयात्रा।", "Spring mein Ashtashambhu Yatra, Shivaratri aur Ratha Yatra.", "Ashtashambhu Yatra, Pragala Yatra, Shivaratri, and Ratha Yatra."), Status.DOCUMENTED))
)

internal val aboutArticle = Article("about", Category.ABOUT,
    L("ପରିଚୟ ଓ ସଂରକ୍ଷଣ", "परिचय और संरक्षण", "About", "About"),
    L("ମୂଳ ଫଟୋଗ୍ରାଫି ଓ ଐତିହ୍ୟ ସଂରକ୍ଷଣ।", "मूल फ़ोटोग्राफ़ी व विरासत संरक्षण।", "Original photos & heritage.", "Heritage preservation."),
    listOf(Section(L("ପ୍ରକଳ୍ପ", "परियोजना", "Project", "Project"), L("ନେଟିଭ୍ ଆଣ୍ଡ୍ରଏଡ୍ ସଂଗ୍ରହାଳୟ ଆପ୍ (v1.1.0) — @Keshavv_patra।", "नेटिव एंड्रॉइड ऐप (v1.1.0) — @Keshavv_patra।", "Native Android app (v1.1.0) by @Keshavv_patra.", "Native Android museum app (v1.1.0) with @Keshavv_patra."), Status.DOCUMENTED))
)

internal val storyDoc = Article("story-documented", Category.STORIES,
    L("ଶହୀଦ ଚକ୍ରଧର ଜେନା ଓ ୧୯୪୮ ମିଶ୍ରଣ", "शहीद चक्रधर जेना व 1948 विलय", "Chakradhar Jena & 1948", "Chakradhar Jena & 1948"),
    L("ଶ୍ୟାମସୁନ୍ଦରପୁରର ବୀର ସ୍ୱାଧୀନତା ସଂଗ୍ରାମୀ।", "श्यामसुंदरपुर के वीर स्वतंत्रता सेनानी।", "Hero of Shyamsundarpur.", "Documented Prajamandal martyr."),
    listOf(Section(L("ବୃତ୍ତାନ୍ତ", "वृत्तांत", "Story", "Narrative"), L("ଚକ୍ରଧର ଜେନା ଲୋକଗୀତ ମାଧ୍ୟମରେ ପ୍ରଜାମଣ୍ଡଳ ଆନ୍ଦୋଳନ କରିଥିଲେ ଓ ୧୯୪୭ ରେ ପୋଲିସ ଗୁଳିରେ ଶହୀଦ ହେଲେ; ୧ ଜାନୁଆରୀ ୧୯୪୮ ରେ ନରସିଂହପୁର ଭାରତରେ ମିଶିଲା।", "चक्रधर जेना ने लोकगीतों से प्रजामंडल को प्रेरित किया व 1947 में शहीद हुए; 1 जनवरी 1948 को विलय हुआ।", "Chakradhar Jena 1947 mein shaheed hue; 1 Jan 1948 ko merger hua.", "Chakradhar Jena fell to police firing in 1947; Narsinghpur acceded on 1 Jan 1948."), Status.DOCUMENTED, listOf("Ministry of Culture, Govt of India Vol. 4"))),
    listOf("rajabati_01")
)

internal val storyFolk = Article("story-folklore", Category.STORIES,
    L("ଲୋକକଥା: ଧର୍ମ ସିଂହ ଓ ମା' ପ୍ରଗଳା", "लोककथा: धर्म सिंह व माँ प्रगला", "Folklore vs History", "Folklore vs History"),
    L("ମୌଖିକ କିମ୍ବଦନ୍ତୀ ବନାମ ଅଭିଲେଖ।", "लोककथा बनाम अभिलेख।", "Legend vs records.", "Legends distinct from records."),
    listOf(Section(L("ଲୋକକଥା", "लोककथा", "Folklore", "Folklore"), L("କିମ୍ବଦନ୍ତୀ ଧର୍ମ ସିଂହ, ପ୍ରଗଳା ଓ ବାଣାସୁରଙ୍କ କଥା କହେ, କିନ୍ତୁ ପ୍ରମାଣିତ କ୍ରମ ୧୬୭୧ ରୁ ଆରମ୍ଭ।", "लोककथा धर्म सिंह, प्रगला व बाणासुर की है, जबकि प्रमाणित क्रम 1671 से है।", "Folklore Dharma Singh aur Pragala ki hai; verified record 1671 se hai.", "Lore recalls Dharma Singh & Pragala; documented genealogy starts 1671."), Status.ORAL)),
    listOf("pragala_01", "baneswar_01")
)

object Content {
    val articles = listOf(introArticle, historyArticle, royalArticle, rajabatiArticle, templesArticle, cultureArticle, architectureArticle, festivalsArticle, aboutArticle, storyDoc, storyFolk)
    val photos get() = photoItems
    val places get() = placeItems
    val timeline get() = timelineItems
    val people get() = personItems
    fun article(id: String) = articles.firstOrNull { it.id == id }
    fun photo(id: String) = photos.firstOrNull { it.id == id }
    fun place(id: String) = places.firstOrNull { it.id == id }
}
EOF
