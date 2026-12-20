// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get chatLowest => 'सबसे कम अनुमानित नमी';

  @override
  String get chatTitle => 'गन्ने के बारे में पूछें';

  @override
  String get chatIntro =>
      'Qwen3 एक बार डाउनलोड करें। जवाब इसी फ़ोन पर बनते हैं। API कुंजी की ज़रूरत नहीं है। मौसम के लिए इंटरनेट चाहिए। डाउनलोड करते समय यह स्क्रीन खुली रखें और कैश के लिए जगह छोड़ें।';

  @override
  String get chatInstall => 'डाउनलोड करें';

  @override
  String get chatResume => 'डाउनलोड जारी रखें';

  @override
  String get chatRemove => 'फ़ोन से मॉडल हटाएँ';

  @override
  String get chatStop => 'रोकें';

  @override
  String get chatUnsupported => 'चैट के लिए 64-बिट Android फ़ोन चाहिए।';

  @override
  String get chatStorage => 'फ़ोन में जगह खाली करके फिर कोशिश करें।';

  @override
  String get chatDownloadError =>
      'डाउनलोड नहीं हुआ। इंटरनेट और खाली जगह जाँचकर फिर कोशिश करें।';

  @override
  String get chatError => 'जवाब नहीं मिला। छोटा सवाल पूछें या ऐप फिर खोलें।';

  @override
  String get chatThinking => 'आपका जवाब तैयार हो रहा है…';

  @override
  String get chatCaution =>
      'AI से गलती हो सकती है। आँकड़े जाँचें और उपचार से पहले कृषि विशेषज्ञ की सलाह लें।';

  @override
  String get chatQuestion => 'अपना सवाल लिखें…';

  @override
  String get chatIrrigation => 'किस खेत में मिट्टी की नमी सबसे कम है?';

  @override
  String get chatCheck => 'मिट्टी की नमी हाथ से कैसे जाँचूँ?';

  @override
  String get chatMoistureQuestion => 'इस खेत की मिट्टी में कितनी नमी है?';

  @override
  String get chatForecastQuestion =>
      'पूर्वानुमान के अनुसार किस दिन सबसे ज़्यादा गर्मी होगी?';

  @override
  String get chatNdviQuestion => 'मेरी पिछली NDVI रीडिंग का क्या मतलब है?';

  @override
  String get chatLeavesQuestion =>
      'मेरे गन्ने की पत्तियाँ पीली क्यों हो रही हैं?';

  @override
  String get chatPestsQuestion => 'गन्ने के पौधे पर कीड़े कहाँ जाँचूँ?';

  @override
  String get chatRainQuestion => 'तेज़ बारिश के बाद खेत में क्या जाँचूँ?';

  @override
  String get chatMulchQuestion => 'गन्ने में मल्चिंग से क्या फ़ायदा होता है?';

  @override
  String get chatMoisture => 'मिट्टी की नमी · 7–28 सेमी';

  @override
  String get chatClear => 'चैट साफ़ करें';

  @override
  String get chatGeneral =>
      'अपने खेत के अनुसार जवाब पाने के लिए होम पर खेत जोड़ें।';

  @override
  String get chatFields => 'खेत के आँकड़े';

  @override
  String get chatRefresh => 'आँकड़े फिर लोड करें';

  @override
  String get chatMissing => 'उपलब्ध नहीं';

  @override
  String get chatContextError => 'खेत लोड नहीं हुए। फिर कोशिश करें।';

  @override
  String get activeField => 'चुना हुआ खेत';

  @override
  String get chooseField => 'खेत चुनें';

  @override
  String get gpsSource => 'फ़ोन की लोकेशन';

  @override
  String get refreshAnalysis => 'फिर से विश्लेषण करें';

  @override
  String get switchAccount => 'दूसरा Google खाता चुनें';

  @override
  String get savedObservation => 'पिछला सहेजा हुआ अवलोकन';

  @override
  String get appName => 'SugarAI';

  @override
  String get askToAI => 'AI से पूछें';

  @override
  String get addNewField => 'नया खेत जोड़ें';

  @override
  String get home => 'होम';

  @override
  String get insights => 'अंतर्दृष्टि';

  @override
  String get imageHelp => 'छवि सहायता';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get welcomeFarmerName => 'किसान का स्वागत है';

  @override
  String get farmOverview => 'खेत का अवलोकन';

  @override
  String get total => 'कुल';

  @override
  String get healthy => 'स्वस्थ';

  @override
  String get highRisk => 'उच्च जोखिम';

  @override
  String get currentWeather => 'वर्तमान मौसम';

  @override
  String get irrigationStatus => 'सिंचाई की स्थिति';

  @override
  String get field1 => 'खेत 1';

  @override
  String get field2 => 'खेत 2';

  @override
  String get lastScan => 'अंतिम स्कैन';

  @override
  String get justNow => 'अभी-अभी';

  @override
  String get today => 'आज';

  @override
  String get myFields => 'मेरे खेत';

  @override
  String get demoField => 'डेमो खेत: संयम का खेत';

  @override
  String get pending => 'लंबित...';

  @override
  String get good => 'अच्छा';

  @override
  String get latestAlerts => 'नवीनतम अलर्ट:';

  @override
  String get noCriticalAlerts =>
      'अभी कोई गंभीर अलर्ट नहीं है! आपके खेत अच्छे दिख रहे हैं।';

  @override
  String get urgent => 'अति आवश्यक';

  @override
  String get critical => 'गंभीर';

  @override
  String get quickActions => 'त्वरित कार्रवाई';

  @override
  String get scanLeaf => 'पत्ती स्कैन करें';

  @override
  String get viewNdviMap => 'NDVI नक्शा देखें';

  @override
  String get checkIrrigation => 'सिंचाई जांचें';

  @override
  String get humidity => 'नमी';

  @override
  String get wind => 'हवा';

  @override
  String get cloud => 'बादल';

  @override
  String get adequate => 'पर्याप्त';

  @override
  String get healthLabel => 'Health: ';

  @override
  String get lastScanLabel => 'Last Scan: ';

  @override
  String get fieldStressMap => 'Field Stress Map';

  @override
  String get irrigationSchedule => 'Irrigation Schedule';

  @override
  String get agronomicAlerts => 'Agronomic Alerts';

  @override
  String get healthDashboard => 'Health Dashboard';

  @override
  String get statusLabel => 'Status:';

  @override
  String get pendingAnalysis => 'Pending Analysis';

  @override
  String get soilMoistureDataUnavailable =>
      'मिट्टी की नमी डेटा अनुपलब्ध। सिंचाई का अनुमान लगाने के लिए NDVI और बारिश का उपयोग कर रहा है。';

  @override
  String get noFieldAvailable => 'विश्लेषण करने के लिए कोई खेत उपलब्ध नहीं है।';

  @override
  String errorMsg(Object error) {
    return 'त्रुटि: $error';
  }

  @override
  String get alertHighDiseaseTitle => 'गंभीर: उच्च रोग जोखिम';

  @override
  String get alertHighDiseaseDesc =>
      'ऐतिहासिक क्षेत्र डेटा से पता चलता है कि जब सुबह की सापेक्ष आर्द्रता 80% से अधिक हो जाती है और तापमान 25°C से 32°C के बीच होता है, तो रोग की घटनाओं में तेज वृद्धि होती है। आपका खेत वर्तमान में इन सटीक स्थितियों के तहत वनस्पति तनाव के संकेत दिखा रहा है। तत्काल दृश्य निरीक्षण और संभावित कवकनाशी आवेदन की सिफारिश की जाती है।';

  @override
  String get alertGrowthStressTitle => 'चेतावनी: वृद्धि / प्रकाश संश्लेषण तनाव';

  @override
  String get alertGrowthStressNdviDesc =>
      'आपके खेत का NDVI मान 0.35 और 0.45 के बीच है, जो वनस्पति तनाव के शुरुआती चरणों का संकेत देता है। हालांकि अभी तक गंभीर नहीं है, फसल के स्वास्थ्य की बारीकी से निगरानी करें।';

  @override
  String get alertGrowthStressCloudDesc =>
      'बादल का आवरण 85% से अधिक है, जो गन्ने की छतरी तक पहुंचने वाले प्रकाश संश्लेषक सक्रिय विकिरण (PAR) को गंभीर रूप से सीमित करता है, यदि यह लंबे समय तक बना रहता है तो विकास रुक सकता है।';

  @override
  String get alertOptimalMonitoringTitle => 'जानकारी: अनुकूल निगरानी अनुशंसित';

  @override
  String get alertOptimalMonitoringDesc =>
      'आपका क्षेत्र वर्तमान में हमारे कृषि सीमा डेटा के आधार पर कोई महत्वपूर्ण या चेतावनी-स्तर रोग ट्रिगर प्रदर्शित नहीं कर रहा है। सुबह की नमी और तापमान प्रोफाइल सुरक्षित क्षेत्रों में हैं। मानक निगरानी और सिंचाई व्यवस्था जारी रखें।';

  @override
  String get irrigationCrit1Title => 'गंभीर: तत्काल सिंचाई आवश्यक';

  @override
  String get irrigationCrit1Desc =>
      'गंभीर नमी की कमी का पता चला। रूट ज़ोन नमी वनस्पति तनाव के साथ गंभीर रूप से कम (<0.20) है। स्थायी रूप से मुरझाने और उपज के नुकसान को रोकने के लिए तत्काल सिंचाई की आवश्यकता है।';

  @override
  String get irrigationWarn1Title => 'चेतावनी: जल्द ही सिंचाई अनुसूची बनाएं';

  @override
  String get irrigationWarn1Desc =>
      'रूट ज़ोन में मध्यम नमी की कमी का पता चला। उच्च तापमान (>32°C) वाष्पोत्सर्जन दर को बढ़ा रहे हैं। 1-2 दिनों के भीतर सिंचाई अनुसूची बनाएं।';

  @override
  String get irrigationInfo1Title => 'जानकारी: सिंचाई की आवश्यकता नहीं';

  @override
  String get irrigationInfo1Desc =>
      'मिट्टी की नमी पर्याप्त है। वर्तमान चयापचय संबंधी आवश्यकताओं के लिए रूट ज़ोन में पर्याप्त हाइड्रोस्टेटिक दबाव है। वर्तमान में सिंचाई की आवश्यकता नहीं है।';

  @override
  String get irrigationInfo2Title => 'जानकारी: इष्टतम स्थिति';

  @override
  String get irrigationInfo2Desc =>
      'मिट्टी की नमी भंडार आदर्श सीमाओं के भीतर संतुलित हैं।';

  @override
  String get irrigationCrit2Title => 'गंभीर: तत्काल सिंचाई अनुशंसित';

  @override
  String get irrigationCrit2Desc =>
      'वनस्पति सूचकांक गहरे शारीरिक तनाव को दर्शाता है। तत्काल सिंचाई की पुरजोर सिफारिश की जाती है।';

  @override
  String get irrigationWarn2Title => 'चेतावनी: जल्द ही सिंचाई अनुसूची बनाएं';

  @override
  String get irrigationWarn2Desc =>
      'कम या बिना हाल की बारिश के कैनोपी तनाव के शुरुआती संकेत मिले। बारीकी से निगरानी करें और जल्द ही सिंचाई अनुसूची बनाएं।';

  @override
  String get irrigationInfo3Title => 'जानकारी: निरंतर निगरानी आवश्यक';

  @override
  String get irrigationInfo3Desc =>
      'NDVI प्रतिक्रियाओं के आधार पर कैनोपी स्वास्थ्य स्थिर प्रतीत होता है। मानक सिंचाई कार्यक्रम लागू होते हैं।';

  @override
  String get alertRustTitle => 'रतुआ (Rust) जोखिम';

  @override
  String get alertRustDesc =>
      'पत्तियों पर पर्णीय छिड़काव की सिफारिश की जाती है।\nरसायन: मैंकोज़ेब 0.30% (30g), टेबुकोनाज़ोल 0.1% (10ml), या एज़ोक्सीस्ट्रोबिन 18.2% + डाइफेनोकोनाज़ोल 11.4% SC (10ml)।';

  @override
  String get alertSmutTitle => 'स्मट (काबरा) जोखिम';

  @override
  String get alertSmutDesc =>
      'बुवाई से पहले बीज उपचार की सिफारिश की जाती है।\nरसायन: कार्बेन्डाजिम 0.1% (10g)।';

  @override
  String get alertDeficiencyTitle => 'फसल पोषक तत्वों की कमी अलर्ट';

  @override
  String get alertDeficiencyDesc =>
      'बीज उपचार और पर्णीय छिड़काव की सिफारिश की जाती है।\nरसायन: कार्बेन्डाजिम 0.1% (10g) या मैंकोज़ेब 0.30% (30g)।';

  @override
  String get alertMawaTitle => 'मावा (ग्रैसी शूट) जोखिम';

  @override
  String get alertMawaDesc =>
      '54°C पर गर्म पानी बीज उपचार या जैविक नियंत्रण।\nजैविक: ट्राइकोडर्मा + पिसोलोमाइसेस (बीज के लिए 50g, 25kg/ha मिट्टी में)।';

  @override
  String get alertPestMosaicTitle => 'मोज़ेक और प्रारंभिक रतुआ जोखिम';

  @override
  String get alertPestMosaicDesc =>
      'संयुक्त वायरल और फंगल संक्रमण वेक्टर नियंत्रण।\nरसायन: मैंकोज़ेब 0.30% (30g), टेबुकोनाज़ोल 0.1% (10ml)।';

  @override
  String get alertBorersTitle => 'तना छेदक (Borers) चेतावनी';

  @override
  String get alertBorersDesc =>
      'मिट्टी में दानेदार रसायन या तना छेदक के लिए छिड़काव करें।\nरसायन: क्लोरेंट्रानिलिप्रोल 0.4% दानेदार (18.75kg) या फिप्रोनिल 0.3% दानेदार (25kg)।';

  @override
  String get alertWoollyAphidTitle => 'गन्ना वूली एफिड चेतावनी';

  @override
  String get alertWoollyAphidDesc =>
      'प्रभावित पौधों पर पर्णीय छिड़काव करें।\nरसायन: क्लोरेंट्रानिलिप्रोल 18.5% SC (4ml) या एमामेक्टिन बेंजोएट 5% SG (4g)।';

  @override
  String get alertPyrillaTitle => 'पाइरिला (प्लांटहॉपर) चेतावनी';

  @override
  String get alertPyrillaDesc =>
      'आर्द्र स्थिति के दौरान नियमित निगरानी करें। पर्णीय छिड़काव।\nरसायन: मोनोक्रोटोफॉस 36% SL (20ml)।';

  @override
  String get alertTermitesTitle => 'दीमक (Termite) अलर्ट';

  @override
  String get alertTermitesDesc =>
      'फसल के आधार पर मिट्टी में दानेदार रसायन डालें।\nरसायन: फिप्रोनिल 0.3% दानेदार (25kg) या क्लोरेंट्रानिलिप्रोल 0.4% (18.75kg)।';

  @override
  String get alertWhiteGrubTitle => 'सफ़ेद गिंडार (White Grub) जोखिम';

  @override
  String get alertWhiteGrubDesc =>
      'मिट्टी में ड्रेंचिंग या दानेदार रसायन। आधार पर स्प्रे करें।\nरसायन: फिप्रोनिल 40% + इमिडाक्लोप्रिड 40% WG (4g) या थियामेथोक्साम 0.90% + फिप्रोनिल 0.20% GR (15kg)।';

  @override
  String get alertNoIssuesTitle => 'कोई गंभीर समस्या नहीं मिली';

  @override
  String get alertNoIssuesDesc =>
      'मौसम की स्थिति अनुकूल है। नियमित निगरानी जारी रखें।';

  @override
  String get forecastTab => 'पूर्वानुमान';

  @override
  String get forecastTitle => '4-दिन का पूर्वानुमान और अलर्ट';

  @override
  String get riskLabel => 'जोखिम:';

  @override
  String get preventiveMeasures => 'निवारक उपाय';

  @override
  String weatherConditionDescription(String condition, String disease) {
    return '$condition के कारण, $disease की उच्च संभावना है।';
  }

  @override
  String get diseaseWilt => 'उकठा (Wilt)';

  @override
  String get diseaseWhipSmut => 'स्मट (Whip Smut)';

  @override
  String get diseaseRust => 'रतुआ (Rust)';

  @override
  String get diseaseRedRot => 'लाल सड़न (Red Rot)';

  @override
  String get diseasePokkahBoeng => 'पोक्काह बोेंग (Pokkah Boeng)';

  @override
  String get tempLabel => 'तापमान';

  @override
  String get humidityLabel => 'नमी';

  @override
  String get mgmtWiltRedRot =>
      'ट्राइकोडर्मा और पिसिलोमाइसेस (फुले ट्राइकोडर्मा+) @ 50 ग्राम का बीज उपचार|फुले ट्राइकोडर्मा+ @ 20-25 किग्रा/हेक्टेयर का मृदा उपचार';

  @override
  String get mgmtWhipSmut =>
      'ढाई घंटे तक 54°C पर गर्म वाष्प उपचार|कार्बेन्डाजिम 50% WP @ 10 ग्राम प्रति 10 किलो बीज का उपचार|एज़ोक्सीस्ट्रोबिन 18.2% + डाइफेनोकोनाज़ोल 11.4% SC @ 10 मिली प्रति 10 लीटर पानी का छिड़काव';

  @override
  String get mgmtRust =>
      'मैंकोज़ेब 75% WG @ 30 ग्राम प्रति 10 लीटर पानी का छिड़काव|टेबुकोनाज़ोल 38.39% SC @ 10 मिली प्रति 10 लीटर पानी का छिड़काव|एज़ोक्सीस्ट्रोबिन 18.2% + डाइफेनोकोनाज़ोल 11.4% SC @ 10 मिली प्रति 10 लीटर पानी का छिड़काव';

  @override
  String get mgmtPokkahBoeng =>
      'मैंकोज़ेब 75% WG @ 30 ग्राम प्रति 10 लीटर पानी का छिड़काव|कार्बेन्डाजिम 50% WP @ 10 ग्राम प्रति 10 लीटर पानी का छिड़काव';

  @override
  String get condHighTemp => 'उच्च दिन का तापमान';

  @override
  String get condHighHum => 'उच्च आर्द्रता (नमी)';

  @override
  String get condModWeather => 'मध्यम मौसम';

  @override
  String get condHighTempHum => 'उच्च दिन का तापमान और कम नमी';

  @override
  String get pestName_InternodeBorer => 'इंटर्नोड बोरर (Internode Borer)';

  @override
  String get pestOccur_InternodeBorer =>
      'आमतौर पर सक्रिय विकास चरण के दौरान होता है, विशेष रूप से चौथे महीने से।';

  @override
  String get pestTreatment_InternodeBorer =>
      'ट्राइकोग्रामा चिलोनिस परजीवी छोड़ें। क्लोरेंट्रानिलिप्रोल 18.5 SC का प्रयोग करें।';

  @override
  String get pestAvoid_InternodeBorer =>
      'कीटों के छिपने से बचने के लिए फसल की सूखी पत्तियों को जल्द हटा दें (डिट्रैशिंग)।';

  @override
  String get pestName_MealyBug => 'मीली बग (Mealy Bug)';

  @override
  String get pestOccur_MealyBug =>
      'कम बारिश और सूखे के दौरान। पत्तियों के आवरण के नीचे जमा होते हैं।';

  @override
  String get pestTreatment_MealyBug =>
      'थियामेथोक्साम 25 WG या इमिडाक्लोप्रिड का पर्णीय छिड़काव करें।';

  @override
  String get pestAvoid_MealyBug =>
      'पौधों के तनाव को रोकने के लिए उचित सिंचाई बनाए रखें। निचली सूखी पत्तियों को हटा दें।';

  @override
  String get pestName_Pyrilla => 'पाइरिला (Pyrilla)';

  @override
  String get pestOccur_Pyrilla =>
      'उच्च आर्द्रता के कारण यह तेजी से फैलता है, जिससे पत्तियां पीली हो जाती हैं।';

  @override
  String get pestTreatment_Pyrilla =>
      'मोनोक्रोटोफॉस या क्लोरपाइरीफॉस का छिड़काव करें (यदि संक्रमण अधिक हो)।';

  @override
  String get pestAvoid_Pyrilla =>
      'प्राकृतिक शत्रुओं को बढ़ावा दें। खेतों में पानी का ठहराव रोकें।';

  @override
  String get pestName_RootBorer => 'रूट बोरर (Root Borer)';

  @override
  String get pestOccur_RootBorer =>
      'युवा गन्ने में अधिक होता है; इससे \'डेड हार्ट\' होता है जो आसानी से नहीं खिंचता।';

  @override
  String get pestTreatment_RootBorer =>
      'जड़ के पास फिप्रोनिल 0.3 GR या क्लोरपाइरीफॉस 20 EC का प्रयोग करें।';

  @override
  String get pestAvoid_RootBorer =>
      'धूप में प्यूपा को नष्ट करने के लिए गहरी जुताई करें। फसल चक्र अपनाएं।';

  @override
  String get pestName_StemBorer => 'तना छेदक (Stem Borer)';

  @override
  String get pestOccur_StemBorer =>
      'प्रारंभिक वनस्पति चरण के दौरान सक्रिय। डेड हार्ट आसानी से खिंच जाते हैं।';

  @override
  String get pestTreatment_StemBorer =>
      'मिट्टी में फिप्रोनिल 0.3 GR डालें या स्पिनोसैड का छिड़काव करें।';

  @override
  String get pestAvoid_StemBorer =>
      'प्रतिरोधी किस्मों का उपयोग करें और नमी बचाने के लिए मल्चिंग करें।';

  @override
  String get pestName_Termites => 'दीमक (Termites)';

  @override
  String get pestOccur_Termites =>
      'सूखी रेतीली मिट्टी में आम, पानी की कमी से बुवाई के तुरंत बाद गन्ने को नुकसान पहुंचाते हैं।';

  @override
  String get pestTreatment_Termites =>
      'आधार पर क्लोरपाइरीफॉस 20 EC या फिप्रोनिल दाने डालें और सिंचाई करें।';

  @override
  String get pestAvoid_Termites =>
      'उचित नमी बनाए रखें। रोपण से पहले सड़े हुए जैविक पदार्थों को हटा दें।';

  @override
  String get pestName_TopBorer => 'टॉप बोरर (Top Borer)';

  @override
  String get pestOccur_TopBorer =>
      'बरसात के मौसम में प्रमुख। पत्तियों में छेद के साथ \'बंची टॉप\' (गुच्छेदार सिरा) बनाता है।';

  @override
  String get pestTreatment_TopBorer =>
      'अंडे नष्ट करें। क्लोरेंट्रानिलिप्रोल 0.4 GR का मिट्टी में प्रयोग करें।';

  @override
  String get pestAvoid_TopBorer =>
      'वयस्को के लिए लाइट ट्रैप लगाएं। संक्रमित खेतों के पास बुवाई से बचें।';

  @override
  String get pestName_WhiteGrub => 'सफ़ेद गिंडार (White Grub)';

  @override
  String get pestOccur_WhiteGrub =>
      'मानसून के दौरान जड़ें खाते हैं। प्रभावित गन्ना पीला होकर सूख जाता है।';

  @override
  String get pestTreatment_WhiteGrub =>
      'जड़ क्षेत्र में फिप्रोनिल + इमिडाक्लोप्रिड WG का गहरा ड्रेंचिंग करें।';

  @override
  String get pestAvoid_WhiteGrub =>
      'कटाई के बाद गहरी जुताई करें। बिना सड़े गोबर खाद से बचें।';

  @override
  String get pestName_WoollyAphid => 'वूली एफिड (Woolly Aphid)';

  @override
  String get pestOccur_WoollyAphid =>
      'उच्च आर्द्रता के समय बढ़ता है। सफेद पाउडर और काले फंगस से पहचाना जाता है।';

  @override
  String get pestTreatment_WoollyAphid =>
      'पत्तियों के निचले हिस्से को लक्ष्य करते हुए डाइमेथोएट का छिड़काव करें।';

  @override
  String get pestAvoid_WoollyAphid =>
      'बेहतर हवा के लिए अधिक दूरी रखें। गन्ने की कैनोपी को आपस में मिलने से रोकें।';

  @override
  String get pestInformation => 'कीट जानकारी';

  @override
  String get whenOccurs => 'कब होता है:';

  @override
  String get treatment => 'उपचार:';

  @override
  String get precaution => 'बचाव कैसे करें:';

  @override
  String get curativeMeasures => 'उपचारात्मक उपाय';

  @override
  String get prevWiltRedRot =>
      'स्वस्थ बीज गन्ने का उपयोग करें, उचित जल निकासी सुनिश्चित करें, और फसल चक्र अपनाएं।';

  @override
  String get prevWhipSmut =>
      'प्रतिरोधी किस्में बोएं, पेड़ी (ratooning) से बचें, और संक्रमित पौधों को जल्दी हटा दें।';

  @override
  String get prevRust =>
      'अत्यधिक नाइट्रोजन से बचें, हवा के लिए उचित दूरी सुनिश्चित करें, और जलभराव को रोकें।';

  @override
  String get prevPokkahBoeng =>
      'खेत की स्वच्छता बनाए रखें, उचित जल निकासी सुनिश्चित करें, और अत्यधिक यूरिया से बचें।';

  @override
  String get disclaimerTitle => 'अस्वीकरण';

  @override
  String get disclaimerHeader => 'कृषि सलाहकार अस्वीकरण';

  @override
  String get disclaimerBody =>
      'CaneIQ एप्लिकेशन द्वारा प्रदान की गई जानकारी, सिफारिशें और अलर्ट केवल सामान्य सूचनात्मक उद्देश्यों के लिए हैं।\n\nहालांकि हम मौसम डेटा और छवि विश्लेषण के आधार पर सटीक, एआई-संचालित अंतर्दृष्टि प्रदान करने का प्रयास करते हैं, यह एप्लिकेशन पेशेवर कृषि परामर्श का विकल्प नहीं है।\n\n1. एआई सीमाएं: एआई द्वारा दिए गए निदान और उपचार की सिफारिशें अनुमान हैं और हमेशा आपके क्षेत्र की स्थिति को पूरी तरह से नहीं दर्शा सकती हैं।\n2. बाहरी कारक: मौसम, मिट्टी और फसल की स्थिति अप्रत्याशित रूप से बदल सकती है। एप्लिकेशन तीसरे पक्ष के डेटा प्रदाताओं पर निर्भर करता है जो कभी-कभी विलंबित या गलत हो सकते हैं।\n3. कोई दायित्व नहीं: इस ऐप के निर्माता, डेवलपर्स और संबद्ध कृषि संस्थान इसमें दी गई जानकारी पर निर्भरता के परिणामस्वरूप होने वाले किसी भी फसल के नुकसान, वित्तीय क्षति या अन्य परिणामों के लिए कोई दायित्व नहीं उठाते हैं।\n\nकृपया रासायनिक उपचार लागू करने या अपनी कृषि पद्धतियों में महत्वपूर्ण बदलाव करने से पहले एक प्रमाणित कृषिविद् या स्थानीय कृषि विशेषज्ञ के साथ किसी भी महत्वपूर्ण कीट या रोग प्रबंधन निर्णय की पुष्टि करें।\n\nनोट: अधिकांश किसान खेती के लिए CO-86032 और CoM-0265 किस्मों का उपयोग करते हैं। ये 2 किस्में किसानों द्वारा व्यापक रूप से स्वीकार की जाती हैं और इंटरनेट के अनुसार अहमदनगर (अहिल्या नगर) जिले में इस प्रकार के गन्ने का व्यापक रूप से उपयोग किया जाता है।\n\nविचार की गई किस्में:\n• Co 86032\n• CoM 0265\n• CoC 671\n• Co 94012\n• Co 92005\n• Phule 15012\n• Phule 15006';

  @override
  String get understoodButton => 'समझ गया';

  @override
  String get scanTitle => 'निदान परिणाम';

  @override
  String get scanConfidence => 'आत्मविश्वास स्कोर: ';

  @override
  String get scanDiseaseDeficiencies => 'पोषक तत्वों की कमी';

  @override
  String get scanDescDeficiencies =>
      'पौष्टिक तत्वों की कमी देखी गई। उच्च दिन के तापमान (30-35°C) और कम आर्द्रता (50-60%) से जुड़ा हुआ है।';

  @override
  String get scanTreatDeficiencies =>
      'ट्राइकोडर्मा और पैसिलोमाइसेस (फुले ट्राइकोडर्मा+) @ 50 ग्राम का उपचार करें|फुले ट्राइकोडर्मा+ का मृदा अनुप्रयोग @ 20-25 किलोग्राम/हेक्टेयर';

  @override
  String get scanDiseaseSmut => 'विप स्मट (काबरा रोग)';

  @override
  String get scanDescSmut =>
      'कवक जनित रोग जो बढ़ते बिंदु से निकलने वाली कोड़े जैसी संरचना की विशेषता है।';

  @override
  String get scanTreatSmut =>
      'ढाई घंटे के लिए 54°C पर गर्म वाष्प के साथ उपचार करें|कार्बेन्डाजिम 50% डब्ल्यूपी @ 10 ग्राम प्रति 10 किलो बीज के साथ उपचार करें|एज़ोक्सिस्ट्रोबिन 18.2% + डिफ़ेनोकोनाज़ोल 11.4% डब्लू/डब्लू एससी @ 10 मिली प्रति 10 लीटर पानी का छिड़काव करें';

  @override
  String get scanDiseaseMawa => 'मावा (एफिड संक्रमण)';

  @override
  String get scanDescMawa =>
      'रस चूसने वाले कीट का संक्रमण जिसके कारण पौधा पीला पड़ जाता है और विकास रुक जाता है।';

  @override
  String get scanTreatMawa =>
      'क्लोरपाइरीफोस 20% ईसी @ 20 मिली प्रति 10 लीटर पानी का छिड़काव करें|डाइमेथोएट 30% ईसी @ 10 मिली प्रति 10 लीटर पानी का छिड़काव करें';

  @override
  String get scanDiseaseRust => 'रतुआ (Rust)';

  @override
  String get scanDescRust =>
      'पत्तियों पर जंग-भूरे रंग के फुंसियों के साथ कवक संक्रमण। गर्म तापमान (30°C) और उच्च आर्द्रता (70-90%) से शुरू होता है।';

  @override
  String get scanTreatRust =>
      'मैनकोज़ेब 75% डब्ल्यूजी @ 30 ग्राम प्रति 10 लीटर पानी का छिड़काव|टेबुकोनाज़ोल 38.39% डब्ल्यू/डब्ल्यू एससी @ 10 मिली प्रति 10 लीटर पानी का छिड़काव|एज़ोक्सिस्ट्रोबिन 18.2% डब्ल्यू/डब्ल्यू + डिफेनोकोनाज़ोल 11.4% डब्ल्यू/डब्ल्यू एससी @ 10 मिली प्रति 10 लीटर पानी का छिड़काव';

  @override
  String get scanDiseasePest => 'कीट संक्रमण (मोज़ेक + प्रारंभिक रतुआ)';

  @override
  String get scanDescPest => 'संयुक्त कीट और प्रारंभिक कवक लक्षण।';

  @override
  String get scanTreatPest =>
      'मिट्टी में ट्राइकोडर्मा + स्यूडोमोनास (जैव-नियंत्रण) का प्रयोग करें या @ 50 ग्राम प्रति 10 लीटर पानी का छिड़काव करें';

  @override
  String get scanDiseaseHealthy => 'स्वस्थ';

  @override
  String get scanDescHealthy =>
      'कोई महत्वपूर्ण विकृति नहीं पाई गई। पत्ते की संरचना इष्टतम कार्यक्षमता का संकेत देती है।';

  @override
  String get scanTreatHealthy =>
      'मानक निर्धारित सिंचाई ढांचा बनाए रखें।|नियमित नाइट्रोजन और सूक्ष्म पोषक तत्वों का प्रयोग जारी रखें।|कीट या रोग वैक्टर विकसित होने के लिए साप्ताहिक निगरानी करें।';

  @override
  String get cropIsHealthy => 'फसल स्वस्थ है';

  @override
  String get diseaseDetected => 'रोग का पता चला';

  @override
  String get analysisInfo => 'विश्लेषण जानकारी';

  @override
  String get unableToIdentify =>
      'रोग की पहचान करने में असमर्थ। कृपया दूसरी छवि का प्रयास करें।';

  @override
  String get viewMaintenance => 'रखरखाव प्रोटोकॉल देखें';

  @override
  String get viewTreatment => 'उपचार सिफारिशें देखें';

  @override
  String get retryBtn => 'पुनः प्रयास करें';

  @override
  String get initializingCamera => 'कैमरा प्रारंभ हो रहा है...';

  @override
  String get aiScannerActive => 'एआई स्कैनर सक्रिय';

  @override
  String get tapToAnalyze => 'पत्ती का विश्लेषण करने के लिए टैप करें';

  @override
  String get cameraOff => 'बंद';

  @override
  String get cameraOn => 'चालू';

  @override
  String get unknownError => 'अज्ञात';
}
