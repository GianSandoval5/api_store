import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/models.dart';
import '../../services/services.dart';
import 'preference_state.dart';

/// Cubit para manejar las preferencias y elementos guardados localmente
class PreferenceCubit extends Cubit<PreferenceState> {
  PreferenceCubit() : super(PreferenceInitial());

  /// Carga todos los ítems guardados
  Future<void> loadItems() async {
    try {
      emit(PreferenceLoading());
      final items = DatabaseService.getAllItems();
      emit(PreferenceSuccess(items: items));
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al cargar los elementos guardados',
          details: e.toString(),
        ),
      );
    }
  }

  /// Guarda un nuevo ítem
  Future<void> saveItem({
    required Product product,
    required String customName,
  }) async {
    try {
      emit(PreferenceSaving());

      // Generar un ID único basado en timestamp
      final id = DateTime.now().millisecondsSinceEpoch.toString();

      final savedItem = SavedItem.fromProduct(
        id: id,
        customName: customName,
        productId: product.id,
        productTitle: product.title,
        productPrice: product.price,
        productImage: product.image,
        productDescription: product.description,
        productCategory: product.category,
      );

      await DatabaseService.saveItem(savedItem);

      emit(PreferenceSaveSuccess(item: savedItem));

      // Recargar la lista
      await loadItems();
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al guardar el elemento',
          details: e.toString(),
        ),
      );
    }
  }

  /// Actualiza un ítem existente
  Future<void> updateItem({
    required String itemId,
    required String newCustomName,
  }) async {
    try {
      emit(PreferenceLoading());

      final existingItem = DatabaseService.getItem(itemId);
      if (existingItem == null) {
        throw Exception('Elemento no encontrado');
      }

      final updatedItem = existingItem.copyWith(customName: newCustomName);

      await DatabaseService.updateItem(updatedItem);

      // Recargar la lista
      await loadItems();
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al actualizar el elemento',
          details: e.toString(),
        ),
      );
    }
  }

  /// Elimina un ítem
  Future<void> deleteItem(String itemId) async {
    try {
      emit(PreferenceDeleting());

      await DatabaseService.deleteItem(itemId);

      emit(PreferenceDeleteSuccess(itemId: itemId));

      // Recargar la lista
      await loadItems();
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al eliminar el elemento',
          details: e.toString(),
        ),
      );
    }
  }

  /// Obtiene un ítem específico por ID
  Future<void> getItemDetail(String itemId) async {
    try {
      emit(PreferenceLoading());

      final item = DatabaseService.getItem(itemId);
      if (item == null) {
        throw Exception('Elemento no encontrado');
      }

      emit(PreferenceItemDetail(item: item));
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al obtener detalles del elemento',
          details: e.toString(),
        ),
      );
    }
  }

  /// Busca ítems por término de búsqueda
  Future<void> searchItems(String query) async {
    try {
      if (query.trim().isEmpty) {
        await loadItems();
        return;
      }

      emit(PreferenceLoading());
      final items = DatabaseService.searchItems(query);
      emit(PreferenceSearchSuccess(items: items, query: query));
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al buscar elementos',
          details: e.toString(),
        ),
      );
    }
  }

  /// Elimina todos los ítems
  Future<void> clearAllItems() async {
    try {
      emit(PreferenceLoading());
      await DatabaseService.clearAll();
      await loadItems();
    } catch (e) {
      emit(
        PreferenceError(
          message: 'Error al eliminar todos los elementos',
          details: e.toString(),
        ),
      );
    }
  }

  /// Verifica si un producto ya está guardado
  bool isProductSaved(int productId) {
    final allItems = DatabaseService.getAllItems();
    return allItems.any((item) => item.productId == productId);
  }

  /// Obtiene el número total de ítems guardados
  int getTotalItemsCount() {
    return DatabaseService.getItemCount();
  }

  /// Limpia el estado de búsqueda
  void clearSearch() {
    loadItems();
  }

  /// Reintenta la última operación
  Future<void> retry() async {
    await loadItems();
  }
}
