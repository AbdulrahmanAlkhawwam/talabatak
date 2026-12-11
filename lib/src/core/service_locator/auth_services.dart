import 'package:get_it/get_it.dart';

import '../../features/auth/data/data_source/auth_local_data_source.dart';
import '../../features/auth/data/data_source/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/use_cases/check_token_uc.dart';
import '../../features/auth/domain/use_cases/delete_token_uc.dart';
import '../../features/auth/domain/use_cases/login_uc.dart';
import '../../features/auth/domain/use_cases/logout_uc.dart';
import '../../features/auth/domain/use_cases/otp_uc.dart';
import '../../features/auth/domain/use_cases/register_uc.dart';
import '../../features/auth/domain/use_cases/resend_code_uc.dart';
import '../../features/auth/domain/use_cases/save_token_uc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

void initializeAuthServices(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(http: sl()))
    ..registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSourceImpl(storage: sl()))
    ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(dataSource: sl(), storage: sl()))
    ..registerLazySingleton(() => CheckTokenUC(repository: sl()))
    ..registerLazySingleton(() => DeleteTokenUC(repository: sl()))
    ..registerLazySingleton(() => LoginUC(repository: sl()))
    ..registerLazySingleton(() => LogoutUC(repository: sl()))
    ..registerLazySingleton(() => OtpUC(repository: sl()))
    ..registerLazySingleton(() => ResendCodeUC(repository: sl()))
    ..registerLazySingleton(() => RegisterUC(repository: sl()))
    ..registerLazySingleton(() => SaveTokenUC(repository: sl()))
    ..registerFactory(() => AuthBloc(
          checkTokenUC: sl(),
          deleteTokenUC: sl(),
          saveTokenUC: sl(),
          loginUC: sl(),
          logoutUC: sl(),
          otpUC: sl(),
          resendCodeUC: sl(),
          registerUC: sl(),
          getAccountUC: sl(),
          cartRepository: sl(),
        ));
}
