class Product {
  final int id;
  final int storeId;
  final int categoryId;
  final String name;
  final String? description;
  final String image;
  final double price;

  /// In the cart or an order: how many were ordered.
  final int quantity;

  const Product({
    required this.id,
    required this.storeId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.image,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
