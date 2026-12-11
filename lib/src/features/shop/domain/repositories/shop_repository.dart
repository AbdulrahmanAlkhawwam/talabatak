import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/category.dart';
import '../entities/shop.dart';

abstract class ShopRepository {
  Future<Either<Failure, List<Shop>>> getShops(int? typeId);

  Future<Either<Failure, Shop>> getShop(int id);

  Future<Either<Failure, List<Category>>> getTypes();
}
