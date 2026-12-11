import '../../../../core/helpers/http_helper.dart';
import '../../../product/data/models/product_model.dart';

abstract class FavoriteRemoteDataSource {
  Future<List<ProductModel>> getFavorites();

  Future<void> setFavorite(int id);

  Future<void> deleteFavorite(int id);
}

class FavoriteRemoteDataSourceImpl implements FavoriteRemoteDataSource {
  final HttpHelper http;

  FavoriteRemoteDataSourceImpl({required this.http});

  @override
  Future<List<ProductModel>> getFavorites() async {
    final response = await http.get('/favorite') as List<dynamic>;
    return response.map((e) => ProductModel.fromMap(e)).toList();
  }

  @override
  Future<void> setFavorite(int id) => http.post('/favorite/$id');

  @override
  Future<void> deleteFavorite(int id) => http.delete('/favorite/$id');
}
