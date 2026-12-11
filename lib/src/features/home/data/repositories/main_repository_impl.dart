import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_util.dart';
import '../../../product/domain/entities/product.dart';
import '../../../shop/domain/entities/shop.dart';
import '../../domain/repositories/main_repository.dart';
import '../data_source/main_remote_datasource.dart';

class MainRepositoryImpl implements MainRepository {
  final MainRemoteDatasource datasource;

  MainRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<Shop>>> searchStore(String text) =>
      AppUtils.safeCall(() => datasource.searchStore(text));

  @override
  Future<Either<Failure, List<Product>>> searchProduct(String text) =>
      AppUtils.safeCall(() => datasource.searchProduct(text));
}
