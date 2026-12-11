import 'package:get_it/get_it.dart';

import '../../features/shop/data/data_source/shop_remote_datasource.dart';
import '../../features/shop/data/repositories/shop_repository_impl.dart';
import '../../features/shop/domain/repositories/shop_repository.dart';
import '../../features/shop/domain/use_cases/get_shop_details_uc.dart';
import '../../features/shop/domain/use_cases/get_shops_uc.dart';
import '../../features/shop/presentation/bloc/catalog_cubit.dart';

void initializeShopServices(GetIt sl) {
  sl
    ..registerLazySingleton<ShopRemoteDatasource>(() => ShopRemoteDatasourceImpl(http: sl()))
    ..registerLazySingleton<ShopRepository>(() => ShopRepositoryImpl(datasource: sl()))
    ..registerLazySingleton(() => GetShopDetailsUC(repository: sl()))
    ..registerLazySingleton(() => GetShopsUC(repository: sl()))
    ..registerFactory(() => CatalogCubit(
          shopRepository: sl(),
          productRepository: sl(),
          getShopsUC: sl(),
        ));
}
