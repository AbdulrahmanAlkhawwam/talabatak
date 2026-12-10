import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_util.dart';
import '../../../shop/domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../data_source/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource datasource;

  ProductRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<Product>>> getShopProducts(int shopId) =>
      AppUtils.safeCall(() => datasource.getShopProducts(shopId));

  @override
  Future<Either<Failure, List<Category>>> getCategories() =>
      AppUtils.safeCall(datasource.getCategories);
}
