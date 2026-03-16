import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/perfume.dart';
import '../repositories/perfume_repository.dart';

class GetPerfumes {
  final PerfumeRepository repository;

  GetPerfumes(this.repository);

  Future<Either<Failure, List<Perfume>>> call() {
    return repository.getPerfumes();
  }
}

class GetPerfumeById {
  final PerfumeRepository repository;

  GetPerfumeById(this.repository);

  Future<Either<Failure, Perfume>> call(String id) {
    return repository.getPerfumeById(id);
  }
}
