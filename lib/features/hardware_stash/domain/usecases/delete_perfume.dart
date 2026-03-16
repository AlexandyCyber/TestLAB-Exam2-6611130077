import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/perfume_repository.dart';

class DeletePerfume {
  final PerfumeRepository repository;

  DeletePerfume(this.repository);

  Future<Either<Failure, void>> call(String id) {
    return repository.deletePerfume(id);
  }
}
