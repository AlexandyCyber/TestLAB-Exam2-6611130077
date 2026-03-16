import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/perfume_repository.dart';

class AnalyzeImage {
  final PerfumeRepository repository;

  AnalyzeImage(this.repository);

  Future<Either<Failure, Map<String, dynamic>>> call(String imagePath) {
    return repository.analyzeImageWithAI(imagePath);
  }
}
