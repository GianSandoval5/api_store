import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/cubits.dart';
import '../widgets/widgets.dart';
import '../models/models.dart';
import '../config/config.dart';

/// Vista para mostrar los detalles de un elemento guardado
class SavedItemDetailView extends StatefulWidget {
  final String itemId;

  const SavedItemDetailView({super.key, required this.itemId});

  @override
  State<SavedItemDetailView> createState() => _SavedItemDetailViewState();
}

class _SavedItemDetailViewState extends State<SavedItemDetailView> {
  final TextEditingController _nameController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    // Cargar el detalle del elemento
    context.read<PreferenceCubit>().getItemDetail(widget.itemId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Elemento'),
        leading: IconButton(
          onPressed: () => AppRouter.goBack(context),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          BlocBuilder<PreferenceCubit, PreferenceState>(
            builder: (context, state) {
              if (state is PreferenceItemDetail) {
                return PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _startEditing(state.item);
                        break;
                      case 'delete':
                        _showDeleteDialog(context, state.item);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit),
                        title: Text('Editar nombre'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete),
                        title: Text('Eliminar'),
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
      body: BlocConsumer<PreferenceCubit, PreferenceState>(
        listener: (context, state) {
          if (state is PreferenceDeleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Elemento eliminado correctamente')),
            );
            AppRouter.goToPrefs(context);
          } else if (state is PreferenceSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Elemento actualizado correctamente'),
              ),
            );
            setState(() {
              _isEditing = false;
            });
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
            return const LoadingWidget(message: 'Cargando detalles...');
          } else if (state is PreferenceError) {
            return CustomErrorWidget(
              message: state.message,
              details: state.details,
              onRetry: () =>
                  context.read<PreferenceCubit>().getItemDetail(widget.itemId),
            );
          } else if (state is PreferenceItemDetail) {
            return _buildItemDetail(context, state.item);
          }

          return const EmptyStateWidget(
            title: 'Elemento no encontrado',
            subtitle: 'No se pudo cargar la información del elemento.',
            icon: Icons.error_outline,
          );
        },
      ),
    );
  }

  Widget _buildItemDetail(BuildContext context, SavedItem item) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen del producto
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.productImage,
                height: 300,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 300,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_not_supported,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text('Imagen no disponible'),
                      ],
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 300,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Nombre personalizado (editable)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.label),
                      const SizedBox(width: 8),
                      Text(
                        'Nombre personalizado',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      if (!_isEditing)
                        IconButton(
                          onPressed: () => _startEditing(item),
                          icon: const Icon(Icons.edit),
                          iconSize: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_isEditing) ...[
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _saveChanges(item),
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                            ),
                            IconButton(
                              onPressed: _cancelEditing,
                              icon: const Icon(Icons.close, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      autofocus: true,
                    ),
                  ] else ...[
                    Text(
                      item.customName,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Información del producto original
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info),
                      const SizedBox(width: 8),
                      Text(
                        'Información del producto',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Título:', item.productTitle),
                  _buildInfoRow(
                    'Precio:',
                    '\$${item.productPrice.toStringAsFixed(2)}',
                  ),
                  _buildInfoRow(
                    'Categoría:',
                    item.productCategory.toUpperCase(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Descripción:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.productDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Información adicional
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.schedule),
                      const SizedBox(width: 8),
                      Text(
                        'Información adicional',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('ID del elemento:', item.id),
                  _buildInfoRow('ID del producto:', item.productId.toString()),
                  _buildInfoRow(
                    'Guardado el:',
                    _formatDateTime(item.createdAt),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _startEditing(SavedItem item) {
    _nameController.text = item.customName;
    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEditing() {
    _nameController.clear();
    setState(() {
      _isEditing = false;
    });
  }

  void _saveChanges(SavedItem item) {
    final newName = _nameController.text.trim();
    if (newName.isNotEmpty && newName != item.customName) {
      context.read<PreferenceCubit>().updateItem(
        itemId: item.id,
        newCustomName: newName,
      );
    } else {
      _cancelEditing();
    }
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
}
