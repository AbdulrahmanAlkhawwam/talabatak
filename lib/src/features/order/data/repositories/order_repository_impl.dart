import 'package:dartz/dartz.dart' hide Order;

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_util.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/order_repository.dart';
import '../data_source/order_remote_data_source.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource dataSource;

  OrderRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, List<Order>>> getOrders() => AppUtils.safeCall(dataSource.getOrders);

  @override
  Future<Either<Failure, void>> cancelOrder(int id) =>
      AppUtils.safeCall(() => dataSource.cancelOrder(id));
}
