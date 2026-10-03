import 'package:sugar_ai/models/alert_item.dart'; // To reuse AlertLevel enum
import 'package:sugar_ai/l10n/app_localizations.dart';

class IrrigationAlert {
  final String title;
  final String description;
  final AlertLevel level;
  final bool isFallback;

  IrrigationAlert({
    required this.title,
    required this.description,
    required this.level,
    this.isFallback = false,
  });
}

class IrrigationAlertEngine {
  /// Generates irrigation alerts based on soil moisture and agronomic thresholds.
  /// Handles fallback to NDVI/Rainfall if soil moisture is null.
  static IrrigationAlert generateIrrigationAlert({
    required AppLocalizations loc,
    required double? soilMoistureRootZone,
    required double
    temperature, // default param needed for warning thresholds if soil moisture isn't null
    required double rainfall,
    required double ndvi,
  }) {
    // 1. PRIMARY LOGIC (If Soil Moisture Exists)
    if (soilMoistureRootZone != null) {
      // 🔴 CRITICAL – Immediate Irrigation Required
      if (soilMoistureRootZone < 0.20 && rainfall < 5 && ndvi < 0.4) {
        return IrrigationAlert(
          title: loc.irrigationCrit1Title,
          description: loc.irrigationCrit1Desc,
          level: AlertLevel.critical,
        );
      }

      // 🟠 WARNING – Schedule Irrigation Soon
      if (soilMoistureRootZone >= 0.20 &&
          soilMoistureRootZone <= 0.30 &&
          temperature > 32 &&
          rainfall < 5) {
        return IrrigationAlert(
          title: loc.irrigationWarn1Title,
          description: loc.irrigationWarn1Desc,
          level: AlertLevel.warning,
        );
      }

      // 🟢 SAFE – No Irrigation Needed
      if (soilMoistureRootZone > 0.30 || rainfall > 10) {
        return IrrigationAlert(
          title: loc.irrigationInfo1Title,
          description: loc.irrigationInfo1Desc,
          level: AlertLevel.info,
        );
      }

      // Default safe if it falls magically outside of bounds above, though technically impossible given > 0.30 rule.
      return IrrigationAlert(
        title: loc.irrigationInfo2Title,
        description: loc.irrigationInfo2Desc,
        level: AlertLevel.info,
      );
    }
    // 2. FALLBACK LOGIC (If Soil Moisture API returns Null / API failure)
    else {
      // 🔴 CRITICAL
      if (ndvi < 0.30) {
        return IrrigationAlert(
          title: loc.irrigationCrit2Title,
          description: loc.irrigationCrit2Desc,
          level: AlertLevel.critical,
          isFallback: true,
        );
      }

      // 🟠 WARNING
      if (ndvi < 0.35 && rainfall < 5) {
        return IrrigationAlert(
          title: loc.irrigationWarn2Title,
          description: loc.irrigationWarn2Desc,
          level: AlertLevel.warning,
          isFallback: true,
        );
      }

      // 🟢 INFO
      return IrrigationAlert(
        title: loc.irrigationInfo3Title,
        description: loc.irrigationInfo3Desc,
        level: AlertLevel.info,
        isFallback: true,
      );
    }
  }
}
