import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/message.dart';
import '../../../home/domain/entities/user.dart';
import '../../../home/domain/repositories/cart_repository.dart';
import '../../../home/domain/use_cases/get_account_uc.dart';
import '../../domain/use_cases/check_token_uc.dart';
import '../../domain/use_cases/delete_token_uc.dart';
import '../../domain/use_cases/login_uc.dart';
import '../../domain/use_cases/logout_uc.dart';
import '../../domain/use_cases/otp_uc.dart';
import '../../domain/use_cases/register_uc.dart';
import '../../domain/use_cases/resend_code_uc.dart';
import '../../domain/use_cases/save_token_uc.dart';

enum AuthStatus { checking, signedOut, unverified, signedIn }

class AuthState {
  final AuthStatus status;
  final User? user;

  /// A login, sign-up or code check is waiting for the server.
  final bool submitting;

  /// Set once, on the state that reports a failure.
  final Message? message;

  /// Set once, when a code was sent: [demoCode] holds it if the demo server
  /// sent it back (it sends no text messages).
  final bool codeSent;
  final String? demoCode;

  const AuthState({
    this.status = AuthStatus.checking,
    this.user,
    this.submitting = false,
    this.message,
    this.codeSent = false,
    this.demoCode,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    bool? submitting,
    Message? message,
    bool codeSent = false,
    String? demoCode,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        submitting: submitting ?? false,
        message: message,
        codeSent: codeSent,
        demoCode: demoCode,
      );
}

sealed class AuthEvent {}

class AuthStarted extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final LoginParam param;

  LoginRequested(this.param);
}

class RegisterRequested extends AuthEvent {
  final RegisterParam param;

  RegisterRequested(this.param);
}

class OtpSubmitted extends AuthEvent {
  final String code;

  OtpSubmitted(this.code);
}

class CodeResendRequested extends AuthEvent {}

class LogoutRequested extends AuthEvent {}

/// The account was deleted, or the server no longer accepts the saved login.
class SessionEnded extends AuthEvent {}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final CheckTokenUC checkTokenUC;
  final DeleteTokenUC deleteTokenUC;
  final SaveTokenUC saveTokenUC;
  final LoginUC loginUC;
  final LogoutUC logoutUC;
  final OtpUC otpUC;
  final ResendCodeUC resendCodeUC;
  final RegisterUC registerUC;
  final GetAccountUC getAccountUC;

  /// The cart is kept on the phone, so it is emptied when the user leaves.
  final CartRepository cartRepository;

  AuthBloc({
    required this.checkTokenUC,
    required this.deleteTokenUC,
    required this.saveTokenUC,
    required this.loginUC,
    required this.logoutUC,
    required this.otpUC,
    required this.resendCodeUC,
    required this.registerUC,
    required this.getAccountUC,
    required this.cartRepository,
  }) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<OtpSubmitted>(_onOtp);
    on<CodeResendRequested>(_onResend);
    on<LogoutRequested>(_onLogout);
    on<SessionEnded>(_onSessionEnded);
  }

  /// A saved token is only trusted after the server accepts it, so a stale
  /// login or an unverified account doesn't open the app.
  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final hasToken = (await checkTokenUC()).getOrElse(() => false);
    if (!hasToken) return emit(const AuthState(status: AuthStatus.signedOut));

    final account = await getAccountUC();
    await account.fold(
      (failure) async {
        if (failure is AuthorizationFailure ||
            (failure is ServerFailure && failure.statusCode == 401)) {
          await deleteTokenUC();
          emit(const AuthState(status: AuthStatus.signedOut));
        } else {
          // Offline: open the app; its screens offer to try again.
          emit(const AuthState(status: AuthStatus.signedIn));
        }
      },
      (user) async => emit(AuthState(
        status: user.isVerified ? AuthStatus.signedIn : AuthStatus.unverified,
        user: user,
      )),
    );
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(submitting: true));
    final result = await loginUC(param: event.param);
    await result.fold(
      (failure) async => emit(state.copyWith(message: Message.fromFailure(failure))),
      (user) => _signIn(user, emit),
    );
  }

  Future<void> _onRegister(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(submitting: true));
    final result = await registerUC(param: event.param);
    await result.fold(
      (failure) async => emit(state.copyWith(message: Message.fromFailure(failure))),
      (user) => _signIn(user, emit),
    );
  }

  /// Saves the token before changing screens, so the first requests carry it.
  Future<void> _signIn(User user, Emitter<AuthState> emit) async {
    await saveTokenUC(param: user.token ?? '');
    emit(AuthState(
      status: user.isVerified ? AuthStatus.signedIn : AuthStatus.unverified,
      user: user,
      codeSent: !user.isVerified,
      demoCode: user.verificationCode,
    ));
  }

  Future<void> _onOtp(OtpSubmitted event, Emitter<AuthState> emit) async {
    emit(state.copyWith(submitting: true));
    final result = await otpUC(param: event.code);
    result.fold(
      // A wrong code keeps the user on the code screen.
      (failure) => emit(state.copyWith(message: Message.fromFailure(failure))),
      (ok) => emit(state.copyWith(status: ok ? AuthStatus.signedIn : null)),
    );
  }

  Future<void> _onResend(CodeResendRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(submitting: true));
    final result = await resendCodeUC();
    result.fold(
      (failure) => emit(state.copyWith(message: Message.fromFailure(failure))),
      (code) => emit(state.copyWith(codeSent: true, demoCode: code)),
    );
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(submitting: true));
    await logoutUC(); // Signing out locally works even if the server can't be reached.
    await deleteTokenUC();
    await cartRepository.clearCart();
    emit(const AuthState(status: AuthStatus.signedOut));
  }

  Future<void> _onSessionEnded(SessionEnded event, Emitter<AuthState> emit) async {
    await deleteTokenUC();
    await cartRepository.clearCart();
    emit(const AuthState(status: AuthStatus.signedOut));
  }
}
