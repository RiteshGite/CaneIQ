import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/screens/gis_map_screen.dart';
import 'package:sugar_ai/screens/health_dashboard_screen.dart';
import 'package:sugar_ai/screens/disease_scanner_screen.dart';
import 'package:sugar_ai/screens/alert_details_screen.dart';
import 'package:sugar_ai/screens/ask_ai_screen.dart';
import 'package:sugar_ai/screens/weather_forecast_screen.dart';
import 'package:sugar_ai/screens/about_screen.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';
import 'package:sugar_ai/services/health_api_service.dart';
import 'package:sugar_ai/models/alert_item.dart';
import 'package:sugar_ai/models/irrigation_alert_engine.dart';
import 'package:sugar_ai/models/pest_info.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/utils/number_localizer.dart';
import 'package:sugar_ai/providers/locale_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _HomeDashboard(), // New Dashboard Tab
    const HealthDashboardScreen(), // Insights
    const AskAiScreen(), // Ask to AI
    const WeatherForecastScreen(), // Weather Forecast
    const DiseaseScannerScreen(), // Image Help moved to Profile position
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.white,
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppTheme.forestGreen,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: AppLocalizations.of(context)?.home ?? 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: AppLocalizations.of(context)?.insights ?? 'Insights',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: AppLocalizations.of(context)?.askToAI ?? 'Ask to AI',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.cloud_outlined),
              activeIcon: Icon(Icons.cloud),
              label: AppLocalizations.of(context)?.forecastTab ?? 'Forecast',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt_outlined),
              activeIcon: Icon(Icons.camera_alt),
              label: AppLocalizations.of(context)?.imageHelp ?? 'Image Help',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeDashboard extends StatefulWidget {
  const _HomeDashboard();

  @override
  State<_HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<_HomeDashboard> {
  final LocalFieldStorageService _storageService = LocalFieldStorageService();
  final HealthApiService _apiService = HealthApiService();

  List<FieldBoundary> _savedFields = [];

  bool _isFetchingAlerts = false;
  Map<String, dynamic>? _currentWeather;
  Map<String, dynamic>? _healthData;
  Map<String, dynamic>? _soilData;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields() async {
    final fields = await _storageService.getAllFields();
    setState(() {
      _savedFields = fields;
    });

    if (_savedFields.isNotEmpty) {
      _fetchFieldAlerts(_savedFields.first);
    }
  }

  double _parseDouble(String value) {
    if (value.toLowerCase() == "n/a") return 0.0;
    try {
      final cleanVal = value.replaceAll(RegExp(r'[^0-9.]'), '');
      return double.tryParse(cleanVal) ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  Future<void> _fetchFieldAlerts(FieldBoundary field) async {
    setState(() {
      _isFetchingAlerts = true;
      _currentWeather = null;
      _healthData = null;
      _soilData = null;
    });

    double sumLat = 0;
    double sumLon = 0;
    for (var point in field.points) {
      sumLat += point.latitude;
      sumLon += point.longitude;
    }
    final centerLat = sumLat / field.points.length;
    final centerLon = sumLon / field.points.length;

    try {
      // Parallel API fetches
      final responses = await Future.wait([
        _apiService
            .getCurrentWeather(centerLat, centerLon)
            .catchError((_) => <String, dynamic>{}),
        _apiService
            .analyzeHealth(field.points)
            .catchError((_) => <String, dynamic>{}),
        _apiService
            .getSoilMoisture(centerLat, centerLon)
            .catchError((_) => <String, dynamic>{}),
      ]);

      final weatherData = responses[0];
      final healthData = responses[1];
      final soilData = responses[2];

      if (mounted) {
        setState(() {
          _currentWeather = weatherData;
          _healthData = healthData;
          _soilData = soilData;
        });
      }
    } catch (e) {
      print("Error fetching home screen alerts: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingAlerts = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    AlertItem? criticalDiseaseAlert;
    IrrigationAlert? criticalIrrigationAlert;

    if (_currentWeather != null && _healthData != null && _soilData != null) {
      final tempRaw = _currentWeather!['temperature'] ?? "0";
      final humRaw = _currentWeather!['humidity'] ?? "0";
      final cloudRaw = _currentWeather!['cloud_cover'] ?? "0";
      final rainRaw = _currentWeather!['rainfall'] ?? "0";
      final ndviRaw = _healthData!['mean_ndvi']?.toString() ?? "0.5";
      final status = _healthData!['status'] ?? "Healthy";

      final diseaseAlerts = AlertEngine.generateAlerts(
        loc: AppLocalizations.of(context)!,
        temperature: _parseDouble(tempRaw.toString()),
        humidity: _parseDouble(humRaw.toString()),
        rainfall: _parseDouble(rainRaw.toString()),
        ndvi: _parseDouble(ndviRaw.toString()),
        cloudCover: _parseDouble(cloudRaw.toString()),
        ndviStatus: status.toString(),
      );

      for (var alert in diseaseAlerts) {
        if (alert.level == AlertLevel.critical) {
          criticalDiseaseAlert = alert;
          break;
        }
      }

      double? rootMoisture;
      if (_soilData!.isNotEmpty && _soilData!['soil_moisture'] != null) {
        final rawMoist = _soilData!['soil_moisture']['soil_moisture_root_zone'];
        if (rawMoist != null)
          rootMoisture = double.tryParse(rawMoist.toString());
      }

      final irrigationAlert = IrrigationAlertEngine.generateIrrigationAlert(
        loc: AppLocalizations.of(context)!,
        soilMoistureRootZone: rootMoisture,
        temperature: _parseDouble(tempRaw.toString()),
        rainfall: _parseDouble(rainRaw.toString()),
        ndvi: _parseDouble(ndviRaw.toString()),
      );

      if (irrigationAlert.level == AlertLevel.critical) {
        criticalIrrigationAlert = irrigationAlert;
      }
    }

    return Column(
      children: [
        // Green Header
        Container(
          padding: EdgeInsets.fromLTRB(
            25,
            MediaQuery.of(context).padding.top + 20,
            25,
            40,
          ),
          decoration: const BoxDecoration(
            color: AppTheme.forestGreen,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "CaneIQ",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Expert Advice in Your Pocket",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.info_outline,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AboutScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      Consumer(
                        builder: (context, ref, child) {
                          final currentLocale = ref.watch(localeProvider);
                          final label =
                              currentLocale.languageCode == 'mr'
                                  ? "मराठी"
                                  : currentLocale.languageCode == 'hi'
                                  ? "हिंदी"
                                  : "ENGLISH";

                          return PopupMenuButton<Locale>(
                            onSelected: (Locale locale) {
                              ref
                                  .read(localeProvider.notifier)
                                  .setLocale(locale);
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.white),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    label,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                            itemBuilder:
                                (BuildContext context) =>
                                    <PopupMenuEntry<Locale>>[
                                      const PopupMenuItem<Locale>(
                                        value: Locale('en'),
                                        child: Text('English'),
                                      ),
                                      const PopupMenuItem<Locale>(
                                        value: Locale('hi'),
                                        child: Text('हिंदी (Hindi)'),
                                      ),
                                      const PopupMenuItem<Locale>(
                                        value: Locale('mr'),
                                        child: Text('मराठी (Marathi)'),
                                      ),
                                    ],
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        // Content Body
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Farm Overview Section (New)
                      _buildFarmOverviewCard(),
                      const SizedBox(height: 20),

                      // Weather Card (Extended)
                      SizedBox(
                        width: double.infinity,
                        child: _buildCurrentWeatherCard(),
                      ),
                      const SizedBox(height: 25),

                      // My Fields Section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppLocalizations.of(context)?.myFields ??
                                      "My Fields",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => const GisMapScreen(),
                                      ),
                                    );
                                    // Reload fields in case one was added
                                    _loadFields();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.forestGreen,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "+ ${AppLocalizations.of(context)?.addNewField ?? 'Add New Field'}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Dynamic Fields List
                            Builder(
                              builder: (context) {
                                final List<Widget> fieldWidgets = [];

                                // 1. Add Latest Real Field (if exists)
                                if (_savedFields.isNotEmpty) {
                                  final latestField = _savedFields.first;

                                  String healthText =
                                      AppLocalizations.of(context)?.pending ??
                                      "Pending...";
                                  Color healthColor = Colors.blueGrey;
                                  String scanText =
                                      AppLocalizations.of(context)?.justNow ??
                                      "Just Now";

                                  if (_healthData != null) {
                                    final ndvi =
                                        double.tryParse(
                                          _healthData!['mean_ndvi']
                                                  ?.toString() ??
                                              "0.0",
                                        ) ??
                                        0.0;
                                    final int healthPercent = (ndvi * 100)
                                        .round()
                                        .clamp(0, 100);
                                    final String localizedGood =
                                        AppLocalizations.of(context)?.good ??
                                        'Good';
                                    final String localizedNumber =
                                        NumberLocalizer.localize(
                                          healthPercent.toString(),
                                          Localizations.localeOf(context),
                                        );

                                    healthText =
                                        "$localizedGood ($localizedNumber%)";
                                    healthColor =
                                        healthPercent >= 60
                                            ? AppTheme.forestGreen
                                            : Colors.orange;

                                    if (_healthData!['observation_date'] !=
                                        null) {
                                      final obsDate = DateTime.tryParse(
                                        _healthData!['observation_date']
                                            .toString(),
                                      );
                                      if (obsDate != null) {
                                        final diff =
                                            DateTime.now()
                                                .difference(obsDate)
                                                .inDays;
                                        if (diff == 0) {
                                          scanText =
                                              AppLocalizations.of(
                                                context,
                                              )?.today ??
                                              "Today";
                                        } else {
                                          final lang =
                                              Localizations.localeOf(
                                                context,
                                              ).languageCode;
                                          final locDiff =
                                              NumberLocalizer.localize(
                                                diff.toString(),
                                                Localizations.localeOf(context),
                                              );
                                          if (lang == 'mr') {
                                            scanText = "$locDiff दिवसांपूर्वी";
                                          } else if (lang == 'hi') {
                                            scanText = "$locDiff दिन पहले";
                                          } else {
                                            scanText = "$diff days ago";
                                          }
                                        }
                                      }
                                    }
                                  }

                                  fieldWidgets.add(
                                    InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) =>
                                                    HealthDashboardScreen(
                                                      field: latestField,
                                                    ),
                                          ),
                                        );
                                      },
                                      child: _buildFieldItem(
                                        context,
                                        latestField.name,
                                        healthText,
                                        healthColor,
                                        scanText,
                                      ),
                                    ),
                                  );
                                }

                                // 2. Add exactly 1 Dummy Field Only
                                fieldWidgets.add(
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  const HealthDashboardScreen(),
                                        ),
                                      );
                                    },
                                    child: _buildFieldItem(
                                      context,
                                      AppLocalizations.of(context)?.demoField ??
                                          "Demo Field: Ritesh's Farm",
                                      "${AppLocalizations.of(context)?.good ?? 'Good'} (${NumberLocalizer.localize('85', Localizations.localeOf(context))}%)",
                                      AppTheme.forestGreen,
                                      AppLocalizations.of(context)?.today ??
                                          "Today",
                                    ),
                                  ),
                                );

                                return ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: fieldWidgets.length,
                                  separatorBuilder:
                                      (context, index) =>
                                          const Divider(height: 30),
                                  itemBuilder:
                                      (context, index) => fieldWidgets[index],
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Latest Alerts Section
                      Text(
                        AppLocalizations.of(context)?.latestAlerts ??
                            "Latest Alerts:",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 15),

                      if (_isFetchingAlerts)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(
                              color: AppTheme.forestGreen,
                            ),
                          ),
                        )
                      else if (criticalDiseaseAlert == null &&
                          criticalIrrigationAlert == null)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                color: Colors.green.shade700,
                                size: 30,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(
                                        context,
                                      )?.noCriticalAlerts ??
                                      "No Critical Alerts right now! Your fields are looking good.",
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        if (criticalDiseaseAlert != null) ...[
                          _buildAlertCard(
                            context,
                            icon: Icons.warning_amber_rounded,
                            text:
                                "${AppLocalizations.of(context)?.urgent ?? 'URGENT'}: ${criticalDiseaseAlert.title}",
                            color: const Color(0xFFFF5252), // Red
                            title: criticalDiseaseAlert.title,
                            description: criticalDiseaseAlert.description,
                            severity:
                                AppLocalizations.of(context)?.critical ??
                                "Critical",
                            timestamp:
                                AppLocalizations.of(context)?.justNow ??
                                "Just Now",
                          ),
                          const SizedBox(height: 15),
                        ],
                        if (criticalIrrigationAlert != null) ...[
                          _buildAlertCard(
                            context,
                            icon: Icons.water_drop,
                            text:
                                "${AppLocalizations.of(context)?.urgent ?? 'URGENT'}: ${criticalIrrigationAlert.title}",
                            color: const Color(0xFFFF5252), // Red
                            title: criticalIrrigationAlert.title,
                            description: criticalIrrigationAlert.description,
                            severity:
                                AppLocalizations.of(context)?.critical ??
                                "Critical",
                            timestamp:
                                AppLocalizations.of(context)?.justNow ??
                                "Just Now",
                          ),
                          const SizedBox(height: 15),
                        ],
                      ],

                      const SizedBox(height: 25),

                      // Pest Information Section
                      _buildPestInformationSection(context),

                      const SizedBox(height: 25),

                      // Quick Actions Section
                      Text(
                        AppLocalizations.of(context)?.quickActions ??
                            "Quick Actions",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 15),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildQuickActionBtn(
                              Icons.eco_outlined,
                              AppLocalizations.of(context)?.scanLeaf ??
                                  "Scan Leaf",
                            ),
                            const SizedBox(width: 10),
                            _buildQuickActionBtn(
                              Icons.map_outlined,
                              AppLocalizations.of(context)?.viewNdviMap ??
                                  "View NDVI Map",
                            ),
                            const SizedBox(width: 10),
                            _buildQuickActionBtn(
                              Icons.water_drop_outlined,
                              AppLocalizations.of(context)?.checkIrrigation ??
                                  "Check Irrigation",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 80), // Bottom padding for nav bar
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldItem(
    BuildContext context,
    String title,
    String health,
    Color healthColor,
    String lastScan,
  ) {
    return Row(
      children: [
        Container(
          width: 70, // Slightly larger to match reference
          height: 70,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(15), // Softer corners
          ),
          child: const Icon(Icons.map, color: Colors.grey, size: 32),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14, // Better legibility
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    AppLocalizations.of(context)?.healthLabel ?? "Health: ",
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  Text(
                    health,
                    style: TextStyle(
                      fontSize: 13,
                      color: healthColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "${AppLocalizations.of(context)?.lastScanLabel ?? 'Last Scan: '}$lastScan",
              style: TextStyle(fontSize: 11, color: Colors.grey[400]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAlertCard(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
    required String title,
    required String description,
    required String severity,
    required String timestamp,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => AlertDetailsScreen(
                  title: title,
                  description: description,
                  severity: severity,
                  color: color,
                  icon: icon,
                  timestamp: timestamp,
                ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFarmOverviewCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: const AssetImage('assets/images/farm_overview.png'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.white.withOpacity(0.8),
            BlendMode.lighten,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.eco, color: AppTheme.leafGreen),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)?.farmOverview ?? "Farm Overview",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildOverviewItem(
                      Icons.pie_chart_outline,
                      NumberLocalizer.localize(
                        '2',
                        Localizations.localeOf(context),
                      ),
                      " ${AppLocalizations.of(context)?.total ?? 'Total'}",
                      Colors.black87,
                    ),
                    const SizedBox(height: 10),
                    _buildOverviewItem(
                      Icons.analytics_outlined,
                      AppLocalizations.of(context)?.highRisk ?? "High Risk",
                      " ...",
                      Colors.black87,
                      showValueFirst: false,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _buildOverviewItem(
                      Icons.eco,
                      NumberLocalizer.localize(
                        '1',
                        Localizations.localeOf(context),
                      ),
                      " ${AppLocalizations.of(context)?.healthy ?? 'Healthy'}",
                      AppTheme.forestGreen,
                    ),
                    const SizedBox(height: 10),
                    _buildOverviewItem(
                      Icons.warning_amber_rounded,
                      NumberLocalizer.localize(
                        '1',
                        Localizations.localeOf(context),
                      ),
                      " ${AppLocalizations.of(context)?.highRisk ?? 'High Risk'}",
                      Colors.red,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewItem(
    IconData icon,
    String value,
    String label,
    Color color, {
    bool showValueFirst = true,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        if (showValueFirst) ...[
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 13,
            ),
          ),
          Text(label, style: TextStyle(color: color, fontSize: 13)),
        ] else ...[
          Text(value, style: TextStyle(color: color, fontSize: 13)),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCurrentWeatherCard() {
    IconData weatherIcon = Icons.cloud;
    Color iconColor = Colors.lightBlue;

    if (_currentWeather != null) {
      final cloudCoverStr = _currentWeather!['cloud_cover']?.toString() ?? "0";
      final cloudCover =
          double.tryParse(cloudCoverStr.replaceAll(RegExp(r'[^0-9.]'), '')) ??
          0.0;
      final hour = DateTime.now().hour;
      final isNight = hour < 6 || hour >= 18;

      if (cloudCover >= 75) {
        weatherIcon = Icons.cloud;
        iconColor = Colors.grey;
      } else if (cloudCover >= 25) {
        weatherIcon = isNight ? Icons.nights_stay : Icons.wb_cloudy;
        iconColor = isNight ? Colors.indigo : Colors.lightBlue;
      } else {
        weatherIcon = isNight ? Icons.nightlight_round : Icons.wb_sunny;
        iconColor = isNight ? Colors.amber : Colors.orange;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child:
          _isFetchingAlerts
              ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              )
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.wb_sunny_outlined,
                        color: Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(context)?.currentWeather ??
                            "Current Weather",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currentWeather != null &&
                                _currentWeather!['temperature'] != null
                            ? NumberLocalizer.localize(
                              "${_currentWeather!['temperature'].toString().replaceAll(RegExp(r'[^0-9.-]'), '')}°C",
                              Localizations.localeOf(context),
                            )
                            : "--°C",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(weatherIcon, color: iconColor, size: 30),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentWeather != null &&
                            _currentWeather!['humidity'] != null
                        ? "${AppLocalizations.of(context)?.humidity ?? 'Humidity'} ${NumberLocalizer.localize(_currentWeather!['humidity'].toString().replaceAll(RegExp(r'[^0-9.]'), ''), Localizations.localeOf(context))}%"
                        : "${AppLocalizations.of(context)?.humidity ?? 'Humidity'} --%",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "${AppLocalizations.of(context)?.wind ?? 'Wind'} ${NumberLocalizer.localize('18', Localizations.localeOf(context))} km/h SE", // Placeholder for wind, API only has temp/humidity/cloud/rain
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.arrow_forward_outlined,
                        color: Colors.blue,
                        size: 14,
                      ),
                      Text(
                        _currentWeather != null &&
                                _currentWeather!['cloud_cover'] != null
                            ? " ${AppLocalizations.of(context)?.cloud ?? 'CLOUD'}: ${NumberLocalizer.localize(_currentWeather!['cloud_cover'].toString().replaceAll(RegExp(r'[^0-9.]'), ''), Localizations.localeOf(context))}%"
                            : " --%",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
    );
  }

  Widget _buildQuickActionBtn(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.forestGreen, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPestInformationSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)?.pestInformation ?? "Pest Information",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: availablePests.length,
            itemBuilder: (context, index) {
              final pest = availablePests[index];
              return GestureDetector(
                onTap: () => _showPestInfoSheet(context, pest),
                child: Container(
                  width: 120,
                  margin: EdgeInsets.only(
                    right: index == availablePests.length - 1 ? 0 : 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(15),
                          ),
                          child: Image.asset(
                            pest.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) => const Icon(
                                  Icons.bug_report,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          pest.getLocalizedName(AppLocalizations.of(context)!),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showPestInfoSheet(BuildContext context, PestInfo pest) {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            children: [
              // Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              // Header Image
              SizedBox(
                height: 200,
                width: double.infinity,
                child: Image.asset(
                  pest.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder:
                      (context, error, stackTrace) => const Icon(
                        Icons.bug_report,
                        size: 80,
                        color: Colors.grey,
                      ),
                ),
              ),
              const SizedBox(height: 10),
              // Title
              Text(
                pest.getLocalizedName(loc),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.forestGreen,
                ),
                textAlign: TextAlign.center,
              ),
              const Divider(height: 30),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildPestInfoRow(
                        Icons.access_time_filled,
                        loc.whenOccurs ?? "When Occurs:",
                        pest.getLocalizedOccur(loc),
                      ),
                      const SizedBox(height: 20),
                      _buildPestInfoRow(
                        Icons.medical_services_rounded,
                        loc.treatment ?? "Treatment:",
                        pest.getLocalizedTreatment(loc),
                      ),
                      const SizedBox(height: 20),
                      _buildPestInfoRow(
                        Icons.shield_rounded,
                        loc.precaution ?? "How to avoid:",
                        pest.getLocalizedAvoid(loc),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPestInfoRow(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.forestGreen, size: 24),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade800,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
