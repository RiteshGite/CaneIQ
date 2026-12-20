import '../models/irrigation_status.dart';
import 'field_selector.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:latlong2/latlong.dart' show LatLng;
import '../services/farm_location.dart';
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
    if (!kReleaseMode) const AskAiScreen(), // Ask to AI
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
            if (!kReleaseMode)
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

  bool _weatherLoading = true;
  int _request = 0;
  String _weatherSource = '';

  final _irrigationKey = GlobalKey();
  final Map<String, num?> _readings = {};

  Future<void> _readField(FieldBoundary field, int request) async {
    num? value;
    try {
      final p = field.center;
      final data = await _apiService.getCurrentWeather(p.latitude, p.longitude);
      value = data['root_moisture'] as num?;
    } catch (_) {
      // One network failure must not hide the other fields.
    }
    if (mounted && request == _request) {
      setState(() => _readings[field.id] = value);
    }
  }

  Future<void> _deleteField(FieldBoundary field) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete field?'),
            content: Text(
              'Remove “${field.name}” and its boundary from this device? This cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _storageService.deleteField(field.id);
      await _loadFields();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update fields. Please retry.'),
          ),
        );
    }
  }

  Widget _irrigationCard() {
    final loc = AppLocalizations.of(context)!;
    return Container(
      key: _irrigationKey,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blueGrey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop, color: Colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  loc.irrigationStatus,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh weather and moisture',
                onPressed: () {
                  _apiService.clearCache();
                  _loadFields();
                },
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (_savedFields.isEmpty)
            const Text('Add a field to see its irrigation status.'),
          for (final field in _savedFields)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(field.name)),
                  const SizedBox(width: 8),
                  if (!_readings.containsKey(field.id))
                    const Text('Loading…')
                  else
                    Builder(
                      builder: (_) {
                        final value = _readings[field.id];
                        final (
                          label,
                          color,
                        ) = switch (IrrigationStatus.fromReading(value)) {
                          IrrigationStatus.critical => (
                            loc.critical,
                            Colors.red.shade800,
                          ),
                          IrrigationStatus.monitor => (
                            'Monitor',
                            Colors.orange.shade900,
                          ),
                          IrrigationStatus.adequate => (
                            loc.adequate,
                            AppTheme.forestGreen,
                          ),
                          IrrigationStatus.unavailable => (
                            'Unavailable',
                            Colors.blueGrey,
                          ),
                        };
                        return Flexible(
                          child: Text(
                            value != null &&
                                    IrrigationStatus.fromReading(value) !=
                                        IrrigationStatus.unavailable
                                ? '$label · ${(100 * value).toStringAsFixed(1)}%'
                                : label,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          if (_savedFields.isNotEmpty)
            const Text(
              'Estimated soil moisture at 7–28 cm (Open-Meteo). Check soil on site before watering.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
        ],
      ),
    );
  }

  Future<void> _loadFields({String? select}) async {
    if (!mounted) return;
    final request = ++_request;
    final fields = await _storageService.dashboardFields(select: select);
    if (!mounted || request != _request) return;
    setState(() {
      _savedFields = fields;
      _readings.clear();
      _weatherSource = '';
      _currentWeather = _healthData = _soilData = null;
      _weatherLoading = true;
      _isFetchingAlerts = fields.isNotEmpty && !kReleaseMode;
    });
    for (final field in fields.skip(1)) {
      _readField(field, request);
    }
    final location = await weatherLocation(
      fields,
    ).then<LatLng?>((p) => p, onError: (_) => null);
    if (location == null) {
      if (mounted && request == _request)
        setState(() {
          _weatherLoading = false;
          if (fields.isNotEmpty)
            _readings[fields.first.id] =
                _currentWeather?["root_moisture"] as num?;
        });
      return;
    }
    if (!mounted || request != _request) return;
    _weatherSource =
        fields.isEmpty
            ? 'Device GPS · ${location.latitude.toStringAsFixed(3)}, ${location.longitude.toStringAsFixed(3)}'
            : fields.first.name;
    final weather = _apiService.getCurrentWeather(
      location.latitude,
      location.longitude,
    );
    if (!kReleaseMode && fields.isNotEmpty)
      _fetchFieldAlerts(fields.first, request);
    try {
      final data = await weather;
      if (mounted && request == _request)
        setState(() => _currentWeather = data);
    } catch (_) {
      // The card offers retry when the service is unavailable.
    } finally {
      if (mounted && request == _request)
        setState(() {
          _weatherLoading = false;
          if (fields.isNotEmpty)
            _readings[fields.first.id] =
                _currentWeather?["root_moisture"] as num?;
        });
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

  Future<void> _fetchFieldAlerts(FieldBoundary field, int request) async {
    final center = field.center;
    final data = await Future.wait([
      _apiService
          .analyzeHealth(field.points)
          .catchError((_) => <String, dynamic>{}),
      _apiService
          .getSoilMoisture(center.latitude, center.longitude)
          .catchError((_) => <String, dynamic>{}),
    ]);
    if (!mounted || request != _request) return;
    setState(() {
      _healthData = data.first['mean_ndvi'] == null ? null : data.first;
      _soilData = data.last.isEmpty ? null : data.last;
      _isFetchingAlerts = false;
    });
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

                      _irrigationCard(), const SizedBox(height: 20),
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

                                if (_savedFields.isEmpty) {
                                  return const Text(
                                    'Add a field to see local weather and insights.',
                                  );
                                }
                                for (final field in _savedFields) {
                                  final data =
                                      field == _savedFields.first
                                          ? _healthData
                                          : null;
                                  fieldWidgets.add(
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: const Icon(
                                        Icons.map_outlined,
                                        color: AppTheme.forestGreen,
                                      ),
                                      title: Text(field.name),
                                      subtitle: Text(
                                        data == null
                                            ? 'View insights'
                                            : "${data['status']} · ${data['observation_date'] ?? ''}",
                                      ),
                                      trailing: IconButton(
                                        tooltip: 'Delete ${field.name}',
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: () => _deleteField(field),
                                      ),
                                      onTap:
                                          () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (_) => HealthDashboardScreen(
                                                    field: field,
                                                  ),
                                            ),
                                          ).then((_) => _loadFields()),
                                    ),
                                  );
                                }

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

                      if (kReleaseMode)
                        const Text(
                          'Review soil estimates above and check Forecast before watering.',
                        )
                      else if (_isFetchingAlerts)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(
                              color: AppTheme.forestGreen,
                            ),
                          ),
                        )
                      else if (_savedFields.isEmpty ||
                          _healthData == null ||
                          _currentWeather == null ||
                          _soilData == null)
                        Text(
                          _savedFields.isEmpty
                              ? 'No saved fields yet.'
                              : 'Waiting for field data. Open Insights to retry.',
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
                              kReleaseMode
                                  ? "Field insights"
                                  : AppLocalizations.of(context)?.viewNdviMap ??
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
          Text(
            '${AppLocalizations.of(context)!.myFields} · ${_savedFields.length}',
            style: AppTheme.textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          FieldSelector(
            fields: _savedFields,
            onSelected: (id) => _loadFields(select: id),
          ),
        ],
      ),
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
          _weatherLoading
              ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              )
              : _currentWeather == null
              ? Column(
                children: [
                  Text(
                    _savedFields.isEmpty
                        ? 'Weather unavailable. Check GPS and internet or add a field.'
                        : 'Weather unavailable. Check your connection.',
                  ),
                  TextButton(
                    onPressed: _loadFields,
                    child: Text(AppLocalizations.of(context)!.retryBtn),
                  ),
                ],
              )
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _weatherSource,
                    style: const TextStyle(
                      color: AppTheme.forestGreen,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.wb_sunny_outlined,
                        color: Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "${AppLocalizations.of(context)!.currentWeather} · Open-Meteo",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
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
                        "${AppLocalizations.of(context)?.wind ?? 'Wind'} ${_currentWeather?['wind_speed'] ?? '--'}",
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
    return InkWell(
      onTap: () {
        if (icon == Icons.water_drop_outlined) {
          final card = _irrigationKey.currentContext;
          if (card != null)
            Scrollable.ensureVisible(
              card,
              duration: const Duration(milliseconds: 300),
            );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) =>
                    icon == Icons.map_outlined
                        ? const HealthDashboardScreen()
                        : const DiseaseScannerScreen(),
          ),
        ).then((_) => _loadFields());
      },
      child: Container(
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
                        loc.whenOccurs,
                        pest.getLocalizedOccur(loc),
                      ),
                      const SizedBox(height: 20),
                      _buildPestInfoRow(
                        Icons.medical_services_rounded,
                        loc.treatment,
                        pest.getLocalizedTreatment(loc),
                      ),
                      const SizedBox(height: 20),
                      _buildPestInfoRow(
                        Icons.shield_rounded,
                        loc.precaution,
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
