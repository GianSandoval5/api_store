import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

/// Servicio para el manejo de la base de datos local con Hive
class DatabaseService {
  static const String _boxName = 'saved_items';
  static Box<SavedItem>? _box;

  /// Inicializa Hive y abre la caja
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Registrar adaptadores
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SavedItemAdapter());
    }
    
    _box = await Hive.openBox<SavedItem>(_boxName);
  }

  /// Obtiene la instancia de la caja
  static Box<SavedItem> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('DatabaseService no ha sido inicializado correctamente');
    }
    return _box!;
  }

  /// Guarda un ítem en la base de datos
  static Future<void> saveItem(SavedItem item) async {
    await box.put(item.id, item);
  }

  /// Obtiene todos los ítems guardados
  static List<SavedItem> getAllItems() {
    return box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Obtiene un ítem por ID
  static SavedItem? getItem(String id) {
    return box.get(id);
  }

  /// Actualiza un ítem existente
  static Future<void> updateItem(SavedItem item) async {
    await box.put(item.id, item);
  }

  /// Elimina un ítem por ID
  static Future<void> deleteItem(String id) async {
    await box.delete(id);
  }

  /// Elimina todos los ítems
  static Future<void> clearAll() async {
    await box.clear();
  }

  /// Verifica si existe un ítem con el ID dado
  static bool itemExists(String id) {
    return box.containsKey(id);
  }

  /// Obtiene el número total de ítems guardados
  static int getItemCount() {
    return box.length;
  }

  /// Busca ítems por nombre personalizado
  static List<SavedItem> searchItems(String query) {
    if (query.trim().isEmpty) return getAllItems();
    
    final lowerQuery = query.toLowerCase();
    return box.values
        .where((item) =>
            item.customName.toLowerCase().contains(lowerQuery) ||
            item.productTitle.toLowerCase().contains(lowerQuery))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Cierra la base de datos
  static Future<void> close() async {
    await _box?.close();
  }
}