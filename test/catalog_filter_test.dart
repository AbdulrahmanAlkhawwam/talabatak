import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak/src/core/errors/failures.dart';
import 'package:talabatak/src/core/utils/load_status.dart';
import 'package:talabatak/src/features/product/domain/entities/product.dart';
import 'package:talabatak/src/features/product/domain/repositories/product_repository.dart';
import 'package:talabatak/src/features/shop/domain/entities/category.dart';
import 'package:talabatak/src/features/shop/domain/entities/shop.dart';
import 'package:talabatak/src/features/shop/domain/repositories/shop_repository.dart';
import 'package:talabatak/src/features/shop/domain/use_cases/get_shops_uc.dart';
import 'package:talabatak/src/features/shop/presentation/bloc/catalog_cubit.dart';

Shop _shop(int id, String name) =>
    Shop(id: id, name: name, description: '', imagePath: '', address: '', isOpen: true);

/// The same shops and types as the demo API.
final _shops = {
  1: _shop(1, 'Burger Corner'),
  2: _shop(2, 'Sweet Oven'),
  3: _shop(3, 'Sakura Rolls'),
  4: _shop(4, 'Napoli Slice'),
  5: _shop(5, 'Ember Grill'),
  6: _shop(6, 'Fresh Press'),
};
const _byType = {
  1: [1, 4], // Fast food
  2: [2], // Sweets
  6: [1, 2, 6], // Drinks
};

class _FakeShops implements ShopRepository {
  final requested = <int?>[];

  /// Per type, how long the answer takes (to test a slow answer arriving late).
  final delays = <int?, Duration>{};
  int? failFor;

  @override
  Future<Either<Failure, List<Shop>>> getShops(int? typeId) async {
    requested.add(typeId);
    await Future.delayed(delays[typeId] ?? Duration.zero);
    if (typeId != null && typeId == failFor) return const Left(NetworkFailure('offline'));
    final ids = typeId == null ? _shops.keys : (_byType[typeId] ?? const []);
    return Right([for (final id in ids) _shops[id]!]);
  }

  @override
  Future<Either<Failure, List<Category>>> getTypes() async => const Right([
        Category(id: 1, name: 'Fast food'),
        Category(id: 2, name: 'Sweets'),
        Category(id: 6, name: 'Drinks'),
      ]);

  @override
  Future<Either<Failure, Shop>> getShop(int id) async => Right(_shops[id]!);
}

class _FakeProducts implements ProductRepository {
  @override
  Future<Either<Failure, List<Category>>> getCategories() async => const Right([]);

  @override
  Future<Either<Failure, List<Product>>> getShopProducts(int shopId) async => const Right([]);
}

void main() {
  late _FakeShops shops;
  late CatalogCubit cubit;

  setUp(() async {
    shops = _FakeShops();
    cubit = CatalogCubit(
      shopRepository: shops,
      productRepository: _FakeProducts(),
      getShopsUC: GetShopsUC(repository: shops),
    );
    await cubit.load();
  });

  tearDown(() => cubit.close());

  List<String> names() => cubit.state.shops.map((s) => s.name).toList();

  test('starts with every shop and the shop types', () {
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.typeId, isNull);
    expect(names(), hasLength(6));
    expect(cubit.state.types.map((t) => t.name), ['Fast food', 'Sweets', 'Drinks']);
  });

  test('picking a type shows only its shops, and All brings them back', () async {
    await cubit.selectType(1);
    expect(cubit.state.typeId, 1);
    expect(names(), ['Burger Corner', 'Napoli Slice']);
    expect(cubit.state.filtering, isFalse);

    await cubit.selectType(6);
    expect(names(), ['Burger Corner', 'Sweet Oven', 'Fresh Press']);

    await cubit.selectType(null);
    expect(cubit.state.typeId, isNull);
    expect(names(), hasLength(6));
  });

  test('shows a loading line while the filtered list loads', () async {
    shops.delays[2] = const Duration(milliseconds: 30);
    final pending = cubit.selectType(2);
    expect(cubit.state.typeId, 2);
    expect(cubit.state.filtering, isTrue);
    await pending;
    expect(cubit.state.filtering, isFalse);
    expect(names(), ['Sweet Oven']);
  });

  test('a slow answer for an earlier pick does not replace the latest pick', () async {
    shops.delays[1] = const Duration(milliseconds: 60);
    final slow = cubit.selectType(1);
    await cubit.selectType(2);
    await slow;
    expect(cubit.state.typeId, 2);
    expect(names(), ['Sweet Oven']);
  });

  test('picking the same type again does not reload', () async {
    await cubit.selectType(1);
    final before = shops.requested.length;
    await cubit.selectType(1);
    expect(shops.requested.length, before);
  });

  test('a failed filter keeps the pick, clears the old shops and can be retried', () async {
    await cubit.selectType(1);
    shops.failFor = 2;
    await cubit.selectType(2);
    expect(cubit.state.typeId, 2);
    expect(cubit.state.filterFailed, isTrue);
    expect(cubit.state.message, isNotNull);
    expect(cubit.state.shops, isEmpty, reason: 'no Fast food shops left under Sweets');
    expect(cubit.state.filtering, isFalse);

    shops.failFor = null;
    await cubit.retryFilter();
    expect(cubit.state.filterFailed, isFalse);
    expect(names(), ['Sweet Oven']);
  });

  test('Home keeps every shop while a type is picked', () async {
    await cubit.selectType(2);
    expect(names(), ['Sweet Oven']);
    expect(cubit.state.allShops, hasLength(6));
    await cubit.load();
    expect(cubit.state.allShops, hasLength(6));
    expect(names(), ['Sweet Oven']);
  });

  test('All shows every shop without asking the server again', () async {
    await cubit.selectType(2);
    final before = shops.requested.length;
    await cubit.selectType(null);
    expect(names(), hasLength(6));
    expect(shops.requested.length, before);
  });

  test('reloading keeps the picked type', () async {
    await cubit.selectType(1);
    await cubit.load();
    expect(shops.requested.last, 1);
    expect(names(), ['Burger Corner', 'Napoli Slice']);
  });
}
