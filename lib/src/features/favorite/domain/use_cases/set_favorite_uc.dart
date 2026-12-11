import 'package:dartz/dartz.dart';
import 'package:talabatak/src/core/errors/failures.dart';
import 'package:talabatak/src/core/use_case/use_case.dart';
import 'package:talabatak/src/features/favorite/domain/repositories/favorite_repository.dart';

class SetFavoriteUC extends UseCase<void, int> {
  final FavoriteRepository repository;

  SetFavoriteUC({required this.repository});

  @override
  Future<Either<Failure, void>> call({required int param}) async {
    return await repository.setFavorite(param);
  }
}
