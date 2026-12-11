import '../../../../core/helpers/http_helper.dart';
import '../../../shop/data/models/category_model.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDatasource {
  Future<List<ProductModel>> getShopProducts(int shopId);

  /// Dish categories, such as Meals or Desserts.
  Future<List<CategoryModel>> getCategories();
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final HttpHelper http;

  ProductRemoteDatasourceImpl({required this.http});

  @override
  Future<List<ProductModel>> getShopProducts(int shopId) async {
    final response = await http.get('/product/$shopId/store') as List;
    return response.map((e) => ProductModel.fromMap(e)).toList();
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await http.get('/category') as List;
    return response.map((e) => CategoryModel.fromMap(e)).toList();
  }
}
