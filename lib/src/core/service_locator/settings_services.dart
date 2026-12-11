import 'package:get_it/get_it.dart';

import '../../features/home/data/data_source/settings_local_data_source.dart';
import '../../features/home/data/repositories/settings_repository_impl.dart';
import '../../features/home/domain/repositories/settings_repository.dart';
import '../../features/home/domain/use_cases/theme_uc.dart';
import '../../features/home/presentation/bloc/theme_notifier.dart';

void initializeSettingsServices(GetIt sl) {
  sl
    ..registerLazySingleton<SettingsLocalDataSource>(
        () => SettingsLocalDataSourceImpl(storage: sl()))
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(localDataSource: sl()))
    ..registerLazySingleton(() => GetThemeUC(repository: sl()))
    ..registerLazySingleton(() => SetThemeUC(repository: sl()))
    ..registerFactory(() => ThemeNotifier(getThemeUC: sl(), setThemeUC: sl()));
}
