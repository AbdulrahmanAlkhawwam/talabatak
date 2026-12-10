import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/message.dart';
import '../../../../core/utils/load_status.dart';
import '../../../product/domain/entities/product.dart';
import '../../domain/use_cases/delete_favorite_uc.dart';
import '../../domain/use_cases/get_favorites_uc.dart';
import '../../domain/use_cases/set_favorite_uc.dart';

class FavoriteState {
  final LoadStatus status;
  final List<Product> favorites;
  final Message? message;

  /// Set once after a heart was tapped: true when added, false when removed.
  final bool? toggledOn;

  const FavoriteState({
    this.status = LoadStatus.loading,
    this.favorites = const [],
    this.message,
    this.toggledOn,
  });

  bool contains(int productId) => favorites.any((p) => p.id == productId);
}

sealed class FavoriteEvent {}

class FavoritesRequested extends FavoriteEvent {}

class FavoriteToggled extends FavoriteEvent {
  final Product product;

  FavoriteToggled(this.product);
}

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final GetFavoritesUC getFavoritesUC;
  final SetFavoriteUC setFavoriteUC;
  final DeleteFavoriteUC deleteFavoriteUC;

  FavoriteBloc({
    required this.getFavoritesUC,
    required this.setFavoriteUC,
    required this.deleteFavoriteUC,
  }) : super(const FavoriteState()) {
    on<FavoritesRequested>(_onRequested);
    on<FavoriteToggled>(_onToggled);
  }

  Future<void> _onRequested(FavoritesRequested event, Emitter<FavoriteState> emit) async {
    if (state.status != LoadStatus.ready) emit(const FavoriteState());
    final result = await getFavoritesUC();
    result.fold(
      (failure) => emit(FavoriteState(
        status: state.status == LoadStatus.ready ? LoadStatus.ready : LoadStatus.error,
        favorites: state.favorites,
        message: Message.fromFailure(failure),
      )),
      (favorites) => emit(FavoriteState(status: LoadStatus.ready, favorites: favorites)),
    );
  }

  /// Updates the heart at once, and puts it back if the server refuses.
  Future<void> _onToggled(FavoriteToggled event, Emitter<FavoriteState> emit) async {
    final before = state.favorites;
    final adding = !state.contains(event.product.id);
    emit(FavoriteState(
      status: LoadStatus.ready,
      favorites: adding
          ? [event.product, ...before]
          : before.where((p) => p.id != event.product.id).toList(),
      toggledOn: adding,
    ));
    final result = adding
        ? await setFavoriteUC(param: event.product.id)
        : await deleteFavoriteUC(param: event.product.id);
    result.fold(
      (failure) => emit(FavoriteState(
        status: LoadStatus.ready,
        favorites: before,
        message: Message.fromFailure(failure),
      )),
      (_) {},
    );
  }
}
