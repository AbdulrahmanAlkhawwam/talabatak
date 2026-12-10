import 'location.dart';

class User {
  final int id;
  final int phone;
  final bool isVerified;
  final String firstName;
  final String lastName;
  final LocalLocation? location;
  final String? token;

  /// The verification code, only sent back by the demo server (no SMS there).
  final String? verificationCode;

  const User({
    required this.id,
    required this.phone,
    required this.isVerified,
    required this.firstName,
    required this.lastName,
    this.token,
    this.location,
    this.verificationCode,
  });

  String get fullName => '$firstName $lastName'.trim();

  /// "SD" for Sam Demo, shown in place of a profile picture.
  String get initials => [firstName, lastName]
      .where((n) => n.isNotEmpty)
      .map((n) => n.substring(0, 1).toUpperCase())
      .join();

  /// The number as people write it: 0912345678.
  String get displayPhone => '0$phone';
}
