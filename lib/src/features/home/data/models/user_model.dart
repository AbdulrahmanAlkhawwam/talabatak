import '../../domain/entities/location.dart';
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.isVerified,
    required super.phone,
    super.token,
    super.location,
    super.verificationCode,
  });

  /// Reads `{"user": {...}, "token": "..."}`; the token is missing on profile calls.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    final latitude = double.tryParse('${user['latitude']}');
    final longitude = double.tryParse('${user['longitude']}');
    return UserModel(
      id: user['id'],
      firstName: user['first_name'] ?? '',
      lastName: user['last_name'] ?? '',
      phone: int.parse('${user['phone']}'),
      isVerified: user['is_verified'] == 1 || user['is_verified'] == true,
      location: latitude == null || longitude == null
          ? null
          : LocalLocation(latitude: latitude, longitude: longitude),
      token: json['token'],
      verificationCode: json['otp'] as String?,
    );
  }
}
