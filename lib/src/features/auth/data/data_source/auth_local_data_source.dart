import '../../../../core/constants/strings.dart';
import '../../../../core/helpers/storage_helper.dart';

abstract class AuthLocalDataSource {
  Future<bool> hasToken();

  Future<void> deleteToken();

  Future<void> saveToken(String token);
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final StorageHelper storage;

  AuthLocalDataSourceImpl({required this.storage});

  @override
  Future<bool> hasToken() async => (storage.getString(accessTokenKey) ?? '').isNotEmpty;

  @override
  Future<void> deleteToken() => storage.remove(accessTokenKey);

  @override
  Future<void> saveToken(String token) => storage.setString(accessTokenKey, token);
}
