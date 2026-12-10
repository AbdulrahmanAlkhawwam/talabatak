import '../../../product/data/models/product_model.dart';
import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.status,
    required super.price,
    required super.createdAt,
    required super.updatedAt,
    super.products,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'],
        price: double.parse('${json['total_price']}'),
        status: OrderStatus.parse('${json['status']}'),
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        products: [
          for (final p in (json['products'] as List? ?? const [])) ProductModel.fromMap(p),
        ],
      );
}
