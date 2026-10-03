import 'package:flutter/material.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(loc?.disclaimerTitle ?? 'Disclaimer'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 48,
            ),
            const SizedBox(height: 20),
            Text(
              loc?.disclaimerHeader ?? 'Agricultural Advisory Disclaimer',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              loc?.disclaimerBody ?? 'The information, recommendations, and alerts provided by the CaneIQ application are for general informational purposes only.\n\nWhile we strive to provide accurate, AI-driven insights based on weather data and image analysis, this application is not a substitute for professional agricultural consultation.\n\n1. AI Limitations: The diagnoses and treatment recommendations given by the AI are estimations and might not always perfectly reflect the condition of your field.\n2. External Factors: Weather, soil, and crop conditions can change unpredictably. The application relies on third-party data providers which may occasionally be delayed or inaccurate.\n3. No Liability: The creators, developers, and affiliated agricultural institutions of this app bear no liability for any crop loss, financial damage, or other consequences resulting from the reliance on the information provided herein.\n\nPlease verify any critical pest or disease management decisions with a certified agronomist or local agricultural expert before applying chemical treatments or making significant changes to your farming practices.\n\nNote: Most of the farmers use CO-86032 & CoM-0265 varieties for cultivation. These 2 varieties are widely accepted by farmers and these types of sugarcane are widely used in Dist. Ahilyanagar as per the internet.\n\nVarieties Considered:\n• Co 86032\n• CoM 0265\n• CoC 671\n• Co 94012\n• Co 92005\n• Phule 15012\n• Phule 15006',
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  loc?.understoodButton ?? 'Understood',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
