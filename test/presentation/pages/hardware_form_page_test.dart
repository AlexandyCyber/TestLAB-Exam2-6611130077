import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_test1/features/hardware_stash/presentation/bloc/hardware_bloc.dart';
import 'package:flutter_test1/features/hardware_stash/presentation/pages/hardware_form_page.dart';

class MockHardwareBloc extends Mock implements HardwareBloc {
  @override
  Future<void> close() async {}
}

class FakeHardwareEvent extends Fake implements HardwareEvent {}

class FakeHardwareState extends Fake implements HardwareState {}

void main() {
  late MockHardwareBloc mockBloc;

  setUpAll(() {
    registerFallbackValue(FakeHardwareEvent());
    registerFallbackValue(FakeHardwareState());
  });

  setUp(() {
    mockBloc = MockHardwareBloc();
    when(() => mockBloc.state).thenReturn(const Initial());
    when(
      () => mockBloc.stream,
    ).thenAnswer((_) => Stream.value(const Initial()));

    // Register mock bloc in GetIt
    if (GetIt.instance.isRegistered<HardwareBloc>()) {
      GetIt.instance.unregister<HardwareBloc>();
    }
    GetIt.instance.registerFactory<HardwareBloc>(() => mockBloc);
  });

  tearDown(() {
    GetIt.instance.reset();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 800,
          height: 1000,
          child: const HardwareFormPage(),
        ),
      ),
    );
  }

  group('HardwareFormPage - Form Validation', () {
    testWidgets('should show validation error when name is empty', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Tap the save button without filling the form
      final saveButton = find.text('บันทึก');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      // Verify validation error for name field
      expect(find.text('กรุณาระบุชื่ออุปกรณ์'), findsOneWidget);
    });

    testWidgets('should show validation error when quantity is empty', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Fill in name only
      final nameField = find.widgetWithText(
        TextFormField,
        'ชื่ออุปกรณ์ (เช่น ESP32, STM32)',
      );
      await tester.enterText(nameField, 'ESP32');

      // Tap save button
      final saveButton = find.text('บันทึก');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      // Verify validation error for quantity field
      expect(find.text('กรุณาระบุจำนวน'), findsOneWidget);
    });

    testWidgets('should show validation error when quantity is not a number', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Fill in name
      final nameField = find.widgetWithText(
        TextFormField,
        'ชื่ออุปกรณ์ (เช่น ESP32, STM32)',
      );
      await tester.enterText(nameField, 'ESP32');

      // Fill in quantity with invalid text
      final quantityField = find.widgetWithText(TextFormField, 'จำนวน');
      await tester.enterText(quantityField, 'abc');

      // Tap save button
      final saveButton = find.text('บันทึก');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      // Verify validation error
      expect(find.text('กรุณาระบุตัวเลขที่ถูกต้อง'), findsOneWidget);
    });

    testWidgets('should show validation error when description is empty', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Fill in name and quantity
      await tester.enterText(
        find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์ (เช่น ESP32, STM32)'),
        'ESP32',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'จำนวน'), '5');

      // Tap save button
      final saveButton = find.text('บันทึก');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      // Verify validation error for description field
      expect(find.text('กรุณาระบุรายละเอียด'), findsOneWidget);
    });

    testWidgets('should not show validation errors when form is valid', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      when(() => mockBloc.add(any())).thenReturn(null);

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Fill in all fields with valid data
      await tester.enterText(
        find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์ (เช่น ESP32, STM32)'),
        'ESP32',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'จำนวน'), '5');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'รายละเอียด / สเปก'),
        'WiFi + Bluetooth MCU',
      );

      // Tap save button
      final saveButton = find.text('บันทึก');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      // Verify no validation errors are shown
      expect(find.text('กรุณาระบุชื่ออุปกรณ์'), findsNothing);
      expect(find.text('กรุณาระบุจำนวน'), findsNothing);
      expect(find.text('กรุณาระบุตัวเลขที่ถูกต้อง'), findsNothing);
      expect(find.text('กรุณาระบุรายละเอียด'), findsNothing);

      // Verify AddItem event was added
      verify(() => mockBloc.add(any(that: isA<AddItem>()))).called(1);
    });

    testWidgets('should display AI summarize button', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('สรุปสเปกด้วย AI'), findsOneWidget);
    });

    testWidgets('should display AI analyze image button', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('วิเคราะห์รูปด้วย AI'), findsOneWidget);
    });

    testWidgets('should show loading indicator when AI is analyzing', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      when(() => mockBloc.state).thenReturn(const AILoading());
      when(
        () => mockBloc.stream,
      ).thenAnswer((_) => Stream.value(const AILoading()));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump();

      // Should show loading state
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      expect(find.text('กำลังวิเคราะห์รูป...'), findsOneWidget);
    });
  });
}
