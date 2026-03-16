import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/hardware_item_model.dart';

abstract class HardwareLocalDataSource {
  Future<List<HardwareItemModel>> getAllItems();
  Future<HardwareItemModel?> getItemById(String id);
  Future<void> insertItem(HardwareItemModel item);
  Future<void> updateItem(HardwareItemModel item);
  Future<void> deleteItem(String id);
}

class HardwareLocalDataSourceImpl implements HardwareLocalDataSource {
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hardware_stash.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE hardware_items ADD COLUMN image_path TEXT');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hardware_items(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        description TEXT NOT NULL,
        image_path TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');
  }

  @override
  Future<List<HardwareItemModel>> getAllItems() async {
    final db = await database;
    final maps = await db.query('hardware_items', orderBy: 'created_at DESC');
    return maps
        .map(
          (map) => HardwareItemModel(
            id: map['id'] as String,
            name: map['name'] as String,
            quantity: map['quantity'] as int,
            description: map['description'] as String,
            imagePath: map['image_path'] as String?,
            createdAt: map['created_at'] != null
                ? DateTime.parse(map['created_at'] as String)
                : null,
            updatedAt: map['updated_at'] != null
                ? DateTime.parse(map['updated_at'] as String)
                : null,
          ),
        )
        .toList();
  }

  @override
  Future<HardwareItemModel?> getItemById(String id) async {
    final db = await database;
    final maps = await db.query(
      'hardware_items',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      final map = maps.first;
      return HardwareItemModel(
        id: map['id'] as String,
        name: map['name'] as String,
        quantity: map['quantity'] as int,
        description: map['description'] as String,
        imagePath: map['image_path'] as String?,
        createdAt: map['created_at'] != null
            ? DateTime.parse(map['created_at'] as String)
            : null,
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'] as String)
            : null,
      );
    }
    return null;
  }

  @override
  Future<void> insertItem(HardwareItemModel item) async {
    final db = await database;
    await db.insert('hardware_items', {
      'id': item.id,
      'name': item.name,
      'quantity': item.quantity,
      'description': item.description,
      'image_path': item.imagePath,
      'created_at': item.createdAt?.toIso8601String(),
      'updated_at': item.updatedAt?.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> updateItem(HardwareItemModel item) async {
    final db = await database;
    await db.update(
      'hardware_items',
      {
        'name': item.name,
        'quantity': item.quantity,
        'description': item.description,
        'image_path': item.imagePath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  @override
  Future<void> deleteItem(String id) async {
    final db = await database;
    await db.delete('hardware_items', where: 'id = ?', whereArgs: [id]);
  }
}
