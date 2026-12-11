import 'package:get_it/get_it.dart';

import '../../features/product/data/data_source/product_remote_datasource.dart';
import '../../features/product/data/repositories/product_repository_impl.dart';
import '../../features/product/domain/repositories/product_repository.dart';

void initializeProductServices(GetIt sl) {
  sl
    ..registerLazySingleton<ProductRemoteDatasource>(() => ProductRemoteDatasourceImpl(http: sl()))
    ..registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(datasource: sl()));
}
