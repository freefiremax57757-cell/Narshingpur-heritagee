#!/usr/bin/env bash
set -euo pipefail

sed -i 's/versionCode = 1/versionCode = 2/; s/versionName = "1.0.0"/versionName = "1.1.0"/' app/build.gradle.kts

PKG="app/src/main/java/com/narshingpur/heritage"

cat > "$PKG/data/MediaContent.kt" <<'EOF'
package com.narshingpur.heritage.data

private val pending = L("କ୍ୟାପସନ୍ ଅପେକ୍ଷାରେ", "कैप्शन लंबित", "Caption pending", "Caption pending")

val photoItems = listOf(
    Photo("hero_home", PhotoCategory.RAJABATI, "rajabati_01", L("ନରସିଂହପୁର ରାଜବାଟୀ — ଐତିହାସିକ ରାଜକୀୟ ପ୍ରବେଶ ଦ୍ୱାର (ସିଂହଦ୍ୱାର)।", "नरसिंहपुर राजबाड़ी — ऐतिहासिक शाही प्रवेश द्वार (सिंहद्वार)।", "Narshingpur Rajabati — historic royal entrance gateway (Simhadwara).", "Narasinghpur Rajabati — historic arched royal entrance gateway."), true),
    Photo("rajabati_01", PhotoCategory.RAJABATI, "rajabati_01", L("ନରସିଂହପୁର ରାଜବାଟୀ ମୁଖ୍ୟ ଫାଟକ — ଶିଖର ସ୍ତମ୍ଭ, ଖିଲାଣ ଗଠନ ଓ ସିଂହ ମୂର୍ତ୍ତି।", "नरसिंहपुर राजबाड़ी मुख्य द्वार — बुर्ज, मेहराब और सिंह मूर्तियाँ।", "Narshingpur Rajabati main gate — twin turrets, arch aur lion statues.", "Narasinghpur Rajabati main entrance — archway with twin turrets and guardian lions."), true),
    Photo("temple_01", PhotoCategory.TEMPLES, "temple_01", L("ଶ୍ରୀ ଚମ୍ପାନାଥ ଶିବ ମନ୍ଦିର, ଚମ୍ପେଶ୍ୱର — ପଶ୍ଚିମାଭିମୁଖୀ ପିଢ଼ା ଦେଉଳ ଓ ମନ୍ଦିର ପ୍ରାଙ୍ଗଣ।", "श्री चम्पानाथ शिव मंदिर, चम्पेश्वर — पश्चिमाभिमुखी पीढ़ा देउल एवं प्रांगण।", "Sri Champanath Shiva Temple, Champeswar — west-facing Pidha Deula.", "Sri Champanath Shiva Temple, Champeswar — west-facing Pidha Deula complex."), true),
    Photo("pragala_01", PhotoCategory.TEMPLES, "pragala_01", L("ମା' ପ୍ରଗଳା ପୀଠ, ଜୟପୁର (ନରସିଂହପୁର) — ସବୁଜ ପାହାଡ଼ ପାଦଦେଶରେ ଇଷ୍ଟଦେବୀଙ୍କ ପୀଠ।", "माँ प्रगला पीठ, जयपुर (नरसिंहपुर) — वन क्षेत्र में स्थित इष्टदेवी मंदिर।", "Maa Pragala Pitha, Jayapur — forest hills ke paas presiding deity ka mandir.", "Maa Pragala Pitha, Jayapur — forest-backed shrine of the presiding deity."), true),
    Photo("baneswar_01", PhotoCategory.TEMPLES, "baneswar_01", L("ବାଣେଶ୍ୱର ମନ୍ଦିର (ପଦମାଳ) — ASI ସଂରକ୍ଷିତ କଳିଙ୍ଗ ପାଷାଣ ଦେଉଳ ସ୍ଥାପତ୍ୟ।", "बाणेश्वर मंदिर (पदमाल) — ASI संरक्षित कलिंग पाषाण मंदिर स्थापत्य।", "Baneswara Mandir, Padamala — ASI protected Kalinga stone temple.", "Baneswara Mandir, Padamala — ASI-protected Kalinga stone temple tower."), true),
    Photo("jagannath_01", PhotoCategory.TEMPLES, "jagannath_01", L("ନରସିଂହପୁର ଜଗନ୍ନାଥ ମନ୍ଦିର — ଉପନିବେଶ-ପ୍ରଭାବିତ ଖିଲାଣ ସ୍ଥାପତ୍ୟ ଓ ଚତୁର୍ଦ୍ଧା ମୂର୍ତ୍ତି।", "नरसिंहपुर जगन्नाथ मंदिर — विशिष्ट मेहराबदार स्थापत्य और चतुर्धा विग्रह।", "Narshingpur Jagannath Temple — colonial-influenced arches aur Chaturdha Murti.", "Narasinghpur Jagannath Temple — arched architecture and Chaturdha Murti."), true),
    Photo("waterfall_deojhar", PhotoCategory.LOCATIONS, "waterfall_deojhar", L("ଦେଓଝର ଜଳପ୍ରପାତ, ତାଳପୁଞ୍ଜି (ନରସିଂହପୁର) — ପ୍ରାକୃତିକ ବଣୁଆ ଝରଣା।", "देवझर जलप्रपात, तालपुंजी (नरसिंहपुर) — घने जंगल के बीच प्राकृतिक झरना।", "Deojhar Waterfall, Talapunji — jungle ke beech prakritik jharna.", "Deojhar Waterfall, Talapunji — ~40-ft forest cascade."), true),
    Photo("waterfall_dabarkhola", PhotoCategory.LOCATIONS, "waterfall_dabarkhola", L("ଡାବରଖୋଲ ଜଳପ୍ରପାତ — ବଡ଼ମ୍ବା-ନରସିଂହପୁର ସୀମାନ୍ତ ଦୁଇ ସ୍ତରୀୟ ଜଳପ୍ରପାତ।", "डाबरखोल जलप्रपात — बड़म्बा-नरसिंहपुर वन क्षेत्र का दो-स्तरीय झरना।", "Dabarkhola Waterfall — Badamba-Narasinghpur range ka twin waterfall.", "Dabarkhola Waterfall — twin-level cascade in the Cuttack hill range."), true),
    Photo("satakosia_01", PhotoCategory.LOCATIONS, "satakosia_01", L("ସାତକୋଶିଆ ବ୍ୟାଘ୍ର ଅଭୟାରଣ୍ୟ (ବାଘମୁଣ୍ଡା ପ୍ରବେଶ ଦ୍ୱାର) ଓ ମହାନଦୀ ଗଣ୍ଡ।", "सतकोसिया टाइगर रिज़र्व (बाघमुंडा द्वार) — महानदी गॉर्ज से सटा अभयारण्य।", "Satakosia Tiger Reserve (Baghamunda gate) — Mahanadi gorge reserve.", "Satakosia Tiger Reserve (Baghamunda entrance) adjoining the Mahanadi Gorge."), true),
    Photo("royal_01", PhotoCategory.ROYAL, "royal_01", pending, false),
    Photo("culture_01", PhotoCategory.CULTURE, "culture_01", pending, false),
    Photo("festival_01", PhotoCategory.FESTIVALS, "festival_01", pending, false),
)

val placeItems = listOf(
    Place(
        "rajabati",
        L("ନରସିଂହପୁର ରାଜବାଟୀ", "नरसिंहपुर राजबाड़ी", "Narshingpur Rajabati (Palace)", "Narasinghpur Rajabati"),
        L(
            "ନରସିଂହପୁର ସହରର ହୃଦୟରେ ଅବସ୍ଥିତ ପୂର୍ବତନ ଗଡ଼ଜାତ ରାଜ୍ୟର ରାଜକୀୟ ପ୍ରାସାଦ ଓ ପ୍ରଶାସନିକ କେନ୍ଦ୍ର। ଏହାର ସିଂହଦ୍ୱାରରେ ଦୁଇ ପାର୍ଶ୍ୱରେ ଶିଖର ସ୍ତମ୍ଭ, ଖିଲାଣ ଗଠନ ଓ ସିଂହ ମୂର୍ତ୍ତି ଦେଖାଯାଏ। ବସନ୍ତ ଋତୁର ଅଷ୍ଟଶମ୍ଭୁ ଯାତ୍ରା ଓ ରଥଯାତ୍ରା ପରମ୍ପରା ସହିତ ରାଜବାଟୀ ପ୍ରାଙ୍ଗଣ ନିବିଡ଼ ଭାବେ ଜଡ଼ିତ। (ନିର୍ମାଣ ବର୍ଷ ଓ ରାଣୀ ମହଲ ଅଂଶର ବିବରଣୀ ଅଭିଲେଖ ଯାଞ୍ଚ ଆବଶ୍ୟକ)।",
            "नरसिंहपुर शहर के केंद्र में स्थित पूर्व गड़जात रियासत का शाही महल और ऐतिहासिक प्रशासनिक केंद्र। इसके सिंहद्वार पर दोनों ओर बुर्ज, मेहराब और सिंह मूर्तियाँ हैं। रथयात्रा और वसंत की अष्टशंभू यात्रा से इसका प्रांगण गहराई से जुड़ा है। (निर्माण वर्षों का अभिलेखीय सत्यापन आवश्यक है)।",
            "Narasinghpur town ke center mein sthit former Garjat state ka royal palace aur historic center. Iske Simhadwara par twin turrets, arches aur lion statues hain. Ratha Yatra aur spring ki Ashtashambhu Yatra se yeh courtyard juda hai. (Exact wing dates archival verification ke liye marked hain).",
            "Historic royal seat of former Narsinghpur State in Narasinghpur town. Features an arched masonry Simhadwara with twin turrets and guardian lions, closely linked to Ratha Yatra and spring's Ashtashambhu Yatra. Exact wing construction dates require archival verification."
        ),
        "Narasinghpur Rajabati, Cuttack, Odisha 754032", listOf("rajabati_01"), Status.VERIFY, listOf("Odisha Palace Archives; Regional Heritage Records")
    ),
    Place(
        "champanath",
        L("ଶ୍ରୀ ଚମ୍ପାନାଥ ଶିବ ମନ୍ଦିର (ଚମ୍ପେଶ୍ୱର)", "श्री चम्पानाथ शिव मंदिर (चम्पेश्वर)", "Champanath Shiva Temple (Champeswar)", "Champanath Shiva Temple (Champeswar)"),
        L(
            "ଚମ୍ପେଶ୍ୱର ଗ୍ରାମରେ ଅବସ୍ଥିତ ଏହି ପ୍ରାଚୀନ ଶିବ ମନ୍ଦିର ପାରମ୍ପରିକ ପୂର୍ବାଭିମୁଖୀ ମନ୍ଦିରଠାରୁ ଭିନ୍ନ — ଏଠାରେ ଶିବଲିଙ୍ଗ ପଶ୍ଚିମାଭିମୁଖୀ। ଲୋକକଥା ଅନୁସାରେ ପ୍ରଥମେ ଏକ ଚମ୍ପା ଗଛ ମୂଳେ ପୂଜା ଆରମ୍ଭ ହୋଇଥିବାରୁ ଗ୍ରାମର ନାମ ଚମ୍ପେଶ୍ୱର ହୋଇଥିଲା। ମନ୍ଦିର ପୁଷ୍କରିଣୀରେ ବହୁ ପୁରାତନ କଇଁଛ ଓ ମାଛ ବାସ କରନ୍ତି ଏବଂ ଏଠାରେ ଅଣ-ବ୍ରାହ୍ମଣ ପୂଜକଙ୍କ ଦ୍ୱାରା ପୂଜା ହେବାର ପ୍ରାଚୀନ ସମାବେଶୀ ପରମ୍ପରା ରହିଛି। ମହାଶିବରାତ୍ରୀ ଓ ଶ୍ରାବଣ ମାସରେ ପ୍ରବଳ ଭକ୍ତ ସମାଗମ ହୁଏ।",
            "चम्पेश्वर ग्राम में स्थित यह प्राचीन शिव मंदिर अन्य हिंदू मंदिरों से भिन्न है क्योंकि यहाँ शिवलिंग पश्चिमाभिमुखी है। लोकमान्यता है कि पहले चम्पा वृक्ष के नीचे पूजा शुरू होने से इसका नाम चम्पेश्वर पड़ा। मंदिर सरोवर में सैकड़ों कछुए निवास करते हैं और यहाँ लंबे समय से गैर-ब्राह्मण पुजारियों द्वारा पूजा की समावेशी परंपरा रही है। महाशिवरात्रि व श्रावण में बड़ा मेला लगता है।",
            "Champeswar village mein sthit yeh prachin Shiva mandir baaki east-facing temples se alag hai kyunki iska Shivling west-facing hai. Local tradition kehti hai ki Champa tree ke neeche puja shuru hone se gaon ka naam Champeswar pada. Temple pond mein kai tortoises rehte hain aur yahan non-Brahmin priests puja karte hain. Maha Shivaratri aur Shravan mein badi bheed hoti hai.",
            "Located at Champeswar (~10–15 km from town), this shrine features a rare west-facing Shiva Lingam. Local tradition traces the name to early worship beneath a Champa tree. Noted for its sacred tortoise pond and long-standing inclusive tradition of non-Brahmin priests, with major gatherings on Maha Shivaratri and Shravan."
        ),
        "Champeswar Champanath Temple, Narasinghpur, Odisha", listOf("temple_01"), Status.DOCUMENTED, listOf("Odisha Tourism; Cuttack Regional Heritage Surveys")
    ),
    Place(
        "pragala",
        L("ମା' ପ୍ରଗଳା ପୀଠ (ଜୟପୁର)", "माँ प्रगला पीठ (जयपुर)", "Maa Pragala Pitha (Jayapur)", "Maa Pragala Pitha (Jayapur)"),
        L(
            "ଜୟପୁର ଗ୍ରାମ ନିକଟସ୍ଥ ଜଙ୍ଗଲ ଓ ପାହାଡ଼ ପରିବେଷ୍ଟିତ ଏହି ଶକ୍ତିପୀଠ ନରସିଂହପୁରର ଅଧିଷ୍ଠାତ୍ରୀ ଦେବୀ (ଇଷ୍ଟଦେବୀ) ମା' ପ୍ରଗଳାଙ୍କୁ ସମର୍ପିତ, ଯିଏ ପୂର୍ବତନ ରାଜପରିବାରର କୁଳଦେବୀ ଥିଲେ। ସ୍ଥାନୀୟ ଲୋକକଥା ଅନୁସାରେ ରାଜା ଧର୍ମ ସିଂହଙ୍କ କନ୍ୟା ପ୍ରଗଳା ଅନୁଗୁଳ ଆକ୍ରମଣରୁ ପିତାଙ୍କୁ ରକ୍ଷା କରିବାକୁ ଯାଇ ଆତ୍ମବଳି ଦେଇଥିଲେ। ଏଠାରେ ଦେବୀଙ୍କୁ ଖଣ୍ଡା (ତରବାରି) ରୂପରେ ପୂଜା କରାଯାଏ ଏବଂ ଏହା ଶୀତ ଋତୁର ପ୍ରସିଦ୍ଧ ପିକନିକ୍ ସ୍ଥଳ ମଧ୍ୟ ଅଟେ।",
            "जयपुर गाँव के पास वन और पहाड़ियों से घिरा यह शक्तिपीठ नरसिंहपुर की अधिष्ठात्री देवी एवं राजपरिवार की कुलदेवी माँ प्रगला को समर्पित है। लोककथा के अनुसार राजा धर्म सिंह की पुत्री प्रगला ने अंगुल के आक्रमण से पिता को बचाने हेतु प्राण न्योछावर किए थे। यहाँ देवी की पूजा खड्ग (तलवार) के रूप में होती है और यह एक शांत पिकनिक स्थल भी है।",
            "Jayapur ke paas forest aur hills ke beech sthit yeh Shakti Pitha Narshingpur ki tutelary goddess aur royal family ki kuldevi Maa Pragala ko samarpit hai. Folklore ke mutabik Raja Dharma Singh ki beti Pragala ne Angul attack se pita ko bachane ke liye balidaan diya tha. Yahan devi ki worship sword (khadga) ke roop mein hoti hai.",
            "Recorded by the Government of Odisha as the shrine of Maa Pragala, presiding tutelary deity of Narasinghpur's ruling chiefs. Located in forested hills near Jayapur (~15 km from town). Oral tradition remembers Pragala as King Dharma Singh's daughter; the deity is worshipped in the form of a sword."
        ),
        "Maa Pragala Temple Jayapur, Narasinghpur, Odisha", listOf("pragala_01"), Status.DOCUMENTED, listOf("Government of Odisha (Cuttack Portal); Orissa Review (2005)")
    ),
    Place(
        "baneswara",
        L("ବାଣେଶ୍ୱର / ପଦ୍ମେଶ୍ୱର ମନ୍ଦିର (ପଦମାଳ)", "बाणेश्वर / पद्मेश्वर मंदिर (पदमाल)", "Baneswara / Padmeswara (Padamala)", "Baneswaranasi Temple (Padamala)"),
        L(
            "ମହାନଦୀ ବାମ ତଟ ପଦମାଳ-ଏକଦାଳ ନିକଟସ୍ଥ ପାହାଡ଼ ଉପରେ ଅବସ୍ଥିତ ଭାରତୀୟ ପ୍ରତ୍ନତତ୍ତ୍ୱ ସର୍ବେକ୍ଷଣ (ASI) ଦ୍ୱାରା ଜାତୀୟ ଗୁରୁତ୍ୱପୂର୍ଣ୍ଣ ସ୍ମାରକୀ (N-OR-17) ଭାବେ ସଂରକ୍ଷିତ। ପଞ୍ଚାୟତନ ଶୈଳୀର ରେଖ ଦେଉଳ ଓ ପିଢ଼ା ଜଗମୋହନ ସହିତ ସୂକ୍ଷ୍ମ ଶିଳା ଖୋଦେଇ ଦେଖିବାକୁ ମିଳେ। ଏଠାରୁ ୧୧ଶ ଶତାବ୍ଦୀର ପଦ୍ମପାଣି ଅବଲୋକିତେଶ୍ୱର ଓ ତାରା ଦେବୀଙ୍କ ବୌଦ୍ଧ ମୂର୍ତ୍ତି ମିଳିଥିବା ଗବେଷଣାରୁ ଜଣାଯାଏ, ଯାହା ଶୈବ ଓ ବୌଦ୍ଧ ପରମ୍ପରାର ସଙ୍ଗମ ଦର୍ଶାଏ। (ଲୋକକଥା ଏହାକୁ ବାଣାସୁରଙ୍କ ସହିତ ଯୋଡ଼େ)।",
            "महानदी तट पर पदमाल-एकदाल पहाड़ी पर स्थित यह स्थल भारतीय पुरातत्व सर्वेक्षण (ASI N-OR-17) द्वारा राष्ट्रीय महत्व का संरक्षित स्मारक घोषित है। पंचायतन शैली के इस मंदिर में सूक्ष्म पाषाण नक्काशी है। ऐतिहासिक अभिलेखों के अनुसार बाणेश्वरनासी से 11वीं सदी की पद्मपाणि अवलोकितेश्वर एवं तारा की बौद्ध प्रतिमाएँ भी प्राप्त हुई थीं, जो शैव-बौद्ध संगम दर्शाती हैं। (लोककथा इसे बाणासुर से जोड़ती है)।",
            "Mahanadi ke left bank par Padamala-Ekadal hillock par sthit yeh ASI Monument of National Importance (N-OR-17) hai. Panchayatana style ke Rekha temple mein fine stone carvings hain. Records ke mutabik Baneswaranasi se 11th century ke Padmapani Avalokiteshvara aur Tara Buddhist sculptures bhi mile the. (Folklore ise Banasura se jodti hai).",
            "An ASI Monument of National Importance (N-OR-17) on Baneswar hillock along the Mahanadi at Padamala. Features a Panchayatana Kalinga temple tower with rich stonework. Archaeological records also document 11th-century Buddhist sculptures (Padmapani Avalokiteshvara and Tara) recovered from Baneswaranasi, reflecting medieval religious convergence. Oral legend links it to Banasura."
        ),
        "20.39365,85.14466(Baneswaranasi Temple, Padamala)", listOf("baneswar_01"), Status.DOCUMENTED, listOf("ASI Monuments of National Importance (N-OR-17); Orissa Review (2005)")
    ),
    Place(
        "jagannath_temple",
        L("ଶ୍ରୀ ଜଗନ୍ନାଥ ମନ୍ଦିର, ନରସିଂହପୁର", "श्री जगन्नाथ मंदिर, नरसिंहपुर", "Jagannath Temple, Narshingpur", "Jagannath Temple, Narasinghpur"),
        L(
            "ନରସିଂହପୁର ରାଜବାଟୀ ନିକଟରେ ଅବସ୍ଥିତ ଏହି ଶ୍ରୀ ଜଗନ୍ନାଥ ମନ୍ଦିର ଓଡ଼ିଶାର ପାରମ୍ପରିକ ଦେଉଳ ଶୈଳୀଠାରୁ ସମ୍ପୂର୍ଣ୍ଣ ଭିନ୍ନ — ଏଥିରେ ଉପନିବେଶ-ପ୍ରଭାବିତ ପ୍ରାସାଦ ଶୈଳୀର ତୀକ୍ଷ୍ଣ ଖିଲାଣ, ସ୍ତମ୍ଭ ଓ ବାରଣ୍ଡା ଦେଖାଯାଏ। ଗର୍ଭଗୃହରେ ଚତୁର୍ଦ୍ଧା ମୂର୍ତ୍ତି (ଜଗନ୍ନାଥ, ବଳଭଦ୍ର, ସୁଭଦ୍ରା ଓ ସୁଦର୍ଶନ) ପୂଜିତ ହୁଅନ୍ତି। ମନ୍ଦିର ପରିସରରେ ଭୂମିରୁ ସ୍ୱୟଂ ଉତ୍ପନ୍ନ 'ଫୁଟାଲିଙ୍ଗ' ନାମକ ଏକ ଛୋଟ ଶିବ ମନ୍ଦିର ମଧ୍ୟ ରହିଛି।",
            "नरसिंहपुर राजबाड़ी के निकट स्थित यह जगन्नाथ मंदिर ओडिशा की पारंपरिक देउल शैली से बिल्कुल अलग अपनी औपनिवेशिक-प्रभावित मेहराबदार महल-शैली वास्तुकला के लिए जाना जाता है। यहाँ चतुर्धा विग्रह (जगन्नाथ, बलभद्र, सुभद्रा, सुदर्शन) की पूजा होती है और परिसर में स्वयंभू 'फुटालिंग' शिव मंदिर भी स्थित है।",
            "Narshingpur Rajabati ke paas sthit yeh Jagannath Temple traditional Kalinga towers se bilkul alag apni colonial-influenced pointed arches aur palace-style architecture ke liye jaana jaata hai. Campus mein swayambhu 'Phutalinga' Shiva shrine bhi hai.",
            "Adjacent to the Rajabati, this Jagannath Temple stands out from typical Kalinga temples for its colonial-influenced pointed-arch colonnades and crenellated palace roofline. Houses the Chaturdha Murti alongside a small Phutalinga (self-manifested) Shiva shrine in the compound."
        ),
        "Jagannath Temple, Narasinghpur, Cuttack, Odisha 754032", listOf("jagannath_01"), Status.DOCUMENTED, listOf("Wikipedia (Narasinghpur); Regional Heritage Documentation")
    ),
    Place(
        "deojhar",
        L("ଦେଓଝର ଜଳପ୍ରପାତ ଓ ପ୍ରକୃତି ଉଦ୍ୟାନ", "देवझर जलप्रपात एवं नेचर पार्क", "Deojhar Waterfall & Nature Park", "Deojhar Waterfall & Nature Park"),
        L(
            "ନରସିଂହପୁର ସହରଠାରୁ ପ୍ରାୟ ୨୩ କିମି ଦୂର ତାଳପୁଞ୍ଜି (ହିନ୍ଦୋଳ-ବଡ଼ମ୍ବା ଜଙ୍ଗଲ ରେଞ୍ଜ) ରେ ଅବସ୍ଥିତ ଓଡ଼ିଶା ପର୍ଯ୍ୟଟନ ମାନ୍ୟତାପ୍ରାପ୍ତ ପ୍ରାୟ ୪୦ ଫୁଟ ଉଚ୍ଚ ଜଳପ୍ରପାତ (ସ୍ଥାନୀୟ ନାମ 'ଦିଆଁ ଧାର')। ପାଦଦେଶରେ ଛୋଟ ଶିଶୁ ଉଦ୍ୟାନ ଓ ଜଙ୍ଗଲ ପଥ ରହିଛି। ବର୍ଷା ପରେ ଶୀତ ଋତୁ (ଅକ୍ଟୋବର–ଫେବୃଆରୀ) ଭ୍ରମଣ ପାଇଁ ସର୍ବୋତ୍ତମ; ଖରାଦିନେ ପାଣି ଶୁଖିଯାଏ ଏବଂ ଜଙ୍ଗଲ ଭିତରେ ମୋବାଇଲ୍ ନେଟୱର୍କ କମ୍ ରହେ।",
            "नरसिंहपुर से लगभग 23 किमी दूर तालपुंजी वन क्षेत्र में स्थित यह ओडिशा पर्यटन मान्यता प्राप्त लगभग 40 फीट ऊँचा जलप्रपात है, जिसे स्थानीय रूप से 'दियाँ धार' भी कहते हैं। अक्टूबर से फरवरी घूमने का सर्वोत्तम समय है (गर्मियों में सूख जाता है और वन क्षेत्र में मोबाइल सिग्नल कमजोर रहता है)।",
            "Narasinghpur se ~23 km door Talapunji (Hindol-Badamba forest) mein Odisha Tourism recognized ~40-ft waterfall (locally 'Dian Dhar'). Oct–Feb visit ke liye best hai; summer mein dry hota hai aur forest mein mobile network weak rehta hai.",
            "Recognized by Odisha Tourism and locally called 'Dian Dhar', this ~40-ft forest cascade sits ~23 km from Narasinghpur near Talapunji with a foothills park. Best visited October–February (dries in summer; limited mobile signal inside the forest)."
        ),
        "Deojhar Waterfall Talapunji, Narasinghpur, Odisha", listOf("waterfall_deojhar"), Status.DOCUMENTED, listOf("Odisha Tourism Directory; Cuttack District Records")
    ),
    Place(
        "dabarkhola",
        L("ଡାବରଖୋଲ ଜଳପ୍ରପାତ", "डाबरखोल जलप्रपात", "Dabarkhola Waterfall", "Dabarkhola Waterfall"),
        L(
            "ଦେଓଝର ପ୍ରକୃତି ଉଦ୍ୟାନଠାରୁ ପ୍ରାୟ ୫ କିମି ଦୂର ହିନ୍ଦୋଳ-ବଡ଼ମ୍ବା ଜଙ୍ଗଲ ରେଞ୍ଜରେ ଅବସ୍ଥିତ ଦୁଇ ସ୍ତର ବିଶିଷ୍ଟ (ଛୋଟ ଓ ବଡ଼ ଡାବରଖୋଲ) ଜଳପ୍ରପାତ। ଘଞ୍ଚ ସବୁଜ ପର୍ବତମାଳା ମଧ୍ୟରେ ଟ୍ରେକିଂ ଓ ପ୍ରକୃତି ଫଟୋଗ୍ରାଫି ପାଇଁ ଏହା ଏକ ଲୋକପ୍ରିୟ ପର୍ଯ୍ୟଟନ ସ୍ଥଳ।",
            "देवझर नेचर पार्क से लगभग 5 किमी दूर हिंदोल-बड़म्बा वन क्षेत्र में स्थित दो-स्तरीय (छोटा और बड़ा डाबरखोल) जलप्रपात। हरे-भरे जंगलों के बीच ट्रेकिंग और नेचर फ़ोटोग्राफ़ी के लिए प्रसिद्ध।",
            "Deojhar Nature Park se ~5 km door Hindol-Badamba forest mein do-level waterfall (Chhota aur Bada Dabarkhola). Green hills ke beech trekking aur photography ke liye popular hai.",
            "Two-tiered forest waterfall (Small and Bada Dabarkhola) ~5 km from Deojhar Nature Park in the Hindol–Badamba forest range, popular for monsoon/winter day treks and forest views."
        ),
        "Dabarkhola Waterfall, Cuttack, Odisha", listOf("waterfall_dabarkhola"), Status.DOCUMENTED, listOf("Odisha Eco-Tourism Guides")
    ),
    Place(
        "satakosia",
        L("ସାତକୋଶିଆ ଗଣ୍ଡ ଓ ବ୍ୟାଘ୍ର ଅଭୟାରଣ୍ୟ", "सतकोसिया गॉर्ज एवं टाइगर रिज़र्व", "Satakosia Gorge & Tiger Reserve", "Satakosia Gorge & Tiger Reserve"),
        L(
            "ନରସିଂହପୁରର ଦକ୍ଷିଣ-ପଶ୍ଚିମ ଜଙ୍ଗଲ ସୀମାନ୍ତକୁ ଲାଗି ମହାନଦୀ ପୂର୍ବଘାଟ ପର୍ବତମାଳାକୁ ଚିରି ପ୍ରାୟ ୨୨ କିମି (୭ କୋଶ) ଦୀର୍ଘ 'ସାତକୋଶିଆ ଗଣ୍ଡ' ସୃଷ୍ଟି କରିଛି, ଯାହା ଓଡ଼ିଶାର ସର୍ବବୃହତ ନଦୀ ଗଣ୍ଡ। ଏହା ସାତକୋଶିଆ ବ୍ୟାଘ୍ର ଓ ବନ୍ୟପ୍ରାଣୀ ଅଭୟାରଣ୍ୟର ଅଂଶ (ବାଘମୁଣ୍ଡା ଓ ଟିକରପଡ଼ା ପ୍ରବେଶ ପଥ) ଏବଂ ପ୍ରକୃତି ପର୍ଯ୍ୟଟନ ପାଇଁ ବିଖ୍ୟାତ।",
            "नरसिंहपुर की पहाड़ी सीमा के साथ महानदी पूर्वी घाट की पहाड़ियों को चीरकर लगभग 22 किमी (सात कोस) लंबा 'सतकोसिया गॉर्ज' बनाती है, जो ओडिशा का सबसे बड़ा नदी गॉर्ज है। यह सतकोसिया टाइगर रिज़र्व (बाघमुंडा प्रवेश द्वार) और वन्यजीव संरक्षण का प्रमुख केंद्र है।",
            "Narasinghpur ke southern forest border ke paas Mahanadi Eastern Ghats ko kaatkar ~22 km (7 kos) lamba 'Satakosia Gorge' banati hai—Odisha ka sabse bada river gorge. Yeh Satakosia Tiger Reserve (Baghamunda entry) ka hissa hai.",
            "Bordering Narasinghpur's forested flanks, the Mahanadi cuts a ~22-km ('sat-kos') gorge through the Eastern Ghats—Odisha's largest river gorge—forming Satakosia Tiger Reserve (accessible via Baghamunda and Tikarpada)."
        ),
        "Satakosia Gorge Wildlife Sanctuary, Odisha", listOf("satakosia_01"), Status.DOCUMENTED, listOf("Government of Odisha; Satakosia Wildlife Records")
    ),
)

val timelineItems = listOf(
    TimelineEntry(L("୧୧ଶ ଶତାବ୍ଦୀ (ପ୍ରତ୍ନତାତ୍ତ୍ୱିକ)", "11वीं सदी (पुरातत्व)", "11th Century (Archaeology)", "11th Century"), L("ବାଣେଶ୍ୱରନାସୀ ବୌଦ୍ଧ-ଶୈବ କଳା", "बाणेश्वरनासी बौद्ध-शैव शिल्प", "Baneswaranasi Sculptures", "Baneswaranasi archaeological era"), L("ପଦମାଳ ନିକଟସ୍ଥ ବାଣେଶ୍ୱରନାସୀରୁ ୧୧ଶ ଶତାବ୍ଦୀର ପଦ୍ମପାଣି ଅବଲୋକିତେଶ୍ୱର ଓ ତାରା ଦେବୀଙ୍କ ମୂର୍ତ୍ତି ଆବିଷ୍କୃତ, ଯାହା ମଧ୍ୟଯୁଗୀୟ ଧର୍ମ ସମନ୍ୱୟ ଦର୍ଶାଏ।", "बाणेश्वरनासी से 11वीं सदी की पद्मपाणि और तारा प्रतिमाएँ प्राप्त हुईं।", "11th century ke Padmapani aur Tara sculptures mile.", "11th-century Buddhist sculptures (Padmapani, Tara) documented from Baneswaranasi."), "baneswar_01", "Orissa Review (2005); ASI Records", Status.DOCUMENTED),
    TimelineEntry(L("୧୩ଶ ଶତାବ୍ଦୀ (କିମ୍ବଦନ୍ତୀ)", "13वीं सदी (लोककथा)", "13th Century (Legend)", "13th Century (Oral Tradition)"), L("ନରସିଂହ ଓ ଧର୍ମ ସିଂହଙ୍କ ଲୋକକଥା", "नरसिंह व धर्म सिंह कथा", "Founding Legend", "Founding legend"), L("ମୌଖିକ ପରମ୍ପରା ଅନୁସାରେ ରାଜପୁତ ସାମନ୍ତ ଧର୍ମ ସିଂହ ଦୁଇ କନ୍ଧ ସର୍ଦ୍ଦାର ନରସିଂହ ଓ ପୋରୋଙ୍କୁ ପରାସ୍ତ କରିଥିଲେ (କୌଣସି ସମକାଳୀନ ଅଭିଲେଖ ମିଳିନାହିଁ)।", "लोक-परंपरा में धर्म सिंह द्वारा नरसिंह व पोरो को हराने की कथा। कोई समकालीन अभिलेख नहीं।", "Oral legend of Dharma Singh defeating Narsingh aur Poro.", "Oral legend; Imperial Gazetteer notes no surviving early farmans."), null, "Imperial Gazetteer (1908); Cobden-Ramsay (1910)", Status.ORAL),
    TimelineEntry(L("୧୬୭୧ – ୧୭୦୧", "1671 – 1701", "1671 – 1701 CE", "1671 – 1701 CE"), L("ରାଜା ମାନ୍ଦାରଧର ହରିଚନ୍ଦନ ମହାପାତ୍ର", "राजा मांदारधर हरिचंदन महापात्र", "Raja Mandardhar", "Raja Mandardhar"), L("ନରସିଂହପୁର ରାଜ୍ୟର ପ୍ରମାଣିତ ଶାସକ କ୍ରମର ପ୍ରଥମ ନଥିଭୁକ୍ତ ରାଜା (ପୁରୀ ଗଜପତିଙ୍କ ଅଧୀନ ସାମନ୍ତ ଓ 'ହରିଚନ୍ଦନ ମହାପାତ୍ର' ଉପାଧି)।", "प्रमाणित वंशावली में प्रथम अभिलेखित शासक।", "First recorded ruler in documented chronology.", "First ruler in the documented Narsinghpur State genealogy."), "rajabati_01", "Imperial Gazetteer; Cuttack Gazetteer (1993)", Status.DOCUMENTED),
    TimelineEntry(L("୧୮୭୮ – ୧୯୦୧", "1878 – 1901", "1878 – 1901 CE", "1878 – 1901 CE"), L("୧୮୭୮ ଅସନ୍ତୋଷ ଓ ୧୯୦୧ ଜନଗଣନା", "1878 असंतोष व 1901 जनगणना", "1878 Unrest & 1901 Census", "1878 & 1901 Records"), L("୧୮୭୮ ରେ ସ୍ଥାନୀୟ ଅସନ୍ତୋଷ ଏବଂ ୧୯୦୧ ଜନଗଣନାରେ ୧୯୯ ବର୍ଗ ମାଇଲ୍ ଆୟତନ ଓ ୩୯,୬୧୩ ଜନସଂଖ୍ୟା ନଥିଭୁକ୍ତ।", "1878 में स्थानीय असंतोष और 1901 में 199 वर्ग मील व 39,613 जनसंख्या दर्ज।", "1878 disturbances aur 1901 census (39,613 pop) recorded.", "1878 disturbances recorded; 1901 area 199 sq mi, pop. 39,613."), null, "Imperial Gazetteer, Vol. 18 (1908)", Status.DOCUMENTED),
    TimelineEntry(L("୧୯୩୭ – ୧୯୩୯", "1937 – 1939", "1937 – 1939", "1937 – 1939"), L("'ବି' ଶ୍ରେଣୀ ଗଡ଼ଜାତ ଓ ପ୍ରଜାମଣ୍ଡଳ", "श्रेणी 'B' राज्य व प्रजामंडल", "Class B State & Prajamandal", "1937–39 Prajamandal"), L("୧୯୩୭ ରେ ନରସିଂହପୁର 'ବି' ଶ୍ରେଣୀ ଗଡ଼ଜାତ ତାଲିକାଭୁକ୍ତ ହେଲା ଏବଂ ୧୯୩୮–୩୯ ରେ ବେଠି ଓ କର ବିରୁଦ୍ଧରେ ପ୍ରଜାମଣ୍ଡଳ ଆନ୍ଦୋଳନ ତୀବ୍ର ହେଲା।", "1937 में 'B' श्रेणी राज्य और 1938–39 में बेठी व कर के विरुद्ध प्रजामंडल आंदोलन।", "1937 Class B state aur 1938–39 Prajamandal agitation.", "Classified Class 'B' in 1937; Prajamandal movement rose against bethi and taxes."), null, "Orissa Review; States People's Archives", Status.DOCUMENTED),
    TimelineEntry(L("୧୯୪୭", "1947", "Early 19
