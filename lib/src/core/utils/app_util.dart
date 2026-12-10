import 'dart:developer' as dev;

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../errors/exceptions.dart';
import '../errors/failures.dart';

abstract final class AppUtils {
  /// Runs [call] and turns any exception into a [Failure].
  static Future<Either<Failure, T>> safeCall<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on AppException catch (e, s) {
      dev.log(e.toString(), name: 'safeCall', error: e, stackTrace: s);
      return Left(switch (e) {
        NetworkException() => NetworkFailure(e.message),
        AuthorizationException() => AuthorizationFailure(e.message),
        ServerException(:final statusCode, :final serverMessage) =>
          ServerFailure(e.message, statusCode: statusCode, serverMessage: serverMessage),
        ParsingException() => ParsingFailure(e.message),
      });
    } on DatabaseException catch (e, s) {
      dev.log(e.toString(), name: 'safeCall', error: e, stackTrace: s);
      return Left(DatabaseFailure(e.toString()));
    } catch (e, s) {
      dev.log(e.toString(), name: 'safeCall', error: e, stackTrace: s);
      return Left(UnknownFailure(e.toString()));
    }
  }
}
