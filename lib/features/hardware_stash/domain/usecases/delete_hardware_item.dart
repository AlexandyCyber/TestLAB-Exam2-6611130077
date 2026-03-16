import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/hardware_repository.dart';

class DeleteHardwareItem {
  final HardwareRepository repository;

  DeleteHardwareItem(this.repository);

  Future<Either<Failure, void>> call(String id) {
    return repository.deleteStashItem(id);
  }
}
