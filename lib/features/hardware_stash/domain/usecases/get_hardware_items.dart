import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hardware_item.dart';
import '../repositories/hardware_repository.dart';

class GetHardwareItems {
  final HardwareRepository repository;

  GetHardwareItems(this.repository);

  Future<Either<Failure, List<HardwareItem>>> call() {
    return repository.getStashItems();
  }
}

class GetHardwareItemById {
  final HardwareRepository repository;

  GetHardwareItemById(this.repository);

  Future<Either<Failure, HardwareItem>> call(String id) {
    return repository.getStashItemById(id);
  }
}
