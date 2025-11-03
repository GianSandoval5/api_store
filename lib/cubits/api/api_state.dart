import 'package:equatable/equatable.dart';
import '../../models/models.dart';

/// Estados base para el ApiCubit
abstract class ApiState extends Equatable {
  const ApiState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class ApiInitial extends ApiState {}

/// Estado de carga
class ApiLoading extends ApiState {}

/// Estado de éxito con lista de productos
class ApiSuccess extends ApiState {
  final List<Product> products;
  final List<String> categories;

  const ApiSuccess({required this.products, required this.categories});

  @override
  List<Object?> get props => [products, categories];
}

/// Estado de error
class ApiError extends ApiState {
  final String message;
  final String? details;

  const ApiError({required this.message, this.details});

  @override
  List<Object?> get props => [message, details];
}

/// Estado para búsqueda de productos
class ApiSearchLoading extends ApiState {}

/// Estado de éxito para búsqueda
class ApiSearchSuccess extends ApiState {
  final List<Product> products;
  final String query;

  const ApiSearchSuccess({required this.products, required this.query});

  @override
  List<Object?> get props => [products, query];
}

/// Estado para detalles de un producto específico
class ApiProductDetailLoading extends ApiState {}

/// Estado de éxito para detalles de producto
class ApiProductDetailSuccess extends ApiState {
  final Product product;

  const ApiProductDetailSuccess({required this.product});

  @override
  List<Object?> get props => [product];
}
