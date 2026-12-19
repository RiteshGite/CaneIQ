import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'
    show
        FlutterMap,
        MapController,
        MapOptions,
        TileLayer,
        PolygonLayer,
        Polygon,
        PolylineLayer,
        Polyline,
        MarkerLayer,
        Marker,
        SimpleAttributionWidget,
        InteractionOptions,
        InteractiveFlag;
import 'package:latlong2/latlong.dart' show LatLng;

import '../services/farm_location.dart';
import 'place_search.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/models/field_boundary.dart';
import 'package:sugar_ai/services/local_field_storage_service.dart';

class GisMapScreen extends StatefulWidget {
  const GisMapScreen({super.key});

  @override
  State<GisMapScreen> createState() => _GisMapScreenState();
}

class _GisMapScreenState extends State<GisMapScreen> {
  final MapController _mapController = MapController();
  int _locationRequest = 0;
  LatLng? _userLocation;
  bool _useSatellite = true;

  static const String _satelliteTiles =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  static const String _streetTiles =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // Storage Service
  final LocalFieldStorageService _storageService = LocalFieldStorageService();

  // State for drawing
  bool _isDrawingMode = false;
  List<LatLng> _currentDrawingPoints = [];
  List<FieldBoundary> _savedFields = [];

  // Initial center (Pune)
  static const LatLng _initialCenter = LatLng(18.5204, 73.8567);

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initScreen();
  }

  Future<void> _initScreen() async {
    await _loadSavedFields();
    if (mounted && _savedFields.isEmpty) await _fetchUserLocation();
  }

  Future<void> _loadSavedFields() async {
    final fields = await _storageService.getAllFields();
    if (!mounted) return;
    setState(() {
      _savedFields = fields;
      _isLoading = false;
    });
  }

  Future<void> _fetchUserLocation() async {
    final request = ++_locationRequest;
    try {
      final here = await weatherLocation([]);
      if (!mounted || request != _locationRequest) return;
      setState(() => _userLocation = here);
      _mapController.move(here, 17);
    } catch (_) {
      if (mounted && request == _locationRequest) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'GPS unavailable. Search for a village or enter coordinates.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _search() async {
    _locationRequest++;
    final point = await showDialog<LatLng>(
      context: context,
      builder: (_) => const PlaceSearch(),
    );
    if (point != null && mounted) _mapController.move(point, 16);
  }

  void _toggleDrawingMode() {
    _locationRequest++;
    setState(() {
      _isDrawingMode = !_isDrawingMode;
      if (_isDrawingMode) {
        _currentDrawingPoints = [];
      }
    });
  }

  void _handleMapTap(LatLng point) {
    if (_isDrawingMode) {
      setState(() {
        _currentDrawingPoints.add(point);
      });
    }
  }

  void _undoPoint() {
    if (_currentDrawingPoints.isNotEmpty) {
      setState(() {
        _currentDrawingPoints.removeLast();
      });
    }
  }

  Future<void> _savePolygon() async {
    if (_currentDrawingPoints.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Need at least 3 points to form a valid boundary.",
          ),
          backgroundColor: Colors.red.shade400,
        ),
      );
      return;
    }

    final TextEditingController nameController = TextEditingController();

    // Show dialog to enter field name
    final String? fieldName = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Save Field Boundary",
            style: AppTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.forestGreen,
            ),
          ),
          content: TextField(
            controller: nameController,
            decoration: InputDecoration(
              hintText: "Enter field name (e.g. Ritesh's Plot)",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppTheme.forestGreen,
                  width: 2,
                ),
              ),
            ),
            autofocus: true,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Cancel
              },
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final text = nameController.text.trim();
                Navigator.pop(
                  context,
                  text.isNotEmpty ? text : "Unnamed Field",
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.forestGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    // If user cancelled the dialog
    if (fieldName == null) {
      return;
    }

    final newField = FieldBoundary(
      name: fieldName,
      points: List.from(_currentDrawingPoints),
    );

    try {
      await _storageService.saveField(newField);

      if (mounted) {
        Navigator.pop(context, newField);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Saved $fieldName")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving field: $e"),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    }
  }

  List<Polygon> _buildPolygons() {
    final List<Polygon> polygons = [];

    // 1. Saved Fields (Non-editable, distinct styling)
    for (var field in _savedFields) {
      if (field.points.length < 3) continue;
      polygons.add(
        Polygon(
          points: field.points,
          borderStrokeWidth: 2,
          borderColor: AppTheme.forestGreen,
          color: AppTheme.forestGreen.withValues(alpha: 0.3),
        ),
      );
    }

    // 2. Currently Drawing Field (needs 3+ points to be a polygon)
    if (_currentDrawingPoints.length >= 3) {
      polygons.add(
        Polygon(
          points: List<LatLng>.from(_currentDrawingPoints),
          borderStrokeWidth: 2,
          borderColor: AppTheme.leafGreen,
          color: AppTheme.leafGreen.withValues(alpha: 0.4),
        ),
      );
    }

    return polygons;
  }

  List<Polyline> _buildPolylines() {
    // Shows the outline while the user has only 2 points placed
    if (_currentDrawingPoints.length < 2) return [];
    return [
      Polyline(
        points: List<LatLng>.from(_currentDrawingPoints),
        strokeWidth: 3,
        color: AppTheme.leafGreen,
      ),
    ];
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];

    // Only show markers for the points actively being drawn
    for (int i = 0; i < _currentDrawingPoints.length; i++) {
      markers.add(
        Marker(
          point: _currentDrawingPoints[i],
          width: 22,
          height: 22,
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.leafGreen,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      );
    }

    // Blue dot for the user's current location
    final here = _userLocation;
    if (here != null) {
      markers.add(
        Marker(
          point: here,
          width: 22,
          height: 22,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.forestGreen),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter:
                  _savedFields.isEmpty
                      ? (_userLocation ?? _initialCenter)
                      : _savedFields.first.center,
              initialZoom: 15.0,
              maxZoom: 20,
              onPositionChanged: (_, gesture) {
                if (gesture) _locationRequest++;
              },
              onTap: (tapPosition, point) => _handleMapTap(point),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                key: ValueKey(_useSatellite),
                urlTemplate: _useSatellite ? _satelliteTiles : _streetTiles,
                userAgentPackageName: 'com.example.sugar_ai',
                maxNativeZoom: 19,
              ),
              PolygonLayer(polygons: _buildPolygons()),
              PolylineLayer(polylines: _buildPolylines()),
              MarkerLayer(markers: _buildMarkers()),
              SimpleAttributionWidget(
                source: Text(
                  _useSatellite
                      ? 'Imagery © Esri, Maxar, Earthstar Geographics'
                      : '© OpenStreetMap contributors',
                  style: const TextStyle(fontSize: 9),
                ),
              ),
            ],
          ),

          // Header Overlay
          Positioned(
            top: 0,
            left: 20,
            right: 20,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Field Mapping',
                              style: AppTheme.textTheme.titleLarge,
                            ),
                            Text(
                              _isDrawingMode
                                  ? 'Tap at least 3 corners • ${_currentDrawingPoints.length} marked'
                                  : 'Search village or coordinates',
                              style: AppTheme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        tooltip: 'Find your farm',
                        onPressed: _search,
                        icon: const Icon(Icons.search),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Location Button
          Positioned(
            bottom: 190,
            right: 20,
            child: FloatingActionButton(
              heroTag: "locate",
              backgroundColor: Colors.white,
              onPressed: _fetchUserLocation,
              child: const Icon(Icons.my_location, color: AppTheme.forestGreen),
            ),
          ),

          // Satellite / Street toggle
          Positioned(
            bottom: 260,
            right: 20,
            child: FloatingActionButton.small(
              heroTag: "layers",
              backgroundColor: Colors.white,
              onPressed: () {
                setState(() {
                  _useSatellite = !_useSatellite;
                });
              },
              child: Icon(
                _useSatellite ? Icons.map_outlined : Icons.satellite_alt,
                color: AppTheme.forestGreen,
              ),
            ),
          ),

          // Action Buttons
          if (_isDrawingMode)
            Positioned(
              bottom: 120, // Above bottom nav
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    heroTag: "undo",
                    backgroundColor: Colors.white,
                    onPressed: _undoPoint,
                    child: const Icon(Icons.undo, color: Colors.grey),
                  ),
                  FloatingActionButton.extended(
                    heroTag: "save",
                    backgroundColor: AppTheme.forestGreen,
                    onPressed: _savePolygon,
                    label: const Text(
                      "Save Field",
                      style: TextStyle(color: Colors.white),
                    ),
                    icon: const Icon(Icons.check, color: Colors.white),
                  ),
                  FloatingActionButton(
                    heroTag: "cancel",
                    backgroundColor: Colors.redAccent,
                    onPressed: _toggleDrawingMode,
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            )
          else
            Positioned(
              bottom: 120,
              right: 20,
              child: FloatingActionButton.extended(
                heroTag: "draw",
                backgroundColor: AppTheme.forestGreen,
                onPressed: _toggleDrawingMode,
                label: const Text(
                  "Draw Boundary",
                  style: TextStyle(color: Colors.white),
                ),
                icon: const Icon(Icons.edit_location_alt, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
