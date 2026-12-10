import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/use_case/use_case.dart';
import '../repositories/auth_repository.dart';

/// Sends a new verification code. The demo server returns it.
class ResendCodeUC extends UseCaseNoParam<String?> {
  final AuthRepository repository;

  ResendCodeUC({required this.repository});

  @override
  Future<Either<Failure, String?>> call() => repository.resendCode();
}
