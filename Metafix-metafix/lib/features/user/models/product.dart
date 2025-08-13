import 'package:cloud_firestore/cloud_firestore.dart';

enum ProductType { rubberized, carbonFiber, other }

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final ProductType type;
  final String? imageUrl;
  final bool isAvailable;
  final Map<String, dynamic> specifications;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.type,
    this.imageUrl,
    this.isAvailable = true,
    this.specifications = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      type: ProductType.values.firstWhere(
        (e) => e.toString() == 'ProductType.${map['type']}',
        orElse: () => ProductType.other,
      ),
      imageUrl: map['imageUrl'],
      isAvailable: map['isAvailable'] ?? true,
      specifications: Map<String, dynamic>.from(map['specifications'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'type': type.toString().split('.').last,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'specifications': specifications,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    ProductType? type,
    String? imageUrl,
    bool? isAvailable,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
