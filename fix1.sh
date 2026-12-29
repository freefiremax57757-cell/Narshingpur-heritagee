#!/usr/bin/env bash
set -euo pipefail
sed -i 's/versionCode = 1/versionCode = 2/; s/versionName = "1.0.0"/versionName = "1.1.0"/' app/build.gradle.kts
PKG="app/src/main/java/com/narshingpur/heritage/data"
rm -f "$PKG/MediaContent.kt"

cat > "$PKG/PhotosData.kt" <<'EOF'
package com.narshingpur.heritage.data

private val pending = L("କ୍ୟାପସନ୍ ଅପେକ୍ଷାରେ", "कैप्शन लंबित", "Caption pending", "Caption pending")

val photoItems = listOf(
    Photo("hero_home", PhotoCategory.RAJABATI, "rajabati_01", L("ନରସିଂହପୁର ରାଜବାଟୀ — ଐତିହାସିକ ସିଂହଦ୍ୱାର।", "नरसिंहपुर राजबाड़ी — ऐतिहासिक सिंहद्वार।", "Narshingpur Rajabati — historic Simhadwara.", "Narasinghpur Rajabati — historic entrance gateway."), true),
    Photo("rajabati_01", PhotoCategory.RAJABATI, "rajabati_01", L("ନରସିଂହପୁର ରାଜବାଟୀ ମୁଖ୍ୟ ଫାଟକ।", "नरसिंहपुर राजबाड़ी मुख्य द्वार।", "Narshingpur Rajabati main gate.", "Narasinghpur Rajabati main entrance with guardian lions."), true),
    Photo("temple_01", PhotoCategory.TEMPLES, "temple_01", L("ଶ୍ରୀ ଚମ୍ପାନାଥ ଶିବ ମନ୍ଦିର, ଚମ୍ପେଶ୍ୱର।", "श्री चम्पानाथ शिव मंदिर, चम्पेश्वर।", "Sri Champanath Shiva Temple, Champeswar.", "Sri Champanath Shiva Temple, Champeswar."), true),
    Photo("pragala_01", PhotoCategory.TEMPLES, "pragala_01", L("ମା' ପ୍ରଗଳା ପୀଠ, ଜୟପୁର (ନରସିଂହପୁର)।", "माँ प्रगला पीठ, जयपुर (नरसिंहपुर)।", "Maa Pragala Pitha, Jayapur.", "Maa Pragala Pitha, Jayapur."), true),
    Photo("baneswar_01", PhotoCategory.TEMPLES, "baneswar_01", L("ବାଣେଶ୍ୱର ମନ୍ଦିର (ପଦମାଳ) — ASI ସଂରକ୍ଷିତ।", "बाणेश्वर मंदिर (पदमाल) — ASI संरक्षित।", "Baneswara Mandir, Padamala — ASI protected.", "Baneswara Mandir, Padamala — ASI-protected stone temple."), true),
    Photo("jagannath_01", PhotoCategory.TEMPLES, "jagannath_01", L("ନରସିଂହପୁର ଜଗନ୍ନାଥ ମନ୍ଦିର — ଖିଲାଣ ସ୍ଥାପତ୍ୟ।", "नरसिंहपुर जगन्नाथ मंदिर — मेहराबदार स्थापत्य।", "Narshingpur Jagannath Temple — arched style.", "Narasinghpur Jagannath Temple — arched architecture."), true),
    Photo("waterfall_deojhar", PhotoCategory.LOCATIONS, "waterfall_deojhar", L("ଦେଓଝର ଜଳପ୍ରପାତ, ତାଳପୁଞ୍ଜି।", "देवझर जलप्रपात, तालपुंजी।", "Deojhar Waterfall, Talapunji.", "Deojhar Waterfall, Talapunji."), true),
    Photo("waterfall_dabarkhola", PhotoCategory.LOCATIONS, "waterfall_dabarkhola", L("ଡାବରଖୋଲ ଜଳପ୍ରପାତ।", "डाबरखोल जलप्रपात।", "Dabarkhola Waterfall.", "Dabarkhola Waterfall — twin-level cascade."), true),
    Photo("satakosia_01", PhotoCategory.LOCATIONS, "satakosia_01", L("ସାତକୋଶିଆ ବ୍ୟାଘ୍ର ଅଭୟାରଣ୍ୟ।", "सतकोसिया टाइगर रिज़र्व।", "Satakosia Tiger Reserve.", "Satakosia Tiger Reserve (Baghamunda gate)."), true),
    Photo("royal_01", PhotoCategory.ROYAL, "royal_01", pending, false),
    Photo("culture_01", PhotoCategory.CULTURE, "culture_01", pending, false),
    Photo("festival_01", PhotoCategory.FESTIVALS, "festival_01", pending, false),
)
EOF

cat > "$PKG/PlacesData.kt" <<'EOF'
package com.narshingpur.heritage.data

val placeItems = listOf(
    Place("rajabati", L("ନରସିଂହପୁର ରାଜବାଟୀ", "नरसिंहपुर राजबाड़ी", "Narshingpur Rajabati", "Narasinghpur Rajabati"),
        L("ପୂର୍ବତନ ନରସିଂହପୁର ଗଡ଼ଜାତ ରାଜ୍ୟର ରାଜକୀୟ ପ୍ରାସାଦ। ସିଂହଦ୍ୱାରରେ ଶିଖର ସ୍ତମ୍ଭ ଓ ସିଂହ ମୂର୍ତ୍ତି ଅଛି; ରଥଯାତ୍ରା ଓ ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା ସହିତ ଜଡ଼ିତ। (ନିର୍ମାଣ ବର୍ଷ ଯାଞ୍ଚ ଆବଶ୍ୟକ)।", "पूर्व नरसिंहपुर रियासत का शाही महल। सिंहद्वार पर बुर्ज व सिंह मूर्तियाँ हैं; रथयात्रा व अष्टशंभू यात्रा से जुड़ा है।", "Purane Narsinghpur State ka royal palace. Twin turrets aur lion statues hain; Ratha Yatra aur Ashtashambhu Yatra se juda hai.", "Historic royal seat of former Narsinghpur State, linked to Ratha Yatra and Ashtashambhu Yatra. Exact wing dates need verification."),
        "Narasinghpur Rajabati, Cuttack, Odisha 754032", listOf("rajabati_01"), Status.VERIFY, listOf("Odisha Palace Archives")),
    Place("champanath", L("ଶ୍ରୀ ଚମ୍ପାନାଥ ଶିବ ମନ୍ଦିର (ଚମ୍ପେଶ୍ୱର)", "श्री चम्पानाथ शिव मंदिर (चम्पेश्वर)", "Champanath Temple (Champeswar)", "Champanath Shiva Temple"),
        L("ବିରଳ ପଶ୍ଚିମାଭିମୁଖୀ ଶିବ ମନ୍ଦିର। ଚମ୍ପା ଗଛ ମୂଳେ ପୂଜାରୁ ନାମ 'ଚମ୍ପେଶ୍ୱର' ହୋଇଥିବା ଲୋକବିଶ୍ୱାସ; କଇଁଛ ପୋଖରୀ ଓ ଅଣ-ବ୍ରାହ୍ମଣ ପୂଜା ପରମ୍ପରା ରହିଛି।", "दुर्लभ पश्चिमाभिमुखी शिव मंदिर। चम्पा वृक्ष के नीचे पूजा से 'चम्पेश्वर' नाम पड़ा; कछुआ सरोवर और गैर-ब्राह्मण पुजारी परंपरा प्रसिद्ध है।", "Rare west-facing Shiva temple. Champa tree ke neeche puja se naam pada; tortoise pond aur non-Brahmin priests famous hain.", "Rare west-facing Shiva temple at Champeswar with sacred tortoise pond and traditional non-Brahmin priesthood."),
        "Champeswar Champanath Temple, Narasinghpur, Odisha", listOf("temple_01"), Status.DOCUMENTED, listOf("Odisha Tourism; Cuttack Surveys")),
    Place("pragala", L("ମା' ପ୍ରଗଳା ପୀଠ (ଜୟପୁର)", "माँ प्रगला पीठ (जयपुर)", "Maa Pragala Pitha (Jayapur)", "Maa Pragala Pitha"),
        L("ଜୟପୁର ପାହାଡ଼ ପାଦଦେଶରେ ନରସିଂହପୁରର ଇଷ୍ଟଦେବୀ ମା' ପ୍ରଗଳାଙ୍କ ପୀଠ। ଏଠାରେ ଖଣ୍ଡା ପୂଜା ହୁଏ; ଲୋକକଥା ତାଙ୍କୁ ଧର୍ମ ସିଂହଙ୍କ କନ୍ୟା ବୋଲି କହେ।", "जयपुर के पास नरसिंहपुर की अधिष्ठात्री देवी माँ प्रगला का पीठ। यहाँ खड्ग पूजन होता है; लोककथा उन्हें धर्म सिंह की पुत्री बताती है।", "Jayapur mein Narshingpur ki tutelary goddess Maa Pragala ka pitha. Yahan sword worship hoti hai.", "Government-listed shrine of presiding deity Maa Pragala at Jayapur, noted for sword worship."),
        "Maa Pragala Temple Jayapur, Narasinghpur, Odisha", listOf("pragala_01"), Status.DOCUMENTED, listOf("Govt of Odisha; Orissa Review (2005)")),
    Place("baneswara", L("ବାଣେଶ୍ୱର / ପଦ୍ମେଶ୍ୱର ମନ୍ଦିର (ପଦମାଳ)", "बाणेश्वर / पद्मेश्वर मंदिर (पदमाल)", "Baneswara Temple (Padamala)", "Baneswaranasi Temple"),
        L("ପଦମାଳ ପାହାଡ଼ ଉପରେ ASI (N-OR-17) ସଂରକ୍ଷିତ ପଞ୍ଚାୟତନ ମନ୍ଦିର। ଏଠାରୁ ୧୧ଶ ଶତାବ୍ଦୀର ବୌଦ୍ଧ ମୂର୍ତ୍ତି (ପଦ୍ମପାଣି, ତାରା) ମିଳିଥିଲା।", "पदमाल पहाड़ी पर ASI (N-OR-17) संरक्षित पंचायतन मंदिर। यहाँ से 11वीं सदी की बौद्ध मूर्तियाँ मिली थीं।", "Padamala hill par ASI (N-OR-17) monument. Yahan se 11th-century Buddhist sculptures mile the.", "ASI Monument of National Importance (N-OR-17) at Padamala; 11th-c. Buddhist sculptures documented."),
        "20.39365,85.14466(Baneswaranasi Temple, Padamala)", listOf("baneswar_01"), Status.DOCUMENTED, listOf("ASI Odisha (N-OR-17); Orissa Review")),
    Place("jagannath_temple", L("ଶ୍ରୀ ଜଗନ୍ନାଥ ମନ୍ଦିର, ନରସିଂହପୁର", "श्री जगन्नाथ मंदिर, नरसिंहपुर", "Jagannath Temple, Narshingpur", "Jagannath Temple"),
        L("ରାଜବାଟୀ ନିକଟସ୍ଥ ଉପନିବେଶ-ପ୍ରଭାବିତ ଖିଲାଣ ସ୍ଥାପତ୍ୟ ବିଶିଷ୍ଟ ଜଗନ୍ନାଥ ମନ୍ଦିର ଓ ପରିସରସ୍ଥ ଫୁଟାଲିଙ୍ଗ ଶିବ ମନ୍ଦିର।", "राजबाड़ी के पास विशिष्ट मेहराबदार स्थापत्य वाला जगन्नाथ मंदिर एवं परिसर में फुटालिंग शिव मंदिर।", "Rajabati ke paas arched style Jagannath Temple aur Phutalinga Shiva mandir.", "Distinctive colonial-influenced arched Jagannath temple with campus Phutalinga Shiva shrine."),
        "Jagannath Temple, Narasinghpur, Cuttack, Odisha 754032", listOf("jagannath_01"), Status.DOCUMENTED, listOf("Wikipedia (Narasinghpur)")),
    Place("deojhar", L("ଦେଓଝର ଜଳପ୍ରପାତ", "देवझर जलप्रपात", "Deojhar Waterfall", "Deojhar Waterfall"),
        L("ତାଳପୁଞ୍ଜି ଜଙ୍ଗଲରେ (~୨୩ କିମି) ଓଡ଼ିଶା ପର୍ଯ୍ୟଟନ ମାନ୍ୟତାପ୍ରାପ୍ତ ୪୦ ଫୁଟ ଜଳପ୍ରପାତ ('ଦିଆଁ ଧାର')। ଶୀତ ଋତୁ ଭ୍ରମଣ ପାଇଁ ଉତ୍କୃଷ୍ଟ।", "तालपुंजी वन क्षेत्र (~23 किमी) में 40 फीट ऊँचा जलप्रपात ('दियाँ धार')। अक्टूबर–फरवरी सर्वोत्तम समय है।", "Talapunji forest (~23 km) mein 40-ft waterfall ('Dian Dhar'). Oct–Feb visit ke liye best hai.", "Odisha Tourism ~40-ft forest waterfall near Talapunji (~23 km). Best Oct–Feb."),
        "Deojhar Waterfall Talapunji, Narasinghpur, Odisha", listOf("waterfall_deojhar"), Status.DOCUMENTED, listOf("Odisha Tourism")),
    Place("dabarkhola", L("ଡାବରଖୋଲ ଜଳପ୍ରପାତ", "डाबरखोल जलप्रपात", "Dabarkhola Waterfall", "Dabarkhola Waterfall"),
        L("ଦେଓଝରଠାରୁ ପ୍ରାୟ ୫ କିମି ଦୂର ହିନ୍ଦୋଳ-ବଡ଼ମ୍ବା ଜଙ୍ଗଲରେ ଦୁଇ ସ୍ତର ବିଶିଷ୍ଟ ଜଳପ୍ରପାତ।", "देवझर से लगभग 5 किमी दूर दो-स्तरीय वन जलप्रपात।", "Deojhar se ~5 km door two-level forest waterfall.", "Twin-tiered forest waterfall ~5 km from Deojhar Nature Park."),
        "Dabarkhola Waterfall, Cuttack, Odisha", listOf("waterfall_dabarkhola"), Status.DOCUMENTED, listOf("Odisha Eco-Tourism")),
    Place("satakosia", L("ସାତକୋଶିଆ ଗଣ୍ଡ ଓ ଅଭୟାରଣ୍ୟ", "सतकोसिया गॉर्ज एवं अभयारण्य", "Satakosia Gorge", "Satakosia Gorge"),
        L("ମହାନଦୀର ୨୨ କିମି ଦୀର୍ଘ ଗଣ୍ଡ (ଓଡ଼ିଶାର ସର୍ବବୃହତ) ଓ ସାତକୋଶିଆ ବ୍ୟାଘ୍ର ଅଭୟାରଣ୍ୟ।", "महानदी का 22 किमी लंबा गॉर्ज (ओडिशा का सबसे बड़ा) और सतकोसिया टाइगर रिज़र्व।", "Mahanadi ka 22 km gorge aur Satakosia Tiger Reserve.", "Odisha's largest Mahanadi river gorge (~22 km) and Tiger Reserve."),
        "Satakosia Gorge Wildlife Sanctuary, Odisha", listOf("satakosia_01"), Status.DOCUMENTED, listOf("Govt of Odisha")),
)
EOF
