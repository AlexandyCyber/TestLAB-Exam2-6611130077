import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/hardware_item.dart';
import '../../domain/repositories/hardware_repository.dart';

class ImportHardwareItems {
  final HardwareRepository repository;

  ImportHardwareItems(this.repository);

  Future<Either<Failure, int>> call() async {
    try {
      // Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
        dialogTitle: 'เลือกไฟล์ข้อมูลอุปกรณ์',
      );

      if (result == null || result.files.isEmpty) {
        return const Left(ValidationFailure(message: 'ไม่ได้เลือกไฟล์'));
      }

      final file = result.files.first;
      if (file.path == null) {
        return const Left(ValidationFailure(message: 'ไม่สามารถอ่านไฟล์ได้'));
      }

      final fileContent = await File(file.path!).readAsString();
      final ext = file.extension?.toLowerCase() ?? '';

      List<HardwareItem> items;
      if (ext == 'json') {
        items = _parseJson(fileContent);
      } else if (ext == 'csv') {
        items = _parseCsv(fileContent);
      } else {
        return const Left(ValidationFailure(message: 'รองรับเฉพาะไฟล์ .json และ .csv'));
      }

      // Import items
      int successCount = 0;
      for (final item in items) {
        final result = await repository.addStashItem(item);
        result.fold(
          (failure) => null,
          (_) => successCount++,
        );
      }

      return Right(successCount);
    } catch (e) {
      return Left(ValidationFailure(message: 'Import failed: $e'));
    }
  }

  List<HardwareItem> _parseJson(String content) {
    final List<dynamic> jsonList = jsonDecode(content);
    return jsonList.map((json) => HardwareItem(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      description: json['description'] ?? '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    )).toList();
  }

  List<HardwareItem> _parseCsv(String content) {
    final lines = content.split('\n');
    if (lines.isEmpty) return [];

    // Skip header if exists
    final startIndex = lines[0].toLowerCase().contains('name') ? 1 : 0;
    
    final items = <HardwareItem>[];
    for (var i = startIndex; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final parts = line.split(',');
      if (parts.length >= 2) {
        items.add(HardwareItem(
          id: DateTime.now().millisecondsSinceEpoch.toString() + '_$i',
          name: parts[0].trim(),
          quantity: int.tryParse(parts[1].trim()) ?? 1,
          description: parts.length > 2 ? parts[2].trim() : '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ));
      }
    }
    return items;
  }
}
