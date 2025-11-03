
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../views/views.dart';
import '../models/models.dart';

/// Configuración de rutas de la aplicación
class AppRouter {
  static const String apiList = '/api-list';
  static const String prefs = '/prefs';
  static const String prefsNew = '/prefs/new';
  static const String prefsDetail = '/prefs/:id';

  static final GoRouter router = GoRouter(
    initialLocation: apiList,
    routes: [
      // Splash Screen (opcional)
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),

      // Lista de productos de la API
      GoRoute(
        path: apiList,
        name: 'api-list',
        builder: (context, state) => const ApiListView(),
      ),

      // Lista de elementos guardados
      GoRoute(
        path: prefs,
        name: 'prefs',
        builder: (context, state) => const SavedItemsView(),
      ),

      // Crear nuevo elemento guardado
      GoRoute(
        path: prefsNew,
        name: 'prefs-new',
        builder: (context, state) {
          final Product? product = state.extra as Product?;
          return CreateSavedItemView(selectedProduct: product);
        },
      ),

      // Detalle de elemento guardado
      GoRoute(
        path: prefsDetail,
        name: 'prefs-detail',
        builder: (context, state) {
          final String itemId = state.pathParameters['id']!;
          return SavedItemDetailView(itemId: itemId);
        },
      ),

      // Detalle de producto de la API
      GoRoute(
        path: '/product/:id',
        name: 'product-detail',
        builder: (context, state) {
          final String productIdStr = state.pathParameters['id']!;
          final int productId = int.parse(productIdStr);
          return ProductDetailView(productId: productId);
        },
      ),
    ],
    errorBuilder: (context, state) =>
        ErrorView(error: state.error?.toString() ?? 'Página no encontrada'),
  );

  /// Navega a la lista de productos de la API
  static void goToApiList(BuildContext context) {
    context.go(apiList);
  }

  /// Navega a la lista de elementos guardados
  static void goToPrefs(BuildContext context) {
    context.go(prefs);
  }

  /// Navega a crear nuevo elemento
  static void goToCreateNew(BuildContext context, {Product? selectedProduct}) {
    context.go(prefsNew, extra: selectedProduct);
  }

  /// Navega al detalle de un elemento guardado
  static void goToPrefsDetail(BuildContext context, String itemId) {
    context.go('/prefs/$itemId');
  }

  /// Navega al detalle de un producto
  static void goToProductDetail(BuildContext context, int productId) {
    context.go('/product/$productId');
  }

  /// Regresa a la pantalla anterior
  static void goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(apiList);
    }
  }
}
