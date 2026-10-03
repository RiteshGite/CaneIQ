import 'package:sugar_ai/l10n/app_localizations.dart';

enum AlertLevel { critical, warning, info }

class AlertItem {
  final String title;
  final String description;
  final AlertLevel level;

  AlertItem({
    required this.title,
    required this.description,
    required this.level,
  });
}

class AlertEngine {
  /// Generates agricultural alerts based on historical sugarcane data thresholds.
  /// Uses purely rule-based agronomic logic.
  static List<AlertItem> generateAlerts({
    required AppLocalizations loc,
    required double temperature, // Temp_Max
    required double humidity, // RH_I (Morning Relative Humidity)
    required double rainfall, // Rain
    required double ndvi, // NDVI Value
    required double cloudCover, // Cloud cover
    required String ndviStatus, // Status ("Healthy" / "Stressed")
  }) {
    List<AlertItem> alerts = [];

    // 1. Rust (Priority 1)
    if (temperature >= 20 && temperature <= 32 && humidity > 75 && rainfall > 0) {
      alerts.add(AlertItem(
        title: loc.alertRustTitle,
        description: loc.alertRustDesc,
        level: AlertLevel.critical,
      ));
    }
    // 2. Smut (Priority 2)
    if (temperature > 35 && humidity < 40 && rainfall == 0) {
      alerts.add(AlertItem(
        title: loc.alertSmutTitle,
        description: loc.alertSmutDesc,
        level: AlertLevel.warning,
      ));
    }
    // 3. Deficiencies (Priority 2)
    if ((rainfall > 5 && humidity > 80) || (rainfall == 0 && temperature > 38)) {
      alerts.add(AlertItem(
        title: loc.alertDeficiencyTitle,
        description: loc.alertDeficiencyDesc,
        level: AlertLevel.warning,
      ));
    }
    // 4. Mawa (Grassy Shoot) (Priority 3)
    if (temperature >= 26 && temperature <= 33 && humidity > 80 && cloudCover > 50) {
      alerts.add(AlertItem(
        title: loc.alertMawaTitle,
        description: loc.alertMawaDesc,
        level: AlertLevel.warning,
      ));
    }
    // 5. Pest infection (Mosaic + Early Rust) (Priority 4)
    if (temperature >= 25 && temperature <= 32 && humidity >= 60 && humidity <= 80) {
      alerts.add(AlertItem(
        title: loc.alertPestMosaicTitle,
        description: loc.alertPestMosaicDesc,
        level: AlertLevel.warning,
      ));
    }
    // 6. Borers (Stem/Shoot Borer) (Priority 1)
    if (temperature > 34 && humidity < 45 && rainfall == 0) {
      alerts.add(AlertItem(
        title: loc.alertBorersTitle,
        description: loc.alertBorersDesc,
        level: AlertLevel.critical,
      ));
    }
    // 7. Sugarcane Woolly Aphid (Priority 2)
    if (temperature >= 27 && temperature <= 33 && humidity > 80) {
      alerts.add(AlertItem(
        title: loc.alertWoollyAphidTitle,
        description: loc.alertWoollyAphidDesc,
        level: AlertLevel.warning,
      ));
    }
    // 8. Pyrilla (Planthopper) (Priority 3)
    if (temperature >= 26 && temperature <= 34 && humidity > 70) {
      alerts.add(AlertItem(
        title: loc.alertPyrillaTitle,
        description: loc.alertPyrillaDesc,
        level: AlertLevel.warning,
      ));
    }
    // 9. Termites (Priority 2)
    if (temperature > 35 && humidity < 60 && rainfall == 0) {
      alerts.add(AlertItem(
        title: loc.alertTermitesTitle,
        description: loc.alertTermitesDesc,
        level: AlertLevel.critical,
      ));
    }
    // 10. White Grub (Priority 3)
    if (temperature >= 30 && temperature <= 36 && humidity < 65 && rainfall < 2) {
      alerts.add(AlertItem(
        title: loc.alertWhiteGrubTitle,
        description: loc.alertWhiteGrubDesc,
        level: AlertLevel.warning,
      ));
    }

    // 11/12. Normal Activity Check
    if (alerts.isEmpty) {
      alerts.add(AlertItem(
        title: loc.alertNoIssuesTitle,
        description: loc.alertNoIssuesDesc,
        level: AlertLevel.info,
      ));
    }

    return alerts;
  }
}
