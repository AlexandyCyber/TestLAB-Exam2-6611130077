import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hardware_item.dart';
import '../repositories/hardware_repository.dart';

class UpdateHardwareItem {
  final HardwareRepository repository;

  UpdateHardwareItem(this.repository);

  Future<Either<Failure, void>> call(HardwareItem item) {
    return repository.updateStashItem(item);
  }
}
