import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'seed_data.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Database get db {
    final db = _db;
    if (db == null) {
      throw StateError('Database is not initialized. Call init() first.');
    }
    return db;
  }

  Future<void> init() async {
    if (_db != null) return;

    final base = await getDatabasesPath();
    final path = p.join(base, 'viettour_guide.db');

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createItinerarySchema(db);
          await _createJournalSchema(db);
        }
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await _seedIfNeeded(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
CREATE TABLE provinces(
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  imageAsset TEXT
);
''');

    await db.execute('''
CREATE TABLE places(
  id INTEGER PRIMARY KEY,
  provinceId INTEGER NOT NULL,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  popularity INTEGER NOT NULL,
  suitableFamily INTEGER NOT NULL,
  suitableBackpacker INTEGER NOT NULL,
  suitableCheckin INTEGER NOT NULL,
  description TEXT NOT NULL,
  story TEXT NOT NULL,
  bestTime TEXT NOT NULL,
  tips TEXT NOT NULL,
  cautions TEXT NOT NULL,
  thumbnailAsset TEXT NOT NULL,
  mapAsset TEXT,
  FOREIGN KEY(provinceId) REFERENCES provinces(id)
);
''');

    await db.execute('''
CREATE TABLE place_images(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  placeId INTEGER NOT NULL,
  asset TEXT NOT NULL,
  position INTEGER NOT NULL,
  FOREIGN KEY(placeId) REFERENCES places(id)
);
''');

    await db.execute('''
CREATE TABLE app_meta(
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
''');

    await _createItinerarySchema(db);
    await _createJournalSchema(db);
  }

  Future<void> _createItinerarySchema(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS itineraries(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  provinceId INTEGER,
  days INTEGER NOT NULL,
  createdAt INTEGER NOT NULL,
  updatedAt INTEGER NOT NULL,
  FOREIGN KEY(provinceId) REFERENCES provinces(id)
);
''');

    await db.execute('''
CREATE TABLE IF NOT EXISTS itinerary_items(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  itineraryId INTEGER NOT NULL,
  day INTEGER NOT NULL,
  position INTEGER NOT NULL,
  placeId INTEGER NOT NULL,
  note TEXT NOT NULL,
  FOREIGN KEY(itineraryId) REFERENCES itineraries(id) ON DELETE CASCADE,
  FOREIGN KEY(placeId) REFERENCES places(id)
);
''');

    await db.execute('CREATE INDEX IF NOT EXISTS idx_it_items_itinerary_day_pos ON itinerary_items(itineraryId, day, position);');
  }

  Future<void> _createJournalSchema(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS visits(
  placeId INTEGER PRIMARY KEY,
  visitedAt INTEGER NOT NULL,
  note TEXT NOT NULL,
  FOREIGN KEY(placeId) REFERENCES places(id)
);
''');
  }

  Future<void> _seedIfNeeded(Database db) async {
    final rows = await db.query(
      'app_meta',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['seed_v4'],
      limit: 1,
    );

    if (rows.isNotEmpty) return;

    final batch = db.batch();

    for (final prov in seedProvinces) {
      batch.insert(
        'provinces',
        {
          'id': prov.id,
          'name': prov.name,
          'description': prov.description,
          'imageAsset': prov.imageAsset,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    for (final place in seedPlaces) {
      batch.insert(
        'places',
        {
          'id': place.id,
          'provinceId': place.provinceId,
          'name': place.name,
          'category': place.category.name,
          'popularity': place.popularity,
          'suitableFamily': place.family ? 1 : 0,
          'suitableBackpacker': place.backpacker ? 1 : 0,
          'suitableCheckin': place.checkin ? 1 : 0,
          'description': place.description,
          'story': place.story,
          'bestTime': place.bestTime,
          'tips': place.tips,
          'cautions': place.cautions,
          'thumbnailAsset': place.thumbnailAsset,
          'mapAsset': place.mapAsset,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      batch.delete('place_images', where: 'placeId = ?', whereArgs: [place.id]);

      var pos = 0;
      for (final img in place.images) {
        batch.insert('place_images', {
          'placeId': place.id,
          'asset': img,
          'position': pos,
        });
        pos++;
      }
    }

    batch.insert(
      'app_meta',
      {'key': 'seed_v4', 'value': '1'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await batch.commit(noResult: true);
  }
}
