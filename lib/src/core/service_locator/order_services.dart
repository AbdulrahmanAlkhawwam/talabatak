import 'package:get_it/get_it.dart';

import '../../features/order/data/data_source/order_remote_data_source.dart';
import '../../features/order/data/repositories/order_repository_impl.dart';
import '../../features/order/domain/repositories/order_repository.dart';
import '../../features/order/domain/use_cases/cancelled_order_uc.dart';
import '../../features/order/domain/use_cases/get_orders_uc.dart';
import '../../features/order/presentation/bloc/order_bloc.dart';

void initializeOrderServices(GetIt sl) {
  sl
    ..registerLazySingleton<OrderRemoteDataSource>(() => OrderRemoteDataSourceImpl(http: sl()))
    ..registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(dataSource: sl()))
    ..registerLazySingleton(() => GetOrdersUc(repository: sl()))
    ..registerLazySingleton(() => CancelledOrderUC(repository: sl()))
    ..registerFactory(() => OrderBloc(getOrdersUc: sl(), cancelledOrderUC: sl()));
}
