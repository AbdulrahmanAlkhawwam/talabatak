import 'package:dartz/dartz.dart' hide Order;

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_util.dart';
import '../../../order/domain/entities/order.dart';
import '../../../product/data/models/product_model.dart';
import '../../../product/domain/entities/product.dart';
import '../../domain/repositories/cart_repository.dart';
import '../data_source/cart_local_data_source.dart';
import '../data_source/cart_remote_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource dataSource;
  final CartRemoteDataSource remote;

  CartRepositoryImpl({required this.dataSource, required this.remote});

  @override
  Future<Either<Failure, void>> addToCart(Product product, int amount) =>
      AppUtils.safeCall(() => dataSource.addToCart(ProductModel.fromEntity(product), amount));

  @override
  Future<Either<Failure, List<Product>>> getCart() => AppUtils.safeCall(dataSource.getCart);

  @override
  Future<Either<Failure, Order>> createOrder() => AppUtils.safeCall(() async {
        final products = await dataSource.getCart();
        final order = await remote.createOrder(products);
        await dataSource.emptyCart();
        return order;
      });

  @override
  Future<Either<Failure, void>> deleteProduct(int id, bool allAmount) =>
      AppUtils.safeCall(() => dataSource.deleteProduct(id, allAmount));

  @override
  Future<Either<Failure, void>> clearCart() => AppUtils.safeCall(dataSource.emptyCart);
}
