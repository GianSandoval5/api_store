import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/cubits.dart';
import '../widgets/widgets.dart';
import '../widgets/animated_widgets.dart';
import '../models/models.dart';
import '../config/config.dart';

/// Vista que muestra la lista de productos de la API
class ApiListView extends StatefulWidget {
  const ApiListView({super.key});

  @override
  State<ApiListView> createState() => _ApiListViewState();
}

class _ApiListViewState extends State<ApiListView> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Cargar productos al inicializar
    context.read<ApiCubit>().fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        actions: [
          IconButton(
            onPressed: () => AppRouter.goToPrefs(context),
            icon: const Icon(Icons.favorite),
            tooltip: 'Mis elementos guardados',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          CustomSearchBar(
            controller: _searchController,
            hintText: 'Buscar productos...',
            onChanged: (query) {
              context.read<ApiCubit>().searchProducts(query);
            },
            onClear: () {
              context.read<ApiCubit>().clearSearch();
            },
          ),

          // Filtro por categoría
          BlocBuilder<ApiCubit, ApiState>(
            buildWhen: (previous, current) =>
                current is ApiSuccess && current.categories.isNotEmpty,
            builder: (context, state) {
              if (state is ApiSuccess && state.categories.isNotEmpty) {
                return Container(
                  height: 50,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: state.categories.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildCategoryChip(
                          'Todas',
                          _selectedCategory == null,
                          () {
                            setState(() {
                              _selectedCategory = null;
                            });
                            context.read<ApiCubit>().filterByCategory(null);
                          },
                        );
                      }

                      final category = state.categories[index - 1];
                      return _buildCategoryChip(
                        category,
                        _selectedCategory == category,
                        () {
                          setState(() {
                            _selectedCategory = category;
                          });
                          context.read<ApiCubit>().filterByCategory(category);
                        },
                      );
                    },
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // Lista de productos
          Expanded(
            child: BlocBuilder<ApiCubit, ApiState>(
              builder: (context, state) {
                if (state is ApiLoading) {
                  return const LoadingWidget(message: 'Cargando productos...');
                } else if (state is ApiError) {
                  return CustomErrorWidget(
                    message: state.message,
                    details: state.details,
                    onRetry: () => context.read<ApiCubit>().retry(),
                  );
                } else if (state is ApiSuccess) {
                  if (state.products.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No hay productos',
                      subtitle:
                          'No se encontraron productos con los criterios de búsqueda.',
                      icon: Icons.search_off,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<ApiCubit>().fetchProducts(),
                    child: ListView.builder(
                      itemCount: state.products.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return AnimatedFadeIn(
                          delay: Duration(milliseconds: index * 100),
                          child: ProductCard(
                            product: product,
                            onTap: () => AppRouter.goToProductDetail(
                              context,
                              product.id,
                            ),
                            onSave: () => _showSaveDialog(context, product),
                          ),
                        );
                      },
                    ),
                  );
                } else if (state is ApiSearchLoading) {
                  return const LoadingWidget(message: 'Buscando productos...');
                } else if (state is ApiSearchSuccess) {
                  if (state.products.isEmpty) {
                    return EmptyStateWidget(
                      title: 'Sin resultados',
                      subtitle:
                          'No se encontraron productos para "${state.query}".',
                      icon: Icons.search_off,
                    );
                  }

                  return ListView.builder(
                    itemCount: state.products.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      final product = state.products[index];
                      return AnimatedFadeIn(
                        delay: Duration(milliseconds: index * 80),
                        child: ProductCard(
                          product: product,
                          onTap: () =>
                              AppRouter.goToProductDetail(context, product.id),
                          onSave: () => _showSaveDialog(context, product),
                        ),
                      );
                    },
                  );
                }

                return const EmptyStateWidget(
                  title: 'Bienvenido',
                  subtitle: 'Explora nuestra colección de productos.',
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: PulsatingFAB(
        onPressed: () => AppRouter.goToCreateNew(context),
        icon: Icons.add,
        tooltip: 'Agregar nuevo',
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.3),
        checkmarkColor: Theme.of(context).primaryColor,
      ),
    );
  }

  void _showSaveDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final TextEditingController nameController = TextEditingController();
        return AlertDialog(
          title: const Text('Guardar Producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Asigna un nombre personalizado a "${product.title}"',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre personalizado',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final customName = nameController.text.trim();
                if (customName.isNotEmpty) {
                  context.read<PreferenceCubit>().saveItem(
                    product: product,
                    customName: customName,
                  );
                  Navigator.of(dialogContext).pop();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$customName guardado correctamente'),
                      action: SnackBarAction(
                        label: 'Ver',
                        onPressed: () => AppRouter.goToPrefs(context),
                      ),
                    ),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }
}
