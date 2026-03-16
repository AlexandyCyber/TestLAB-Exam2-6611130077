import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/hardware_repository.dart';

class SummarizeDatasheet {
  final HardwareRepository repository;

  SummarizeDatasheet(this.repository);

  Future<Either<Failure, String>> call(String componentName) {
    return repository.summarizeDatasheetWithAI(componentName);
  }
}
