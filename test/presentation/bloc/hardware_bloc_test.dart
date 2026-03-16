import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_test1/core/errors/failures.dart';
import 'package:flutter_test1/features/hardware_stash/domain/entities/hardware_item.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/add_hardware_item.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/analyze_image.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/delete_hardware_item.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/get_hardware_items.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/import_hardware_items.dart';
import 'package:flutter_test1/features/hardware_stash/domain/usecases/summarize_datasheet.dart';
import 'package:flutter_test1/features/hardware_stash/presentation/bloc/hardware_bloc.dart';

class MockGetHardwareItems extends Mock implements GetHardwareItems {}

class MockAddHardwareItem extends Mock implements AddHardwareItem {}

class MockDeleteHardwareItem extends Mock implements DeleteHardwareItem {}

class MockImportHardwareItems extends Mock implements ImportHardwareItems {}

class MockSummarizeDatasheet extends Mock implements SummarizeDatasheet {}

class MockAnalyzeImage extends Mock implements AnalyzeImage {}

void main() {
  late MockGetHardwareItems mockGetHardwareItems;
  late MockAddHardwareItem mockAddHardwareItem;
  late MockDeleteHardwareItem mockDeleteHardwareItem;
  late MockImportHardwareItems mockImportHardwareItems;
  late MockSummarizeDatasheet mockSummarizeDatasheet;
  late MockAnalyzeImage mockAnalyzeImage;
  late HardwareBloc bloc;

  setUp(() {
    mockGetHardwareItems = MockGetHardwareItems();
    mockAddHardwareItem = MockAddHardwareItem();
    mockDeleteHardwareItem = MockDeleteHardwareItem();
    mockImportHardwareItems = MockImportHardwareItems();
    mockSummarizeDatasheet = MockSummarizeDatasheet();
    mockAnalyzeImage = MockAnalyzeImage();

    bloc = HardwareBloc(
      getHardwareItems: mockGetHardwareItems,
      addHardwareItem: mockAddHardwareItem,
      deleteHardwareItem: mockDeleteHardwareItem,
      importHardwareItems: mockImportHardwareItems,
      summarizeDatasheet: mockSummarizeDatasheet,
      analyzeImage: mockAnalyzeImage,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('LoadItems', () {
    final tItems = [
      HardwareItem(
        id: '1',
        name: 'ESP32',
        quantity: 5,
        description: 'WiFi MCU',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    blocTest<HardwareBloc, HardwareState>(
      'emits [Loading, Loaded] when LoadItems is successful',
      build: () {
        when(() => mockGetHardwareItems())
            .thenAnswer((_) async => Right(tItems));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadItems()),
      expect: () => [
        const Loading(),
        Loaded(tItems),
      ],
      verify: (_) {
        verify(() => mockGetHardwareItems()).called(1);
      },
    );

    blocTest<HardwareBloc, HardwareState>(
      'emits [Loading, ErrorState] when LoadItems fails',
      build: () {
        when(() => mockGetHardwareItems())
            .thenAnswer((_) async => const Left(CacheFailure(message: 'Cache error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadItems()),
      expect: () => [
        const Loading(),
        const ErrorState('Cache error'),
      ],
    );
  });

  group('AddItem', () {
    final tItem = HardwareItem(
      id: '1',
      name: 'Arduino',
      quantity: 3,
      description: 'MCU board',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    blocTest<HardwareBloc, HardwareState>(
      'emits [Loading] then triggers LoadItems when AddItem is successful',
      build: () {
        when(() => mockAddHardwareItem(tItem))
            .thenAnswer((_) async => const Right(null));
        when(() => mockGetHardwareItems())
            .thenAnswer((_) async => Right([tItem]));
        return bloc;
      },
      act: (bloc) => bloc.add(AddItem(tItem)),
      expect: () => [
        const Loading(),
        Loaded([tItem]),
      ],
      verify: (_) {
        verify(() => mockAddHardwareItem(tItem)).called(1);
      },
    );

    blocTest<HardwareBloc, HardwareState>(
      'emits [Loading, ErrorState] when AddItem fails',
      build: () {
        when(() => mockAddHardwareItem(tItem))
            .thenAnswer((_) async => const Left(CacheFailure(message: 'Add failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(AddItem(tItem)),
      expect: () => [
        const Loading(),
        const ErrorState('Add failed'),
      ],
    );
  });

  group('DeleteItem', () {
    const tId = '1';

    blocTest<HardwareBloc, HardwareState>(
      'emits [Loading] then triggers LoadItems when DeleteItem is successful',
      build: () {
        when(() => mockDeleteHardwareItem(tId))
            .thenAnswer((_) async => const Right(null));
        when(() => mockGetHardwareItems())
            .thenAnswer((_) async => Right([]));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteItem(tId)),
      expect: () => [
        const Loading(),
        const Loaded([]),
      ],
      verify: (_) {
        verify(() => mockDeleteHardwareItem(tId)).called(1);
      },
    );
  });

  group('SummarizeItem', () {
    const tComponentName = 'ESP32';
    const tSummary = 'WiFi + Bluetooth MCU';

    blocTest<HardwareBloc, HardwareState>(
      'emits [AILoading, AISummaryLoaded] when SummarizeItem is successful',
      build: () {
        when(() => mockSummarizeDatasheet(tComponentName))
            .thenAnswer((_) async => const Right(tSummary));
        return bloc;
      },
      act: (bloc) => bloc.add(const SummarizeItem(tComponentName)),
      expect: () => [
        const AILoading(),
        const AISummaryLoaded(tSummary),
      ],
      verify: (_) {
        verify(() => mockSummarizeDatasheet(tComponentName)).called(1);
      },
    );

    blocTest<HardwareBloc, HardwareState>(
      'emits [AILoading, ErrorState] when SummarizeItem fails',
      build: () {
        when(() => mockSummarizeDatasheet(tComponentName))
            .thenAnswer((_) async => const Left(
                AIServiceFailure(message: 'AI service error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const SummarizeItem(tComponentName)),
      expect: () => [
        const AILoading(),
        const ErrorState('AI service error'),
      ],
    );
  });

  group('AnalyzeImageEvent', () {
    const tImagePath = '/path/to/image.jpg';
    final tAnalysisData = {
      'name': 'ESP32',
      'description': 'WiFi + Bluetooth MCU with GPIO pins',
    };

    blocTest<HardwareBloc, HardwareState>(
      'emits [AILoading, AIImageAnalyzed] when AnalyzeImageEvent is successful',
      build: () {
        when(() => mockAnalyzeImage(tImagePath))
            .thenAnswer((_) async => Right(tAnalysisData));
        return bloc;
      },
      act: (bloc) => bloc.add(const AnalyzeImageEvent(tImagePath)),
      expect: () => [
        const AILoading(),
        AIImageAnalyzed(
          name: tAnalysisData['name']!,
          description: tAnalysisData['description']!,
        ),
      ],
      verify: (_) {
        verify(() => mockAnalyzeImage(tImagePath)).called(1);
      },
    );

    blocTest<HardwareBloc, HardwareState>(
      'emits [AILoading, ErrorState] when AnalyzeImageEvent fails',
      build: () {
        when(() => mockAnalyzeImage(tImagePath))
            .thenAnswer((_) async => const Left(
                AIServiceFailure(message: 'Image analysis failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(const AnalyzeImageEvent(tImagePath)),
      expect: () => [
        const AILoading(),
        const ErrorState('Image analysis failed'),
      ],
    );
  });
}
