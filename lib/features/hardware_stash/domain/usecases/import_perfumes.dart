import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/repositories/perfume_repository.dart';

class ImportPerfumes {
  final PerfumeRepository repository;

  ImportPerfumes(this.repository);

  Future<Either<Failure, int>> call() async {
    try {
      // Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
        dialogTitle: 'เลือกไฟล์ข้อมูลน้ำหอม',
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

      List<Perfume> perfumes;
      if (ext == 'json') {
        perfumes = _parseJson(fileContent);
      } else if (ext == 'csv') {
        perfumes = _parseCsv(fileContent);
      } else {
        return const Left(ValidationFailure(message: 'รองรับเฉพาะไฟล์ .json และ .csv'));
      }

      // Import perfumes
      int successCount = 0;
      for (final perfume in perfumes) {
        final result = await repository.addPerfume(perfume);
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

  List<Perfume> _parseJson(String content) {
    final List<dynamic> jsonList = jsonDecode(content);
    return jsonList.map((json) => Perfume(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      volumeMl: json['volumeMl'] ?? 50,
      scentNotes: json['scentNotes'] ?? '',
      description: json['description'] ?? '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    )).toList();
  }

  List<Perfume> _parseCsv(String content) {
    final lines = content.split('\n');
    if (lines.isEmpty) return [];

    // Skip header if exists
    final startIndex = lines[0].toLowerCase().contains('name') ? 1 : 0;
    
    final perfumes = <Perfume>[];
    for (var i = startIndex; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final parts = line.split(',');
      if (parts.length >= 2) {
        perfumes.add(Perfume(
          id: DateTime.now().millisecondsSinceEpoch.toString() + '_$i',
          name: parts[0].trim(),
          brand: parts.length > 1 ? parts[1].trim() : '',
          volumeMl: parts.length > 2 ? int.tryParse(parts[2].trim()) ?? 50 : 50,
          scentNotes: parts.length > 3 ? parts[3].trim() : '',
          description: parts.length > 4 ? parts[4].trim() : '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ));
      }
    }
    return perfumes;
  }
}
