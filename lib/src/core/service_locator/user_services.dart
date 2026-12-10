import 'package:get_it/get_it.dart';

import '../../features/home/data/data_source/user_remote_data_source.dart';
import '../../features/home/data/repositories/user_repository_impl.dart';
import '../../features/home/domain/repositories/user_repository.dart';
import '../../features/home/domain/use_cases/delete_account_uc.dart';
import '../../features/home/domain/use_cases/edit_account_uc.dart';
import '../../features/home/domain/use_cases/get_account_uc.dart';
import '../../features/home/presentation/bloc/user_bloc.dart';

void initializeUserServices(GetIt sl) {
  sl
    ..registerLazySingleton<UserRemoteDataSource>(() => UserRemoteDataSourceImpl(http: sl()))
    ..registerLazySingleton<UserRepository>(() => UserRepositoryImpl(dataSource: sl()))
    ..registerLazySingleton(() => DeleteAccountUC(repository: sl()))
    ..registerLazySingleton(() => EditAccountUC(repository: sl()))
    ..registerLazySingleton(() => GetAccountUC(repository: sl()))
    ..registerFactory(() => UserBloc(
          getAccountUC: sl(),
          editAccountUC: sl(),
          deleteAccountUC: sl(),
        ));
}
