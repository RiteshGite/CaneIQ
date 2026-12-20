import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:sugar_ai/models/field_boundary.dart';

class LocalFieldStorageService {
  static const String _boxName = 'field_boundaries_box';

  // Singleton pattern so we only init once if needed, though usually Riverpod or DI is better
  // We keep it simple per requirements
  static final LocalFieldStorageService _instance =
      LocalFieldStorageService._internal();
  factory LocalFieldStorageService() => _instance;
  LocalFieldStorageService._internal();

  Box<String>? _box;
  late Box<String> _dashboard;
  final _pending = <(String, String), Future<Map<String, dynamic>>>{};

  /// Initialize the Hive box for storing field boundaries
  Future<void> initialize() async {
    _dashboard = await Hive.openBox<String>('field_dashboard');
    _box = await Hive.openBox<String>(_boxName);
  }

  /// Check if box is opened
  bool get _isInitialized => _box != null && _box!.isOpen && _dashboard.isOpen;

  /// Save a single FieldBoundary
  Future<void> saveField(FieldBoundary field) async {
    if (!_isInitialized) await initialize();
    final jsonString = jsonEncode(field.toJson());
    await _box!.put(field.id, jsonString);
    await _forgetAnalysis(field.id);
    await _dashboard.put('selected', field.id);
  }

  /// Retrieve all stored FieldBoundaries
  Future<List<FieldBoundary>> getAllFields() async {
    if (!_isInitialized) await initialize();
    if (_box!.isEmpty) return [];

    final List<FieldBoundary> fields = [];
    for (var key in _box!.keys) {
      final jsonString = _box!.get(key);
      if (jsonString != null) {
        try {
          final Map<String, dynamic> jsonData = jsonDecode(jsonString);
          fields.add(FieldBoundary.fromJson(jsonData));
        } catch (e) {
          // Ignore corrupted data or log
          print('Error decoding field boundary $key: $e');
        }
      }
    }

    // Sort by descending creation date (newest first)
    fields.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return fields;
  }

  /// The active field comes first. Map storage remains ordered by creation date.
  Future<List<FieldBoundary>> dashboardFields({String? select}) async {
    final fields = await getAllFields();
    final id = select ?? _dashboard.get('selected');
    final index = fields.indexWhere((field) => field.id == id);
    if (index > 0) fields.insert(0, fields.removeAt(index));
    if (index >= 0 && select != null) await _dashboard.put('selected', select);
    return fields;
  }

  Map<String, dynamic>? lastAnalysis(String project, String fieldId) {
    final raw = _dashboard.get('ndvi:$fieldId');
    if (raw == null) return null;
    final result = jsonDecode(raw) as Map<String, dynamic>;
    return result.remove('project') == project ? result : null;
  }

  Future<Map<String, dynamic>>? pendingAnalysis(
    String project,
    String fieldId,
  ) => _pending[(project, fieldId)];

  /// A tab can be disposed while Google or Earth Engine is responding.
  /// Reattach to the same request and persist only the field summary.
  Future<Map<String, dynamic>> analyze(
    String project,
    String fieldId,
    Future<Map<String, dynamic>> Function() fetch,
  ) {
    final key = (project, fieldId);
    return _pending.putIfAbsent(key, () {
      late final Future<Map<String, dynamic>> operation;
      operation = Future.sync(fetch)
          .then((data) async {
            if (identical(_pending[key], operation) &&
                _box!.containsKey(fieldId)) {
              await _dashboard.put(
                'ndvi:$fieldId',
                jsonEncode({
                  'project': project,
                  'mean_ndvi': data['mean_ndvi'],
                  'status': data['status'],
                  'observation_date': data['observation_date'],
                }),
              );
            }
            return data;
          })
          .whenComplete(() {
            if (identical(_pending[key], operation)) _pending.remove(key);
          });
      return operation;
    });
  }

  Future<void> _forgetAnalysis(String id) async {
    _pending.removeWhere((key, _) => key.$2 == id);
    await _dashboard.delete('ndvi:$id');
  }

  Future<void> clearAnalyses() async {
    _pending.clear();
    await _dashboard.deleteAll(
      _dashboard.keys.where((key) => key.startsWith('ndvi:')).toList(),
    );
  }

  Future<void> deleteField(String id) async {
    if (!_isInitialized) await initialize();
    await _box!.delete(id);
    await _forgetAnalysis(id);
    if (_dashboard.get('selected') == id) await _dashboard.delete('selected');
  }
}
