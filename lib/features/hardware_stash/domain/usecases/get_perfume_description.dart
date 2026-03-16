import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/perfume_repository.dart';

class GetPerfumeDescription {
  final PerfumeRepository repository;

  GetPerfumeDescription(this.repository);

  Future<Either<Failure, String>> call(String perfumeName) {
    return repository.getPerfumeDescriptionWithAI(perfumeName);
  }
}
