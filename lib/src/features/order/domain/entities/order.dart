import '../../../product/domain/entities/product.dart';

enum OrderStatus {
  pending,
  completed,
  cancelled;

  static OrderStatus parse(String value) => switch (value.toUpperCase()) {
        'COMPLETED' => completed,
        'CANCELLED' => cancelled,
        _ => pending,
      };
}

class Order {
  final int id;
  final OrderStatus status;
  final double price;
  final List<Product> products;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    required this.status,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
    this.products = const [],
  });

  int get itemCount => products.fold(0, (sum, p) => sum + p.quantity);
}
