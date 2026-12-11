import '../../../../core/helpers/http_helper.dart';
import '../../../order/data/models/order_model.dart';
import '../../../product/domain/entities/product.dart';

abstract class CartRemoteDataSource {
  Future<OrderModel> createOrder(List<Product> products);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final HttpHelper http;

  CartRemoteDataSourceImpl({required this.http});

  @override
  Future<OrderModel> createOrder(List<Product> products) async {
    final response = await http.post(
      '/order',
      body: [
        for (final p in products) {'quantity': p.quantity, 'product_id': p.id},
      ],
    );
    return OrderModel.fromJson(response as Map<String, dynamic>);
  }
}
