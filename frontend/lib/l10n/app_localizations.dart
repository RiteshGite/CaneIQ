import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @chatLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest estimated moisture'**
  String get chatLowest;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about your sugarcane'**
  String get chatTitle;

  /// No description provided for @chatIntro.
  ///
  /// In en, this message translates to:
  /// **'Download Qwen3 once. It generates answers on this phone without an API key. Weather needs internet. Keep this screen open while downloading and allow extra space for the model cache.'**
  String get chatIntro;

  /// No description provided for @chatInstall.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get chatInstall;

  /// No description provided for @chatResume.
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get chatResume;

  /// No description provided for @chatRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove model from phone'**
  String get chatRemove;

  /// No description provided for @chatStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get chatStop;

  /// No description provided for @chatUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Chat requires a supported 64-bit Android device.'**
  String get chatUnsupported;

  /// No description provided for @chatStorage.
  ///
  /// In en, this message translates to:
  /// **'Free up space for the model and try again.'**
  String get chatStorage;

  /// No description provided for @chatDownloadError.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your internet and available space, then retry.'**
  String get chatDownloadError;

  /// No description provided for @chatError.
  ///
  /// In en, this message translates to:
  /// **'Could not generate an answer. Try a shorter question or restart the app.'**
  String get chatError;

  /// No description provided for @chatThinking.
  ///
  /// In en, this message translates to:
  /// **'Preparing your answer…'**
  String get chatThinking;

  /// No description provided for @chatCaution.
  ///
  /// In en, this message translates to:
  /// **'AI can make mistakes. Check readings and consult an agronomist before treatment.'**
  String get chatCaution;

  /// No description provided for @chatQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask a question…'**
  String get chatQuestion;

  /// No description provided for @chatIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Which field has the lowest soil moisture?'**
  String get chatIrrigation;

  /// No description provided for @chatCheck.
  ///
  /// In en, this message translates to:
  /// **'How can I check soil moisture by hand?'**
  String get chatCheck;

  /// No description provided for @chatMoistureQuestion.
  ///
  /// In en, this message translates to:
  /// **'How much moisture is in this field’s soil?'**
  String get chatMoistureQuestion;

  /// No description provided for @chatForecastQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which day looks hottest in the forecast?'**
  String get chatForecastQuestion;

  /// No description provided for @chatNdviQuestion.
  ///
  /// In en, this message translates to:
  /// **'What does my last NDVI reading mean?'**
  String get chatNdviQuestion;

  /// No description provided for @chatLeavesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Why are my sugarcane leaves turning yellow?'**
  String get chatLeavesQuestion;

  /// No description provided for @chatPestsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where should I look for pests on sugarcane?'**
  String get chatPestsQuestion;

  /// No description provided for @chatRainQuestion.
  ///
  /// In en, this message translates to:
  /// **'What should I check after heavy rain?'**
  String get chatRainQuestion;

  /// No description provided for @chatMulchQuestion.
  ///
  /// In en, this message translates to:
  /// **'How does mulch help sugarcane?'**
  String get chatMulchQuestion;

  /// No description provided for @chatMoisture.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture · 7–28 cm'**
  String get chatMoisture;

  /// No description provided for @chatClear.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get chatClear;

  /// No description provided for @chatGeneral.
  ///
  /// In en, this message translates to:
  /// **'Save a field on Home for personalized answers.'**
  String get chatGeneral;

  /// No description provided for @chatFields.
  ///
  /// In en, this message translates to:
  /// **'Field readings'**
  String get chatFields;

  /// No description provided for @chatRefresh.
  ///
  /// In en, this message translates to:
  /// **'Reload readings'**
  String get chatRefresh;

  /// No description provided for @chatMissing.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get chatMissing;

  /// No description provided for @chatContextError.
  ///
  /// In en, this message translates to:
  /// **'Could not load fields. Try again.'**
  String get chatContextError;

  /// No description provided for @activeField.
  ///
  /// In en, this message translates to:
  /// **'Selected field'**
  String get activeField;

  /// No description provided for @chooseField.
  ///
  /// In en, this message translates to:
  /// **'Choose a field'**
  String get chooseField;

  /// No description provided for @gpsSource.
  ///
  /// In en, this message translates to:
  /// **'Device location'**
  String get gpsSource;

  /// No description provided for @refreshAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Refresh analysis'**
  String get refreshAnalysis;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another Google account'**
  String get switchAccount;

  /// No description provided for @savedObservation.
  ///
  /// In en, this message translates to:
  /// **'Last saved observation'**
  String get savedObservation;

  /// The name of the application
  ///
  /// In en, this message translates to:
  /// **'SugarAI'**
  String get appName;

  /// No description provided for @askToAI.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get askToAI;

  /// No description provided for @addNewField.
  ///
  /// In en, this message translates to:
  /// **'Add New Field'**
  String get addNewField;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @imageHelp.
  ///
  /// In en, this message translates to:
  /// **'Image Help'**
  String get imageHelp;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @welcomeFarmerName.
  ///
  /// In en, this message translates to:
  /// **'Welcome Farmer Name'**
  String get welcomeFarmerName;

  /// No description provided for @farmOverview.
  ///
  /// In en, this message translates to:
  /// **'Farm Overview'**
  String get farmOverview;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthy;

  /// No description provided for @highRisk.
  ///
  /// In en, this message translates to:
  /// **'High Risk'**
  String get highRisk;

  /// No description provided for @currentWeather.
  ///
  /// In en, this message translates to:
  /// **'Current Weather'**
  String get currentWeather;

  /// No description provided for @irrigationStatus.
  ///
  /// In en, this message translates to:
  /// **'Irrigation Status'**
  String get irrigationStatus;

  /// No description provided for @field1.
  ///
  /// In en, this message translates to:
  /// **'Field 1'**
  String get field1;

  /// No description provided for @field2.
  ///
  /// In en, this message translates to:
  /// **'Field 2'**
  String get field2;

  /// No description provided for @lastScan.
  ///
  /// In en, this message translates to:
  /// **'Last scan'**
  String get lastScan;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just Now'**
  String get justNow;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @myFields.
  ///
  /// In en, this message translates to:
  /// **'My Fields'**
  String get myFields;

  /// No description provided for @demoField.
  ///
  /// In en, this message translates to:
  /// **'Demo Field: Ritesh\'s Farm'**
  String get demoField;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending...'**
  String get pending;

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @latestAlerts.
  ///
  /// In en, this message translates to:
  /// **'Latest Alerts:'**
  String get latestAlerts;

  /// No description provided for @noCriticalAlerts.
  ///
  /// In en, this message translates to:
  /// **'No Critical Alerts right now! Your fields are looking good.'**
  String get noCriticalAlerts;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get urgent;

  /// No description provided for @critical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get critical;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @scanLeaf.
  ///
  /// In en, this message translates to:
  /// **'Scan Leaf'**
  String get scanLeaf;

  /// No description provided for @viewNdviMap.
  ///
  /// In en, this message translates to:
  /// **'View NDVI Map'**
  String get viewNdviMap;

  /// No description provided for @checkIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Check Irrigation'**
  String get checkIrrigation;

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'CLOUD'**
  String get cloud;

  /// No description provided for @adequate.
  ///
  /// In en, this message translates to:
  /// **'Adequate'**
  String get adequate;

  /// No description provided for @healthLabel.
  ///
  /// In en, this message translates to:
  /// **'Health: '**
  String get healthLabel;

  /// No description provided for @lastScanLabel.
  ///
  /// In en, this message translates to:
  /// **'Last Scan: '**
  String get lastScanLabel;

  /// No description provided for @fieldStressMap.
  ///
  /// In en, this message translates to:
  /// **'Field Stress Map'**
  String get fieldStressMap;

  /// No description provided for @irrigationSchedule.
  ///
  /// In en, this message translates to:
  /// **'Irrigation Schedule'**
  String get irrigationSchedule;

  /// No description provided for @agronomicAlerts.
  ///
  /// In en, this message translates to:
  /// **'Agronomic Alerts'**
  String get agronomicAlerts;

  /// No description provided for @healthDashboard.
  ///
  /// In en, this message translates to:
  /// **'Health Dashboard'**
  String get healthDashboard;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get statusLabel;

  /// No description provided for @pendingAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Pending Analysis'**
  String get pendingAnalysis;

  /// No description provided for @soilMoistureDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture data unavailable. Using NDVI and rainfall for irrigation estimation.'**
  String get soilMoistureDataUnavailable;

  /// No description provided for @noFieldAvailable.
  ///
  /// In en, this message translates to:
  /// **'No field available to analyze.'**
  String get noFieldAvailable;

  /// No description provided for @errorMsg.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorMsg(Object error);

  /// No description provided for @alertHighDiseaseTitle.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL: High Disease Risk'**
  String get alertHighDiseaseTitle;

  /// No description provided for @alertHighDiseaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Historical field data shows a sharp increase in disease occurrence when morning relative humidity exceeds 80% coupled with temperatures between 25°C and 32°C. Your field is currently showing signs of vegetation stress under these exact conditions. Immediate visual inspection and potential fungicide application is recommended.'**
  String get alertHighDiseaseDesc;

  /// No description provided for @alertGrowthStressTitle.
  ///
  /// In en, this message translates to:
  /// **'WARNING: Growth / Photosynthesis Stress'**
  String get alertGrowthStressTitle;

  /// No description provided for @alertGrowthStressNdviDesc.
  ///
  /// In en, this message translates to:
  /// **'Your field\'s NDVI value is between 0.35 and 0.45, indicating early stages of vegetation stress. While not yet critical, closely monitor the crop health.'**
  String get alertGrowthStressNdviDesc;

  /// No description provided for @alertGrowthStressCloudDesc.
  ///
  /// In en, this message translates to:
  /// **'Cloud cover is exceeding 85%, which critically limits the Photosynthetically Active Radiation (PAR) reaching the sugarcane canopy, potentially stunting growth if prolonged.'**
  String get alertGrowthStressCloudDesc;

  /// No description provided for @alertOptimalMonitoringTitle.
  ///
  /// In en, this message translates to:
  /// **'INFO: Optimal Monitoring Recommended'**
  String get alertOptimalMonitoringTitle;

  /// No description provided for @alertOptimalMonitoringDesc.
  ///
  /// In en, this message translates to:
  /// **'Your field is not currently exhibiting any critical or warning-level disease triggers based on our agronomic threshold data. Morning humidity and temperature profiles are within safe zones. Continue standard monitoring and irrigation regimes.'**
  String get alertOptimalMonitoringDesc;

  /// No description provided for @irrigationCrit1Title.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL: Immediate Irrigation Required'**
  String get irrigationCrit1Title;

  /// No description provided for @irrigationCrit1Desc.
  ///
  /// In en, this message translates to:
  /// **'Severe moisture deficit detected. Soil root zone moisture is critically low (<0.20) accompanied by vegetation stress. Immediate irrigation required to prevent permanent wilting and yield loss.'**
  String get irrigationCrit1Desc;

  /// No description provided for @irrigationWarn1Title.
  ///
  /// In en, this message translates to:
  /// **'WARNING: Schedule Irrigation Soon'**
  String get irrigationWarn1Title;

  /// No description provided for @irrigationWarn1Desc.
  ///
  /// In en, this message translates to:
  /// **'Moderate moisture deficit detected in root zone. High temperatures (>32°C) are augmenting evapotranspiration rates. Schedule irrigation within 1–2 days.'**
  String get irrigationWarn1Desc;

  /// No description provided for @irrigationInfo1Title.
  ///
  /// In en, this message translates to:
  /// **'INFO: Irrigation Not Required'**
  String get irrigationInfo1Title;

  /// No description provided for @irrigationInfo1Desc.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture is adequate. Root zone possesses sufficient hydrostatic pressure for current metabolic needs. Irrigation not currently required.'**
  String get irrigationInfo1Desc;

  /// No description provided for @irrigationInfo2Title.
  ///
  /// In en, this message translates to:
  /// **'INFO: Optimal Condition'**
  String get irrigationInfo2Title;

  /// No description provided for @irrigationInfo2Desc.
  ///
  /// In en, this message translates to:
  /// **'Soil moisture reserves are balanced within ideal thresholds.'**
  String get irrigationInfo2Desc;

  /// No description provided for @irrigationCrit2Title.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL: Urgent Irrigation Recommended'**
  String get irrigationCrit2Title;

  /// No description provided for @irrigationCrit2Desc.
  ///
  /// In en, this message translates to:
  /// **'Vegetation index indicates deep physiological stress. Immediate irrigation strongly recommended.'**
  String get irrigationCrit2Desc;

  /// No description provided for @irrigationWarn2Title.
  ///
  /// In en, this message translates to:
  /// **'WARNING: Schedule Irrigation Soon'**
  String get irrigationWarn2Title;

  /// No description provided for @irrigationWarn2Desc.
  ///
  /// In en, this message translates to:
  /// **'Early signs of canopy stress detected with little to no recent rainfall. Monitor closely and schedule irrigation soon.'**
  String get irrigationWarn2Desc;

  /// No description provided for @irrigationInfo3Title.
  ///
  /// In en, this message translates to:
  /// **'INFO: Ongoing Monitoring Required'**
  String get irrigationInfo3Title;

  /// No description provided for @irrigationInfo3Desc.
  ///
  /// In en, this message translates to:
  /// **'Canopy health appears stable based on NDVI responses. Standard irrigation schedules apply.'**
  String get irrigationInfo3Desc;

  /// No description provided for @alertRustTitle.
  ///
  /// In en, this message translates to:
  /// **'Rust Risk'**
  String get alertRustTitle;

  /// No description provided for @alertRustDesc.
  ///
  /// In en, this message translates to:
  /// **'Foliar spray on leaves recommended.\nChemicals: Mancozeb 0.30% (30g), Tebuconazole 0.1% (10ml), or Azoxystrobin 18.2% + Difenoconazole 11.4% SC (10ml).'**
  String get alertRustDesc;

  /// No description provided for @alertSmutTitle.
  ///
  /// In en, this message translates to:
  /// **'Smut Risk'**
  String get alertSmutTitle;

  /// No description provided for @alertSmutDesc.
  ///
  /// In en, this message translates to:
  /// **'Seed treatment before sowing recommended.\nChemicals: Carbendazim 0.1% (10g).'**
  String get alertSmutDesc;

  /// No description provided for @alertDeficiencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Deficiencies Alert'**
  String get alertDeficiencyTitle;

  /// No description provided for @alertDeficiencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Seed treatment and foliar spray recommended.\nChemicals: Carbendazim 0.1% (10g) OR Mancozeb 0.30% (30g).'**
  String get alertDeficiencyDesc;

  /// No description provided for @alertMawaTitle.
  ///
  /// In en, this message translates to:
  /// **'Mawa Disease Risk'**
  String get alertMawaTitle;

  /// No description provided for @alertMawaDesc.
  ///
  /// In en, this message translates to:
  /// **'Hot water seed treatment at 54°C or biological agents preferred.\nBiological: Trichoderma + Pisolomyces (50g for seeds, 25kg/ha soil).'**
  String get alertMawaDesc;

  /// No description provided for @alertPestMosaicTitle.
  ///
  /// In en, this message translates to:
  /// **'Mosaic & Early Rust Risk'**
  String get alertPestMosaicTitle;

  /// No description provided for @alertPestMosaicDesc.
  ///
  /// In en, this message translates to:
  /// **'Combined viral and fungal infection vector control.\nChemicals: Mancozeb 0.30% (30g), Tebuconazole 0.1% (10ml).'**
  String get alertPestMosaicDesc;

  /// No description provided for @alertBorersTitle.
  ///
  /// In en, this message translates to:
  /// **'Borers Warning (Stem/Shoot)'**
  String get alertBorersTitle;

  /// No description provided for @alertBorersDesc.
  ///
  /// In en, this message translates to:
  /// **'Apply granules in soil or spray for shoot borer.\nChemicals: Chlorantraniliprole 0.4% granules (18.75kg) or Fipronil 0.3% granules (25kg).'**
  String get alertBorersDesc;

  /// No description provided for @alertWoollyAphidTitle.
  ///
  /// In en, this message translates to:
  /// **'Sugarcane Woolly Aphid Warning'**
  String get alertWoollyAphidTitle;

  /// No description provided for @alertWoollyAphidDesc.
  ///
  /// In en, this message translates to:
  /// **'Foliar spray on affected plants.\nChemicals: Chlorantraniliprole 18.5% SC (4ml) or Emamectin Benzoate 5% SG (4g).'**
  String get alertWoollyAphidDesc;

  /// No description provided for @alertPyrillaTitle.
  ///
  /// In en, this message translates to:
  /// **'Pyrilla (Planthopper) Warning'**
  String get alertPyrillaTitle;

  /// No description provided for @alertPyrillaDesc.
  ///
  /// In en, this message translates to:
  /// **'Monitor regularly during humid conditions. Foliar spray.\nChemicals: Monocrotophos 36% SL (20ml).'**
  String get alertPyrillaDesc;

  /// No description provided for @alertTermitesTitle.
  ///
  /// In en, this message translates to:
  /// **'Termite Alert'**
  String get alertTermitesTitle;

  /// No description provided for @alertTermitesDesc.
  ///
  /// In en, this message translates to:
  /// **'Soil application of granules at base of crop.\nChemicals: Fipronil 0.3% granules (25kg) or Chlorantraniliprole 0.4% (18.75kg).'**
  String get alertTermitesDesc;

  /// No description provided for @alertWhiteGrubTitle.
  ///
  /// In en, this message translates to:
  /// **'White Grub Risk'**
  String get alertWhiteGrubTitle;

  /// No description provided for @alertWhiteGrubDesc.
  ///
  /// In en, this message translates to:
  /// **'Soil drench or granule application. Spray at base.\nChemicals: Fipronil 40% + Imidacloprid 40% WG (4g) or Thiamethoxam 0.90% + Fipronil 0.20% GR (15kg).'**
  String get alertWhiteGrubDesc;

  /// No description provided for @alertNoIssuesTitle.
  ///
  /// In en, this message translates to:
  /// **'No Critical Issues Detected'**
  String get alertNoIssuesTitle;

  /// No description provided for @alertNoIssuesDesc.
  ///
  /// In en, this message translates to:
  /// **'Weather conditions are optimal. Continue routine monitoring.'**
  String get alertNoIssuesDesc;

  /// No description provided for @forecastTab.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get forecastTab;

  /// No description provided for @forecastTitle.
  ///
  /// In en, this message translates to:
  /// **'4-Day Forecast & Alerts'**
  String get forecastTitle;

  /// No description provided for @riskLabel.
  ///
  /// In en, this message translates to:
  /// **'Risk:'**
  String get riskLabel;

  /// No description provided for @preventiveMeasures.
  ///
  /// In en, this message translates to:
  /// **'Preventive Measures'**
  String get preventiveMeasures;

  /// No description provided for @weatherConditionDescription.
  ///
  /// In en, this message translates to:
  /// **'Due to {condition}, there is a high chance of {disease}.'**
  String weatherConditionDescription(String condition, String disease);

  /// No description provided for @diseaseWilt.
  ///
  /// In en, this message translates to:
  /// **'Wilt'**
  String get diseaseWilt;

  /// No description provided for @diseaseWhipSmut.
  ///
  /// In en, this message translates to:
  /// **'Whip Smut'**
  String get diseaseWhipSmut;

  /// No description provided for @diseaseRust.
  ///
  /// In en, this message translates to:
  /// **'Rust'**
  String get diseaseRust;

  /// No description provided for @diseaseRedRot.
  ///
  /// In en, this message translates to:
  /// **'Red Rot'**
  String get diseaseRedRot;

  /// No description provided for @diseasePokkahBoeng.
  ///
  /// In en, this message translates to:
  /// **'Pokkah Boeng'**
  String get diseasePokkahBoeng;

  /// No description provided for @tempLabel.
  ///
  /// In en, this message translates to:
  /// **'Temp'**
  String get tempLabel;

  /// No description provided for @humidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidityLabel;

  /// No description provided for @mgmtWiltRedRot.
  ///
  /// In en, this message translates to:
  /// **'Set treatment of Trichoderma and Paecilomyces (Phule Trichoderma+) @ 50 g|Soil application of Phule Trichoderma+ @ 20-25 kg/ha'**
  String get mgmtWiltRedRot;

  /// No description provided for @mgmtWhipSmut.
  ///
  /// In en, this message translates to:
  /// **'Set treatment with hot vapour at 54°C for 2.5 hours|Set treatment with Carbendazim 50% WP @ 10 g per 10 kg seed|Spray Azoxystrobin 18.2% + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water'**
  String get mgmtWhipSmut;

  /// No description provided for @mgmtRust.
  ///
  /// In en, this message translates to:
  /// **'Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Tebuconazole 38.39% w/w SC @ 10 ml per 10 litre water|Spray Azoxystrobin 18.2% w/w + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water'**
  String get mgmtRust;

  /// No description provided for @mgmtPokkahBoeng.
  ///
  /// In en, this message translates to:
  /// **'Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Carbendazim 50% WP @ 10 g per 10 litre water'**
  String get mgmtPokkahBoeng;

  /// No description provided for @condHighTemp.
  ///
  /// In en, this message translates to:
  /// **'High day temperature'**
  String get condHighTemp;

  /// No description provided for @condHighHum.
  ///
  /// In en, this message translates to:
  /// **'High humidity'**
  String get condHighHum;

  /// No description provided for @condModWeather.
  ///
  /// In en, this message translates to:
  /// **'Moderate weather'**
  String get condModWeather;

  /// No description provided for @condHighTempHum.
  ///
  /// In en, this message translates to:
  /// **'High day temperature and low humidity'**
  String get condHighTempHum;

  /// No description provided for @pestName_InternodeBorer.
  ///
  /// In en, this message translates to:
  /// **'Internode Borer'**
  String get pestName_InternodeBorer;

  /// No description provided for @pestOccur_InternodeBorer.
  ///
  /// In en, this message translates to:
  /// **'Usually occurs during the active growth phase, especially from the 4th month.'**
  String get pestOccur_InternodeBorer;

  /// No description provided for @pestTreatment_InternodeBorer.
  ///
  /// In en, this message translates to:
  /// **'Release Trichogramma chilonis egg parasitoids. Use Chlorantraniliprole 18.5 SC.'**
  String get pestTreatment_InternodeBorer;

  /// No description provided for @pestAvoid_InternodeBorer.
  ///
  /// In en, this message translates to:
  /// **'Detrash the crop early to avoid creating a sheltered micro-environment.'**
  String get pestAvoid_InternodeBorer;

  /// No description provided for @pestName_MealyBug.
  ///
  /// In en, this message translates to:
  /// **'Mealy Bug'**
  String get pestName_MealyBug;

  /// No description provided for @pestOccur_MealyBug.
  ///
  /// In en, this message translates to:
  /// **'Found during dry spells with minimal rainfall. Clusters underneath leaf sheaths.'**
  String get pestOccur_MealyBug;

  /// No description provided for @pestTreatment_MealyBug.
  ///
  /// In en, this message translates to:
  /// **'Foliar spray of Thiamethoxam 25 WG or Imidacloprid.'**
  String get pestTreatment_MealyBug;

  /// No description provided for @pestAvoid_MealyBug.
  ///
  /// In en, this message translates to:
  /// **'Maintain optimal irrigation to prevent plant stress. Detrash dried lower leaves.'**
  String get pestAvoid_MealyBug;

  /// No description provided for @pestName_Pyrilla.
  ///
  /// In en, this message translates to:
  /// **'Pyrilla'**
  String get pestName_Pyrilla;

  /// No description provided for @pestOccur_Pyrilla.
  ///
  /// In en, this message translates to:
  /// **'Thrives during high humidity, causing yellowing and sticky honeydew on leaves.'**
  String get pestOccur_Pyrilla;

  /// No description provided for @pestTreatment_Pyrilla.
  ///
  /// In en, this message translates to:
  /// **'Spray Monocrotophos or Chlorpyrifos if infestation crosses economic threshold.'**
  String get pestTreatment_Pyrilla;

  /// No description provided for @pestAvoid_Pyrilla.
  ///
  /// In en, this message translates to:
  /// **'Promote natural enemies like Epiricania. Avoid water stagnation.'**
  String get pestAvoid_Pyrilla;

  /// No description provided for @pestName_RootBorer.
  ///
  /// In en, this message translates to:
  /// **'Root Borer'**
  String get pestName_RootBorer;

  /// No description provided for @pestOccur_RootBorer.
  ///
  /// In en, this message translates to:
  /// **'Prevalent in young cane tillers; causes \'dead heart\' which cannot be easily pulled.'**
  String get pestOccur_RootBorer;

  /// No description provided for @pestTreatment_RootBorer.
  ///
  /// In en, this message translates to:
  /// **'Soil application of Fipronil 0.3 GR or Chlorpyrifos 20 EC at the base.'**
  String get pestTreatment_RootBorer;

  /// No description provided for @pestAvoid_RootBorer.
  ///
  /// In en, this message translates to:
  /// **'Deep ploughing to expose pupae to sunlight. Crop rotation disrupts lifecycle.'**
  String get pestAvoid_RootBorer;

  /// No description provided for @pestName_StemBorer.
  ///
  /// In en, this message translates to:
  /// **'Early Shoot / Stem Borer'**
  String get pestName_StemBorer;

  /// No description provided for @pestOccur_StemBorer.
  ///
  /// In en, this message translates to:
  /// **'Highly active during early vegetative stage. Dead hearts pull out easily.'**
  String get pestOccur_StemBorer;

  /// No description provided for @pestTreatment_StemBorer.
  ///
  /// In en, this message translates to:
  /// **'Apply Fipronil 0.3 GR to soil or spray Spinosad when dead hearts are visible.'**
  String get pestTreatment_StemBorer;

  /// No description provided for @pestAvoid_StemBorer.
  ///
  /// In en, this message translates to:
  /// **'Use resistant varieties and practice trash mulching to conserve moisture.'**
  String get pestAvoid_StemBorer;

  /// No description provided for @pestName_Termites.
  ///
  /// In en, this message translates to:
  /// **'Termites'**
  String get pestName_Termites;

  /// No description provided for @pestOccur_Termites.
  ///
  /// In en, this message translates to:
  /// **'Common in dry sandy soils, attacking setts just after planting due to stress.'**
  String get pestOccur_Termites;

  /// No description provided for @pestTreatment_Termites.
  ///
  /// In en, this message translates to:
  /// **'Apply Chlorpyrifos 20 EC or Fipronil granules at the base and irrigate.'**
  String get pestTreatment_Termites;

  /// No description provided for @pestAvoid_Termites.
  ///
  /// In en, this message translates to:
  /// **'Ensure adequate soil moisture. Remove undecayed organic matter before planting.'**
  String get pestAvoid_Termites;

  /// No description provided for @pestName_TopBorer.
  ///
  /// In en, this message translates to:
  /// **'Top Borer'**
  String get pestName_TopBorer;

  /// No description provided for @pestOccur_TopBorer.
  ///
  /// In en, this message translates to:
  /// **'Dominant during rainy seasons. Creates \'bunchy top\' with shot-holes in leaves.'**
  String get pestOccur_TopBorer;

  /// No description provided for @pestTreatment_TopBorer.
  ///
  /// In en, this message translates to:
  /// **'Destroy egg masses. Soil application of Chlorantraniliprole 0.4 GR early on.'**
  String get pestTreatment_TopBorer;

  /// No description provided for @pestAvoid_TopBorer.
  ///
  /// In en, this message translates to:
  /// **'Install light traps for adults. Avoid planting near infested fields.'**
  String get pestAvoid_TopBorer;

  /// No description provided for @pestName_WhiteGrub.
  ///
  /// In en, this message translates to:
  /// **'White Grub'**
  String get pestName_WhiteGrub;

  /// No description provided for @pestOccur_WhiteGrub.
  ///
  /// In en, this message translates to:
  /// **'Grubs feed on roots during monsoon. Infested canes yellow and completely dry up.'**
  String get pestOccur_WhiteGrub;

  /// No description provided for @pestTreatment_WhiteGrub.
  ///
  /// In en, this message translates to:
  /// **'Deep drenching with Fipronil + Imidacloprid WG in the root zone.'**
  String get pestTreatment_WhiteGrub;

  /// No description provided for @pestAvoid_WhiteGrub.
  ///
  /// In en, this message translates to:
  /// **'Deep plough fields after harvesting. Avoid undecomposed farmyard manure.'**
  String get pestAvoid_WhiteGrub;

  /// No description provided for @pestName_WoollyAphid.
  ///
  /// In en, this message translates to:
  /// **'Woolly Aphid'**
  String get pestName_WoollyAphid;

  /// No description provided for @pestOccur_WoollyAphid.
  ///
  /// In en, this message translates to:
  /// **'Spikes during high humidity. Recognized by white powdery mass and black mold.'**
  String get pestOccur_WoollyAphid;

  /// No description provided for @pestTreatment_WoollyAphid.
  ///
  /// In en, this message translates to:
  /// **'Spray Dimethoate targeting underside of leaves. Release predators.'**
  String get pestTreatment_WoollyAphid;

  /// No description provided for @pestAvoid_WoollyAphid.
  ///
  /// In en, this message translates to:
  /// **'Provide wider row spacing for better aeration. Avoid overlapping canopies.'**
  String get pestAvoid_WoollyAphid;

  /// No description provided for @pestInformation.
  ///
  /// In en, this message translates to:
  /// **'Pest Information'**
  String get pestInformation;

  /// No description provided for @whenOccurs.
  ///
  /// In en, this message translates to:
  /// **'When it occurs:'**
  String get whenOccurs;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment:'**
  String get treatment;

  /// No description provided for @precaution.
  ///
  /// In en, this message translates to:
  /// **'How to avoid:'**
  String get precaution;

  /// No description provided for @curativeMeasures.
  ///
  /// In en, this message translates to:
  /// **'Curative Measures'**
  String get curativeMeasures;

  /// No description provided for @prevWiltRedRot.
  ///
  /// In en, this message translates to:
  /// **'Use healthy seed canes, ensure proper drainage, and practice crop rotation.'**
  String get prevWiltRedRot;

  /// No description provided for @prevWhipSmut.
  ///
  /// In en, this message translates to:
  /// **'Plant resistant varieties, avoid ratooning, and remove infected plants early.'**
  String get prevWhipSmut;

  /// No description provided for @prevRust.
  ///
  /// In en, this message translates to:
  /// **'Avoid excessive nitrogen, ensure wider spacing for aeration, and prevent waterlogging.'**
  String get prevRust;

  /// No description provided for @prevPokkahBoeng.
  ///
  /// In en, this message translates to:
  /// **'Maintain field hygiene, ensure proper drainage, and avoid excessive urea.'**
  String get prevPokkahBoeng;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerHeader.
  ///
  /// In en, this message translates to:
  /// **'Agricultural Advisory Disclaimer'**
  String get disclaimerHeader;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'The information, recommendations, and alerts provided by the CaneIQ application are for general informational purposes only.\n\nWhile we strive to provide accurate, AI-driven insights based on weather data and image analysis, this application is not a substitute for professional agricultural consultation.\n\n1. AI Limitations: The diagnoses and treatment recommendations given by the AI are estimations and might not always perfectly reflect the condition of your field.\n2. External Factors: Weather, soil, and crop conditions can change unpredictably. The application relies on third-party data providers which may occasionally be delayed or inaccurate.\n3. No Liability: The creators, developers, and affiliated agricultural institutions of this app bear no liability for any crop loss, financial damage, or other consequences resulting from the reliance on the information provided herein.\n\nPlease verify any critical pest or disease management decisions with a certified agronomist or local agricultural expert before applying chemical treatments or making significant changes to your farming practices.\n\nNote: Most of the farmers use CO-86032 & CoM-0265 varieties for cultivation. These 2 varieties are widely accepted by farmers and these types of sugarcane are widely used in Dist. Ahilyanagar as per the internet.\n\nVarieties Considered:\n• Co 86032\n• CoM 0265\n• CoC 671\n• Co 94012\n• Co 92005\n• Phule 15012\n• Phule 15006'**
  String get disclaimerBody;

  /// No description provided for @understoodButton.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understoodButton;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Results'**
  String get scanTitle;

  /// No description provided for @scanConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence Score: '**
  String get scanConfidence;

  /// No description provided for @scanDiseaseDeficiencies.
  ///
  /// In en, this message translates to:
  /// **'Deficiencies'**
  String get scanDiseaseDeficiencies;

  /// No description provided for @scanDescDeficiencies.
  ///
  /// In en, this message translates to:
  /// **'Nutritive deficiencies observed. Linked to High day temperature (30-35°C) and Low humidity (50-60%).'**
  String get scanDescDeficiencies;

  /// No description provided for @scanTreatDeficiencies.
  ///
  /// In en, this message translates to:
  /// **'Set treatment of Trichoderma and Paecilomyces (Phule Trichoderma+) @ 50 g|Soil application of Phule Trichoderma+ @ 20-25 kg/ha'**
  String get scanTreatDeficiencies;

  /// No description provided for @scanDiseaseSmut.
  ///
  /// In en, this message translates to:
  /// **'Whip Smut'**
  String get scanDiseaseSmut;

  /// No description provided for @scanDescSmut.
  ///
  /// In en, this message translates to:
  /// **'Fungal disease characterized by a whip-like structure emerging from the growing point.'**
  String get scanDescSmut;

  /// No description provided for @scanTreatSmut.
  ///
  /// In en, this message translates to:
  /// **'Set treatment with hot vapour at 54°C for 2.5 hours|Set treatment with Carbendazim 50% WP @ 10 g per 10 kg seed|Spray Azoxystrobin 18.2% + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water'**
  String get scanTreatSmut;

  /// No description provided for @scanDiseaseMawa.
  ///
  /// In en, this message translates to:
  /// **'Mawa (Aphid Infestation)'**
  String get scanDiseaseMawa;

  /// No description provided for @scanDescMawa.
  ///
  /// In en, this message translates to:
  /// **'Sap-sucking pest infestation causing yellowing and stunted growth.'**
  String get scanDescMawa;

  /// No description provided for @scanTreatMawa.
  ///
  /// In en, this message translates to:
  /// **'Spray Chlorpyrifos 20% EC @ 20 ml per 10 litre water|Spray Dimethoate 30% EC @ 10 ml per 10 litre water'**
  String get scanTreatMawa;

  /// No description provided for @scanDiseaseRust.
  ///
  /// In en, this message translates to:
  /// **'Rust'**
  String get scanDiseaseRust;

  /// No description provided for @scanDescRust.
  ///
  /// In en, this message translates to:
  /// **'Fungal infection with rust-brown pustules on leaves. Triggered by Warm temperature (30°C) and High humidity (70-90%).'**
  String get scanDescRust;

  /// No description provided for @scanTreatRust.
  ///
  /// In en, this message translates to:
  /// **'Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Tebuconazole 38.39% w/w SC @ 10 ml per 10 litre water|Spray Azoxystrobin 18.2% w/w + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water'**
  String get scanTreatRust;

  /// No description provided for @scanDiseasePest.
  ///
  /// In en, this message translates to:
  /// **'Pest Infection (Mosaic + Early Rust)'**
  String get scanDiseasePest;

  /// No description provided for @scanDescPest.
  ///
  /// In en, this message translates to:
  /// **'Combined pest and early fungal symptoms.'**
  String get scanDescPest;

  /// No description provided for @scanTreatPest.
  ///
  /// In en, this message translates to:
  /// **'Soil application or spraying of Trichoderma + Pseudomonas (bio-control) @ 50 g per 10 litre water'**
  String get scanTreatPest;

  /// No description provided for @scanDiseaseHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get scanDiseaseHealthy;

  /// No description provided for @scanDescHealthy.
  ///
  /// In en, this message translates to:
  /// **'No significant pathologies detected. Leaf spectral structure implies optimal functionality.'**
  String get scanDescHealthy;

  /// No description provided for @scanTreatHealthy.
  ///
  /// In en, this message translates to:
  /// **'Maintain standard scheduled irrigation framework.|Continue routine nitrogen and micronutrient applications.|Monitor weekly for developing pest or disease vectors.'**
  String get scanTreatHealthy;

  /// No description provided for @cropIsHealthy.
  ///
  /// In en, this message translates to:
  /// **'Crop is Healthy'**
  String get cropIsHealthy;

  /// No description provided for @diseaseDetected.
  ///
  /// In en, this message translates to:
  /// **'Disease Detected'**
  String get diseaseDetected;

  /// No description provided for @analysisInfo.
  ///
  /// In en, this message translates to:
  /// **'Analysis Info'**
  String get analysisInfo;

  /// No description provided for @unableToIdentify.
  ///
  /// In en, this message translates to:
  /// **'Unable to confidently identify disease. Please try another image.'**
  String get unableToIdentify;

  /// No description provided for @viewMaintenance.
  ///
  /// In en, this message translates to:
  /// **'View Maintenance Protocol'**
  String get viewMaintenance;

  /// No description provided for @viewTreatment.
  ///
  /// In en, this message translates to:
  /// **'View Treatment Recommendations'**
  String get viewTreatment;

  /// No description provided for @retryBtn.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryBtn;

  /// No description provided for @initializingCamera.
  ///
  /// In en, this message translates to:
  /// **'Initializing Camera...'**
  String get initializingCamera;

  /// No description provided for @aiScannerActive.
  ///
  /// In en, this message translates to:
  /// **'AI Scanner Active'**
  String get aiScannerActive;

  /// No description provided for @tapToAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Tap to Analyze Leaf'**
  String get tapToAnalyze;

  /// No description provided for @cameraOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cameraOff;

  /// No description provided for @cameraOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get cameraOn;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
