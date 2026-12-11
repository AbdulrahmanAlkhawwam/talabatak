import '../../../../core/helpers/http_helper.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<List<OrderModel>> getOrders();

  Future<void> cancelOrder(int id);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final HttpHelper http;

  OrderRemoteDataSourceImpl({required this.http});

  @override
  Future<List<OrderModel>> getOrders() async {
    final response = await http.get('/order') as List;
    return response.map((e) => OrderModel.fromJson(e)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> cancelOrder(int id) => http.delete('/order/cancelled/$id');
}
