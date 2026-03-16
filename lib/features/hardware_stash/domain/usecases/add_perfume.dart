import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/perfume.dart';
import '../repositories/perfume_repository.dart';

class AddPerfume {
  final PerfumeRepository repository;

  AddPerfume(this.repository);

  Future<Either<Failure, void>> call(Perfume perfume) {
    return repository.addPerfume(perfume);
  }
}
