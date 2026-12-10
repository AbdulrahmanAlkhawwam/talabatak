import 'package:get_it/get_it.dart';

import '../../features/cart/presentation/bloc/cart_bloc.dart';
import '../../features/home/data/data_source/cart_local_data_source.dart';
import '../../features/home/data/data_source/cart_remote_data_source.dart';
import '../../features/home/data/repositories/cart_repository_impl.dart';
import '../../features/home/domain/repositories/cart_repository.dart';
import '../../features/home/domain/use_cases/delete_product_uc.dart';

void initializeCartServices(GetIt sl) {
  sl
    ..registerLazySingleton<CartLocalDataSource>(() => CartLocalDataSourceImpl(database: sl()))
    ..registerLazySingleton<CartRemoteDataSource>(() => CartRemoteDataSourceImpl(http: sl()))
    ..registerLazySingleton<CartRepository>(
        () => CartRepositoryImpl(dataSource: sl(), remote: sl()))
    ..registerLazySingleton(() => DeleteProductUC(repository: sl()))
    ..registerFactory(() => CartBloc(repository: sl(), deleteProductUC: sl()));
}
