import 'package:flutter/material.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';

class TreatmentRecommendation {
  final String disease;
  final String description;
  final List<String> treatments;
  final Color severityColor;

  TreatmentRecommendation({
    required this.disease,
    required this.description,
    required this.treatments,
    required this.severityColor,
  });

  /// Factory method returning localized agronomic treatments based on classification strings.
  static TreatmentRecommendation getRecommendation(
    String predictedClass,
    AppLocalizations loc,
  ) {
    String normalized = predictedClass.toLowerCase().trim();

    if (normalized.contains('deficiencies')) {
      return TreatmentRecommendation(
        disease: loc.scanDiseaseDeficiencies,
        description: loc.scanDescDeficiencies,
        severityColor: Colors.orange,
        treatments: loc.scanTreatDeficiencies.split('|'),
      );
    } else if (normalized.contains('smut')) {
      return TreatmentRecommendation(
        disease: loc.scanDiseaseSmut,
        description: loc.scanDescSmut,
        severityColor: const Color(0xFFFF5252), // Red
        treatments: loc.scanTreatSmut.split('|'),
      );
    } else if (normalized.contains('mawa')) {
      return TreatmentRecommendation(
        disease: loc.scanDiseaseMawa,
        description: loc.scanDescMawa,
        severityColor: Colors.orange, // Warning
        treatments: loc.scanTreatMawa.split('|'),
      );
    } else if (normalized.contains('rust')) {
      return TreatmentRecommendation(
        disease: loc.scanDiseaseRust,
        description: loc.scanDescRust,
        severityColor: Colors.orange, // Warning
        treatments: loc.scanTreatRust.split('|'),
      );
    } else if (normalized.contains('pest')) {
      return TreatmentRecommendation(
        disease: loc.scanDiseasePest,
        description: loc.scanDescPest,
        severityColor: const Color(0xFFFF5252), // Red
        treatments: loc.scanTreatPest.split('|'),
      );
    } else if (normalized == 'healthy') {
      return TreatmentRecommendation(
        disease: loc.scanDiseaseHealthy,
        description: loc.scanDescHealthy,
        severityColor: const Color(0xFF4CAF50), // Green
        treatments: loc.scanTreatHealthy.split('|'),
      );
    }
    return TreatmentRecommendation(
      disease: loc.analysisInfo,
      description: loc.unableToIdentify,
      severityColor: Colors.blueGrey,
      treatments: loc.scanTreatHealthy.split('|'),
    );
  }
}
