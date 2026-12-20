// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chatLowest => 'Lowest estimated moisture';

  @override
  String get chatTitle => 'Ask about your sugarcane';

  @override
  String get chatIntro =>
      'Download Qwen3 once. It generates answers on this phone without an API key. Weather needs internet. Keep this screen open while downloading and allow extra space for the model cache.';

  @override
  String get chatInstall => 'Download';

  @override
  String get chatResume => 'Resume download';

  @override
  String get chatRemove => 'Remove model from phone';

  @override
  String get chatStop => 'Stop';

  @override
  String get chatUnsupported =>
      'Chat requires a supported 64-bit Android device.';

  @override
  String get chatStorage => 'Free up space for the model and try again.';

  @override
  String get chatDownloadError =>
      'Download failed. Check your internet and available space, then retry.';

  @override
  String get chatError =>
      'Could not generate an answer. Try a shorter question or restart the app.';

  @override
  String get chatThinking => 'Preparing your answer…';

  @override
  String get chatCaution =>
      'AI can make mistakes. Check readings and consult an agronomist before treatment.';

  @override
  String get chatQuestion => 'Ask a question…';

  @override
  String get chatIrrigation => 'Which field has the lowest soil moisture?';

  @override
  String get chatCheck => 'How can I check soil moisture by hand?';

  @override
  String get chatMoistureQuestion =>
      'How much moisture is in this field’s soil?';

  @override
  String get chatForecastQuestion => 'Which day looks hottest in the forecast?';

  @override
  String get chatNdviQuestion => 'What does my last NDVI reading mean?';

  @override
  String get chatLeavesQuestion =>
      'Why are my sugarcane leaves turning yellow?';

  @override
  String get chatPestsQuestion => 'Where should I look for pests on sugarcane?';

  @override
  String get chatRainQuestion => 'What should I check after heavy rain?';

  @override
  String get chatMulchQuestion => 'How does mulch help sugarcane?';

  @override
  String get chatMoisture => 'Soil moisture · 7–28 cm';

  @override
  String get chatClear => 'Clear chat';

  @override
  String get chatGeneral => 'Save a field on Home for personalized answers.';

  @override
  String get chatFields => 'Field readings';

  @override
  String get chatRefresh => 'Reload readings';

  @override
  String get chatMissing => 'Unavailable';

  @override
  String get chatContextError => 'Could not load fields. Try again.';

  @override
  String get activeField => 'Selected field';

  @override
  String get chooseField => 'Choose a field';

  @override
  String get gpsSource => 'Device location';

  @override
  String get refreshAnalysis => 'Refresh analysis';

  @override
  String get switchAccount => 'Use another Google account';

  @override
  String get savedObservation => 'Last saved observation';

  @override
  String get appName => 'SugarAI';

  @override
  String get askToAI => 'Ask AI';

  @override
  String get addNewField => 'Add New Field';

  @override
  String get home => 'Home';

  @override
  String get insights => 'Insights';

  @override
  String get imageHelp => 'Image Help';

  @override
  String get profile => 'Profile';

  @override
  String get welcomeFarmerName => 'Welcome Farmer Name';

  @override
  String get farmOverview => 'Farm Overview';

  @override
  String get total => 'Total';

  @override
  String get healthy => 'Healthy';

  @override
  String get highRisk => 'High Risk';

  @override
  String get currentWeather => 'Current Weather';

  @override
  String get irrigationStatus => 'Irrigation Status';

  @override
  String get field1 => 'Field 1';

  @override
  String get field2 => 'Field 2';

  @override
  String get lastScan => 'Last scan';

  @override
  String get justNow => 'Just Now';

  @override
  String get today => 'Today';

  @override
  String get myFields => 'My Fields';

  @override
  String get demoField => 'Demo Field: Ritesh\'s Farm';

  @override
  String get pending => 'Pending...';

  @override
  String get good => 'Good';

  @override
  String get latestAlerts => 'Latest Alerts:';

  @override
  String get noCriticalAlerts =>
      'No Critical Alerts right now! Your fields are looking good.';

  @override
  String get urgent => 'URGENT';

  @override
  String get critical => 'Critical';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get scanLeaf => 'Scan Leaf';

  @override
  String get viewNdviMap => 'View NDVI Map';

  @override
  String get checkIrrigation => 'Check Irrigation';

  @override
  String get humidity => 'Humidity';

  @override
  String get wind => 'Wind';

  @override
  String get cloud => 'CLOUD';

  @override
  String get adequate => 'Adequate';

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
      'Soil moisture data unavailable. Using NDVI and rainfall for irrigation estimation.';

  @override
  String get noFieldAvailable => 'No field available to analyze.';

  @override
  String errorMsg(Object error) {
    return 'Error: $error';
  }

  @override
  String get alertHighDiseaseTitle => 'CRITICAL: High Disease Risk';

  @override
  String get alertHighDiseaseDesc =>
      'Historical field data shows a sharp increase in disease occurrence when morning relative humidity exceeds 80% coupled with temperatures between 25°C and 32°C. Your field is currently showing signs of vegetation stress under these exact conditions. Immediate visual inspection and potential fungicide application is recommended.';

  @override
  String get alertGrowthStressTitle =>
      'WARNING: Growth / Photosynthesis Stress';

  @override
  String get alertGrowthStressNdviDesc =>
      'Your field\'s NDVI value is between 0.35 and 0.45, indicating early stages of vegetation stress. While not yet critical, closely monitor the crop health.';

  @override
  String get alertGrowthStressCloudDesc =>
      'Cloud cover is exceeding 85%, which critically limits the Photosynthetically Active Radiation (PAR) reaching the sugarcane canopy, potentially stunting growth if prolonged.';

  @override
  String get alertOptimalMonitoringTitle =>
      'INFO: Optimal Monitoring Recommended';

  @override
  String get alertOptimalMonitoringDesc =>
      'Your field is not currently exhibiting any critical or warning-level disease triggers based on our agronomic threshold data. Morning humidity and temperature profiles are within safe zones. Continue standard monitoring and irrigation regimes.';

  @override
  String get irrigationCrit1Title => 'CRITICAL: Immediate Irrigation Required';

  @override
  String get irrigationCrit1Desc =>
      'Severe moisture deficit detected. Soil root zone moisture is critically low (<0.20) accompanied by vegetation stress. Immediate irrigation required to prevent permanent wilting and yield loss.';

  @override
  String get irrigationWarn1Title => 'WARNING: Schedule Irrigation Soon';

  @override
  String get irrigationWarn1Desc =>
      'Moderate moisture deficit detected in root zone. High temperatures (>32°C) are augmenting evapotranspiration rates. Schedule irrigation within 1–2 days.';

  @override
  String get irrigationInfo1Title => 'INFO: Irrigation Not Required';

  @override
  String get irrigationInfo1Desc =>
      'Soil moisture is adequate. Root zone possesses sufficient hydrostatic pressure for current metabolic needs. Irrigation not currently required.';

  @override
  String get irrigationInfo2Title => 'INFO: Optimal Condition';

  @override
  String get irrigationInfo2Desc =>
      'Soil moisture reserves are balanced within ideal thresholds.';

  @override
  String get irrigationCrit2Title => 'CRITICAL: Urgent Irrigation Recommended';

  @override
  String get irrigationCrit2Desc =>
      'Vegetation index indicates deep physiological stress. Immediate irrigation strongly recommended.';

  @override
  String get irrigationWarn2Title => 'WARNING: Schedule Irrigation Soon';

  @override
  String get irrigationWarn2Desc =>
      'Early signs of canopy stress detected with little to no recent rainfall. Monitor closely and schedule irrigation soon.';

  @override
  String get irrigationInfo3Title => 'INFO: Ongoing Monitoring Required';

  @override
  String get irrigationInfo3Desc =>
      'Canopy health appears stable based on NDVI responses. Standard irrigation schedules apply.';

  @override
  String get alertRustTitle => 'Rust Risk';

  @override
  String get alertRustDesc =>
      'Foliar spray on leaves recommended.\nChemicals: Mancozeb 0.30% (30g), Tebuconazole 0.1% (10ml), or Azoxystrobin 18.2% + Difenoconazole 11.4% SC (10ml).';

  @override
  String get alertSmutTitle => 'Smut Risk';

  @override
  String get alertSmutDesc =>
      'Seed treatment before sowing recommended.\nChemicals: Carbendazim 0.1% (10g).';

  @override
  String get alertDeficiencyTitle => 'Crop Deficiencies Alert';

  @override
  String get alertDeficiencyDesc =>
      'Seed treatment and foliar spray recommended.\nChemicals: Carbendazim 0.1% (10g) OR Mancozeb 0.30% (30g).';

  @override
  String get alertMawaTitle => 'Mawa Disease Risk';

  @override
  String get alertMawaDesc =>
      'Hot water seed treatment at 54°C or biological agents preferred.\nBiological: Trichoderma + Pisolomyces (50g for seeds, 25kg/ha soil).';

  @override
  String get alertPestMosaicTitle => 'Mosaic & Early Rust Risk';

  @override
  String get alertPestMosaicDesc =>
      'Combined viral and fungal infection vector control.\nChemicals: Mancozeb 0.30% (30g), Tebuconazole 0.1% (10ml).';

  @override
  String get alertBorersTitle => 'Borers Warning (Stem/Shoot)';

  @override
  String get alertBorersDesc =>
      'Apply granules in soil or spray for shoot borer.\nChemicals: Chlorantraniliprole 0.4% granules (18.75kg) or Fipronil 0.3% granules (25kg).';

  @override
  String get alertWoollyAphidTitle => 'Sugarcane Woolly Aphid Warning';

  @override
  String get alertWoollyAphidDesc =>
      'Foliar spray on affected plants.\nChemicals: Chlorantraniliprole 18.5% SC (4ml) or Emamectin Benzoate 5% SG (4g).';

  @override
  String get alertPyrillaTitle => 'Pyrilla (Planthopper) Warning';

  @override
  String get alertPyrillaDesc =>
      'Monitor regularly during humid conditions. Foliar spray.\nChemicals: Monocrotophos 36% SL (20ml).';

  @override
  String get alertTermitesTitle => 'Termite Alert';

  @override
  String get alertTermitesDesc =>
      'Soil application of granules at base of crop.\nChemicals: Fipronil 0.3% granules (25kg) or Chlorantraniliprole 0.4% (18.75kg).';

  @override
  String get alertWhiteGrubTitle => 'White Grub Risk';

  @override
  String get alertWhiteGrubDesc =>
      'Soil drench or granule application. Spray at base.\nChemicals: Fipronil 40% + Imidacloprid 40% WG (4g) or Thiamethoxam 0.90% + Fipronil 0.20% GR (15kg).';

  @override
  String get alertNoIssuesTitle => 'No Critical Issues Detected';

  @override
  String get alertNoIssuesDesc =>
      'Weather conditions are optimal. Continue routine monitoring.';

  @override
  String get forecastTab => 'Forecast';

  @override
  String get forecastTitle => '4-Day Forecast & Alerts';

  @override
  String get riskLabel => 'Risk:';

  @override
  String get preventiveMeasures => 'Preventive Measures';

  @override
  String weatherConditionDescription(String condition, String disease) {
    return 'Due to $condition, there is a high chance of $disease.';
  }

  @override
  String get diseaseWilt => 'Wilt';

  @override
  String get diseaseWhipSmut => 'Whip Smut';

  @override
  String get diseaseRust => 'Rust';

  @override
  String get diseaseRedRot => 'Red Rot';

  @override
  String get diseasePokkahBoeng => 'Pokkah Boeng';

  @override
  String get tempLabel => 'Temp';

  @override
  String get humidityLabel => 'Humidity';

  @override
  String get mgmtWiltRedRot =>
      'Set treatment of Trichoderma and Paecilomyces (Phule Trichoderma+) @ 50 g|Soil application of Phule Trichoderma+ @ 20-25 kg/ha';

  @override
  String get mgmtWhipSmut =>
      'Set treatment with hot vapour at 54°C for 2.5 hours|Set treatment with Carbendazim 50% WP @ 10 g per 10 kg seed|Spray Azoxystrobin 18.2% + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water';

  @override
  String get mgmtRust =>
      'Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Tebuconazole 38.39% w/w SC @ 10 ml per 10 litre water|Spray Azoxystrobin 18.2% w/w + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water';

  @override
  String get mgmtPokkahBoeng =>
      'Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Carbendazim 50% WP @ 10 g per 10 litre water';

  @override
  String get condHighTemp => 'High day temperature';

  @override
  String get condHighHum => 'High humidity';

  @override
  String get condModWeather => 'Moderate weather';

  @override
  String get condHighTempHum => 'High day temperature and low humidity';

  @override
  String get pestName_InternodeBorer => 'Internode Borer';

  @override
  String get pestOccur_InternodeBorer =>
      'Usually occurs during the active growth phase, especially from the 4th month.';

  @override
  String get pestTreatment_InternodeBorer =>
      'Release Trichogramma chilonis egg parasitoids. Use Chlorantraniliprole 18.5 SC.';

  @override
  String get pestAvoid_InternodeBorer =>
      'Detrash the crop early to avoid creating a sheltered micro-environment.';

  @override
  String get pestName_MealyBug => 'Mealy Bug';

  @override
  String get pestOccur_MealyBug =>
      'Found during dry spells with minimal rainfall. Clusters underneath leaf sheaths.';

  @override
  String get pestTreatment_MealyBug =>
      'Foliar spray of Thiamethoxam 25 WG or Imidacloprid.';

  @override
  String get pestAvoid_MealyBug =>
      'Maintain optimal irrigation to prevent plant stress. Detrash dried lower leaves.';

  @override
  String get pestName_Pyrilla => 'Pyrilla';

  @override
  String get pestOccur_Pyrilla =>
      'Thrives during high humidity, causing yellowing and sticky honeydew on leaves.';

  @override
  String get pestTreatment_Pyrilla =>
      'Spray Monocrotophos or Chlorpyrifos if infestation crosses economic threshold.';

  @override
  String get pestAvoid_Pyrilla =>
      'Promote natural enemies like Epiricania. Avoid water stagnation.';

  @override
  String get pestName_RootBorer => 'Root Borer';

  @override
  String get pestOccur_RootBorer =>
      'Prevalent in young cane tillers; causes \'dead heart\' which cannot be easily pulled.';

  @override
  String get pestTreatment_RootBorer =>
      'Soil application of Fipronil 0.3 GR or Chlorpyrifos 20 EC at the base.';

  @override
  String get pestAvoid_RootBorer =>
      'Deep ploughing to expose pupae to sunlight. Crop rotation disrupts lifecycle.';

  @override
  String get pestName_StemBorer => 'Early Shoot / Stem Borer';

  @override
  String get pestOccur_StemBorer =>
      'Highly active during early vegetative stage. Dead hearts pull out easily.';

  @override
  String get pestTreatment_StemBorer =>
      'Apply Fipronil 0.3 GR to soil or spray Spinosad when dead hearts are visible.';

  @override
  String get pestAvoid_StemBorer =>
      'Use resistant varieties and practice trash mulching to conserve moisture.';

  @override
  String get pestName_Termites => 'Termites';

  @override
  String get pestOccur_Termites =>
      'Common in dry sandy soils, attacking setts just after planting due to stress.';

  @override
  String get pestTreatment_Termites =>
      'Apply Chlorpyrifos 20 EC or Fipronil granules at the base and irrigate.';

  @override
  String get pestAvoid_Termites =>
      'Ensure adequate soil moisture. Remove undecayed organic matter before planting.';

  @override
  String get pestName_TopBorer => 'Top Borer';

  @override
  String get pestOccur_TopBorer =>
      'Dominant during rainy seasons. Creates \'bunchy top\' with shot-holes in leaves.';

  @override
  String get pestTreatment_TopBorer =>
      'Destroy egg masses. Soil application of Chlorantraniliprole 0.4 GR early on.';

  @override
  String get pestAvoid_TopBorer =>
      'Install light traps for adults. Avoid planting near infested fields.';

  @override
  String get pestName_WhiteGrub => 'White Grub';

  @override
  String get pestOccur_WhiteGrub =>
      'Grubs feed on roots during monsoon. Infested canes yellow and completely dry up.';

  @override
  String get pestTreatment_WhiteGrub =>
      'Deep drenching with Fipronil + Imidacloprid WG in the root zone.';

  @override
  String get pestAvoid_WhiteGrub =>
      'Deep plough fields after harvesting. Avoid undecomposed farmyard manure.';

  @override
  String get pestName_WoollyAphid => 'Woolly Aphid';

  @override
  String get pestOccur_WoollyAphid =>
      'Spikes during high humidity. Recognized by white powdery mass and black mold.';

  @override
  String get pestTreatment_WoollyAphid =>
      'Spray Dimethoate targeting underside of leaves. Release predators.';

  @override
  String get pestAvoid_WoollyAphid =>
      'Provide wider row spacing for better aeration. Avoid overlapping canopies.';

  @override
  String get pestInformation => 'Pest Information';

  @override
  String get whenOccurs => 'When it occurs:';

  @override
  String get treatment => 'Treatment:';

  @override
  String get precaution => 'How to avoid:';

  @override
  String get curativeMeasures => 'Curative Measures';

  @override
  String get prevWiltRedRot =>
      'Use healthy seed canes, ensure proper drainage, and practice crop rotation.';

  @override
  String get prevWhipSmut =>
      'Plant resistant varieties, avoid ratooning, and remove infected plants early.';

  @override
  String get prevRust =>
      'Avoid excessive nitrogen, ensure wider spacing for aeration, and prevent waterlogging.';

  @override
  String get prevPokkahBoeng =>
      'Maintain field hygiene, ensure proper drainage, and avoid excessive urea.';

  @override
  String get disclaimerTitle => 'Disclaimer';

  @override
  String get disclaimerHeader => 'Agricultural Advisory Disclaimer';

  @override
  String get disclaimerBody =>
      'The information, recommendations, and alerts provided by the CaneIQ application are for general informational purposes only.\n\nWhile we strive to provide accurate, AI-driven insights based on weather data and image analysis, this application is not a substitute for professional agricultural consultation.\n\n1. AI Limitations: The diagnoses and treatment recommendations given by the AI are estimations and might not always perfectly reflect the condition of your field.\n2. External Factors: Weather, soil, and crop conditions can change unpredictably. The application relies on third-party data providers which may occasionally be delayed or inaccurate.\n3. No Liability: The creators, developers, and affiliated agricultural institutions of this app bear no liability for any crop loss, financial damage, or other consequences resulting from the reliance on the information provided herein.\n\nPlease verify any critical pest or disease management decisions with a certified agronomist or local agricultural expert before applying chemical treatments or making significant changes to your farming practices.\n\nNote: Most of the farmers use CO-86032 & CoM-0265 varieties for cultivation. These 2 varieties are widely accepted by farmers and these types of sugarcane are widely used in Dist. Ahilyanagar as per the internet.\n\nVarieties Considered:\n• Co 86032\n• CoM 0265\n• CoC 671\n• Co 94012\n• Co 92005\n• Phule 15012\n• Phule 15006';

  @override
  String get understoodButton => 'Understood';

  @override
  String get scanTitle => 'Diagnosis Results';

  @override
  String get scanConfidence => 'Confidence Score: ';

  @override
  String get scanDiseaseDeficiencies => 'Deficiencies';

  @override
  String get scanDescDeficiencies =>
      'Nutritive deficiencies observed. Linked to High day temperature (30-35°C) and Low humidity (50-60%).';

  @override
  String get scanTreatDeficiencies =>
      'Set treatment of Trichoderma and Paecilomyces (Phule Trichoderma+) @ 50 g|Soil application of Phule Trichoderma+ @ 20-25 kg/ha';

  @override
  String get scanDiseaseSmut => 'Whip Smut';

  @override
  String get scanDescSmut =>
      'Fungal disease characterized by a whip-like structure emerging from the growing point.';

  @override
  String get scanTreatSmut =>
      'Set treatment with hot vapour at 54°C for 2.5 hours|Set treatment with Carbendazim 50% WP @ 10 g per 10 kg seed|Spray Azoxystrobin 18.2% + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water';

  @override
  String get scanDiseaseMawa => 'Mawa (Aphid Infestation)';

  @override
  String get scanDescMawa =>
      'Sap-sucking pest infestation causing yellowing and stunted growth.';

  @override
  String get scanTreatMawa =>
      'Spray Chlorpyrifos 20% EC @ 20 ml per 10 litre water|Spray Dimethoate 30% EC @ 10 ml per 10 litre water';

  @override
  String get scanDiseaseRust => 'Rust';

  @override
  String get scanDescRust =>
      'Fungal infection with rust-brown pustules on leaves. Triggered by Warm temperature (30°C) and High humidity (70-90%).';

  @override
  String get scanTreatRust =>
      'Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Tebuconazole 38.39% w/w SC @ 10 ml per 10 litre water|Spray Azoxystrobin 18.2% w/w + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water';

  @override
  String get scanDiseasePest => 'Pest Infection (Mosaic + Early Rust)';

  @override
  String get scanDescPest => 'Combined pest and early fungal symptoms.';

  @override
  String get scanTreatPest =>
      'Soil application or spraying of Trichoderma + Pseudomonas (bio-control) @ 50 g per 10 litre water';

  @override
  String get scanDiseaseHealthy => 'Healthy';

  @override
  String get scanDescHealthy =>
      'No significant pathologies detected. Leaf spectral structure implies optimal functionality.';

  @override
  String get scanTreatHealthy =>
      'Maintain standard scheduled irrigation framework.|Continue routine nitrogen and micronutrient applications.|Monitor weekly for developing pest or disease vectors.';

  @override
  String get cropIsHealthy => 'Crop is Healthy';

  @override
  String get diseaseDetected => 'Disease Detected';

  @override
  String get analysisInfo => 'Analysis Info';

  @override
  String get unableToIdentify =>
      'Unable to confidently identify disease. Please try another image.';

  @override
  String get viewMaintenance => 'View Maintenance Protocol';

  @override
  String get viewTreatment => 'View Treatment Recommendations';

  @override
  String get retryBtn => 'Retry';

  @override
  String get initializingCamera => 'Initializing Camera...';

  @override
  String get aiScannerActive => 'AI Scanner Active';

  @override
  String get tapToAnalyze => 'Tap to Analyze Leaf';

  @override
  String get cameraOff => 'Off';

  @override
  String get cameraOn => 'On';

  @override
  String get unknownError => 'Unknown';
}
