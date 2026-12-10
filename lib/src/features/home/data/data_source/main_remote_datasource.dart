import '../../../../core/helpers/http_helper.dart';
import '../../../product/data/models/product_model.dart';
import '../../../shop/data/models/shop_model.dart';

/// Search across all shops and dishes.
abstract class MainRemoteDatasource {
  Future<List<ShopModel>> searchStore(String text);

  Future<List<ProductModel>> searchProduct(String text);
}

class MainRemoteDatasourceImpl implements MainRemoteDatasource {
  final HttpHelper http;

  MainRemoteDatasourceImpl({required this.http});

  @override
  Future<List<ShopModel>> searchStore(String text) async {
    final response = await http.post('/store/search', body: {'store_name': text}) as List;
    return response.map((e) => ShopModel.fromJson(e)).toList();
  }

  @override
  Future<List<ProductModel>> searchProduct(String text) async {
    final response = await http.post('/product/search', body: {'product_name': text}) as List;
    return response.map((e) => ProductModel.fromMap(e)).toList();
  }
}
