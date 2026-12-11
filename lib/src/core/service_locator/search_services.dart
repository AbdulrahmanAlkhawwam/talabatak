import 'package:get_it/get_it.dart';

import '../../features/home/data/data_source/main_remote_datasource.dart';
import '../../features/home/data/repositories/main_repository_impl.dart';
import '../../features/home/domain/repositories/main_repository.dart';
import '../../features/home/presentation/bloc/search_cubit.dart';

void initializeSearchServices(GetIt sl) {
  sl
    ..registerLazySingleton<MainRemoteDatasource>(() => MainRemoteDatasourceImpl(http: sl()))
    ..registerLazySingleton<MainRepository>(() => MainRepositoryImpl(datasource: sl()))
    ..registerFactory(() => SearchCubit(repository: sl()));
}
