import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';

part 'saved_item.g.dart';

/// Modelo que representa un ítem guardado localmente
@HiveType(typeId: 0)
class SavedItem extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String customName;

  @HiveField(2)
  final int productId;

  @HiveField(3)
  final String productTitle;

  @HiveField(4)
  final double productPrice;

  @HiveField(5)
  final String productImage;

  @HiveField(6)
  final String productDescription;

  @HiveField(7)
  final String productCategory;

  @HiveField(8)
  final DateTime createdAt;

  const SavedItem({
    required this.id,
    required this.customName,
    required this.productId,
    required this.productTitle,
    required this.productPrice,
    required this.productImage,
    required this.productDescription,
    required this.productCategory,
    required this.createdAt,
  });

  /// Factory constructor para crear desde un Product
  factory SavedItem.fromProduct({
    required String id,
    required String customName,
    required int productId,
    required String productTitle,
    required double productPrice,
    required String productImage,
    required String productDescription,
    required String productCategory,
  }) {
    return SavedItem(
      id: id,
      customName: customName,
      productId: productId,
      productTitle: productTitle,
      productPrice: productPrice,
      productImage: productImage,
      productDescription: productDescription,
      productCategory: productCategory,
      createdAt: DateTime.now(),
    );
  }

  /// Crea una copia con valores modificados
  SavedItem copyWith({
    String? id,
    String? customName,
    int? productId,
    String? productTitle,
    double? productPrice,
    String? productImage,
    String? productDescription,
    String? productCategory,
    DateTime? createdAt,
  }) {
    return SavedItem(
      id: id ?? this.id,
      customName: customName ?? this.customName,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productPrice: productPrice ?? this.productPrice,
      productImage: productImage ?? this.productImage,
      productDescription: productDescription ?? this.productDescription,
      productCategory: productCategory ?? this.productCategory,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    customName,
    productId,
    productTitle,
    productPrice,
    productImage,
    productDescription,
    productCategory,
    createdAt,
  ];
}
