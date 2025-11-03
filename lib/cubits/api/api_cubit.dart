import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/models.dart';
import '../../services/services.dart';
import 'api_state.dart';

/// Cubit para manejar la comunicación con la API
class ApiCubit extends Cubit<ApiState> {
  ApiCubit() : super(ApiInitial());

  List<Product> _allProducts = [];
  List<String> _categories = [];

  /// Obtiene todos los productos y categorías
  Future<void> fetchProducts() async {
    try {
      emit(ApiLoading());

      // Obtener productos y categorías en paralelo
      final futures = await Future.wait([
        ApiService.getProducts(),
        ApiService.getCategories(),
      ]);

      _allProducts = futures[0] as List<Product>;
      _categories = futures[1] as List<String>;

      emit(ApiSuccess(products: _allProducts, categories: _categories));
    } catch (e) {
      emit(ApiError(message: _getErrorMessage(e), details: e.toString()));
    }
  }

  /// Busca productos por término de búsqueda
  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      emit(ApiSuccess(products: _allProducts, categories: _categories));
      return;
    }

    try {
      emit(ApiSearchLoading());

      final lowerQuery = query.toLowerCase();
      final filteredProducts = _allProducts.where((product) {
        return product.title.toLowerCase().contains(lowerQuery) ||
            product.description.toLowerCase().contains(lowerQuery) ||
            product.category.toLowerCase().contains(lowerQuery);
      }).toList();

      emit(ApiSearchSuccess(products: filteredProducts, query: query));
    } catch (e) {
      emit(
        ApiError(message: 'Error al buscar productos', details: e.toString()),
      );
    }
  }

  /// Filtra productos por categoría
  Future<void> filterByCategory(String? category) async {
    try {
      emit(ApiLoading());

      List<Product> products;
      if (category == null || category.isEmpty) {
        products = _allProducts;
      } else {
        products = _allProducts
            .where((product) => product.category == category)
            .toList();
      }

      emit(ApiSuccess(products: products, categories: _categories));
    } catch (e) {
      emit(
        ApiError(message: 'Error al filtrar productos', details: e.toString()),
      );
    }
  }

  /// Obtiene un producto específico por ID
  Future<void> fetchProductDetail(int productId) async {
    try {
      emit(ApiProductDetailLoading());

      // Primero buscar en la lista local
      final localProduct = _allProducts.firstWhere(
        (product) => product.id == productId,
        orElse: () => throw Exception('Producto no encontrado localmente'),
      );

      emit(ApiProductDetailSuccess(product: localProduct));
    } catch (e) {
      // Si no está en la lista local, obtener de la API
      try {
        final product = await ApiService.getProduct(productId);
        emit(ApiProductDetailSuccess(product: product));
      } catch (apiError) {
        emit(
          ApiError(
            message: 'Error al obtener detalles del producto',
            details: apiError.toString(),
          ),
        );
      }
    }
  }

  /// Reintenta la última operación
  Future<void> retry() async {
    final currentState = state;
    if (currentState is ApiError) {
      await fetchProducts();
    }
  }

  /// Obtiene un mensaje de error amigable
  String _getErrorMessage(dynamic error) {
    if (error is ApiException) {
      return error.message;
    } else if (error.toString().contains('SocketException') ||
        error.toString().contains('TimeoutException')) {
      return 'Problema de conexión a internet. Verifica tu conexión.';
    } else {
      return 'Ocurrió un error inesperado. Inténtalo de nuevo.';
    }
  }

  /// Limpia el estado de búsqueda
  void clearSearch() {
    emit(ApiSuccess(products: _allProducts, categories: _categories));
  }

  /// Getter para obtener todos los productos
  List<Product> get allProducts => List.unmodifiable(_allProducts);

  /// Getter para obtener todas las categorías
  List<String> get categories => List.unmodifiable(_categories);
}
