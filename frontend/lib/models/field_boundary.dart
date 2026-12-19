import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';

class FieldBoundary {
  final String id;
  final String name;
  final DateTime createdAt;
  final List<LatLng> points;

  FieldBoundary({
    String? id,
    this.name = "Unnamed Field",
    DateTime? createdAt,
    required this.points,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  LatLng get center => LatLng(
    points.fold<double>(0, (sum, p) => sum + p.latitude) / points.length,
    points.fold<double>(0, (sum, p) => sum + p.longitude) / points.length,
  );

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'points':
          points.map((p) => {'lat': p.latitude, 'lng': p.longitude}).toList(),
    };
  }

  // Create from JSON
  factory FieldBoundary.fromJson(Map<String, dynamic> json) {
    return FieldBoundary(
      id: json['id'] as String,
      name: json['name'] as String? ?? "Unnamed Field",
      createdAt: DateTime.parse(json['createdAt'] as String),
      points:
          (json['points'] as List).map((p) {
            return LatLng(p['lat'] as double, p['lng'] as double);
          }).toList(),
    );
  }
}
