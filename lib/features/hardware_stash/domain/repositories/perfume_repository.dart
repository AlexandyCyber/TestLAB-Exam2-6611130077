import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/perfume.dart';

abstract class PerfumeRepository {
  Future<Either<Failure, List<Perfume>>> getPerfumes();
  Future<Either<Failure, Perfume>> getPerfumeById(String id);
  Future<Either<Failure, void>> addPerfume(Perfume perfume);
  Future<Either<Failure, void>> updatePerfume(Perfume perfume);
  Future<Either<Failure, void>> deletePerfume(String id);
  Future<Either<Failure, String>> getPerfumeDescriptionWithAI(
    String perfumeName,
  );
  Future<Either<Failure, Map<String, dynamic>>> analyzeImageWithAI(
    String imagePath,
  );
}
