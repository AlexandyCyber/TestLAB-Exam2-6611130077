import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hardware_item.dart';

abstract class HardwareRepository {
  Future<Either<Failure, List<HardwareItem>>> getStashItems();
  Future<Either<Failure, HardwareItem>> getStashItemById(String id);
  Future<Either<Failure, void>> addStashItem(HardwareItem item);
  Future<Either<Failure, void>> updateStashItem(HardwareItem item);
  Future<Either<Failure, void>> deleteStashItem(String id);
  Future<Either<Failure, String>> summarizeDatasheetWithAI(
    String componentName,
  );
  Future<Either<Failure, Map<String, dynamic>>> analyzeImageWithAI(
    String imagePath,
  );
}
