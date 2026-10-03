import 'package:flutter_riverpod/flutter_riverpod.dart';

class Recommendation {
  final String title;
  final String description;
  final String type; // 'Critical', 'Warning', 'Info'
  final List<String> triggers; // e.g. ["High Humidity", "Low NDVI"]

  Recommendation({
    required this.title,
    required this.description,
    required this.type,
    required this.triggers,
  });
}

// Mock State Notifier for Recommendations
// Mock State Notifier for Recommendations
class RecommendationNotifier extends Notifier<List<Recommendation>> {
  @override
  List<Recommendation> build() {
    return _generateMockRecommendations();
  }

  List<Recommendation> _generateMockRecommendations() {
    // In a real app, this would listen to WeatherProvider and HealthProvider
    return [
      Recommendation(
        title: "Apply Fungicide (Red Rot Risk)",
        description:
            "High humidity (82%) detected combined with recent visual scans suggesting Red Rot symptoms. Immediate action recommended.",
        type: "Critical",
        triggers: ["Humidity > 80%", "Disease Scan Positive"],
      ),
      Recommendation(
        title: "Nitrogen Boost Required",
        description:
            "NDVI analysis shows declining vigor in Zone B. Top dressing urea application suggested.",
        type: "Warning",
        triggers: ["NDVI < 0.5 in Zone B"],
      ),
    ];
  }

  void refresh() {
    // Mock refresh logic
    // state = [...state]; // In Notifier, we can just re-assign state.
    // If we want to simulate a refresh that changes data, we'd do something else.
    // For now, keeping the mock behavior of just "updating" to trigger listeners.
    state = [...state];
  }
}

final recommendationProvider =
    NotifierProvider<RecommendationNotifier, List<Recommendation>>(
      RecommendationNotifier.new,
    );
