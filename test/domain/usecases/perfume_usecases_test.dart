import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_test1/core/errors/failures.dart';
import 'package:flutter_test1/features/hardware_stash/domain/entities/perfume.dart';
import 'package:flutter_test1/features/hardware_stash/domain/repositories/perfume_repository.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/add_perfume.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/analyze_image.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/delete_perfume.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/get_perfumes.dart';

class MockPerfumeRepository extends Mock implements PerfumeRepository {}

void main() {
  late MockPerfumeRepository mockRepository;
  late GetPerfumes getPerfumes;
  late AddPerfume addPerfume;
  late DeletePerfume deletePerfume;
  late AnalyzeImage analyzeImage;

  setUp(() {
    mockRepository = MockPerfumeRepository();
    getPerfumes = GetPerfumes(mockRepository);
    addPerfume = AddPerfume(mockRepository);
    deletePerfume = DeletePerfume(mockRepository);
    analyzeImage = AnalyzeImage(mockRepository);
  });

  group('GetPerfumes', () {
    final tPerfumes = [
      Perfume(
        id: '1',
        name: 'Miss Dior',
        brand: 'Dior',
        volumeMl: 100,
        scentNotes: 'Floral',
        description: 'Elegant perfume',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    test('should return list of perfumes from repository', () async {
      // arrange
      when(() => mockRepository.getPerfumes())
          .thenAnswer((_) async => Right(tPerfumes));

      // act
      final result = await getPerfumes();

      // assert
      expect(result, equals(Right<Failure, List<Perfume>>(tPerfumes)));
      verify(() => mockRepository.getPerfumes()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return CacheFailure when repository fails', () async {
      // arrange
      when(() => mockRepository.getPerfumes())
          .thenAnswer((_) async => const Left(CacheFailure(message: 'Cache error')));

      // act
      final result = await getPerfumes();

      // assert
      expect(result, equals(const Left<Failure, List<Perfume>>(
          CacheFailure(message: 'Cache error'))));
      verify(() => mockRepository.getPerfumes()).called(1);
    });
  });

  group('AddPerfume', () {
    final tPerfume = Perfume(
      id: '1',
      name: 'Chanel No. 5',
      brand: 'Chanel',
      volumeMl: 50,
      scentNotes: 'Aldehydic Floral',
      description: 'Classic perfume',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('should add perfume to repository', () async {
      // arrange
      when(() => mockRepository.addPerfume(tPerfume))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await addPerfume(tPerfume);

      // assert
      expect(result, equals(const Right<Failure, void>(null)));
      verify(() => mockRepository.addPerfume(tPerfume)).called(1);
    });

    test('should return failure when adding perfume fails', () async {
      // arrange
      when(() => mockRepository.addPerfume(tPerfume))
          .thenAnswer((_) async => const Left(CacheFailure(message: 'Add failed')));

      // act
      final result = await addPerfume(tPerfume);

      // assert
      expect(result, equals(const Left<Failure, void>(
          CacheFailure(message: 'Add failed'))));
    });
  });

  group('DeletePerfume', () {
    const tId = '1';

    test('should delete perfume from repository', () async {
      // arrange
      when(() => mockRepository.deletePerfume(tId))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await deletePerfume(tId);

      // assert
      expect(result, equals(const Right<Failure, void>(null)));
      verify(() => mockRepository.deletePerfume(tId)).called(1);
    });
  });

  group('AnalyzeImage', () {
    const tImagePath = '/path/to/image.jpg';
    final tAnalysisResult = {
      'name': 'Miss Dior',
      'description': 'Floral perfume by Dior',
    };

    test('should return analysis result from repository', () async {
      // arrange
      when(() => mockRepository.analyzeImageWithAI(tImagePath))
          .thenAnswer((_) async => Right(tAnalysisResult));

      // act
      final result = await analyzeImage(tImagePath);

      // assert
      expect(result, equals(Right<Failure, Map<String, dynamic>>(tAnalysisResult)));
      verify(() => mockRepository.analyzeImageWithAI(tImagePath)).called(1);
    });

    test('should return AIServiceFailure when analysis fails', () async {
      // arrange
      when(() => mockRepository.analyzeImageWithAI(tImagePath))
          .thenAnswer((_) async => const Left(
              AIServiceFailure(message: 'AI analysis failed')));

      // act
      final result = await analyzeImage(tImagePath);

      // assert
      expect(result, equals(const Left<Failure, Map<String, dynamic>>(
          AIServiceFailure(message: 'AI analysis failed'))));
    });
  });
}
