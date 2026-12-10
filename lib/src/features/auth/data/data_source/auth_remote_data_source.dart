import '../../../../core/helpers/http_helper.dart';
import '../../../home/data/models/user_model.dart';
import '../../domain/use_cases/login_uc.dart';
import '../../domain/use_cases/register_uc.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(LoginParam param);

  Future<void> logout();

  Future<bool> otp(String code);

  /// Asks for a new code; returns it when the demo server sends it back.
  Future<String?> resendCode();

  Future<UserModel> register(RegisterParam param);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final HttpHelper http;

  AuthRemoteDataSourceImpl({required this.http});

  /// The API stores numbers without the leading 0 (09… becomes 9…).
  static String _apiPhone(String phone) => phone.startsWith('0') ? phone.substring(1) : phone;

  @override
  Future<UserModel> login(LoginParam param) async {
    final response = await http.post('/login', body: {
      'phone': _apiPhone(param.phone),
      'password': param.password,
    });
    return UserModel.fromJson(response as Map<String, dynamic>);
  }

  @override
  Future<void> logout() => http.post('/logout');

  @override
  Future<bool> otp(String code) async {
    final response = await http.post('/register/otp', body: {'otp': code});
    return (response as Map<String, dynamic>)['status'] == true;
  }

  @override
  Future<String?> resendCode() async {
    final response = await http.post('/register/resend');
    return (response as Map<String, dynamic>)['otp'] as String?;
  }

  @override
  Future<UserModel> register(RegisterParam param) async {
    final response = await http.post('/register', body: {
      'first_name': param.firstName,
      'last_name': param.lastName,
      'phone': _apiPhone(param.phone),
      'password': param.password,
    });
    return UserModel.fromJson(response as Map<String, dynamic>);
  }
}
