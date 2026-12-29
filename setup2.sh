#!/usr/bin/env bash
set -euo pipefail

PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/MediaContent.kt" <<'EOF'
package com.narshingpur.heritage.data

private val pending = L("କ୍ୟାପସନ୍ ଅପେକ୍ଷାରେ", "कैप्शन लंबित", "Caption pending", "Caption pending")

val photoItems = listOf(
    Photo("hero_home", PhotoCategory.RAJABATI, "rajabati_01", L("ନରସିଂହପୁର ରାଜବାଟୀ — ଐତିହାସିକ ରାଜକୀୟ ପ୍ରବେଶ ଦ୍ୱାର।", "नरसिंहपुर राजबाड़ी — ऐतिहासिक शाही प्रवेश द्वार।", "Narshingpur Rajabati — historic royal entrance gateway.", "Narasinghpur Rajabati entrance gateway."), true),
    Photo("rajabati_01", PhotoCategory.RAJABATI, "rajabati_01", L("ନରସିଂହପୁର ରାଜବାଟୀ ମୁଖ୍ୟ ଫାଟକ।", "नरसिंहपुर राजबाड़ी मुख्य द्वार।", "Narshingpur Rajabati main gate.", "Narasinghpur Rajabati main entrance with guardian lions."), true),
    Photo("temple_01", PhotoCategory.TEMPLES, "temple_01", L("ଶ୍ରୀ ଚମ୍ପାନାଥ ଶିବ ମନ୍ଦିର, ଚମ୍ପେଶ୍ୱର।", "श्री चम्पानाथ शिव मंदिर, चम्पेश्वर।", "Sri Champanath Shiva Temple, Champeswar.", "Sri Champanath Shiva Temple, Champeswar."), true),
    Photo("pragala_01", PhotoCategory.TEMPLES, "pragala_01", L("ମା' ପ୍ରଗଳା ପୀଠ, ନରସିଂହପୁର।", "माँ प्रगला पीठ, नरसिंहपुर।", "Maa Pragala Pitha, Narshingpur.", "Maa Pragala Pitha, Narshingpur."), true),
    Photo("baneswar_01", PhotoCategory.TEMPLES, "baneswar_01", L("ବାଣେଶ୍ୱର ମନ୍ଦିର — କଳିଙ୍ଗ ପାଷାଣ ଦେଉଳ।", "बाणेश्वर मंदिर — कलिंग पाषाण मंदिर।", "Baneswara Mandir — Kalinga stone temple.", "Baneswara Mandir — carved Kalinga stone temple."), true),
    Photo("jagannath_01", PhotoCategory.TEMPLES, "jagannath_01", L("ନରସିଂହପୁର ଜଗନ୍ନାଥ ମନ୍ଦିର — ଖିଲାଣ ସ୍ଥାପତ୍ୟ ଓ ଚତୁର୍ଦ୍ଧା ମୂର୍ତ୍ତି।", "नरसिंहपुर जगन्नाथ मंदिर — मेहराबदार स्थापत्य।", "Narshingpur Jagannath Temple — arched architecture.", "Narasinghpur Jagannath Temple — colonial-influenced arched architecture."), true),
    Photo("waterfall_deojhar", PhotoCategory.LOCATIONS, "waterfall_deojhar", L("ଦେଓଝର ଜଳପ୍ରପାତ, ଓଡ଼ିଶା।", "देवझर जलप्रपात, ओडिशा।", "Deojhar Waterfall, Odisha.", "Deojhar Waterfall, Odisha."), true),
    Photo("waterfall_dabarkhola", PhotoCategory.LOCATIONS, "waterfall_dabarkhola", L("ଡାବରଖୋଲ ଜଳପ୍ରପାତ।", "डाबरखोल जलप्रपात।", "Dabarkhola Waterfall.", "Dabarkhola Waterfall — twin-level forest cascade."), true),
    Photo("satakosia_01", PhotoCategory.LOCATIONS, "satakosia_01", L("ସାତକୋଶିଆ ବ୍ୟାଘ୍ର ଅଭୟାରଣ୍ୟ।", "सतकोसिया टाइगर रिज़र्व।", "Satakosia Tiger Reserve.", "Satakosia Tiger Reserve (Baghamunda entrance)."), true),
    Photo("royal_01", PhotoCategory.ROYAL, "royal_01", pending, false),
    Photo("culture_01", PhotoCategory.CULTURE, "culture_01", pending, false),
    Photo("festival_01", PhotoCategory.FESTIVALS, "festival_01", pending, false),
)

val placeItems = listOf(
    Place("rajabati", L("ନରସିଂହପୁର ରାଜବାଟୀ", "नरसिंहपुर राजबाड़ी", "Narshingpur Rajabati", "Narasinghpur Rajabati"), L("ନରସିଂହପୁର ସହରରେ ଅବସ୍ଥିତ ପୂର୍ବତନ ଗଡ଼ଜାତ ରାଜ୍ୟର ରାଜକୀୟ ପ୍ରାସାଦ।", "नरसिंहपुर शहर में स्थित शाही महल।", "Narasinghpur town mein sthit royal palace.", "Historic royal palace in Narasinghpur town."), "Narasinghpur Rajabati, Cuttack, Odisha 754032", listOf("rajabati_01"), Status.VERIFY, listOf("Odisha Palace Records")),
    Place("champanath", L("ଶ୍ରୀ ଚମ୍ପାନାଥ ଶିବ ମନ୍ଦିର", "श्री चम्पानाथ शिव मंदिर", "Champanath Shiva Temple", "Champanath Shiva Temple"), L("ଚମ୍ପେଶ୍ୱର ସ୍ଥିତ ପଶ୍ଚିମାଭିମୁଖୀ ଶିବ ମନ୍ଦିର ଓ କଇଁଛ ପୋଖରୀ।", "चम्पेश्वर स्थित पश्चिमाभिमुखी शिव मंदिर।", "Champeswar ka west-facing Shiva temple.", "West-facing Shiva temple with sacred tortoise pond."), "Champeswar Champanath Temple, Narasinghpur, Odisha", listOf("temple_01"), Status.DOCUMENTED, listOf("Odisha Tourism")),
    Place("pragala", L("ମା' ପ୍ରଗଳା ପୀଠ", "माँ प्रगला पीठ", "Maa Pragala Pitha", "Maa Pragala Pitha"), L("ଜୟପୁର ନିକଟସ୍ଥ ନରସିଂହପୁରର ଅଧିଷ୍ଠାତ୍ରୀ ଦେବୀଙ୍କ ପୀଠ।", "नरसिंहपुर की अधिष्ठात्री देवी माँ प्रगला का पीठ।", "Narshingpur ki tutelary goddess Maa Pragala ka pitha.", "Shrine of presiding deity Maa Pragala."), "Maa Pragala Temple Jayapur, Narasinghpur, Odisha", listOf("pragala_01"), Status.DOCUMENTED, listOf("Cuttack Documentation")),
    Place("baneswara", L("ବାଣେଶ୍ୱର / ପଦ୍ମେଶ୍ୱର ମନ୍ଦିର", "बाणेश्वर मंदिर (पदमाल)", "Baneswara Temple, Padamala", "Baneswaranasi Temple"), L("ପଦମାଳ ପାହାଡ଼ ଉପରେ ASI (N-OR-17) ସଂରକ୍ଷିତ ସ୍ମାରକୀ।", "पदमाल पहाड़ी पर ASI संरक्षित स्मारक।", "Padamala hill par ASI protected monument.", "ASI Monument of National Importance (N-OR-17)."), "20.39365,85.14466(Baneswaranasi Temple, Padamala)", listOf("baneswar_01"), Status.DOCUMENTED, listOf("ASI Odisha (N-OR-17)")),
    Place("jagannath_temple", L("ଶ୍ରୀ ଜଗନ୍ନାଥ ମନ୍ଦିର", "श्री जगन्नाथ मंदिर", "Jagannath Temple", "Jagannath Temple"), L("ରାଜବାଟୀ ନିକଟସ୍ଥ ଖିଲାଣଯୁକ୍ତ ସ୍ୱତନ୍ତ୍ର ସ୍ଥାପତ୍ୟ ବିଶିଷ୍ଟ ଜଗନ୍ନାଥ ମନ୍ଦିର।", "राजबाड़ी के निकट विशिष्ट मेहराबदार जगन्नाथ मंदिर।", "Rajabati ke paas arched Jagannath Temple.", "Distinctive colonial-influenced arched Jagannath temple."), "Jagannath Temple, Narasinghpur, Cuttack, Odisha 754032", listOf("jagannath_01"), Status.DOCUMENTED, listOf("Local Heritage Records")),
    Place("deojhar", L("ଦେଓଝର ଜଳପ୍ରପାତ", "देवझर जलप्रपात", "Deojhar Waterfall", "Deojhar Waterfall"), L("ତାଳପୁଞ୍ଜି ନିକଟସ୍ଥ ଓଡ଼ିଶା ପର୍ଯ୍ୟଟନ ମାନ୍ୟତାପ୍ରାପ୍ତ ଜଳପ୍ରପାତ।", "तालपुंजी के पास प्रसिद्ध जलप्रपात।", "Talapunji ke paas famous waterfall.", "Odisha Tourism-recognized forest cascade."), "Deojhar Waterfall Talapunji, Narasinghpur, Odisha", listOf("waterfall_deojhar"), Status.DOCUMENTED, listOf("Odisha Tourism")),
    Place("dabarkhola", L("ଡାବରଖୋଲ ଜଳପ୍ରପାତ", "डाबरखोल जलप्रपात", "Dabarkhola Waterfall", "Dabarkhola Waterfall"), L("ହିନ୍ଦୋଳ-ବଡ଼ମ୍ବା ଜଙ୍ଗଲ ରେଞ୍ଜରେ ଦୁଇ ସ୍ତର ବିଶିଷ୍ଟ ଜଳପ୍ରପାତ।", "दो-स्तरीय वन जलप्रपात।", "Twin-level forest waterfall.", "Twin-tiered forest waterfall near Deojhar."), "Dabarkhola Waterfall, Cuttack, Odisha", listOf("waterfall_dabarkhola"), Status.DOCUMENTED, listOf("Eco-Tourism Guides")),
    Place("satakosia", L("ସାତକୋଶିଆ ଗଣ୍ଡ ଓ ଅଭୟାରଣ୍ୟ", "सतकोसिया गॉर्ज", "Satakosia Gorge", "Satakosia Gorge"), L("ମହାନଦୀର ବିଶାଳ ଗଣ୍ଡ ଓ ସାତକୋଶିଆ ବ୍ୟାଘ୍ର ଅଭୟାରଣ୍ୟ।", "महानदी का विशाल गॉर्ज और वन्यजीव अभयारण्य।", "Mahanadi gorge aur Satakosia Sanctuary.", "Odisha's largest Mahanadi river gorge and reserve."), "Satakosia Gorge Wildlife Sanctuary, Odisha", listOf("satakosia_01"), Status.DOCUMENTED, listOf("Odisha Wildlife Records")),
)

val timelineItems = listOf(
    TimelineEntry(L("୧୩ଶ ଶତାବ୍ଦୀ (କିମ୍ବଦନ୍ତୀ)", "13वीं सदी (लोककथा)", "13th Century (Legend)", "13th Century"), L("ନରସିଂହ ଓ ଧର୍ମ ସିଂହଙ୍କ ଲୋକକଥା", "नरसिंह व धर्म सिंह कथा", "Founding Legend", "Founding legend"), L("ମୌଖିକ ପରମ୍ପରା ଅନୁସାରେ ଧର୍ମ ସିଂହ ନରସିଂହ ଓ ପୋରୋଙ୍କୁ ପରାସ୍ତ କରିଥିଲେ।", "लोक-परंपरा में धर्म सिंह द्वारा नरसिंह को हराने की कथा।", "Oral legend of Dharma Singh, Narsingh aur Poro.", "Oral legend; no contemporary record survives."), null, "Imperial Gazetteer (1908)", Status.ORAL),
    TimelineEntry(L("୧୬୭୧–୧୭୦୧", "1671–1701", "1671–1701 CE", "1671–1701 CE"), L("ରାଜା ମାନ୍ଦାରଧର ହରିଚନ୍ଦନ ମହାପାତ୍ର", "राजा मांदारधर हरिचंदन महापात्र", "Raja Mandardhar", "Raja Mandardhar"), L("ପ୍ରମାଣିତ ଶାସକ କ୍ରମର ପ୍ରଥମ ନଥିଭୁକ୍ତ ରାଜା।", "प्रथम अभिलेखित शासक।", "First recorded ruler.", "First ruler in documented Narsinghpur chronology."), "rajabati_01", "Cuttack Gazetteer (1993)", Status.DOCUMENTED),
    TimelineEntry(L("୧୯୩୮–୧୯୩୯", "1938–1939", "1938–1939", "1938–1939"), L("ପ୍ରଜାମଣ୍ଡଳ ଆନ୍ଦୋଳନ", "प्रजामंडल आंदोलन", "Prajamandal Movement", "Prajamandal"), L("ନାଗରିକ ଅଧିକାର ପାଇଁ ନରସିଂହପୁରରେ ପ୍ରଜାମଣ୍ଡଳ ଆନ୍ଦୋଳନ।", "नागरिक अधिकारों के लिए आंदोलन।", "Civil rights agitation.", "Prajamandal civic agitation."), null, "Orissa Review", Status.DOCUMENTED),
    TimelineEntry(L("୧ ଜାନୁଆରୀ ୧୯୪୮", "1 जनवरी 1948", "1 January 1948", "1 Jan 1948"), L("ଭାରତୀୟ ସଂଘରେ ମିଶ୍ରଣ", "भारतीय संघ में विलय", "Indian Union Merger", "Merger with India"), L("ଶେଷ ଶାସକ ଅନନ୍ତ ନାରାୟଣ ଭାରତୀୟ ସଂଘରେ ମିଶ୍ରଣ ପତ୍ରରେ ସ୍ୱାକ୍ଷର କଲେ।", "भारतीय संघ में विलय पर हस्ताक्षर।", "Instrument of Accession signed.", "Raja Ananta Narayan signed accession."), "rajabati_01", "Cuttack Gazetteer", Status.DOCUMENTED),
)

val personItems = listOf(
    Person("mandardhar", L("ଐତିହାସିକ ଶାସକ", "ऐतिहासिक शासक", "Historical Ruler", "Ruler"), L("ରାଜା ମାନ୍ଦାରଧର ହରିଚନ୍ଦନ ମହାପାତ୍ର", "राजा मांदारधर हरिचंदन महापात्र", "Raja Mandardhar", "Raja Mandardhar"), L("ଶାସନ: ୧୬୭୧–୧୭୦୧।", "शासन: 1671–1701।", "Ruled 1671–1701 CE.", "Ruled 1671–1701 CE.")),
    Person("ananta", L("ଅନ୍ତିମ ଶାସକ", "अंतिम शासक", "Last Ruler", "Last Ruler"), L("ରାଜା ଅନନ୍ତ ନାରାୟଣ ମାନସିଂହ", "राजा अनंत नारायण मानसिंह", "Raja Ananta Narayan", "Raja Ananta Narayan"), L("୧୯୨୧–୧୯୪୮ ପର୍ଯ୍ୟନ୍ତ ଶାସନ ଓ ୧୯୪୮ ରେ ଭାରତୀୟ ସଂଘରେ ମିଶ୍ରଣ।", "1921–1948 शासन और भारत में विलय।", "Ruled 1921–48; signed 1948 merger.", "Ruled 1921–1948; signed 1 Jan 1948 accession.")),
    Person("kanaklata", L("ଜନପ୍ରତିନିଧି", "जनप्रतिनिधि", "Representative", "Representative"), L("ରାଣୀ କନକଲତା ଦେବୀ", "रानी कनकलता देवी", "Rani Kanak Lata Devi", "Rani Kanak Lata Devi"), L("ଓଡ଼ିଶା ବିଧାନସଭାର ପୂର୍ବତନ ବିଧାୟିକା।", "ओडिशा विधानसभा की पूर्व विधायक।", "Former Odisha MLA.", "Former elected MLA in Odisha Assembly.")),
    Person("local", L("ସ୍ଥାନୀୟ ବ୍ୟକ୍ତିତ୍ୱ", "स्थानीय व्यक्तित्व", "Local Figures", "Local figures"), null, null),
)
EOF

cat > "$PKG/data/Content.kt" <<'EOF'
package com.narshingpur.heritage.data

object Content {
    private val introArticle = Article("intro", Category.INTRO,
        L("ନରସିଂହପୁରର ଇତିହାସ", "नरसिंहपुर का इतिहास", "Narshingpur Ka Itihaas", "History of Narshingpur"),
        L("କଟକ ଜିଲ୍ଲାର ଐତିହାସିକ ନରସିଂହପୁରର ପରିଚୟ।", "कटक जिले के ऐतिहासिक नरसिंहपुर का परिचय।", "Cuttack district ke Narshingpur ka parichay.", "Preliminary introduction."),
        listOf(
            Section(L(), L("ନରସିଂହପୁର ଓଡ଼ିଶାର କଟକ ଜିଲ୍ଲାର ଏକ ଐତିହାସିକ ଅଞ୍ଚଳ। ଏହା ନିଜର ରାଜକୀୟ ପରମ୍ପରା, ସଂସ୍କୃତି ଓ ଐତିହ୍ୟ ପାଇଁ ପରିଚିତ। ନରସିଂହପୁରର ଇତିହାସ ଏହାର ପୁରାତନ ରାଜଶାସନ, ରାଜବାଟୀ ଏବଂ ସ୍ଥାନୀୟ ପରମ୍ପରା ସହିତ ଜଡ଼ିତ।", "नरसिंहपुर ओडिशा के कटक जिले का एक ऐतिहासिक क्षेत्र है। यह अपनी राजशाही परंपराओं, संस्कृति और विरासत के लिए जाना जाता है।", "Narshingpur Odisha ke Cuttack district ka ek historical region hai.", "Historical region in Cuttack district, Odisha."), Status.DOCUMENTED),
            Section(L(), L("ନରସିଂହପୁର ରାଜବାଟୀ ଏହି ଅଞ୍ଚଳର ରାଜକୀୟ ଐତିହ୍ୟର ଏକ ଗୁରୁତ୍ୱପୂର୍ଣ୍ଣ ପରିଚୟ। ଆଜି ମଧ୍ୟ ନରସିଂହପୁର ନିଜର ସଂସ୍କୃତି ଓ ଧାର୍ମିକ ଆସ୍ଥା ପାଇଁ ଗୁରୁତ୍ୱ ରଖିଛି।", "नरसिंहपुर राजबाड़ी इस क्षेत्र की शाही विरासत का प्रतीक है।", "Narshingpur Rajabati royal heritage ka symbol hai.", "Narshingpur Rajabati symbolizes its royal heritage."), Status.DOCUMENTED, listOf("Imperial Gazetteer (1908); Cuttack Gazetteer (1993)")),
        )
    )
    private val historyArticle = Article("history", Category.HISTORY,
        L("ନରସିଂହପୁରର ଇତିହାସ", "नरसिंहपुर का इतिहास", "Narshingpur Ka Itihaas", "History of Narshingpur"),
        L("ଗଡ଼ଜାତ ରାଜ୍ୟରୁ ୧୯୪୮ ମିଶ୍ରଣ ପର୍ଯ୍ୟନ୍ତ।", "गड़जात रियासत से 1948 विलय तक।", "Garjat state se 1948 merger tak.", "Documented history and folklore."),
        listOf(
            Section(L("ଭୌଗୋଳିକ ସ୍ଥିତି", "भौगोलिक स्थिति", "Geography", "Geography"), L("ପୂର୍ବତନ ରାଜ୍ୟର ଆୟତନ ୧୯୯ ବର୍ଗ ମାଇଲ୍ (୧୯୦୧ ଜନସଂଖ୍ୟା ୩୯,୬୧୩)।", "क्षेत्रफल 199 वर्ग मील और 1901 जनसंख्या 39,613।", "Area 199 sq mi; 1901 population 39,613.", "199 sq mi former state bordered by the Mahanadi."), Status.DOCUMENTED, listOf("Imperial Gazetteer (1908)")),
            Section(L("ଉତ୍ପତ୍ତି (ଲୋକକଥା)", "उत्पत्ति (लोककथा)", "Legend", "Oral Legend"), L("ଜନଶ୍ରୁତି ଅନୁସାରେ ଧର୍ମ ସିଂହ ନରସିଂହ ଓ ପୋରୋଙ୍କୁ ପରାସ୍ତ କରିଥିଲେ।", "लोककथा में धर्म सिंह और नरसिंह-पोरो का उल्लेख है।", "Oral legend of Dharma Singh.", "Oral legend; no contemporary record survives."), Status.ORAL, listOf("Cobden-Ramsay (1910)")),
            Section(L("୧୯୪୮ ମିଶ୍ରଣ", "1948 विलय", "1948 Merger", "1948 Integration"), L("୧୯୩୮–୩୯ ପ୍ରଜାମଣ୍ଡଳ ଆନ୍ଦୋଳନ ପରେ ୧ ଜାନୁଆରୀ ୧୯୪୮ ରେ ମିଶ୍ରଣ।", "1938–39 प्रजामंडल के बाद 1 जनवरी 1948 को विलय।", "1 Jan 1948 Indian Union merger.", "Acceded to India on 1 January 1948."), Status.DOCUMENTED),
        ), listOf("rajabati_01", "satakosia_01")
    )
    private val royalArticle = Article("royal", Category.ROYAL,
        L("ରାଜକୀୟ ଐତିହ୍ୟ", "शाही विरासत", "Royal Heritage", "Royal Heritage"),
        L("୧୬୭୧–୧୯୪୮ ହରିଚନ୍ଦନ ମହାପାତ୍ର ରାଜବଂଶ।", "1671–1948 हरिचंदन महापात्र राजवंश।", "1671–1948 Harichandan Mahapatra dynasty.", "Verified ruler chronology."),
        listOf(Section(L("ଶାସକ କ୍ରମ", "शासक क्रम", "Rulers", "Rulers"), L("ମାନ୍ଦାରଧର (୧୬୭୧–୧୭୦୧) ଠାରୁ ଅନନ୍ତ ନାରାୟଣ (୧୯୨୧–୧୯୪୮) ପର୍ଯ୍ୟନ୍ତ ୧୧ ଜଣ ପ୍ରମାଣିତ ଶାସକ।", "मांदारधर (1671) से अनंत नारायण (1948) तक 11 प्रमाणित शासक।", "Mandardhar (1671) se Ananta Narayan (1948) tak.", "Mandardhar (1671–1701) to Ananta Narayan (1921–1948)."), Status.DOCUMENTED, listOf("Imperial & Cuttack Gazetteers"))),
        listOf("rajabati_01")
    )
    private val rajabatiArticle = Article("rajabati", Category.RAJABATI,
        L("ନରସିଂହପୁର ରାଜବାଟୀ", "नरसिंहपुर राजबाड़ी", "Narshingpur Rajabati", "Narasinghpur Rajabati"),
        L("ରାଜକୀୟ ପ୍ରାସାଦ ଓ ସିଂହଦ୍ୱାର।", "शाही महल और सिंहद्वार।", "Royal palace aur gateway.", "Historic palace and gateway."),
        listOf(Section(L("ଐତିହ୍ୟ ଓ ସ୍ଥାପତ୍ୟ", "विरासत व स्थापत्य", "Heritage", "Heritage"), L("ସିଂହଦ୍ୱାର, ଶିଖର ସ୍ତମ୍ଭ ଓ ଖିଲାଣ ଗଠନ। ନିର୍ଦ୍ଦିଷ୍ଟ ନିର୍ମାଣ ତାରିଖ ଯାଞ୍ଚ ଆବଶ୍ୟକ।", "मेहराबदार द्वार व बुर्ज। निर्माण वर्ष सत्यापन योग्य हैं।", "Arched gate aur turrets; exact dates pending.", "Arched masonry gate with twin turrets; exact dates need archival check."), Status.VERIFY)),
        listOf("rajabati_01")
    )
    private val templesArticle = Article("temples", Category.TEMPLES,
        L("ମନ୍ଦିର ଓ ଧାର୍ମିକ ଐତିହ୍ୟ", "मंदिर एवं विरासत", "Temples", "Temples"),
        L("ଚମ୍ପାନାଥ, ମା' ପ୍ରଗଳା, ବାଣେଶ୍ୱର ଓ ଜଗନ୍ନାଥ ମନ୍ଦିର।", "चम्पानाथ, प्रगला, बाणेश्वर व जगन्नाथ मंदिर।", "Champanath, Pragala, Baneswara aur Jagannath.", "Major temples of Narasinghpur."),
        listOf(Section(L("ପ୍ରମୁଖ ମନ୍ଦିର", "प्रमुख मंदिर", "Major Temples", "Major Temples"), L("ଚମ୍ପାନାଥ (ପଶ୍ଚିମାଭିମୁଖୀ), ମା' ପ୍ରଗଳା (ଅଧିଷ୍ଠାତ୍ରୀ), ବାଣେଶ୍ୱର (ASI N-OR-17) ଓ ଜଗନ୍ନାଥ ମନ୍ଦିର।", "चम्पानाथ, माँ प्रगला, बाणेश्वर (ASI) और जगन्नाथ मंदिर।", "Champanath, Maa Pragala, Baneswara aur Jagannath Mandir.", "Champanath, Maa Pragala, Baneswara (ASI N-OR-17), and Jagannath Temple."), Status.DOCUMENTED)),
        listOf("temple_01", "pragala_01", "baneswar_01", "jagannath_01")
    )
    private val cultureArticle = Article("culture", Category.CULTURE,
        L("ସଂସ୍କୃତି ଓ ପରମ୍ପରା", "संस्कृति और परंपराएँ", "Culture", "Culture"),
        L("ସଂକୀର୍ତ୍ତନ, ପାଲା ଓ ଓଡ଼ିଆ ଖାଦ୍ୟ।", "संकीर्तन, पाला व व्यंजन।", "Sankirtan, Pala aur food.", "Folk traditions and cuisine."),
        listOf(Section(L("ଜୀବନଧାରା", "जीवनशैली", "Lifestyle", "Lifestyle"), L("ସଂକୀର୍ତ୍ତନ, ପାଲା, ପଖାଳ, ଡାଲମା ଓ ପିଠାପଣା।", "संकीर्तन, पखाल, डालमा और पीठा।", "Sankirtan, Pakhala, Dalma aur Pitha.", "Sankirtan, Pala, Pakhala Bhata, Dalma, and pithas."), Status.DOCUMENTED)),
        listOf("temple_01")
    )
    private val architectureArticle = Article("architecture", Category.ARCHITECTURE,
        L("ସ୍ଥାପତ୍ୟ କଳା", "स्थापत्य कला", "Architecture", "Architecture"),
        L("କଳିଙ୍ଗ ପାଷାଣ କଳା ଓ ଖିଲାଣ ଗଠନ।", "कलिंग पाषाण कला और मेहराब।", "Kalinga carving aur arches.", "Stone carving and arched masonry."),
        listOf(Section(L("ସ୍ଥାପତ୍ୟ", "स्थापत्य", "Styles", "Styles"), L("ବାଣେଶ୍ୱରରେ କଳିଙ୍ଗ ଶିଳା କଳା ଓ ରାଜବାଟୀ/ଜଗନ୍ନାଥ ମନ୍ଦିରରେ ଖିଲାଣ ଗଠନ।", "बाणेश्वर में पाषाण कला व राजबाड़ी में मेहराब।", "Baneswara mein stone art aur Rajabati mein arches.", "Kalinga stone temples and colonial-era arches."), Status.DOCUMENTED)),
        listOf("baneswar_01", "jagannath_01", "rajabati_01")
    )
    private val festivalsArticle = Article("festivals", Category.FESTIVALS,
        L("ପର୍ବପର୍ବାଣୀ", "पर्व और उत्सव", "Festivals", "Festivals"),
        L("ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା, ପ୍ରଗଳା ଯାତ୍ରା ଓ ଶିବରାତ୍ରୀ।", "अष्टशंभू यात्रा, प्रगला यात्रा व शिवरात्रि।", "Ashtashambhu, Pragala Yatra aur Shivaratri.", "Regional festivals."),
        listOf(Section(L("ଉତ୍ସବ", "उत्सव", "Festivals", "Festivals"), L("ବସନ୍ତରେ ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା, ପ୍ରଗଳା ଯାତ୍ରା ଓ ରଥଯାତ୍ରା।", "अष्टशंभू यात्रा, प्रगला यात्रा व रथयात्रा।", "Ashtashambhu Yatra aur Ratha Yatra.", "Ashtashambhu Yatra, Pragala Yatra, and Ratha Yatra."), Status.DOCUMENTED))
    )
    private val aboutArticle = Article("about", Category.ABOUT,
        L("ପରିଚୟ ଓ ସଂରକ୍ଷଣ", "परिचय और संरक्षण", "About", "About & Preservation"),
        L("ମୂଳ ଫଟୋଗ୍ରାଫି ଓ ଇତିହାସ ସଂରକ୍ଷଣ।", "मूल फ़ोटोग्राफ़ी और इतिहास संरक्षण।", "Original photos aur history preservation.", "Preserving Narasinghpur's heritage."),
        listOf(Section(L("ପ୍ରକଳ୍ପ", "परियोजना", "Project", "Project"), L("ନେଟିଭ୍ ଆଣ୍ଡ୍ରଏଡ୍ ସଂଗ୍ରହାଳୟ ଆପ୍। ସୃଷ୍ଟିକର୍ତ୍ତା: @Keshavv_patra।", "नेटिव एंड्रॉइड संग्रहालय ऐप। निर्माता: @Keshavv_patra।", "Native Android museum app by @Keshavv_patra.", "Native Android digital museum app by @Keshavv_patra."), Status.DOCUMENTED))
    )
    private val storyDoc = Article("story-documented", Category.STORIES,
        L("ପ୍ରମାଣିତ: ୧୯୪୮ ମିଶ୍ରଣ", "प्रमाणित: 1948 विलय", "1948 Merger", "Documented: 1948 Merger"),
        L("ଗଡ଼ଜାତ ରାଜ୍ୟରୁ ଓଡ଼ିଶାର ଅଂଶ।", "गड़जात से ओडिशा का हिस्सा।", "Garjat se Odisha ka hissa.", "1938–39 Prajamandal and 1948 merger."),
        listOf(Section(L("ବୃତ୍ତାନ୍ତ", "वृत्तांत", "Narrative", "Narrative"), L("୧୯୩୮–୩୯ ପ୍ରଜାମଣ୍ଡଳ ଆନ୍ଦୋଳନ ପରେ ୧ ଜାନୁଆରୀ ୧୯୪୮ ରେ ନରସିଂହପୁର ଭାରତରେ ମିଶିଲା।", "1938–39 के बाद 1 जनवरी 1948 को विलय हुआ।", "1 Jan 1948 ko merger sign hua.", "Acceded to the Indian Union on 1 January 1948."), Status.DOCUMENTED)),
        listOf("rajabati_01")
    )
    private val storyFolk = Article("story-folklore", Category.STORIES,
        L("ଲୋକକଥା: ନରସିଂହ ଓ ଧର୍ମ ସିଂହ", "लोककथा: नरसिंह व धर्म सिंह", "Folklore: Narsingh", "Folklore: Narsingh"),
        L("ମୌଖିକ ପରମ୍ପରା ବନାମ ଅଭିଲେଖ।", "मौखिक परंपरा बनाम अभिलेख।", "Oral legend vs records.", "Oral legend kept distinct."),
        listOf(Section(L("ଲୋକକଥା", "लोककथा", "Folklore", "Folklore"), L("ଜନଶ୍ରୁତି ଧର୍ମ ସିଂହଙ୍କ କଥା କହେ, କିନ୍ତୁ ପ୍ରମାଣିତ କ୍ରମ ୧୬୭୧ ରୁ ଆରମ୍ଭ।", "लोककथा धर्म सिंह की बात कहती है, प्रमाणित क्रम 1671 से है।", "Folklore Dharma Singh ki hai; record 1671 se hai.", "Tradition cites Dharma Singh; records start in 1671."), Status.ORAL))
    )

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

cat > "$PKG/data/HeritageRepository.kt" <<'EOF'
package com.narshingpur.heritage.data
import android.content.Context
import androidx.room.Room
import com.narshingpur.heritage.data.db.*
import kotlinx.coroutines.flow.Flow

data class SearchHit(val route: String, val title: String, val snippet: String)

class HeritageRepository(context: Context) {
    private val db = Room.databaseBuilder(context, HeritageDatabase::class.java, "heritage.db").build()
    val prefs = AppPreferences(context)
    val bookmarkIds: Flow<List<String>> = db.bookmarkDao().observeIds()
    suspend fun toggleBookmark(id: String) {
        val dao = db.bookmarkDao()
        if (dao.count(id) > 0) dao.delete(id) else dao.insert(BookmarkEntity(id))
    }
    fun search(query: String, lang: Lang): List<SearchHit> {
        val q = query.trim().lowercase(); if (q.isEmpty()) return emptyList()
        val a = Content.articles.filter { art -> (listOf(art.title, art.intro) + art.sections.flatMap { listOf(it.heading, it.body) }).any { q in it.searchable() } }
            .map { SearchHit("article/${it.id}", it.title[lang], it.intro[lang].take(120)) }
        val p = Content.places.filter { q in it.name.searchable() || q in it.description.searchable() }
            .map { SearchHit("place/${it.id}", it.name[lang], it.description[lang].take(120)) }
        return a + p
    }
}
EOF

cat > "$PKG/ui/theme/Theme.kt" <<'EOF'
package com.narshingpur.heritage.ui.theme
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.comp
