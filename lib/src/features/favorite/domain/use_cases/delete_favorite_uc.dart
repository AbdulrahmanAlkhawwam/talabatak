import 'package:dartz/dartz.dart';
import 'package:talabatak/src/core/errors/failures.dart';
import 'package:talabatak/src/core/use_case/use_case.dart';
import 'package:talabatak/src/features/favorite/domain/repositories/favorite_repository.dart';

class DeleteFavoriteUC extends UseCase<void, int> {
  final FavoriteRepository repository;

  DeleteFavoriteUC({required this.repository});

  @override
  Future<Either<Failure, void>> call({required int param}) async {
    return await repository.deleteFavorite(param);
  }
}
