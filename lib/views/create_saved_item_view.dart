import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/cubits.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../config/config.dart';

/// Vista para crear un nuevo elemento guardado
class CreateSavedItemView extends StatefulWidget {
  final Product? selectedProduct;

  const CreateSavedItemView({super.key, this.selectedProduct});

  @override
  State<CreateSavedItemView> createState() => _CreateSavedItemViewState();
}

class _CreateSavedItemViewState extends State<CreateSavedItemView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Product? _selectedProduct;
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    _selectedProduct = widget.selectedProduct;

    // Si no hay producto seleccionado, cargar productos de la API
    if (_selectedProduct == null) {
      context.read<ApiCubit>().fetchProducts();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Elemento'),
        leading: IconButton(
          onPressed: () => AppRouter.goBack(context),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Campo de nombre personalizado
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre personalizado *',
                  hintText: 'Ingresa un nombre para este elemento',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
                textInputAction: TextInputAction.next,
              ),
            ),

            // Producto seleccionado o selector
            if (_selectedProduct != null) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text(
                            'Producto seleccionado:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedProduct = null;
                                isSearching = true;
                              });
                              context.read<ApiCubit>().fetchProducts();
                            },
                            child: const Text('Cambiar'),
                          ),
                        ],
                      ),
                    ),
                    ProductCard(
                      product: _selectedProduct!,
                      showSaveButton: false,
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Selector de producto
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Selecciona un producto:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Barra de búsqueda de productos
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

              // Lista de productos para seleccionar
              Expanded(
                child: BlocBuilder<ApiCubit, ApiState>(
                  builder: (context, state) {
                    if (state is ApiLoading) {
                      return const LoadingWidget(
                        message: 'Cargando productos...',
                      );
                    } else if (state is ApiError) {
                      return CustomErrorWidget(
                        message: state.message,
                        details: state.details,
                        onRetry: () => context.read<ApiCubit>().retry(),
                      );
                    } else if (state is ApiSuccess ||
                        state is ApiSearchSuccess) {
                      final products = state is ApiSuccess
                          ? state.products
                          : (state as ApiSearchSuccess).products;

                      if (products.isEmpty) {
                        return const EmptyStateWidget(
                          title: 'No hay productos',
                          subtitle: 'No se encontraron productos disponibles.',
                          icon: Icons.search_off,
                        );
                      }

                      return ListView.builder(
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            showSaveButton: false,
                            onTap: () => _selectProduct(product),
                          );
                        },
                      );
                    }

                    return const EmptyStateWidget(
                      title: 'Selecciona un producto',
                      subtitle: 'Elige un producto de la lista para continuar.',
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: _selectedProduct != null
          ? FloatingActionButton.extended(
              onPressed: _saveItem,
              icon: const Icon(Icons.save),
              label: const Text('Guardar'),
            )
          : null,
    );
  }

  void _selectProduct(Product product) {
    setState(() {
      _selectedProduct = product;
      isSearching = false;
    });

    // Auto-completar el nombre si está vacío
    if (_nameController.text.trim().isEmpty) {
      _nameController.text = product.title;
    }
  }

  void _saveItem() {
    if (_formKey.currentState!.validate() && _selectedProduct != null) {
      context.read<PreferenceCubit>().saveItem(
        product: _selectedProduct!,
        customName: _nameController.text.trim(),
      );

      // Mostrar mensaje y regresar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_nameController.text.trim()} guardado correctamente',
          ),
          action: SnackBarAction(
            label: 'Ver lista',
            onPressed: () => AppRouter.goToPrefs(context),
          ),
        ),
      );

      AppRouter.goBack(context);
    }
  }
}
