import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../errors/failures.dart';
import '../localization/keys.g.dart';

/// A message ready to show to the user, built from a [Failure].
///
/// When the server sent its own explanation (for example "Wrong phone number
/// or password") that text is shown; otherwise a translated general message
/// that matches the kind of failure.
class Message extends Equatable {
  final String text;
  final int? statusCode;

  const Message(this.text, {this.statusCode});

  factory Message.fromFailure(Failure failure) => switch (failure) {
        NetworkFailure() => Message(LocaleKeys.errors_no_connection.tr()),
        AuthorizationFailure() => Message(LocaleKeys.errors_session_expired.tr(), statusCode: 401),
        ServerFailure(:final statusCode, :final serverMessage) => Message(
            serverMessage ?? _forStatus(statusCode),
            statusCode: statusCode,
          ),
        _ => Message(LocaleKeys.errors_generic.tr()),
      };

  static String _forStatus(int? code) => switch (code) {
        400 || 422 => LocaleKeys.errors_bad_input.tr(),
        404 => LocaleKeys.errors_not_found.tr(),
        final int c when c >= 500 => LocaleKeys.errors_server.tr(),
        _ => LocaleKeys.errors_generic.tr(),
      };

  @override
  String toString() => text;

  @override
  List<Object?> get props => [text, statusCode];
}
