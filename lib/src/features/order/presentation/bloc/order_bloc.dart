import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/message.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/entities/order.dart';
import '../../domain/use_cases/cancelled_order_uc.dart';
import '../../domain/use_cases/get_orders_uc.dart';

class OrderState {
  final LoadStatus status;
  final List<Order> orders;

  /// The order being cancelled right now.
  final int? cancellingId;

  /// Set once, right after an order was cancelled.
  final bool cancelled;
  final Message? message;

  const OrderState({
    this.status = LoadStatus.loading,
    this.orders = const [],
    this.cancellingId,
    this.cancelled = false,
    this.message,
  });

  Order? byId(int id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }
}

sealed class OrderEvent {}

class OrdersRequested extends OrderEvent {}

class OrderCancelled extends OrderEvent {
  final int id;

  OrderCancelled(this.id);
}

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetOrdersUc getOrdersUc;
  final CancelledOrderUC cancelledOrderUC;

  OrderBloc({required this.getOrdersUc, required this.cancelledOrderUC})
      : super(const OrderState()) {
    on<OrdersRequested>(_onRequested);
    on<OrderCancelled>(_onCancelled);
  }

  Future<void> _onRequested(OrdersRequested event, Emitter<OrderState> emit) async {
    if (state.status != LoadStatus.ready) emit(const OrderState());
    final result = await getOrdersUc();
    result.fold(
      (failure) => emit(OrderState(
        status: state.status == LoadStatus.ready ? LoadStatus.ready : LoadStatus.error,
        orders: state.orders,
        message: Message.fromFailure(failure),
      )),
      (orders) => emit(OrderState(status: LoadStatus.ready, orders: orders)),
    );
  }

  Future<void> _onCancelled(OrderCancelled event, Emitter<OrderState> emit) async {
    emit(OrderState(status: state.status, orders: state.orders, cancellingId: event.id));
    final result = await cancelledOrderUC(param: event.id);
    await result.fold(
      (failure) async => emit(OrderState(
        status: state.status,
        orders: state.orders,
        message: Message.fromFailure(failure),
      )),
      (_) async {
        final refreshed = await getOrdersUc();
        emit(OrderState(
          status: LoadStatus.ready,
          orders: refreshed.getOrElse(() => state.orders),
          cancelled: true,
        ));
      },
    );
  }
}
