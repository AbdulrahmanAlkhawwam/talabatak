import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/message.dart';
import '../../../product/domain/entities/product.dart';
import '../../../shop/domain/entities/shop.dart';
import '../../domain/repositories/main_repository.dart';

enum SearchStatus { idle, searching, done, error }

class SearchState {
  final SearchStatus status;
  final String query;
  final List<Shop> shops;
  final List<Product> products;
  final Message? message;

  const SearchState({
    this.status = SearchStatus.idle,
    this.query = '',
    this.shops = const [],
    this.products = const [],
    this.message,
  });
}

/// Searches shops and dishes together, a moment after the user stops typing.
class SearchCubit extends Cubit<SearchState> {
  final MainRepository repository;
  Timer? _debounce;

  SearchCubit({required this.repository}) : super(const SearchState());

  void queryChanged(String text) {
    final query = text.trim();
    _debounce?.cancel();
    if (query.isEmpty) return emit(const SearchState());
    emit(SearchState(
        status: SearchStatus.searching,
        query: query,
        shops: state.shops,
        products: state.products));
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(query));
  }

  Future<void> retry() => _search(state.query);

  Future<void> _search(String query) async {
    final shops = await repository.searchStore(query);
    final products = await repository.searchProduct(query);
    if (isClosed || query != state.query) return; // a newer search is running
    if (shops.isLeft() || products.isLeft()) {
      final failure = shops.isLeft() ? shops : products;
      return emit(SearchState(
        status: SearchStatus.error,
        query: query,
        message: failure.fold(Message.fromFailure, (_) => null),
      ));
    }
    emit(SearchState(
      status: SearchStatus.done,
      query: query,
      shops: shops.getOrElse(() => const []),
      products: products.getOrElse(() => const []),
    ));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
