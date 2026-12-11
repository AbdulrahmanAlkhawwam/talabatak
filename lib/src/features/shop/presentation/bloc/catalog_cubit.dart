import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/message.dart';
import '../../../../core/utils/load_status.dart';
import '../../../product/domain/repositories/product_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/shop_repository.dart';
import '../../domain/use_cases/get_shops_uc.dart';

class CatalogState {
  final LoadStatus status;

  /// Shop types, such as Pizza, used to filter shops.
  final List<Category> types;

  /// Dish categories, such as Desserts, used on a shop's menu.
  final List<Category> dishCategories;

  /// The shops of the picked type (the Shops tab).
  final List<Shop> shops;

  /// Every shop, whatever type is picked (the Home tab).
  final List<Shop> allShops;

  /// null means all shops.
  final int? typeId;

  /// True while the list reloads after picking another type.
  final bool filtering;

  /// True when loading the picked type's shops failed; [message] says why.
  final bool filterFailed;
  final Message? message;

  const CatalogState({
    this.status = LoadStatus.loading,
    this.types = const [],
    this.dishCategories = const [],
    this.shops = const [],
    this.allShops = const [],
    this.typeId,
    this.filtering = false,
    this.filterFailed = false,
    this.message,
  });

  String? dishCategoryName(int id) {
    for (final c in dishCategories) {
      if (c.id == id) return c.name;
    }
    return null;
  }
}

/// The shops and their types, shared by the Home and Shops tabs.
class CatalogCubit extends Cubit<CatalogState> {
  final ShopRepository shopRepository;
  final ProductRepository productRepository;
  final GetShopsUC getShopsUC;

  CatalogCubit({
    required this.shopRepository,
    required this.productRepository,
    required this.getShopsUC,
  }) : super(const CatalogState());

  Future<void> load() async {
    final typeId = state.typeId;
    emit(CatalogState(typeId: typeId));
    // Start the requests at once.
    final typesFuture = shopRepository.getTypes();
    final categoriesFuture = productRepository.getCategories();
    final allFuture = getShopsUC(param: null);
    final typedFuture = typeId == null ? allFuture : getShopsUC(param: typeId);
    final types = await typesFuture;
    final categories = await categoriesFuture;
    final all = await allFuture;
    final shops = await typedFuture;
    if (state.typeId != typeId) return; // a type was picked meanwhile; it loads its own list

    final failure = [types, categories, all, shops].where((r) => r.isLeft()).firstOrNull;
    if (failure != null) {
      return emit(CatalogState(
        status: LoadStatus.error,
        typeId: state.typeId,
        message: failure.fold(Message.fromFailure, (_) => null),
      ));
    }
    emit(CatalogState(
      status: LoadStatus.ready,
      types: types.getOrElse(() => const []),
      dishCategories: categories.getOrElse(() => const []),
      shops: shops.getOrElse(() => const []),
      allShops: all.getOrElse(() => const []),
      typeId: typeId,
    ));
  }

  Future<void> selectType(int? typeId) async {
    if (typeId == state.typeId && state.status == LoadStatus.ready && !state.filterFailed) return;
    // "All" needs no request once every shop is loaded.
    if (typeId == null && state.status == LoadStatus.ready && state.allShops.isNotEmpty) {
      return emit(_copy(typeId: null, setType: true, shops: state.allShops));
    }
    return _fetch(typeId);
  }

  /// Tries the picked type again after a failure.
  Future<void> retryFilter() => state.status == LoadStatus.ready ? _fetch(state.typeId) : load();

  Future<void> _fetch(int? typeId) async {
    emit(_copy(typeId: typeId, setType: true, filtering: true));
    final result = await getShopsUC(param: typeId);
    if (state.typeId != typeId) return; // the user picked another type meanwhile
    result.fold(
      // Don't leave the previous type's shops under the new chip.
      (failure) => emit(_copy(
        shops: const [],
        filterFailed: true,
        message: Message.fromFailure(failure),
      )),
      (shops) => emit(_copy(shops: shops, status: LoadStatus.ready)),
    );
  }

  CatalogState _copy({
    List<Shop>? shops,
    int? typeId,
    bool setType = false,
    bool filtering = false,
    bool filterFailed = false,
    LoadStatus? status,
    Message? message,
  }) =>
      CatalogState(
        status: status ?? state.status,
        types: state.types,
        dishCategories: state.dishCategories,
        shops: shops ?? state.shops,
        allShops: state.allShops,
        typeId: setType ? typeId : state.typeId,
        filtering: filtering,
        filterFailed: filterFailed,
        message: message,
      );
}
