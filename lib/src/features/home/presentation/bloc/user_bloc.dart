import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../../../core/utils/message.dart';
import '../../domain/entities/user.dart';
import '../../domain/use_cases/delete_account_uc.dart';
import '../../domain/use_cases/edit_account_uc.dart';
import '../../domain/use_cases/get_account_uc.dart';

class UserState {
  final LoadStatus status;
  final User? user;
  final bool saving;

  /// True only on the state right after a successful save.
  final bool saved;
  final bool deleted;
  final Message? message;

  const UserState({
    this.status = LoadStatus.loading,
    this.user,
    this.saving = false,
    this.saved = false,
    this.deleted = false,
    this.message,
  });

  UserState copyWith({
    LoadStatus? status,
    User? user,
    bool? saving,
    bool? saved,
    bool? deleted,
    Message? message,
  }) =>
      UserState(
        status: status ?? this.status,
        user: user ?? this.user,
        saving: saving ?? false,
        saved: saved ?? false,
        deleted: deleted ?? this.deleted,
        message: message,
      );
}

sealed class UserEvent {}

class ProfileRequested extends UserEvent {}

class ProfileUpdated extends UserEvent {
  final EditAccountParam param;

  ProfileUpdated(this.param);
}

class AccountDeleted extends UserEvent {}

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetAccountUC getAccountUC;
  final EditAccountUC editAccountUC;
  final DeleteAccountUC deleteAccountUC;

  UserBloc({
    required this.getAccountUC,
    required this.editAccountUC,
    required this.deleteAccountUC,
  }) : super(const UserState()) {
    on<ProfileRequested>(_onRequested);
    on<ProfileUpdated>(_onUpdated);
    on<AccountDeleted>(_onDeleted);
  }

  Future<void> _onRequested(ProfileRequested event, Emitter<UserState> emit) async {
    if (state.user == null) emit(state.copyWith(status: LoadStatus.loading));
    final result = await getAccountUC();
    result.fold(
      (failure) => emit(state.copyWith(
        status: state.user == null ? LoadStatus.error : LoadStatus.ready,
        message: Message.fromFailure(failure),
      )),
      (user) => emit(state.copyWith(status: LoadStatus.ready, user: user)),
    );
  }

  Future<void> _onUpdated(ProfileUpdated event, Emitter<UserState> emit) async {
    emit(state.copyWith(saving: true));
    final result = await editAccountUC(param: event.param);
    result.fold(
      (failure) => emit(state.copyWith(message: Message.fromFailure(failure))),
      (user) => emit(state.copyWith(status: LoadStatus.ready, user: user, saved: true)),
    );
  }

  Future<void> _onDeleted(AccountDeleted event, Emitter<UserState> emit) async {
    emit(state.copyWith(saving: true));
    final result = await deleteAccountUC();
    result.fold(
      (failure) => emit(state.copyWith(message: Message.fromFailure(failure))),
      (_) => emit(state.copyWith(deleted: true)),
    );
  }
}
