import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/repositories/perfume_repository.dart';
import '../datasources/perfume_local_data_source.dart';
import '../datasources/perfume_remote_data_source.dart';
import '../models/perfume_model.dart';

class PerfumeRepositoryImpl implements PerfumeRepository {
  final PerfumeLocalDataSource localDataSource;
  final PerfumeRemoteDataSource remoteDataSource;
  final Box<String> aiCacheBox;

  PerfumeRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.aiCacheBox,
  });

  @override
  Future<Either<Failure, List<Perfume>>> getPerfumes() async {
    try {
      var perfumes = await localDataSource.getAllPerfumes();

      // Seed sample data if empty
      if (perfumes.isEmpty) {
        await _seedSampleData();
        perfumes = await localDataSource.getAllPerfumes();
      }

      return Right(perfumes.map((model) => model.toDomain()).toList());
    } catch (e) {
      return Left(
        CacheFailure(message: 'Failed to get perfumes from local storage: $e'),
      );
    }
  }

  Future<void> _seedSampleData() async {
    final samplePerfumes = [
      Perfume(
        id: '1',
        name: 'Miss Dior Blooming Bouquet',
        brand: 'Dior',
        volumeMl: 100,
        scentNotes: 'กลิ่นดอกพีโอนี่ กุหลาบ มะกรูด',
        description: 'น้ำหอมกลิ่นหอมสดชื่น โรแมนติก สไตล์ฟลอรัล',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Perfume(
        id: '2',
        name: 'Chanel No. 5',
        brand: 'Chanel',
        volumeMl: 50,
        scentNotes: 'กลิ่นดอกมะลิ กุหลาบ ซีดาร์',
        description: 'น้ำหอมคลาสสิกระดับตำนาน หรูหราและทันสมัย',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Perfume(
        id: '3',
        name: 'Jo Malone Peony & Blush Suede',
        brand: 'Jo Malone',
        volumeMl: 30,
        scentNotes: 'กลิ่นดอกพีโอนี่ แอปเปิ้ล กำมะหยี่',
        description: 'น้ำหอมกลิ่นหอมหวานละมุน สไตล์อังกฤษ',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Perfume(
        id: '4',
        name: 'YSL Mon Paris',
        brand: 'Yves Saint Laurent',
        volumeMl: 90,
        scentNotes: 'กลิ่นสตรอเบอร์รี่ มะกรูด วนิลา',
        description: 'น้ำหอมกลิ่นหอมหวานน่ารัก เหมาะสำหรับสาวหวาน',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Perfume(
        id: '5',
        name: 'Narciso Rodriguez For Her',
        brand: 'Narciso Rodriguez',
        volumeMl: 50,
        scentNotes: 'กลิ่นมัสก์ กุหลาบ พีโอนี่',
        description: 'น้ำหอมกลิ่นเซ็กซี่ลึกลับ มีเสน่ห์',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    for (final perfume in samplePerfumes) {
      await localDataSource.insertPerfume(PerfumeModel.fromDomain(perfume));
    }
  }

  @override
  Future<Either<Failure, Perfume>> getPerfumeById(String id) async {
    try {
      final perfume = await localDataSource.getPerfumeById(id);
      if (perfume != null) {
        return Right(perfume.toDomain());
      } else {
        return const Left(CacheFailure(message: 'Perfume not found'));
      }
    } catch (e) {
      return const Left(
        CacheFailure(message: 'Failed to get perfume from local storage'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> addPerfume(Perfume perfume) async {
    try {
      await localDataSource.insertPerfume(PerfumeModel.fromDomain(perfume));
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Failed to add perfume'));
    }
  }

  @override
  Future<Either<Failure, void>> updatePerfume(Perfume perfume) async {
    try {
      await localDataSource.updatePerfume(PerfumeModel.fromDomain(perfume));
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Failed to update perfume'));
    }
  }

  @override
  Future<Either<Failure, void>> deletePerfume(String id) async {
    try {
      await localDataSource.deletePerfume(id);
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Failed to delete perfume'));
    }
  }

  @override
  Future<Either<Failure, String>> getPerfumeDescriptionWithAI(
    String perfumeName,
  ) async {
    try {
      // Check cache first
      final cachedResult = aiCacheBox.get(perfumeName);
      if (cachedResult != null) {
        return Right(cachedResult);
      }

      // Fetch from remote
      final description = await remoteDataSource.fetchPerfumeDescription(perfumeName);

      // Cache the result
      await aiCacheBox.put(perfumeName, description);

      return Right(description);
    } catch (e) {
      return Left(AIServiceFailure(message: 'Failed to get AI description: $e'));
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
