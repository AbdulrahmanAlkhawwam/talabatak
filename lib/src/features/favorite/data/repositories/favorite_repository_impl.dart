import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_util.dart';
import '../../../product/domain/entities/product.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../data_source/favorite_remote_data_source.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteRemoteDataSource dataSource;

  FavoriteRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, List<Product>>> getFavorites() =>
      AppUtils.safeCall(dataSource.getFavorites);

  @override
  Future<Either<Failure, void>> deleteFavorite(int id) =>
      AppUtils.safeCall(() => dataSource.deleteFavorite(id));

  @override
  Future<Either<Failure, void>> setFavorite(int id) =>
      AppUtils.safeCall(() => dataSource.setFavorite(id));
}
