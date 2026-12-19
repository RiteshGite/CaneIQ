import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/models/treatment_recommendation.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';

class TreatmentDetailsScreen extends StatelessWidget {
  final String predictedDisease;
  final double confidence;
  final String? imagePath;
  final bool generalOnly;

  const TreatmentDetailsScreen({
    super.key,
    required this.predictedDisease,
    required this.confidence,
    this.imagePath,
    this.generalOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    // Generate the mapped agricultural treatments
    final rec = TreatmentRecommendation.getRecommendation(
      predictedDisease,
      loc,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.scanTitle, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.forestGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(
                  File(imagePath!),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (generalOnly)
              Text(loc.unableToIdentify, style: AppTheme.textTheme.titleMedium)
            else
              // Classification Summary Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: rec.severityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: rec.severityColor, width: 2),
                ),
                child: Column(
                  children: [
                    Icon(
                      rec.disease == loc.scanDiseaseHealthy
                          ? Icons.check_circle
                          : Icons.warning_rounded,
                      color: rec.severityColor,
                      size: 48,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      rec.disease,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: rec.severityColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "${loc.scanConfidence}${(confidence * 100).toStringAsFixed(1)}%",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      rec.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 30),

            // Treatment Protocol List
            if (!generalOnly && rec.disease != loc.scanDiseaseHealthy)
              Text(loc.curativeMeasures, style: AppTheme.textTheme.titleLarge),
            if (generalOnly || rec.disease == loc.scanDiseaseHealthy)
              Text(
                loc.preventiveMeasures,
                style: AppTheme.textTheme.titleLarge,
              ),
            const SizedBox(height: 15),
            ...rec.treatments.map((step) => _buildTreatmentStep(step)),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentStep(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2, right: 12),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.leafGreen.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              size: 16,
              color: AppTheme.forestGreen,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
