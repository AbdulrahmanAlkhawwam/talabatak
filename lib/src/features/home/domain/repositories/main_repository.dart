import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../product/domain/entities/product.dart';
import '../../../shop/domain/entities/shop.dart';

abstract class MainRepository {
  Future<Either<Failure, List<Shop>>> searchStore(String text);

  Future<Either<Failure, List<Product>>> searchProduct(String text);
}
