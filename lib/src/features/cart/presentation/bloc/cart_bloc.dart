import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/message.dart';
import '../../../home/domain/repositories/cart_repository.dart';
import '../../../home/domain/use_cases/delete_product_uc.dart';
import '../../../order/domain/entities/order.dart';
import '../../../product/domain/entities/product.dart';

class CartState {
  final List<Product> items;
  final bool loading;
  final bool placingOrder;

  /// Set once, on the state right after an order was sent.
  final Order? placedOrder;
  final Message? message;

  const CartState({
    this.items = const [],
    this.loading = true,
    this.placingOrder = false,
    this.placedOrder,
    this.message,
  });

  int get count => items.fold(0, (sum, p) => sum + p.quantity);

  double get total => items.fold(0, (sum, p) => sum + p.total);

  int quantityOf(int productId) {
    for (final p in items) {
      if (p.id == productId) return p.quantity;
    }
    return 0;
  }
}

sealed class CartEvent {}

class CartRequested extends CartEvent {}

class CartItemAdded extends CartEvent {
  final Product product;
  final int amount;

  CartItemAdded(this.product, {this.amount = 1});
}

/// Lowers the amount by one, or removes the line when [all] is true.
class CartItemRemoved extends CartEvent {
  final int productId;
  final bool all;

  CartItemRemoved(this.productId, {this.all = false});
}

class OrderPlaced extends CartEvent {}

class CartCleared extends CartEvent {}

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository repository;
  final DeleteProductUC deleteProductUC;

  CartBloc({required this.repository, required this.deleteProductUC}) : super(const CartState()) {
    on<CartRequested>((_, emit) => _reload(emit));
    on<CartItemAdded>(_onAdded);
    on<CartItemRemoved>(_onRemoved);
    on<OrderPlaced>(_onOrderPlaced);
    on<CartCleared>(_onCleared);
  }

  Future<void> _reload(Emitter<CartState> emit, {Order? placedOrder}) async {
    final result = await repository.getCart();
    result.fold(
      (failure) => emit(
          CartState(items: state.items, loading: false, message: Message.fromFailure(failure))),
      (items) => emit(CartState(items: items, loading: false, placedOrder: placedOrder)),
    );
  }

  Future<void> _onAdded(CartItemAdded event, Emitter<CartState> emit) async {
    final result = await repository.addToCart(event.product, event.amount);
    await result.fold(
      (failure) async => emit(
          CartState(items: state.items, loading: false, message: Message.fromFailure(failure))),
      (_) => _reload(emit),
    );
  }

  Future<void> _onRemoved(CartItemRemoved event, Emitter<CartState> emit) async {
    final result = await deleteProductUC(
      param: DeleteProductParam(id: event.productId, allAmount: event.all),
    );
    await result.fold(
      (failure) async => emit(
          CartState(items: state.items, loading: false, message: Message.fromFailure(failure))),
      (_) => _reload(emit),
    );
  }

  Future<void> _onOrderPlaced(OrderPlaced event, Emitter<CartState> emit) async {
    if (state.items.isEmpty || state.placingOrder) return;
    emit(CartState(items: state.items, loading: false, placingOrder: true));
    final result = await repository.createOrder();
    await result.fold(
      (failure) async => emit(
          CartState(items: state.items, loading: false, message: Message.fromFailure(failure))),
      (order) => _reload(emit, placedOrder: order),
    );
  }

  Future<void> _onCleared(CartCleared event, Emitter<CartState> emit) async {
    await repository.clearCart();
    emit(const CartState(loading: false));
  }
}
