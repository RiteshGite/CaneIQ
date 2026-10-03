import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:sugar_ai/models/field_boundary.dart';

class LocalFieldStorageService {
  static const String _boxName = 'field_boundaries_box';
  
  // Singleton pattern so we only init once if needed, though usually Riverpod or DI is better
  // We keep it simple per requirements
  static final LocalFieldStorageService _instance = LocalFieldStorageService._internal();
  factory LocalFieldStorageService() => _instance;
  LocalFieldStorageService._internal();

  Box<String>? _box;

  /// Initialize the Hive box for storing field boundaries
  Future<void> initialize() async {
    _box = await Hive.openBox<String>(_boxName);
  }

  /// Check if box is opened
  bool get _isInitialized => _box != null && _box!.isOpen;

  /// Save a single FieldBoundary
  Future<void> saveField(FieldBoundary field) async {
    if (!_isInitialized) await initialize();
    final jsonString = jsonEncode(field.toJson());
    await _box!.put(field.id, jsonString);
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

  /// Optional: Delete a field by ID
  Future<void> deleteField(String id) async {
    if (!_isInitialized) await initialize();
    await _box!.delete(id);
  }
}
