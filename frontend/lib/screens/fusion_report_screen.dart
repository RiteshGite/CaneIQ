import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sugar_ai/providers/recommendation_provider.dart';
import 'package:sugar_ai/theme/app_theme.dart';

class FusionReportScreen extends ConsumerWidget {
  const FusionReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendations = ref.watch(recommendationProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.backgroundLight,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "Fusion Report",
                  style: AppTheme.textTheme.displayLarge,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: recommendations.length,
                  itemBuilder: (context, index) {
                    final rec = recommendations[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildRecommendationCard(rec),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(Recommendation rec) {
    Color cardColor;
    Color iconColor;
    IconData icon;

    switch (rec.type) {
      case 'Critical':
        cardColor = Colors.red.withOpacity(0.1);
        iconColor = Colors.red;
        icon = Icons.warning_rounded;
        break;
      case 'Warning':
        cardColor = Colors.orange.withOpacity(0.1);
        iconColor = Colors.orange;
        icon = Icons.priority_high_rounded;
        break;
      default:
        cardColor = AppTheme.leafGreen.withOpacity(0.1);
        iconColor = AppTheme.forestGreen;
        icon = Icons.info_outline_rounded;
    }

    return Container(
      decoration: AppTheme.glassDecoration(
        color: Colors.white,
        opacity: 0.7,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    rec.title,
                    style: AppTheme.textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    rec.type.toUpperCase(),
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec.description,
                  style: AppTheme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 16),
                
                // Triggers
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: rec.triggers.map((trigger) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        trigger,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),
                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.forestGreen,
                      side: const BorderSide(color: AppTheme.forestGreen),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {},
                    child: const Text("View Details & Execute"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
