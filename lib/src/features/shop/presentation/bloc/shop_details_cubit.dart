import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/message.dart';
import '../../../../core/utils/load_status.dart';
import '../../../product/domain/entities/product.dart';
import '../../../product/domain/repositories/product_repository.dart';
import '../../domain/entities/shop.dart';
import '../../domain/use_cases/get_shop_details_uc.dart';

class ShopDetailsState {
  final LoadStatus status;
  final Shop? shop;
  final List<Product> products;

  /// Selected dish category, or null for all dishes.
  final int? categoryId;
  final Message? message;

  const ShopDetailsState({
    this.status = LoadStatus.loading,
    this.shop,
    this.products = const [],
    this.categoryId,
    this.message,
  });

  List<Product> get visibleProducts =>
      categoryId == null ? products : products.where((p) => p.categoryId == categoryId).toList();

  /// Only the categories this shop actually sells.
  Set<int> get categoryIds => products.map((p) => p.categoryId).toSet();
}

/// One shop's page. Created for each shop screen.
class ShopDetailsCubit extends Cubit<ShopDetailsState> {
  final int shopId;
  final GetShopDetailsUC getShopDetailsUC;
  final ProductRepository productRepository;

  ShopDetailsCubit({
    required this.shopId,
    required this.getShopDetailsUC,
    required this.productRepository,
    Shop? initialShop,
  }) : super(ShopDetailsState(shop: initialShop));

  Future<void> load() async {
    emit(ShopDetailsState(shop: state.shop, categoryId: state.categoryId));
    final shop = await getShopDetailsUC(param: shopId);
    final products = await productRepository.getShopProducts(shopId);
    final failure = shop.isLeft() ? shop : products;
    if (shop.isLeft() || products.isLeft()) {
      return emit(ShopDetailsState(
        status: LoadStatus.error,
        shop: state.shop,
        message: failure.fold(Message.fromFailure, (_) => null),
      ));
    }
    emit(ShopDetailsState(
      status: LoadStatus.ready,
      shop: shop.getOrElse(() => state.shop!),
      products: products.getOrElse(() => const []),
      categoryId: state.categoryId,
    ));
  }

  void selectCategory(int? id) => emit(ShopDetailsState(
        status: state.status,
        shop: state.shop,
        products: state.products,
        categoryId: id,
      ));
}
