import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/perfume.dart';
import '../repositories/perfume_repository.dart';

class UpdatePerfume {
  final PerfumeRepository repository;

  UpdatePerfume(this.repository);

  Future<Either<Failure, void>> call(Perfume perfume) {
    return repository.updatePerfume(perfume);
  }
}
