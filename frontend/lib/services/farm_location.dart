import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../models/field_boundary.dart';

Future<LatLng> weatherLocation(List<FieldBoundary> fields) async {
  if (fields.isNotEmpty) return fields.first.center;
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw StateError('Turn on location or save a field.');
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission != LocationPermission.whileInUse &&
      permission != LocationPermission.always) {
    throw StateError('Allow location access or save a field.');
  }
  final pos = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 12),
    ),
  );
  return LatLng(pos.latitude, pos.longitude);
}
