import 'package:equatable/equatable.dart';
import '../../models/models.dart';

/// Estados para el PreferenceCubit
abstract class PreferenceState extends Equatable {
  const PreferenceState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class PreferenceInitial extends PreferenceState {}

/// Estado de carga
class PreferenceLoading extends PreferenceState {}

/// Estado de éxito con lista de ítems guardados
class PreferenceSuccess extends PreferenceState {
  final List<SavedItem> items;

  const PreferenceSuccess({required this.items});

  @override
  List<Object?> get props => [items];
}

/// Estado de error
class PreferenceError extends PreferenceState {
  final String message;
  final String? details;

  const PreferenceError({required this.message, this.details});

  @override
  List<Object?> get props => [message, details];
}

/// Estado cuando se está guardando un ítem
class PreferenceSaving extends PreferenceState {}

/// Estado de éxito al guardar
class PreferenceSaveSuccess extends PreferenceState {
  final SavedItem item;

  const PreferenceSaveSuccess({required this.item});

  @override
  List<Object?> get props => [item];
}

/// Estado cuando se está eliminando un ítem
class PreferenceDeleting extends PreferenceState {}

/// Estado de éxito al eliminar
class PreferenceDeleteSuccess extends PreferenceState {
  final String itemId;

  const PreferenceDeleteSuccess({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}

/// Estado para mostrar detalles de un ítem específico
class PreferenceItemDetail extends PreferenceState {
  final SavedItem item;

  const PreferenceItemDetail({required this.item});

  @override
  List<Object?> get props => [item];
}

/// Estado para búsqueda de ítems guardados
class PreferenceSearchSuccess extends PreferenceState {
  final List<SavedItem> items;
  final String query;

  const PreferenceSearchSuccess({required this.items, required this.query});

  @override
  List<Object?> get props => [items, query];
}
