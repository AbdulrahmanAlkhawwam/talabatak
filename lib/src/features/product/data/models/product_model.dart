import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.storeId,
    required super.categoryId,
    required super.name,
    required super.description,
    required super.image,
    required super.price,
    required super.quantity,
  });

  /// Reads a product from the API or a cart row. Products inside an order
  /// carry the ordered amount in `pivot.quantity`.
  factory ProductModel.fromMap(Map<String, dynamic> json) => ProductModel(
        id: json['id'],
        storeId: json['store_Id'],
        categoryId: json['category_Id'],
        name: json['product_name'],
        description: json['description'],
        image: json['image'] ?? '',
        price: double.parse('${json['price']}'),
        quantity: json['pivot']?['quantity'] ?? json['quantity'] ?? 1,
      );

  factory ProductModel.fromEntity(Product product) => ProductModel(
        id: product.id,
        storeId: product.storeId,
        categoryId: product.categoryId,
        name: product.name,
        description: product.description,
        image: product.image,
        price: product.price,
        quantity: product.quantity,
      );

  Map<String, Object?> toCartRow(int amount) => {
        'id': id,
        'store_Id': storeId,
        'category_Id': categoryId,
        'product_name': name,
        'description': description,
        'image': image,
        'price': price.toString(),
        'quantity': amount,
      };
}
