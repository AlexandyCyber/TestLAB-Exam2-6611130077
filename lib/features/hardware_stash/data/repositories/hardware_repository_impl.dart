import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/hardware_item.dart';
import '../../domain/repositories/hardware_repository.dart';
import '../datasources/hardware_local_data_source.dart';
import '../datasources/hardware_remote_data_source.dart';
import '../models/hardware_item_model.dart';

class HardwareRepositoryImpl implements HardwareRepository {
  final HardwareLocalDataSource localDataSource;
  final HardwareRemoteDataSource remoteDataSource;
  final Box<String> aiCacheBox;

  HardwareRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.aiCacheBox,
  });

  @override
  Future<Either<Failure, List<HardwareItem>>> getStashItems() async {
    try {
      var items = await localDataSource.getAllItems();

      // Seed sample data if empty
      if (items.isEmpty) {
        await _seedSampleData();
        items = await localDataSource.getAllItems();
      }

      return Right(items.map((model) => model.toDomain()).toList());
    } catch (e) {
      return Left(
        CacheFailure(message: 'Failed to get items from local storage: $e'),
      );
    }
  }

  Future<void> _seedSampleData() async {
    final sampleItems = [
      HardwareItem(
        id: '1',
        name: 'ESP32-WROOM-32',
        quantity: 5,
        description: 'WiFi + Bluetooth MCU, 240MHz dual-core, 520KB SRAM',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      HardwareItem(
        id: '2',
        name: 'STM32 Nucleo-F446RE',
        quantity: 2,
        description: 'ARM Cortex-M4, 180MHz, 512KB Flash, 128KB SRAM',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      HardwareItem(
        id: '3',
        name: 'SG90 Servo Motor',
        quantity: 10,
        description: '9g micro servo, 180° rotation, 4.8-6V operating voltage',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      HardwareItem(
        id: '4',
        name: 'DHT22 Temperature Sensor',
        quantity: 3,
        description: 'Digital humidity & temperature sensor, ±0.5°C accuracy',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      HardwareItem(
        id: '5',
        name: '0.96" OLED Display',
        quantity: 4,
        description: '128x64 I2C SSD1306, white/blue color',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    for (final item in sampleItems) {
      await localDataSource.insertItem(HardwareItemModel.fromDomain(item));
    }
  }

  @override
  Future<Either<Failure, HardwareItem>> getStashItemById(String id) async {
    try {
      final item = await localDataSource.getItemById(id);
      if (item != null) {
        return Right(item.toDomain());
      } else {
        return const Left(CacheFailure(message: 'Item not found'));
      }
    } catch (e) {
      return const Left(
        CacheFailure(message: 'Failed to get item from local storage'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> addStashItem(HardwareItem item) async {
    try {
      await localDataSource.insertItem(HardwareItemModel.fromDomain(item));
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Failed to add item'));
    }
  }

  @override
  Future<Either<Failure, void>> updateStashItem(HardwareItem item) async {
    try {
      await localDataSource.updateItem(HardwareItemModel.fromDomain(item));
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Failed to update item'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteStashItem(String id) async {
    try {
      await localDataSource.deleteItem(id);
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Failed to delete item'));
    }
  }

  @override
  Future<Either<Failure, String>> summarizeDatasheetWithAI(
    String componentName,
  ) async {
    try {
      // Check cache first
      final cachedResult = aiCacheBox.get(componentName);
      if (cachedResult != null) {
        return Right(cachedResult);
      }

      // Fetch from remote
      final summary = await remoteDataSource.fetchAISummary(componentName);

      // Cache the result
      await aiCacheBox.put(componentName, summary);

      return Right(summary);
    } catch (e) {
      return Left(AIServiceFailure(message: 'Failed to get AI summary: $e'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> analyzeImageWithAI(
    String imagePath,
  ) async {
    try {
      final result = await remoteDataSource.analyzeImage(imagePath);
      return Right(result);
    } catch (e) {
      return Left(AIServiceFailure(message: 'Failed to analyze image: $e'));
    }
  }
}
