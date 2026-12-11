import 'package:easy_localization/easy_localization.dart';

import '../localization/keys.g.dart';

/// Form validators. Each returns an error to show, or null when the value is fine.
abstract final class Validators {
  /// Syrian mobile numbers: 09 followed by 8 digits.
  static final _phone = RegExp(r'^09\d{8}$');

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return LocaleKeys.auth_validate_phone_empty.tr();
    if (!_phone.hasMatch(v)) return LocaleKeys.auth_validate_phone_format.tr();
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return LocaleKeys.auth_validate_password_empty.tr();
    if (v.length < 8 || v.length > 20) return LocaleKeys.auth_validate_password_length.tr();
    return null;
  }

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return LocaleKeys.auth_validate_name_empty.tr();
    if (v.length < 2 || v.length > 20) return LocaleKeys.auth_validate_name_length.tr();
    return null;
  }
}
