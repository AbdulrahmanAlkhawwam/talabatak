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
  final List<Shop> shops;

  /// null means all shops.
  final int? typeId;

  /// True while the list reloads after picking another type.
  final bool filtering;
  final Message? message;

  const CatalogState({
    this.status = LoadStatus.loading,
    this.types = const [],
    this.dishCategories = const [],
    this.shops = const [],
    this.typeId,
    this.filtering = false,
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
    emit(CatalogState(typeId: state.typeId));
    // Start all three requests at once.
    final typesFuture = shopRepository.getTypes();
    final categoriesFuture = productRepository.getCategories();
    final shopsFuture = getShopsUC(param: state.typeId);
    final types = await typesFuture;
    final categories = await categoriesFuture;
    final shops = await shopsFuture;

    final failure = [types, categories, shops].where((r) => r.isLeft()).firstOrNull;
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
      typeId: state.typeId,
    ));
  }

  Future<void> selectType(int? typeId) async {
    if (typeId == state.typeId && state.status == LoadStatus.ready) return;
    emit(_copy(typeId: typeId, setType: true, filtering: true));
    final result = await getShopsUC(param: typeId);
    if (state.typeId != typeId) return; // the user picked another type meanwhile
    result.fold(
      (failure) => emit(_copy(message: Message.fromFailure(failure))),
      (shops) => emit(_copy(shops: shops, status: LoadStatus.ready)),
    );
  }

  CatalogState _copy({
    List<Shop>? shops,
    int? typeId,
    bool setType = false,
    bool filtering = false,
    LoadStatus? status,
    Message? message,
  }) =>
      CatalogState(
        status: status ?? state.status,
        types: state.types,
        dishCategories: state.dishCategories,
        shops: shops ?? state.shops,
        typeId: setType ? typeId : state.typeId,
        filtering: filtering,
        message: message,
      );
}
