import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:integration_test/integration_test.dart';

import 'package:flutter_test1/core/di/injection_container.dart' as di;
import 'package:flutter_test1/features/hardware_stash/presentation/bloc/hardware_bloc.dart';
import 'package:flutter_test1/features/hardware_stash/presentation/pages/hardware_form_page.dart';
import 'package:flutter_test1/features/hardware_stash/presentation/pages/hardware_list_page.dart';
import 'package:flutter_test1/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Hardware Stash Test', () {
    setUp(() async {
      await di.initDependencies();
    });

    tearDown(() {
      GetIt.instance.reset();
    });

    testWidgets(
      'Complete flow: Open app -> Add item -> Fill form -> Save -> Verify in list',
      (WidgetTester tester) async {
        // Launch the app
        await tester.pumpWidget(MyApp());
        await tester.pumpAndSettle();

        // Verify we are on the HardwareListPage
        expect(find.text('Hardware Stash'), findsOneWidget);

        // Tap the add button (FAB)
        final addButton = find.byType(FloatingActionButton);
        expect(addButton, findsOneWidget);
        await tester.tap(addButton);
        await tester.pumpAndSettle();

        // Verify we are on the HardwareFormPage
        expect(find.text('เพิ่มอุปกรณ์ใหม่'), findsOneWidget);

        // Fill in the name field
        final nameField = find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์');
        expect(nameField, findsOneWidget);
        await tester.enterText(nameField, 'Arduino Uno R3');

        // Fill in the quantity field
        final quantityField = find.widgetWithText(TextFormField, 'จำนวน');
        expect(quantityField, findsOneWidget);
        await tester.enterText(quantityField, '3');

        // Fill in the description field
        final descriptionField = find.widgetWithText(
          TextFormField,
          'รายละเอียด / สเปก',
        );
        expect(descriptionField, findsOneWidget);
        await tester.enterText(
          descriptionField,
          'ATmega328P microcontroller board with USB interface',
        );

        // Tap the save button
        final saveButton = find.text('บันทึก');
        expect(saveButton, findsOneWidget);
        await tester.tap(saveButton);

        // Wait for the save operation to complete and navigate back
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify we are back on the list page
        expect(find.text('Hardware Stash'), findsOneWidget);

        // Verify the new item appears in the list
        expect(find.text('Arduino Uno R3'), findsOneWidget);
        expect(find.text('จำนวน: 3'), findsOneWidget);
        expect(
          find.text('ATmega328P microcontroller board with USB interface'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Test form validation errors', (WidgetTester tester) async {
      // Launch the app
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Navigate to add item page
      final addButton = find.byType(FloatingActionButton);
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      // Tap save without filling anything
      final saveButton = find.text('บันทึก');
      await tester.tap(saveButton);
      await tester.pump();

      // Verify validation errors
      expect(find.text('กรุณาระบุชื่ออุปกรณ์'), findsOneWidget);

      // Fill only name and try to save
      final nameField = find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์');
      await tester.enterText(nameField, 'Test Item');
      await tester.tap(saveButton);
      await tester.pump();

      // Verify quantity validation error
      expect(find.text('กรุณาระบุจำนวน'), findsOneWidget);

      // Fill quantity with invalid value
      final quantityField = find.widgetWithText(TextFormField, 'จำนวน');
      await tester.enterText(quantityField, 'abc');
      await tester.tap(saveButton);
      await tester.pump();

      // Verify number validation error
      expect(find.text('กรุณาระบุตัวเลขที่ถูกต้อง'), findsOneWidget);

      // Fill with valid number and try to save
      await tester.enterText(quantityField, '5');
      await tester.tap(saveButton);
      await tester.pump();

      // Verify description validation error
      expect(find.text('กรุณาระบุรายละเอียด'), findsOneWidget);
    });

    testWidgets('Test complete workflow with multiple items', (
      WidgetTester tester,
    ) async {
      // Launch the app
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Add first item
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์'),
        'ESP32 DevKit',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'จำนวน'), '2');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'รายละเอียด / สเปก'),
        'WiFi + Bluetooth MCU with 34 GPIO pins',
      );
      await tester.tap(find.text('บันทึก'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Add second item
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์'),
        'Raspberry Pi 4',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'จำนวน'), '1');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'รายละเอียด / สเปก'),
        'Quad-core Cortex-A72 1.5GHz, 4GB RAM',
      );
      await tester.tap(find.text('บันทึก'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify both items are in the list
      expect(find.text('ESP32 DevKit'), findsOneWidget);
      expect(find.text('Raspberry Pi 4'), findsOneWidget);
      expect(find.text('จำนวน: 2'), findsOneWidget);
      expect(find.text('จำนวน: 1'), findsOneWidget);
    });

    testWidgets('Test delete item functionality', (WidgetTester tester) async {
      // Launch the app
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Add an item first
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'ชื่ออุปกรณ์'),
        'Item To Delete',
      );
      await tester.enterText(find.widgetWithText(TextFormField, 'จำนวน'), '1');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'รายละเอียด / สเปก'),
        'Temporary item for testing delete',
      );
      await tester.tap(find.text('บันทึก'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify item exists
      expect(find.text('Item To Delete'), findsOneWidget);

      // Find and tap delete button (trash icon)
      final deleteButton = find.byIcon(Icons.delete).first;
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();

      // Confirm deletion in dialog
      expect(find.text('ยืนยันการลบ'), findsOneWidget);
      await tester.tap(find.text('ลบ'));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verify item is removed
      expect(find.text('Item To Delete'), findsNothing);
    });
  });
}
