import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_util.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';
import '../data_source/shop_remote_datasource.dart';

class ShopRepositoryImpl implements ShopRepository {
  final ShopRemoteDatasource datasource;

  ShopRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<Shop>>> getShops(int? typeId) =>
      AppUtils.safeCall(() => datasource.getShops(typeId));

  @override
  Future<Either<Failure, Shop>> getShop(int id) => AppUtils.safeCall(() => datasource.getShop(id));

  @override
  Future<Either<Failure, List<Category>>> getTypes() => AppUtils.safeCall(datasource.getTypes);
}
