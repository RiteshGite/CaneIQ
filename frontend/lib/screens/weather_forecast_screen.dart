import '../services/farm_location.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/services/health_api_service.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';

class WeatherForecastScreen extends StatefulWidget {
  const WeatherForecastScreen({super.key});

  @override
  State<WeatherForecastScreen> createState() => _WeatherForecastScreenState();
}

class _WeatherForecastScreenState extends State<WeatherForecastScreen> {
  final HealthApiService _apiService = HealthApiService();
  final LocalFieldStorageService _storageService = LocalFieldStorageService();

  bool _isLoading = true;
  String? _fieldName;
  List<Map<String, dynamic>> _displayData = [];

  @override
  void initState() {
    super.initState();
    _fetchForecast();
  }

  Future<void> _fetchForecast() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final fields = await _storageService.dashboardFields();
      _fieldName = fields.firstOrNull?.name;
      final point = await weatherLocation(fields);
      final forecast = await _apiService.getWeatherForecast(
        point.latitude,
        point.longitude,
      );
      final daily = forecast['daily'];
      final times = daily['time'] as List;
      final maxTemps = daily['temperature_2m_max'] as List;
      final minTemps = daily['temperature_2m_min'] as List;
      final humidities = daily['relative_humidity_2m_mean'] as List;

      List<Map<String, dynamic>> compiledData = [];

      for (int i = 0; i < 4 && i < times.length; i++) {
        final num maxT = maxTemps[i] ?? 0;
        final num minT = minTemps[i] ?? 0;
        final num hum = humidities[i] ?? 0;

        String conditionTxt = "Moderate weather";
        String diseaseKey = "Pokkah Boeng";

        if (maxT > 32 && hum < 40) {
          diseaseKey = "Whip Smut";
          conditionTxt = "High day temp";
        } else if (hum > 75) {
          diseaseKey = "Rust";
          conditionTxt = "High humidity";
        } else if (maxT > 30 && hum >= 50) {
          diseaseKey = "Wilt";
          conditionTxt = "High day temp and low humidity";
        } else if (maxT > 25 && maxT <= 30 && hum > 60) {
          diseaseKey = "Red Rot";
          conditionTxt = "Moderate weather";
        }

        compiledData.add({
          "disease": diseaseKey,
          "date":
              DateTime.tryParse(times[i].toString()) ??
              DateTime.now().add(Duration(days: i)),
          "weather_triggers": {
            "temperature": "${minT.round()}-${maxT.round()}°C",
            "humidity": "${hum.round()}%",
            "condition": conditionTxt,
          },
        });
      }

      if (mounted) {
        setState(() {
          _displayData = compiledData;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching actual forecast: $e");
      final compiledData = <Map<String, dynamic>>[];
      if (mounted) {
        setState(() {
          _displayData = compiledData;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.forecastTitle),
            if (!_isLoading)
              Text(
                _fieldName ?? AppLocalizations.of(context)!.gpsSource,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppTheme.forestGreen,
                ),
              ),
          ],
        ),
      ),
      body: SafeArea(
        child:
            _isLoading
                ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.forestGreen),
                )
                : _displayData.isEmpty
                ? Center(
                  child: TextButton(
                    onPressed: _fetchForecast,
                    child: const Text(
                      'Forecast unavailable. Check GPS and internet, then retry.',
                    ),
                  ),
                )
                : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ).copyWith(bottom: 100),
                  itemCount: _displayData.length + 1, // 4 days forecast
                  itemBuilder: (context, index) {
                    if (index == _displayData.length)
                      return const Text(
                        "Weather data by Open-Meteo",
                        textAlign: TextAlign.center,
                      );
                    final data = _displayData[index];
                    final formattedDate = DateFormat(
                      'd MMMM',
                    ).format(data['date']);
                    return _buildForecastCard(formattedDate, data);
                  },
                ),
      ),
    );
  }

  Widget _buildForecastCard(String dateStr, Map<String, dynamic> data) {
    final disease = data['disease'] as String;
    final triggers = data['weather_triggers'] as Map<String, dynamic>;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        iconColor: AppTheme.forestGreen,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.forestGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.wb_sunny_outlined,
                color: AppTheme.forestGreen,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getLocalizedCondition(
                      context,
                      triggers['condition']?.toString() ?? '',
                    ),
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "${AppLocalizations.of(context)?.riskLabel ?? 'Risk:'} ${_getLocalizedDisease(context, disease)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)?.weatherConditionDescription(
                      _getLocalizedCondition(
                        context,
                        triggers['condition']?.toString() ?? '',
                      ),
                      _getLocalizedDisease(context, disease),
                    ) ??
                    "Due to ${triggers['condition']}, there is a high chance of ${_getLocalizedDisease(context, disease)}.",
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.red[800],
                ),
              ),
            ],
          ),
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  Icons.thermostat,
                  AppLocalizations.of(context)?.tempLabel ?? "Temp",
                  triggers['temperature'] ?? 'N/A',
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.water_drop_outlined,
                  AppLocalizations.of(context)?.humidityLabel ?? "Humidity",
                  triggers['humidity'] ?? 'N/A',
                ),
                const Divider(height: 30, color: Colors.orangeAccent),
                Row(
                  children: [
                    const Icon(
                      Icons.health_and_safety_outlined,
                      color: AppTheme.forestGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)?.preventiveMeasures ??
                          "Preventive Measures",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._getLocalizedManagement(context, disease)
                    .map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 4.0),
                              child: Icon(
                                Icons.circle,
                                size: 8,
                                color: AppTheme.forestGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                m.toString(),
                                style: const TextStyle(
                                  fontSize: 14,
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
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _getLocalizedDisease(BuildContext context, String diseaseKey) {
    final loc = AppLocalizations.of(context);
    if (loc == null) return diseaseKey;
    switch (diseaseKey) {
      case "Wilt":
        return loc.diseaseWilt;
      case "Whip Smut":
        return loc.diseaseWhipSmut;
      case "Rust":
        return loc.diseaseRust;
      case "Red Rot":
        return loc.diseaseRedRot;
      case "Pokkah Boeng":
        return loc.diseasePokkahBoeng;
      default:
        return diseaseKey;
    }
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

  String _getLocalizedCondition(BuildContext context, String rawCondition) {
    final loc = AppLocalizations.of(context);
    if (loc == null) return rawCondition;

    switch (rawCondition) {
      case "High day temp":
        return loc.condHighTemp;
      case "High humidity":
        return loc.condHighHum;
      case "High day temp and low humidity":
        return loc.condHighTempHum;
      case "Moderate weather":
        return loc.condModWeather;
      default:
        return rawCondition;
    }
  }
}
