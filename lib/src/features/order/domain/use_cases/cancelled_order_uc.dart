import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/use_case/use_case.dart';
import '../repositories/order_repository.dart';

class CancelledOrderUC implements UseCase<void, int> {
  final OrderRepository repository;

  CancelledOrderUC({required this.repository});

  @override
  Future<Either<Failure, void>> call({required int param}) => repository.cancelOrder(param);
}
