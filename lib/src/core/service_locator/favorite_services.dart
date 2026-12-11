import 'package:get_it/get_it.dart';

import '../../features/favorite/data/data_source/favorite_remote_data_source.dart';
import '../../features/favorite/data/repositories/favorite_repository_impl.dart';
import '../../features/favorite/domain/repositories/favorite_repository.dart';
import '../../features/favorite/domain/use_cases/delete_favorite_uc.dart';
import '../../features/favorite/domain/use_cases/get_favorites_uc.dart';
import '../../features/favorite/domain/use_cases/set_favorite_uc.dart';
import '../../features/favorite/presentation/bloc/favorite_bloc.dart';

void initializeFavoriteServices(GetIt sl) {
  sl
    ..registerLazySingleton<FavoriteRemoteDataSource>(
        () => FavoriteRemoteDataSourceImpl(http: sl()))
    ..registerLazySingleton<FavoriteRepository>(() => FavoriteRepositoryImpl(dataSource: sl()))
    ..registerLazySingleton(() => GetFavoritesUC(repository: sl()))
    ..registerLazySingleton(() => SetFavoriteUC(repository: sl()))
    ..registerLazySingleton(() => DeleteFavoriteUC(repository: sl()))
    ..registerFactory(() => FavoriteBloc(
          getFavoritesUC: sl(),
          setFavoriteUC: sl(),
          deleteFavoriteUC: sl(),
        ));
}
