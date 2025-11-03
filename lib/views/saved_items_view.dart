import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/cubits.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../config/config.dart';

/// Vista que muestra la lista de elementos guardados
class SavedItemsView extends StatefulWidget {
  const SavedItemsView({super.key});

  @override
  State<SavedItemsView> createState() => _SavedItemsViewState();
}

class _SavedItemsViewState extends State<SavedItemsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Cargar elementos guardados al inicializar
    context.read<PreferenceCubit>().loadItems();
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
        title: const Text('Mis Elementos'),
        leading: IconButton(
          onPressed: () => AppRouter.goToApiList(context),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          BlocBuilder<PreferenceCubit, PreferenceState>(
            builder: (context, state) {
              final itemCount = context
                  .read<PreferenceCubit>()
                  .getTotalItemsCount();
              if (itemCount > 0) {
                return PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'clear_all') {
                      _showClearAllDialog(context);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'clear_all',
                      child: ListTile(
                        leading: Icon(Icons.delete_sweep),
                        title: Text('Eliminar todo'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          CustomSearchBar(
            controller: _searchController,
            hintText: 'Buscar elementos guardados...',
            onChanged: (query) {
              context.read<PreferenceCubit>().searchItems(query);
            },
            onClear: () {
              context.read<PreferenceCubit>().clearSearch();
            },
          ),

          // Lista de elementos guardados
          Expanded(
            child: BlocConsumer<PreferenceCubit, PreferenceState>(
              listener: (context, state) {
                if (state is PreferenceDeleteSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Elemento eliminado correctamente'),
                    ),
                  );
                } else if (state is PreferenceSaveSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${state.item.customName} guardado correctamente',
                      ),
                      action: SnackBarAction(
                        label: 'Ver',
                        onPressed: () =>
                            AppRouter.goToPrefsDetail(context, state.item.id),
                      ),
                    ),
                  );
                } else if (state is PreferenceError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is PreferenceLoading) {
                  return const LoadingWidget(message: 'Cargando elementos...');
                } else if (state is PreferenceError) {
                  return CustomErrorWidget(
                    message: state.message,
                    details: state.details,
                    onRetry: () => context.read<PreferenceCubit>().retry(),
                  );
                } else if (state is PreferenceSuccess) {
                  if (state.items.isEmpty) {
                    return EmptyStateWidget(
                      title: 'No hay elementos guardados',
                      subtitle:
                          'Agrega productos desde la lista principal para verlos aquí.',
                      icon: Icons.favorite_border,
                      actionText: 'Explorar productos',
                      onAction: () => AppRouter.goToApiList(context),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<PreferenceCubit>().loadItems(),
                    child: ListView.builder(
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        return SavedItemCard(
                          item: item,
                          onTap: () =>
                              AppRouter.goToPrefsDetail(context, item.id),
                          onDelete: () => _showDeleteDialog(context, item),
                        );
                      },
                    ),
                  );
                } else if (state is PreferenceSearchSuccess) {
                  if (state.items.isEmpty) {
                    return EmptyStateWidget(
                      title: 'Sin resultados',
                      subtitle:
                          'No se encontraron elementos para "${state.query}".',
                      icon: Icons.search_off,
                    );
                  }

                  return ListView.builder(
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return SavedItemCard(
                        item: item,
                        onTap: () =>
                            AppRouter.goToPrefsDetail(context, item.id),
                        onDelete: () => _showDeleteDialog(context, item),
                      );
                    },
                  );
                } else if (state is PreferenceDeleting) {
                  return const LoadingWidget(message: 'Eliminando elemento...');
                }

                return const EmptyStateWidget(
                  title: 'Elementos guardados',
                  subtitle: 'Aquí aparecerán tus productos favoritos.',
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AppRouter.goToCreateNew(context),
        tooltip: 'Agregar nuevo elemento',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, SavedItem item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar elemento'),
          content: Text(
            '¿Estás seguro de que quieres eliminar "${item.customName}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<PreferenceCubit>().deleteItem(item.id);
                Navigator.of(dialogContext).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar todos los elementos'),
          content: const Text(
            '¿Estás seguro de que quieres eliminar todos los elementos guardados? Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<PreferenceCubit>().clearAllItems();
                Navigator.of(dialogContext).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Eliminar todo'),
            ),
          ],
        );
      },
    );
  }
}
