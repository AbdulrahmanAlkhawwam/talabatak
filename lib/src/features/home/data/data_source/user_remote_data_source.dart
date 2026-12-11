import '../../../../core/helpers/http_helper.dart';
import '../../domain/use_cases/edit_account_uc.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<void> deleteAccount();

  Future<UserModel> editAccount(EditAccountParam param);

  Future<UserModel> getAccount();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final HttpHelper http;

  UserRemoteDataSourceImpl({required this.http});

  @override
  Future<void> deleteAccount() => http.delete('/profile');

  @override
  Future<UserModel> getAccount() async =>
      UserModel.fromJson(await http.get('/profile') as Map<String, dynamic>);

  @override
  Future<UserModel> editAccount(EditAccountParam param) async {
    final response = await http.put('/profile', body: {
      'first_name': param.firstName,
      'last_name': param.lastName,
      'latitude': param.location?.latitude,
      'longitude': param.location?.longitude,
    });
    return UserModel.fromJson(response as Map<String, dynamic>);
  }
}
