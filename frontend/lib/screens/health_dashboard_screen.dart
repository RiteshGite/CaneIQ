import 'package:flutter/services.dart' show PlatformException;
import '../services/earth_engine.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'gis_map_screen.dart';
import 'field_selector.dart';
import 'package:flutter/material.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';
import 'package:sugar_ai/services/health_api_service.dart';
import 'package:flutter_map/flutter_map.dart'
    show
        FlutterMap,
        MapOptions,
        TileLayer,
        PolygonLayer,
        Polygon,
        InteractionOptions,
        InteractiveFlag;
import 'package:sugar_ai/models/alert_item.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/utils/number_localizer.dart';

class HealthDashboardScreen extends StatefulWidget {
  final FieldBoundary? field;
  const HealthDashboardScreen({super.key, this.field});

  @override
  State<HealthDashboardScreen> createState() => _HealthDashboardScreenState();
}

class _HealthDashboardScreenState extends State<HealthDashboardScreen> {
  final HealthApiService _apiService = HealthApiService();
  final LocalFieldStorageService _storageService = LocalFieldStorageService();

  FieldBoundary? _currentField;
  List<FieldBoundary> _fields = [];
  int _request = 0;
  bool _weatherLoading = false;
  bool _isLoading = true;
  String _errorMessage = "";

  // Data from API
  Map<String, dynamic>? _weatherData;
  Map<String, dynamic>? _healthData;
  Map<String, dynamic>? _forecastData;

  @override
  void initState() {
    super.initState();
    _initData(select: widget.field?.id);
  }

  Future<void> _initData({String? select}) async {
    if (!mounted) return;
    final request = ++_request;
    setState(() {
      _isLoading = true;
      _analysisError = null;
      _analyzing = false;
      _errorMessage = '';
      _weatherData = _healthData = _forecastData = null;
    });
    try {
      final fields = await _storageService.dashboardFields(select: select);
      final project = kReleaseMode ? await EarthEngine.project() : null;
      if (!mounted || request != _request) return;
      _project = project;
      _fields = fields;
      _currentField = fields.firstOrNull;
      final field = _currentField;
      if (field == null) return;
      if (project != null) {
        _healthData = _storageService.lastAnalysis(project, field.id);
        final pending = _storageService.pendingAnalysis(project, field.id);
        if (pending != null) _showAnalysis(pending, request);
      }
      setState(() {
        _isLoading = false;
        _weatherLoading = true;
      });
      final center = field.center;
      Future<void> load(
        Future<Map<String, dynamic>> call,
        void Function(Map<String, dynamic>) apply,
      ) async {
        try {
          final data = await call;
          if (mounted && request == _request) setState(() => apply(data));
        } catch (error) {
          debugPrint('Field data unavailable: $error');
        }
      }

      await Future.wait([
        load(
          _apiService.getCurrentWeather(center.latitude, center.longitude),
          (data) => _weatherData = data,
        ),
        if (!kReleaseMode)
          load(
            _apiService.analyzeHealth(field.points),
            (data) => _healthData = data,
          ),
        load(
          _apiService.getWeatherForecast(center.latitude, center.longitude),
          (data) => _forecastData = data,
        ),
      ]);
    } catch (error) {
      if (request == _request) _errorMessage = error.toString();
    } finally {
      if (mounted && request == _request) {
        setState(() {
          _isLoading = false;
          _weatherLoading = false;
        });
      }
    }
  }

  bool _analyzing = false;
  String? _project;
  String? _analysisError;

  Future<void> _configure() async {
    var input = _project ?? '';
    final key = GlobalKey<FormState>();
    final selected = await showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Earth Engine settings'),
            content: SingleChildScrollView(
              child: Form(
                key: key,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Analysis sends the field boundary to Google and uses your project quota. This phone saves the project ID and each field’s last result. Changing or forgetting the project clears those results.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: input,
                      onChanged: (text) => input = text,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(
                        labelText: 'Cloud project ID',
                        hintText: 'my-farm-project',
                      ),
                      validator:
                          (s) =>
                              EarthEngine.projectPattern.hasMatch(
                                    s?.trim() ?? '',
                                  )
                                  ? null
                                  : 'Enter your project ID, not a key.',
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Manage access in your Google Account under Third-party connections.',
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              if (_project != null)
                TextButton(
                  onPressed: () => Navigator.pop(ctx, ''),
                  child: const Text('Forget project'),
                ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  if (key.currentState!.validate())
                    Navigator.pop(ctx, input.trim());
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
    if (selected == null || !mounted) return;
    final id = selected.isEmpty ? null : selected;
    if (id == _project) return;
    await EarthEngine.save(id);
    await _storageService.clearAnalyses();
    if (mounted)
      setState(() {
        _project = id;
        _healthData = null;
        _analysisError = null;
      });
  }

  Future<void> _analyze({bool chooseAccount = false}) async {
    final project = _project;
    if (project == null || _analyzing) return;
    final field = _currentField!;
    final operation = _storageService.analyze(
      project,
      field.id,
      () => EarthEngine.analyze(
        project,
        field.points,
        chooseAccount: chooseAccount,
      ),
    );
    await _showAnalysis(operation, _request);
  }

  Future<void> _showAnalysis(
    Future<Map<String, dynamic>> operation,
    int request,
  ) async {
    setState(() {
      _analyzing = true;
      _analysisError = null;
    });
    String? failure;
    try {
      final data = await operation;
      if (mounted && request == _request) setState(() => _healthData = data);
    } on PlatformException catch (e) {
      failure = EarthEngine.authorizationMessage(e);
    } on FormatException catch (e) {
      failure = e.message;
    } catch (_) {
      failure =
          'Could not reach Earth Engine. Check your connection and retry.';
    } finally {
      if (mounted && request == _request) {
        setState(() {
          _analyzing = false;
          _analysisError = failure;
        });
      }
    }
  }

  Widget _earthControls() {
    final ndvi = _healthData?['mean_ndvi'] as num?;
    final loc = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _analyzing ? null : _configure,
          icon: const Icon(Icons.settings_outlined),
          label: Text(_project ?? 'Set up Earth Engine'),
        ),
        if (_project != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _analyzing ? null : _analyze,
                icon: Icon(ndvi == null ? Icons.satellite_alt : Icons.refresh),
                label: Text(
                  _analyzing
                      ? 'Analyzing…'
                      : ndvi == null
                      ? 'Analyze with Google'
                      : loc.refreshAnalysis,
                ),
              ),
              IconButton(
                tooltip: loc.switchAccount,
                onPressed:
                    _analyzing ? null : () => _analyze(chooseAccount: true),
                icon: const Icon(Icons.switch_account_outlined),
              ),
            ],
          ),
        if (_analysisError != null)
          Text(
            _analysisError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (ndvi != null) ...[
          const SizedBox(height: 10),
          Text(
            'Mean NDVI ${ndvi.toStringAsFixed(3)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            "${loc.savedObservation} · ${_healthData!['observation_date'] ?? '—'}",
          ),
          const Text(
            'Sentinel-2 field average. The color covers the whole boundary. Values below 0.4 are flagged for inspection.',
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  double _parseDouble(String rawValue) {
    if (rawValue == "N/A" || rawValue == "--" || rawValue.isEmpty) return 0.0;
    // Strip all non-numeric characters EXCEPT decimals and minus signs
    final stripped = rawValue.replaceAll(RegExp(r'[^0-9.-]'), '');
    return double.tryParse(stripped) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          Navigator.canPop(context)
              ? AppBar(
                backgroundColor: AppTheme.backgroundLight,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              )
              : null,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.backgroundLight, Colors.white],
          ),
        ),
        child: SafeArea(
          child:
              _isLoading
                  ? const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.forestGreen,
                    ),
                  )
                  : _errorMessage.isNotEmpty
                  ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        "Error: $_errorMessage",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  )
                  : _currentField == null
                  ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.map_outlined,
                          color: AppTheme.forestGreen,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(AppLocalizations.of(context)!.noFieldAvailable),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text(
                            AppLocalizations.of(context)!.addNewField,
                          ),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const GisMapScreen(),
                              ),
                            );
                            if (mounted) await _initData();
                          },
                        ),
                      ],
                    ),
                  )
                  : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      10,
                      20,
                      100,
                    ), // Bottom padding for nav bar
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FieldSelector(
                          fields: _fields,
                          onSelected: (id) => _initData(select: id),
                        ),
                        const SizedBox(height: 20),

                        if (_weatherLoading)
                          const LinearProgressIndicator()
                        else if (_weatherData == null ||
                            (!kReleaseMode && _healthData == null) ||
                            _forecastData == null)
                          TextButton.icon(
                            onPressed: _analyzing ? null : _initData,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Some data unavailable. Retry'),
                          ),
                        // 1. Weather Card
                        if (_weatherData != null) _buildWeatherCard(),
                        const Text(
                          "Weather data by Open-Meteo",
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 20),

                        // 2. Field Stress Heatmap
                        Text(
                          kReleaseMode
                              ? 'Satellite insights'
                              : AppLocalizations.of(context)?.fieldStressMap ??
                                  "Field Stress Map",
                          style: AppTheme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        if (kReleaseMode) _earthControls(),
                        _buildHeatmapPreview(),
                        const SizedBox(height: 30),

                        // 4. Current Dynamic Conditions Alert
                        Text(
                          AppLocalizations.of(context)?.latestAlerts ??
                              "Latest Alerts",
                          style: AppTheme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 15),
                        if (_forecastData != null)
                          _buildCurrentConditionAlert(),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    String temp = _weatherData?['temperature']?.toString() ?? "--";
    String humidity = _weatherData?['humidity']?.toString() ?? "--";
    String wind = _weatherData?['wind_speed']?.toString() ?? "--";
    String cloud = _weatherData?['cloud_cover']?.toString() ?? "--";
    String soilMoisture = _weatherData?['soil_moisture']?.toString() ?? "--";

    // Clean up N/A responses if they are explicitly returned by the API
    if (soilMoisture == "N/A") soilMoisture = "--";
    if (temp == "N/A") temp = "--";
    if (humidity == "N/A") humidity = "--";
    if (wind == "N/A") wind = "--";
    if (cloud == "N/A") cloud = "--";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glassDecoration(
        color: AppTheme.leafGreen,
        opacity: 0.1,
        start: 0.2,
        end: 0.05,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)?.currentWeather ??
                        "Current Weather",
                    style: AppTheme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    NumberLocalizer.localize(
                      temp,
                      Localizations.localeOf(context),
                    ),
                    style: AppTheme.textTheme.displayLarge,
                  ),
                ],
              ),
              const Icon(
                Icons.wb_cloudy_rounded,
                size: 48,
                color: Colors.blueGrey,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWeatherInfo(
                Icons.water_drop,
                NumberLocalizer.localize(
                  humidity,
                  Localizations.localeOf(context),
                ),
                AppLocalizations.of(context)?.humidity ?? "Humidity",
              ),
              _buildWeatherInfo(
                Icons.air,
                NumberLocalizer.localize(wind, Localizations.localeOf(context)),
                AppLocalizations.of(context)?.wind ?? "Wind",
              ),
              if (cloud != "N/A")
                _buildWeatherInfo(
                  Icons.cloud,
                  NumberLocalizer.localize(
                    cloud,
                    Localizations.localeOf(context),
                  ),
                  AppLocalizations.of(context)?.cloud ?? "Cloud",
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherInfo(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.forestGreen),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildHeatmapPreview() {
    final status =
        kReleaseMode && _healthData == null
            ? 'Field boundary'
            : _healthData?['status'] as String? ??
                AppLocalizations.of(context)?.pendingAnalysis ??
                "Pending Analysis";
    final isStressed =
        status.toLowerCase().contains("stress") ||
        status.toLowerCase().contains("unhealthy") ||
        status.toLowerCase().contains("fungal");
    final borderColor =
        _healthData?['mean_ndvi'] == null
            ? Colors.grey
            : isStressed
            ? Colors.red
            : Colors.green;
    final overlayColor = borderColor.withValues(alpha: 0.4);
    final center = _currentField!.center;

    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            FlutterMap(
              key: ValueKey(_currentField!.id),
              options: MapOptions(
                initialCenter: center,
                initialZoom: 17,
                maxZoom: 20,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.example.sugar_ai',
                  maxNativeZoom: 19,
                ),
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: _currentField!.points,
                      color: overlayColor,
                      borderColor: borderColor,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${AppLocalizations.of(context)?.statusLabel ?? 'Status:'} $status",
                  style: TextStyle(
                    color:
                        _healthData == null
                            ? Colors.white
                            : isStressed
                            ? Colors.redAccent
                            : Colors.lightGreenAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentConditionAlert() {
    double temp = 0;
    double hum = 0;

    if (_forecastData != null) {
      try {
        final daily = _forecastData!['daily'];
        final maxTemps = daily['temperature_2m_max'] as List;
        final humidities = daily['relative_humidity_2m_mean'] as List;
        if (maxTemps.isNotEmpty && humidities.isNotEmpty) {
          temp = double.tryParse(maxTemps[0].toString()) ?? 0;
          hum = double.tryParse(humidities[0].toString()) ?? 0;
        }
      } catch (e) {
        String tempRaw = _weatherData?['temperature']?.toString() ?? "0";
        String humRaw = _weatherData?['humidity']?.toString() ?? "0";
        temp = _parseDouble(tempRaw);
        hum = _parseDouble(humRaw);
      }
    } else {
      String tempRaw = _weatherData?['temperature']?.toString() ?? "0";
      String humRaw = _weatherData?['humidity']?.toString() ?? "0";
      temp = _parseDouble(tempRaw);
      hum = _parseDouble(humRaw);
    }

    String diseaseKey = "Pokkah Boeng";
    String conditionKey = "condModWeather";

    if (temp > 32 && hum < 40) {
      diseaseKey = "Whip Smut";
      conditionKey = "condHighTemp";
    } else if (hum > 75) {
      diseaseKey = "Rust";
      conditionKey = "condHighHum";
    } else if (temp > 30 && hum >= 50) {
      diseaseKey = "Wilt";
      conditionKey = "condHighTempHum";
    } else if (temp > 25 && temp <= 30 && hum > 60) {
      diseaseKey = "Red Rot";
      conditionKey = "condModWeather";
    }

    final loc = AppLocalizations.of(context)!;
    String localizedDisease = diseaseKey;
    switch (diseaseKey) {
      case "Wilt":
        localizedDisease = loc.diseaseWilt;
        break;
      case "Whip Smut":
        localizedDisease = loc.diseaseWhipSmut;
        break;
      case "Rust":
        localizedDisease = loc.diseaseRust;
        break;
      case "Red Rot":
        localizedDisease = loc.diseaseRedRot;
        break;
      case "Pokkah Boeng":
        localizedDisease = loc.diseasePokkahBoeng;
        break;
    }

    String localizedCondition = "Moderate weather";
    switch (conditionKey) {
      case "condHighTemp":
        localizedCondition = loc.condHighTemp;
        break;
      case "condHighHum":
        localizedCondition = loc.condHighHum;
        break;
      case "condHighTempHum":
        localizedCondition = loc.condHighTempHum;
        break;
      case "condModWeather":
        localizedCondition = loc.condModWeather;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAlertCard(
          AlertItem(
            title: "${loc.riskLabel} $localizedDisease",
            description: loc.weatherConditionDescription(
              localizedCondition,
              localizedDisease,
            ),
            level: AlertLevel.warning,
          ),
        ),
        if (diseaseKey != "None")
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.forestGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.health_and_safety_outlined,
                        color: AppTheme.forestGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      loc.preventiveMeasures,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._getLocalizedPreventive(context, diseaseKey)
                    .map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, left: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6.0),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: AppTheme.forestGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                m.toString(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Divider(color: Colors.black12, height: 1),
                ),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.medical_services_outlined,
                        color: Colors.blue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      loc.curativeMeasures,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._getLocalizedManagement(context, diseaseKey)
                    .map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, left: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6.0),
                              child: Icon(
                                Icons.circle,
                                size: 6,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                m.toString(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildAlertCard(AlertItem alert) {
    // Determine visual style according to explicit AlertLevel model requirement
    IconData icon;
    Color color;

    switch (alert.level) {
      case AlertLevel.critical:
        icon = Icons.warning_rounded;
        color = const Color(0xFFFF5252); // Red
        break;
      case AlertLevel.warning:
        icon = Icons.error_outline_rounded;
        color = Colors.orange; // Orange
        break;
      case AlertLevel.info:
        icon = Icons.info_outline_rounded;
        color = const Color(0xFF4CAF50); // Green
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  alert.description,
                  style: const TextStyle(
                    color: Colors.white,
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getLocalizedManagement(
    BuildContext context,
    String diseaseKey,
  ) {
    final loc = AppLocalizations.of(context);
    String data = "";
    if (loc != null) {
      switch (diseaseKey) {
        case "Wilt":
        case "Red Rot":
          data = loc.mgmtWiltRedRot;
          break;
        case "Whip Smut":
          data = loc.mgmtWhipSmut;
          break;
        case "Rust":
          data = loc.mgmtRust;
          break;
        case "Pokkah Boeng":
          data = loc.mgmtPokkahBoeng;
          break;
      }
    }

    // Fallback internally
    if (data.isEmpty) {
      switch (diseaseKey) {
        case "Wilt":
        case "Red Rot":
          data =
              "Set treatment of Trichoderma and Paecilomyces (Phule Trichoderma+) @ 50 g|Soil application of Phule Trichoderma+ @ 20-25 kg/ha";
          break;
        case "Whip Smut":
          data =
              "Set treatment with hot vapour at 54°C for 2.5 hours|Set treatment with Carbendazim 50% WP @ 10 g per 10 kg seed|Spray Azoxystrobin 18.2% + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water";
          break;
        case "Rust":
          data =
              "Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Tebuconazole 38.39% w/w SC @ 10 ml per 10 litre water|Spray Azoxystrobin 18.2% w/w + Difenoconazole 11.4% w/w SC @ 10 ml per 10 litre water";
          break;
        case "Pokkah Boeng":
          data =
              "Spray Mancozeb 75% WG @ 30 g per 10 litre water|Spray Carbendazim 50% WP @ 10 g per 10 litre water";
          break;
        default:
          return [];
      }
    }
    return data.split('|');
  }

  List<String> _getLocalizedPreventive(
    BuildContext context,
    String diseaseKey,
  ) {
    final loc = AppLocalizations.of(context);
    String data = "";
    if (loc != null) {
      switch (diseaseKey) {
        case "Wilt":
        case "Red Rot":
          data = loc.prevWiltRedRot;
          break;
        case "Whip Smut":
          data = loc.prevWhipSmut;
          break;
        case "Rust":
          data = loc.prevRust;
          break;
        case "Pokkah Boeng":
          data = loc.prevPokkahBoeng;
          break;
      }
    }

    // Fallback internally
    if (data.isEmpty) {
      switch (diseaseKey) {
        case "Wilt":
        case "Red Rot":
          data =
              "Use healthy seed canes, ensure proper drainage, and practice crop rotation.";
          break;
        case "Whip Smut":
          data =
              "Plant resistant varieties, avoid ratooning, and remove infected plants early.";
          break;
        case "Rust":
          data =
              "Avoid excessive nitrogen, ensure wider spacing for aeration, and prevent waterlogging.";
          break;
        case "Pokkah Boeng":
          data =
              "Maintain field hygiene, ensure proper drainage, and avoid excessive urea.";
          break;
        default:
          return [];
      }
    }
    return data.split('|');
  }
}
