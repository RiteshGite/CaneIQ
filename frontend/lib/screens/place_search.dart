import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PlaceSearch extends StatefulWidget {
  const PlaceSearch({super.key});
  @override
  State<PlaceSearch> createState() => _PlaceSearchState();
}

class _PlaceSearchState extends State<PlaceSearch> {
  String query = '';
  String? error;
  bool busy = false;
  List results = [];

  Future<void> search() async {
    if (busy || query.isEmpty) return;
    final parts = query.split(',');
    if (parts.length == 2) {
      final lat = double.tryParse(parts.first.trim());
      final lon = double.tryParse(parts.last.trim());
      if (lat != null && lon != null && lat.abs() <= 85 && lon.abs() <= 180) {
        Navigator.pop(context, LatLng(lat, lon));
        return;
      }
      setState(
        () => error = 'Enter latitude, longitude or a village name alone.',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
      results = [];
    });
    try {
      final response = await http
          .get(
            Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
              'name': query,
              'count': '10',
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (response.statusCode != 200) throw Exception();
      results = jsonDecode(utf8.decode(response.bodyBytes))['results'] ?? [];
      if (results.isEmpty) error = 'Try a nearby town or coordinates.';
    } catch (_) {
      error = 'Search unavailable. Enter latitude, longitude instead.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Find your farm'),
    scrollable: true,
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            autofocus: true,
            enabled: !busy,
            decoration: const InputDecoration(
              labelText: 'Village or coordinates',
              hintText: 'Pune or 18.5204, 73.8567',
            ),
            textInputAction: TextInputAction.search,
            onChanged: (value) => query = value.trim(),
            onSubmitted: (_) => search(),
          ),
          if (busy) const LinearProgressIndicator(),
          if (error != null) Text(error!),
          for (final place in results)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(place['name']),
              subtitle: Text(
                [
                  place['admin2'],
                  place['admin1'],
                  place['country'],
                ].whereType<String>().join(', '),
              ),
              onTap:
                  () => Navigator.pop(
                    context,
                    LatLng(
                      (place['latitude'] as num).toDouble(),
                      (place['longitude'] as num).toDouble(),
                    ),
                  ),
            ),
          const Text(
            'Place search by Open-Meteo / GeoNames',
            style: TextStyle(fontSize: 11),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy ? null : search,
        child: const Text('Search'),
      ),
    ],
  );
}
