import 'package:dartz/dartz.dart';
import 'package:talabatak/src/core/errors/failures.dart';
import 'package:talabatak/src/core/use_case/use_case.dart';
import 'package:talabatak/src/features/shop/domain/entities/shop.dart';
import 'package:talabatak/src/features/shop/domain/repositories/shop_repository.dart';

class GetShopDetailsUC extends UseCase<Shop, int> {
  final ShopRepository repository;

  GetShopDetailsUC({required this.repository});

  @override
  Future<Either<Failure, Shop>> call({required int param}) async {
    return await repository.getShop(param);
  }
}
