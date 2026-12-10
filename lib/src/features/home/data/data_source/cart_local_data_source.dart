import '../../../../core/constants/strings.dart';
import '../../../../core/helpers/database_helper.dart';
import '../../../product/data/models/product_model.dart';

/// The cart lives on the phone until the order is sent.
abstract class CartLocalDataSource {
  /// Adds [amount] of [product], or raises its quantity if it is already there.
  Future<void> addToCart(ProductModel product, int amount);

  Future<List<ProductModel>> getCart();

  Future<void> emptyCart();

  /// Lowers the quantity by one, or removes the line when [allAmount] is true
  /// or only one is left.
  Future<void> deleteProduct(int id, bool allAmount);
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final DatabaseHelper database;

  CartLocalDataSourceImpl({required this.database});

  @override
  Future<void> addToCart(ProductModel product, int amount) async {
    final rows = await database.getData(cartTable, where: 'id = ?', args: [product.id]);
    if (rows.isEmpty) {
      await database.insert(cartTable, product.toCartRow(amount));
    } else {
      final quantity = (rows.first['quantity'] as int) + amount;
      await database.update(cartTable, {'quantity': quantity}, where: 'id = ?', args: [product.id]);
    }
  }

  @override
  Future<List<ProductModel>> getCart() async {
    final rows = await database.getData(cartTable, orderBy: 'rowid');
    return rows.map(ProductModel.fromMap).toList();
  }

  @override
  Future<void> emptyCart() => database.delete(cartTable);

  @override
  Future<void> deleteProduct(int id, bool allAmount) async {
    final rows = await database.getData(cartTable, where: 'id = ?', args: [id]);
    if (rows.isEmpty) return;
    final quantity = rows.first['quantity'] as int;
    if (allAmount || quantity <= 1) {
      await database.delete(cartTable, where: 'id = ?', args: [id]);
    } else {
      await database.update(cartTable, {'quantity': quantity - 1}, where: 'id = ?', args: [id]);
    }
  }
}
