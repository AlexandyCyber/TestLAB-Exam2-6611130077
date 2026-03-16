import 'package:hive/hive.dart';

import '../models/perfume_model.dart';

abstract class PerfumeLocalDataSource {
  Future<List<PerfumeModel>> getAllPerfumes();
  Future<PerfumeModel?> getPerfumeById(String id);
  Future<void> insertPerfume(PerfumeModel perfume);
  Future<void> updatePerfume(PerfumeModel perfume);
  Future<void> deletePerfume(String id);
}

class PerfumeLocalDataSourceImpl implements PerfumeLocalDataSource {
  static Box<Map<dynamic, dynamic>>? _box;

  Future<Box<Map<dynamic, dynamic>>> get box async {
    _box ??= await Hive.openBox<Map<dynamic, dynamic>>('perfumes');
    return _box!;
  }

  @override
  Future<List<PerfumeModel>> getAllPerfumes() async {
    final b = await box;
    final perfumes = b.values
        .map((map) => PerfumeModel(
              id: map['id'] as String,
              name: map['name'] as String,
              brand: map['brand'] as String,
              volumeMl: map['volumeMl'] as int,
              scentNotes: map['scentNotes'] as String,
              description: map['description'] as String,
              imagePath: map['imagePath'] as String?,
              createdAt: map['createdAt'] != null
                  ? DateTime.parse(map['createdAt'] as String)
                  : null,
              updatedAt: map['updatedAt'] != null
                  ? DateTime.parse(map['updatedAt'] as String)
                  : null,
            ))
        .toList();
    // Sort by createdAt descending
    perfumes.sort((a, b) => (b.createdAt ?? DateTime.now())
        .compareTo(a.createdAt ?? DateTime.now()));
    return perfumes;
  }

  @override
  Future<PerfumeModel?> getPerfumeById(String id) async {
    final b = await box;
    final map = b.get(id);
    if (map != null) {
      return PerfumeModel(
        id: map['id'] as String,
        name: map['name'] as String,
        brand: map['brand'] as String,
        volumeMl: map['volumeMl'] as int,
        scentNotes: map['scentNotes'] as String,
        description: map['description'] as String,
        imagePath: map['imagePath'] as String?,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : null,
        updatedAt: map['updatedAt'] != null
            ? DateTime.parse(map['updatedAt'] as String)
            : null,
      );
    }
    return null;
  }

  @override
  Future<void> insertPerfume(PerfumeModel perfume) async {
    final b = await box;
    await b.put(perfume.id, {
      'id': perfume.id,
      'name': perfume.name,
      'brand': perfume.brand,
      'volumeMl': perfume.volumeMl,
      'scentNotes': perfume.scentNotes,
      'description': perfume.description,
      'imagePath': perfume.imagePath,
      'createdAt': perfume.createdAt?.toIso8601String(),
      'updatedAt': perfume.updatedAt?.toIso8601String(),
    });
  }

  @override
  Future<void> updatePerfume(PerfumeModel perfume) async {
    final b = await box;
    await b.put(perfume.id, {
      'id': perfume.id,
      'name': perfume.name,
      'brand': perfume.brand,
      'volumeMl': perfume.volumeMl,
      'scentNotes': perfume.scentNotes,
      'description': perfume.description,
      'imagePath': perfume.imagePath,
      'createdAt': perfume.createdAt?.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> deletePerfume(String id) async {
    final b = await box;
    await b.delete(id);
  }
}
