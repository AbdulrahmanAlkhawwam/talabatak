import '../../../../core/helpers/http_helper.dart';
import '../models/category_model.dart';
import '../models/shop_model.dart';

abstract class ShopRemoteDatasource {
  /// All shops, or only those of one type (such as Pizza).
  Future<List<ShopModel>> getShops(int? typeId);

  Future<ShopModel> getShop(int id);

  /// Shop types, such as Fast food or Sweets.
  Future<List<CategoryModel>> getTypes();
}

class ShopRemoteDatasourceImpl implements ShopRemoteDatasource {
  final HttpHelper http;

  ShopRemoteDatasourceImpl({required this.http});

  @override
  Future<List<ShopModel>> getShops(int? typeId) async {
    final response = await http.get(typeId == null ? '/store' : '/store/$typeId/type') as List;
    return response.map((e) => ShopModel.fromJson(e)).toList();
  }

  @override
  Future<ShopModel> getShop(int id) async =>
      ShopModel.fromJson(await http.get('/store/$id') as Map<String, dynamic>);

  @override
  Future<List<CategoryModel>> getTypes() async {
    final response = await http.get('/type') as List;
    return response.map((e) => CategoryModel.fromMap(e)).toList();
  }
}
